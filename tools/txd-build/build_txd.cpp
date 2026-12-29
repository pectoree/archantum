#include "libtxd/txd_dictionary.h"

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

namespace fs = std::filesystem;

struct Entry {
    std::string dictionary;
    std::string name;
    uint32_t width{};
    uint32_t height{};
    bool alpha{};
    fs::path raw;
};

static std::vector<std::string> splitTabs(const std::string& line) {
    std::vector<std::string> parts;
    std::stringstream input(line);
    std::string part;
    while (std::getline(input, part, '\t')) parts.push_back(part);
    return parts;
}

static std::vector<uint8_t> readExact(std::ifstream& input, size_t size) {
    std::vector<uint8_t> bytes(size);
    input.read(reinterpret_cast<char*>(bytes.data()), static_cast<std::streamsize>(size));
    if (input.gcount() != static_cast<std::streamsize>(size)) {
        throw std::runtime_error("raw mipmap file ended unexpectedly");
    }
    return bytes;
}

int main(int argc, char** argv) {
    try {
        if (argc != 3) {
            std::cerr << "usage: build_txd MANIFEST_TSV OUTPUT_DIR\n";
            return 2;
        }

        const fs::path manifestPath = fs::absolute(argv[1]);
        const fs::path outputDir = fs::absolute(argv[2]);
        fs::create_directories(outputDir);

        std::ifstream manifest(manifestPath);
        if (!manifest) throw std::runtime_error("cannot open manifest");

        std::map<std::string, std::unique_ptr<LibTXD::TextureDictionary>> dictionaries;
        std::map<std::string, std::vector<std::string>> expectedNames;
        size_t entriesRead = 0;
        std::string line;

        while (std::getline(manifest, line)) {
            if (line.empty()) continue;
            const auto columns = splitTabs(line);
            if (columns.size() != 6) {
                throw std::runtime_error("invalid manifest row: expected 6 tab columns");
            }

            Entry entry;
            entry.dictionary = columns[0];
            entry.name = columns[1];
            entry.width = static_cast<uint32_t>(std::stoul(columns[2]));
            entry.height = static_cast<uint32_t>(std::stoul(columns[3]));
            entry.alpha = columns[4] == "1";
            entry.raw = columns[5];

            if (entry.name.empty() || entry.name.size() > 31 ||
                entry.width == 0 || entry.height == 0 ||
                entry.width > 1024 || entry.height > 1024) {
                throw std::runtime_error("invalid texture metadata for " + entry.name);
            }

            auto& dictionary = dictionaries[entry.dictionary];
            if (!dictionary) {
                dictionary = std::make_unique<LibTXD::TextureDictionary>();
                dictionary->setVersion(0x1803FFFF); // GTA San Andreas
            }

            LibTXD::Texture texture;
            texture.setPlatform(LibTXD::Platform::D3D8);
            texture.setName(entry.name);
            texture.setMaskName("");
            texture.setFilterFlags(0x1102);
            texture.setRasterFormat(LibTXD::RasterFormat::B8G8R8A8);
            texture.setDepth(32);
            texture.setHasAlpha(entry.alpha);
            texture.setCompression(LibTXD::Compression::NONE);

            std::ifstream raw(entry.raw, std::ios::binary);
            if (!raw) throw std::runtime_error("cannot open raw texture " + entry.raw.string());

            uint32_t width = entry.width;
            uint32_t height = entry.height;
            size_t mipCount = 0;
            while (true) {
                const size_t dataSize = static_cast<size_t>(width) * height * 4;
                auto data = readExact(raw, dataSize);
                LibTXD::MipmapLevel mip;
                mip.width = width;
                mip.height = height;
                mip.dataSize = static_cast<uint32_t>(data.size());
                mip.data = std::move(data);
                texture.addMipmap(std::move(mip));
                ++mipCount;
                if (width == 1 && height == 1) break;
                width = std::max(1u, width / 2);
                height = std::max(1u, height / 2);
            }
            if (raw.peek() != std::char_traits<char>::eof()) {
                throw std::runtime_error("unexpected trailing mipmap bytes for " + entry.name);
            }

            expectedNames[entry.dictionary].push_back(entry.name);
            dictionary->addTexture(std::move(texture));
            ++entriesRead;
            std::cout << "Prepared " << entry.dictionary << ":" << entry.name
                      << " " << entry.width << "x" << entry.height
                      << " (" << mipCount << " mip levels)\n";
        }

        if (entriesRead != 12 || dictionaries.size() != 5) {
            throw std::runtime_error("expected 12 texture entries across 5 dictionaries; got " +
                                     std::to_string(entriesRead) + " / " +
                                     std::to_string(dictionaries.size()));
        }

        std::ofstream report(outputDir / "TXD-REPORT.txt");
        if (!report) throw std::runtime_error("cannot create report");

        for (const auto& item : dictionaries) {
            const std::string& name = item.first;
            const fs::path output = outputDir / (name + ".txd");
            if (!item.second->save(output.string())) {
                throw std::runtime_error("failed to write " + output.string());
            }

            // Re-open the emitted file and verify all texture names and mip chains.
            LibTXD::TextureDictionary check;
            if (!check.load(output.string())) {
                throw std::runtime_error("TXD read-back failed: " + output.string());
            }
            if (check.getVersion() != 0x1803FFFF ||
                check.getTextureCount() != expectedNames[name].size()) {
                throw std::runtime_error("TXD header/count verification failed: " + name);
            }

            for (const auto& textureName : expectedNames[name]) {
                const auto* texture = check.findTexture(textureName);
                if (!texture || texture->getPlatform() != LibTXD::Platform::D3D8 ||
                    texture->getRasterFormat() != LibTXD::RasterFormat::B8G8R8A8 ||
                    texture->getDepth() != 32 ||
                    texture->getMipmapCount() == 0) {
                    throw std::runtime_error("TXD texture verification failed: " +
                                             name + ":" + textureName);
                }
                const auto& base = texture->getMipmap(0);
                if (base.width == 0 || base.height == 0 ||
                    base.data.size() != static_cast<size_t>(base.width) * base.height * 4) {
                    throw std::runtime_error("invalid base raster: " + name + ":" + textureName);
                }
                report << name << ":" << textureName << "\t"
                       << base.width << "x" << base.height << "\t"
                       << texture->getMipmapCount() << " mipmaps\t"
                       << base.data.size() << " bytes\n";
            }
            std::cout << "Verified " << output.filename().string()
                      << " (" << check.getTextureCount() << " textures, "
                      << fs::file_size(output) << " bytes)\n";
        }

        report << "\nFormat: GTA SA / RenderWare 3.6 / D3D8 / BGRA32 / uncompressed\n";
        report << "Read-back validation: PASS\n";
        std::cout << "TXD build and read-back validation passed.\n";
        return 0;
    } catch (const std::exception& error) {
        std::cerr << "TXD BUILD FAILED: " << error.what() << "\n";
        return 1;
    }
}

#include <cstdio>
#include <exception>
#include <stdexcept>
#include <string>

#include <BuildManager.h>
#include <QtMainWindow.hpp>

MainWindow *mainWindow = nullptr;

static void print_usage(const char *program)
{
    std::printf(
        "ColAndreas headless CADB builder\n"
        "Usage: %s <GTA-SA-root> <output.cadb>\n"
        "GTA-SA-root must contain models/ and data/maps/.\n",
        program ? program : "cadb-builder"
    );
}

int main(int argc, char **argv)
{
    if (argc == 2 && std::string(argv[1]) == "--help")
    {
        print_usage(argv[0]);
        return 0;
    }

    if (argc != 3)
    {
        print_usage(argv[0]);
        return 2;
    }

    std::string gamePath(argv[1]);
    std::string outputPath(argv[2]);

    if (gamePath.empty() || outputPath.empty())
    {
        std::fprintf(stderr, "ERROR: input and output paths must not be empty.\n");
        return 2;
    }

    if (gamePath.back() != '/' && gamePath.back() != '\\')
        gamePath.push_back('/');

    MainWindow console;
    mainWindow = &console;

    try
    {
        BuildManager builder(gamePath, outputPath, false, false);

        std::puts("Stage 1/6: reading IMG archives...");
        if (!builder.ExtractImageFiles())
            throw std::runtime_error("IMG archive extraction failed");

        std::puts("Stage 2/6: reading standalone collision files...");
        if (!builder.ExtractCollisionFiles())
            throw std::runtime_error("COL extraction failed");

        std::puts("Stage 3/6: reading IPL placement files...");
        if (!builder.ExtractItemPlacementFiles())
            throw std::runtime_error("IPL extraction failed");

        std::puts("Stage 4/6: reading IDE definitions...");
        if (!builder.ExtractItemDefinitionFiles())
            throw std::runtime_error("IDE extraction failed");

        std::puts("Stage 5/6: preparing database structures...");
        builder.PrepareDatabaseStructures();

        std::puts("Stage 6/6: writing CADB...");
        if (!builder.WriteBinaryFile(outputPath.c_str()))
            throw std::runtime_error("CADB output could not be written");

        std::puts("CADB generation completed.");
        return 0;
    }
    catch (const std::exception &error)
    {
        std::fprintf(stderr, "ERROR: %s\n", error.what());
        return 1;
    }
}

# ColAndreas headless CADB generator

This tooling is isolated from the Archantum gamemode and does not change
`main`, `server.cfg`, plugin binaries, or Pawn source.

## Upstream source

The generator uses the upstream Pottus/ColAndreas source pinned to commit
`afe3da7e6ba170777fdb021f8b8d5b7e20752523`. The Wizard's
`BuildManager` performs the actual IMG/COL/IPL/IDE parsing and writes the
native ColAndreas database format. A small console shim replaces only the
Qt progress/logging interface; the data-processing code remains upstream.

The headless patch makes IMG, COL, and IPL stage failures propagate instead
of silently returning success. The workflow validates all hard-coded
upstream input paths before running the builder.

## Input archive

Create `ColAndreasWork.zip` with this layout at its root:

```text
models/
  gta3.img
  gta_int.img
  coll/
    vehicles.col
    weapons.col
data/
  maps/
    country/
    generic/
    interior/
    LA/
    leveldes/
    SF/
    vegas/
    veh_mods/
```

The original Wizard intentionally does not load `peds.col`; it loads
`weapons.col` and `vehicles.col`. Optional SAMP/custom object packs are
disabled for this build.

Upload the ZIP as an asset to a GitHub Release in `pectoree/archantum`.
Do not commit the 300+ MB game assets to the source repository.

## Run

Open Actions -> **Build ColAndreas CADB** -> Run workflow. Supply the direct
GitHub Release asset URL. The optional SHA-256 field enables integrity
checking. The result is published as an Actions artifact named
`ColAndreas-cadb` for 14 days.

## Safety boundary

The workflow only creates and validates `ColAndreas.cadb`. It does not
install or enable the ColAndreas plugin on the live server. Plugin/Wine
compatibility and the fishing radar integration remain separate tests.

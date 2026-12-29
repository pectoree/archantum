# Mobile TexDB Audit

- TXT indexes: 12
- DAT/TOC pairs: 14
- Structurally consistent / failed: 13 / 1
- Passed / warning / failed: 0 / 13 / 1
- Records checked: 18473
- Orphan DAT: 0
- Exported sprites: 11

## Database results
- gta3.etc: warning; records=10160; RLE=6842; encodings={'DXT1': 9185, 'DXT5': 830, 'RGB565': 145}; TMB=ok
  WARNING: 6842 RLE payloads structurally checked but not fully decoded
- gta_int.etc: warning; records=2439; RLE=1090; encodings={'DXT5': 2439}; TMB=ok
  WARNING: 1090 RLE payloads structurally checked but not fully decoded
- menu.dxt: warning; records=37; RLE=37; encodings={'DXT1': 3, 'DXT5': 33, 'RGB565': 1}; TMB=ok
  WARNING: 37 RLE payloads structurally checked but not fully decoded
- menu.etc: warning; records=37; RLE=37; encodings={'RGB565': 4, 'RGBA4444': 33}; TMB=ok
  WARNING: 37 RLE payloads structurally checked but not fully decoded
- menu.pvr: warning; records=37; RLE=37; encodings={'RGB565': 4, 'RGBA4444': 33}; TMB=ok
  WARNING: 37 RLE payloads structurally checked but not fully decoded
- mobile.etc: warning; records=197; RLE=181; encodings={'DXT5': 182, 'DXT1': 15}; TMB=ok
  WARNING: 181 RLE payloads structurally checked but not fully decoded
- player.pvr: warning; records=347; RLE=331; encodings={'DXT5': 124, 'DXT1': 223}; TMB=ok
  WARNING: 331 RLE payloads structurally checked but not fully decoded
- playerhi.pvr: warning; records=347; RLE=330; encodings={'DXT5': 131, 'DXT1': 216}; TMB=ok
  WARNING: 330 RLE payloads structurally checked but not fully decoded
- samp.dxt: warning; records=950; RLE=597; encodings={'DXT5': 950}; TMB=ok
  WARNING: 597 RLE payloads structurally checked but not fully decoded
- samp.etc: warning; records=950; RLE=950; encodings={'RGBA4444': 944, 'DXT5': 6}; TMB=ok
  WARNING: 950 RLE payloads structurally checked but not fully decoded
- samp.pvr: warning; records=950; RLE=903; encodings={'PVRTC': 944, 'DXT5': 6}; TMB=ok
  WARNING: 903 RLE payloads structurally checked but not fully decoded
  WARNING: PVRTC/other encoded records validated structurally but not decoded
- samp.unc: failed; records=944; RLE=944; encodings={'RGBA4444': 944}; TMB=not_checked
  ERROR: TOC offsets 1538 != TXT rows 1543
  ERROR: DAT hash mismatch: menu_mainmp
  ERROR: affiliate sign unexpectedly has offset 32989036
  ERROR: KEY_ALT_0 has negative offset
  ERROR: DAT hash mismatch: KEY_Y_0
  ERROR: DAT hash mismatch: KEY_N_0
  ERROR: DAT hash mismatch: KEY_ALT_1
  ERROR: DAT hash mismatch: KEY_Y_1
  ERROR: DAT hash mismatch: KEY_N_1
  ERROR: DAT hash mismatch: gtexture
  WARNING: menu_mainmp TXT width 64 != DAT 256
  WARNING: menu_mainmp TXT height 64 != DAT 256
  WARNING: 944 RLE payloads structurally checked but not fully decoded
- txd.360: warning; records=539; RLE=491; encodings={'DXT5': 385, 'DXT1': 153, 'RGBA8888': 1}; TMB=ok
  WARNING: 491 RLE payloads structurally checked but not fully decoded
- txd.etc: warning; records=539; RLE=491; encodings={'DXT5': 385, 'DXT1': 153, 'RGBA8888': 1}; TMB=ok
  WARNING: 491 RLE payloads structurally checked but not fully decoded

## Sprite exports
- blkdot: exported
- radar_LocoSyndicate: exported
- radar_pizza: exported
- radar_diner: exported
- radar_girlfriend: exported
- radar_tshirt: exported
- radar_hostpital: exported
- radar_centre: exported
- right: exported
- left: exported
- shoot_LD_SPAC: exported

## Global errors
- samp.unc: TOC offsets 1538 != TXT rows 1543
- samp.unc: DAT hash mismatch: menu_mainmp
- samp.unc: affiliate sign unexpectedly has offset 32989036
- samp.unc: KEY_ALT_0 has negative offset
- samp.unc: DAT hash mismatch: KEY_Y_0
- samp.unc: DAT hash mismatch: KEY_N_0
- samp.unc: DAT hash mismatch: KEY_ALT_1
- samp.unc: DAT hash mismatch: KEY_Y_1
- samp.unc: DAT hash mismatch: KEY_N_1
- samp.unc: DAT hash mismatch: gtexture

## Global warnings
- gta3.etc: 6842 RLE payloads structurally checked but not fully decoded
- gta_int.etc: 1090 RLE payloads structurally checked but not fully decoded
- menu.dxt: 37 RLE payloads structurally checked but not fully decoded
- menu.etc: 37 RLE payloads structurally checked but not fully decoded
- menu.pvr: 37 RLE payloads structurally checked but not fully decoded
- mobile.etc: 181 RLE payloads structurally checked but not fully decoded
- player.pvr: 331 RLE payloads structurally checked but not fully decoded
- playerhi.pvr: 330 RLE payloads structurally checked but not fully decoded
- samp.dxt: 597 RLE payloads structurally checked but not fully decoded
- samp.etc: 950 RLE payloads structurally checked but not fully decoded
- samp.pvr: 903 RLE payloads structurally checked but not fully decoded
- samp.pvr: PVRTC/other encoded records validated structurally but not decoded
- samp.unc: menu_mainmp TXT width 64 != DAT 256
- samp.unc: menu_mainmp TXT height 64 != DAT 256
- samp.unc: 944 RLE payloads structurally checked but not fully decoded
- txd.360: 491 RLE payloads structurally checked but not fully decoded
- txd.etc: 491 RLE payloads structurally checked but not fully decoded
- Texture index spelling is radar_hostpital, not radar_hospital

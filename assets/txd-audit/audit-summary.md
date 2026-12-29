# Mobile TexDB Audit

- TXT indexes: 12
- DAT/TOC pairs: 13
- Passed / warning / failed: 4 / 1 / 8
- Records checked: 7432
- Orphan DAT: 0
- Exported sprites: 11

## Database results
- gta_int.etc: failed; records=2436; encodings={'DXT5': 2436}; TMB=ok
  ERROR: banniswd_int at 2296140: RLE length 5440 shorter than 5456
  ERROR: black64_genintwarehsint3 at 2985230: RLE length 5424 shorter than 5456
  ERROR: shadow_wuzi_blak at 11689304: RLE length 4080 shorter than 5456
- menu.dxt: failed; records=36; encodings={'DXT1': 3, 'DXT5': 33}; TMB=ok
  ERROR: mobilesc0 at 4325356: RLE length 2457588 shorter than 2457600
- menu.etc: failed; records=36; encodings={'RGB565': 3, 'RGBA4444': 33}; TMB=ok
  ERROR: mobilesc0 at 5610850: RLE length 2457588 shorter than 2457600
- menu.pvr: failed; records=36; encodings={'RGB565': 3, 'RGBA4444': 33}; TMB=ok
  ERROR: mobilesc0 at 5610850: RLE length 2457588 shorter than 2457600
- mobile.etc: passed; records=197; encodings={'DXT5': 182, 'DXT1': 15}; TMB=ok
- player.pvr: passed; records=347; encodings={'DXT5': 124, 'DXT1': 223}; TMB=ok
- playerhi.pvr: passed; records=347; encodings={'DXT5': 131, 'DXT1': 216}; TMB=ok
- samp.dxt: failed; records=945; encodings={'DXT5': 945}; TMB=ok
  ERROR: barbedwire1 at 2252142: RLE length 21824 shorter than 21840
  ERROR: fencekb_64h at 7397304: RLE length 5424 shorter than 5456
  ERROR: invisible at 9957804: RLE length 1024 shorter than 1360
  ERROR: MaterialText1 at 10703182: RLE length 4096 shorter than 5456
  ERROR: metalfence3 at 11067924: RLE length 21760 shorter than 21840
- samp.etc: failed; records=782; encodings={'RGBA4444': 776, 'DXT5': 6}; TMB=ok
  ERROR: Aascaff128 at 1284912: RLE length 43684 shorter than 43690
  ERROR: ah_utilbor1 at 1911654: RLE length 43688 shorter than 43690
  ERROR: arrow-1-edge at 2221994: RLE length 680 shorter than 682
  ERROR: arrowedges1 at 2231080: RLE length 10920 shorter than 10922
  ERROR: arrows3 at 2253950: RLE length 10920 shorter than 10922
  ERROR: bandanacheese at 2751984: RLE length 43688 shorter than 43690
  ERROR: bandanacloth5 at 2919416: RLE length 43688 shorter than 43690
  ERROR: bandanaflag at 3023988: RLE length 10920 shorter than 10922
  ERROR: bandanaskull at 3207960: RLE length 10920 shorter than 10922
  ERROR: barbedwire1 at 3455656: RLE length 43648 shorter than 43690
  ERROR: BeachSide-Sign at 3635668: RLE length 43692 shorter than 43694
  ERROR: beretblk at 3733714: RLE length 680 shorter than 682
  ERROR: beretred at 3758446: RLE length 680 shorter than 682
  ERROR: Black at 3815692: RLE length 2728 shorter than 2730
  ERROR: black32 at 3815726: RLE length 2728 shorter than 2730
  ERROR: blue at 3900322: RLE length 2728 shorter than 2730
  ERROR: blue-512x512 at 3900356: RLE length 174760 shorter than 174762
  ERROR: bowler at 4245256: RLE length 10920 shorter than 10922
  ERROR: bowlerblue at 4245374: RLE length 10920 shorter than 10922
  ERROR: bowlergang at 4247288: RLE length 10920 shorter than 10922
  ERROR: bowleryellow at 4266086: RLE length 10920 shorter than 10922
  ERROR: Bunting at 4507528: RLE length 87360 shorter than 87382
  ERROR: burglry_wall3 at 4579432: RLE length 43688 shorter than 43690
  ERROR: capknitgrn at 5130236: RLE length 10924 shorter than 10926
  ERROR: cardboard4 at 5175912: RLE length 43688 shorter than 43690
  ERROR: cardboard4-21 at 5318374: RLE length 43688 shorter than 43690
  ERROR: carpet13-256x256 at 5858938: RLE length 174760 shorter than 174762
  ERROR: CeilingTiles3-128x128 at 6753778: RLE length 43688 shorter than 43690
  ERROR: CigarettePack1 at 7009080: RLE length 43688 shorter than 43690
  ERROR: CopHolster1 at 8356556: RLE length 5460 shorter than 5462
  ERROR: cowboy at 8358018: RLE length 21844 shorter than 21846
  ERROR: cowboyhat3 at 8537508: RLE length 174760 shorter than 174762
  ERROR: darkblue at 10146258: RLE length 2728 shorter than 2730
  ERROR: des_bullheid at 10379590: RLE length 10920 shorter than 10922
  ERROR: dt_officflr2 at 10914300: RLE length 10920 shorter than 10922
  ERROR: duskyred_64 at 11080624: RLE length 10920 shorter than 10922
  ERROR: emergencylights64 at 11289780: RLE length 10920 shorter than 10922
  ERROR: enexmarker1-2 at 11304226: RLE length 2728 shorter than 2730
  ERROR: enexmarker4-2 at 11304260: RLE length 2728 shorter than 2730
  ERROR: enexmarker4-3 at 11304294: RLE length 2728 shorter than 2730
  ERROR: enexmarker4-4 at 11304328: RLE length 2728 shorter than 2730
  ERROR: faglite at 11373098: RLE length 10924 shorter than 10926
  ERROR: fencekb_64h at 11381660: RLE length 10920 shorter than 10922
  ERROR: fire_esc_fence at 11484116: RLE length 10920 shorter than 10922
  ERROR: Fish1 at 11539314: RLE length 21840 shorter than 21846
  ERROR: floormetal1 at 11552630: RLE length 43688 shorter than 43690
  ERROR: frontyard at 11996582: RLE length 43680 shorter than 43690
  ERROR: gen_chrome at 12271950: RLE length 43688 shorter than 43690
  ERROR: glassestype25map at 12885312: RLE length 5456 shorter than 5462
  ERROR: glassestype26map at 12888918: RLE length 5456 shorter than 5462
  ERROR: glassestype28map at 12896024: RLE length 5456 shorter than 5462
  ERROR: glassestype29map at 12898418: RLE length 5456 shorter than 5462
  ERROR: glassestype30map at 12901858: RLE length 5456 shorter than 5462
  ERROR: grassdry_128HV at 13089536: RLE length 43688 shorter than 43690
  ERROR: green at 13216982: RLE length 2728 shorter than 2730
  ERROR: green-2 at 13217016: RLE length 2728 shorter than 2730
  ERROR: grey at 13256098: RLE length 2728 shorter than 2730
  ERROR: grey-10-percent at 13299228: RLE length 2728 shorter than 2730
  ERROR: grey-20-percent at 13299262: RLE length 2728 shorter than 2730
  ERROR: grey-30-percent at 13299296: RLE length 2728 shorter than 2730
  ERROR: grey-40-percent at 13299330: RLE length 2728 shorter than 2730
  ERROR: grey-60-percent at 13299364: RLE length 2728 shorter than 2730
  ERROR: grey-70-percent at 13299398: RLE length 2728 shorter than 2730
  ERROR: grey-80-percent at 13299432: RLE length 2728 shorter than 2730
  ERROR: grey-90-percent at 13299466: RLE length 2728 shorter than 2730
  ERROR: grey-93-percent at 13299500: RLE length 2728 shorter than 2730
  ERROR: grey-95-percent at 13299534: RLE length 2728 shorter than 2730
  ERROR: HandcuffsBlack1 at 14445982: RLE length 43688 shorter than 43690
  ERROR: hatmancblk at 14539776: RLE length 168 shorter than 170
  ERROR: hatmap1 at 14542350: RLE length 43688 shorter than 43690
  ERROR: hatmap2 at 14567978: RLE length 43688 shorter than 43690
  ERROR: hockeymask at 15073940: RLE length 10920 shorter than 10922
  ERROR: hockeymask2 at 15076980: RLE length 10920 shorter than 10922
  ERROR: hockeymask3 at 15080148: RLE length 10920 shorter than 10922
  ERROR: invisible at 15226954: RLE length 2728 shorter than 2730
  ERROR: LaptopSAMP1 at 15526726: RLE length 43688 shorter than 43690
  ERROR: laserbeam-2-64x64 at 15614838: RLE length 10920 shorter than 10922
  ERROR: laserbeam-3-64x64 at 15614920: RLE length 10920 shorter than 10922
  ERROR: laserbeam-4-64x64 at 15615002: RLE length 10920 shorter than 10922
  ERROR: laserbeam-5-64x64 at 15615084: RLE length 10920 shorter than 10922
  ERROR: laserbeam-6-64x64 at 15615166: RLE length 10920 shorter than 10922
  ERROR: laserbeam64x64 at 15615248: RLE length 10920 shorter than 10922
  ERROR: LegHam1 at 15839942: RLE length 43688 shorter than 43690
  ERROR: lightblue at 15931798: RLE length 2728 shorter than 2730
  ERROR: LightSwitch2 at 15986048: RLE length 10920 shorter than 10922
  ERROR: LightSwitch3 at 15988828: RLE length 43688 shorter than 43690
  ERROR: lime at 16013192: RLE length 2728 shorter than 2730
  ERROR: lsmall_window01 at 16105710: RLE length 680 shorter than 682
  ERROR: mapicon8 at 16243132: RLE length 680 shorter than 682
  ERROR: mapicon9 at 16243612: RLE length 680 shorter than 682
  ERROR: mapicon12 at 16245278: RLE length 680 shorter than 682
  ERROR: mapicon34 at 16259516: RLE length 680 shorter than 682
  ERROR: mapicon37 at 16261144: RLE length 680 shorter than 682
  ERROR: mapicon38 at 16261698: RLE length 680 shorter than 682
  ERROR: mapicon39 at 16262256: RLE length 680 shorter than 682
  ERROR: mapicon40 at 16262792: RLE length 680 shorter than 682
  ERROR: mapicon41 at 16263152: RLE length 680 shorter than 682
  ERROR: mapicon46 at 16265164: RLE length 680 shorter than 682
  ERROR: mapicon49 at 16266420: RLE length 680 shorter than 682
  ERROR: mapicon50 at 16266712: RLE length 680 shorter than 682
  ERROR: mapicon63 at 16271472: RLE length 680 shorter than 682
  ERROR: MaterialText1 at 16324326: RLE length 10920 shorter than 10922
  ERROR: metalfence3 at 16907226: RLE length 43688 shorter than 43690
  ERROR: metpat64 at 17454532: RLE length 10920 shorter than 10922
  ERROR: MicrophoneStand1 at 17478254: RLE length 21824 shorter than 21854
  ERROR: mobilephone3-3 at 17664468: RLE length 10920 shorter than 10922
  ERROR: mobilephone4-1 at 17671020: RLE length 10920 shorter than 10922
  ERROR: mobilephone4-3 at 17684574: RLE length 10920 shorter than 10922
  ERROR: mobilephone8-1 at 17754886: RLE length 10920 shorter than 10922
  ERROR: mobilephone8-3 at 17765992: RLE length 10920 shorter than 10922
  ERROR: mp_bobbie_pompom at 17851556: RLE length 43688 shorter than 43690
  ERROR: mp_burn_ceiling at 17977238: RLE length 174760 shorter than 174762
  ERROR: mp_cloth_wall at 18410840: RLE length 43688 shorter than 43690
  ERROR: NoParkingSignR at 20062016: RLE length 21844 shorter than 21846
  ERROR: orange at 20367968: RLE length 2728 shorter than 2730
  ERROR: pagermap1 at 20482834: RLE length 174760 shorter than 174762
  ERROR: plastic5-small at 21128620: RLE length 2728 shorter than 2730
  ERROR: policeglasses1 at 21354638: RLE length 174760 shorter than 174762
  ERROR: policeglasses2 at 21376842: RLE length 174760 shorter than 174762
  ERROR: policeglasses3 at 21404510: RLE length 174760 shorter than 174762
  ERROR: red at 22054056: RLE length 2728 shorter than 2730
  ERROR: red-2 at 22054090: RLE length 2728 shorter than 2730
  ERROR: red-2-2 at 22054124: RLE length 2728 shorter than 2730
  ERROR: red-3 at 22054158: RLE length 2728 shorter than 2730
  ERROR: red-4 at 22054192: RLE length 2728 shorter than 2730
  ERROR: red-512x512 at 22093122: RLE length 174760 shorter than 174762
  ERROR: redlaser at 22275308: RLE length 2728 shorter than 2730
  ERROR: redrailing at 22275342: RLE length 10920 shorter than 10922
  ERROR: RoadClosedSign at 22390456: RLE length 43688 shorter than 43690
  ERROR: RoadWorkZoneSign at 23102148: RLE length 10920 shorter than 10922
  ERROR: RoadWorkZoneSign2 at 23107696: RLE length 10920 shorter than 10922
  ERROR: rodpole2 at 23325438: RLE length 2728 shorter than 2730
  ERROR: SAMPBlack at 23443264: RLE length 2728 shorter than 2730
  ERROR: SAMPLCDTV1Screen at 23495332: RLE length 680 shorter than 682
  ERROR: samporange at 23495354: RLE length 2728 shorter than 2730
  ERROR: samppicture2 at 23560806: RLE length 43692 shorter than 43694
  ERROR: samppicture4 at 23657906: RLE length 87380 shorter than 87382
  ERROR: SAMPWhite at 23706152: RLE length 2728 shorter than 2730
  ERROR: sanwel4 at 23813750: RLE length 5460 shorter than 5462
  ERROR: scarf01 at 23823364: RLE length 1360 shorter than 1366
  ERROR: shop_floor1 at 24137388: RLE length 43688 shorter than 43690
  ERROR: sillyhelmet2 at 24234172: RLE length 10920 shorter than 10922
  ERROR: Smileyface1 at 24628672: RLE length 1364 shorter than 1366
  ERROR: Smileyface2 at 24628700: RLE length 174760 shorter than 174762
  ERROR: SMYST at 24664572: RLE length 87380 shorter than 87382
  ERROR: SpeedLimit5Sign at 24947454: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit15Sign at 24968244: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit25Sign at 24990644: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit35Sign at 25013108: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit55Sign at 25058012: RLE length 21844 shorter than 21846
  ERROR: SpeedLimitBlankSign at 25069096: RLE length 21844 shorter than 21846
  ERROR: stonewalltile1-3 at 25515614: RLE length 43688 shorter than 43690
  ERROR: taxi03 at 26240702: RLE length 5456 shorter than 5462
  ERROR: temple at 26287300: RLE length 43676 shorter than 43690
  ERROR: Tomato1 at 26442428: RLE length 43688 shorter than 43690
  ERROR: tophat01 at 26688674: RLE length 43688 shorter than 43690
  ERROR: tophat02 at 26710436: RLE length 43688 shorter than 43690
  ERROR: TrafficCamera at 26747458: RLE length 10920 shorter than 10922
  ERROR: truchettiling3-4 at 26759048: RLE length 10920 shorter than 10922
  ERROR: vagos at 26936686: RLE length 43672 shorter than 43690
  ERROR: white-512x512 at 28800836: RLE length 174760 shorter than 174762
  ERROR: whitephone at 28870402: RLE length 10920 shorter than 10922
  ERROR: wrappingpaper1 at 29266036: RLE length 43688 shorter than 43690
  ERROR: wrappingpaper4-2 at 29305278: RLE length 43688 shorter than 43690
  ERROR: wrappingpaper20 at 29385372: RLE length 43688 shorter than 43690
  ERROR: yellow at 31828182: RLE length 2728 shorter than 2730
  ERROR: mp_burn_ceiling2 at 32594884: RLE length 43688 shorter than 43690
  ERROR: stonewalltile1-33 at 32832074: RLE length 174740 shorter than 174762
- samp.pvr: warning; records=950; encodings={'PVRTC': 944, 'DXT5': 6}; TMB=ok
  WARNING: csher2 TXT width 128 != DAT 256
  WARNING: DSHER2 TXT width 128 != DAT 256
  WARNING: FemaleCopSkin1 TXT width 128 != DAT 256
  WARNING: FemaleCopSkin2 TXT width 128 != DAT 256
  WARNING: FemaleEmt1_work1f TXT width 128 != DAT 256
  WARNING: lapd1 TXT width 128 != DAT 256
  WARNING: lapdpc TXT width 128 != DAT 256
  WARNING: lapdpd TXT width 128 != DAT 256
  WARNING: lvpd1 TXT width 128 != DAT 256
  WARNING: lvpd1a_st2g TXT width 128 != DAT 256
  WARNING: sfpd1 TXT width 128 != DAT 256
  WARNING: wfyclpd TXT width 128 != DAT 256
  WARNING: mylogo TXT height 256 != DAT 1024
  WARNING: alleygroundb256 TXT height 64 != DAT 128
  WARNING: balloon_poles01 TXT width 32 != DAT 64
  WARNING: Banana1 TXT width 64 != DAT 128
  WARNING: Bandage1 TXT height 64 != DAT 128
  WARNING: BandagePack1 TXT height 64 != DAT 128
  WARNING: basket_flamers01 TXT width 32 != DAT 64
  WARNING: bboardblank_law TXT height 64 != DAT 128
  WARNING: BeachSide-Sign TXT height 64 != DAT 256
  WARNING: beretmap1 TXT height 64 != DAT 128
  WARNING: beretmap2 TXT height 64 != DAT 128
  WARNING: bevdoor01_law TXT width 128 != DAT 256
  WARNING: boater TXT width 32 != DAT 64
  WARNING: bucket01 TXT width 32 != DAT 64
  WARNING: bullhorns01 TXT width 128 != DAT 256
  WARNING: Bunting TXT height 128 != DAT 256
  WARNING: cane01 TXT width 32 != DAT 64
  WARNING: capknitblk TXT width 32 != DAT 128
  WARNING: capknitgrn TXT width 32 != DAT 128
  WARNING: cappolice TXT width 64 != DAT 128
  WARNING: ChevronLeftSign TXT width 64 != DAT 128
  WARNING: ChevronLeftSign2 TXT height 64 != DAT 128
  WARNING: ChevronRightSign TXT width 64 != DAT 128
  WARNING: ChevronRightSign2 TXT height 64 != DAT 128
  WARNING: Ciggy1 TXT width 64 != DAT 128
  WARNING: CJ_BREAD_2 TXT width 16 != DAT 64
  WARNING: CJ_CASE_BROWN TXT height 128 != DAT 256
  WARNING: CJ_o2Tank TXT width 128 != DAT 256
  WARNING: cj_socket TXT height 64 != DAT 128
  WARNING: coffin_handle01 TXT height 16 != DAT 256
  WARNING: coffin_top01 TXT height 64 != DAT 256
  WARNING: CopHolster1 TXT width 32 != DAT 64
  WARNING: cowboy TXT width 64 != DAT 128
  WARNING: csrope02 TXT height 32 != DAT 128
  WARNING: Dancea TXT width 128 != DAT 256
  WARNING: DanceFloor1 TXT height 128 != DAT 256
  WARNING: DarkWood1 TXT height 32 != DAT 256
  WARNING: des_bull TXT height 128 != DAT 256
  WARNING: des_elepylon TXT height 128 != DAT 256
  WARNING: DoorEdited1 TXT width 128 != DAT 256
  WARNING: DoorKey1 TXT height 64 != DAT 128
  WARNING: dwmolc2 TXT width 128 != DAT 256
  WARNING: eyepatch TXT height 32 != DAT 64
  WARNING: faglite TXT height 32 != DAT 128
  WARNING: firewood1 TXT height 64 != DAT 128
  WARNING: Fish1 TXT height 64 != DAT 128
  WARNING: Gen_Log TXT width 64 != DAT 128
  WARNING: gg_end_LOD_3 TXT width 32 != DAT 64
  WARNING: glassestype17map TXT height 32 != DAT 64
  WARNING: glassestype18map TXT height 32 != DAT 64
  WARNING: glassestype19map TXT height 32 != DAT 64
  WARNING: glassestype20map TXT height 32 != DAT 64
  WARNING: glassestype21map TXT height 32 != DAT 64
  WARNING: glassestype22map TXT height 32 != DAT 64
  WARNING: glassestype23map TXT height 32 != DAT 64
  WARNING: glassestype24map TXT height 32 != DAT 64
  WARNING: glassestype25map TXT height 32 != DAT 64
  WARNING: glassestype26map TXT height 32 != DAT 64
  WARNING: glassestype27map TXT height 32 != DAT 64
  WARNING: glassestype28map TXT height 32 != DAT 64
  WARNING: glassestype29map TXT height 32 != DAT 64
  WARNING: glassestype30map TXT height 32 != DAT 64
  WARNING: GOflag2 TXT height 32 != DAT 64
  WARNING: GOflag3 TXT height 32 != DAT 64
  WARNING: handle2 TXT width 64 != DAT 256
  WARNING: helmetmap2 TXT height 64 != DAT 128
  WARNING: hospital_wall2 TXT width 128 != DAT 256
  WARNING: hospital3_sfw TXT height 128 != DAT 256
  WARNING: kb_sheet_pilay2 TXT height 64 != DAT 128
  WARNING: lightbar1 TXT width 128 != DAT 256
  WARNING: lombard_build3_1 TXT height 128 != DAT 256
  WARNING: metal061 TXT width 256 != DAT 512
  WARNING: Microphone1 TXT width 64 != DAT 128
  WARNING: MicrophoneStand1 TXT width 32 != DAT 256
  WARNING: moustache01 TXT height 32 != DAT 64
  WARNING: NoParkingSignL TXT width 64 != DAT 128
  WARNING: NoParkingSignR TXT width 64 != DAT 128
  WARNING: OneWaySignL TXT width 64 != DAT 128
  WARNING: OneWaySignR TXT width 64 != DAT 128
  WARNING: pd_jail_door_top01 TXT height 128 != DAT 256
  WARNING: pd_jail_door01 TXT width 128 != DAT 256
  WARNING: pd_jail_door02 TXT width 128 != DAT 256
  WARNING: plastic TXT height 64 != DAT 128
  WARNING: police_lights01 TXT height 32 != DAT 64
  WARNING: PoliceBadge2 TXT width 16 != DAT 32
  WARNING: PoliceBadge3 TXT width 16 != DAT 32
  WARNING: PoliceVisorStrobe1 TXT width 128 != DAT 256
  WARNING: pumpkin01 TXT width 128 != DAT 256
  WARNING: safetymesh TXT width 128 != DAT 256
  WARNING: SAMPLCDTV1 TXT height 64 != DAT 128
  WARNING: samppicture1 TXT height 128 != DAT 256
  WARNING: samppicture2 TXT height 64 != DAT 256
  WARNING: samppicture3 TXT height 128 != DAT 256
  WARNING: samppicture4 TXT height 128 != DAT 256
  WARNING: sanwel4 TXT width 32 != DAT 64
  WARNING: scarf01 TXT height 16 != DAT 32
  WARNING: shingles3 TXT width 64 != DAT 128
  WARNING: SledgeHammer1 TXT height 64 != DAT 256
  WARNING: Smileyface1 TXT width 16 != DAT 32
  WARNING: SMYST TXT width 128 != DAT 256
  WARNING: speed_bump01 TXT width 64 != DAT 128
  WARNING: SpeedLimit5Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit10Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit15Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit20Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit25Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit30Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit35Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit40Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit45Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit50Sign TXT width 64 != DAT 128
  WARNING: SpeedLimit55Sign TXT width 64 != DAT 128
  WARNING: SpeedLimitBlankSign TXT width 64 != DAT 128
  WARNING: StreetSign TXT height 64 != DAT 128
  WARNING: sw_policeline TXT height 64 != DAT 256
  WARNING: swat TXT width 128 != DAT 256
  WARNING: taxi01 TXT height 32 != DAT 64
  WARNING: taxi02 TXT height 32 != DAT 64
  WARNING: taxi03 TXT height 32 != DAT 64
  WARNING: taxi04 TXT height 32 != DAT 64
  WARNING: TowAwayZoneSign TXT height 64 != DAT 128
  WARNING: tubelite TXT width 64 != DAT 128
  WARNING: vehicle_barrier01 TXT width 64 != DAT 128
  WARNING: vgsn_scrollsgn256 TXT height 128 != DAT 256
  WARNING: WallOven1 TXT width 128 != DAT 256
  WARNING: warlock01 TXT width 64 != DAT 128
  WARNING: Was_scrpyd_cyl_head TXT height 64 != DAT 128
  WARNING: watchtype1map TXT height 64 != DAT 128
  WARNING: watchtype2map TXT height 64 != DAT 128
  WARNING: watchtype3map TXT height 64 != DAT 128
  WARNING: watchtype4map TXT height 64 != DAT 128
  WARNING: watchtype5map TXT height 64 != DAT 128
  WARNING: watchtype6map TXT height 64 != DAT 128
  WARNING: watchtype7map TXT height 64 != DAT 128
  WARNING: watchtype8map TXT height 64 != DAT 128
  WARNING: watchtype9map TXT height 64 != DAT 128
  WARNING: watchtype10map TXT height 64 != DAT 128
  WARNING: watchtype11map TXT height 64 != DAT 128
  WARNING: watchtype12map TXT height 64 != DAT 128
  WARNING: watchtype13map TXT height 64 != DAT 128
  WARNING: watchtype14map TXT height 64 != DAT 128
  WARNING: watchtype15map TXT height 64 != DAT 128
  WARNING: whiteconc01 TXT width 64 != DAT 128
  WARNING: WMOICE TXT width 128 != DAT 256
  WARNING: WMOMIB TXT width 128 != DAT 256
  WARNING: WoodenStage1 TXT height 128 != DAT 256
  WARNING: Wrench1 TXT height 32 != DAT 64
  WARNING: ws_gayflag1 TXT width 64 != DAT 128
  WARNING: ZombotechNew2 TXT height 128 != DAT 256
  WARNING: PVRTC/other encoded records validated structurally but not decoded
- samp.unc: failed; records=776; encodings={'RGBA4444': 776}; TMB=not_checked
  ERROR: TOC offsets 1538 != TXT rows 1543
  ERROR: Aascaff128 at 1284912: RLE length 43684 shorter than 43690
  ERROR: ah_utilbor1 at 1911654: RLE length 43688 shorter than 43690
  ERROR: arrow-1-edge at 2221994: RLE length 680 shorter than 682
  ERROR: arrowedges1 at 2231080: RLE length 10920 shorter than 10922
  ERROR: arrows3 at 2253950: RLE length 10920 shorter than 10922
  ERROR: bandanacheese at 2751984: RLE length 43688 shorter than 43690
  ERROR: bandanacloth5 at 2919416: RLE length 43688 shorter than 43690
  ERROR: bandanaflag at 3023988: RLE length 10920 shorter than 10922
  ERROR: bandanaskull at 3207960: RLE length 10920 shorter than 10922
  ERROR: barbedwire1 at 3455656: RLE length 43648 shorter than 43690
  ERROR: BeachSide-Sign at 3635668: RLE length 43692 shorter than 43694
  ERROR: beretblk at 3733714: RLE length 680 shorter than 682
  ERROR: beretred at 3758446: RLE length 680 shorter than 682
  ERROR: Black at 3815692: RLE length 2728 shorter than 2730
  ERROR: black32 at 3815726: RLE length 2728 shorter than 2730
  ERROR: blue at 3900322: RLE length 2728 shorter than 2730
  ERROR: blue-512x512 at 3900356: RLE length 174760 shorter than 174762
  ERROR: bowler at 4245256: RLE length 10920 shorter than 10922
  ERROR: bowlerblue at 4245374: RLE length 10920 shorter than 10922
  ERROR: bowlergang at 4247288: RLE length 10920 shorter than 10922
  ERROR: bowleryellow at 4266086: RLE length 10920 shorter than 10922
  ERROR: Bunting at 4507528: RLE length 87360 shorter than 87382
  ERROR: burglry_wall3 at 4579432: RLE length 43688 shorter than 43690
  ERROR: capknitgrn at 5130236: RLE length 10924 shorter than 10926
  ERROR: cardboard4 at 5175912: RLE length 43688 shorter than 43690
  ERROR: cardboard4-21 at 5318374: RLE length 43688 shorter than 43690
  ERROR: carpet13-256x256 at 5858938: RLE length 174760 shorter than 174762
  ERROR: CeilingTiles3-128x128 at 6753778: RLE length 43688 shorter than 43690
  ERROR: CigarettePack1 at 7009080: RLE length 43688 shorter than 43690
  ERROR: CopHolster1 at 8356556: RLE length 5460 shorter than 5462
  ERROR: cowboy at 8358018: RLE length 21844 shorter than 21846
  ERROR: cowboyhat3 at 8537508: RLE length 174760 shorter than 174762
  ERROR: darkblue at 10146258: RLE length 2728 shorter than 2730
  ERROR: des_bullheid at 10379590: RLE length 10920 shorter than 10922
  ERROR: dt_officflr2 at 10914300: RLE length 10920 shorter than 10922
  ERROR: duskyred_64 at 11080624: RLE length 10920 shorter than 10922
  ERROR: emergencylights64 at 11289780: RLE length 10920 shorter than 10922
  ERROR: enexmarker1-2 at 11304226: RLE length 2728 shorter than 2730
  ERROR: enexmarker4-2 at 11304260: RLE length 2728 shorter than 2730
  ERROR: enexmarker4-3 at 11304294: RLE length 2728 shorter than 2730
  ERROR: enexmarker4-4 at 11304328: RLE length 2728 shorter than 2730
  ERROR: faglite at 11373098: RLE length 10924 shorter than 10926
  ERROR: fencekb_64h at 11381660: RLE length 10920 shorter than 10922
  ERROR: fire_esc_fence at 11484116: RLE length 10920 shorter than 10922
  ERROR: Fish1 at 11539314: RLE length 21840 shorter than 21846
  ERROR: floormetal1 at 11552630: RLE length 43688 shorter than 43690
  ERROR: frontyard at 11996582: RLE length 43680 shorter than 43690
  ERROR: gen_chrome at 12271950: RLE length 43688 shorter than 43690
  ERROR: glassestype25map at 12885312: RLE length 5456 shorter than 5462
  ERROR: glassestype26map at 12888918: RLE length 5456 shorter than 5462
  ERROR: glassestype28map at 12896024: RLE length 5456 shorter than 5462
  ERROR: glassestype29map at 12898418: RLE length 5456 shorter than 5462
  ERROR: glassestype30map at 12901858: RLE length 5456 shorter than 5462
  ERROR: grassdry_128HV at 13089536: RLE length 43688 shorter than 43690
  ERROR: green at 13216982: RLE length 2728 shorter than 2730
  ERROR: green-2 at 13217016: RLE length 2728 shorter than 2730
  ERROR: grey at 13256098: RLE length 2728 shorter than 2730
  ERROR: grey-10-percent at 13299228: RLE length 2728 shorter than 2730
  ERROR: grey-20-percent at 13299262: RLE length 2728 shorter than 2730
  ERROR: grey-30-percent at 13299296: RLE length 2728 shorter than 2730
  ERROR: grey-40-percent at 13299330: RLE length 2728 shorter than 2730
  ERROR: grey-60-percent at 13299364: RLE length 2728 shorter than 2730
  ERROR: grey-70-percent at 13299398: RLE length 2728 shorter than 2730
  ERROR: grey-80-percent at 13299432: RLE length 2728 shorter than 2730
  ERROR: grey-90-percent at 13299466: RLE length 2728 shorter than 2730
  ERROR: grey-93-percent at 13299500: RLE length 2728 shorter than 2730
  ERROR: grey-95-percent at 13299534: RLE length 2728 shorter than 2730
  ERROR: HandcuffsBlack1 at 14445982: RLE length 43688 shorter than 43690
  ERROR: hatmancblk at 14539776: RLE length 168 shorter than 170
  ERROR: hatmap1 at 14542350: RLE length 43688 shorter than 43690
  ERROR: hatmap2 at 14567978: RLE length 43688 shorter than 43690
  ERROR: hockeymask at 15073940: RLE length 10920 shorter than 10922
  ERROR: hockeymask2 at 15076980: RLE length 10920 shorter than 10922
  ERROR: hockeymask3 at 15080148: RLE length 10920 shorter than 10922
  ERROR: invisible at 15226954: RLE length 2728 shorter than 2730
  ERROR: LaptopSAMP1 at 15526726: RLE length 43688 shorter than 43690
  ERROR: laserbeam-2-64x64 at 15614838: RLE length 10920 shorter than 10922
  ERROR: laserbeam-3-64x64 at 15614920: RLE length 10920 shorter than 10922
  ERROR: laserbeam-4-64x64 at 15615002: RLE length 10920 shorter than 10922
  ERROR: laserbeam-5-64x64 at 15615084: RLE length 10920 shorter than 10922
  ERROR: laserbeam-6-64x64 at 15615166: RLE length 10920 shorter than 10922
  ERROR: laserbeam64x64 at 15615248: RLE length 10920 shorter than 10922
  ERROR: LegHam1 at 15839942: RLE length 43688 shorter than 43690
  ERROR: lightblue at 15931798: RLE length 2728 shorter than 2730
  ERROR: LightSwitch2 at 15986048: RLE length 10920 shorter than 10922
  ERROR: LightSwitch3 at 15988828: RLE length 43688 shorter than 43690
  ERROR: lime at 16013192: RLE length 2728 shorter than 2730
  ERROR: lsmall_window01 at 16105710: RLE length 680 shorter than 682
  ERROR: mapicon8 at 16243132: RLE length 680 shorter than 682
  ERROR: mapicon9 at 16243612: RLE length 680 shorter than 682
  ERROR: mapicon12 at 16245278: RLE length 680 shorter than 682
  ERROR: mapicon34 at 16259516: RLE length 680 shorter than 682
  ERROR: mapicon37 at 16261144: RLE length 680 shorter than 682
  ERROR: mapicon38 at 16261698: RLE length 680 shorter than 682
  ERROR: mapicon39 at 16262256: RLE length 680 shorter than 682
  ERROR: mapicon40 at 16262792: RLE length 680 shorter than 682
  ERROR: mapicon41 at 16263152: RLE length 680 shorter than 682
  ERROR: mapicon46 at 16265164: RLE length 680 shorter than 682
  ERROR: mapicon49 at 16266420: RLE length 680 shorter than 682
  ERROR: mapicon50 at 16266712: RLE length 680 shorter than 682
  ERROR: mapicon63 at 16271472: RLE length 680 shorter than 682
  ERROR: MaterialText1 at 16324326: RLE length 10920 shorter than 10922
  ERROR: metalfence3 at 16907226: RLE length 43688 shorter than 43690
  ERROR: metpat64 at 17454532: RLE length 10920 shorter than 10922
  ERROR: MicrophoneStand1 at 17478254: RLE length 21824 shorter than 21854
  ERROR: mobilephone3-3 at 17664468: RLE length 10920 shorter than 10922
  ERROR: mobilephone4-1 at 17671020: RLE length 10920 shorter than 10922
  ERROR: mobilephone4-3 at 17684574: RLE length 10920 shorter than 10922
  ERROR: mobilephone8-1 at 17754886: RLE length 10920 shorter than 10922
  ERROR: mobilephone8-3 at 17765992: RLE length 10920 shorter than 10922
  ERROR: mp_bobbie_pompom at 17851556: RLE length 43688 shorter than 43690
  ERROR: mp_burn_ceiling at 17977238: RLE length 174760 shorter than 174762
  ERROR: mp_cloth_wall at 18410840: RLE length 43688 shorter than 43690
  ERROR: NoParkingSignR at 20062016: RLE length 21844 shorter than 21846
  ERROR: orange at 20367968: RLE length 2728 shorter than 2730
  ERROR: pagermap1 at 20482834: RLE length 174760 shorter than 174762
  ERROR: plastic5-small at 21128620: RLE length 2728 shorter than 2730
  ERROR: policeglasses1 at 21354638: RLE length 174760 shorter than 174762
  ERROR: policeglasses2 at 21376842: RLE length 174760 shorter than 174762
  ERROR: policeglasses3 at 21404510: RLE length 174760 shorter than 174762
  ERROR: red at 22054056: RLE length 2728 shorter than 2730
  ERROR: red-2 at 22054090: RLE length 2728 shorter than 2730
  ERROR: red-2-2 at 22054124: RLE length 2728 shorter than 2730
  ERROR: red-3 at 22054158: RLE length 2728 shorter than 2730
  ERROR: red-4 at 22054192: RLE length 2728 shorter than 2730
  ERROR: red-512x512 at 22093122: RLE length 174760 shorter than 174762
  ERROR: redlaser at 22275308: RLE length 2728 shorter than 2730
  ERROR: redrailing at 22275342: RLE length 10920 shorter than 10922
  ERROR: RoadClosedSign at 22390456: RLE length 43688 shorter than 43690
  ERROR: RoadWorkZoneSign at 23102148: RLE length 10920 shorter than 10922
  ERROR: RoadWorkZoneSign2 at 23107696: RLE length 10920 shorter than 10922
  ERROR: rodpole2 at 23325438: RLE length 2728 shorter than 2730
  ERROR: SAMPBlack at 23443264: RLE length 2728 shorter than 2730
  ERROR: SAMPLCDTV1Screen at 23495332: RLE length 680 shorter than 682
  ERROR: samporange at 23495354: RLE length 2728 shorter than 2730
  ERROR: samppicture2 at 23560806: RLE length 43692 shorter than 43694
  ERROR: samppicture4 at 23657906: RLE length 87380 shorter than 87382
  ERROR: SAMPWhite at 23706152: RLE length 2728 shorter than 2730
  ERROR: sanwel4 at 23813750: RLE length 5460 shorter than 5462
  ERROR: scarf01 at 23823364: RLE length 1360 shorter than 1366
  ERROR: shop_floor1 at 24137388: RLE length 43688 shorter than 43690
  ERROR: sillyhelmet2 at 24234172: RLE length 10920 shorter than 10922
  ERROR: Smileyface1 at 24628672: RLE length 1364 shorter than 1366
  ERROR: Smileyface2 at 24628700: RLE length 174760 shorter than 174762
  ERROR: SMYST at 24664572: RLE length 87380 shorter than 87382
  ERROR: SpeedLimit5Sign at 24947454: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit15Sign at 24968244: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit25Sign at 24990644: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit35Sign at 25013108: RLE length 21844 shorter than 21846
  ERROR: SpeedLimit55Sign at 25058012: RLE length 21844 shorter than 21846
  ERROR: SpeedLimitBlankSign at 25069096: RLE length 21844 shorter than 21846
  ERROR: stonewalltile1-3 at 25515614: RLE length 43688 shorter than 43690
  ERROR: taxi03 at 26240702: RLE length 5456 shorter than 5462
  ERROR: temple at 26287300: RLE length 43676 shorter than 43690
  ERROR: Tomato1 at 26442428: RLE length 43688 shorter than 43690
  ERROR: tophat01 at 26688674: RLE length 43688 shorter than 43690
  ERROR: tophat02 at 26710436: RLE length 43688 shorter than 43690
  ERROR: TrafficCamera at 26747458: RLE length 10920 shorter than 10922
  ERROR: truchettiling3-4 at 26759048: RLE length 10920 shorter than 10922
  ERROR: vagos at 26936686: RLE length 43672 shorter than 43690
  ERROR: white-512x512 at 28800836: RLE length 174760 shorter than 174762
  ERROR: whitephone at 28870402: RLE length 10920 shorter than 10922
  ERROR: wrappingpaper1 at 29266036: RLE length 43688 shorter than 43690
  ERROR: wrappingpaper4-2 at 29305278: RLE length 43688 shorter than 43690
  ERROR: wrappingpaper20 at 29385372: RLE length 43688 shorter than 43690
  ERROR: yellow at 31828182: RLE length 2728 shorter than 2730
  ERROR: mp_burn_ceiling2 at 32594884: RLE length 43688 shorter than 43690
  ERROR: stonewalltile1-33 at 32832074: RLE length 174736 shorter than 174762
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
- txd.360: failed; records=5; encodings={'DXT1': 5}; TMB=ok
  ERROR: gunshell at 0: RLE length 1392 shorter than 2176
  ERROR: splash_up1 at 808: RLE length 696 shorter than 1088
  ERROR: splash_up2 at 1246: RLE length 696 shorter than 1088
  ERROR: boatwake1 at 1676: RLE length 2744 shorter than 4224
  ERROR: fireball6 at 4216: RLE length 1392 shorter than 2176
  ERROR: wjet6 at 5432: RLE length 5488 shorter than 8448
  ERROR: sphere_CJ at 10096: RLE length 5488 shorter than 8448
  ERROR: cloudmasked at 12452: RLE length 5488 shorter than 8448
  ERROR: pointlight at 17234: RLE length 1392 shorter than 2176
  ERROR: smoke at 18570: RLE length 1392 shorter than 2176
  ERROR: coronaringa at 19784: RLE length 2744 shorter than 4224
  ERROR: gensplash at 22074: RLE length 5488 shorter than 8448
  ERROR: boatsplash at 26478: RLE length 5488 shorter than 8448
  ERROR: bubbles at 31306: RLE length 1392 shorter than 2176
  ERROR: wjet4 at 32536: RLE length 21872 shorter than 33280
  ERROR: carsplash_02 at 49036: RLE length 5488 shorter than 8448
  ERROR: splash_up at 53086: RLE length 696 shorter than 1088
  ERROR: collisionsmoke at 53524: RLE length 5488 shorter than 8448
  ERROR: beastie at 55960: pixel payload too short
  ERROR: wjet2 at 56344: RLE length 5488 shorter than 8448
  ERROR: wgush1 at 60952: RLE length 5488 shorter than 8448
  ERROR: gameleaf01_64 at 65388: RLE length 5488 shorter than 8448
  ERROR: cement at 68212: RLE length 1392 shorter than 2176
  ERROR: cardebris_05 at 69414: RLE length 1392 shorter than 2176
  ERROR: cardebris_04 at 70426: RLE length 1392 shorter than 2176
  ERROR: cardebris_03 at 71360: RLE length 1392 shorter than 2176
  ERROR: cardebris_02 at 72350: RLE length 1392 shorter than 2176
  ERROR: cardebris_01 at 73362: RLE length 1392 shorter than 2176
  ERROR: glassmall at 74420: RLE length 1392 shorter than 2176
  ERROR: waterspark_16 at 75386: RLE length 5488 shorter than 8448
  ERROR: bullethitsmoke1 at 79980: pixel payload too short
  ERROR: sphere at 85484: RLE length 5488 shorter than 8448
  ERROR: smoke4 at 90556: RLE length 696 shorter than 1088
  ERROR: bullethitsmoke at 91228: RLE length 5488 shorter than 8448
  ERROR: smoke5 at 95798: RLE length 696 shorter than 1088
  ERROR: bloodpool_64 at 96428: RLE length 5488 shorter than 8448
  ERROR: carfx1 at 99796: RLE length 1392 shorter than 2176
  ERROR: cloud1 at 100760: RLE length 2744 shorter than 4224
  ERROR: cloudhigh at 103156: RLE length 5488 shorter than 8448
  ERROR: coronaheadlightline at 107668: pixel payload too short
  ERROR: coronamoon at 107868: RLE length 2744 shorter than 4224
  ERROR: coronareflect at 110444: RLE length 2744 shorter than 4224
  ERROR: coronaringb at 111990: RLE length 2744 shorter than 4224
  ERROR: coronastar at 113872: RLE length 10936 shorter than 16640
  ERROR: finishFlag at 121712: pixel payload too short
  ERROR: handman at 121912: RLE length 2744 shorter than 4224
  ERROR: headlight at 124536: RLE length 2744 shorter than 4224
  ERROR: headlight1 at 126774: RLE length 2744 shorter than 4224
  ERROR: lamp_shad_64 at 128794: RLE length 5488 shorter than 8448
  ERROR: lamp_shad_64_dark at 133660: RLE length 5488 shorter than 8448
  ERROR: lockon at 138526: RLE length 5488 shorter than 8448
  ERROR: lockonFire at 141706: RLE length 1392 shorter than 2176
  ERROR: lunar at 142994: RLE length 1392 shorter than 2176
  ERROR: particleskid at 144034: pixel payload too short
  ERROR: roadsignfont at 145442: RLE length 22032 shorter than 32896
  ERROR: seabd32 at 160116: pixel payload too short
  ERROR: shad_bike at 160828: RLE length 5488 shorter than 8448
  ERROR: shad_bike_dark at 164924: RLE length 5488 shorter than 8448
  ERROR: shad_car at 169340: RLE length 5488 shorter than 8448
  ERROR: shad_car_dark at 172754: RLE length 5488 shorter than 8448
  ERROR: shad_exp at 175672: RLE length 696 shorter than 1088
  ERROR: shad_heli at 176332: RLE length 5488 shorter than 8448
  ERROR: shad_heli_dark at 180432: RLE length 5488 shorter than 8448
  ERROR: shad_ped at 185076: RLE length 1392 shorter than 2176
  ERROR: shad_ped_dark at 186380: RLE length 1392 shorter than 2176
  ERROR: shad_rcbaron at 187656: RLE length 1392 shorter than 2176
  ERROR: shad_rcbaron_dark at 188884: RLE length 1392 shorter than 2176
  ERROR: target256 at 190220: RLE length 5488 shorter than 8448
  ERROR: txgrassbig0 at 193146: RLE length 21904 shorter than 33024
  ERROR: txgrassbig1 at 211090: RLE length 21904 shorter than 33024
  ERROR: waterclear256 at 230006: pixel payload too short
  ERROR: waterwake at 251894: pixel payload too short
  ERROR: wincrack_32 at 257398: RLE length 1392 shorter than 2176
  ERROR: crosshair at 258580: RLE length 1392 shorter than 2176
  ERROR: mouse at 259760: RLE length 1392 shorter than 2176
  ERROR: arrow at 260758: RLE length 10960 shorter than 16640
  ERROR: radio_bounce at 265520: RLE length 10936 shorter than 16640
  ERROR: radio_KDST at 273022: RLE length 10936 shorter than 16640
  ERROR: radio_kjah at 280320: RLE length 10936 shorter than 16640
  ERROR: radio_krose at 289484: RLE length 10936 shorter than 16640
  ERROR: radio_mastersounds at 297842: RLE length 10936 shorter than 16640
  ERROR: radio_playback at 307610: RLE length 10936 shorter than 16640
  ERROR: radio_RADIOX at 314992: RLE length 10936 shorter than 16640
  ERROR: radio_RLS at 322166: RLE length 10936 shorter than 16640
  ERROR: radio_SFUR at 330616: RLE length 10936 shorter than 16640
  ERROR: radio_WCTR at 338064: RLE length 10936 shorter than 16640
  ERROR: radio_csr at 344834: RLE length 10936 shorter than 16640
  ERROR: radio_TPLAYER at 352812: RLE length 10936 shorter than 16640
  ERROR: map at 360668: RLE length 174776 shorter than 263168
  ERROR: arrow_hud at 534922: RLE length 5488 shorter than 8448
  ERROR: fist at 537912: RLE length 65536 shorter than 131072
  ERROR: radarRingPlane at 564066: RLE length 5488 shorter than 8448
  ERROR: radar_airYard at 565758: RLE length 4096 shorter than 8192
  ERROR: radar_ammugun at 569350: RLE length 4096 shorter than 8192
  ERROR: radar_barbers at 572146: RLE length 4096 shorter than 8192
  ERROR: radar_BIGSMOKE at 576114: RLE length 4096 shorter than 8192
  ERROR: radar_boatyard at 578914: RLE length 4096 shorter than 8192
  ERROR: radar_bulldozer at 582562: RLE length 4096 shorter than 8192
  ERROR: radar_burgerShot at 586226: RLE length 4096 shorter than 8192
  ERROR: radar_cash at 589358: RLE length 4096 shorter than 8192
  ERROR: radar_CATALINAPINK at 592422: RLE length 4096 shorter than 8192
  ERROR: radar_centre at 594598: RLE length 4096 shorter than 8192
  ERROR: radar_CESARVIAPANDO at 597594: RLE length 4096 shorter than 8192
  ERROR: radar_chicken at 600498: RLE length 4096 shorter than 8192
  ERROR: radar_CJ at 604018: RLE length 4096 shorter than 8192
  ERROR: radar_CRASH1 at 606864: RLE length 4096 shorter than 8192
  ERROR: radar_dateDisco at 609040: RLE length 4096 shorter than 8192
  ERROR: radar_dateDrink at 612440: RLE length 4096 shorter than 8192
  ERROR: radar_dateFood at 615460: RLE length 4096 shorter than 8192
  ERROR: radar_diner at 619230: RLE length 4096 shorter than 8192
  ERROR: radar_emmetGun at 622578: RLE length 4096 shorter than 8192
  ERROR: radar_enemyAttack at 625374: RLE length 4096 shorter than 8192
  ERROR: radar_fire at 628894: RLE length 4096 shorter than 8192
  ERROR: radar_Flag at 632296: RLE length 4096 shorter than 8192
  ERROR: radar_gangB at 635816: RLE length 4096 shorter than 8192
  ERROR: radar_gangG at 638942: RLE length 4096 shorter than 8192
  ERROR: radar_gangN at 642068: RLE length 4096 shorter than 8192
  ERROR: radar_gangP at 645194: RLE length 4096 shorter than 8192
  ERROR: radar_gangY at 648320: RLE length 4096 shorter than 8192
  ERROR: radar_girlfriend at 651446: RLE length 4096 shorter than 8192
  ERROR: radar_gym at 654654: RLE length 4096 shorter than 8192
  ERROR: radar_hostpital at 657638: RLE length 4096 shorter than 8192
  ERROR: radar_impound at 660046: RLE length 4096 shorter than 8192
  ERROR: radar_light at 663376: RLE length 4096 shorter than 8192
  ERROR: radar_LocoSyndicate at 666138: RLE length 4096 shorter than 8192
  ERROR: radar_MADDOG at 669676: RLE length 4096 shorter than 8192
  ERROR: radar_mafiaCasino at 672406: RLE length 4096 shorter than 8192
  ERROR: radar_MCSTRAP at 675562: RLE length 4096 shorter than 8192
  ERROR: radar_modGarage at 678212: RLE length 4096 shorter than 8192
  ERROR: radar_north at 680920: RLE length 4096 shorter than 8192
  ERROR: radar_OGLOC at 683832: RLE length 4096 shorter than 8192
  ERROR: radar_pizza at 686686: RLE length 4096 shorter than 8192
  ERROR: radar_police at 690048: RLE length 4096 shorter than 8192
  ERROR: radar_propertyG at 693466: RLE length 4096 shorter than 8192
  ERROR: radar_propertyR at 696904: RLE length 4096 shorter than 8192
  ERROR: radar_qmark at 700328: RLE length 4096 shorter than 8192
  ERROR: radar_race at 702768: RLE length 4096 shorter than 8192
  ERROR: radar_runway at 706252: RLE length 4096 shorter than 8192
  ERROR: radar_RYDER at 708530: RLE length 4096 shorter than 8192
  ERROR: radar_saveGame at 710658: RLE length 2048 shorter than 4096
  ERROR: radar_school at 711718: RLE length 4096 shorter than 8192
  ERROR: radar_spray at 714022: RLE length 4096 shorter than 8192
  ERROR: radar_SWEET at 717078: RLE length 4096 shorter than 8192
  ERROR: radar_tattoo at 719382: RLE length 4096 shorter than 8192
  ERROR: radar_THETRUTH at 722658: RLE length 4096 shorter than 8192
  ERROR: radar_TORENO at 725258: RLE length 4096 shorter than 8192
  ERROR: radar_TorenoRanch at 727412: RLE length 4096 shorter than 8192
  ERROR: radar_triads at 729566: RLE length 4096 shorter than 8192
  ERROR: radar_triadsCasino at 733002: RLE length 4096 shorter than 8192
  ERROR: radar_truck at 736460: RLE length 4096 shorter than 8192
  ERROR: radar_tshirt at 739686: RLE length 4096 shorter than 8192
  ERROR: radar_waypoint at 742752: RLE length 4096 shorter than 8192
  ERROR: radar_WOOZIE at 745692: RLE length 4096 shorter than 8192
  ERROR: radar_ZERO at 748466: RLE length 4096 shorter than 8192
  ERROR: siteM16 at 750450: RLE length 5488 shorter than 8448
  ERROR: siterocket at 752508: RLE length 1392 shorter than 2176
  ERROR: skipicon at 753156: RLE length 21872 shorter than 33280
  ERROR: radardisc at 763190: RLE length 5488 shorter than 8448
  ERROR: down at 765342: RLE length 21872 shorter than 33280
  ERROR: left at 777086: RLE length 21872 shorter than 33280
  ERROR: right at 788520: RLE length 21872 shorter than 33280
  ERROR: up at 803570: RLE length 21872 shorter than 33280
  ERROR: font1 at 817128: RLE length 1398128 shorter than 2101248
  ERROR: font2 at 1550416: RLE length 1398128 shorter than 2101248
  ERROR: gras07Si at 2220120: RLE length 10960 shorter than 16896
  ERROR: txgrass0_0 at 2230194: RLE length 5488 shorter than 8448
  ERROR: txgrass0_1 at 2235382: RLE length 5488 shorter than 8448
  ERROR: txgrass0_2 at 2240788: pixel payload too short
  ERROR: txgrass0_3 at 2246292: pixel payload too short
  ERROR: txgrass1_0 at 2251796: RLE length 5488 shorter than 8448
  ERROR: txgrass1_1 at 2257286: RLE length 5488 shorter than 8448
  ERROR: txgrass1_2 at 2262744: RLE length 5488 shorter than 8448
  ERROR: txgrass1_3 at 2268234: RLE length 5488 shorter than 8448
  ERROR: plateback1 at 2273384: pixel payload too short
  ERROR: plateback2 at 2274784: pixel payload too short
  ERROR: plateback3 at 2276184: pixel payload too short
  ERROR: platecharset at 2277584: RLE length 5512 shorter than 8256
  ERROR: vehicledash32 at 2280770: RLE length 1392 shorter than 2176
  ERROR: vehicleenvmap128 at 2282136: RLE length 10936 shorter than 16640
  ERROR: vehiclegeneric256 at 2292526: RLE length 43704 shorter than 66048
  ERROR: vehiclegrunge256 at 2325404: RLE length 43704 shorter than 66048
  ERROR: vehiclelights128 at 2358472: RLE length 10936 shorter than 16640
  ERROR: vehiclelightson128 at 2368160: RLE length 10936 shorter than 16640
  ERROR: vehiclepoldecals128 at 2377596: RLE length 21872 shorter than 33280
  ERROR: vehiclescratch64 at 2396534: RLE length 21872 shorter than 33280
  ERROR: vehicleshatter128 at 2412942: RLE length 87408 shorter than 132096
  ERROR: vehiclespecdot64 at 2492506: RLE length 43704 shorter than 66048
  ERROR: vehiclesteering128 at 2497670: RLE length 21872 shorter than 33280
  ERROR: vehicletyres128 at 2516670: RLE length 5480 shorter than 8320
  ERROR: xvehicleenv128 at 2521910: RLE length 10936 shorter than 16640
  ERROR: chit at 2523514: RLE length 5488 shorter than 8448
  ERROR: circle at 2525500: RLE length 1392 shorter than 2176
  ERROR: cring at 2526866: RLE length 21872 shorter than 33280
  ERROR: cross at 2537296: RLE length 1392 shorter than 2176
  ERROR: downl at 2538676: RLE length 21872 shorter than 33280
  ERROR: downr at 2552940: RLE length 21872 shorter than 33280
  ERROR: square at 2567172: RLE length 1392 shorter than 2176
  ERROR: triang at 2568524: RLE length 1392 shorter than 2176
  ERROR: upl at 2569890: RLE length 21872 shorter than 33280
  ERROR: upr at 2584172: RLE length 21872 shorter than 33280
  ERROR: bum1 at 2598440: RLE length 10936 shorter than 16640
  ERROR: bum2 at 2609114: RLE length 10936 shorter than 16640
  ERROR: cd10c at 2618530: RLE length 43728 shorter than 66048
  ERROR: cd10d at 2642546: RLE length 43728 shorter than 66048
  ERROR: cd10h at 2664512: RLE length 43728 shorter than 66048
  ERROR: cd10s at 2687680: RLE length 43728 shorter than 66048
  ERROR: cd11c at 2711140: RLE length 43728 shorter than 66048
  ERROR: cd11d at 2740226: RLE length 43728 shorter than 66048
  ERROR: cd11h at 2772682: RLE length 43728 shorter than 66048
  ERROR: cd11s at 2801216: RLE length 43728 shorter than 66048
  ERROR: cd12c at 2829586: RLE length 43728 shorter than 66048
  ERROR: cd12d at 2860166: RLE length 43728 shorter than 66048
  ERROR: cd12h at 2891244: RLE length 43728 shorter than 66048
  ERROR: cd12s at 2919942: RLE length 43728 shorter than 66048
  ERROR: cd13c at 2949646: RLE length 43728 shorter than 66048
  ERROR: cd13d at 2978310: RLE length 43728 shorter than 66048
  ERROR: cd13h at 3007616: RLE length 43728 shorter than 66048
  ERROR: cd13s at 3036538: RLE length 43728 shorter than 66048
  ERROR: cd1c at 3065040: RLE length 43728 shorter than 66048
  ERROR: cd1d at 3077650: RLE length 43728 shorter than 66048
  ERROR: cd1h at 3089594: RLE length 43728 shorter than 66048
  ERROR: cd1s at 3101548: RLE length 43728 shorter than 66048
  ERROR: cd2c at 3121244: RLE length 43728 shorter than 66048
  ERROR: cd2d at 3134484: RLE length 43728 shorter than 66048
  ERROR: cd2h at 3147610: RLE length 43728 shorter than 66048
  ERROR: cd2s at 3160832: RLE length 43728 shorter than 66048
  ERROR: cd3c at 3174192: RLE length 43728 shorter than 66048
  ERROR: cd3d at 3189070: RLE length 43728 shorter than 66048
  ERROR: cd3h at 3203288: RLE length 43728 shorter than 66048
  ERROR: cd3s at 3217824: RLE length 43728 shorter than 66048
  ERROR: cd4c at 3232708: RLE length 43728 shorter than 66048
  ERROR: cd4d at 3247730: RLE length 43728 shorter than 66048
  ERROR: cd4h at 3262184: RLE length 43728 shorter than 66048
  ERROR: cd4s at 3276542: RLE length 43728 shorter than 66048
  ERROR: cd5c at 3291442: RLE length 43728 shorter than 66048
  ERROR: cd5d at 3308056: RLE length 43728 shorter than 66048
  ERROR: cd5h at 3324024: RLE length 43728 shorter than 66048
  ERROR: cd5s at 3340374: RLE length 43728 shorter than 66048
  ERROR: cd6c at 3356990: RLE length 43728 shorter than 66048
  ERROR: cd6d at 3375174: RLE length 43728 shorter than 66048
  ERROR: cd6h at 3392414: RLE length 43728 shorter than 66048
  ERROR: cd6s at 3409806: RLE length 43728 shorter than 66048
  ERROR: cd7c at 3427764: RLE length 43728 shorter than 66048
  ERROR: cd7d at 3447338: RLE length 43728 shorter than 66048
  ERROR: cd7h at 3465308: RLE length 43728 shorter than 66048
  ERROR: cd7s at 3483930: RLE length 43728 shorter than 66048
  ERROR: cd8c at 3503030: RLE length 43728 shorter than 66048
  ERROR: cd8d at 3524294: RLE length 43728 shorter than 66048
  ERROR: cd8h at 3543954: RLE length 43728 shorter than 66048
  ERROR: cd8s at 3564306: RLE length 43728 shorter than 66048
  ERROR: cd9c at 3585286: RLE length 43728 shorter than 66048
  ERROR: cd9d at 3607964: RLE length 43728 shorter than 66048
  ERROR: cd9h at 3628770: RLE length 43728 shorter than 66048
  ERROR: cd9s at 3650368: RLE length 43728 shorter than 66048
  ERROR: cdback at 3672184: RLE length 43728 shorter than 66048
  ERROR: badchat at 3715404: pixel payload too short
  ERROR: dpad_64 at 3716812: RLE length 1392 shorter than 2176
  ERROR: dpad_lr at 3717494: RLE length 1392 shorter than 2176
  ERROR: goodcha at 3718112: pixel payload too short
  ERROR: thumbdn at 3719520: pixel payload too short
  ERROR: thumbup at 3720928: RLE length 1392 shorter than 2176
  ERROR: brboat at 3722322: RLE length 21872 shorter than 33280
  ERROR: brfly at 3742806: RLE length 21872 shorter than 33280
  ERROR: bronze at 3763116: RLE length 21872 shorter than 33280
  ERROR: goboat at 3783566: RLE length 21872 shorter than 33280
  ERROR: gold at 3804062: RLE length 21872 shorter than 33280
  ERROR: golfly at 3824572: RLE length 21872 shorter than 33280
  ERROR: naward at 3845088: RLE length 43728 shorter than 66560
  ERROR: nawtxt at 3874978: RLE length 21872 shorter than 33280
  ERROR: ribb at 3895148: RLE length 43728 shorter than 66560
  ERROR: ribbw at 3924806: RLE length 5488 shorter than 8448
  ERROR: silboat at 3930160: RLE length 21872 shorter than 33280
  ERROR: silfly at 3950736: RLE length 21872 shorter than 33280
  ERROR: silver at 3971266: RLE length 21872 shorter than 33280
  ERROR: tvbase at 3992082: RLE length 1398128 shorter than 2101248
  ERROR: tvcorn at 4561300: RLE length 87408 shorter than 132096
  ERROR: bee1 at 4580386: RLE length 5488 shorter than 8448
  ERROR: bee2 at 4584758: RLE length 5488 shorter than 8448
  ERROR: beea at 4589032: RLE length 5488 shorter than 8448
  ERROR: bumble at 4592652: RLE length 43728 shorter than 66560
  ERROR: exitw at 4636282: RLE length 8192 shorter than 16384
  ERROR: exity at 4641918: RLE length 8192 shorter than 16384
  ERROR: flwr at 4648828: RLE length 1392 shorter than 2176
  ERROR: flwra at 4650222: RLE length 1392 shorter than 2176
  ERROR: ghost at 4651294: RLE length 5488 shorter than 8448
  ERROR: hiscorew at 4656126: RLE length 4096 shorter than 8192
  ERROR: hiscorey at 4660124: RLE length 4096 shorter than 8192
  ERROR: hive at 4664162: RLE length 1392 shorter than 2176
  ERROR: hon at 4665272: RLE length 5488 shorter than 8448
  ERROR: leaf at 4670096: RLE length 5520 shorter than 8704
  ERROR: playw at 4675100: RLE length 8192 shorter than 16384
  ERROR: playy at 4680682: RLE length 8192 shorter than 16384
  ERROR: sky at 4687380: RLE length 10936 shorter than 16640
  ERROR: thorn at 4698264: RLE length 10960 shorter than 16896
  ERROR: timer at 4708510: RLE length 1392 shorter than 2176
  ERROR: tvl at 4709726: RLE length 87408 shorter than 132096
  ERROR: tvr at 4775184: RLE length 87408 shorter than 132096
  ERROR: explm01 at 4839796: RLE length 1392 shorter than 2176
  ERROR: explm02 at 4840706: RLE length 1392 shorter than 2176
  ERROR: explm03 at 4841680: RLE length 1392 shorter than 2176
  ERROR: explm04 at 4842670: RLE length 1392 shorter than 2176
  ERROR: explm05 at 4843792: RLE length 1392 shorter than 2176
  ERROR: explm06 at 4844974: RLE length 1392 shorter than 2176
  ERROR: explm07 at 4846172: RLE length 1392 shorter than 2176
  ERROR: explm08 at 4847370: RLE length 1392 shorter than 2176
  ERROR: explm09 at 4848614: RLE length 1392 shorter than 2176
  ERROR: explm10 at 4849844: RLE length 1392 shorter than 2176
  ERROR: explm11 at 4851026: RLE length 1392 shorter than 2176
  ERROR: explm12 at 4852192: RLE length 1392 shorter than 2176
  ERROR: force at 4853170: RLE length 2768 shorter than 4352
  ERROR: light at 4855614: RLE length 1392 shorter than 2176
  ERROR: ship at 4857008: RLE length 5488 shorter than 8448
  ERROR: ship2 at 4860870: pixel payload too short
  ERROR: ship3 at 4862278: pixel payload too short
  ERROR: shoot at 4863686: pixel payload too short
  ERROR: shpnorm at 4863814: RLE length 2768 shorter than 4352
  ERROR: shpwarp at 4866210: RLE length 2768 shorter than 4352
  ERROR: title at 4868574: RLE length 43728 shorter than 66560
  ERROR: warp at 4903120: pixel payload too short
  ERROR: bckgrnd at 4903504: RLE length 10952 shorter than 16896
  ERROR: bride1 at 4910862: pixel payload too short
  ERROR: bride2 at 4913646: RLE length 2768 shorter than 4352
  ERROR: bride3 at 4916220: RLE length 2768 shorter than 4352
  ERROR: bride4 at 4918570: RLE length 2768 shorter than 4352
  ERROR: bride5 at 4920792: RLE length 2768 shorter than 4352
  ERROR: bride6 at 4923030: RLE length 2768 shorter than 4352
  ERROR: bride7 at 4925318: RLE length 2768 shorter than 4352
  ERROR: bride8 at 4927574: RLE length 2768 shorter than 4352
  ERROR: bushes at 4929824: RLE length 10960 shorter than 16896
  ERROR: fen at 4940528: RLE length 21904 shorter than 33792
  ERROR: gride1 at 4947204: pixel payload too short
  ERROR: gride2 at 4949988: RLE length 2768 shorter than 4352
  ERROR: gride3 at 4952562: RLE length 2768 shorter than 4352
  ERROR: gride4 at 4954898: RLE length 2768 shorter than 4352
  ERROR: gride5 at 4957120: RLE length 2768 shorter than 4352
  ERROR: gride6 at 4959270: RLE length 2768 shorter than 4352
  ERROR: gride7 at 4961442: RLE length 2768 shorter than 4352
  ERROR: gride8 at 4963698: RLE length 2768 shorter than 4352
  ERROR: hrs1 at 4965948: RLE length 21872 shorter than 33280
  ERROR: hrs2 at 4985106: RLE length 21872 shorter than 33280
  ERROR: hrs3 at 4993802: RLE length 21872 shorter than 33280
  ERROR: hrs4 at 5002848: RLE length 21872 shorter than 33280
  ERROR: hrs5 at 5012394: RLE length 21872 shorter than 33280
  ERROR: hrs6 at 5021784: RLE length 21872 shorter than 33280
  ERROR: hrs7 at 5031736: RLE length 21872 shorter than 33280
  ERROR: hrs8 at 5041578: RLE length 21872 shorter than 33280
  ERROR: pole2 at 5050648: RLE length 87408 shorter than 132096
  ERROR: pride1 at 5123312: pixel payload too short
  ERROR: pride2 at 5126096: RLE length 2768 shorter than 4352
  ERROR: pride3 at 5128670: RLE length 2768 shorter than 4352
  ERROR: pride4 at 5131020: RLE length 2768 shorter than 4352
  ERROR: pride5 at 5133242: RLE length 2768 shorter than 4352
  ERROR: pride6 at 5135392: RLE length 2768 shorter than 4352
  ERROR: pride7 at 5137564: RLE length 2768 shorter than 4352
  ERROR: pride8 at 5139820: RLE length 2768 shorter than 4352
  ERROR: rride1 at 5142070: pixel payload too short
  ERROR: rride2 at 5144854: RLE length 2768 shorter than 4352
  ERROR: rride3 at 5147428: RLE length 2768 shorter than 4352
  ERROR: rride4 at 5149778: RLE length 2768 shorter than 4352
  ERROR: rride5 at 5152000: RLE length 2768 shorter than 4352
  ERROR: rride6 at 5154150: RLE length 2768 shorter than 4352
  ERROR: rride7 at 5156322: RLE length 2768 shorter than 4352
  ERROR: rride8 at 5158578: RLE length 2768 shorter than 4352
  ERROR: trees at 5160828: RLE length 87408 shorter than 132096
  ERROR: yride1 at 5246488: pixel payload too short
  ERROR: yride2 at 5249272: RLE length 2768 shorter than 4352
  ERROR: yride3 at 5251846: RLE length 2768 shorter than 4352
  ERROR: yride4 at 5254196: RLE length 2768 shorter than 4352
  ERROR: yride5 at 5256418: RLE length 2768 shorter than 4352
  ERROR: yride6 at 5258568: RLE length 2768 shorter than 4352
  ERROR: yride7 at 5260740: RLE length 2768 shorter than 4352
  ERROR: yride8 at 5262996: RLE length 2768 shorter than 4352
  ERROR: backbet at 5265246: RLE length 349552 shorter than 526336
  ERROR: addcoin at 5353950: RLE length 1384 shorter than 2176
  ERROR: backcyan at 5355338: pixel payload too short
  ERROR: backred at 5356050: pixel payload too short
  ERROR: deal at 5356762: RLE length 1384 shorter than 2176
  ERROR: holdmid at 5358144: RLE length 1384 shorter than 2176
  ERROR: holdoff at 5359520: RLE length 1384 shorter than 2176
  ERROR: holdon at 5360908: RLE length 1384 shorter than 2176
  ERROR: race00 at 5362290: RLE length 43704 shorter than 66048
  ERROR: race01 at 5404734: RLE length 43704 shorter than 66048
  ERROR: race02 at 5445766: RLE length 43704 shorter than 66048
  ERROR: race03 at 5487534: RLE length 43704 shorter than 66048
  ERROR: race04 at 5529346: RLE length 43704 shorter than 66048
  ERROR: race05 at 5571712: RLE length 43704 shorter than 66048
  ERROR: race06 at 5614354: RLE length 43704 shorter than 66048
  ERROR: race07 at 5657416: RLE length 43704 shorter than 66048
  ERROR: race08 at 5700282: RLE length 43704 shorter than 66048
  ERROR: race09 at 5743154: RLE length 43704 shorter than 66048
  ERROR: race10 at 5785244: RLE length 43704 shorter than 66048
  ERROR: race11 at 5827612: RLE length 43704 shorter than 66048
  ERROR: race12 at 5869678: RLE length 43704 shorter than 66048
  ERROR: race13 at 5910848: RLE length 43704 shorter than 66048
  ERROR: race14 at 5953498: RLE length 43704 shorter than 66048
  ERROR: race15 at 5996056: RLE length 43704 shorter than 66048
  ERROR: race16 at 6039464: RLE length 43704 shorter than 66048
  ERROR: race17 at 6082674: RLE length 43704 shorter than 66048
  ERROR: race18 at 6125794: RLE length 43704 shorter than 66048
  ERROR: race19 at 6168036: RLE length 43704 shorter than 66048
  ERROR: race20 at 6211208: RLE length 43704 shorter than 66048
  ERROR: race21 at 6254530: RLE length 43704 shorter than 66048
  ERROR: race22 at 6297944: RLE length 43704 shorter than 66048
  ERROR: race23 at 6341022: RLE length 43704 shorter than 66048
  ERROR: race24 at 6383466: RLE length 43704 shorter than 66048
  ERROR: roulbla at 6425742: RLE length 21872 shorter than 33280
  ERROR: roulgre at 6445896: RLE length 21872 shorter than 33280
  ERROR: roulred at 6466256: RLE length 21872 shorter than 33280
  ERROR: bstars at 6486410: RLE length 10936 shorter than 16640
  ERROR: cbarl at 6496370: pixel payload too short
  ERROR: cbarm at 6496570: pixel payload too short
  ERROR: cbarr at 6496770: pixel payload too short
  ERROR: ex1 at 6496970: RLE length 1392 shorter than 2176
  ERROR: ex2 at 6497944: RLE length 1392 shorter than 2176
  ERROR: ex3 at 6499126: RLE length 1392 shorter than 2176
  ERROR: ex4 at 6500370: RLE length 1392 shorter than 2176
  ERROR: fire at 6501536: pixel payload too short
  ERROR: fstar at 6501760: RLE length 21872 shorter than 33280
  ERROR: hbarl at 6520186: pixel payload too short
  ERROR: hbarm at 6520386: pixel payload too short
  ERROR: hbarr at 6520586: pixel payload too short
  ERROR: hi_a at 6520786: RLE length 8192 shorter than 16384
  ERROR: hi_b at 6524248: RLE length 4096 shorter than 8192
  ERROR: hi_c at 6527170: RLE length 8192 shorter than 16384
  ERROR: kami at 6531154: RLE length 21844 shorter than 33024
  ERROR: nmef at 6541284: pixel payload too short
  ERROR: pa at 6541508: pixel payload too short
  ERROR: pm2 at 6542916: pixel payload too short
  ERROR: pm3 at 6544324: RLE length 1392 shorter than 2176
  ERROR: ps1 at 6545718: RLE length 1392 shorter than 2176
  ERROR: ps2 at 6547112: pixel payload too short
  ERROR: ps3 at 6548520: RLE length 1392 shorter than 2176
  ERROR: ship_ld_shtr at 6549914: RLE length 5488 shorter than 8448
  ERROR: splsh at 6553776: RLE length 43728 shorter than 66560
  ERROR: ufo at 6588340: RLE length 5488 shorter than 8448
  ERROR: un_a at 6593500: RLE length 8192 shorter than 16384
  ERROR: un_b at 6596880: RLE length 4096 shorter than 8192
  ERROR: un_c at 6599788: RLE length 8192 shorter than 16384
  ERROR: bar1_o at 6603682: RLE length 21872 shorter than 33280
  ERROR: bar2_o at 6612210: RLE length 21872 shorter than 33280
  ERROR: bell at 6625596: RLE length 21872 shorter than 33280
  ERROR: cherry at 6636018: RLE length 5488 shorter than 8448
  ERROR: grapes at 6638886: RLE length 21872 shorter than 33280
  ERROR: r_69 at 6649368: RLE length 21872 shorter than 33280
  ERROR: backgnd at 6663426: RLE length 43704 shorter than 66048
  ERROR: black at 6707134: pixel payload too short
  ERROR: dark at 6707206: RLE length 1392 shorter than 2176
  ERROR: layer at 6708538: RLE length 87408 shorter than 132096
  ERROR: power at 6718730: pixel payload too short
  ERROR: rockshp at 6718818: RLE length 1392 shorter than 2176
  ERROR: shoot_LD_SPAC at 6720106: pixel payload too short
  ERROR: 10ls at 6720234: RLE length 2744 shorter than 4224
  ERROR: 10ls2 at 6721616: RLE length 2744 shorter than 4224
  ERROR: 10ls3 at 6723136: RLE length 2744 shorter than 4224
  ERROR: 10ls4 at 6725388: RLE length 2744 shorter than 4224
  ERROR: 10ls5 at 6727482: RLE length 2744 shorter than 4224
  ERROR: 10og at 6729254: RLE length 2744 shorter than 4224
  ERROR: 10weed at 6731368: RLE length 2744 shorter than 4224
  ERROR: 11dice at 6733168: RLE length 2744 shorter than 4224
  ERROR: 11dice2 at 6734928: RLE length 2744 shorter than 4224
  ERROR: 11ggift at 6736710: RLE length 2744 shorter than 4224
  ERROR: 11grov2 at 6737806: RLE length 2744 shorter than 4224
  ERROR: 11grov3 at 6739354: RLE length 2744 shorter than 4224
  ERROR: 11grove at 6741326: RLE length 2744 shorter than 4224
  ERROR: 11jail at 6742906: RLE length 2744 shorter than 4224
  ERROR: 12angel at 6744934: RLE length 2744 shorter than 4224
  ERROR: 12bndit at 6747242: RLE length 2744 shorter than 4224
  ERROR: 12cross at 6749218: RLE length 2744 shorter than 4224
  ERROR: 12dager at 6751246: RLE length 2744 shorter than 4224
  ERROR: 12maybr at 6752310: RLE length 2744 shorter than 4224
  ERROR: 12myfac at 6754022: RLE length 2744 shorter than 4224
  ERROR: 4rip at 6755734: RLE length 2744 shorter than 4224
  ERROR: 4spider at 6757080: RLE length 2744 shorter than 4224
  ERROR: 4weed at 6758590: RLE length 2744 shorter than 4224
  ERROR: 5cross at 6760460: RLE length 2744 shorter than 4224
  ERROR: 5cross2 at 6762008: RLE length 2744 shorter than 4224
  ERROR: 5cross3 at 6764098: RLE length 2744 shorter than 4224
  ERROR: 5gun at 6766152: RLE length 2744 shorter than 4224
  ERROR: 6africa at 6767444: RLE length 2744 shorter than 4224
  ERROR: 6aztec at 6769252: RLE length 2744 shorter than 4224
  ERROR: 6clown at 6771092: RLE length 2744 shorter than 4224
  ERROR: 6crown at 6773004: RLE length 2744 shorter than 4224
  ERROR: 7cross at 6775048: RLE length 2744 shorter than 4224
  ERROR: 7cross2 at 6776176: RLE length 2744 shorter than 4224
  ERROR: 7cross3 at 6777602: RLE length 2744 shorter than 4224
  ERROR: 7mary at 6778912: RLE length 2744 shorter than 4224
  ERROR: 8gun at 6780488: RLE length 2744 shorter than 4224
  ERROR: 8poker at 6781314: RLE length 2744 shorter than 4224
  ERROR: 8sa at 6782754: RLE length 2744 shorter than 4224
  ERROR: 8sa2 at 6784458: RLE length 2744 shorter than 4224
  ERROR: 8sa3 at 6785898: RLE length 2744 shorter than 4224
  ERROR: 8santos at 6787026: RLE length 2744 shorter than 4224
  ERROR: 8westsd at 6788366: RLE length 2744 shorter than 4224
  ERROR: 9bullt at 6789376: RLE length 2744 shorter than 4224
  ERROR: 9crown at 6790414: RLE length 2744 shorter than 4224
  ERROR: 9gun at 6792298: RLE length 2744 shorter than 4224
  ERROR: 9gun2 at 6793696: RLE length 2744 shorter than 4224
  ERROR: 9homby at 6795120: RLE length 2744 shorter than 4224
  ERROR: 9rasta at 6796198: RLE length 2744 shorter than 4224
  ERROR: splash1 at 6797898: RLE length 87400 shorter than 132096
  ERROR: splash2 at 6839322: RLE length 87400 shorter than 132096
  ERROR: healthlc at 6926430: pixel payload too short
  ERROR: dualitylc at 6926518: RLE length 21864 shorter than 33280
  ERROR: thrust at 6932918: pixel payload too short
  ERROR: Taptap_note at 6934326: RLE length 21872 shorter than 33280
  ERROR: Taptap_button at 6945370: RLE length 21872 shorter than 33280
  ERROR: Taptap_bar at 6962104: RLE length 2744 shorter than 4224
  ERROR: airlogo at 6962646: RLE length 21864 shorter than 33280
  ERROR: butna at 6974904: RLE length 10952 shorter than 16896
  ERROR: butnao at 6985672: RLE length 10960 shorter than 16896
  ERROR: butnb at 6995518: RLE length 10960 shorter than 16896
  ERROR: butnbo at 7005396: RLE length 5488 shorter than 8448
  ERROR: butnc at 7009670: RLE length 5488 shorter than 8448
  ERROR: ball at 7013366: RLE length 21872 shorter than 33280
  ERROR: nib at 7024420: RLE length 1392 shorter than 2176
  ERROR: bronze_bike at 7025510: RLE length 21872 shorter than 33280
  ERROR: silver_bike at 7046604: RLE length 21872 shorter than 33280
  ERROR: gold_bike at 7067700: RLE length 21872 shorter than 33280
  ERROR: dance_bg at 7088714: RLE length 87440 shorter than 133120
  ERROR: pokerbg at 7119542: RLE length 174776 shorter than 263168
  ERROR: racingscreenbg at 7284938: RLE length 349552 shorter than 526336
  ERROR: racingheader at 7301620: RLE length 21904 shorter than 33792
  ERROR: riderdot at 7305510: RLE length 5488 shorter than 8448
  ERROR: goldrim at 7309488: RLE length 1392 shorter than 2176
  ERROR: greenbg at 7309804: RLE length 43704 shorter than 66048
  ERROR: racetop at 7353512: RLE length 87440 shorter than 133120
  ERROR: racebottom at 7367954: RLE length 87440 shorter than 133120
  ERROR: cabcorn at 7389864: RLE length 349552 shorter than 526336
  ERROR: accelerate at 7522666: RLE length 87408 shorter than 132096
  ERROR: rightB at 7559168: RLE length 21872 shorter than 33280
  ERROR: upy at 7572614: RLE length 21872 shorter than 33280
  ERROR: downa at 7585296: RLE length 21872 shorter than 33280
  ERROR: leftx at 7598488: RLE length 21872 shorter than 33280
  ERROR: rightb at 7612132: RLE length 21872 shorter than 33280
  WARNING: carpback TXT height 4 != DAT 9
  WARNING: carplate TXT height 4 != DAT 9
  WARNING: white TXT height 4 != DAT 9
  WARNING: blkdot TXT height 4 != DAT 9
  WARNING: blue TXT height 4 != DAT 9
- txd.etc: passed; records=539; encodings={'DXT5': 385, 'DXT1': 153, 'RGBA8888': 1}; TMB=ok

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
- gta_int.etc: banniswd_int at 2296140: RLE length 5440 shorter than 5456
- gta_int.etc: black64_genintwarehsint3 at 2985230: RLE length 5424 shorter than 5456
- gta_int.etc: shadow_wuzi_blak at 11689304: RLE length 4080 shorter than 5456
- menu.dxt: mobilesc0 at 4325356: RLE length 2457588 shorter than 2457600
- menu.etc: mobilesc0 at 5610850: RLE length 2457588 shorter than 2457600
- menu.pvr: mobilesc0 at 5610850: RLE length 2457588 shorter than 2457600
- samp.dxt: barbedwire1 at 2252142: RLE length 21824 shorter than 21840
- samp.dxt: fencekb_64h at 7397304: RLE length 5424 shorter than 5456
- samp.dxt: invisible at 9957804: RLE length 1024 shorter than 1360
- samp.dxt: MaterialText1 at 10703182: RLE length 4096 shorter than 5456
- samp.dxt: metalfence3 at 11067924: RLE length 21760 shorter than 21840
- samp.etc: Aascaff128 at 1284912: RLE length 43684 shorter than 43690
- samp.etc: ah_utilbor1 at 1911654: RLE length 43688 shorter than 43690
- samp.etc: arrow-1-edge at 2221994: RLE length 680 shorter than 682
- samp.etc: arrowedges1 at 2231080: RLE length 10920 shorter than 10922
- samp.etc: arrows3 at 2253950: RLE length 10920 shorter than 10922
- samp.etc: bandanacheese at 2751984: RLE length 43688 shorter than 43690
- samp.etc: bandanacloth5 at 2919416: RLE length 43688 shorter than 43690
- samp.etc: bandanaflag at 3023988: RLE length 10920 shorter than 10922
- samp.etc: bandanaskull at 3207960: RLE length 10920 shorter than 10922
- samp.etc: barbedwire1 at 3455656: RLE length 43648 shorter than 43690
- samp.etc: BeachSide-Sign at 3635668: RLE length 43692 shorter than 43694
- samp.etc: beretblk at 3733714: RLE length 680 shorter than 682
- samp.etc: beretred at 3758446: RLE length 680 shorter than 682
- samp.etc: Black at 3815692: RLE length 2728 shorter than 2730
- samp.etc: black32 at 3815726: RLE length 2728 shorter than 2730
- samp.etc: blue at 3900322: RLE length 2728 shorter than 2730
- samp.etc: blue-512x512 at 3900356: RLE length 174760 shorter than 174762
- samp.etc: bowler at 4245256: RLE length 10920 shorter than 10922
- samp.etc: bowlerblue at 4245374: RLE length 10920 shorter than 10922
- samp.etc: bowlergang at 4247288: RLE length 10920 shorter than 10922
- samp.etc: bowleryellow at 4266086: RLE length 10920 shorter than 10922
- samp.etc: Bunting at 4507528: RLE length 87360 shorter than 87382
- samp.etc: burglry_wall3 at 4579432: RLE length 43688 shorter than 43690
- samp.etc: capknitgrn at 5130236: RLE length 10924 shorter than 10926
- samp.etc: cardboard4 at 5175912: RLE length 43688 shorter than 43690
- samp.etc: cardboard4-21 at 5318374: RLE length 43688 shorter than 43690
- samp.etc: carpet13-256x256 at 5858938: RLE length 174760 shorter than 174762
- samp.etc: CeilingTiles3-128x128 at 6753778: RLE length 43688 shorter than 43690
- samp.etc: CigarettePack1 at 7009080: RLE length 43688 shorter than 43690
- samp.etc: CopHolster1 at 8356556: RLE length 5460 shorter than 5462
- samp.etc: cowboy at 8358018: RLE length 21844 shorter than 21846
- samp.etc: cowboyhat3 at 8537508: RLE length 174760 shorter than 174762
- samp.etc: darkblue at 10146258: RLE length 2728 shorter than 2730
- samp.etc: des_bullheid at 10379590: RLE length 10920 shorter than 10922
- samp.etc: dt_officflr2 at 10914300: RLE length 10920 shorter than 10922
- samp.etc: duskyred_64 at 11080624: RLE length 10920 shorter than 10922
- samp.etc: emergencylights64 at 11289780: RLE length 10920 shorter than 10922
- samp.etc: enexmarker1-2 at 11304226: RLE length 2728 shorter than 2730
- samp.etc: enexmarker4-2 at 11304260: RLE length 2728 shorter than 2730
- samp.etc: enexmarker4-3 at 11304294: RLE length 2728 shorter than 2730
- samp.etc: enexmarker4-4 at 11304328: RLE length 2728 shorter than 2730
- samp.etc: faglite at 11373098: RLE length 10924 shorter than 10926
- samp.etc: fencekb_64h at 11381660: RLE length 10920 shorter than 10922
- samp.etc: fire_esc_fence at 11484116: RLE length 10920 shorter than 10922
- samp.etc: Fish1 at 11539314: RLE length 21840 shorter than 21846
- samp.etc: floormetal1 at 11552630: RLE length 43688 shorter than 43690
- samp.etc: frontyard at 11996582: RLE length 43680 shorter than 43690
- samp.etc: gen_chrome at 12271950: RLE length 43688 shorter than 43690
- samp.etc: glassestype25map at 12885312: RLE length 5456 shorter than 5462
- samp.etc: glassestype26map at 12888918: RLE length 5456 shorter than 5462
- samp.etc: glassestype28map at 12896024: RLE length 5456 shorter than 5462
- samp.etc: glassestype29map at 12898418: RLE length 5456 shorter than 5462
- samp.etc: glassestype30map at 12901858: RLE length 5456 shorter than 5462
- samp.etc: grassdry_128HV at 13089536: RLE length 43688 shorter than 43690
- samp.etc: green at 13216982: RLE length 2728 shorter than 2730
- samp.etc: green-2 at 13217016: RLE length 2728 shorter than 2730
- samp.etc: grey at 13256098: RLE length 2728 shorter than 2730
- samp.etc: grey-10-percent at 13299228: RLE length 2728 shorter than 2730
- samp.etc: grey-20-percent at 13299262: RLE length 2728 shorter than 2730
- samp.etc: grey-30-percent at 13299296: RLE length 2728 shorter than 2730
- samp.etc: grey-40-percent at 13299330: RLE length 2728 shorter than 2730
- samp.etc: grey-60-percent at 13299364: RLE length 2728 shorter than 2730
- samp.etc: grey-70-percent at 13299398: RLE length 2728 shorter than 2730
- samp.etc: grey-80-percent at 13299432: RLE length 2728 shorter than 2730
- samp.etc: grey-90-percent at 13299466: RLE length 2728 shorter than 2730
- samp.etc: grey-93-percent at 13299500: RLE length 2728 shorter than 2730
- samp.etc: grey-95-percent at 13299534: RLE length 2728 shorter than 2730
- samp.etc: HandcuffsBlack1 at 14445982: RLE length 43688 shorter than 43690
- samp.etc: hatmancblk at 14539776: RLE length 168 shorter than 170
- samp.etc: hatmap1 at 14542350: RLE length 43688 shorter than 43690
- samp.etc: hatmap2 at 14567978: RLE length 43688 shorter than 43690
- samp.etc: hockeymask at 15073940: RLE length 10920 shorter than 10922
- samp.etc: hockeymask2 at 15076980: RLE length 10920 shorter than 10922
- samp.etc: hockeymask3 at 15080148: RLE length 10920 shorter than 10922
- samp.etc: invisible at 15226954: RLE length 2728 shorter than 2730
- samp.etc: LaptopSAMP1 at 15526726: RLE length 43688 shorter than 43690
- samp.etc: laserbeam-2-64x64 at 15614838: RLE length 10920 shorter than 10922
- samp.etc: laserbeam-3-64x64 at 15614920: RLE length 10920 shorter than 10922
- samp.etc: laserbeam-4-64x64 at 15615002: RLE length 10920 shorter than 10922
- samp.etc: laserbeam-5-64x64 at 15615084: RLE length 10920 shorter than 10922
- samp.etc: laserbeam-6-64x64 at 15615166: RLE length 10920 shorter than 10922
- samp.etc: laserbeam64x64 at 15615248: RLE length 10920 shorter than 10922
- samp.etc: LegHam1 at 15839942: RLE length 43688 shorter than 43690
- samp.etc: lightblue at 15931798: RLE length 2728 shorter than 2730
- samp.etc: LightSwitch2 at 15986048: RLE length 10920 shorter than 10922
- samp.etc: LightSwitch3 at 15988828: RLE length 43688 shorter than 43690
- samp.etc: lime at 16013192: RLE length 2728 shorter than 2730
- samp.etc: lsmall_window01 at 16105710: RLE length 680 shorter than 682
- samp.etc: mapicon8 at 16243132: RLE length 680 shorter than 682
- samp.etc: mapicon9 at 16243612: RLE length 680 shorter than 682
- samp.etc: mapicon12 at 16245278: RLE length 680 shorter than 682
- samp.etc: mapicon34 at 16259516: RLE length 680 shorter than 682
- samp.etc: mapicon37 at 16261144: RLE length 680 shorter than 682
- samp.etc: mapicon38 at 16261698: RLE length 680 shorter than 682
- samp.etc: mapicon39 at 16262256: RLE length 680 shorter than 682
- samp.etc: mapicon40 at 16262792: RLE length 680 shorter than 682
- samp.etc: mapicon41 at 16263152: RLE length 680 shorter than 682
- samp.etc: mapicon46 at 16265164: RLE length 680 shorter than 682
- samp.etc: mapicon49 at 16266420: RLE length 680 shorter than 682
- samp.etc: mapicon50 at 16266712: RLE length 680 shorter than 682
- samp.etc: mapicon63 at 16271472: RLE length 680 shorter than 682
- samp.etc: MaterialText1 at 16324326: RLE length 10920 shorter than 10922
- samp.etc: metalfence3 at 16907226: RLE length 43688 shorter than 43690
- samp.etc: metpat64 at 17454532: RLE length 10920 shorter than 10922
- samp.etc: MicrophoneStand1 at 17478254: RLE length 21824 shorter than 21854
- samp.etc: mobilephone3-3 at 17664468: RLE length 10920 shorter than 10922
- samp.etc: mobilephone4-1 at 17671020: RLE length 10920 shorter than 10922
- samp.etc: mobilephone4-3 at 17684574: RLE length 10920 shorter than 10922
- samp.etc: mobilephone8-1 at 17754886: RLE length 10920 shorter than 10922
- samp.etc: mobilephone8-3 at 17765992: RLE length 10920 shorter than 10922
- samp.etc: mp_bobbie_pompom at 17851556: RLE length 43688 shorter than 43690
- samp.etc: mp_burn_ceiling at 17977238: RLE length 174760 shorter than 174762
- samp.etc: mp_cloth_wall at 18410840: RLE length 43688 shorter than 43690
- samp.etc: NoParkingSignR at 20062016: RLE length 21844 shorter than 21846
- samp.etc: orange at 20367968: RLE length 2728 shorter than 2730
- samp.etc: pagermap1 at 20482834: RLE length 174760 shorter than 174762
- samp.etc: plastic5-small at 21128620: RLE length 2728 shorter than 2730
- samp.etc: policeglasses1 at 21354638: RLE length 174760 shorter than 174762
- samp.etc: policeglasses2 at 21376842: RLE length 174760 shorter than 174762
- samp.etc: policeglasses3 at 21404510: RLE length 174760 shorter than 174762
- samp.etc: red at 22054056: RLE length 2728 shorter than 2730
- samp.etc: red-2 at 22054090: RLE length 2728 shorter than 2730
- samp.etc: red-2-2 at 22054124: RLE length 2728 shorter than 2730
- samp.etc: red-3 at 22054158: RLE length 2728 shorter than 2730
- samp.etc: red-4 at 22054192: RLE length 2728 shorter than 2730
- samp.etc: red-512x512 at 22093122: RLE length 174760 shorter than 174762
- samp.etc: redlaser at 22275308: RLE length 2728 shorter than 2730
- samp.etc: redrailing at 22275342: RLE length 10920 shorter than 10922
- samp.etc: RoadClosedSign at 22390456: RLE length 43688 shorter than 43690
- samp.etc: RoadWorkZoneSign at 23102148: RLE length 10920 shorter than 10922
- samp.etc: RoadWorkZoneSign2 at 23107696: RLE length 10920 shorter than 10922
- samp.etc: rodpole2 at 23325438: RLE length 2728 shorter than 2730
- samp.etc: SAMPBlack at 23443264: RLE length 2728 shorter than 2730
- samp.etc: SAMPLCDTV1Screen at 23495332: RLE length 680 shorter than 682
- samp.etc: samporange at 23495354: RLE length 2728 shorter than 2730
- samp.etc: samppicture2 at 23560806: RLE length 43692 shorter than 43694
- samp.etc: samppicture4 at 23657906: RLE length 87380 shorter than 87382
- samp.etc: SAMPWhite at 23706152: RLE length 2728 shorter than 2730
- samp.etc: sanwel4 at 23813750: RLE length 5460 shorter than 5462
- samp.etc: scarf01 at 23823364: RLE length 1360 shorter than 1366
- samp.etc: shop_floor1 at 24137388: RLE length 43688 shorter than 43690
- samp.etc: sillyhelmet2 at 24234172: RLE length 10920 shorter than 10922
- samp.etc: Smileyface1 at 24628672: RLE length 1364 shorter than 1366
- samp.etc: Smileyface2 at 24628700: RLE length 174760 shorter than 174762
- samp.etc: SMYST at 24664572: RLE length 87380 shorter than 87382
- samp.etc: SpeedLimit5Sign at 24947454: RLE length 21844 shorter than 21846
- samp.etc: SpeedLimit15Sign at 24968244: RLE length 21844 shorter than 21846
- samp.etc: SpeedLimit25Sign at 24990644: RLE length 21844 shorter than 21846
- samp.etc: SpeedLimit35Sign at 25013108: RLE length 21844 shorter than 21846
- samp.etc: SpeedLimit55Sign at 25058012: RLE length 21844 shorter than 21846
- samp.etc: SpeedLimitBlankSign at 25069096: RLE length 21844 shorter than 21846
- samp.etc: stonewalltile1-3 at 25515614: RLE length 43688 shorter than 43690
- samp.etc: taxi03 at 26240702: RLE length 5456 shorter than 5462
- samp.etc: temple at 26287300: RLE length 43676 shorter than 43690
- samp.etc: Tomato1 at 26442428: RLE length 43688 shorter than 43690
- samp.etc: tophat01 at 26688674: RLE length 43688 shorter than 43690
- samp.etc: tophat02 at 26710436: RLE length 43688 shorter than 43690
- samp.etc: TrafficCamera at 26747458: RLE length 10920 shorter than 10922
- samp.etc: truchettiling3-4 at 26759048: RLE length 10920 shorter than 10922
- samp.etc: vagos at 26936686: RLE length 43672 shorter than 43690
- samp.etc: white-512x512 at 28800836: RLE length 174760 shorter than 174762
- samp.etc: whitephone at 28870402: RLE length 10920 shorter than 10922
- samp.etc: wrappingpaper1 at 29266036: RLE length 43688 shorter than 43690
- samp.etc: wrappingpaper4-2 at 29305278: RLE length 43688 shorter than 43690
- samp.etc: wrappingpaper20 at 29385372: RLE length 43688 shorter than 43690
- samp.etc: yellow at 31828182: RLE length 2728 shorter than 2730
- samp.etc: mp_burn_ceiling2 at 32594884: RLE length 43688 shorter than 43690
- samp.etc: stonewalltile1-33 at 32832074: RLE length 174740 shorter than 174762
- samp.unc: TOC offsets 1538 != TXT rows 1543
- samp.unc: Aascaff128 at 1284912: RLE length 43684 shorter than 43690
- samp.unc: ah_utilbor1 at 1911654: RLE length 43688 shorter than 43690
- samp.unc: arrow-1-edge at 2221994: RLE length 680 shorter than 682
- samp.unc: arrowedges1 at 2231080: RLE length 10920 shorter than 10922
- samp.unc: arrows3 at 2253950: RLE length 10920 shorter than 10922
- samp.unc: bandanacheese at 2751984: RLE length 43688 shorter than 43690
- samp.unc: bandanacloth5 at 2919416: RLE length 43688 shorter than 43690
- samp.unc: bandanaflag at 3023988: RLE length 10920 shorter than 10922
- samp.unc: bandanaskull at 3207960: RLE length 10920 shorter than 10922
- samp.unc: barbedwire1 at 3455656: RLE length 43648 shorter than 43690
- samp.unc: BeachSide-Sign at 3635668: RLE length 43692 shorter than 43694
- samp.unc: beretblk at 3733714: RLE length 680 shorter than 682
- samp.unc: beretred at 3758446: RLE length 680 shorter than 682
- samp.unc: Black at 3815692: RLE length 2728 shorter than 2730
- samp.unc: black32 at 3815726: RLE length 2728 shorter than 2730
- samp.unc: blue at 3900322: RLE length 2728 shorter than 2730
- samp.unc: blue-512x512 at 3900356: RLE length 174760 shorter than 174762
- samp.unc: bowler at 4245256: RLE length 10920 shorter than 10922
- samp.unc: bowlerblue at 4245374: RLE length 10920 shorter than 10922
- samp.unc: bowlergang at 4247288: RLE length 10920 shorter than 10922
- samp.unc: bowleryellow at 4266086: RLE length 10920 shorter than 10922
- samp.unc: Bunting at 4507528: RLE length 87360 shorter than 87382
- samp.unc: burglry_wall3 at 4579432: RLE length 43688 shorter than 43690
- samp.unc: capknitgrn at 5130236: RLE length 10924 shorter than 10926
- samp.unc: cardboard4 at 5175912: RLE length 43688 shorter than 43690
- samp.unc: cardboard4-21 at 5318374: RLE length 43688 shorter than 43690
- samp.unc: carpet13-256x256 at 5858938: RLE length 174760 shorter than 174762
- samp.unc: CeilingTiles3-128x128 at 6753778: RLE length 43688 shorter than 43690
- samp.unc: CigarettePack1 at 7009080: RLE length 43688 shorter than 43690
- samp.unc: CopHolster1 at 8356556: RLE length 5460 shorter than 5462
- samp.unc: cowboy at 8358018: RLE length 21844 shorter than 21846
- samp.unc: cowboyhat3 at 8537508: RLE length 174760 shorter than 174762
- samp.unc: darkblue at 10146258: RLE length 2728 shorter than 2730
- samp.unc: des_bullheid at 10379590: RLE length 10920 shorter than 10922
- samp.unc: dt_officflr2 at 10914300: RLE length 10920 shorter than 10922
- samp.unc: duskyred_64 at 11080624: RLE length 10920 shorter than 10922
- samp.unc: emergencylights64 at 11289780: RLE length 10920 shorter than 10922
- samp.unc: enexmarker1-2 at 11304226: RLE length 2728 shorter than 2730
- samp.unc: enexmarker4-2 at 11304260: RLE length 2728 shorter than 2730
- samp.unc: enexmarker4-3 at 11304294: RLE length 2728 shorter than 2730
- samp.unc: enexmarker4-4 at 11304328: RLE length 2728 shorter than 2730
- samp.unc: faglite at 11373098: RLE length 10924 shorter than 10926
- samp.unc: fencekb_64h at 11381660: RLE length 10920 shorter than 10922
- samp.unc: fire_esc_fence at 11484116: RLE length 10920 shorter than 10922
- samp.unc: Fish1 at 11539314: RLE length 21840 shorter than 21846
- samp.unc: floormetal1 at 11552630: RLE length 43688 shorter than 43690
- samp.unc: frontyard at 11996582: RLE length 43680 shorter than 43690
- samp.unc: gen_chrome at 12271950: RLE length 43688 shorter than 43690
- samp.unc: glassestype25map at 12885312: RLE length 5456 shorter than 5462
- samp.unc: glassestype26map at 12888918: RLE length 5456 shorter than 5462
- samp.unc: glassestype28map at 12896024: RLE length 5456 shorter than 5462
- samp.unc: glassestype29map at 12898418: RLE length 5456 shorter than 5462
- samp.unc: glassestype30map at 12901858: RLE length 5456 shorter than 5462
- samp.unc: grassdry_128HV at 13089536: RLE length 43688 shorter than 43690
- samp.unc: green at 13216982: RLE length 2728 shorter than 2730
- samp.unc: green-2 at 13217016: RLE length 2728 shorter than 2730
- samp.unc: grey at 13256098: RLE length 2728 shorter than 2730
- samp.unc: grey-10-percent at 13299228: RLE length 2728 shorter than 2730
- samp.unc: grey-20-percent at 13299262: RLE length 2728 shorter than 2730
- samp.unc: grey-30-percent at 13299296: RLE length 2728 shorter than 2730
- samp.unc: grey-40-percent at 13299330: RLE length 2728 shorter than 2730
- samp.unc: grey-60-percent at 13299364: RLE length 2728 shorter than 2730
- samp.unc: grey-70-percent at 13299398: RLE length 2728 shorter than 2730
- samp.unc: grey-80-percent at 13299432: RLE length 2728 shorter than 2730
- samp.unc: grey-90-percent at 13299466: RLE length 2728 shorter than 2730
- samp.unc: grey-93-percent at 13299500: RLE length 2728 shorter than 2730
- samp.unc: grey-95-percent at 13299534: RLE length 2728 shorter than 2730
- samp.unc: HandcuffsBlack1 at 14445982: RLE length 43688 shorter than 43690
- samp.unc: hatmancblk at 14539776: RLE length 168 shorter than 170
- samp.unc: hatmap1 at 14542350: RLE length 43688 shorter than 43690
- samp.unc: hatmap2 at 14567978: RLE length 43688 shorter than 43690
- samp.unc: hockeymask at 15073940: RLE length 10920 shorter than 10922
- samp.unc: hockeymask2 at 15076980: RLE length 10920 shorter than 10922
- samp.unc: hockeymask3 at 15080148: RLE length 10920 shorter than 10922
- samp.unc: invisible at 15226954: RLE length 2728 shorter than 2730
- samp.unc: LaptopSAMP1 at 15526726: RLE length 43688 shorter than 43690
- samp.unc: laserbeam-2-64x64 at 15614838: RLE length 10920 shorter than 10922
- samp.unc: laserbeam-3-64x64 at 15614920: RLE length 10920 shorter than 10922
- samp.unc: laserbeam-4-64x64 at 15615002: RLE length 10920 shorter than 10922
- samp.unc: laserbeam-5-64x64 at 15615084: RLE length 10920 shorter than 10922
- samp.unc: laserbeam-6-64x64 at 15615166: RLE length 10920 shorter than 10922
- samp.unc: laserbeam64x64 at 15615248: RLE length 10920 shorter than 10922
- samp.unc: LegHam1 at 15839942: RLE length 43688 shorter than 43690
- samp.unc: lightblue at 15931798: RLE length 2728 shorter than 2730
- samp.unc: LightSwitch2 at 15986048: RLE length 10920 shorter than 10922
- samp.unc: LightSwitch3 at 15988828: RLE length 43688 shorter than 43690
- samp.unc: lime at 16013192: RLE length 2728 shorter than 2730
- samp.unc: lsmall_window01 at 16105710: RLE length 680 shorter than 682
- samp.unc: mapicon8 at 16243132: RLE length 680 shorter than 682
- samp.unc: mapicon9 at 16243612: RLE length 680 shorter than 682
- samp.unc: mapicon12 at 16245278: RLE length 680 shorter than 682
- samp.unc: mapicon34 at 16259516: RLE length 680 shorter than 682
- samp.unc: mapicon37 at 16261144: RLE length 680 shorter than 682
- samp.unc: mapicon38 at 16261698: RLE length 680 shorter than 682
- samp.unc: mapicon39 at 16262256: RLE length 680 shorter than 682
- samp.unc: mapicon40 at 16262792: RLE length 680 shorter than 682
- samp.unc: mapicon41 at 16263152: RLE length 680 shorter than 682
- samp.unc: mapicon46 at 16265164: RLE length 680 shorter than 682
- samp.unc: mapicon49 at 16266420: RLE length 680 shorter than 682
- samp.unc: mapicon50 at 16266712: RLE length 680 shorter than 682
- samp.unc: mapicon63 at 16271472: RLE length 680 shorter than 682
- samp.unc: MaterialText1 at 16324326: RLE length 10920 shorter than 10922
- samp.unc: metalfence3 at 16907226: RLE length 43688 shorter than 43690
- samp.unc: metpat64 at 17454532: RLE length 10920 shorter than 10922
- samp.unc: MicrophoneStand1 at 17478254: RLE length 21824 shorter than 21854
- samp.unc: mobilephone3-3 at 17664468: RLE length 10920 shorter than 10922
- samp.unc: mobilephone4-1 at 17671020: RLE length 10920 shorter than 10922
- samp.unc: mobilephone4-3 at 17684574: RLE length 10920 shorter than 10922
- samp.unc: mobilephone8-1 at 17754886: RLE length 10920 shorter than 10922
- samp.unc: mobilephone8-3 at 17765992: RLE length 10920 shorter than 10922
- samp.unc: mp_bobbie_pompom at 17851556: RLE length 43688 shorter than 43690
- samp.unc: mp_burn_ceiling at 17977238: RLE length 174760 shorter than 174762
- samp.unc: mp_cloth_wall at 18410840: RLE length 43688 shorter than 43690
- samp.unc: NoParkingSignR at 20062016: RLE length 21844 shorter than 21846
- samp.unc: orange at 20367968: RLE length 2728 shorter than 2730
- samp.unc: pagermap1 at 20482834: RLE length 174760 shorter than 174762
- samp.unc: plastic5-small at 21128620: RLE length 2728 shorter than 2730
- samp.unc: policeglasses1 at 21354638: RLE length 174760 shorter than 174762
- samp.unc: policeglasses2 at 21376842: RLE length 174760 shorter than 174762
- samp.unc: policeglasses3 at 21404510: RLE length 174760 shorter than 174762
- samp.unc: red at 22054056: RLE length 2728 shorter than 2730
- samp.unc: red-2 at 22054090: RLE length 2728 shorter than 2730
- samp.unc: red-2-2 at 22054124: RLE length 2728 shorter than 2730
- samp.unc: red-3 at 22054158: RLE length 2728 shorter than 2730
- samp.unc: red-4 at 22054192: RLE length 2728 shorter than 2730
- samp.unc: red-512x512 at 22093122: RLE length 174760 shorter than 174762
- samp.unc: redlaser at 22275308: RLE length 2728 shorter than 2730
- samp.unc: redrailing at 22275342: RLE length 10920 shorter than 10922
- samp.unc: RoadClosedSign at 22390456: RLE length 43688 shorter than 43690
- samp.unc: RoadWorkZoneSign at 23102148: RLE length 10920 shorter than 10922
- samp.unc: RoadWorkZoneSign2 at 23107696: RLE length 10920 shorter than 10922
- samp.unc: rodpole2 at 23325438: RLE length 2728 shorter than 2730
- samp.unc: SAMPBlack at 23443264: RLE length 2728 shorter than 2730
- samp.unc: SAMPLCDTV1Screen at 23495332: RLE length 680 shorter than 682
- samp.unc: samporange at 23495354: RLE length 2728 shorter than 2730
- samp.unc: samppicture2 at 23560806: RLE length 43692 shorter than 43694
- samp.unc: samppicture4 at 23657906: RLE length 87380 shorter than 87382
- samp.unc: SAMPWhite at 23706152: RLE length 2728 shorter than 2730
- samp.unc: sanwel4 at 23813750: RLE length 5460 shorter than 5462
- samp.unc: scarf01 at 23823364: RLE length 1360 shorter than 1366
- samp.unc: shop_floor1 at 24137388: RLE length 43688 shorter than 43690
- samp.unc: sillyhelmet2 at 24234172: RLE length 10920 shorter than 10922
- samp.unc: Smileyface1 at 24628672: RLE length 1364 shorter than 1366
- samp.unc: Smileyface2 at 24628700: RLE length 174760 shorter than 174762
- samp.unc: SMYST at 24664572: RLE length 87380 shorter than 87382
- samp.unc: SpeedLimit5Sign at 24947454: RLE length 21844 shorter than 21846
- samp.unc: SpeedLimit15Sign at 24968244: RLE length 21844 shorter than 21846
- samp.unc: SpeedLimit25Sign at 24990644: RLE length 21844 shorter than 21846
- samp.unc: SpeedLimit35Sign at 25013108: RLE length 21844 shorter than 21846
- samp.unc: SpeedLimit55Sign at 25058012: RLE length 21844 shorter than 21846
- samp.unc: SpeedLimitBlankSign at 25069096: RLE length 21844 shorter than 21846
- samp.unc: stonewalltile1-3 at 25515614: RLE length 43688 shorter than 43690
- samp.unc: taxi03 at 26240702: RLE length 5456 shorter than 5462
- samp.unc: temple at 26287300: RLE length 43676 shorter than 43690
- samp.unc: Tomato1 at 26442428: RLE length 43688 shorter than 43690
- samp.unc: tophat01 at 26688674: RLE length 43688 shorter than 43690
- samp.unc: tophat02 at 26710436: RLE length 43688 shorter than 43690
- samp.unc: TrafficCamera at 26747458: RLE length 10920 shorter than 10922
- samp.unc: truchettiling3-4 at 26759048: RLE length 10920 shorter than 10922
- samp.unc: vagos at 26936686: RLE length 43672 shorter than 43690
- samp.unc: white-512x512 at 28800836: RLE length 174760 shorter than 174762
- samp.unc: whitephone at 28870402: RLE length 10920 shorter than 10922
- samp.unc: wrappingpaper1 at 29266036: RLE length 43688 shorter than 43690
- samp.unc: wrappingpaper4-2 at 29305278: RLE length 43688 shorter than 43690
- samp.unc: wrappingpaper20 at 29385372: RLE length 43688 shorter than 43690
- samp.unc: yellow at 31828182: RLE length 2728 shorter than 2730
- samp.unc: mp_burn_ceiling2 at 32594884: RLE length 43688 shorter than 43690
- samp.unc: stonewalltile1-33 at 32832074: RLE length 174736 shorter than 174762
- samp.unc: DAT hash mismatch: menu_mainmp
- samp.unc: affiliate sign unexpectedly has offset 32989036
- samp.unc: KEY_ALT_0 has negative offset
- samp.unc: DAT hash mismatch: KEY_Y_0
- samp.unc: DAT hash mismatch: KEY_N_0
- samp.unc: DAT hash mismatch: KEY_ALT_1
- samp.unc: DAT hash mismatch: KEY_Y_1
- samp.unc: DAT hash mismatch: KEY_N_1
- samp.unc: DAT hash mismatch: gtexture
- txd.360: gunshell at 0: RLE length 1392 shorter than 2176
- txd.360: splash_up1 at 808: RLE length 696 shorter than 1088
- txd.360: splash_up2 at 1246: RLE length 696 shorter than 1088
- txd.360: boatwake1 at 1676: RLE length 2744 shorter than 4224
- txd.360: fireball6 at 4216: RLE length 1392 shorter than 2176
- txd.360: wjet6 at 5432: RLE length 5488 shorter than 8448
- txd.360: sphere_CJ at 10096: RLE length 5488 shorter than 8448
- txd.360: cloudmasked at 12452: RLE length 5488 shorter than 8448
- txd.360: pointlight at 17234: RLE length 1392 shorter than 2176
- txd.360: smoke at 18570: RLE length 1392 shorter than 2176
- txd.360: coronaringa at 19784: RLE length 2744 shorter than 4224
- txd.360: gensplash at 22074: RLE length 5488 shorter than 8448
- txd.360: boatsplash at 26478: RLE length 5488 shorter than 8448
- txd.360: bubbles at 31306: RLE length 1392 shorter than 2176
- txd.360: wjet4 at 32536: RLE length 21872 shorter than 33280
- txd.360: carsplash_02 at 49036: RLE length 5488 shorter than 8448
- txd.360: splash_up at 53086: RLE length 696 shorter than 1088
- txd.360: collisionsmoke at 53524: RLE length 5488 shorter than 8448
- txd.360: beastie at 55960: pixel payload too short
- txd.360: wjet2 at 56344: RLE length 5488 shorter than 8448
- txd.360: wgush1 at 60952: RLE length 5488 shorter than 8448
- txd.360: gameleaf01_64 at 65388: RLE length 5488 shorter than 8448
- txd.360: cement at 68212: RLE length 1392 shorter than 2176
- txd.360: cardebris_05 at 69414: RLE length 1392 shorter than 2176
- txd.360: cardebris_04 at 70426: RLE length 1392 shorter than 2176
- txd.360: cardebris_03 at 71360: RLE length 1392 shorter than 2176
- txd.360: cardebris_02 at 72350: RLE length 1392 shorter than 2176
- txd.360: cardebris_01 at 73362: RLE length 1392 shorter than 2176
- txd.360: glassmall at 74420: RLE length 1392 shorter than 2176
- txd.360: waterspark_16 at 75386: RLE length 5488 shorter than 8448
- txd.360: bullethitsmoke1 at 79980: pixel payload too short
- txd.360: sphere at 85484: RLE length 5488 shorter than 8448
- txd.360: smoke4 at 90556: RLE length 696 shorter than 1088
- txd.360: bullethitsmoke at 91228: RLE length 5488 shorter than 8448
- txd.360: smoke5 at 95798: RLE length 696 shorter than 1088
- txd.360: bloodpool_64 at 96428: RLE length 5488 shorter than 8448
- txd.360: carfx1 at 99796: RLE length 1392 shorter than 2176
- txd.360: cloud1 at 100760: RLE length 2744 shorter than 4224
- txd.360: cloudhigh at 103156: RLE length 5488 shorter than 8448
- txd.360: coronaheadlightline at 107668: pixel payload too short
- txd.360: coronamoon at 107868: RLE length 2744 shorter than 4224
- txd.360: coronareflect at 110444: RLE length 2744 shorter than 4224
- txd.360: coronaringb at 111990: RLE length 2744 shorter than 4224
- txd.360: coronastar at 113872: RLE length 10936 shorter than 16640
- txd.360: finishFlag at 121712: pixel payload too short
- txd.360: handman at 121912: RLE length 2744 shorter than 4224
- txd.360: headlight at 124536: RLE length 2744 shorter than 4224
- txd.360: headlight1 at 126774: RLE length 2744 shorter than 4224
- txd.360: lamp_shad_64 at 128794: RLE length 5488 shorter than 8448
- txd.360: lamp_shad_64_dark at 133660: RLE length 5488 shorter than 8448
- txd.360: lockon at 138526: RLE length 5488 shorter than 8448
- txd.360: lockonFire at 141706: RLE length 1392 shorter than 2176
- txd.360: lunar at 142994: RLE length 1392 shorter than 2176
- txd.360: particleskid at 144034: pixel payload too short
- txd.360: roadsignfont at 145442: RLE length 22032 shorter than 32896
- txd.360: seabd32 at 160116: pixel payload too short
- txd.360: shad_bike at 160828: RLE length 5488 shorter than 8448
- txd.360: shad_bike_dark at 164924: RLE length 5488 shorter than 8448
- txd.360: shad_car at 169340: RLE length 5488 shorter than 8448
- txd.360: shad_car_dark at 172754: RLE length 5488 shorter than 8448
- txd.360: shad_exp at 175672: RLE length 696 shorter than 1088
- txd.360: shad_heli at 176332: RLE length 5488 shorter than 8448
- txd.360: shad_heli_dark at 180432: RLE length 5488 shorter than 8448
- txd.360: shad_ped at 185076: RLE length 1392 shorter than 2176
- txd.360: shad_ped_dark at 186380: RLE length 1392 shorter than 2176
- txd.360: shad_rcbaron at 187656: RLE length 1392 shorter than 2176
- txd.360: shad_rcbaron_dark at 188884: RLE length 1392 shorter than 2176
- txd.360: target256 at 190220: RLE length 5488 shorter than 8448
- txd.360: txgrassbig0 at 193146: RLE length 21904 shorter than 33024
- txd.360: txgrassbig1 at 211090: RLE length 21904 shorter than 33024
- txd.360: waterclear256 at 230006: pixel payload too short
- txd.360: waterwake at 251894: pixel payload too short
- txd.360: wincrack_32 at 257398: RLE length 1392 shorter than 2176
- txd.360: crosshair at 258580: RLE length 1392 shorter than 2176
- txd.360: mouse at 259760: RLE length 1392 shorter than 2176
- txd.360: arrow at 260758: RLE length 10960 shorter than 16640
- txd.360: radio_bounce at 265520: RLE length 10936 shorter than 16640
- txd.360: radio_KDST at 273022: RLE length 10936 shorter than 16640
- txd.360: radio_kjah at 280320: RLE length 10936 shorter than 16640
- txd.360: radio_krose at 289484: RLE length 10936 shorter than 16640
- txd.360: radio_mastersounds at 297842: RLE length 10936 shorter than 16640
- txd.360: radio_playback at 307610: RLE length 10936 shorter than 16640
- txd.360: radio_RADIOX at 314992: RLE length 10936 shorter than 16640
- txd.360: radio_RLS at 322166: RLE length 10936 shorter than 16640
- txd.360: radio_SFUR at 330616: RLE length 10936 shorter than 16640
- txd.360: radio_WCTR at 338064: RLE length 10936 shorter than 16640
- txd.360: radio_csr at 344834: RLE length 10936 shorter than 16640
- txd.360: radio_TPLAYER at 352812: RLE length 10936 shorter than 16640
- txd.360: map at 360668: RLE length 174776 shorter than 263168
- txd.360: arrow_hud at 534922: RLE length 5488 shorter than 8448
- txd.360: fist at 537912: RLE length 65536 shorter than 131072
- txd.360: radarRingPlane at 564066: RLE length 5488 shorter than 8448
- txd.360: radar_airYard at 565758: RLE length 4096 shorter than 8192
- txd.360: radar_ammugun at 569350: RLE length 4096 shorter than 8192
- txd.360: radar_barbers at 572146: RLE length 4096 shorter than 8192
- txd.360: radar_BIGSMOKE at 576114: RLE length 4096 shorter than 8192
- txd.360: radar_boatyard at 578914: RLE length 4096 shorter than 8192
- txd.360: radar_bulldozer at 582562: RLE length 4096 shorter than 8192
- txd.360: radar_burgerShot at 586226: RLE length 4096 shorter than 8192
- txd.360: radar_cash at 589358: RLE length 4096 shorter than 8192
- txd.360: radar_CATALINAPINK at 592422: RLE length 4096 shorter than 8192
- txd.360: radar_centre at 594598: RLE length 4096 shorter than 8192
- txd.360: radar_CESARVIAPANDO at 597594: RLE length 4096 shorter than 8192
- txd.360: radar_chicken at 600498: RLE length 4096 shorter than 8192
- txd.360: radar_CJ at 604018: RLE length 4096 shorter than 8192
- txd.360: radar_CRASH1 at 606864: RLE length 4096 shorter than 8192
- txd.360: radar_dateDisco at 609040: RLE length 4096 shorter than 8192
- txd.360: radar_dateDrink at 612440: RLE length 4096 shorter than 8192
- txd.360: radar_dateFood at 615460: RLE length 4096 shorter than 8192
- txd.360: radar_diner at 619230: RLE length 4096 shorter than 8192
- txd.360: radar_emmetGun at 622578: RLE length 4096 shorter than 8192
- txd.360: radar_enemyAttack at 625374: RLE length 4096 shorter than 8192
- txd.360: radar_fire at 628894: RLE length 4096 shorter than 8192
- txd.360: radar_Flag at 632296: RLE length 4096 shorter than 8192
- txd.360: radar_gangB at 635816: RLE length 4096 shorter than 8192
- txd.360: radar_gangG at 638942: RLE length 4096 shorter than 8192
- txd.360: radar_gangN at 642068: RLE length 4096 shorter than 8192
- txd.360: radar_gangP at 645194: RLE length 4096 shorter than 8192
- txd.360: radar_gangY at 648320: RLE length 4096 shorter than 8192
- txd.360: radar_girlfriend at 651446: RLE length 4096 shorter than 8192
- txd.360: radar_gym at 654654: RLE length 4096 shorter than 8192
- txd.360: radar_hostpital at 657638: RLE length 4096 shorter than 8192
- txd.360: radar_impound at 660046: RLE length 4096 shorter than 8192
- txd.360: radar_light at 663376: RLE length 4096 shorter than 8192
- txd.360: radar_LocoSyndicate at 666138: RLE length 4096 shorter than 8192
- txd.360: radar_MADDOG at 669676: RLE length 4096 shorter than 8192
- txd.360: radar_mafiaCasino at 672406: RLE length 4096 shorter than 8192
- txd.360: radar_MCSTRAP at 675562: RLE length 4096 shorter than 8192
- txd.360: radar_modGarage at 678212: RLE length 4096 shorter than 8192
- txd.360: radar_north at 680920: RLE length 4096 shorter than 8192
- txd.360: radar_OGLOC at 683832: RLE length 4096 shorter than 8192
- txd.360: radar_pizza at 686686: RLE length 4096 shorter than 8192
- txd.360: radar_police at 690048: RLE length 4096 shorter than 8192
- txd.360: radar_propertyG at 693466: RLE length 4096 shorter than 8192
- txd.360: radar_propertyR at 696904: RLE length 4096 shorter than 8192
- txd.360: radar_qmark at 700328: RLE length 4096 shorter than 8192
- txd.360: radar_race at 702768: RLE length 4096 shorter than 8192
- txd.360: radar_runway at 706252: RLE length 4096 shorter than 8192
- txd.360: radar_RYDER at 708530: RLE length 4096 shorter than 8192
- txd.360: radar_saveGame at 710658: RLE length 2048 shorter than 4096
- txd.360: radar_school at 711718: RLE length 4096 shorter than 8192
- txd.360: radar_spray at 714022: RLE length 4096 shorter than 8192
- txd.360: radar_SWEET at 717078: RLE length 4096 shorter than 8192
- txd.360: radar_tattoo at 719382: RLE length 4096 shorter than 8192
- txd.360: radar_THETRUTH at 722658: RLE length 4096 shorter than 8192
- txd.360: radar_TORENO at 725258: RLE length 4096 shorter than 8192
- txd.360: radar_TorenoRanch at 727412: RLE length 4096 shorter than 8192
- txd.360: radar_triads at 729566: RLE length 4096 shorter than 8192
- txd.360: radar_triadsCasino at 733002: RLE length 4096 shorter than 8192
- txd.360: radar_truck at 736460: RLE length 4096 shorter than 8192
- txd.360: radar_tshirt at 739686: RLE length 4096 shorter than 8192
- txd.360: radar_waypoint at 742752: RLE length 4096 shorter than 8192
- txd.360: radar_WOOZIE at 745692: RLE length 4096 shorter than 8192
- txd.360: radar_ZERO at 748466: RLE length 4096 shorter than 8192
- txd.360: siteM16 at 750450: RLE length 5488 shorter than 8448
- txd.360: siterocket at 752508: RLE length 1392 shorter than 2176
- txd.360: skipicon at 753156: RLE length 21872 shorter than 33280
- txd.360: radardisc at 763190: RLE length 5488 shorter than 8448
- txd.360: down at 765342: RLE length 21872 shorter than 33280
- txd.360: left at 777086: RLE length 21872 shorter than 33280
- txd.360: right at 788520: RLE length 21872 shorter than 33280
- txd.360: up at 803570: RLE length 21872 shorter than 33280
- txd.360: font1 at 817128: RLE length 1398128 shorter than 2101248
- txd.360: font2 at 1550416: RLE length 1398128 shorter than 2101248
- txd.360: gras07Si at 2220120: RLE length 10960 shorter than 16896
- txd.360: txgrass0_0 at 2230194: RLE length 5488 shorter than 8448
- txd.360: txgrass0_1 at 2235382: RLE length 5488 shorter than 8448
- txd.360: txgrass0_2 at 2240788: pixel payload too short
- txd.360: txgrass0_3 at 2246292: pixel payload too short
- txd.360: txgrass1_0 at 2251796: RLE length 5488 shorter than 8448
- txd.360: txgrass1_1 at 2257286: RLE length 5488 shorter than 8448
- txd.360: txgrass1_2 at 2262744: RLE length 5488 shorter than 8448
- txd.360: txgrass1_3 at 2268234: RLE length 5488 shorter than 8448
- txd.360: plateback1 at 2273384: pixel payload too short
- txd.360: plateback2 at 2274784: pixel payload too short
- txd.360: plateback3 at 2276184: pixel payload too short
- txd.360: platecharset at 2277584: RLE length 5512 shorter than 8256
- txd.360: vehicledash32 at 2280770: RLE length 1392 shorter than 2176
- txd.360: vehicleenvmap128 at 2282136: RLE length 10936 shorter than 16640
- txd.360: vehiclegeneric256 at 2292526: RLE length 43704 shorter than 66048
- txd.360: vehiclegrunge256 at 2325404: RLE length 43704 shorter than 66048
- txd.360: vehiclelights128 at 2358472: RLE length 10936 shorter than 16640
- txd.360: vehiclelightson128 at 2368160: RLE length 10936 shorter than 16640
- txd.360: vehiclepoldecals128 at 2377596: RLE length 21872 shorter than 33280
- txd.360: vehiclescratch64 at 2396534: RLE length 21872 shorter than 33280
- txd.360: vehicleshatter128 at 2412942: RLE length 87408 shorter than 132096
- txd.360: vehiclespecdot64 at 2492506: RLE length 43704 shorter than 66048
- txd.360: vehiclesteering128 at 2497670: RLE length 21872 shorter than 33280
- txd.360: vehicletyres128 at 2516670: RLE length 5480 shorter than 8320
- txd.360: xvehicleenv128 at 2521910: RLE length 10936 shorter than 16640
- txd.360: chit at 2523514: RLE length 5488 shorter than 8448
- txd.360: circle at 2525500: RLE length 1392 shorter than 2176
- txd.360: cring at 2526866: RLE length 21872 shorter than 33280
- txd.360: cross at 2537296: RLE length 1392 shorter than 2176
- txd.360: downl at 2538676: RLE length 21872 shorter than 33280
- txd.360: downr at 2552940: RLE length 21872 shorter than 33280
- txd.360: square at 2567172: RLE length 1392 shorter than 2176
- txd.360: triang at 2568524: RLE length 1392 shorter than 2176
- txd.360: upl at 2569890: RLE length 21872 shorter than 33280
- txd.360: upr at 2584172: RLE length 21872 shorter than 33280
- txd.360: bum1 at 2598440: RLE length 10936 shorter than 16640
- txd.360: bum2 at 2609114: RLE length 10936 shorter than 16640
- txd.360: cd10c at 2618530: RLE length 43728 shorter than 66048
- txd.360: cd10d at 2642546: RLE length 43728 shorter than 66048
- txd.360: cd10h at 2664512: RLE length 43728 shorter than 66048
- txd.360: cd10s at 2687680: RLE length 43728 shorter than 66048
- txd.360: cd11c at 2711140: RLE length 43728 shorter than 66048
- txd.360: cd11d at 2740226: RLE length 43728 shorter than 66048
- txd.360: cd11h at 2772682: RLE length 43728 shorter than 66048
- txd.360: cd11s at 2801216: RLE length 43728 shorter than 66048
- txd.360: cd12c at 2829586: RLE length 43728 shorter than 66048
- txd.360: cd12d at 2860166: RLE length 43728 shorter than 66048
- txd.360: cd12h at 2891244: RLE length 43728 shorter than 66048
- txd.360: cd12s at 2919942: RLE length 43728 shorter than 66048
- txd.360: cd13c at 2949646: RLE length 43728 shorter than 66048
- txd.360: cd13d at 2978310: RLE length 43728 shorter than 66048
- txd.360: cd13h at 3007616: RLE length 43728 shorter than 66048
- txd.360: cd13s at 3036538: RLE length 43728 shorter than 66048
- txd.360: cd1c at 3065040: RLE length 43728 shorter than 66048
- txd.360: cd1d at 3077650: RLE length 43728 shorter than 66048
- txd.360: cd1h at 3089594: RLE length 43728 shorter than 66048
- txd.360: cd1s at 3101548: RLE length 43728 shorter than 66048
- txd.360: cd2c at 3121244: RLE length 43728 shorter than 66048
- txd.360: cd2d at 3134484: RLE length 43728 shorter than 66048
- txd.360: cd2h at 3147610: RLE length 43728 shorter than 66048
- txd.360: cd2s at 3160832: RLE length 43728 shorter than 66048
- txd.360: cd3c at 3174192: RLE length 43728 shorter than 66048
- txd.360: cd3d at 3189070: RLE length 43728 shorter than 66048
- txd.360: cd3h at 3203288: RLE length 43728 shorter than 66048
- txd.360: cd3s at 3217824: RLE length 43728 shorter than 66048
- txd.360: cd4c at 3232708: RLE length 43728 shorter than 66048
- txd.360: cd4d at 3247730: RLE length 43728 shorter than 66048
- txd.360: cd4h at 3262184: RLE length 43728 shorter than 66048
- txd.360: cd4s at 3276542: RLE length 43728 shorter than 66048
- txd.360: cd5c at 3291442: RLE length 43728 shorter than 66048
- txd.360: cd5d at 3308056: RLE length 43728 shorter than 66048
- txd.360: cd5h at 3324024: RLE length 43728 shorter than 66048
- txd.360: cd5s at 3340374: RLE length 43728 shorter than 66048
- txd.360: cd6c at 3356990: RLE length 43728 shorter than 66048
- txd.360: cd6d at 3375174: RLE length 43728 shorter than 66048
- txd.360: cd6h at 3392414: RLE length 43728 shorter than 66048
- txd.360: cd6s at 3409806: RLE length 43728 shorter than 66048
- txd.360: cd7c at 3427764: RLE length 43728 shorter than 66048
- txd.360: cd7d at 3447338: RLE length 43728 shorter than 66048
- txd.360: cd7h at 3465308: RLE length 43728 shorter than 66048
- txd.360: cd7s at 3483930: RLE length 43728 shorter than 66048
- txd.360: cd8c at 3503030: RLE length 43728 shorter than 66048
- txd.360: cd8d at 3524294: RLE length 43728 shorter than 66048
- txd.360: cd8h at 3543954: RLE length 43728 shorter than 66048
- txd.360: cd8s at 3564306: RLE length 43728 shorter than 66048
- txd.360: cd9c at 3585286: RLE length 43728 shorter than 66048
- txd.360: cd9d at 3607964: RLE length 43728 shorter than 66048
- txd.360: cd9h at 3628770: RLE length 43728 shorter than 66048
- txd.360: cd9s at 3650368: RLE length 43728 shorter than 66048
- txd.360: cdback at 3672184: RLE length 43728 shorter than 66048
- txd.360: badchat at 3715404: pixel payload too short
- txd.360: dpad_64 at 3716812: RLE length 1392 shorter than 2176
- txd.360: dpad_lr at 3717494: RLE length 1392 shorter than 2176
- txd.360: goodcha at 3718112: pixel payload too short
- txd.360: thumbdn at 3719520: pixel payload too short
- txd.360: thumbup at 3720928: RLE length 1392 shorter than 2176
- txd.360: brboat at 3722322: RLE length 21872 shorter than 33280
- txd.360: brfly at 3742806: RLE length 21872 shorter than 33280
- txd.360: bronze at 3763116: RLE length 21872 shorter than 33280
- txd.360: goboat at 3783566: RLE length 21872 shorter than 33280
- txd.360: gold at 3804062: RLE length 21872 shorter than 33280
- txd.360: golfly at 3824572: RLE length 21872 shorter than 33280
- txd.360: naward at 3845088: RLE length 43728 shorter than 66560
- txd.360: nawtxt at 3874978: RLE length 21872 shorter than 33280
- txd.360: ribb at 3895148: RLE length 43728 shorter than 66560
- txd.360: ribbw at 3924806: RLE length 5488 shorter than 8448
- txd.360: silboat at 3930160: RLE length 21872 shorter than 33280
- txd.360: silfly at 3950736: RLE length 21872 shorter than 33280
- txd.360: silver at 3971266: RLE length 21872 shorter than 33280
- txd.360: tvbase at 3992082: RLE length 1398128 shorter than 2101248
- txd.360: tvcorn at 4561300: RLE length 87408 shorter than 132096
- txd.360: bee1 at 4580386: RLE length 5488 shorter than 8448
- txd.360: bee2 at 4584758: RLE length 5488 shorter than 8448
- txd.360: beea at 4589032: RLE length 5488 shorter than 8448
- txd.360: bumble at 4592652: RLE length 43728 shorter than 66560
- txd.360: exitw at 4636282: RLE length 8192 shorter than 16384
- txd.360: exity at 4641918: RLE length 8192 shorter than 16384
- txd.360: flwr at 4648828: RLE length 1392 shorter than 2176
- txd.360: flwra at 4650222: RLE length 1392 shorter than 2176
- txd.360: ghost at 4651294: RLE length 5488 shorter than 8448
- txd.360: hiscorew at 4656126: RLE length 4096 shorter than 8192
- txd.360: hiscorey at 4660124: RLE length 4096 shorter than 8192
- txd.360: hive at 4664162: RLE length 1392 shorter than 2176
- txd.360: hon at 4665272: RLE length 5488 shorter than 8448
- txd.360: leaf at 4670096: RLE length 5520 shorter than 8704
- txd.360: playw at 4675100: RLE length 8192 shorter than 16384
- txd.360: playy at 4680682: RLE length 8192 shorter than 16384
- txd.360: sky at 4687380: RLE length 10936 shorter than 16640
- txd.360: thorn at 4698264: RLE length 10960 shorter than 16896
- txd.360: timer at 4708510: RLE length 1392 shorter than 2176
- txd.360: tvl at 4709726: RLE length 87408 shorter than 132096
- txd.360: tvr at 4775184: RLE length 87408 shorter than 132096
- txd.360: explm01 at 4839796: RLE length 1392 shorter than 2176
- txd.360: explm02 at 4840706: RLE length 1392 shorter than 2176
- txd.360: explm03 at 4841680: RLE length 1392 shorter than 2176
- txd.360: explm04 at 4842670: RLE length 1392 shorter than 2176
- txd.360: explm05 at 4843792: RLE length 1392 shorter than 2176
- txd.360: explm06 at 4844974: RLE length 1392 shorter than 2176
- txd.360: explm07 at 4846172: RLE length 1392 shorter than 2176
- txd.360: explm08 at 4847370: RLE length 1392 shorter than 2176
- txd.360: explm09 at 4848614: RLE length 1392 shorter than 2176
- txd.360: explm10 at 4849844: RLE length 1392 shorter than 2176
- txd.360: explm11 at 4851026: RLE length 1392 shorter than 2176
- txd.360: explm12 at 4852192: RLE length 1392 shorter than 2176
- txd.360: force at 4853170: RLE length 2768 shorter than 4352
- txd.360: light at 4855614: RLE length 1392 shorter than 2176
- txd.360: ship at 4857008: RLE length 5488 shorter than 8448
- txd.360: ship2 at 4860870: pixel payload too short
- txd.360: ship3 at 4862278: pixel payload too short
- txd.360: shoot at 4863686: pixel payload too short
- txd.360: shpnorm at 4863814: RLE length 2768 shorter than 4352
- txd.360: shpwarp at 4866210: RLE length 2768 shorter than 4352
- txd.360: title at 4868574: RLE length 43728 shorter than 66560
- txd.360: warp at 4903120: pixel payload too short
- txd.360: bckgrnd at 4903504: RLE length 10952 shorter than 16896
- txd.360: bride1 at 4910862: pixel payload too short
- txd.360: bride2 at 4913646: RLE length 2768 shorter than 4352
- txd.360: bride3 at 4916220: RLE length 2768 shorter than 4352
- txd.360: bride4 at 4918570: RLE length 2768 shorter than 4352
- txd.360: bride5 at 4920792: RLE length 2768 shorter than 4352
- txd.360: bride6 at 4923030: RLE length 2768 shorter than 4352
- txd.360: bride7 at 4925318: RLE length 2768 shorter than 4352
- txd.360: bride8 at 4927574: RLE length 2768 shorter than 4352
- txd.360: bushes at 4929824: RLE length 10960 shorter than 16896
- txd.360: fen at 4940528: RLE length 21904 shorter than 33792
- txd.360: gride1 at 4947204: pixel payload too short
- txd.360: gride2 at 4949988: RLE length 2768 shorter than 4352
- txd.360: gride3 at 4952562: RLE length 2768 shorter than 4352
- txd.360: gride4 at 4954898: RLE length 2768 shorter than 4352
- txd.360: gride5 at 4957120: RLE length 2768 shorter than 4352
- txd.360: gride6 at 4959270: RLE length 2768 shorter than 4352
- txd.360: gride7 at 4961442: RLE length 2768 shorter than 4352
- txd.360: gride8 at 4963698: RLE length 2768 shorter than 4352
- txd.360: hrs1 at 4965948: RLE length 21872 shorter than 33280
- txd.360: hrs2 at 4985106: RLE length 21872 shorter than 33280
- txd.360: hrs3 at 4993802: RLE length 21872 shorter than 33280
- txd.360: hrs4 at 5002848: RLE length 21872 shorter than 33280
- txd.360: hrs5 at 5012394: RLE length 21872 shorter than 33280
- txd.360: hrs6 at 5021784: RLE length 21872 shorter than 33280
- txd.360: hrs7 at 5031736: RLE length 21872 shorter than 33280
- txd.360: hrs8 at 5041578: RLE length 21872 shorter than 33280
- txd.360: pole2 at 5050648: RLE length 87408 shorter than 132096
- txd.360: pride1 at 5123312: pixel payload too short
- txd.360: pride2 at 5126096: RLE length 2768 shorter than 4352
- txd.360: pride3 at 5128670: RLE length 2768 shorter than 4352
- txd.360: pride4 at 5131020: RLE length 2768 shorter than 4352
- txd.360: pride5 at 5133242: RLE length 2768 shorter than 4352
- txd.360: pride6 at 5135392: RLE length 2768 shorter than 4352
- txd.360: pride7 at 5137564: RLE length 2768 shorter than 4352
- txd.360: pride8 at 5139820: RLE length 2768 shorter than 4352
- txd.360: rride1 at 5142070: pixel payload too short
- txd.360: rride2 at 5144854: RLE length 2768 shorter than 4352
- txd.360: rride3 at 5147428: RLE length 2768 shorter than 4352
- txd.360: rride4 at 5149778: RLE length 2768 shorter than 4352
- txd.360: rride5 at 5152000: RLE length 2768 shorter than 4352
- txd.360: rride6 at 5154150: RLE length 2768 shorter than 4352
- txd.360: rride7 at 5156322: RLE length 2768 shorter than 4352
- txd.360: rride8 at 5158578: RLE length 2768 shorter than 4352
- txd.360: trees at 5160828: RLE length 87408 shorter than 132096
- txd.360: yride1 at 5246488: pixel payload too short
- txd.360: yride2 at 5249272: RLE length 2768 shorter than 4352
- txd.360: yride3 at 5251846: RLE length 2768 shorter than 4352
- txd.360: yride4 at 5254196: RLE length 2768 shorter than 4352
- txd.360: yride5 at 5256418: RLE length 2768 shorter than 4352
- txd.360: yride6 at 5258568: RLE length 2768 shorter than 4352
- txd.360: yride7 at 5260740: RLE length 2768 shorter than 4352
- txd.360: yride8 at 5262996: RLE length 2768 shorter than 4352
- txd.360: backbet at 5265246: RLE length 349552 shorter than 526336
- txd.360: addcoin at 5353950: RLE length 1384 shorter than 2176
- txd.360: backcyan at 5355338: pixel payload too short
- txd.360: backred at 5356050: pixel payload too short
- txd.360: deal at 5356762: RLE length 1384 shorter than 2176
- txd.360: holdmid at 5358144: RLE length 1384 shorter than 2176
- txd.360: holdoff at 5359520: RLE length 1384 shorter than 2176
- txd.360: holdon at 5360908: RLE length 1384 shorter than 2176
- txd.360: race00 at 5362290: RLE length 43704 shorter than 66048
- txd.360: race01 at 5404734: RLE length 43704 shorter than 66048
- txd.360: race02 at 5445766: RLE length 43704 shorter than 66048
- txd.360: race03 at 5487534: RLE length 43704 shorter than 66048
- txd.360: race04 at 5529346: RLE length 43704 shorter than 66048
- txd.360: race05 at 5571712: RLE length 43704 shorter than 66048
- txd.360: race06 at 5614354: RLE length 43704 shorter than 66048
- txd.360: race07 at 5657416: RLE length 43704 shorter than 66048
- txd.360: race08 at 5700282: RLE length 43704 shorter than 66048
- txd.360: race09 at 5743154: RLE length 43704 shorter than 66048
- txd.360: race10 at 5785244: RLE length 43704 shorter than 66048
- txd.360: race11 at 5827612: RLE length 43704 shorter than 66048
- txd.360: race12 at 5869678: RLE length 43704 shorter than 66048
- txd.360: race13 at 5910848: RLE length 43704 shorter than 66048
- txd.360: race14 at 5953498: RLE length 43704 shorter than 66048
- txd.360: race15 at 5996056: RLE length 43704 shorter than 66048
- txd.360: race16 at 6039464: RLE length 43704 shorter than 66048
- txd.360: race17 at 6082674: RLE length 43704 shorter than 66048
- txd.360: race18 at 6125794: RLE length 43704 shorter than 66048
- txd.360: race19 at 6168036: RLE length 43704 shorter than 66048
- txd.360: race20 at 6211208: RLE length 43704 shorter than 66048
- txd.360: race21 at 6254530: RLE length 43704 shorter than 66048
- txd.360: race22 at 6297944: RLE length 43704 shorter than 66048
- txd.360: race23 at 6341022: RLE length 43704 shorter than 66048
- txd.360: race24 at 6383466: RLE length 43704 shorter than 66048
- txd.360: roulbla at 6425742: RLE length 21872 shorter than 33280
- txd.360: roulgre at 6445896: RLE length 21872 shorter than 33280
- txd.360: roulred at 6466256: RLE length 21872 shorter than 33280
- txd.360: bstars at 6486410: RLE length 10936 shorter than 16640
- txd.360: cbarl at 6496370: pixel payload too short
- txd.360: cbarm at 6496570: pixel payload too short
- txd.360: cbarr at 6496770: pixel payload too short
- txd.360: ex1 at 6496970: RLE length 1392 shorter than 2176
- txd.360: ex2 at 6497944: RLE length 1392 shorter than 2176
- txd.360: ex3 at 6499126: RLE length 1392 shorter than 2176
- txd.360: ex4 at 6500370: RLE length 1392 shorter than 2176
- txd.360: fire at 6501536: pixel payload too short
- txd.360: fstar at 6501760: RLE length 21872 shorter than 33280
- txd.360: hbarl at 6520186: pixel payload too short
- txd.360: hbarm at 6520386: pixel payload too short
- txd.360: hbarr at 6520586: pixel payload too short
- txd.360: hi_a at 6520786: RLE length 8192 shorter than 16384
- txd.360: hi_b at 6524248: RLE length 4096 shorter than 8192
- txd.360: hi_c at 6527170: RLE length 8192 shorter than 16384
- txd.360: kami at 6531154: RLE length 21844 shorter than 33024
- txd.360: nmef at 6541284: pixel payload too short
- txd.360: pa at 6541508: pixel payload too short
- txd.360: pm2 at 6542916: pixel payload too short
- txd.360: pm3 at 6544324: RLE length 1392 shorter than 2176
- txd.360: ps1 at 6545718: RLE length 1392 shorter than 2176
- txd.360: ps2 at 6547112: pixel payload too short
- txd.360: ps3 at 6548520: RLE length 1392 shorter than 2176
- txd.360: ship_ld_shtr at 6549914: RLE length 5488 shorter than 8448
- txd.360: splsh at 6553776: RLE length 43728 shorter than 66560
- txd.360: ufo at 6588340: RLE length 5488 shorter than 8448
- txd.360: un_a at 6593500: RLE length 8192 shorter than 16384
- txd.360: un_b at 6596880: RLE length 4096 shorter than 8192
- txd.360: un_c at 6599788: RLE length 8192 shorter than 16384
- txd.360: bar1_o at 6603682: RLE length 21872 shorter than 33280
- txd.360: bar2_o at 6612210: RLE length 21872 shorter than 33280
- txd.360: bell at 6625596: RLE length 21872 shorter than 33280
- txd.360: cherry at 6636018: RLE length 5488 shorter than 8448
- txd.360: grapes at 6638886: RLE length 21872 shorter than 33280
- txd.360: r_69 at 6649368: RLE length 21872 shorter than 33280
- txd.360: backgnd at 6663426: RLE length 43704 shorter than 66048
- txd.360: black at 6707134: pixel payload too short
- txd.360: dark at 6707206: RLE length 1392 shorter than 2176
- txd.360: layer at 6708538: RLE length 87408 shorter than 132096
- txd.360: power at 6718730: pixel payload too short
- txd.360: rockshp at 6718818: RLE length 1392 shorter than 2176
- txd.360: shoot_LD_SPAC at 6720106: pixel payload too short
- txd.360: 10ls at 6720234: RLE length 2744 shorter than 4224
- txd.360: 10ls2 at 6721616: RLE length 2744 shorter than 4224
- txd.360: 10ls3 at 6723136: RLE length 2744 shorter than 4224
- txd.360: 10ls4 at 6725388: RLE length 2744 shorter than 4224
- txd.360: 10ls5 at 6727482: RLE length 2744 shorter than 4224
- txd.360: 10og at 6729254: RLE length 2744 shorter than 4224
- txd.360: 10weed at 6731368: RLE length 2744 shorter than 4224
- txd.360: 11dice at 6733168: RLE length 2744 shorter than 4224
- txd.360: 11dice2 at 6734928: RLE length 2744 shorter than 4224
- txd.360: 11ggift at 6736710: RLE length 2744 shorter than 4224
- txd.360: 11grov2 at 6737806: RLE length 2744 shorter than 4224
- txd.360: 11grov3 at 6739354: RLE length 2744 shorter than 4224
- txd.360: 11grove at 6741326: RLE length 2744 shorter than 4224
- txd.360: 11jail at 6742906: RLE length 2744 shorter than 4224
- txd.360: 12angel at 6744934: RLE length 2744 shorter than 4224
- txd.360: 12bndit at 6747242: RLE length 2744 shorter than 4224
- txd.360: 12cross at 6749218: RLE length 2744 shorter than 4224
- txd.360: 12dager at 6751246: RLE length 2744 shorter than 4224
- txd.360: 12maybr at 6752310: RLE length 2744 shorter than 4224
- txd.360: 12myfac at 6754022: RLE length 2744 shorter than 4224
- txd.360: 4rip at 6755734: RLE length 2744 shorter than 4224
- txd.360: 4spider at 6757080: RLE length 2744 shorter than 4224
- txd.360: 4weed at 6758590: RLE length 2744 shorter than 4224
- txd.360: 5cross at 6760460: RLE length 2744 shorter than 4224
- txd.360: 5cross2 at 6762008: RLE length 2744 shorter than 4224
- txd.360: 5cross3 at 6764098: RLE length 2744 shorter than 4224
- txd.360: 5gun at 6766152: RLE length 2744 shorter than 4224
- txd.360: 6africa at 6767444: RLE length 2744 shorter than 4224
- txd.360: 6aztec at 6769252: RLE length 2744 shorter than 4224
- txd.360: 6clown at 6771092: RLE length 2744 shorter than 4224
- txd.360: 6crown at 6773004: RLE length 2744 shorter than 4224
- txd.360: 7cross at 6775048: RLE length 2744 shorter than 4224
- txd.360: 7cross2 at 6776176: RLE length 2744 shorter than 4224
- txd.360: 7cross3 at 6777602: RLE length 2744 shorter than 4224
- txd.360: 7mary at 6778912: RLE length 2744 shorter than 4224
- txd.360: 8gun at 6780488: RLE length 2744 shorter than 4224
- txd.360: 8poker at 6781314: RLE length 2744 shorter than 4224
- txd.360: 8sa at 6782754: RLE length 2744 shorter than 4224
- txd.360: 8sa2 at 6784458: RLE length 2744 shorter than 4224
- txd.360: 8sa3 at 6785898: RLE length 2744 shorter than 4224
- txd.360: 8santos at 6787026: RLE length 2744 shorter than 4224
- txd.360: 8westsd at 6788366: RLE length 2744 shorter than 4224
- txd.360: 9bullt at 6789376: RLE length 2744 shorter than 4224
- txd.360: 9crown at 6790414: RLE length 2744 shorter than 4224
- txd.360: 9gun at 6792298: RLE length 2744 shorter than 4224
- txd.360: 9gun2 at 6793696: RLE length 2744 shorter than 4224
- txd.360: 9homby at 6795120: RLE length 2744 shorter than 4224
- txd.360: 9rasta at 6796198: RLE length 2744 shorter than 4224
- txd.360: splash1 at 6797898: RLE length 87400 shorter than 132096
- txd.360: splash2 at 6839322: RLE length 87400 shorter than 132096
- txd.360: healthlc at 6926430: pixel payload too short
- txd.360: dualitylc at 6926518: RLE length 21864 shorter than 33280
- txd.360: thrust at 6932918: pixel payload too short
- txd.360: Taptap_note at 6934326: RLE length 21872 shorter than 33280
- txd.360: Taptap_button at 6945370: RLE length 21872 shorter than 33280
- txd.360: Taptap_bar at 6962104: RLE length 2744 shorter than 4224
- txd.360: airlogo at 6962646: RLE length 21864 shorter than 33280
- txd.360: butna at 6974904: RLE length 10952 shorter than 16896
- txd.360: butnao at 6985672: RLE length 10960 shorter than 16896
- txd.360: butnb at 6995518: RLE length 10960 shorter than 16896
- txd.360: butnbo at 7005396: RLE length 5488 shorter than 8448
- txd.360: butnc at 7009670: RLE length 5488 shorter than 8448
- txd.360: ball at 7013366: RLE length 21872 shorter than 33280
- txd.360: nib at 7024420: RLE length 1392 shorter than 2176
- txd.360: bronze_bike at 7025510: RLE length 21872 shorter than 33280
- txd.360: silver_bike at 7046604: RLE length 21872 shorter than 33280
- txd.360: gold_bike at 7067700: RLE length 21872 shorter than 33280
- txd.360: dance_bg at 7088714: RLE length 87440 shorter than 133120
- txd.360: pokerbg at 7119542: RLE length 174776 shorter than 263168
- txd.360: racingscreenbg at 7284938: RLE length 349552 shorter than 526336
- txd.360: racingheader at 7301620: RLE length 21904 shorter than 33792
- txd.360: riderdot at 7305510: RLE length 5488 shorter than 8448
- txd.360: goldrim at 7309488: RLE length 1392 shorter than 2176
- txd.360: greenbg at 7309804: RLE length 43704 shorter than 66048
- txd.360: racetop at 7353512: RLE length 87440 shorter than 133120
- txd.360: racebottom at 7367954: RLE length 87440 shorter than 133120
- txd.360: cabcorn at 7389864: RLE length 349552 shorter than 526336
- txd.360: accelerate at 7522666: RLE length 87408 shorter than 132096
- txd.360: rightB at 7559168: RLE length 21872 shorter than 33280
- txd.360: upy at 7572614: RLE length 21872 shorter than 33280
- txd.360: downa at 7585296: RLE length 21872 shorter than 33280
- txd.360: leftx at 7598488: RLE length 21872 shorter than 33280
- txd.360: rightb at 7612132: RLE length 21872 shorter than 33280

## Global warnings
- samp.pvr: csher2 TXT width 128 != DAT 256
- samp.pvr: DSHER2 TXT width 128 != DAT 256
- samp.pvr: FemaleCopSkin1 TXT width 128 != DAT 256
- samp.pvr: FemaleCopSkin2 TXT width 128 != DAT 256
- samp.pvr: FemaleEmt1_work1f TXT width 128 != DAT 256
- samp.pvr: lapd1 TXT width 128 != DAT 256
- samp.pvr: lapdpc TXT width 128 != DAT 256
- samp.pvr: lapdpd TXT width 128 != DAT 256
- samp.pvr: lvpd1 TXT width 128 != DAT 256
- samp.pvr: lvpd1a_st2g TXT width 128 != DAT 256
- samp.pvr: sfpd1 TXT width 128 != DAT 256
- samp.pvr: wfyclpd TXT width 128 != DAT 256
- samp.pvr: mylogo TXT height 256 != DAT 1024
- samp.pvr: alleygroundb256 TXT height 64 != DAT 128
- samp.pvr: balloon_poles01 TXT width 32 != DAT 64
- samp.pvr: Banana1 TXT width 64 != DAT 128
- samp.pvr: Bandage1 TXT height 64 != DAT 128
- samp.pvr: BandagePack1 TXT height 64 != DAT 128
- samp.pvr: basket_flamers01 TXT width 32 != DAT 64
- samp.pvr: bboardblank_law TXT height 64 != DAT 128
- samp.pvr: BeachSide-Sign TXT height 64 != DAT 256
- samp.pvr: beretmap1 TXT height 64 != DAT 128
- samp.pvr: beretmap2 TXT height 64 != DAT 128
- samp.pvr: bevdoor01_law TXT width 128 != DAT 256
- samp.pvr: boater TXT width 32 != DAT 64
- samp.pvr: bucket01 TXT width 32 != DAT 64
- samp.pvr: bullhorns01 TXT width 128 != DAT 256
- samp.pvr: Bunting TXT height 128 != DAT 256
- samp.pvr: cane01 TXT width 32 != DAT 64
- samp.pvr: capknitblk TXT width 32 != DAT 128
- samp.pvr: capknitgrn TXT width 32 != DAT 128
- samp.pvr: cappolice TXT width 64 != DAT 128
- samp.pvr: ChevronLeftSign TXT width 64 != DAT 128
- samp.pvr: ChevronLeftSign2 TXT height 64 != DAT 128
- samp.pvr: ChevronRightSign TXT width 64 != DAT 128
- samp.pvr: ChevronRightSign2 TXT height 64 != DAT 128
- samp.pvr: Ciggy1 TXT width 64 != DAT 128
- samp.pvr: CJ_BREAD_2 TXT width 16 != DAT 64
- samp.pvr: CJ_CASE_BROWN TXT height 128 != DAT 256
- samp.pvr: CJ_o2Tank TXT width 128 != DAT 256
- samp.pvr: cj_socket TXT height 64 != DAT 128
- samp.pvr: coffin_handle01 TXT height 16 != DAT 256
- samp.pvr: coffin_top01 TXT height 64 != DAT 256
- samp.pvr: CopHolster1 TXT width 32 != DAT 64
- samp.pvr: cowboy TXT width 64 != DAT 128
- samp.pvr: csrope02 TXT height 32 != DAT 128
- samp.pvr: Dancea TXT width 128 != DAT 256
- samp.pvr: DanceFloor1 TXT height 128 != DAT 256
- samp.pvr: DarkWood1 TXT height 32 != DAT 256
- samp.pvr: des_bull TXT height 128 != DAT 256
- samp.pvr: des_elepylon TXT height 128 != DAT 256
- samp.pvr: DoorEdited1 TXT width 128 != DAT 256
- samp.pvr: DoorKey1 TXT height 64 != DAT 128
- samp.pvr: dwmolc2 TXT width 128 != DAT 256
- samp.pvr: eyepatch TXT height 32 != DAT 64
- samp.pvr: faglite TXT height 32 != DAT 128
- samp.pvr: firewood1 TXT height 64 != DAT 128
- samp.pvr: Fish1 TXT height 64 != DAT 128
- samp.pvr: Gen_Log TXT width 64 != DAT 128
- samp.pvr: gg_end_LOD_3 TXT width 32 != DAT 64
- samp.pvr: glassestype17map TXT height 32 != DAT 64
- samp.pvr: glassestype18map TXT height 32 != DAT 64
- samp.pvr: glassestype19map TXT height 32 != DAT 64
- samp.pvr: glassestype20map TXT height 32 != DAT 64
- samp.pvr: glassestype21map TXT height 32 != DAT 64
- samp.pvr: glassestype22map TXT height 32 != DAT 64
- samp.pvr: glassestype23map TXT height 32 != DAT 64
- samp.pvr: glassestype24map TXT height 32 != DAT 64
- samp.pvr: glassestype25map TXT height 32 != DAT 64
- samp.pvr: glassestype26map TXT height 32 != DAT 64
- samp.pvr: glassestype27map TXT height 32 != DAT 64
- samp.pvr: glassestype28map TXT height 32 != DAT 64
- samp.pvr: glassestype29map TXT height 32 != DAT 64
- samp.pvr: glassestype30map TXT height 32 != DAT 64
- samp.pvr: GOflag2 TXT height 32 != DAT 64
- samp.pvr: GOflag3 TXT height 32 != DAT 64
- samp.pvr: handle2 TXT width 64 != DAT 256
- samp.pvr: helmetmap2 TXT height 64 != DAT 128
- samp.pvr: hospital_wall2 TXT width 128 != DAT 256
- samp.pvr: hospital3_sfw TXT height 128 != DAT 256
- samp.pvr: kb_sheet_pilay2 TXT height 64 != DAT 128
- samp.pvr: lightbar1 TXT width 128 != DAT 256
- samp.pvr: lombard_build3_1 TXT height 128 != DAT 256
- samp.pvr: metal061 TXT width 256 != DAT 512
- samp.pvr: Microphone1 TXT width 64 != DAT 128
- samp.pvr: MicrophoneStand1 TXT width 32 != DAT 256
- samp.pvr: moustache01 TXT height 32 != DAT 64
- samp.pvr: NoParkingSignL TXT width 64 != DAT 128
- samp.pvr: NoParkingSignR TXT width 64 != DAT 128
- samp.pvr: OneWaySignL TXT width 64 != DAT 128
- samp.pvr: OneWaySignR TXT width 64 != DAT 128
- samp.pvr: pd_jail_door_top01 TXT height 128 != DAT 256
- samp.pvr: pd_jail_door01 TXT width 128 != DAT 256
- samp.pvr: pd_jail_door02 TXT width 128 != DAT 256
- samp.pvr: plastic TXT height 64 != DAT 128
- samp.pvr: police_lights01 TXT height 32 != DAT 64
- samp.pvr: PoliceBadge2 TXT width 16 != DAT 32
- samp.pvr: PoliceBadge3 TXT width 16 != DAT 32
- samp.pvr: PoliceVisorStrobe1 TXT width 128 != DAT 256
- samp.pvr: pumpkin01 TXT width 128 != DAT 256
- samp.pvr: safetymesh TXT width 128 != DAT 256
- samp.pvr: SAMPLCDTV1 TXT height 64 != DAT 128
- samp.pvr: samppicture1 TXT height 128 != DAT 256
- samp.pvr: samppicture2 TXT height 64 != DAT 256
- samp.pvr: samppicture3 TXT height 128 != DAT 256
- samp.pvr: samppicture4 TXT height 128 != DAT 256
- samp.pvr: sanwel4 TXT width 32 != DAT 64
- samp.pvr: scarf01 TXT height 16 != DAT 32
- samp.pvr: shingles3 TXT width 64 != DAT 128
- samp.pvr: SledgeHammer1 TXT height 64 != DAT 256
- samp.pvr: Smileyface1 TXT width 16 != DAT 32
- samp.pvr: SMYST TXT width 128 != DAT 256
- samp.pvr: speed_bump01 TXT width 64 != DAT 128
- samp.pvr: SpeedLimit5Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit10Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit15Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit20Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit25Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit30Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit35Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit40Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit45Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit50Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimit55Sign TXT width 64 != DAT 128
- samp.pvr: SpeedLimitBlankSign TXT width 64 != DAT 128
- samp.pvr: StreetSign TXT height 64 != DAT 128
- samp.pvr: sw_policeline TXT height 64 != DAT 256
- samp.pvr: swat TXT width 128 != DAT 256
- samp.pvr: taxi01 TXT height 32 != DAT 64
- samp.pvr: taxi02 TXT height 32 != DAT 64
- samp.pvr: taxi03 TXT height 32 != DAT 64
- samp.pvr: taxi04 TXT height 32 != DAT 64
- samp.pvr: TowAwayZoneSign TXT height 64 != DAT 128
- samp.pvr: tubelite TXT width 64 != DAT 128
- samp.pvr: vehicle_barrier01 TXT width 64 != DAT 128
- samp.pvr: vgsn_scrollsgn256 TXT height 128 != DAT 256
- samp.pvr: WallOven1 TXT width 128 != DAT 256
- samp.pvr: warlock01 TXT width 64 != DAT 128
- samp.pvr: Was_scrpyd_cyl_head TXT height 64 != DAT 128
- samp.pvr: watchtype1map TXT height 64 != DAT 128
- samp.pvr: watchtype2map TXT height 64 != DAT 128
- samp.pvr: watchtype3map TXT height 64 != DAT 128
- samp.pvr: watchtype4map TXT height 64 != DAT 128
- samp.pvr: watchtype5map TXT height 64 != DAT 128
- samp.pvr: watchtype6map TXT height 64 != DAT 128
- samp.pvr: watchtype7map TXT height 64 != DAT 128
- samp.pvr: watchtype8map TXT height 64 != DAT 128
- samp.pvr: watchtype9map TXT height 64 != DAT 128
- samp.pvr: watchtype10map TXT height 64 != DAT 128
- samp.pvr: watchtype11map TXT height 64 != DAT 128
- samp.pvr: watchtype12map TXT height 64 != DAT 128
- samp.pvr: watchtype13map TXT height 64 != DAT 128
- samp.pvr: watchtype14map TXT height 64 != DAT 128
- samp.pvr: watchtype15map TXT height 64 != DAT 128
- samp.pvr: whiteconc01 TXT width 64 != DAT 128
- samp.pvr: WMOICE TXT width 128 != DAT 256
- samp.pvr: WMOMIB TXT width 128 != DAT 256
- samp.pvr: WoodenStage1 TXT height 128 != DAT 256
- samp.pvr: Wrench1 TXT height 32 != DAT 64
- samp.pvr: ws_gayflag1 TXT width 64 != DAT 128
- samp.pvr: ZombotechNew2 TXT height 128 != DAT 256
- samp.pvr: PVRTC/other encoded records validated structurally but not decoded
- samp.unc: menu_mainmp TXT width 64 != DAT 256
- samp.unc: menu_mainmp TXT height 64 != DAT 256
- txd.360: carpback TXT height 4 != DAT 9
- txd.360: carplate TXT height 4 != DAT 9
- txd.360: white TXT height 4 != DAT 9
- txd.360: blkdot TXT height 4 != DAT 9
- txd.360: blue TXT height 4 != DAT 9
- Texture index spelling is radar_hostpital, not radar_hospital

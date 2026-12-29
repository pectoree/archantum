# Mobile TexDB Audit

- TXT indexes: 12
- DAT/TOC pairs: 13
- Passed / warning / failed: 4 / 0 / 9
- Records checked: 6483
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
- samp.pvr: failed; records=6; encodings={'DXT5': 6}; TMB=ok
  ERROR: csher2 at 0: unsupported encoding 0x8c02
  ERROR: DSHER2 at 43674: unsupported encoding 0x8c02
  ERROR: FemaleCopSkin1 at 87336: unsupported encoding 0x8c02
  ERROR: FemaleCopSkin2 at 129448: unsupported encoding 0x8c02
  ERROR: FemaleEmt1_work1f at 173166: unsupported encoding 0x8c02
  ERROR: lapd1 at 216856: unsupported encoding 0x8c02
  ERROR: lapdpc at 260416: unsupported encoding 0x8c02
  ERROR: lapdpd at 303772: unsupported encoding 0x8c02
  ERROR: lvpd1 at 347142: unsupported encoding 0x8c02
  ERROR: lvpd1a_st2g at 390776: unsupported encoding 0x8c02
  ERROR: sfpd1 at 434146: unsupported encoding 0x8c02
  ERROR: wfyclpd at 477656: unsupported encoding 0x8c02
  ERROR: mylogo at 521290: unsupported encoding 0x8c02
  ERROR: metalic128 at 854034: unsupported encoding 0x8c02
  ERROR: 711_walltemp at 864984: unsupported encoding 0x8c02
  ERROR: a51_map at 908632: unsupported encoding 0x8c02
  ERROR: a51_metal1 at 952364: unsupported encoding 0x8c02
  ERROR: a51_panels1 at 996096: unsupported encoding 0x8c02
  ERROR: Aascaff128 at 1007060: unsupported encoding 0x8c02
  ERROR: ab_carpethexi at 1015596: unsupported encoding 0x8c02
  ERROR: ab_clubloungewall at 1042634: unsupported encoding 0x8c02
  ERROR: ab_corwallupr at 1086212: unsupported encoding 0x8c02
  ERROR: ab_sheetSteel at 1129944: unsupported encoding 0x8c02
  ERROR: ab_tileDiamond at 1140908: unsupported encoding 0x8c02
  ERROR: ah_utilbor1 at 1184640: unsupported encoding 0x8c02
  ERROR: airvent_gz at 1195534: unsupported encoding 0x8c02
  ERROR: AlienLiquid1 at 1198306: unsupported encoding 0x8c02
  ERROR: alleygroundb256 at 1209270: unsupported encoding 0x8c02
  ERROR: Alumox64 at 1220234: unsupported encoding 0x8c02
  ERROR: Alumox64b at 1223006: unsupported encoding 0x8c02
  ERROR: Apple1 at 1225778: unsupported encoding 0x8c02
  ERROR: Apple2 at 1236742: unsupported encoding 0x8c02
  ERROR: ApplesGreen1 at 1247692: unsupported encoding 0x8c02
  ERROR: ApplesRed1 at 1258656: unsupported encoding 0x8c02
  ERROR: armyhelmet1 at 1269620: unsupported encoding 0x8c02
  ERROR: armyhelmet2 at 1272392: unsupported encoding 0x8c02
  ERROR: armyhelmet3 at 1275164: unsupported encoding 0x8c02
  ERROR: armyhelmet4 at 1277936: unsupported encoding 0x8c02
  ERROR: armyhelmet5 at 1280708: unsupported encoding 0x8c02
  ERROR: armyhelmet6 at 1283480: unsupported encoding 0x8c02
  ERROR: armyhelmet7 at 1286252: unsupported encoding 0x8c02
  ERROR: armyhelmet8 at 1289024: unsupported encoding 0x8c02
  ERROR: arrow-1 at 1291796: unsupported encoding 0x8c02
  ERROR: arrow-1-edge at 1294568: unsupported encoding 0x8c02
  ERROR: arrow-blue-outline-up at 1294840: unsupported encoding 0x8c02
  ERROR: arrowedges1 at 1303062: unsupported encoding 0x8c02
  ERROR: ArrowNoLeftSign at 1305300: unsupported encoding 0x8c02
  ERROR: ArrowNoRightSign at 1308016: unsupported encoding 0x8c02
  ERROR: ArrowNoStraightSign at 1310718: unsupported encoding 0x8c02
  ERROR: arrows3 at 1313448: unsupported encoding 0x8c02
  ERROR: auto_tune2 at 1315680: unsupported encoding 0x8c02
  ERROR: aztecas at 1326644: unsupported encoding 0x8c02
  ERROR: bacteria7-256x256 at 1337580: unsupported encoding 0x8c02
  ERROR: badge01 at 1381312: unsupported encoding 0x8c02
  ERROR: balaclava at 1384084: unsupported encoding 0x8c02
  ERROR: Balaclava1 at 1395020: unsupported encoding 0x8c02
  ERROR: balloon_basket01 at 1405984: unsupported encoding 0x8c02
  ERROR: balloon_poles01 at 1416948: unsupported encoding 0x8c02
  ERROR: balloon01 at 1419720: unsupported encoding 0x8c02
  ERROR: balloon02 at 1422492: unsupported encoding 0x8c02
  ERROR: balloon03 at 1425264: unsupported encoding 0x8c02
  ERROR: balloon04 at 1428036: unsupported encoding 0x8c02
  ERROR: balloon05 at 1430794: unsupported encoding 0x8c02
  ERROR: balloon06 at 1433552: unsupported encoding 0x8c02
  ERROR: balloon07 at 1436310: unsupported encoding 0x8c02
  ERROR: Banana1 at 1439082: unsupported encoding 0x8c02
  ERROR: Bandage1 at 1450004: unsupported encoding 0x8c02
  ERROR: BandagePack1 at 1460968: unsupported encoding 0x8c02
  ERROR: bandanablu at 1471918: unsupported encoding 0x8c02
  ERROR: bandanabluish at 1474690: unsupported encoding 0x8c02
  ERROR: bandanacamo at 1485654: unsupported encoding 0x8c02
  ERROR: bandanacheese at 1496618: unsupported encoding 0x8c02
  ERROR: bandanacloth1 at 1507582: unsupported encoding 0x8c02
  ERROR: bandanacloth2 at 1518546: unsupported encoding 0x8c02
  ERROR: bandanacloth3 at 1529510: unsupported encoding 0x8c02
  ERROR: bandanacloth4 at 1540474: unsupported encoding 0x8c02
  ERROR: bandanacloth5 at 1551438: unsupported encoding 0x8c02
  ERROR: bandanadots1 at 1562338: unsupported encoding 0x8c02
  ERROR: bandanaelec at 1573288: unsupported encoding 0x8c02
  ERROR: bandanaflag at 1584252: unsupported encoding 0x8c02
  ERROR: bandanafur at 1586992: unsupported encoding 0x8c02
  ERROR: bandanagold at 1597956: unsupported encoding 0x8c02
  ERROR: bandanaleaf at 1608920: unsupported encoding 0x8c02
  ERROR: bandanapurple at 1611692: unsupported encoding 0x8c02
  ERROR: bandanared at 1622656: unsupported encoding 0x8c02
  ERROR: bandanaredish at 1625428: unsupported encoding 0x8c02
  ERROR: bandanaskull at 1636392: unsupported encoding 0x8c02
  ERROR: bandanataidai at 1638984: unsupported encoding 0x8c02
  ERROR: bandanathingy at 1649948: unsupported encoding 0x8c02
  ERROR: bandanawash1 at 1660912: unsupported encoding 0x8c02
  ERROR: bandanazigzag at 1671876: unsupported encoding 0x8c02
  ERROR: bandblack at 1682826: unsupported encoding 0x8c02
  ERROR: bandblue at 1693790: unsupported encoding 0x8c02
  ERROR: bandgang at 1704754: unsupported encoding 0x8c02
  ERROR: banding9_64HV at 1715718: unsupported encoding 0x8c02
  ERROR: barbedwire1 at 1718490: unsupported encoding 0x8c02
  ERROR: basket_flamers01 at 1729082: unsupported encoding 0x8c02
  ERROR: bassguitar01 at 1731724: unsupported encoding 0x8c02
  ERROR: bboardblank_law at 1742262: unsupported encoding 0x8c02
  ERROR: Bdup_Clock at 1753212: unsupported encoding 0x8c02
  ERROR: BeachSide-Sign at 1796930: unsupported encoding 0x8c02
  ERROR: beetles1 at 1840452: unsupported encoding 0x8c02
  ERROR: beetles5 at 1851416: unsupported encoding 0x8c02
  ERROR: beretblk at 1861596: unsupported encoding 0x8c02
  ERROR: beretmap1 at 1861868: unsupported encoding 0x8c02
  ERROR: beretmap2 at 1872664: unsupported encoding 0x8c02
  ERROR: beretred at 1883174: unsupported encoding 0x8c02
  ERROR: bevdoor01_law at 1883446: unsupported encoding 0x8c02
  ERROR: Black at 1927108: unsupported encoding 0x8c02
  ERROR: black32 at 1927892: unsupported encoding 0x8c02
  ERROR: block at 1928676: unsupported encoding 0x8c02
  ERROR: BLOCK2 at 1939640: unsupported encoding 0x8c02
  ERROR: blue at 1950604: unsupported encoding 0x8c02
  ERROR: blue-512x512 at 1951388: unsupported encoding 0x8c02
  ERROR: BlueArrowLeft at 1989194: unsupported encoding 0x8c02
  ERROR: BlueArrowRight at 1991952: unsupported encoding 0x8c02
  ERROR: BlueArrowStraight at 1994710: unsupported encoding 0x8c02
  ERROR: BlueDirt1 at 1997482: unsupported encoding 0x8c02
  ERROR: bluefoil at 2040866: unsupported encoding 0x8c02
  ERROR: BlueWall1 at 2043638: unsupported encoding 0x8c02
  ERROR: BnGDecoration1 at 2054588: unsupported encoding 0x8c02
  ERROR: boater at 2064370: unsupported encoding 0x8c02
  ERROR: bow_abpave_gen at 2066988: unsupported encoding 0x8c02
  ERROR: Bow_Loadingbay_Door at 2110720: unsupported encoding 0x8c02
  ERROR: bowler at 2121628: unsupported encoding 0x8c02
  ERROR: bowlerblue at 2124106: unsupported encoding 0x8c02
  ERROR: bowlergang at 2126626: unsupported encoding 0x8c02
  ERROR: bowlerred at 2129090: unsupported encoding 0x8c02
  ERROR: bowlerwhite at 2131526: unsupported encoding 0x8c02
  ERROR: bowleryellow at 2134242: unsupported encoding 0x8c02
  ERROR: boxingcap at 2136664: unsupported encoding 0x8c02
  ERROR: BreadLoaf1 at 2139296: unsupported encoding 0x8c02
  ERROR: brick008 at 2150260: unsupported encoding 0x8c02
  ERROR: bridgeframe2 at 2161224: unsupported encoding 0x8c02
  ERROR: brown013 at 2171000: unsupported encoding 0x8c02
  ERROR: brownmetalcopy at 2181964: unsupported encoding 0x8c02
  ERROR: BrownWall1 at 2184736: unsupported encoding 0x8c02
  ERROR: bucket01 at 2195700: unsupported encoding 0x8c02
  ERROR: bullhorns01 at 2198472: unsupported encoding 0x8c02
  ERROR: Bunting at 2242204: unsupported encoding 0x8c02
  ERROR: burgerfront at 2271942: unsupported encoding 0x8c02
  ERROR: burgertop at 2274714: unsupported encoding 0x8c02
  ERROR: burglry_wall3 at 2277486: unsupported encoding 0x8c02
  ERROR: cagesign at 2288450: unsupported encoding 0x8c02
  ERROR: Cakes at 2291208: unsupported encoding 0x8c02
  ERROR: cane01 at 2302068: unsupported encoding 0x8c02
  ERROR: capblk at 2304826: unsupported encoding 0x8c02
  ERROR: capblue at 2307570: unsupported encoding 0x8c02
  ERROR: capgang at 2310342: unsupported encoding 0x8c02
  ERROR: capitol1_LAwN at 2313100: unsupported encoding 0x8c02
  ERROR: capitol2_LAwN at 2356832: unsupported encoding 0x8c02
  ERROR: capitol3_LAwN at 2376982: unsupported encoding 0x8c02
  ERROR: capitolwin1_LAwN_New at 2420602: unsupported encoding 0x8c02
  ERROR: capitolwin1_lawn2 at 2455102: unsupported encoding 0x8c02
  ERROR: capknitblk at 2498722: unsupported encoding 0x8c02
  ERROR: capknitgrn at 2509686: unsupported encoding 0x8c02
  ERROR: cappolice at 2520650: unsupported encoding 0x8c02
  ERROR: captruck at 2531530: unsupported encoding 0x8c02
  ERROR: cardboard4 at 2542242: unsupported encoding 0x8c02
  ERROR: cardboard4-2 at 2553206: unsupported encoding 0x8c02
  ERROR: cardboard4-12 at 2564170: unsupported encoding 0x8c02
  ERROR: cardboard4-16 at 2575134: unsupported encoding 0x8c02
  ERROR: cardboard4-21 at 2586098: unsupported encoding 0x8c02
  ERROR: carp11s at 2597062: unsupported encoding 0x8c02
  ERROR: Carpet4-256x256 at 2608026: unsupported encoding 0x8c02
  ERROR: carpet5-256x256 at 2651758: unsupported encoding 0x8c02
  ERROR: carpet12-256x256 at 2695490: unsupported encoding 0x8c02
  ERROR: carpet13-256x256 at 2739222: unsupported encoding 0x8c02
  ERROR: carpet14-256x256 at 2782954: unsupported encoding 0x8c02
  ERROR: carpet15-256x256 at 2826686: unsupported encoding 0x8c02
  ERROR: carpet16-256x256 at 2870418: unsupported encoding 0x8c02
  ERROR: carpet17-256x256 at 2914150: unsupported encoding 0x8c02
  ERROR: Carpet19-128x128 at 2957882: unsupported encoding 0x8c02
  ERROR: carshowwin2 at 2968846: unsupported encoding 0x8c02
  ERROR: Cauldron1 at 2979670: unsupported encoding 0x8c02
  ERROR: ceiling_256 at 2990192: unsupported encoding 0x8c02
  ERROR: CeilingTiles3-128x128 at 3001156: unsupported encoding 0x8c02
  ERROR: CeilingTiles4-128x128 at 3012106: unsupported encoding 0x8c02
  ERROR: checkeredarrows1 at 3023056: unsupported encoding 0x8c02
  ERROR: ChevronLeftSign at 3032798: unsupported encoding 0x8c02
  ERROR: ChevronLeftSign2 at 3041982: unsupported encoding 0x8c02
  ERROR: ChevronRightSign at 3051902: unsupported encoding 0x8c02
  ERROR: ChevronRightSign2 at 3061122: unsupported encoding 0x8c02
  ERROR: Chrome at 3071058: unsupported encoding 0x8c02
  ERROR: chromegrill8 at 3111420: unsupported encoding 0x8c02
  ERROR: CigarettePack1 at 3122370: unsupported encoding 0x8c02
  ERROR: Ciggy1 at 3133110: unsupported encoding 0x8c02
  ERROR: cj_black_metal at 3144060: unsupported encoding 0x8c02
  ERROR: CJ_BREAD_1 at 3144784: unsupported encoding 0x8c02
  ERROR: CJ_BREAD_2 at 3155748: unsupported encoding 0x8c02
  ERROR: CJ_CASE_BROWN at 3158520: unsupported encoding 0x8c02
  ERROR: CJ_FAG_BUT at 3202252: unsupported encoding 0x8c02
  ERROR: cj_hay2 at 3213020: unsupported encoding 0x8c02
  ERROR: CJ_LAMPPOST1 at 3223984: unsupported encoding 0x8c02
  ERROR: cj_lightwood at 3226756: unsupported encoding 0x8c02
  ERROR: CJ_o2Tank at 3237720: unsupported encoding 0x8c02
  ERROR: CJ_POLISHED at 3281452: unsupported encoding 0x8c02
  ERROR: CJ_SHEET2 at 3292416: unsupported encoding 0x8c02
  ERROR: CJ_SLATEDWOOD at 3303380: unsupported encoding 0x8c02
  ERROR: cj_smallbat at 3314344: unsupported encoding 0x8c02
  ERROR: cj_socket at 3325308: unsupported encoding 0x8c02
  ERROR: CJ_STEAK at 3336272: unsupported encoding 0x8c02
  ERROR: cj_white_wall2 at 3339044: unsupported encoding 0x8c02
  ERROR: CJ-COUCHL1 at 3349966: unsupported encoding 0x8c02
  ERROR: cl_of_wltemp at 3393698: unsupported encoding 0x8c02
  ERROR: Coffemachine at 3429192: unsupported encoding 0x8c02
  ERROR: coffin_handle01 at 3440156: unsupported encoding 0x8c02
  ERROR: coffin_side01 at 3483408: unsupported encoding 0x8c02
  ERROR: coffin_top01 at 3486180: unsupported encoding 0x8c02
  ERROR: comptdoor3 at 3529912: unsupported encoding 0x8c02
  ERROR: conc_wall2_128H at 3540876: unsupported encoding 0x8c02
  ERROR: concrete12 at 3584608: unsupported encoding 0x8c02
  ERROR: concretegroundl1_256 at 3595572: unsupported encoding 0x8c02
  ERROR: concretemanky1 at 3639304: unsupported encoding 0x8c02
  ERROR: concreteoldpainted1 at 3650268: unsupported encoding 0x8c02
  ERROR: cookie at 3661232: unsupported encoding 0x8c02
  ERROR: copbtm_brown at 3671154: unsupported encoding 0x8c02
  ERROR: CopHolster1 at 3681880: unsupported encoding 0x8c02
  ERROR: cowboy at 3684370: unsupported encoding 0x8c02
  ERROR: cowboyhat1 at 3695334: unsupported encoding 0x8c02
  ERROR: cowboyhat3 at 3739066: unsupported encoding 0x8c02
  ERROR: cowboyhat4 at 3782630: unsupported encoding 0x8c02
  ERROR: cowboyhat5 at 3826236: unsupported encoding 0x8c02
  ERROR: Cross1 at 3869968: unsupported encoding 0x8c02
  ERROR: CrossIntersSign at 3872740: unsupported encoding 0x8c02
  ERROR: cscamera01 at 3875386: unsupported encoding 0x8c02
  ERROR: cscamera02 at 3886308: unsupported encoding 0x8c02
  ERROR: cscamera03 at 3897272: unsupported encoding 0x8c02
  ERROR: csrope02 at 3908222: unsupported encoding 0x8c02
  ERROR: cw2_mountdirt at 3919186: unsupported encoding 0x8c02
  ERROR: cw2_mountdirtscree at 3962918: unsupported encoding 0x8c02
  ERROR: cw2_mountdirtscree2 at 4006650: unsupported encoding 0x8c02
  ERROR: cw2_mountdirtscree3 at 4050382: unsupported encoding 0x8c02
  ERROR: cw2_mountrock at 4094114: unsupported encoding 0x8c02
  ERROR: cw2_mounttrail at 4137846: unsupported encoding 0x8c02
  ERROR: dam_terazzo at 4181578: unsupported encoding 0x8c02
  ERROR: Dancea at 4225310: unsupported encoding 0x8c02
  ERROR: DanceFloor1 at 4268510: unsupported encoding 0x8c02
  ERROR: darkblue at 4311626: unsupported encoding 0x8c02
  ERROR: DarkWood1 at 4312410: unsupported encoding 0x8c02
  ERROR: decobuild2b_LAn at 4356044: unsupported encoding 0x8c02
  ERROR: deer01 at 4399776: unsupported encoding 0x8c02
  ERROR: des_bull at 4410740: unsupported encoding 0x8c02
  ERROR: des_bullheid at 4454346: unsupported encoding 0x8c02
  ERROR: des_dirt1 at 4457100: unsupported encoding 0x8c02
  ERROR: des_elepylon at 4500832: unsupported encoding 0x8c02
  ERROR: desgreengrass at 4526868: unsupported encoding 0x8c02
  ERROR: Detective1 at 4570600: unsupported encoding 0x8c02
  ERROR: Detective2 at 4573372: unsupported encoding 0x8c02
  ERROR: Detective3 at 4576144: unsupported encoding 0x8c02
  ERROR: DoNotEnterSign at 4578916: unsupported encoding 0x8c02
  ERROR: DoorEdited1 at 4581604: unsupported encoding 0x8c02
  ERROR: DoorKey1 at 4625196: unsupported encoding 0x8c02
  ERROR: dt_office_gls_text at 4633468: unsupported encoding 0x8c02
  ERROR: dt_officewall1 at 4636226: unsupported encoding 0x8c02
  ERROR: dt_officewall2 at 4638872: unsupported encoding 0x8c02
  ERROR: dt_officewall3 at 4649640: unsupported encoding 0x8c02
  ERROR: dt_officflr1 at 4652412: unsupported encoding 0x8c02
  ERROR: dt_officflr2 at 4655184: unsupported encoding 0x8c02
  ERROR: dts_elevator_buttons at 4657956: unsupported encoding 0x8c02
  ERROR: dts_elevator_carpet1 at 4660728: unsupported encoding 0x8c02
  ERROR: dts_elevator_carpet2 at 4671692: unsupported encoding 0x8c02
  ERROR: dts_elevator_carpet3 at 4672416: unsupported encoding 0x8c02
  ERROR: dts_elevator_ceiling at 4683380: unsupported encoding 0x8c02
  ERROR: dts_elevator_door at 4694330: unsupported encoding 0x8c02
  ERROR: dts_elevator_floors at 4705294: unsupported encoding 0x8c02
  ERROR: dts_elevator_woodpanel at 4708066: unsupported encoding 0x8c02
  ERROR: duskyred_64 at 4710838: unsupported encoding 0x8c02
  ERROR: dwmolc2 at 4713610: unsupported encoding 0x8c02
  ERROR: easter_egg01 at 4754264: unsupported encoding 0x8c02
  ERROR: easter_egg02 at 4764108: unsupported encoding 0x8c02
  ERROR: easter_egg03 at 4774876: unsupported encoding 0x8c02
  ERROR: easter_egg04 at 4785826: unsupported encoding 0x8c02
  ERROR: easter_egg05 at 4796734: unsupported encoding 0x8c02
  ERROR: elecbox2 at 4807698: unsupported encoding 0x8c02
  ERROR: elvishair at 4818662: unsupported encoding 0x8c02
  ERROR: emergencylights64 at 4829612: unsupported encoding 0x8c02
  ERROR: enex at 4832384: unsupported encoding 0x8c02
  ERROR: enexmarker1 at 4832884: unsupported encoding 0x8c02
  ERROR: enexmarker1-2 at 4840704: unsupported encoding 0x8c02
  ERROR: enexmarker4-2 at 4841488: unsupported encoding 0x8c02
  ERROR: enexmarker4-3 at 4842272: unsupported encoding 0x8c02
  ERROR: enexmarker4-4 at 4843056: unsupported encoding 0x8c02
  ERROR: Est_corridor_ceiling at 4843840: unsupported encoding 0x8c02
  ERROR: eyepatch at 4854804: unsupported encoding 0x8c02
  ERROR: face_afro at 4857576: unsupported encoding 0x8c02
  ERROR: faglite at 4868526: unsupported encoding 0x8c02
  ERROR: FBI_ID_Card at 4878264: unsupported encoding 0x8c02
  ERROR: FBI_Logo at 4878988: unsupported encoding 0x8c02
  ERROR: fencekb_64h at 4879712: unsupported encoding 0x8c02
  ERROR: FenceSection1 at 4882434: unsupported encoding 0x8c02
  ERROR: fire_esc_fence at 4919314: unsupported encoding 0x8c02
  ERROR: fire_hat01 at 4922086: unsupported encoding 0x8c02
  ERROR: fire_hat02 at 4924844: unsupported encoding 0x8c02
  ERROR: firewood1 at 4927588: unsupported encoding 0x8c02
  ERROR: firewood2 at 4938552: unsupported encoding 0x8c02
  ERROR: Fish1 at 4941324: unsupported encoding 0x8c02
  ERROR: floormetal1 at 4950370: unsupported encoding 0x8c02
  ERROR: flyingv01 at 4961334: unsupported encoding 0x8c02
  ERROR: foil1-128x128 at 4968310: unsupported encoding 0x8c02
  ERROR: foil2-128x128 at 4979274: unsupported encoding 0x8c02
  ERROR: foil3-128x128 at 4990238: unsupported encoding 0x8c02
  ERROR: foil4-128x128 at 5001202: unsupported encoding 0x8c02
  ERROR: foil5-128x128 at 5012166: unsupported encoding 0x8c02
  ERROR: FootBridge-Diffuse at 5023130: unsupported encoding 0x8c02
  ERROR: forsale01 at 5066862: unsupported encoding 0x8c02
  ERROR: frontyard at 5077532: unsupported encoding 0x8c02
  ERROR: garagedoor5_law at 5088464: unsupported encoding 0x8c02
  ERROR: garbagepile1 at 5132098: unsupported encoding 0x8c02
  ERROR: gaskmask01 at 5143062: unsupported encoding 0x8c02
  ERROR: GB_Pan01 at 5145820: unsupported encoding 0x8c02
  ERROR: gen_chrome at 5188642: unsupported encoding 0x8c02
  ERROR: Gen_Log at 5199606: unsupported encoding 0x8c02
  ERROR: Gen_Log_End at 5210570: unsupported encoding 0x8c02
  ERROR: gen_white at 5221534: unsupported encoding 0x8c02
  ERROR: gg_end_LOD_3 at 5224306: unsupported encoding 0x8c02
  ERROR: gimp at 5227078: unsupported encoding 0x8c02
  ERROR: glass_office1 at 5267514: unsupported encoding 0x8c02
  ERROR: glass_office3 at 5311008: unsupported encoding 0x8c02
  ERROR: glass_office4 at 5311732: unsupported encoding 0x8c02
  ERROR: glass_office5 at 5312456: unsupported encoding 0x8c02
  ERROR: glass_office6 at 5313180: unsupported encoding 0x8c02
  ERROR: glass_office7 at 5313904: unsupported encoding 0x8c02
  ERROR: glass_office8 at 5314628: unsupported encoding 0x8c02
  ERROR: glass1 at 5315352: unsupported encoding 0x8c02
  ERROR: glassbullethole1 at 5318124: unsupported encoding 0x8c02
  ERROR: glassestype1map at 5329088: unsupported encoding 0x8c02
  ERROR: glassestype2map at 5339488: unsupported encoding 0x8c02
  ERROR: glassestype3map at 5349854: unsupported encoding 0x8c02
  ERROR: glassestype4map at 5360136: unsupported encoding 0x8c02
  ERROR: glassestype5map at 5370488: unsupported encoding 0x8c02
  ERROR: glassestype6map at 5380806: unsupported encoding 0x8c02
  ERROR: glassestype7map at 5391178: unsupported encoding 0x8c02
  ERROR: glassestype8map at 5401230: unsupported encoding 0x8c02
  ERROR: glassestype9map at 5411562: unsupported encoding 0x8c02
  ERROR: glassestype10map at 5421936: unsupported encoding 0x8c02
  ERROR: glassestype11map at 5431510: unsupported encoding 0x8c02
  ERROR: glassestype12map at 5441564: unsupported encoding 0x8c02
  ERROR: glassestype13map at 5449434: unsupported encoding 0x8c02
  ERROR: glassestype14map at 5457214: unsupported encoding 0x8c02
  ERROR: glassestype15map at 5465120: unsupported encoding 0x8c02
  ERROR: glassestype16map at 5472990: unsupported encoding 0x8c02
  ERROR: glassestype17map at 5480846: unsupported encoding 0x8c02
  ERROR: glassestype18map at 5483548: unsupported encoding 0x8c02
  ERROR: glassestype19map at 5486264: unsupported encoding 0x8c02
  ERROR: glassestype20map at 5488980: unsupported encoding 0x8c02
  ERROR: glassestype21map at 5491682: unsupported encoding 0x8c02
  ERROR: glassestype22map at 5494384: unsupported encoding 0x8c02
  ERROR: glassestype23map at 5497072: unsupported encoding 0x8c02
  ERROR: glassestype24map at 5499774: unsupported encoding 0x8c02
  ERROR: glassestype25map at 5502476: unsupported encoding 0x8c02
  ERROR: glassestype26map at 5505188: unsupported encoding 0x8c02
  ERROR: glassestype27map at 5507900: unsupported encoding 0x8c02
  ERROR: glassestype28map at 5510612: unsupported encoding 0x8c02
  ERROR: glassestype29map at 5513240: unsupported encoding 0x8c02
  ERROR: glassestype30map at 5515798: unsupported encoding 0x8c02
  ERROR: GOflag2 at 5518468: unsupported encoding 0x8c02
  ERROR: GOflag3 at 5521240: unsupported encoding 0x8c02
  ERROR: gold128 at 5524012: unsupported encoding 0x8c02
  ERROR: goldplated1 at 5526784: unsupported encoding 0x8c02
  ERROR: grassdry_128HV at 5570516: unsupported encoding 0x8c02
  ERROR: grassshort2long256 at 5581480: unsupported encoding 0x8c02
  ERROR: Grating3 at 5592444: unsupported encoding 0x8c02
  ERROR: green at 5603408: unsupported encoding 0x8c02
  ERROR: green-2 at 5604192: unsupported encoding 0x8c02
  ERROR: GreenBackgroundSign at 5604976: unsupported encoding 0x8c02
  ERROR: GreenDirt1 at 5610130: unsupported encoding 0x8c02
  ERROR: grey at 5653420: unsupported encoding 0x8c02
  ERROR: grey002 at 5654204: unsupported encoding 0x8c02
  ERROR: grey-10-percent at 5665168: unsupported encoding 0x8c02
  ERROR: grey-20-percent at 5665952: unsupported encoding 0x8c02
  ERROR: grey-30-percent at 5666736: unsupported encoding 0x8c02
  ERROR: grey-40-percent at 5667520: unsupported encoding 0x8c02
  ERROR: grey-60-percent at 5668304: unsupported encoding 0x8c02
  ERROR: grey-70-percent at 5669088: unsupported encoding 0x8c02
  ERROR: grey-80-percent at 5669872: unsupported encoding 0x8c02
  ERROR: grey-90-percent at 5670656: unsupported encoding 0x8c02
  ERROR: grey-93-percent at 5671440: unsupported encoding 0x8c02
  ERROR: grey-95-percent at 5672224: unsupported encoding 0x8c02
  ERROR: greyground256 at 5673008: unsupported encoding 0x8c02
  ERROR: greywallc128 at 5683972: unsupported encoding 0x8c02
  ERROR: grove at 5694936: unsupported encoding 0x8c02
  ERROR: gtasamapbit1 at 5705872: unsupported encoding 0x8c02
  ERROR: gtasamapbit2 at 5749604: unsupported encoding 0x8c02
  ERROR: gtasamapbit3 at 5793336: unsupported encoding 0x8c02
  ERROR: gtasamapbit4 at 5837068: unsupported encoding 0x8c02
  ERROR: gtasavectormap1 at 5880786: unsupported encoding 0x8c02
  ERROR: gun_melee at 5924518: unsupported encoding 0x8c02
  ERROR: gunz at 5927290: unsupported encoding 0x8c02
  ERROR: gym_floor5 at 5938254: unsupported encoding 0x8c02
  ERROR: gymshop1_LAe at 5981986: unsupported encoding 0x8c02
  ERROR: gymshop2_LAe at 5992852: unsupported encoding 0x8c02
  ERROR: handcuffs01 at 6003802: unsupported encoding 0x8c02
  ERROR: HandcuffsBlack1 at 6006574: unsupported encoding 0x8c02
  ERROR: handle2 at 6017026: unsupported encoding 0x8c02
  ERROR: hardhat2map at 6058560: unsupported encoding 0x8c02
  ERROR: hardhat3map at 6090736: unsupported encoding 0x8c02
  ERROR: hatmancblk at 6121516: unsupported encoding 0x8c02
  ERROR: hatmancplaid at 6121660: unsupported encoding 0x8c02
  ERROR: hatmap1 at 6122384: unsupported encoding 0x8c02
  ERROR: hatmap2 at 6133206: unsupported encoding 0x8c02
  ERROR: hatmap3 at 6143708: unsupported encoding 0x8c02
  ERROR: hattiger at 6154672: unsupported encoding 0x8c02
  ERROR: hazardtile6 at 6157444: unsupported encoding 0x8c02
  ERROR: hazardtile13 at 6160216: unsupported encoding 0x8c02
  ERROR: hazardtile13-128x128 at 6162988: unsupported encoding 0x8c02
  ERROR: hazardtile15-3 at 6173952: unsupported encoding 0x8c02
  ERROR: hazardtile19-2 at 6184846: unsupported encoding 0x8c02
  ERROR: hazardwall2 at 6195810: unsupported encoding 0x8c02
  ERROR: headphones01 at 6206774: unsupported encoding 0x8c02
  ERROR: headphones02 at 6209430: unsupported encoding 0x8c02
  ERROR: headphones03 at 6211662: unsupported encoding 0x8c02
  ERROR: headphones04 at 6214434: unsupported encoding 0x8c02
  ERROR: Heliconcrete at 6217150: unsupported encoding 0x8c02
  ERROR: helipad_bits at 6260882: unsupported encoding 0x8c02
  ERROR: helmet at 6271846: unsupported encoding 0x8c02
  ERROR: helmet2 at 6274576: unsupported encoding 0x8c02
  ERROR: helmetmap1 at 6277292: unsupported encoding 0x8c02
  ERROR: helmetmap2 at 6280022: unsupported encoding 0x8c02
  ERROR: helmetmap3 at 6290916: unsupported encoding 0x8c02
  ERROR: hilcouwall2 at 6293646: unsupported encoding 0x8c02
  ERROR: hockeymask at 6304610: unsupported encoding 0x8c02
  ERROR: hockeymask2 at 6307172: unsupported encoding 0x8c02
  ERROR: hockeymask3 at 6309718: unsupported encoding 0x8c02
  ERROR: hoodyhat1 at 6312264: unsupported encoding 0x8c02
  ERROR: hoodyhat2 at 6320008: unsupported encoding 0x8c02
  ERROR: hoodyhat3 at 6330958: unsupported encoding 0x8c02
  ERROR: hospital_wall2 at 6341670: unsupported encoding 0x8c02
  ERROR: hospital3_sfw at 6381864: unsupported encoding 0x8c02
  ERROR: hotdog01 at 6425596: unsupported encoding 0x8c02
  ERROR: invisible at 6426320: unsupported encoding 0x8c02
  ERROR: jumpside1_256 at 6426354: unsupported encoding 0x8c02
  ERROR: jumptop1_128 at 6437304: unsupported encoding 0x8c02
  ERROR: kb_kit_wal1 at 6448268: unsupported encoding 0x8c02
  ERROR: kb_sheet_pilay2 at 6459232: unsupported encoding 0x8c02
  ERROR: kbcornice_2_128 at 6470196: unsupported encoding 0x8c02
  ERROR: kbedhead at 6481118: unsupported encoding 0x8c02
  ERROR: kbedside at 6483820: unsupported encoding 0x8c02
  ERROR: kilotray at 6494784: unsupported encoding 0x8c02
  ERROR: knot_wood128 at 6505600: unsupported encoding 0x8c02
  ERROR: knot_woodpaint128 at 6516564: unsupported encoding 0x8c02
  ERROR: la_carp3 at 6527528: unsupported encoding 0x8c02
  ERROR: LaptopSAMP1 at 6538492: unsupported encoding 0x8c02
  ERROR: LaptopScreen1 at 6549152: unsupported encoding 0x8c02
  ERROR: LaptopScreen2 at 6560116: unsupported encoding 0x8c02
  ERROR: LaptopScreen3 at 6569436: unsupported encoding 0x8c02
  ERROR: laserbeam-2-64x64 at 6575540: unsupported encoding 0x8c02
  ERROR: laserbeam-3-64x64 at 6578372: unsupported encoding 0x8c02
  ERROR: laserbeam-4-64x64 at 6581204: unsupported encoding 0x8c02
  ERROR: laserbeam-5-64x64 at 6584036: unsupported encoding 0x8c02
  ERROR: laserbeam-6-64x64 at 6586868: unsupported encoding 0x8c02
  ERROR: laserbeam64x64 at 6589700: unsupported encoding 0x8c02
  ERROR: laserwarninglabel at 6592532: unsupported encoding 0x8c02
  ERROR: lasjmscruffwall3 at 6593256: unsupported encoding 0x8c02
  ERROR: lava1 at 6636988: unsupported encoding 0x8c02
  ERROR: lavalake at 6647952: unsupported encoding 0x8c02
  ERROR: LeftCurveSign at 6658916: unsupported encoding 0x8c02
  ERROR: LeftTurnSign at 6661520: unsupported encoding 0x8c02
  ERROR: LegHam1 at 6664166: unsupported encoding 0x8c02
  ERROR: liftdoors_kb_256 at 6674952: unsupported encoding 0x8c02
  ERROR: lightbar1 at 6685888: unsupported encoding 0x8c02
  ERROR: lightblue at 6725658: unsupported encoding 0x8c02
  ERROR: lightning2-3 at 6726442: unsupported encoding 0x8c02
  ERROR: lighton at 6729654: unsupported encoding 0x8c02
  ERROR: LightSwitch1 at 6740618: unsupported encoding 0x8c02
  ERROR: LightSwitch2 at 6743390: unsupported encoding 0x8c02
  ERROR: LightSwitch3 at 6746134: unsupported encoding 0x8c02
  ERROR: lime at 6757010: unsupported encoding 0x8c02
  ERROR: line at 6757794: unsupported encoding 0x8c02
  ERROR: lombard_build3_1 at 6768758: unsupported encoding 0x8c02
  ERROR: lsmall_window01 at 6812210: unsupported encoding 0x8c02
  ERROR: LSSkyScraper1Windows at 6812482: unsupported encoding 0x8c02
  ERROR: mallint01 at 6854534: unsupported encoding 0x8c02
  ERROR: mapicon2 at 6865498: unsupported encoding 0x8c02
  ERROR: mapicon3 at 6865710: unsupported encoding 0x8c02
  ERROR: mapicon4 at 6865922: unsupported encoding 0x8c02
  ERROR: mapicon5 at 6866134: unsupported encoding 0x8c02
  ERROR: mapicon6 at 6866346: unsupported encoding 0x8c02
  ERROR: mapicon7 at 6866558: unsupported encoding 0x8c02
  ERROR: mapicon8 at 6866770: unsupported encoding 0x8c02
  ERROR: mapicon9 at 6866964: unsupported encoding 0x8c02
  ERROR: mapicon10 at 6867176: unsupported encoding 0x8c02
  ERROR: mapicon11 at 6867388: unsupported encoding 0x8c02
  ERROR: mapicon12 at 6867600: unsupported encoding 0x8c02
  ERROR: mapicon13 at 6867812: unsupported encoding 0x8c02
  ERROR: mapicon14 at 6868024: unsupported encoding 0x8c02
  ERROR: mapicon15 at 6868236: unsupported encoding 0x8c02
  ERROR: mapicon16 at 6868448: unsupported encoding 0x8c02
  ERROR: mapicon17 at 6868660: unsupported encoding 0x8c02
  ERROR: mapicon18 at 6868872: unsupported encoding 0x8c02
  ERROR: mapicon19 at 6869084: unsupported encoding 0x8c02
  ERROR: mapicon20 at 6869296: unsupported encoding 0x8c02
  ERROR: mapicon21 at 6869508: unsupported encoding 0x8c02
  ERROR: mapicon22 at 6869720: unsupported encoding 0x8c02
  ERROR: mapicon23 at 6869932: unsupported encoding 0x8c02
  ERROR: mapicon24 at 6870144: unsupported encoding 0x8c02
  ERROR: mapicon25 at 6870356: unsupported encoding 0x8c02
  ERROR: mapicon26 at 6870568: unsupported encoding 0x8c02
  ERROR: mapicon27 at 6870780: unsupported encoding 0x8c02
  ERROR: mapicon28 at 6870992: unsupported encoding 0x8c02
  ERROR: mapicon29 at 6871204: unsupported encoding 0x8c02
  ERROR: mapicon30 at 6871416: unsupported encoding 0x8c02
  ERROR: mapicon31 at 6871628: unsupported encoding 0x8c02
  ERROR: mapicon31-2 at 6871840: unsupported encoding 0x8c02
  ERROR: mapicon31-3 at 6872052: unsupported encoding 0x8c02
  ERROR: mapicon31-4 at 6872264: unsupported encoding 0x8c02
  ERROR: mapicon31-5 at 6872476: unsupported encoding 0x8c02
  ERROR: mapicon32 at 6872688: unsupported encoding 0x8c02
  ERROR: mapicon33 at 6872900: unsupported encoding 0x8c02
  ERROR: mapicon34 at 6873112: unsupported encoding 0x8c02
  ERROR: mapicon35 at 6873324: unsupported encoding 0x8c02
  ERROR: mapicon36 at 6873536: unsupported encoding 0x8c02
  ERROR: mapicon37 at 6873748: unsupported encoding 0x8c02
  ERROR: mapicon38 at 6873960: unsupported encoding 0x8c02
  ERROR: mapicon39 at 6874172: unsupported encoding 0x8c02
  ERROR: mapicon40 at 6874366: unsupported encoding 0x8c02
  ERROR: mapicon41 at 6874560: unsupported encoding 0x8c02
  ERROR: mapicon42 at 6874754: unsupported encoding 0x8c02
  ERROR: mapicon43 at 6874966: unsupported encoding 0x8c02
  ERROR: mapicon44 at 6875178: unsupported encoding 0x8c02
  ERROR: mapicon45 at 6875390: unsupported encoding 0x8c02
  ERROR: mapicon46 at 6875602: unsupported encoding 0x8c02
  ERROR: mapicon47 at 6875796: unsupported encoding 0x8c02
  ERROR: mapicon48 at 6876008: unsupported encoding 0x8c02
  ERROR: mapicon49 at 6876220: unsupported encoding 0x8c02
  ERROR: mapicon50 at 6876414: unsupported encoding 0x8c02
  ERROR: mapicon51 at 6876608: unsupported encoding 0x8c02
  ERROR: mapicon52 at 6876820: unsupported encoding 0x8c02
  ERROR: mapicon53 at 6877032: unsupported encoding 0x8c02
  ERROR: mapicon54 at 6877244: unsupported encoding 0x8c02
  ERROR: mapicon55 at 6877456: unsupported encoding 0x8c02
  ERROR: mapicon56 at 6877668: unsupported encoding 0x8c02
  ERROR: mapicon57 at 6877880: unsupported encoding 0x8c02
  ERROR: mapicon58 at 6878092: unsupported encoding 0x8c02
  ERROR: mapicon59 at 6878304: unsupported encoding 0x8c02
  ERROR: mapicon60 at 6878516: unsupported encoding 0x8c02
  ERROR: mapicon61 at 6878728: unsupported encoding 0x8c02
  ERROR: mapicon62 at 6878940: unsupported encoding 0x8c02
  ERROR: mapicon63 at 6879152: unsupported encoding 0x8c02
  ERROR: mapiconfire1 at 6879332: unsupported encoding 0x8c02
  ERROR: mapiconlight1 at 6880056: unsupported encoding 0x8c02
  ERROR: mapiconnew11 at 6880780: unsupported encoding 0x8c02
  ERROR: mapiconnew12 at 6880992: unsupported encoding 0x8c02
  ERROR: mapiconnew13 at 6881204: unsupported encoding 0x8c02
  ERROR: mapiconnew14 at 6881416: unsupported encoding 0x8c02
  ERROR: mapiconnew15 at 6881628: unsupported encoding 0x8c02
  ERROR: mapiconnew16 at 6881840: unsupported encoding 0x8c02
  ERROR: mapiconnew17 at 6882052: unsupported encoding 0x8c02
  ERROR: mapiconnew18 at 6882264: unsupported encoding 0x8c02
  ERROR: mapiconnew19 at 6882476: unsupported encoding 0x8c02
  ERROR: mapiconnew20 at 6882688: unsupported encoding 0x8c02
  ERROR: marb002 at 6882900: unsupported encoding 0x8c02
  ERROR: MaterialText1 at 6893864: unsupported encoding 0x8c02
  ERROR: MeatTray1 at 6893898: unsupported encoding 0x8c02
  ERROR: MedicalBox1b at 6896670: unsupported encoding 0x8c02
  ERROR: Metal1_128 at 6907634: unsupported encoding 0x8c02
  ERROR: metal1-128x128 at 6918598: unsupported encoding 0x8c02
  ERROR: Metal3_64_hole at 6929562: unsupported encoding 0x8c02
  ERROR: metal10 at 6932334: unsupported encoding 0x8c02
  ERROR: metal013 at 6943284: unsupported encoding 0x8c02
  ERROR: metal061 at 6954248: unsupported encoding 0x8c02
  ERROR: metalalumox1 at 7129052: unsupported encoding 0x8c02
  ERROR: metalblack1 at 7131824: unsupported encoding 0x8c02
  ERROR: metalblack1-2 at 7142788: unsupported encoding 0x8c02
  ERROR: metaldrumold1 at 7153722: unsupported encoding 0x8c02
  ERROR: metalfence3 at 7164686: unsupported encoding 0x8c02
  ERROR: metalflooring at 7175710: unsupported encoding 0x8c02
  ERROR: metalflooring4 at 7186674: unsupported encoding 0x8c02
  ERROR: metalflooring44-2 at 7197638: unsupported encoding 0x8c02
  ERROR: metalgrid15-2 at 7241370: unsupported encoding 0x8c02
  ERROR: metalic_64 at 7252320: unsupported encoding 0x8c02
  ERROR: metalox64 at 7255036: unsupported encoding 0x8c02
  ERROR: MetalPanel1 at 7257808: unsupported encoding 0x8c02
  ERROR: MetalPanel2 at 7268772: unsupported encoding 0x8c02
  ERROR: MetalPanel3 at 7279632: unsupported encoding 0x8c02
  ERROR: MetalPanel4 at 7290596: unsupported encoding 0x8c02
  ERROR: metalplate1 at 7301560: unsupported encoding 0x8c02
  ERROR: metalplate9 at 7345292: unsupported encoding 0x8c02
  ERROR: metalplate23-3 at 7356256: unsupported encoding 0x8c02
  ERROR: metalpylonred at 7359028: unsupported encoding 0x8c02
  ERROR: metalshinydented1 at 7361800: unsupported encoding 0x8c02
  ERROR: metpat64 at 7364572: unsupported encoding 0x8c02
  ERROR: Microphone1 at 7367344: unsupported encoding 0x8c02
  ERROR: MicrophoneStand1 at 7377456: unsupported encoding 0x8c02
  ERROR: mine_64 at 7413714: unsupported encoding 0x8c02
  ERROR: mirrortile3 at 7416486: unsupported encoding 0x8c02
  ERROR: mobilephone1-1 at 7460218: unsupported encoding 0x8c02
  ERROR: mobilephone1-2 at 7462990: unsupported encoding 0x8c02
  ERROR: mobilephone1-3 at 7465748: unsupported encoding 0x8c02
  ERROR: mobilephone2-1 at 7468520: unsupported encoding 0x8c02
  ERROR: mobilephone2-2 at 7471292: unsupported encoding 0x8c02
  ERROR: mobilephone2-3 at 7474064: unsupported encoding 0x8c02
  ERROR: mobilephone3-1 at 7476836: unsupported encoding 0x8c02
  ERROR: mobilephone3-2 at 7479608: unsupported encoding 0x8c02
  ERROR: mobilephone3-3 at 7482366: unsupported encoding 0x8c02
  ERROR: mobilephone4-1 at 7485138: unsupported encoding 0x8c02
  ERROR: mobilephone4-2 at 7487910: unsupported encoding 0x8c02
  ERROR: mobilephone4-3 at 7490668: unsupported encoding 0x8c02
  ERROR: mobilephone5-1 at 7493440: unsupported encoding 0x8c02
  ERROR: mobilephone5-2 at 7496212: unsupported encoding 0x8c02
  ERROR: mobilephone5-3 at 7498984: unsupported encoding 0x8c02
  ERROR: mobilephone6-1 at 7501756: unsupported encoding 0x8c02
  ERROR: mobilephone6-2 at 7504528: unsupported encoding 0x8c02
  ERROR: mobilephone6-3 at 7507300: unsupported encoding 0x8c02
  ERROR: mobilephone7-1 at 7510072: unsupported encoding 0x8c02
  ERROR: mobilephone7-2 at 7512844: unsupported encoding 0x8c02
  ERROR: mobilephone7-3 at 7515602: unsupported encoding 0x8c02
  ERROR: mobilephone8-1 at 7518374: unsupported encoding 0x8c02
  ERROR: mobilephone8-2 at 7521132: unsupported encoding 0x8c02
  ERROR: mobilephone8-3 at 7523890: unsupported encoding 0x8c02
  ERROR: mobilephone9-1 at 7526648: unsupported encoding 0x8c02
  ERROR: mobilephone9-2 at 7529420: unsupported encoding 0x8c02
  ERROR: mobilephone9-3 at 7532192: unsupported encoding 0x8c02
  ERROR: mobilephone10-1 at 7534964: unsupported encoding 0x8c02
  ERROR: mobilephone10-2 at 7537736: unsupported encoding 0x8c02
  ERROR: mobilephone10-3 at 7540508: unsupported encoding 0x8c02
  ERROR: monocle01 at 7543280: unsupported encoding 0x8c02
  ERROR: motel_wall3 at 7544004: unsupported encoding 0x8c02
  ERROR: moustache01 at 7554968: unsupported encoding 0x8c02
  ERROR: mp_bobbie_pompom at 7557740: unsupported encoding 0x8c02
  ERROR: mp_bobbie_pompom1 at 7568704: unsupported encoding 0x8c02
  ERROR: mp_bobbie_pompom2 at 7579668: unsupported encoding 0x8c02
  ERROR: mp_burn_ceiling at 7590632: unsupported encoding 0x8c02
  ERROR: mp_carter_bwall at 7634364: unsupported encoding 0x8c02
  ERROR: mp_carter_wall at 7678096: unsupported encoding 0x8c02
  ERROR: mp_cloth_vicfloor at 7721800: unsupported encoding 0x8c02
  ERROR: mp_cloth_wall at 7732764: unsupported encoding 0x8c02
  ERROR: mp_cop_whiteboard at 7743700: unsupported encoding 0x8c02
  ERROR: mp_diner_wood at 7787390: unsupported encoding 0x8c02
  ERROR: mp_diner_woodwall at 7798354: unsupported encoding 0x8c02
  ERROR: mp_furn_floor at 7842086: unsupported encoding 0x8c02
  ERROR: mp_gs_libwall at 7885818: unsupported encoding 0x8c02
  ERROR: mp_motel_bed1 at 7929550: unsupported encoding 0x8c02
  ERROR: mp_motel_bluew at 7968360: unsupported encoding 0x8c02
  ERROR: mp_motel_carpet at 8012092: unsupported encoding 0x8c02
  ERROR: mp_motel_carpet1 at 8055824: unsupported encoding 0x8c02
  ERROR: mp_motel_pinkw at 8099556: unsupported encoding 0x8c02
  ERROR: mp_motel_whitewall at 8143260: unsupported encoding 0x8c02
  ERROR: mp_shop_floor2 at 8186992: unsupported encoding 0x8c02
  ERROR: multi086 at 8230724: unsupported encoding 0x8c02
  ERROR: NoParkingSignL at 8241688: unsupported encoding 0x8c02
  ERROR: NoParkingSignR at 8251920: unsupported encoding 0x8c02
  ERROR: nt_bonav1 at 8262108: unsupported encoding 0x8c02
  ERROR: nt_phone1 at 8272512: unsupported encoding 0x8c02
  ERROR: nt_phone2 at 8275284: unsupported encoding 0x8c02
  ERROR: officewallsnew1 at 8286248: unsupported encoding 0x8c02
  ERROR: officewallsnew2 at 8297058: unsupported encoding 0x8c02
  ERROR: officewallsnew3 at 8340160: unsupported encoding 0x8c02
  ERROR: OilCan1 at 8383360: unsupported encoding 0x8c02
  ERROR: OneWaySignL at 8394324: unsupported encoding 0x8c02
  ERROR: OneWaySignR at 8404416: unsupported encoding 0x8c02
  ERROR: orang006 at 8414494: unsupported encoding 0x8c02
  ERROR: orange at 8425458: unsupported encoding 0x8c02
  ERROR: Orange1 at 8426242: unsupported encoding 0x8c02
  ERROR: Oranges1 at 8437206: unsupported encoding 0x8c02
  ERROR: oranggrad32 at 8448170: unsupported encoding 0x8c02
  ERROR: orbcap at 8448852: unsupported encoding 0x8c02
  ERROR: otb_numbers at 8449282: unsupported encoding 0x8c02
  ERROR: Padlock1 at 8459888: unsupported encoding 0x8c02
  ERROR: pagermap1 at 8468706: unsupported encoding 0x8c02
  ERROR: paperbacking at 8512410: unsupported encoding 0x8c02
  ERROR: pavea256 at 8523374: unsupported encoding 0x8c02
  ERROR: pd_jail_door_top01 at 8567106: unsupported encoding 0x8c02
  ERROR: pd_jail_door01 at 8608788: unsupported encoding 0x8c02
  ERROR: pd_jail_door02 at 8647918: unsupported encoding 0x8c02
  ERROR: pilothat01 at 8684042: unsupported encoding 0x8c02
  ERROR: pinelo128 at 8686814: unsupported encoding 0x8c02
  ERROR: pinkwall01_64 at 8697644: unsupported encoding 0x8c02
  ERROR: plainhelmet1 at 8700416: unsupported encoding 0x8c02
  ERROR: plainhelmet2 at 8711350: unsupported encoding 0x8c02
  ERROR: plainhelmet3 at 8722284: unsupported encoding 0x8c02
  ERROR: plainhelmet4 at 8733234: unsupported encoding 0x8c02
  ERROR: plainhelmet5 at 8744198: unsupported encoding 0x8c02
  ERROR: planks01 at 8755134: unsupported encoding 0x8c02
  ERROR: plastic at 8766098: unsupported encoding 0x8c02
  ERROR: plastic5-small at 8777034: unsupported encoding 0x8c02
  ERROR: Plate at 8777758: unsupported encoding 0x8c02
  ERROR: police_lights01 at 8788366: unsupported encoding 0x8c02
  ERROR: PoliceBadge2 at 8791138: unsupported encoding 0x8c02
  ERROR: PoliceBadge3 at 8791862: unsupported encoding 0x8c02
  ERROR: policecap2 at 8792586: unsupported encoding 0x8c02
  ERROR: policecap3 at 8836060: unsupported encoding 0x8c02
  ERROR: policeglasses1 at 8879792: unsupported encoding 0x8c02
  ERROR: policeglasses2 at 8912448: unsupported encoding 0x8c02
  ERROR: policeglasses3 at 8945678: unsupported encoding 0x8c02
  ERROR: policehat01 at 8978992: unsupported encoding 0x8c02
  ERROR: policehatmap1 at 8981764: unsupported encoding 0x8c02
  ERROR: policehatmap2 at 9017328: unsupported encoding 0x8c02
  ERROR: PoliceOfficer2 at 9052896: unsupported encoding 0x8c02
  ERROR: PoliceOfficer3 at 9055668: unsupported encoding 0x8c02
  ERROR: PoliceRadio1 at 9058440: unsupported encoding 0x8c02
  ERROR: PoliceShield at 9061212: unsupported encoding 0x8c02
  ERROR: PoliceShieldGls at 9069062: unsupported encoding 0x8c02
  ERROR: PoliceVisorStrobe1 at 9079900: unsupported encoding 0x8c02
  ERROR: poshbox3a at 9121740: unsupported encoding 0x8c02
  ERROR: poshbox3b at 9155934: unsupported encoding 0x8c02
  ERROR: poshbox3c at 9195538: unsupported encoding 0x8c02
  ERROR: pumpkin01 at 9239256: unsupported encoding 0x8c02
  ERROR: PurpleDirt1 at 9282974: unsupported encoding 0x8c02
  ERROR: Radiation at 9326396: unsupported encoding 0x8c02
  ERROR: Railing3 at 9328992: unsupported encoding 0x8c02
  ERROR: red at 9339180: unsupported encoding 0x8c02
  ERROR: red-2 at 9339964: unsupported encoding 0x8c02
  ERROR: red-2-2 at 9340748: unsupported encoding 0x8c02
  ERROR: red-3 at 9341532: unsupported encoding 0x8c02
  ERROR: red-4 at 9342316: unsupported encoding 0x8c02
  ERROR: red032 at 9343100: unsupported encoding 0x8c02
  ERROR: red-512x512 at 9354064: unsupported encoding 0x8c02
  ERROR: redbrickground256 at 9392182: unsupported encoding 0x8c02
  ERROR: RedDirt1 at 9403146: unsupported encoding 0x8c02
  ERROR: redgravel at 9446404: unsupported encoding 0x8c02
  ERROR: redlaser at 9457368: unsupported encoding 0x8c02
  ERROR: redrailing at 9458152: unsupported encoding 0x8c02
  ERROR: redstripes-16x16 at 9460924: unsupported encoding 0x8c02
  ERROR: RedWall1 at 9461136: unsupported encoding 0x8c02
  ERROR: reeedgrad32 at 9472100: unsupported encoding 0x8c02
  ERROR: rifa at 9472824: unsupported encoding 0x8c02
  ERROR: RightCurveSign at 9483746: unsupported encoding 0x8c02
  ERROR: RightTurnSign at 9486336: unsupported encoding 0x8c02
  ERROR: road1-3 at 9489024: unsupported encoding 0x8c02
  ERROR: RoadClosedSign at 9499988: unsupported encoding 0x8c02
  ERROR: roadguides at 9509814: unsupported encoding 0x8c02
  ERROR: RoadInters1 at 9512586: unsupported encoding 0x8c02
  ERROR: RoadWorkZoneSign at 9687390: unsupported encoding 0x8c02
  ERROR: RoadWorkZoneSign2 at 9690050: unsupported encoding 0x8c02
  ERROR: rockbrown1 at 9692710: unsupported encoding 0x8c02
  ERROR: rocktb128 at 9736442: unsupported encoding 0x8c02
  ERROR: rodpole2 at 9747406: unsupported encoding 0x8c02
  ERROR: rollin at 9748130: unsupported encoding 0x8c02
  ERROR: rustyboltpanel at 9758858: unsupported encoding 0x8c02
  ERROR: safetymesh at 9761630: unsupported encoding 0x8c02
  ERROR: SAMPBlack at 9805194: unsupported encoding 0x8c02
  ERROR: sampeasteregg at 9805978: unsupported encoding 0x8c02
  ERROR: SAMPKeycard1 at 9816942: unsupported encoding 0x8c02
  ERROR: SAMPLCDTV1 at 9825888: unsupported encoding 0x8c02
  ERROR: SAMPLCDTV1Screen at 9834486: unsupported encoding 0x8c02
  ERROR: samporange at 9834758: unsupported encoding 0x8c02
  ERROR: samppicture1 at 9835542: unsupported encoding 0x8c02
  ERROR: samppicture2 at 9879246: unsupported encoding 0x8c02
  ERROR: samppicture3 at 9922698: unsupported encoding 0x8c02
  ERROR: samppicture4 at 9966416: unsupported encoding 0x8c02
  ERROR: SAMPWhite at 10009336: unsupported encoding 0x8c02
  ERROR: santahat1 at 10010120: unsupported encoding 0x8c02
  ERROR: santahat2 at 10020900: unsupported encoding 0x8c02
  ERROR: santahat3 at 10031724: unsupported encoding 0x8c02
  ERROR: santall8s1 at 10042548: unsupported encoding 0x8c02
  ERROR: sanwel1 at 10045320: unsupported encoding 0x8c02
  ERROR: sanwel4 at 10056270: unsupported encoding 0x8c02
  ERROR: sanwel5 at 10058954: unsupported encoding 0x8c02
  ERROR: scarf01 at 10061726: unsupported encoding 0x8c02
  ERROR: scratchedmetal at 10062450: unsupported encoding 0x8c02
  ERROR: screw at 10073414: unsupported encoding 0x8c02
  ERROR: SeniorLeadOfficer at 10076186: unsupported encoding 0x8c02
  ERROR: Sergeant1 at 10078958: unsupported encoding 0x8c02
  ERROR: Sergeant2 at 10081730: unsupported encoding 0x8c02
  ERROR: seville at 10084502: unsupported encoding 0x8c02
  ERROR: sf_concrete1 at 10095466: unsupported encoding 0x8c02
  ERROR: shingles3 at 10139198: unsupported encoding 0x8c02
  ERROR: shingles4 at 10150162: unsupported encoding 0x8c02
  ERROR: shop_floor1 at 10161126: unsupported encoding 0x8c02
  ERROR: silk5-128x128 at 10172058: unsupported encoding 0x8c02
  ERROR: silk6-128x128 at 10174830: unsupported encoding 0x8c02
  ERROR: silk7-128x128 at 10177602: unsupported encoding 0x8c02
  ERROR: silk8-128x128 at 10180374: unsupported encoding 0x8c02
  ERROR: silk9-128x128 at 10183146: unsupported encoding 0x8c02
  ERROR: sillyhelmet1 at 10185918: unsupported encoding 0x8c02
  ERROR: sillyhelmet2 at 10188690: unsupported encoding 0x8c02
  ERROR: sillyhelmet3 at 10190384: unsupported encoding 0x8c02
  ERROR: simplewall256 at 10193156: unsupported encoding 0x8c02
  ERROR: skullyblk at 10204120: unsupported encoding 0x8c02
  ERROR: skullygrn at 10215056: unsupported encoding 0x8c02
  ERROR: sl_concretewall1 at 10226020: unsupported encoding 0x8c02
  ERROR: sl_stapldoor1 at 10269752: unsupported encoding 0x8c02
  ERROR: SledgeHammer1 at 10313162: unsupported encoding 0x8c02
  ERROR: Smileyface1 at 10350050: unsupported encoding 0x8c02
  ERROR: Smileyface2 at 10350756: unsupported encoding 0x8c02
  ERROR: SMYST at 10392488: unsupported encoding 0x8c02
  ERROR: snow2 at 10405646: unsupported encoding 0x8c02
  ERROR: SnowPlow1 at 10451888: unsupported encoding 0x8c02
  ERROR: SoapBar1 at 10495550: unsupported encoding 0x8c02
  ERROR: speed_bump01 at 10505730: unsupported encoding 0x8c02
  ERROR: speedcameramap1 at 10516652: unsupported encoding 0x8c02
  ERROR: SpeedLimit5Sign at 10559698: unsupported encoding 0x8c02
  ERROR: SpeedLimit10Sign at 10569400: unsupported encoding 0x8c02
  ERROR: SpeedLimit15Sign at 10579660: unsupported encoding 0x8c02
  ERROR: SpeedLimit20Sign at 10589892: unsupported encoding 0x8c02
  ERROR: SpeedLimit25Sign at 10600128: unsupported encoding 0x8c02
  ERROR: SpeedLimit30Sign at 10610350: unsupported encoding 0x8c02
  ERROR: SpeedLimit35Sign at 10620712: unsupported encoding 0x8c02
  ERROR: SpeedLimit40Sign at 10631004: unsupported encoding 0x8c02
  ERROR: SpeedLimit45Sign at 10641310: unsupported encoding 0x8c02
  ERROR: SpeedLimit50Sign at 10651490: unsupported encoding 0x8c02
  ERROR: SpeedLimit55Sign at 10661796: unsupported encoding 0x8c02
  ERROR: SpeedLimitBlankSign at 10672032: unsupported encoding 0x8c02
  ERROR: sphere at 10680186: unsupported encoding 0x8c02
  ERROR: steel64 at 10719970: unsupported encoding 0x8c02
  ERROR: steel256128 at 10722742: unsupported encoding 0x8c02
  ERROR: stonefloortile13 at 10732526: unsupported encoding 0x8c02
  ERROR: stonewall4 at 10776258: unsupported encoding 0x8c02
  ERROR: stonewalltile1-2 at 10819990: unsupported encoding 0x8c02
  ERROR: stonewalltile1-3 at 10830940: unsupported encoding 0x8c02
  ERROR: stonewalltile1-4 at 10841904: unsupported encoding 0x8c02
  ERROR: stonewalltile1-5 at 10852868: unsupported encoding 0x8c02
  ERROR: stonewalltile1-10 at 10896390: unsupported encoding 0x8c02
  ERROR: stonewalltile4 at 10907326: unsupported encoding 0x8c02
  ERROR: StopSign at 10951058: unsupported encoding 0x8c02
  ERROR: StopSignAhead at 10953830: unsupported encoding 0x8c02
  ERROR: stormdrain3_nt at 10956560: unsupported encoding 0x8c02
  ERROR: stormdrain6 at 10967524: unsupported encoding 0x8c02
  ERROR: stormdrain7 at 10970296: unsupported encoding 0x8c02
  ERROR: StreetSign at 10981260: unsupported encoding 0x8c02
  ERROR: studiowall4_law at 10986828: unsupported encoding 0x8c02
  ERROR: sw_policeline at 10997792: unsupported encoding 0x8c02
  ERROR: swat at 11041510: unsupported encoding 0x8c02
  ERROR: tarmacplain1 at 11085032: unsupported encoding 0x8c02
  ERROR: tasermap1 at 11095996: unsupported encoding 0x8c02
  ERROR: taxi01 at 11139574: unsupported encoding 0x8c02
  ERROR: taxi02 at 11141776: unsupported encoding 0x8c02
  ERROR: taxi03 at 11143744: unsupported encoding 0x8c02
  ERROR: taxi04 at 11146108: unsupported encoding 0x8c02
  ERROR: telepole2128 at 11148076: unsupported encoding 0x8c02
  ERROR: temple at 11159040: unsupported encoding 0x8c02
  ERROR: TileBlue1 at 11169818: unsupported encoding 0x8c02
  ERROR: Tiles7-128x128 at 11180782: unsupported encoding 0x8c02
  ERROR: TilesSwimmingPool2 at 11191746: unsupported encoding 0x8c02
  ERROR: TIntersectionSign at 11202710: unsupported encoding 0x8c02
  ERROR: ToiletPaperRoll1 at 11205412: unsupported encoding 0x8c02
  ERROR: Tomato1 at 11215854: unsupported encoding 0x8c02
  ERROR: tony at 11226790: unsupported encoding 0x8c02
  ERROR: toolwall1 at 11251244: unsupported encoding 0x8c02
  ERROR: tophat01 at 11294976: unsupported encoding 0x8c02
  ERROR: tophat02 at 11305940: unsupported encoding 0x8c02
  ERROR: torch-glass-64x64 at 11316904: unsupported encoding 0x8c02
  ERROR: TowAwayZoneSign at 11319676: unsupported encoding 0x8c02
  ERROR: TrafficCamera at 11329152: unsupported encoding 0x8c02
  ERROR: TrafficLightsSign at 11331756: unsupported encoding 0x8c02
  ERROR: truchettiling3-4 at 11334430: unsupported encoding 0x8c02
  ERROR: tubelite at 11337184: unsupported encoding 0x8c02
  ERROR: upt_fence_mesh at 11348148: unsupported encoding 0x8c02
  ERROR: vagos at 11391880: unsupported encoding 0x8c02
  ERROR: veg_hedge1_256 at 11402826: unsupported encoding 0x8c02
  ERROR: vehicle_barrier01 at 11446558: unsupported encoding 0x8c02
  ERROR: vehiclelights128 at 11457522: unsupported encoding 0x8c02
  ERROR: vendbox at 11468114: unsupported encoding 0x8c02
  ERROR: vendredmetal at 11479078: unsupported encoding 0x8c02
  ERROR: vent01_64 at 11490042: unsupported encoding 0x8c02
  ERROR: vgnlowbuild3_256 at 11492730: unsupported encoding 0x8c02
  ERROR: vgs_whitewall_128 at 11536462: unsupported encoding 0x8c02
  ERROR: vgsn_scrollsgn256 at 11580194: unsupported encoding 0x8c02
  ERROR: wall6 at 11605694: unsupported encoding 0x8c02
  ERROR: Wall7-256x256 at 11616658: unsupported encoding 0x8c02
  ERROR: Wall8 at 11660390: unsupported encoding 0x8c02
  ERROR: wallgarage at 11704122: unsupported encoding 0x8c02
  ERROR: WallOven1 at 11715086: unsupported encoding 0x8c02
  ERROR: wallsocketkb at 11750404: unsupported encoding 0x8c02
  ERROR: wallwhite2bot at 11761354: unsupported encoding 0x8c02
  ERROR: wallwhite2top at 11805086: unsupported encoding 0x8c02
  ERROR: warlock01 at 11848818: unsupported encoding 0x8c02
  ERROR: WarningSign at 11856462: unsupported encoding 0x8c02
  ERROR: Was_scrpyd_cyl_head at 11858376: unsupported encoding 0x8c02
  ERROR: washapartwall1_256 at 11869340: unsupported encoding 0x8c02
  ERROR: watchtype1map at 11913072: unsupported encoding 0x8c02
  ERROR: watchtype2map at 11924036: unsupported encoding 0x8c02
  ERROR: watchtype3map at 11935000: unsupported encoding 0x8c02
  ERROR: watchtype4map at 11945964: unsupported encoding 0x8c02
  ERROR: watchtype5map at 11956928: unsupported encoding 0x8c02
  ERROR: watchtype6map at 11967892: unsupported encoding 0x8c02
  ERROR: watchtype7map at 11978856: unsupported encoding 0x8c02
  ERROR: watchtype8map at 11989820: unsupported encoding 0x8c02
  ERROR: watchtype9map at 12000784: unsupported encoding 0x8c02
  ERROR: watchtype10map at 12011748: unsupported encoding 0x8c02
  ERROR: watchtype11map at 12022712: unsupported encoding 0x8c02
  ERROR: watchtype12map at 12033676: unsupported encoding 0x8c02
  ERROR: watchtype13map at 12044640: unsupported encoding 0x8c02
  ERROR: watchtype14map at 12055164: unsupported encoding 0x8c02
  ERROR: watchtype15map at 12065642: unsupported encoding 0x8c02
  ERROR: waterclear1 at 12076606: unsupported encoding 0x8c02
  ERROR: waterclear256 at 12087570: unsupported encoding 0x8c02
  ERROR: WeddingCake1 at 12098534: unsupported encoding 0x8c02
  ERROR: white-512x512 at 12139814: unsupported encoding 0x8c02
  ERROR: whiteconc01 at 12177916: unsupported encoding 0x8c02
  ERROR: whitephone at 12188880: unsupported encoding 0x8c02
  ERROR: whitephonefront at 12191638: unsupported encoding 0x8c02
  ERROR: Window1Edited at 12194410: unsupported encoding 0x8c02
  ERROR: WitchesHat1 at 12197112: unsupported encoding 0x8c02
  ERROR: WMOICE at 12207936: unsupported encoding 0x8c02
  ERROR: WMOMIB at 12224162: unsupported encoding 0x8c02
  ERROR: wood1 at 12265976: unsupported encoding 0x8c02
  ERROR: wood020 at 12309708: unsupported encoding 0x8c02
  ERROR: wood051 at 12312480: unsupported encoding 0x8c02
  ERROR: wood-64x64 at 12323444: unsupported encoding 0x8c02
  ERROR: WoodenStage1 at 12326216: unsupported encoding 0x8c02
  ERROR: woodpanel1 at 12368452: unsupported encoding 0x8c02
  ERROR: WorkZoneSign at 12379416: unsupported encoding 0x8c02
  ERROR: wrappingpaper1 at 12389498: unsupported encoding 0x8c02
  ERROR: wrappingpaper4-2 at 12400462: unsupported encoding 0x8c02
  ERROR: wrappingpaper16 at 12411426: unsupported encoding 0x8c02
  ERROR: wrappingpaper20 at 12422390: unsupported encoding 0x8c02
  ERROR: wrappingpaper28 at 12433322: unsupported encoding 0x8c02
  ERROR: Wrench1 at 12444286: unsupported encoding 0x8c02
  ERROR: ws_alley5_256_blank at 12447030: unsupported encoding 0x8c02
  ERROR: ws_carpark1 at 12490762: unsupported encoding 0x8c02
  ERROR: ws_carpark2 at 12534494: unsupported encoding 0x8c02
  ERROR: ws_carpark3 at 12578226: unsupported encoding 0x8c02
  ERROR: ws_carparkwall1 at 12753030: unsupported encoding 0x8c02
  ERROR: ws_drain at 12796762: unsupported encoding 0x8c02
  ERROR: ws_drysand at 12807726: unsupported encoding 0x8c02
  ERROR: ws_fluorescent1 at 12818690: unsupported encoding 0x8c02
  ERROR: ws_gayflag1 at 12829654: unsupported encoding 0x8c02
  ERROR: ws_sandstone2 at 12840520: unsupported encoding 0x8c02
  ERROR: ws_stationfloor at 12884252: unsupported encoding 0x8c02
  ERROR: ws_trainstationwin1 at 12895188: unsupported encoding 0x8c02
  ERROR: ws_wetdryblendsand at 12938444: unsupported encoding 0x8c02
  ERROR: ws_wetdryblendsand2 at 12949408: unsupported encoding 0x8c02
  ERROR: ws_wetsand at 13124212: unsupported encoding 0x8c02
  ERROR: yello007 at 13135176: unsupported encoding 0x8c02
  ERROR: yellograd32 at 13146140: unsupported encoding 0x8c02
  ERROR: yellow at 13146864: unsupported encoding 0x8c02
  ERROR: YellowDirt1 at 13147648: unsupported encoding 0x8c02
  ERROR: yellowvertical_64HV at 13191058: unsupported encoding 0x8c02
  ERROR: YieldSign at 13193830: unsupported encoding 0x8c02
  ERROR: zap at 13195762: unsupported encoding 0x8c02
  ERROR: ZombotechNew at 13198534: unsupported encoding 0x8c02
  ERROR: ZombotechNew2 at 13242210: unsupported encoding 0x8c02
  ERROR: block3 at 13285228: unsupported encoding 0x8c02
  ERROR: cj_black_metal2 at 13328960: unsupported encoding 0x8c02
  ERROR: cj_lightwood2 at 13339924: unsupported encoding 0x8c02
  ERROR: cj_lightwood3 at 13350888: unsupported encoding 0x8c02
  ERROR: dts_elevator_carpet22 at 13353660: unsupported encoding 0x8c02
  ERROR: dts_elevator_woodpanel2 at 13364624: unsupported encoding 0x8c02
  ERROR: face_afro2 at 13375588: unsupported encoding 0x8c02
  ERROR: la_carp32 at 13384814: unsupported encoding 0x8c02
  ERROR: mp_burn_ceiling2 at 13428546: unsupported encoding 0x8c02
  ERROR: mp_furn_floor2 at 13439478: unsupported encoding 0x8c02
  ERROR: stonewalltile1-32 at 13483210: unsupported encoding 0x8c02
  ERROR: stonewalltile1-33 at 13494174: unsupported encoding 0x8c02
  ERROR: afk_icon at 13537906: unsupported encoding 0x8c02
  ERROR: menu_mainmp at 13540650: unsupported encoding 0x8c02
  ERROR: KEY_ALT_0 at 13543366: unsupported encoding 0x8c02
  ERROR: KEY_Y_0 at 13579518: unsupported encoding 0x8c02
  ERROR: KEY_N_0 at 13610772: unsupported encoding 0x8c02
  ERROR: KEY_ALT_1 at 13642572: unsupported encoding 0x8c02
  ERROR: KEY_Y_1 at 13679024: unsupported encoding 0x8c02
  ERROR: KEY_N_1 at 13710274: unsupported encoding 0x8c02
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
- txd.360: failed; records=0; encodings={}; TMB=failed
  ERROR: TOC size 1784378368 != DAT 7625578
  ERROR: gunshell at 0: payload out of bounds
  ERROR: splash_up1 at 671285248: header out of bounds
  ERROR: splash_up2 has negative offset
  ERROR: boatwake1 has negative offset
  ERROR: fireball6 at 2014314496: header out of bounds
  ERROR: wjet6 at 940900352: header out of bounds
  ERROR: sphere_CJ at 1881604096: header out of bounds
  ERROR: cloudmasked has negative offset
  ERROR: pointlight at 1380122624: header out of bounds
  ERROR: smoke has negative offset
  ERROR: coronaringa at 1213005824: header out of bounds
  ERROR: gensplash at 978714624: header out of bounds
  ERROR: boatsplash at 1852243968: header out of bounds
  ERROR: bubbles at 1249509376: header out of bounds
  ERROR: wjet4 at 410976256: header out of bounds
  ERROR: carsplash_02 has negative offset
  ERROR: splash_up at 1590624256: header out of bounds
  ERROR: collisionsmoke at 349241344: header out of bounds
  ERROR: beastie has negative offset
  ERROR: wjet2 at 417071104: header out of bounds
  ERROR: wgush1 at 418250752: header out of bounds
  ERROR: gameleaf01_64 at 1828651008: header out of bounds
  ERROR: cement at 1946812672: header out of bounds
  ERROR: cardebris_05 at 638517504: header out of bounds
  ERROR: cardebris_04 at 437453056: header out of bounds
  ERROR: cardebris_03 has negative offset
  ERROR: cardebris_02 has negative offset
  ERROR: cardebris_01 has negative offset
  ERROR: glassmall has negative offset
  ERROR: waterspark_16 at 2049310976: header out of bounds
  ERROR: bullethitsmoke1 at 1815609600: header out of bounds
  ERROR: sphere has negative offset
  ERROR: smoke4 has negative offset
  ERROR: bullethitsmoke at 1550057728: header out of bounds
  ERROR: smoke5 at 913703168: header out of bounds
  ERROR: bloodpool_64 has negative offset
  ERROR: carfx1 has negative offset
  ERROR: cloud1 has negative offset
  ERROR: cloudhigh has negative offset
  ERROR: coronaheadlightline has negative offset
  ERROR: coronamoon at 1554317568: header out of bounds
  ERROR: coronareflect at 1823408384: header out of bounds
  ERROR: coronaringb at 1991573760: header out of bounds
  ERROR: coronastar has negative offset
  ERROR: finishFlag at 1893400832: header out of bounds
  ERROR: handman at 953942272: header out of bounds
  ERROR: headlight at 2028339456: header out of bounds
  ERROR: headlight1 at 921633024: header out of bounds
  ERROR: lamp_shad_64 at 452395264: header out of bounds
  ERROR: lamp_shad_64_dark at 470417920: header out of bounds
  ERROR: lockon at 505217536: header out of bounds
  ERROR: lockonFire has negative offset
  ERROR: lunar has negative offset
  ERROR: particleskid has negative offset
  ERROR: roadsignfont at 574095872: header out of bounds
  ERROR: seabd32 at 1953563136: header out of bounds
  ERROR: shad_bike at 1014235648: header out of bounds
  ERROR: shad_bike_dark at 1015284224: header out of bounds
  ERROR: shad_car at 2090140160: header out of bounds
  ERROR: shad_car_dark has negative offset
  ERROR: shad_exp at 950927872: header out of bounds
  ERROR: shad_heli has negative offset
  ERROR: shad_heli_dark has negative offset
  ERROR: shad_ped has negative offset
  ERROR: shad_ped_dark at 215482880: header out of bounds
  ERROR: shad_rcbaron at 148701696: header out of bounds
  ERROR: shad_rcbaron_dark has negative offset
  ERROR: target256 at 216465920: header out of bounds
  ERROR: txgrassbig0 at 2062680576: header out of bounds
  ERROR: txgrassbig1 has negative offset
  ERROR: waterclear256 at 1988231936: header out of bounds
  ERROR: waterwake has negative offset
  ERROR: wincrack_32 at 1995244288: header out of bounds
  ERROR: crosshair at 351404800: header out of bounds
  ERROR: mouse has negative offset
  ERROR: arrow has negative offset
  ERROR: radio_bounce at 806159360: header out of bounds
  ERROR: radio_KDST at 2116682752: header out of bounds
  ERROR: radio_kjah at 4654080: payload out of bounds
  ERROR: radio_krose has negative offset
  ERROR: radio_mastersounds at 1921713152: header out of bounds
  ERROR: radio_playback has negative offset
  ERROR: radio_RADIOX at 1892549632: header out of bounds
  ERROR: radio_RLS at 1995047936: header out of bounds
  ERROR: radio_SFUR at 2013988096: header out of bounds
  ERROR: radio_WCTR has negative offset
  ERROR: radio_csr at 37946624: header out of bounds
  ERROR: radio_TPLAYER at 744621312: header out of bounds
  ERROR: map has negative offset
  ERROR: arrow_hud has negative offset
  ERROR: fist at 942999552: header out of bounds
  ERROR: radarRingPlane at 1654327296: header out of bounds
  ERROR: radar_airYard has negative offset
  ERROR: radar_ammugun at 112199680: header out of bounds
  ERROR: radar_barbers has negative offset
  ERROR: radar_BIGSMOKE at 1925842944: header out of bounds
  ERROR: radar_boatyard at 1658128384: header out of bounds
  ERROR: radar_bulldozer has negative offset
  ERROR: radar_burgerShot has negative offset
  ERROR: radar_cash at 788400128: header out of bounds
  ERROR: radar_CATALINAPINK at 638191872: header out of bounds
  ERROR: radar_centre has negative offset
  ERROR: radar_CESARVIAPANDO at 1511917824: header out of bounds
  ERROR: radar_chicken has negative offset
  ERROR: radar_CJ at 1916209408: header out of bounds
  ERROR: radar_CRASH1 has negative offset
  ERROR: radar_dateDisco at 273352960: header out of bounds
  ERROR: radar_dateDrink at 1482164480: header out of bounds
  ERROR: radar_dateFood at 610535680: header out of bounds
  ERROR: radar_diner has negative offset
  ERROR: radar_emmetGun has negative offset
  ERROR: radar_enemyAttack has negative offset
  ERROR: radar_fire has negative offset
  ERROR: radar_Flag has negative offset
  ERROR: radar_gangB has negative offset
  ERROR: radar_gangG has negative offset
  ERROR: radar_gangN at 348915968: header out of bounds
  ERROR: radar_gangP at 1255672064: header out of bounds
  ERROR: radar_gangY has negative offset
  ERROR: radar_girlfriend has negative offset
  ERROR: radar_gym at 1056770304: header out of bounds
  ERROR: radar_hostpital has negative offset
  ERROR: radar_impound at 1309805056: header out of bounds
  ERROR: radar_light at 1344211456: header out of bounds
  ERROR: radar_LocoSyndicate at 438962688: header out of bounds
  ERROR: radar_MADDOG has negative offset
  ERROR: radar_mafiaCasino has negative offset
  ERROR: radar_MCSTRAP has negative offset
  ERROR: radar_modGarage at 1146685952: header out of bounds
  ERROR: radar_north has negative offset
  ERROR: radar_OGLOC at 946801152: header out of bounds
  ERROR: radar_pizza at 1585056256: header out of bounds
  ERROR: radar_police has negative offset
  ERROR: radar_propertyG has negative offset
  ERROR: radar_propertyR at 1218578944: header out of bounds
  ERROR: radar_qmark has negative offset
  ERROR: radar_race at 817433088: header out of bounds
  ERROR: radar_runway has negative offset
  ERROR: radar_RYDER has negative offset
  ERROR: radar_saveGame at 47712768: header out of bounds
  ERROR: radar_school at 651954688: header out of bounds
  ERROR: radar_spray at 652544512: header out of bounds
  ERROR: radar_SWEET at 384895488: header out of bounds
  ERROR: radar_tattoo at 385485312: header out of bounds
  ERROR: radar_THETRUTH has negative offset
  ERROR: radar_TORENO at 168889088: header out of bounds
  ERROR: radar_TorenoRanch at 1947798272: header out of bounds
  ERROR: radar_triads has negative offset
  ERROR: radar_triadsCasino at 1244596992: header out of bounds
  ERROR: radar_truck has negative offset
  ERROR: radar_tshirt at 1716062976: header out of bounds
  ERROR: radar_waypoint at 1616186112: header out of bounds
  ERROR: radar_WOOZIE has negative offset
  ERROR: radar_ZERO has negative offset
  ERROR: siteM16 at 1920142080: header out of bounds
  ERROR: siterocket at 2088438528: header out of bounds
  ERROR: skipicon at 75369216: header out of bounds
  ERROR: radardisc at 916785920: header out of bounds
  ERROR: down has negative offset
  ERROR: left at 2128284416: header out of bounds
  ERROR: right at 671616000: header out of bounds
  ERROR: up has negative offset
  ERROR: font1 has negative offset
  ERROR: font2 at 1353193216: header out of bounds
  ERROR: gras07Si at 1491083520: header out of bounds
  ERROR: txgrass0_0 has negative offset
  ERROR: txgrass0_1 has negative offset
  ERROR: txgrass0_2 at 338764288: header out of bounds
  ERROR: txgrass0_3 has negative offset
  ERROR: txgrass1_0 at 341582336: header out of bounds
  ERROR: txgrass1_1 has negative offset
  ERROR: txgrass1_2 has negative offset
  ERROR: txgrass1_3 at 1251746304: header out of bounds
  ERROR: carpback has negative offset
  ERROR: carplate at 414196224: header out of bounds
  ERROR: white at 1085284864: header out of bounds
  ERROR: plateback1 at 1756373504: header out of bounds
  ERROR: plateback2 has negative offset
  ERROR: plateback3 at 1488658944: header out of bounds
  ERROR: platecharset has negative offset
  ERROR: vehicledash32 at 1120739840: header out of bounds
  ERROR: vehicleenvmap128 has negative offset
  ERROR: vehiclegeneric256 at 788210176: header out of bounds
  ERROR: vehiclegrunge256 has negative offset
  ERROR: vehiclelights128 has negative offset
  ERROR: vehiclelightson128 has negative offset
  ERROR: vehiclepoldecals128 at 2085037056: header out of bounds
  ERROR: vehiclescratch64 at 1989223424: header out of bounds
  ERROR: vehicleshatter128 has negative offset
  ERROR: vehiclespecdot64 at 1510483456: header out of bounds
  ERROR: vehiclesteering128 has negative offset
  ERROR: vehicletyres128 has negative offset
  ERROR: xvehicleenv128 at 914040320: header out of bounds
  ERROR: chit at 2055284224: header out of bounds
  ERROR: circle at 1015621120: header out of bounds
  ERROR: cring has negative offset
  ERROR: cross at 1354180096: header out of bounds
  ERROR: downl has negative offset
  ERROR: downr at 1827939840: header out of bounds
  ERROR: square at 70002432: header out of bounds
  ERROR: triang at 1278289664: header out of bounds
  ERROR: upl has negative offset
  ERROR: upr at 1819158272: header out of bounds
  ERROR: blkdot at 10888960: header out of bounds
  ERROR: bum1 at 681977600: header out of bounds
  ERROR: bum2 has negative offset
  ERROR: cd10c has negative offset
  ERROR: cd10d at 1917986816: header out of bounds
  ERROR: cd10h at 1084762112: header out of bounds
  ERROR: cd10s has negative offset
  ERROR: cd11c at 1683892480: header out of bounds
  ERROR: cd11d at 47196416: header out of bounds
  ERROR: cd11h has negative offset
  ERROR: cd11s at 1086204416: header out of bounds
  ERROR: cd12c at 304950016: header out of bounds
  ERROR: cd12d has negative offset
  ERROR: cd12h has negative offset
  ERROR: cd12s at 109980672: header out of bounds
  ERROR: cd13c at 235023616: header out of bounds
  ERROR: cd13d at 108145920: header out of bounds
  ERROR: cd13h has negative offset
  ERROR: cd13s at 2052402688: header out of bounds
  ERROR: cd1c has negative offset
  ERROR: cd1d at 318123520: header out of bounds
  ERROR: cd1h has negative offset
  ERROR: cd1s at 1817390848: header out of bounds
  ERROR: cd2c at 1554001664: header out of bounds
  ERROR: cd2d at 349449984: header out of bounds
  ERROR: cd2h at 1510420480: header out of bounds
  ERROR: cd2s at 3878912: payload out of bounds
  ERROR: cd3c at 812593152: header out of bounds
  ERROR: cd3d at 1319710720: header out of bounds
  ERROR: cd3h has negative offset
  ERROR: cd3s has negative offset
  ERROR: cd4c has negative offset
  ERROR: cd4d at 1921921280: header out of bounds
  ERROR: cd4h has negative offset
  ERROR: cd4s has negative offset
  ERROR: cd5c at 842609152: header out of bounds
  ERROR: cd5d at 410661376: header out of bounds
  ERROR: cd5h at 2025337344: header out of bounds
  ERROR: cd5s at 1459106304: header out of bounds
  ERROR: cd6c at 1043936000: header out of bounds
  ERROR: cd6d at 1182806784: header out of bounds
  ERROR: cd6h has negative offset
  ERROR: cd6s has negative offset
  ERROR: cd7c has negative offset
  ERROR: cd7d at 714748928: header out of bounds
  ERROR: cd7h at 1558197248: header out of bounds
  ERROR: cd7s at 438908160: header out of bounds
  ERROR: cd8c has negative offset
  ERROR: cd8d has negative offset
  ERROR: cd8h has negative offset
  ERROR: cd8s at 308491776: header out of bounds
  ERROR: cd9c at 112539136: header out of bounds
  ERROR: cd9d has negative offset
  ERROR: cd9h has negative offset
  ERROR: cd9s at 1085486848: header out of bounds
  ERROR: cdback at 2013804544: header out of bounds
  ERROR: badchat at 1286682624: header out of bounds
  ERROR: dpad_64 has negative offset
  ERROR: dpad_lr at 1991849984: header out of bounds
  ERROR: goodcha has negative offset
  ERROR: thumbdn at 1623275520: header out of bounds
  ERROR: thumbup has negative offset
  ERROR: brboat at 1389115392: header out of bounds
  ERROR: brfly at 1444690176: header out of bounds
  ERROR: bronze has negative offset
  ERROR: goboat has negative offset
  ERROR: gold has negative offset
  ERROR: golfly has negative offset
  ERROR: naward has negative offset
  ERROR: nawtxt has negative offset
  ERROR: ribb at 1819228928: header out of bounds
  ERROR: ribbw at 1189296896: header out of bounds
  ERROR: silboat at 821574400: header out of bounds
  ERROR: silfly has negative offset
  ERROR: silver has negative offset
  ERROR: tvbase at 317340672: header out of bounds
  ERROR: tvcorn has negative offset
  ERROR: bee1 at 585385216: header out of bounds
  ERROR: bee2 at 922043648: header out of bounds
  ERROR: beea has negative offset
  ERROR: bumble at 202655232: header out of bounds
  ERROR: exitw at 2059290112: header out of bounds
  ERROR: exity at 2127840768: header out of bounds
  ERROR: flwr at 2096055808: header out of bounds
  ERROR: flwra has negative offset
  ERROR: ghost at 519652864: header out of bounds
  ERROR: hiscorew has negative offset
  ERROR: hiscorey has negative offset
  ERROR: hive at 1647003392: header out of bounds
  ERROR: hon has negative offset
  ERROR: leaf has negative offset
  ERROR: playw at 475416320: header out of bounds
  ERROR: playy has negative offset
  ERROR: sky at 344344320: header out of bounds
  ERROR: thorn has negative offset
  ERROR: timer has negative offset
  ERROR: tvl at 1591559936: header out of bounds
  ERROR: tvr at 282937344: header out of bounds
  ERROR: explm01 at 1960397056: header out of bounds
  ERROR: explm02 at 48056576: header out of bounds
  ERROR: explm03 has negative offset
  ERROR: explm04 has negative offset
  ERROR: explm05 at 283724032: header out of bounds
  ERROR: explm06 has negative offset
  ERROR: explm07 at 1559382272: header out of bounds
  ERROR: explm08 at 183978240: header out of bounds
  ERROR: explm09 has negative offset
  ERROR: explm10 has negative offset
  ERROR: explm11 at 1376078336: header out of bounds
  ERROR: explm12 has negative offset
  ERROR: force has negative offset
  ERROR: light at 1041713664: header out of bounds
  ERROR: ship has negative offset
  ERROR: ship2 has negative offset
  ERROR: ship3 at 1177635328: header out of bounds
  ERROR: shoot has negative offset
  ERROR: shpnorm at 1178028544: header out of bounds
  ERROR: shpwarp has negative offset
  ERROR: title has negative offset
  ERROR: warp has negative offset
  ERROR: bckgrnd at 1355958784: header out of bounds
  ERROR: blue has negative offset
  ERROR: bride1 at 250563072: header out of bounds
  ERROR: bride2 has negative offset
  ERROR: bride3 has negative offset
  ERROR: bride4 at 705514240: header out of bounds
  ERROR: bride5 has negative offset
  ERROR: bride6 has negative offset
  ERROR: bride7 has negative offset
  ERROR: bride8 at 1446005504: header out of bounds
  ERROR: bushes at 540625664: header out of bounds
  ERROR: fen has negative offset
  ERROR: gride1 at 75320064: header out of bounds
  ERROR: gride2 has negative offset
  ERROR: gride3 has negative offset
  ERROR: gride4 at 312167168: header out of bounds
  ERROR: gride5 has negative offset
  ERROR: gride6 at 648825600: header out of bounds
  ERROR: gride7 has negative offset
  ERROR: gride8 at 1925008128: header out of bounds
  ERROR: hrs1 at 1019628288: header out of bounds
  ERROR: hrs2 at 303123456: header out of bounds
  ERROR: hrs3 at 171133952: header out of bounds
  ERROR: hrs4 at 1616268288: header out of bounds
  ERROR: hrs5 has negative offset
  ERROR: hrs6 at 1486900224: header out of bounds
  ERROR: hrs7 at 952585216: header out of bounds
  ERROR: hrs8 has negative offset
  ERROR: pole2 at 403787008: header out of bounds
  ERROR: pride1 has negative offset
  ERROR: pride2 has negative offset
  ERROR: pride3 has negative offset
  ERROR: pride4 at 206261760: header out of bounds
  ERROR: pride5 has negative offset
  ERROR: pride6 at 542920192: header out of bounds
  ERROR: pride7 has negative offset
  ERROR: pride8 at 1819102720: header out of bounds
  ERROR: rride1 at 913722880: header out of bounds
  ERROR: rride2 at 377572864: header out of bounds
  ERROR: rride3 at 613109248: header out of bounds
  ERROR: rride4 at 1385451008: header out of bounds
  ERROR: rride5 at 10309120: header out of bounds
  ERROR: rride6 at 1722109440: header out of bounds
  ERROR: rride7 has negative offset
  ERROR: rride8 has negative offset
  ERROR: trees at 2092912128: header out of bounds
  ERROR: yride1 at 403591168: header out of bounds
  ERROR: yride2 has negative offset
  ERROR: yride3 at 102977536: header out of bounds
  ERROR: yride4 at 875319296: header out of bounds
  ERROR: yride5 has negative offset
  ERROR: yride6 at 1211977728: header out of bounds
  ERROR: yride7 has negative offset
  ERROR: yride8 has negative offset
  ERROR: backbet at 1582780416: header out of bounds
  ERROR: addcoin has negative offset
  ERROR: backcyan at 1253527808: header out of bounds
  ERROR: backred at 314200320: header out of bounds
  ERROR: deal has negative offset
  ERROR: holdmid at 1086476544: header out of bounds
  ERROR: holdoff has negative offset
  ERROR: holdon at 214782208: header out of bounds
  ERROR: race00 at 1926385920: header out of bounds
  ERROR: race01 at 1048072704: header out of bounds
  ERROR: race02 has negative offset
  ERROR: race03 has negative offset
  ERROR: race04 at 39801856: header out of bounds
  ERROR: race05 has negative offset
  ERROR: race06 at 313218304: header out of bounds
  ERROR: race07 at 1213421056: header out of bounds
  ERROR: race08 has negative offset
  ERROR: race09 at 849499904: header out of bounds
  ERROR: race10 has negative offset
  ERROR: race11 at 485251072: header out of bounds
  ERROR: race12 at 1854953728: header out of bounds
  ERROR: race13 at 1076976128: header out of bounds
  ERROR: race14 has negative offset
  ERROR: race15 at 410934016: header out of bounds
  ERROR: race16 has negative offset
  ERROR: race17 at 1926257664: header out of bounds
  ERROR: race18 has negative offset
  ERROR: race19 has negative offset
  ERROR: race20 has negative offset
  ERROR: race21 has negative offset
  ERROR: race22 at 1478057984: header out of bounds
  ERROR: race23 has negative offset
  ERROR: race24 at 1785159936: header out of bounds
  ERROR: roulbla has negative offset
  ERROR: roulgre at 1213948416: header out of bounds
  ERROR: roulred has negative offset
  ERROR: bstars has negative offset
  ERROR: cbarl at 1914725120: header out of bounds
  ERROR: cbarm at 975266560: header out of bounds
  ERROR: cbarr at 35808000: header out of bounds
  ERROR: ex1 has negative offset
  ERROR: ex2 has negative offset
  ERROR: ex3 at 908813056: header out of bounds
  ERROR: ex4 at 305160960: header out of bounds
  ERROR: fire has negative offset
  ERROR: fstar has negative offset
  ERROR: hbarl at 2055037696: header out of bounds
  ERROR: hbarm at 1115579136: header out of bounds
  ERROR: hbarr at 176120576: header out of bounds
  ERROR: hi_a has negative offset
  ERROR: hi_b at 1485660928: header out of bounds
  ERROR: hi_c has negative offset
  ERROR: kami at 1386767104: header out of bounds
  ERROR: nmef has negative offset
  ERROR: pa has negative offset
  ERROR: pm2 at 1154900736: header out of bounds
  ERROR: pm3 has negative offset
  ERROR: ps1 at 920740608: header out of bounds
  ERROR: ps2 has negative offset
  ERROR: ps3 at 686580480: header out of bounds
  ERROR: ship_ld_shtr has negative offset
  ERROR: splsh has negative offset
  ERROR: ufo has negative offset
  ERROR: un_a has negative offset
  ERROR: un_b at 279536640: header out of bounds
  ERROR: un_c at 1823761408: header out of bounds
  ERROR: bar1_o has negative offset
  ERROR: bar2_o has negative offset
  ERROR: bell at 1008297216: header out of bounds
  ERROR: cherry has negative offset
  ERROR: grapes at 642606336: header out of bounds
  ERROR: r_69 at 410412288: header out of bounds
  ERROR: backgnd at 44918016: header out of bounds
  ERROR: black has negative offset
  ERROR: dark at 106456576: header out of bounds
  ERROR: layer at 979199488: header out of bounds
  ERROR: power at 176514560: header out of bounds
  ERROR: rockshp at 1652909568: header out of bounds
  ERROR: shoot_LD_SPAC at 1787454976: header out of bounds
  ERROR: 10ls has negative offset
  ERROR: 10ls2 at 1351640576: header out of bounds
  ERROR: 10ls3 at 1083598336: header out of bounds
  ERROR: 10ls4 at 211772928: header out of bounds
  ERROR: 10ls5 at 984049152: header out of bounds
  ERROR: 10og at 648963584: header out of bounds
  ERROR: 10weed at 1756784128: header out of bounds
  ERROR: 11dice at 1891460608: header out of bounds
  ERROR: 11dice2 at 1355048448: header out of bounds
  ERROR: 11ggift at 1187735040: header out of bounds
  ERROR: 11grov2 has negative offset
  ERROR: 11grov3 has negative offset
  ERROR: 11grove at 1323132416: header out of bounds
  ERROR: 11jail at 2061723136: header out of bounds
  ERROR: 12angel at 1726703104: header out of bounds
  ERROR: 12bndit at 1794401792: header out of bounds
  ERROR: 12cross at 586966528: header out of bounds
  ERROR: 12dager at 235169536: header out of bounds
  ERROR: 12maybr at 906520320: header out of bounds
  ERROR: 12myfac has negative offset
  ERROR: 4rip has negative offset
  ERROR: 4spider has negative offset
  ERROR: 4weed has negative offset
  ERROR: 5cross at 203974400: header out of bounds
  ERROR: 5cross2 at 405694208: header out of bounds
  ERROR: 5cross3 at 1110861568: header out of bounds
  ERROR: 5gun at 1212049152: header out of bounds
  ERROR: 6africa at 1413703424: header out of bounds
  ERROR: 6aztec at 1682597632: header out of bounds
  ERROR: 6clown has negative offset
  ERROR: 6crown at 207185664: header out of bounds
  ERROR: 7cross at 140601088: header out of bounds
  ERROR: 7cross2 at 1885693696: header out of bounds
  ERROR: 7cross3 at 40593152: header out of bounds
  ERROR: 7mary at 544237312: header out of bounds
  ERROR: 8gun at 1215719168: header out of bounds
  ERROR: 8poker has negative offset
  ERROR: 8sa at 578774784: header out of bounds
  ERROR: 8sa2 has negative offset
  ERROR: 8sa3 at 1787520768: header out of bounds
  ERROR: 8santos has negative offset
  ERROR: 8westsd at 244672256: header out of bounds
  ERROR: 9bullt at 10053376: header out of bounds
  ERROR: 9crown at 245196544: header out of bounds
  ERROR: 9gun at 1789159168: header out of bounds
  ERROR: 9gun2 has negative offset
  ERROR: 9homby at 1890543360: header out of bounds
  ERROR: 9rasta has negative offset
  ERROR: splash1 at 1253730048: header out of bounds
  ERROR: splash2 at 442263552: header out of bounds
  ERROR: healthlc at 1588619520: header out of bounds
  ERROR: dualitylc has negative offset
  ERROR: thrust has negative offset
  ERROR: Taptap_note at 919562496: header out of bounds
  ERROR: Taptap_button at 1526360320: header out of bounds
  ERROR: Taptap_bar has negative offset
  ERROR: airlogo has negative offset
  ERROR: butna has negative offset
  ERROR: butnao has negative offset
  ERROR: butnb at 1052666368: header out of bounds
  ERROR: butnbo has negative offset
  ERROR: butnc has negative offset
  ERROR: ball has negative offset
  ERROR: nib at 607087360: header out of bounds
  ERROR: bronze_bike at 1714645760: header out of bounds
  ERROR: silver_bike has negative offset
  ERROR: gold_bike at 886598400: header out of bounds
  ERROR: dance_bg at 1244294144: header out of bounds
  ERROR: pokerbg has negative offset
  ERROR: racingscreenbg has negative offset
  ERROR: racingheader has negative offset
  ERROR: riderdot at 645492480: header out of bounds
  ERROR: goldrim has negative offset
  ERROR: greenbg has negative offset
  ERROR: racetop has negative offset
  ERROR: racebottom at 309161984: header out of bounds
  ERROR: cabcorn has negative offset
  ERROR: accelerate at 1791586816: header out of bounds
  ERROR: rightB at 5796608: payload out of bounds
  ERROR: upy has negative offset
  ERROR: downa at 280916736: header out of bounds
  ERROR: leftx has negative offset
  ERROR: rightb has negative offset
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
- samp.pvr: csher2 at 0: unsupported encoding 0x8c02
- samp.pvr: DSHER2 at 43674: unsupported encoding 0x8c02
- samp.pvr: FemaleCopSkin1 at 87336: unsupported encoding 0x8c02
- samp.pvr: FemaleCopSkin2 at 129448: unsupported encoding 0x8c02
- samp.pvr: FemaleEmt1_work1f at 173166: unsupported encoding 0x8c02
- samp.pvr: lapd1 at 216856: unsupported encoding 0x8c02
- samp.pvr: lapdpc at 260416: unsupported encoding 0x8c02
- samp.pvr: lapdpd at 303772: unsupported encoding 0x8c02
- samp.pvr: lvpd1 at 347142: unsupported encoding 0x8c02
- samp.pvr: lvpd1a_st2g at 390776: unsupported encoding 0x8c02
- samp.pvr: sfpd1 at 434146: unsupported encoding 0x8c02
- samp.pvr: wfyclpd at 477656: unsupported encoding 0x8c02
- samp.pvr: mylogo at 521290: unsupported encoding 0x8c02
- samp.pvr: metalic128 at 854034: unsupported encoding 0x8c02
- samp.pvr: 711_walltemp at 864984: unsupported encoding 0x8c02
- samp.pvr: a51_map at 908632: unsupported encoding 0x8c02
- samp.pvr: a51_metal1 at 952364: unsupported encoding 0x8c02
- samp.pvr: a51_panels1 at 996096: unsupported encoding 0x8c02
- samp.pvr: Aascaff128 at 1007060: unsupported encoding 0x8c02
- samp.pvr: ab_carpethexi at 1015596: unsupported encoding 0x8c02
- samp.pvr: ab_clubloungewall at 1042634: unsupported encoding 0x8c02
- samp.pvr: ab_corwallupr at 1086212: unsupported encoding 0x8c02
- samp.pvr: ab_sheetSteel at 1129944: unsupported encoding 0x8c02
- samp.pvr: ab_tileDiamond at 1140908: unsupported encoding 0x8c02
- samp.pvr: ah_utilbor1 at 1184640: unsupported encoding 0x8c02
- samp.pvr: airvent_gz at 1195534: unsupported encoding 0x8c02
- samp.pvr: AlienLiquid1 at 1198306: unsupported encoding 0x8c02
- samp.pvr: alleygroundb256 at 1209270: unsupported encoding 0x8c02
- samp.pvr: Alumox64 at 1220234: unsupported encoding 0x8c02
- samp.pvr: Alumox64b at 1223006: unsupported encoding 0x8c02
- samp.pvr: Apple1 at 1225778: unsupported encoding 0x8c02
- samp.pvr: Apple2 at 1236742: unsupported encoding 0x8c02
- samp.pvr: ApplesGreen1 at 1247692: unsupported encoding 0x8c02
- samp.pvr: ApplesRed1 at 1258656: unsupported encoding 0x8c02
- samp.pvr: armyhelmet1 at 1269620: unsupported encoding 0x8c02
- samp.pvr: armyhelmet2 at 1272392: unsupported encoding 0x8c02
- samp.pvr: armyhelmet3 at 1275164: unsupported encoding 0x8c02
- samp.pvr: armyhelmet4 at 1277936: unsupported encoding 0x8c02
- samp.pvr: armyhelmet5 at 1280708: unsupported encoding 0x8c02
- samp.pvr: armyhelmet6 at 1283480: unsupported encoding 0x8c02
- samp.pvr: armyhelmet7 at 1286252: unsupported encoding 0x8c02
- samp.pvr: armyhelmet8 at 1289024: unsupported encoding 0x8c02
- samp.pvr: arrow-1 at 1291796: unsupported encoding 0x8c02
- samp.pvr: arrow-1-edge at 1294568: unsupported encoding 0x8c02
- samp.pvr: arrow-blue-outline-up at 1294840: unsupported encoding 0x8c02
- samp.pvr: arrowedges1 at 1303062: unsupported encoding 0x8c02
- samp.pvr: ArrowNoLeftSign at 1305300: unsupported encoding 0x8c02
- samp.pvr: ArrowNoRightSign at 1308016: unsupported encoding 0x8c02
- samp.pvr: ArrowNoStraightSign at 1310718: unsupported encoding 0x8c02
- samp.pvr: arrows3 at 1313448: unsupported encoding 0x8c02
- samp.pvr: auto_tune2 at 1315680: unsupported encoding 0x8c02
- samp.pvr: aztecas at 1326644: unsupported encoding 0x8c02
- samp.pvr: bacteria7-256x256 at 1337580: unsupported encoding 0x8c02
- samp.pvr: badge01 at 1381312: unsupported encoding 0x8c02
- samp.pvr: balaclava at 1384084: unsupported encoding 0x8c02
- samp.pvr: Balaclava1 at 1395020: unsupported encoding 0x8c02
- samp.pvr: balloon_basket01 at 1405984: unsupported encoding 0x8c02
- samp.pvr: balloon_poles01 at 1416948: unsupported encoding 0x8c02
- samp.pvr: balloon01 at 1419720: unsupported encoding 0x8c02
- samp.pvr: balloon02 at 1422492: unsupported encoding 0x8c02
- samp.pvr: balloon03 at 1425264: unsupported encoding 0x8c02
- samp.pvr: balloon04 at 1428036: unsupported encoding 0x8c02
- samp.pvr: balloon05 at 1430794: unsupported encoding 0x8c02
- samp.pvr: balloon06 at 1433552: unsupported encoding 0x8c02
- samp.pvr: balloon07 at 1436310: unsupported encoding 0x8c02
- samp.pvr: Banana1 at 1439082: unsupported encoding 0x8c02
- samp.pvr: Bandage1 at 1450004: unsupported encoding 0x8c02
- samp.pvr: BandagePack1 at 1460968: unsupported encoding 0x8c02
- samp.pvr: bandanablu at 1471918: unsupported encoding 0x8c02
- samp.pvr: bandanabluish at 1474690: unsupported encoding 0x8c02
- samp.pvr: bandanacamo at 1485654: unsupported encoding 0x8c02
- samp.pvr: bandanacheese at 1496618: unsupported encoding 0x8c02
- samp.pvr: bandanacloth1 at 1507582: unsupported encoding 0x8c02
- samp.pvr: bandanacloth2 at 1518546: unsupported encoding 0x8c02
- samp.pvr: bandanacloth3 at 1529510: unsupported encoding 0x8c02
- samp.pvr: bandanacloth4 at 1540474: unsupported encoding 0x8c02
- samp.pvr: bandanacloth5 at 1551438: unsupported encoding 0x8c02
- samp.pvr: bandanadots1 at 1562338: unsupported encoding 0x8c02
- samp.pvr: bandanaelec at 1573288: unsupported encoding 0x8c02
- samp.pvr: bandanaflag at 1584252: unsupported encoding 0x8c02
- samp.pvr: bandanafur at 1586992: unsupported encoding 0x8c02
- samp.pvr: bandanagold at 1597956: unsupported encoding 0x8c02
- samp.pvr: bandanaleaf at 1608920: unsupported encoding 0x8c02
- samp.pvr: bandanapurple at 1611692: unsupported encoding 0x8c02
- samp.pvr: bandanared at 1622656: unsupported encoding 0x8c02
- samp.pvr: bandanaredish at 1625428: unsupported encoding 0x8c02
- samp.pvr: bandanaskull at 1636392: unsupported encoding 0x8c02
- samp.pvr: bandanataidai at 1638984: unsupported encoding 0x8c02
- samp.pvr: bandanathingy at 1649948: unsupported encoding 0x8c02
- samp.pvr: bandanawash1 at 1660912: unsupported encoding 0x8c02
- samp.pvr: bandanazigzag at 1671876: unsupported encoding 0x8c02
- samp.pvr: bandblack at 1682826: unsupported encoding 0x8c02
- samp.pvr: bandblue at 1693790: unsupported encoding 0x8c02
- samp.pvr: bandgang at 1704754: unsupported encoding 0x8c02
- samp.pvr: banding9_64HV at 1715718: unsupported encoding 0x8c02
- samp.pvr: barbedwire1 at 1718490: unsupported encoding 0x8c02
- samp.pvr: basket_flamers01 at 1729082: unsupported encoding 0x8c02
- samp.pvr: bassguitar01 at 1731724: unsupported encoding 0x8c02
- samp.pvr: bboardblank_law at 1742262: unsupported encoding 0x8c02
- samp.pvr: Bdup_Clock at 1753212: unsupported encoding 0x8c02
- samp.pvr: BeachSide-Sign at 1796930: unsupported encoding 0x8c02
- samp.pvr: beetles1 at 1840452: unsupported encoding 0x8c02
- samp.pvr: beetles5 at 1851416: unsupported encoding 0x8c02
- samp.pvr: beretblk at 1861596: unsupported encoding 0x8c02
- samp.pvr: beretmap1 at 1861868: unsupported encoding 0x8c02
- samp.pvr: beretmap2 at 1872664: unsupported encoding 0x8c02
- samp.pvr: beretred at 1883174: unsupported encoding 0x8c02
- samp.pvr: bevdoor01_law at 1883446: unsupported encoding 0x8c02
- samp.pvr: Black at 1927108: unsupported encoding 0x8c02
- samp.pvr: black32 at 1927892: unsupported encoding 0x8c02
- samp.pvr: block at 1928676: unsupported encoding 0x8c02
- samp.pvr: BLOCK2 at 1939640: unsupported encoding 0x8c02
- samp.pvr: blue at 1950604: unsupported encoding 0x8c02
- samp.pvr: blue-512x512 at 1951388: unsupported encoding 0x8c02
- samp.pvr: BlueArrowLeft at 1989194: unsupported encoding 0x8c02
- samp.pvr: BlueArrowRight at 1991952: unsupported encoding 0x8c02
- samp.pvr: BlueArrowStraight at 1994710: unsupported encoding 0x8c02
- samp.pvr: BlueDirt1 at 1997482: unsupported encoding 0x8c02
- samp.pvr: bluefoil at 2040866: unsupported encoding 0x8c02
- samp.pvr: BlueWall1 at 2043638: unsupported encoding 0x8c02
- samp.pvr: BnGDecoration1 at 2054588: unsupported encoding 0x8c02
- samp.pvr: boater at 2064370: unsupported encoding 0x8c02
- samp.pvr: bow_abpave_gen at 2066988: unsupported encoding 0x8c02
- samp.pvr: Bow_Loadingbay_Door at 2110720: unsupported encoding 0x8c02
- samp.pvr: bowler at 2121628: unsupported encoding 0x8c02
- samp.pvr: bowlerblue at 2124106: unsupported encoding 0x8c02
- samp.pvr: bowlergang at 2126626: unsupported encoding 0x8c02
- samp.pvr: bowlerred at 2129090: unsupported encoding 0x8c02
- samp.pvr: bowlerwhite at 2131526: unsupported encoding 0x8c02
- samp.pvr: bowleryellow at 2134242: unsupported encoding 0x8c02
- samp.pvr: boxingcap at 2136664: unsupported encoding 0x8c02
- samp.pvr: BreadLoaf1 at 2139296: unsupported encoding 0x8c02
- samp.pvr: brick008 at 2150260: unsupported encoding 0x8c02
- samp.pvr: bridgeframe2 at 2161224: unsupported encoding 0x8c02
- samp.pvr: brown013 at 2171000: unsupported encoding 0x8c02
- samp.pvr: brownmetalcopy at 2181964: unsupported encoding 0x8c02
- samp.pvr: BrownWall1 at 2184736: unsupported encoding 0x8c02
- samp.pvr: bucket01 at 2195700: unsupported encoding 0x8c02
- samp.pvr: bullhorns01 at 2198472: unsupported encoding 0x8c02
- samp.pvr: Bunting at 2242204: unsupported encoding 0x8c02
- samp.pvr: burgerfront at 2271942: unsupported encoding 0x8c02
- samp.pvr: burgertop at 2274714: unsupported encoding 0x8c02
- samp.pvr: burglry_wall3 at 2277486: unsupported encoding 0x8c02
- samp.pvr: cagesign at 2288450: unsupported encoding 0x8c02
- samp.pvr: Cakes at 2291208: unsupported encoding 0x8c02
- samp.pvr: cane01 at 2302068: unsupported encoding 0x8c02
- samp.pvr: capblk at 2304826: unsupported encoding 0x8c02
- samp.pvr: capblue at 2307570: unsupported encoding 0x8c02
- samp.pvr: capgang at 2310342: unsupported encoding 0x8c02
- samp.pvr: capitol1_LAwN at 2313100: unsupported encoding 0x8c02
- samp.pvr: capitol2_LAwN at 2356832: unsupported encoding 0x8c02
- samp.pvr: capitol3_LAwN at 2376982: unsupported encoding 0x8c02
- samp.pvr: capitolwin1_LAwN_New at 2420602: unsupported encoding 0x8c02
- samp.pvr: capitolwin1_lawn2 at 2455102: unsupported encoding 0x8c02
- samp.pvr: capknitblk at 2498722: unsupported encoding 0x8c02
- samp.pvr: capknitgrn at 2509686: unsupported encoding 0x8c02
- samp.pvr: cappolice at 2520650: unsupported encoding 0x8c02
- samp.pvr: captruck at 2531530: unsupported encoding 0x8c02
- samp.pvr: cardboard4 at 2542242: unsupported encoding 0x8c02
- samp.pvr: cardboard4-2 at 2553206: unsupported encoding 0x8c02
- samp.pvr: cardboard4-12 at 2564170: unsupported encoding 0x8c02
- samp.pvr: cardboard4-16 at 2575134: unsupported encoding 0x8c02
- samp.pvr: cardboard4-21 at 2586098: unsupported encoding 0x8c02
- samp.pvr: carp11s at 2597062: unsupported encoding 0x8c02
- samp.pvr: Carpet4-256x256 at 2608026: unsupported encoding 0x8c02
- samp.pvr: carpet5-256x256 at 2651758: unsupported encoding 0x8c02
- samp.pvr: carpet12-256x256 at 2695490: unsupported encoding 0x8c02
- samp.pvr: carpet13-256x256 at 2739222: unsupported encoding 0x8c02
- samp.pvr: carpet14-256x256 at 2782954: unsupported encoding 0x8c02
- samp.pvr: carpet15-256x256 at 2826686: unsupported encoding 0x8c02
- samp.pvr: carpet16-256x256 at 2870418: unsupported encoding 0x8c02
- samp.pvr: carpet17-256x256 at 2914150: unsupported encoding 0x8c02
- samp.pvr: Carpet19-128x128 at 2957882: unsupported encoding 0x8c02
- samp.pvr: carshowwin2 at 2968846: unsupported encoding 0x8c02
- samp.pvr: Cauldron1 at 2979670: unsupported encoding 0x8c02
- samp.pvr: ceiling_256 at 2990192: unsupported encoding 0x8c02
- samp.pvr: CeilingTiles3-128x128 at 3001156: unsupported encoding 0x8c02
- samp.pvr: CeilingTiles4-128x128 at 3012106: unsupported encoding 0x8c02
- samp.pvr: checkeredarrows1 at 3023056: unsupported encoding 0x8c02
- samp.pvr: ChevronLeftSign at 3032798: unsupported encoding 0x8c02
- samp.pvr: ChevronLeftSign2 at 3041982: unsupported encoding 0x8c02
- samp.pvr: ChevronRightSign at 3051902: unsupported encoding 0x8c02
- samp.pvr: ChevronRightSign2 at 3061122: unsupported encoding 0x8c02
- samp.pvr: Chrome at 3071058: unsupported encoding 0x8c02
- samp.pvr: chromegrill8 at 3111420: unsupported encoding 0x8c02
- samp.pvr: CigarettePack1 at 3122370: unsupported encoding 0x8c02
- samp.pvr: Ciggy1 at 3133110: unsupported encoding 0x8c02
- samp.pvr: cj_black_metal at 3144060: unsupported encoding 0x8c02
- samp.pvr: CJ_BREAD_1 at 3144784: unsupported encoding 0x8c02
- samp.pvr: CJ_BREAD_2 at 3155748: unsupported encoding 0x8c02
- samp.pvr: CJ_CASE_BROWN at 3158520: unsupported encoding 0x8c02
- samp.pvr: CJ_FAG_BUT at 3202252: unsupported encoding 0x8c02
- samp.pvr: cj_hay2 at 3213020: unsupported encoding 0x8c02
- samp.pvr: CJ_LAMPPOST1 at 3223984: unsupported encoding 0x8c02
- samp.pvr: cj_lightwood at 3226756: unsupported encoding 0x8c02
- samp.pvr: CJ_o2Tank at 3237720: unsupported encoding 0x8c02
- samp.pvr: CJ_POLISHED at 3281452: unsupported encoding 0x8c02
- samp.pvr: CJ_SHEET2 at 3292416: unsupported encoding 0x8c02
- samp.pvr: CJ_SLATEDWOOD at 3303380: unsupported encoding 0x8c02
- samp.pvr: cj_smallbat at 3314344: unsupported encoding 0x8c02
- samp.pvr: cj_socket at 3325308: unsupported encoding 0x8c02
- samp.pvr: CJ_STEAK at 3336272: unsupported encoding 0x8c02
- samp.pvr: cj_white_wall2 at 3339044: unsupported encoding 0x8c02
- samp.pvr: CJ-COUCHL1 at 3349966: unsupported encoding 0x8c02
- samp.pvr: cl_of_wltemp at 3393698: unsupported encoding 0x8c02
- samp.pvr: Coffemachine at 3429192: unsupported encoding 0x8c02
- samp.pvr: coffin_handle01 at 3440156: unsupported encoding 0x8c02
- samp.pvr: coffin_side01 at 3483408: unsupported encoding 0x8c02
- samp.pvr: coffin_top01 at 3486180: unsupported encoding 0x8c02
- samp.pvr: comptdoor3 at 3529912: unsupported encoding 0x8c02
- samp.pvr: conc_wall2_128H at 3540876: unsupported encoding 0x8c02
- samp.pvr: concrete12 at 3584608: unsupported encoding 0x8c02
- samp.pvr: concretegroundl1_256 at 3595572: unsupported encoding 0x8c02
- samp.pvr: concretemanky1 at 3639304: unsupported encoding 0x8c02
- samp.pvr: concreteoldpainted1 at 3650268: unsupported encoding 0x8c02
- samp.pvr: cookie at 3661232: unsupported encoding 0x8c02
- samp.pvr: copbtm_brown at 3671154: unsupported encoding 0x8c02
- samp.pvr: CopHolster1 at 3681880: unsupported encoding 0x8c02
- samp.pvr: cowboy at 3684370: unsupported encoding 0x8c02
- samp.pvr: cowboyhat1 at 3695334: unsupported encoding 0x8c02
- samp.pvr: cowboyhat3 at 3739066: unsupported encoding 0x8c02
- samp.pvr: cowboyhat4 at 3782630: unsupported encoding 0x8c02
- samp.pvr: cowboyhat5 at 3826236: unsupported encoding 0x8c02
- samp.pvr: Cross1 at 3869968: unsupported encoding 0x8c02
- samp.pvr: CrossIntersSign at 3872740: unsupported encoding 0x8c02
- samp.pvr: cscamera01 at 3875386: unsupported encoding 0x8c02
- samp.pvr: cscamera02 at 3886308: unsupported encoding 0x8c02
- samp.pvr: cscamera03 at 3897272: unsupported encoding 0x8c02
- samp.pvr: csrope02 at 3908222: unsupported encoding 0x8c02
- samp.pvr: cw2_mountdirt at 3919186: unsupported encoding 0x8c02
- samp.pvr: cw2_mountdirtscree at 3962918: unsupported encoding 0x8c02
- samp.pvr: cw2_mountdirtscree2 at 4006650: unsupported encoding 0x8c02
- samp.pvr: cw2_mountdirtscree3 at 4050382: unsupported encoding 0x8c02
- samp.pvr: cw2_mountrock at 4094114: unsupported encoding 0x8c02
- samp.pvr: cw2_mounttrail at 4137846: unsupported encoding 0x8c02
- samp.pvr: dam_terazzo at 4181578: unsupported encoding 0x8c02
- samp.pvr: Dancea at 4225310: unsupported encoding 0x8c02
- samp.pvr: DanceFloor1 at 4268510: unsupported encoding 0x8c02
- samp.pvr: darkblue at 4311626: unsupported encoding 0x8c02
- samp.pvr: DarkWood1 at 4312410: unsupported encoding 0x8c02
- samp.pvr: decobuild2b_LAn at 4356044: unsupported encoding 0x8c02
- samp.pvr: deer01 at 4399776: unsupported encoding 0x8c02
- samp.pvr: des_bull at 4410740: unsupported encoding 0x8c02
- samp.pvr: des_bullheid at 4454346: unsupported encoding 0x8c02
- samp.pvr: des_dirt1 at 4457100: unsupported encoding 0x8c02
- samp.pvr: des_elepylon at 4500832: unsupported encoding 0x8c02
- samp.pvr: desgreengrass at 4526868: unsupported encoding 0x8c02
- samp.pvr: Detective1 at 4570600: unsupported encoding 0x8c02
- samp.pvr: Detective2 at 4573372: unsupported encoding 0x8c02
- samp.pvr: Detective3 at 4576144: unsupported encoding 0x8c02
- samp.pvr: DoNotEnterSign at 4578916: unsupported encoding 0x8c02
- samp.pvr: DoorEdited1 at 4581604: unsupported encoding 0x8c02
- samp.pvr: DoorKey1 at 4625196: unsupported encoding 0x8c02
- samp.pvr: dt_office_gls_text at 4633468: unsupported encoding 0x8c02
- samp.pvr: dt_officewall1 at 4636226: unsupported encoding 0x8c02
- samp.pvr: dt_officewall2 at 4638872: unsupported encoding 0x8c02
- samp.pvr: dt_officewall3 at 4649640: unsupported encoding 0x8c02
- samp.pvr: dt_officflr1 at 4652412: unsupported encoding 0x8c02
- samp.pvr: dt_officflr2 at 4655184: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_buttons at 4657956: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_carpet1 at 4660728: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_carpet2 at 4671692: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_carpet3 at 4672416: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_ceiling at 4683380: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_door at 4694330: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_floors at 4705294: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_woodpanel at 4708066: unsupported encoding 0x8c02
- samp.pvr: duskyred_64 at 4710838: unsupported encoding 0x8c02
- samp.pvr: dwmolc2 at 4713610: unsupported encoding 0x8c02
- samp.pvr: easter_egg01 at 4754264: unsupported encoding 0x8c02
- samp.pvr: easter_egg02 at 4764108: unsupported encoding 0x8c02
- samp.pvr: easter_egg03 at 4774876: unsupported encoding 0x8c02
- samp.pvr: easter_egg04 at 4785826: unsupported encoding 0x8c02
- samp.pvr: easter_egg05 at 4796734: unsupported encoding 0x8c02
- samp.pvr: elecbox2 at 4807698: unsupported encoding 0x8c02
- samp.pvr: elvishair at 4818662: unsupported encoding 0x8c02
- samp.pvr: emergencylights64 at 4829612: unsupported encoding 0x8c02
- samp.pvr: enex at 4832384: unsupported encoding 0x8c02
- samp.pvr: enexmarker1 at 4832884: unsupported encoding 0x8c02
- samp.pvr: enexmarker1-2 at 4840704: unsupported encoding 0x8c02
- samp.pvr: enexmarker4-2 at 4841488: unsupported encoding 0x8c02
- samp.pvr: enexmarker4-3 at 4842272: unsupported encoding 0x8c02
- samp.pvr: enexmarker4-4 at 4843056: unsupported encoding 0x8c02
- samp.pvr: Est_corridor_ceiling at 4843840: unsupported encoding 0x8c02
- samp.pvr: eyepatch at 4854804: unsupported encoding 0x8c02
- samp.pvr: face_afro at 4857576: unsupported encoding 0x8c02
- samp.pvr: faglite at 4868526: unsupported encoding 0x8c02
- samp.pvr: FBI_ID_Card at 4878264: unsupported encoding 0x8c02
- samp.pvr: FBI_Logo at 4878988: unsupported encoding 0x8c02
- samp.pvr: fencekb_64h at 4879712: unsupported encoding 0x8c02
- samp.pvr: FenceSection1 at 4882434: unsupported encoding 0x8c02
- samp.pvr: fire_esc_fence at 4919314: unsupported encoding 0x8c02
- samp.pvr: fire_hat01 at 4922086: unsupported encoding 0x8c02
- samp.pvr: fire_hat02 at 4924844: unsupported encoding 0x8c02
- samp.pvr: firewood1 at 4927588: unsupported encoding 0x8c02
- samp.pvr: firewood2 at 4938552: unsupported encoding 0x8c02
- samp.pvr: Fish1 at 4941324: unsupported encoding 0x8c02
- samp.pvr: floormetal1 at 4950370: unsupported encoding 0x8c02
- samp.pvr: flyingv01 at 4961334: unsupported encoding 0x8c02
- samp.pvr: foil1-128x128 at 4968310: unsupported encoding 0x8c02
- samp.pvr: foil2-128x128 at 4979274: unsupported encoding 0x8c02
- samp.pvr: foil3-128x128 at 4990238: unsupported encoding 0x8c02
- samp.pvr: foil4-128x128 at 5001202: unsupported encoding 0x8c02
- samp.pvr: foil5-128x128 at 5012166: unsupported encoding 0x8c02
- samp.pvr: FootBridge-Diffuse at 5023130: unsupported encoding 0x8c02
- samp.pvr: forsale01 at 5066862: unsupported encoding 0x8c02
- samp.pvr: frontyard at 5077532: unsupported encoding 0x8c02
- samp.pvr: garagedoor5_law at 5088464: unsupported encoding 0x8c02
- samp.pvr: garbagepile1 at 5132098: unsupported encoding 0x8c02
- samp.pvr: gaskmask01 at 5143062: unsupported encoding 0x8c02
- samp.pvr: GB_Pan01 at 5145820: unsupported encoding 0x8c02
- samp.pvr: gen_chrome at 5188642: unsupported encoding 0x8c02
- samp.pvr: Gen_Log at 5199606: unsupported encoding 0x8c02
- samp.pvr: Gen_Log_End at 5210570: unsupported encoding 0x8c02
- samp.pvr: gen_white at 5221534: unsupported encoding 0x8c02
- samp.pvr: gg_end_LOD_3 at 5224306: unsupported encoding 0x8c02
- samp.pvr: gimp at 5227078: unsupported encoding 0x8c02
- samp.pvr: glass_office1 at 5267514: unsupported encoding 0x8c02
- samp.pvr: glass_office3 at 5311008: unsupported encoding 0x8c02
- samp.pvr: glass_office4 at 5311732: unsupported encoding 0x8c02
- samp.pvr: glass_office5 at 5312456: unsupported encoding 0x8c02
- samp.pvr: glass_office6 at 5313180: unsupported encoding 0x8c02
- samp.pvr: glass_office7 at 5313904: unsupported encoding 0x8c02
- samp.pvr: glass_office8 at 5314628: unsupported encoding 0x8c02
- samp.pvr: glass1 at 5315352: unsupported encoding 0x8c02
- samp.pvr: glassbullethole1 at 5318124: unsupported encoding 0x8c02
- samp.pvr: glassestype1map at 5329088: unsupported encoding 0x8c02
- samp.pvr: glassestype2map at 5339488: unsupported encoding 0x8c02
- samp.pvr: glassestype3map at 5349854: unsupported encoding 0x8c02
- samp.pvr: glassestype4map at 5360136: unsupported encoding 0x8c02
- samp.pvr: glassestype5map at 5370488: unsupported encoding 0x8c02
- samp.pvr: glassestype6map at 5380806: unsupported encoding 0x8c02
- samp.pvr: glassestype7map at 5391178: unsupported encoding 0x8c02
- samp.pvr: glassestype8map at 5401230: unsupported encoding 0x8c02
- samp.pvr: glassestype9map at 5411562: unsupported encoding 0x8c02
- samp.pvr: glassestype10map at 5421936: unsupported encoding 0x8c02
- samp.pvr: glassestype11map at 5431510: unsupported encoding 0x8c02
- samp.pvr: glassestype12map at 5441564: unsupported encoding 0x8c02
- samp.pvr: glassestype13map at 5449434: unsupported encoding 0x8c02
- samp.pvr: glassestype14map at 5457214: unsupported encoding 0x8c02
- samp.pvr: glassestype15map at 5465120: unsupported encoding 0x8c02
- samp.pvr: glassestype16map at 5472990: unsupported encoding 0x8c02
- samp.pvr: glassestype17map at 5480846: unsupported encoding 0x8c02
- samp.pvr: glassestype18map at 5483548: unsupported encoding 0x8c02
- samp.pvr: glassestype19map at 5486264: unsupported encoding 0x8c02
- samp.pvr: glassestype20map at 5488980: unsupported encoding 0x8c02
- samp.pvr: glassestype21map at 5491682: unsupported encoding 0x8c02
- samp.pvr: glassestype22map at 5494384: unsupported encoding 0x8c02
- samp.pvr: glassestype23map at 5497072: unsupported encoding 0x8c02
- samp.pvr: glassestype24map at 5499774: unsupported encoding 0x8c02
- samp.pvr: glassestype25map at 5502476: unsupported encoding 0x8c02
- samp.pvr: glassestype26map at 5505188: unsupported encoding 0x8c02
- samp.pvr: glassestype27map at 5507900: unsupported encoding 0x8c02
- samp.pvr: glassestype28map at 5510612: unsupported encoding 0x8c02
- samp.pvr: glassestype29map at 5513240: unsupported encoding 0x8c02
- samp.pvr: glassestype30map at 5515798: unsupported encoding 0x8c02
- samp.pvr: GOflag2 at 5518468: unsupported encoding 0x8c02
- samp.pvr: GOflag3 at 5521240: unsupported encoding 0x8c02
- samp.pvr: gold128 at 5524012: unsupported encoding 0x8c02
- samp.pvr: goldplated1 at 5526784: unsupported encoding 0x8c02
- samp.pvr: grassdry_128HV at 5570516: unsupported encoding 0x8c02
- samp.pvr: grassshort2long256 at 5581480: unsupported encoding 0x8c02
- samp.pvr: Grating3 at 5592444: unsupported encoding 0x8c02
- samp.pvr: green at 5603408: unsupported encoding 0x8c02
- samp.pvr: green-2 at 5604192: unsupported encoding 0x8c02
- samp.pvr: GreenBackgroundSign at 5604976: unsupported encoding 0x8c02
- samp.pvr: GreenDirt1 at 5610130: unsupported encoding 0x8c02
- samp.pvr: grey at 5653420: unsupported encoding 0x8c02
- samp.pvr: grey002 at 5654204: unsupported encoding 0x8c02
- samp.pvr: grey-10-percent at 5665168: unsupported encoding 0x8c02
- samp.pvr: grey-20-percent at 5665952: unsupported encoding 0x8c02
- samp.pvr: grey-30-percent at 5666736: unsupported encoding 0x8c02
- samp.pvr: grey-40-percent at 5667520: unsupported encoding 0x8c02
- samp.pvr: grey-60-percent at 5668304: unsupported encoding 0x8c02
- samp.pvr: grey-70-percent at 5669088: unsupported encoding 0x8c02
- samp.pvr: grey-80-percent at 5669872: unsupported encoding 0x8c02
- samp.pvr: grey-90-percent at 5670656: unsupported encoding 0x8c02
- samp.pvr: grey-93-percent at 5671440: unsupported encoding 0x8c02
- samp.pvr: grey-95-percent at 5672224: unsupported encoding 0x8c02
- samp.pvr: greyground256 at 5673008: unsupported encoding 0x8c02
- samp.pvr: greywallc128 at 5683972: unsupported encoding 0x8c02
- samp.pvr: grove at 5694936: unsupported encoding 0x8c02
- samp.pvr: gtasamapbit1 at 5705872: unsupported encoding 0x8c02
- samp.pvr: gtasamapbit2 at 5749604: unsupported encoding 0x8c02
- samp.pvr: gtasamapbit3 at 5793336: unsupported encoding 0x8c02
- samp.pvr: gtasamapbit4 at 5837068: unsupported encoding 0x8c02
- samp.pvr: gtasavectormap1 at 5880786: unsupported encoding 0x8c02
- samp.pvr: gun_melee at 5924518: unsupported encoding 0x8c02
- samp.pvr: gunz at 5927290: unsupported encoding 0x8c02
- samp.pvr: gym_floor5 at 5938254: unsupported encoding 0x8c02
- samp.pvr: gymshop1_LAe at 5981986: unsupported encoding 0x8c02
- samp.pvr: gymshop2_LAe at 5992852: unsupported encoding 0x8c02
- samp.pvr: handcuffs01 at 6003802: unsupported encoding 0x8c02
- samp.pvr: HandcuffsBlack1 at 6006574: unsupported encoding 0x8c02
- samp.pvr: handle2 at 6017026: unsupported encoding 0x8c02
- samp.pvr: hardhat2map at 6058560: unsupported encoding 0x8c02
- samp.pvr: hardhat3map at 6090736: unsupported encoding 0x8c02
- samp.pvr: hatmancblk at 6121516: unsupported encoding 0x8c02
- samp.pvr: hatmancplaid at 6121660: unsupported encoding 0x8c02
- samp.pvr: hatmap1 at 6122384: unsupported encoding 0x8c02
- samp.pvr: hatmap2 at 6133206: unsupported encoding 0x8c02
- samp.pvr: hatmap3 at 6143708: unsupported encoding 0x8c02
- samp.pvr: hattiger at 6154672: unsupported encoding 0x8c02
- samp.pvr: hazardtile6 at 6157444: unsupported encoding 0x8c02
- samp.pvr: hazardtile13 at 6160216: unsupported encoding 0x8c02
- samp.pvr: hazardtile13-128x128 at 6162988: unsupported encoding 0x8c02
- samp.pvr: hazardtile15-3 at 6173952: unsupported encoding 0x8c02
- samp.pvr: hazardtile19-2 at 6184846: unsupported encoding 0x8c02
- samp.pvr: hazardwall2 at 6195810: unsupported encoding 0x8c02
- samp.pvr: headphones01 at 6206774: unsupported encoding 0x8c02
- samp.pvr: headphones02 at 6209430: unsupported encoding 0x8c02
- samp.pvr: headphones03 at 6211662: unsupported encoding 0x8c02
- samp.pvr: headphones04 at 6214434: unsupported encoding 0x8c02
- samp.pvr: Heliconcrete at 6217150: unsupported encoding 0x8c02
- samp.pvr: helipad_bits at 6260882: unsupported encoding 0x8c02
- samp.pvr: helmet at 6271846: unsupported encoding 0x8c02
- samp.pvr: helmet2 at 6274576: unsupported encoding 0x8c02
- samp.pvr: helmetmap1 at 6277292: unsupported encoding 0x8c02
- samp.pvr: helmetmap2 at 6280022: unsupported encoding 0x8c02
- samp.pvr: helmetmap3 at 6290916: unsupported encoding 0x8c02
- samp.pvr: hilcouwall2 at 6293646: unsupported encoding 0x8c02
- samp.pvr: hockeymask at 6304610: unsupported encoding 0x8c02
- samp.pvr: hockeymask2 at 6307172: unsupported encoding 0x8c02
- samp.pvr: hockeymask3 at 6309718: unsupported encoding 0x8c02
- samp.pvr: hoodyhat1 at 6312264: unsupported encoding 0x8c02
- samp.pvr: hoodyhat2 at 6320008: unsupported encoding 0x8c02
- samp.pvr: hoodyhat3 at 6330958: unsupported encoding 0x8c02
- samp.pvr: hospital_wall2 at 6341670: unsupported encoding 0x8c02
- samp.pvr: hospital3_sfw at 6381864: unsupported encoding 0x8c02
- samp.pvr: hotdog01 at 6425596: unsupported encoding 0x8c02
- samp.pvr: invisible at 6426320: unsupported encoding 0x8c02
- samp.pvr: jumpside1_256 at 6426354: unsupported encoding 0x8c02
- samp.pvr: jumptop1_128 at 6437304: unsupported encoding 0x8c02
- samp.pvr: kb_kit_wal1 at 6448268: unsupported encoding 0x8c02
- samp.pvr: kb_sheet_pilay2 at 6459232: unsupported encoding 0x8c02
- samp.pvr: kbcornice_2_128 at 6470196: unsupported encoding 0x8c02
- samp.pvr: kbedhead at 6481118: unsupported encoding 0x8c02
- samp.pvr: kbedside at 6483820: unsupported encoding 0x8c02
- samp.pvr: kilotray at 6494784: unsupported encoding 0x8c02
- samp.pvr: knot_wood128 at 6505600: unsupported encoding 0x8c02
- samp.pvr: knot_woodpaint128 at 6516564: unsupported encoding 0x8c02
- samp.pvr: la_carp3 at 6527528: unsupported encoding 0x8c02
- samp.pvr: LaptopSAMP1 at 6538492: unsupported encoding 0x8c02
- samp.pvr: LaptopScreen1 at 6549152: unsupported encoding 0x8c02
- samp.pvr: LaptopScreen2 at 6560116: unsupported encoding 0x8c02
- samp.pvr: LaptopScreen3 at 6569436: unsupported encoding 0x8c02
- samp.pvr: laserbeam-2-64x64 at 6575540: unsupported encoding 0x8c02
- samp.pvr: laserbeam-3-64x64 at 6578372: unsupported encoding 0x8c02
- samp.pvr: laserbeam-4-64x64 at 6581204: unsupported encoding 0x8c02
- samp.pvr: laserbeam-5-64x64 at 6584036: unsupported encoding 0x8c02
- samp.pvr: laserbeam-6-64x64 at 6586868: unsupported encoding 0x8c02
- samp.pvr: laserbeam64x64 at 6589700: unsupported encoding 0x8c02
- samp.pvr: laserwarninglabel at 6592532: unsupported encoding 0x8c02
- samp.pvr: lasjmscruffwall3 at 6593256: unsupported encoding 0x8c02
- samp.pvr: lava1 at 6636988: unsupported encoding 0x8c02
- samp.pvr: lavalake at 6647952: unsupported encoding 0x8c02
- samp.pvr: LeftCurveSign at 6658916: unsupported encoding 0x8c02
- samp.pvr: LeftTurnSign at 6661520: unsupported encoding 0x8c02
- samp.pvr: LegHam1 at 6664166: unsupported encoding 0x8c02
- samp.pvr: liftdoors_kb_256 at 6674952: unsupported encoding 0x8c02
- samp.pvr: lightbar1 at 6685888: unsupported encoding 0x8c02
- samp.pvr: lightblue at 6725658: unsupported encoding 0x8c02
- samp.pvr: lightning2-3 at 6726442: unsupported encoding 0x8c02
- samp.pvr: lighton at 6729654: unsupported encoding 0x8c02
- samp.pvr: LightSwitch1 at 6740618: unsupported encoding 0x8c02
- samp.pvr: LightSwitch2 at 6743390: unsupported encoding 0x8c02
- samp.pvr: LightSwitch3 at 6746134: unsupported encoding 0x8c02
- samp.pvr: lime at 6757010: unsupported encoding 0x8c02
- samp.pvr: line at 6757794: unsupported encoding 0x8c02
- samp.pvr: lombard_build3_1 at 6768758: unsupported encoding 0x8c02
- samp.pvr: lsmall_window01 at 6812210: unsupported encoding 0x8c02
- samp.pvr: LSSkyScraper1Windows at 6812482: unsupported encoding 0x8c02
- samp.pvr: mallint01 at 6854534: unsupported encoding 0x8c02
- samp.pvr: mapicon2 at 6865498: unsupported encoding 0x8c02
- samp.pvr: mapicon3 at 6865710: unsupported encoding 0x8c02
- samp.pvr: mapicon4 at 6865922: unsupported encoding 0x8c02
- samp.pvr: mapicon5 at 6866134: unsupported encoding 0x8c02
- samp.pvr: mapicon6 at 6866346: unsupported encoding 0x8c02
- samp.pvr: mapicon7 at 6866558: unsupported encoding 0x8c02
- samp.pvr: mapicon8 at 6866770: unsupported encoding 0x8c02
- samp.pvr: mapicon9 at 6866964: unsupported encoding 0x8c02
- samp.pvr: mapicon10 at 6867176: unsupported encoding 0x8c02
- samp.pvr: mapicon11 at 6867388: unsupported encoding 0x8c02
- samp.pvr: mapicon12 at 6867600: unsupported encoding 0x8c02
- samp.pvr: mapicon13 at 6867812: unsupported encoding 0x8c02
- samp.pvr: mapicon14 at 6868024: unsupported encoding 0x8c02
- samp.pvr: mapicon15 at 6868236: unsupported encoding 0x8c02
- samp.pvr: mapicon16 at 6868448: unsupported encoding 0x8c02
- samp.pvr: mapicon17 at 6868660: unsupported encoding 0x8c02
- samp.pvr: mapicon18 at 6868872: unsupported encoding 0x8c02
- samp.pvr: mapicon19 at 6869084: unsupported encoding 0x8c02
- samp.pvr: mapicon20 at 6869296: unsupported encoding 0x8c02
- samp.pvr: mapicon21 at 6869508: unsupported encoding 0x8c02
- samp.pvr: mapicon22 at 6869720: unsupported encoding 0x8c02
- samp.pvr: mapicon23 at 6869932: unsupported encoding 0x8c02
- samp.pvr: mapicon24 at 6870144: unsupported encoding 0x8c02
- samp.pvr: mapicon25 at 6870356: unsupported encoding 0x8c02
- samp.pvr: mapicon26 at 6870568: unsupported encoding 0x8c02
- samp.pvr: mapicon27 at 6870780: unsupported encoding 0x8c02
- samp.pvr: mapicon28 at 6870992: unsupported encoding 0x8c02
- samp.pvr: mapicon29 at 6871204: unsupported encoding 0x8c02
- samp.pvr: mapicon30 at 6871416: unsupported encoding 0x8c02
- samp.pvr: mapicon31 at 6871628: unsupported encoding 0x8c02
- samp.pvr: mapicon31-2 at 6871840: unsupported encoding 0x8c02
- samp.pvr: mapicon31-3 at 6872052: unsupported encoding 0x8c02
- samp.pvr: mapicon31-4 at 6872264: unsupported encoding 0x8c02
- samp.pvr: mapicon31-5 at 6872476: unsupported encoding 0x8c02
- samp.pvr: mapicon32 at 6872688: unsupported encoding 0x8c02
- samp.pvr: mapicon33 at 6872900: unsupported encoding 0x8c02
- samp.pvr: mapicon34 at 6873112: unsupported encoding 0x8c02
- samp.pvr: mapicon35 at 6873324: unsupported encoding 0x8c02
- samp.pvr: mapicon36 at 6873536: unsupported encoding 0x8c02
- samp.pvr: mapicon37 at 6873748: unsupported encoding 0x8c02
- samp.pvr: mapicon38 at 6873960: unsupported encoding 0x8c02
- samp.pvr: mapicon39 at 6874172: unsupported encoding 0x8c02
- samp.pvr: mapicon40 at 6874366: unsupported encoding 0x8c02
- samp.pvr: mapicon41 at 6874560: unsupported encoding 0x8c02
- samp.pvr: mapicon42 at 6874754: unsupported encoding 0x8c02
- samp.pvr: mapicon43 at 6874966: unsupported encoding 0x8c02
- samp.pvr: mapicon44 at 6875178: unsupported encoding 0x8c02
- samp.pvr: mapicon45 at 6875390: unsupported encoding 0x8c02
- samp.pvr: mapicon46 at 6875602: unsupported encoding 0x8c02
- samp.pvr: mapicon47 at 6875796: unsupported encoding 0x8c02
- samp.pvr: mapicon48 at 6876008: unsupported encoding 0x8c02
- samp.pvr: mapicon49 at 6876220: unsupported encoding 0x8c02
- samp.pvr: mapicon50 at 6876414: unsupported encoding 0x8c02
- samp.pvr: mapicon51 at 6876608: unsupported encoding 0x8c02
- samp.pvr: mapicon52 at 6876820: unsupported encoding 0x8c02
- samp.pvr: mapicon53 at 6877032: unsupported encoding 0x8c02
- samp.pvr: mapicon54 at 6877244: unsupported encoding 0x8c02
- samp.pvr: mapicon55 at 6877456: unsupported encoding 0x8c02
- samp.pvr: mapicon56 at 6877668: unsupported encoding 0x8c02
- samp.pvr: mapicon57 at 6877880: unsupported encoding 0x8c02
- samp.pvr: mapicon58 at 6878092: unsupported encoding 0x8c02
- samp.pvr: mapicon59 at 6878304: unsupported encoding 0x8c02
- samp.pvr: mapicon60 at 6878516: unsupported encoding 0x8c02
- samp.pvr: mapicon61 at 6878728: unsupported encoding 0x8c02
- samp.pvr: mapicon62 at 6878940: unsupported encoding 0x8c02
- samp.pvr: mapicon63 at 6879152: unsupported encoding 0x8c02
- samp.pvr: mapiconfire1 at 6879332: unsupported encoding 0x8c02
- samp.pvr: mapiconlight1 at 6880056: unsupported encoding 0x8c02
- samp.pvr: mapiconnew11 at 6880780: unsupported encoding 0x8c02
- samp.pvr: mapiconnew12 at 6880992: unsupported encoding 0x8c02
- samp.pvr: mapiconnew13 at 6881204: unsupported encoding 0x8c02
- samp.pvr: mapiconnew14 at 6881416: unsupported encoding 0x8c02
- samp.pvr: mapiconnew15 at 6881628: unsupported encoding 0x8c02
- samp.pvr: mapiconnew16 at 6881840: unsupported encoding 0x8c02
- samp.pvr: mapiconnew17 at 6882052: unsupported encoding 0x8c02
- samp.pvr: mapiconnew18 at 6882264: unsupported encoding 0x8c02
- samp.pvr: mapiconnew19 at 6882476: unsupported encoding 0x8c02
- samp.pvr: mapiconnew20 at 6882688: unsupported encoding 0x8c02
- samp.pvr: marb002 at 6882900: unsupported encoding 0x8c02
- samp.pvr: MaterialText1 at 6893864: unsupported encoding 0x8c02
- samp.pvr: MeatTray1 at 6893898: unsupported encoding 0x8c02
- samp.pvr: MedicalBox1b at 6896670: unsupported encoding 0x8c02
- samp.pvr: Metal1_128 at 6907634: unsupported encoding 0x8c02
- samp.pvr: metal1-128x128 at 6918598: unsupported encoding 0x8c02
- samp.pvr: Metal3_64_hole at 6929562: unsupported encoding 0x8c02
- samp.pvr: metal10 at 6932334: unsupported encoding 0x8c02
- samp.pvr: metal013 at 6943284: unsupported encoding 0x8c02
- samp.pvr: metal061 at 6954248: unsupported encoding 0x8c02
- samp.pvr: metalalumox1 at 7129052: unsupported encoding 0x8c02
- samp.pvr: metalblack1 at 7131824: unsupported encoding 0x8c02
- samp.pvr: metalblack1-2 at 7142788: unsupported encoding 0x8c02
- samp.pvr: metaldrumold1 at 7153722: unsupported encoding 0x8c02
- samp.pvr: metalfence3 at 7164686: unsupported encoding 0x8c02
- samp.pvr: metalflooring at 7175710: unsupported encoding 0x8c02
- samp.pvr: metalflooring4 at 7186674: unsupported encoding 0x8c02
- samp.pvr: metalflooring44-2 at 7197638: unsupported encoding 0x8c02
- samp.pvr: metalgrid15-2 at 7241370: unsupported encoding 0x8c02
- samp.pvr: metalic_64 at 7252320: unsupported encoding 0x8c02
- samp.pvr: metalox64 at 7255036: unsupported encoding 0x8c02
- samp.pvr: MetalPanel1 at 7257808: unsupported encoding 0x8c02
- samp.pvr: MetalPanel2 at 7268772: unsupported encoding 0x8c02
- samp.pvr: MetalPanel3 at 7279632: unsupported encoding 0x8c02
- samp.pvr: MetalPanel4 at 7290596: unsupported encoding 0x8c02
- samp.pvr: metalplate1 at 7301560: unsupported encoding 0x8c02
- samp.pvr: metalplate9 at 7345292: unsupported encoding 0x8c02
- samp.pvr: metalplate23-3 at 7356256: unsupported encoding 0x8c02
- samp.pvr: metalpylonred at 7359028: unsupported encoding 0x8c02
- samp.pvr: metalshinydented1 at 7361800: unsupported encoding 0x8c02
- samp.pvr: metpat64 at 7364572: unsupported encoding 0x8c02
- samp.pvr: Microphone1 at 7367344: unsupported encoding 0x8c02
- samp.pvr: MicrophoneStand1 at 7377456: unsupported encoding 0x8c02
- samp.pvr: mine_64 at 7413714: unsupported encoding 0x8c02
- samp.pvr: mirrortile3 at 7416486: unsupported encoding 0x8c02
- samp.pvr: mobilephone1-1 at 7460218: unsupported encoding 0x8c02
- samp.pvr: mobilephone1-2 at 7462990: unsupported encoding 0x8c02
- samp.pvr: mobilephone1-3 at 7465748: unsupported encoding 0x8c02
- samp.pvr: mobilephone2-1 at 7468520: unsupported encoding 0x8c02
- samp.pvr: mobilephone2-2 at 7471292: unsupported encoding 0x8c02
- samp.pvr: mobilephone2-3 at 7474064: unsupported encoding 0x8c02
- samp.pvr: mobilephone3-1 at 7476836: unsupported encoding 0x8c02
- samp.pvr: mobilephone3-2 at 7479608: unsupported encoding 0x8c02
- samp.pvr: mobilephone3-3 at 7482366: unsupported encoding 0x8c02
- samp.pvr: mobilephone4-1 at 7485138: unsupported encoding 0x8c02
- samp.pvr: mobilephone4-2 at 7487910: unsupported encoding 0x8c02
- samp.pvr: mobilephone4-3 at 7490668: unsupported encoding 0x8c02
- samp.pvr: mobilephone5-1 at 7493440: unsupported encoding 0x8c02
- samp.pvr: mobilephone5-2 at 7496212: unsupported encoding 0x8c02
- samp.pvr: mobilephone5-3 at 7498984: unsupported encoding 0x8c02
- samp.pvr: mobilephone6-1 at 7501756: unsupported encoding 0x8c02
- samp.pvr: mobilephone6-2 at 7504528: unsupported encoding 0x8c02
- samp.pvr: mobilephone6-3 at 7507300: unsupported encoding 0x8c02
- samp.pvr: mobilephone7-1 at 7510072: unsupported encoding 0x8c02
- samp.pvr: mobilephone7-2 at 7512844: unsupported encoding 0x8c02
- samp.pvr: mobilephone7-3 at 7515602: unsupported encoding 0x8c02
- samp.pvr: mobilephone8-1 at 7518374: unsupported encoding 0x8c02
- samp.pvr: mobilephone8-2 at 7521132: unsupported encoding 0x8c02
- samp.pvr: mobilephone8-3 at 7523890: unsupported encoding 0x8c02
- samp.pvr: mobilephone9-1 at 7526648: unsupported encoding 0x8c02
- samp.pvr: mobilephone9-2 at 7529420: unsupported encoding 0x8c02
- samp.pvr: mobilephone9-3 at 7532192: unsupported encoding 0x8c02
- samp.pvr: mobilephone10-1 at 7534964: unsupported encoding 0x8c02
- samp.pvr: mobilephone10-2 at 7537736: unsupported encoding 0x8c02
- samp.pvr: mobilephone10-3 at 7540508: unsupported encoding 0x8c02
- samp.pvr: monocle01 at 7543280: unsupported encoding 0x8c02
- samp.pvr: motel_wall3 at 7544004: unsupported encoding 0x8c02
- samp.pvr: moustache01 at 7554968: unsupported encoding 0x8c02
- samp.pvr: mp_bobbie_pompom at 7557740: unsupported encoding 0x8c02
- samp.pvr: mp_bobbie_pompom1 at 7568704: unsupported encoding 0x8c02
- samp.pvr: mp_bobbie_pompom2 at 7579668: unsupported encoding 0x8c02
- samp.pvr: mp_burn_ceiling at 7590632: unsupported encoding 0x8c02
- samp.pvr: mp_carter_bwall at 7634364: unsupported encoding 0x8c02
- samp.pvr: mp_carter_wall at 7678096: unsupported encoding 0x8c02
- samp.pvr: mp_cloth_vicfloor at 7721800: unsupported encoding 0x8c02
- samp.pvr: mp_cloth_wall at 7732764: unsupported encoding 0x8c02
- samp.pvr: mp_cop_whiteboard at 7743700: unsupported encoding 0x8c02
- samp.pvr: mp_diner_wood at 7787390: unsupported encoding 0x8c02
- samp.pvr: mp_diner_woodwall at 7798354: unsupported encoding 0x8c02
- samp.pvr: mp_furn_floor at 7842086: unsupported encoding 0x8c02
- samp.pvr: mp_gs_libwall at 7885818: unsupported encoding 0x8c02
- samp.pvr: mp_motel_bed1 at 7929550: unsupported encoding 0x8c02
- samp.pvr: mp_motel_bluew at 7968360: unsupported encoding 0x8c02
- samp.pvr: mp_motel_carpet at 8012092: unsupported encoding 0x8c02
- samp.pvr: mp_motel_carpet1 at 8055824: unsupported encoding 0x8c02
- samp.pvr: mp_motel_pinkw at 8099556: unsupported encoding 0x8c02
- samp.pvr: mp_motel_whitewall at 8143260: unsupported encoding 0x8c02
- samp.pvr: mp_shop_floor2 at 8186992: unsupported encoding 0x8c02
- samp.pvr: multi086 at 8230724: unsupported encoding 0x8c02
- samp.pvr: NoParkingSignL at 8241688: unsupported encoding 0x8c02
- samp.pvr: NoParkingSignR at 8251920: unsupported encoding 0x8c02
- samp.pvr: nt_bonav1 at 8262108: unsupported encoding 0x8c02
- samp.pvr: nt_phone1 at 8272512: unsupported encoding 0x8c02
- samp.pvr: nt_phone2 at 8275284: unsupported encoding 0x8c02
- samp.pvr: officewallsnew1 at 8286248: unsupported encoding 0x8c02
- samp.pvr: officewallsnew2 at 8297058: unsupported encoding 0x8c02
- samp.pvr: officewallsnew3 at 8340160: unsupported encoding 0x8c02
- samp.pvr: OilCan1 at 8383360: unsupported encoding 0x8c02
- samp.pvr: OneWaySignL at 8394324: unsupported encoding 0x8c02
- samp.pvr: OneWaySignR at 8404416: unsupported encoding 0x8c02
- samp.pvr: orang006 at 8414494: unsupported encoding 0x8c02
- samp.pvr: orange at 8425458: unsupported encoding 0x8c02
- samp.pvr: Orange1 at 8426242: unsupported encoding 0x8c02
- samp.pvr: Oranges1 at 8437206: unsupported encoding 0x8c02
- samp.pvr: oranggrad32 at 8448170: unsupported encoding 0x8c02
- samp.pvr: orbcap at 8448852: unsupported encoding 0x8c02
- samp.pvr: otb_numbers at 8449282: unsupported encoding 0x8c02
- samp.pvr: Padlock1 at 8459888: unsupported encoding 0x8c02
- samp.pvr: pagermap1 at 8468706: unsupported encoding 0x8c02
- samp.pvr: paperbacking at 8512410: unsupported encoding 0x8c02
- samp.pvr: pavea256 at 8523374: unsupported encoding 0x8c02
- samp.pvr: pd_jail_door_top01 at 8567106: unsupported encoding 0x8c02
- samp.pvr: pd_jail_door01 at 8608788: unsupported encoding 0x8c02
- samp.pvr: pd_jail_door02 at 8647918: unsupported encoding 0x8c02
- samp.pvr: pilothat01 at 8684042: unsupported encoding 0x8c02
- samp.pvr: pinelo128 at 8686814: unsupported encoding 0x8c02
- samp.pvr: pinkwall01_64 at 8697644: unsupported encoding 0x8c02
- samp.pvr: plainhelmet1 at 8700416: unsupported encoding 0x8c02
- samp.pvr: plainhelmet2 at 8711350: unsupported encoding 0x8c02
- samp.pvr: plainhelmet3 at 8722284: unsupported encoding 0x8c02
- samp.pvr: plainhelmet4 at 8733234: unsupported encoding 0x8c02
- samp.pvr: plainhelmet5 at 8744198: unsupported encoding 0x8c02
- samp.pvr: planks01 at 8755134: unsupported encoding 0x8c02
- samp.pvr: plastic at 8766098: unsupported encoding 0x8c02
- samp.pvr: plastic5-small at 8777034: unsupported encoding 0x8c02
- samp.pvr: Plate at 8777758: unsupported encoding 0x8c02
- samp.pvr: police_lights01 at 8788366: unsupported encoding 0x8c02
- samp.pvr: PoliceBadge2 at 8791138: unsupported encoding 0x8c02
- samp.pvr: PoliceBadge3 at 8791862: unsupported encoding 0x8c02
- samp.pvr: policecap2 at 8792586: unsupported encoding 0x8c02
- samp.pvr: policecap3 at 8836060: unsupported encoding 0x8c02
- samp.pvr: policeglasses1 at 8879792: unsupported encoding 0x8c02
- samp.pvr: policeglasses2 at 8912448: unsupported encoding 0x8c02
- samp.pvr: policeglasses3 at 8945678: unsupported encoding 0x8c02
- samp.pvr: policehat01 at 8978992: unsupported encoding 0x8c02
- samp.pvr: policehatmap1 at 8981764: unsupported encoding 0x8c02
- samp.pvr: policehatmap2 at 9017328: unsupported encoding 0x8c02
- samp.pvr: PoliceOfficer2 at 9052896: unsupported encoding 0x8c02
- samp.pvr: PoliceOfficer3 at 9055668: unsupported encoding 0x8c02
- samp.pvr: PoliceRadio1 at 9058440: unsupported encoding 0x8c02
- samp.pvr: PoliceShield at 9061212: unsupported encoding 0x8c02
- samp.pvr: PoliceShieldGls at 9069062: unsupported encoding 0x8c02
- samp.pvr: PoliceVisorStrobe1 at 9079900: unsupported encoding 0x8c02
- samp.pvr: poshbox3a at 9121740: unsupported encoding 0x8c02
- samp.pvr: poshbox3b at 9155934: unsupported encoding 0x8c02
- samp.pvr: poshbox3c at 9195538: unsupported encoding 0x8c02
- samp.pvr: pumpkin01 at 9239256: unsupported encoding 0x8c02
- samp.pvr: PurpleDirt1 at 9282974: unsupported encoding 0x8c02
- samp.pvr: Radiation at 9326396: unsupported encoding 0x8c02
- samp.pvr: Railing3 at 9328992: unsupported encoding 0x8c02
- samp.pvr: red at 9339180: unsupported encoding 0x8c02
- samp.pvr: red-2 at 9339964: unsupported encoding 0x8c02
- samp.pvr: red-2-2 at 9340748: unsupported encoding 0x8c02
- samp.pvr: red-3 at 9341532: unsupported encoding 0x8c02
- samp.pvr: red-4 at 9342316: unsupported encoding 0x8c02
- samp.pvr: red032 at 9343100: unsupported encoding 0x8c02
- samp.pvr: red-512x512 at 9354064: unsupported encoding 0x8c02
- samp.pvr: redbrickground256 at 9392182: unsupported encoding 0x8c02
- samp.pvr: RedDirt1 at 9403146: unsupported encoding 0x8c02
- samp.pvr: redgravel at 9446404: unsupported encoding 0x8c02
- samp.pvr: redlaser at 9457368: unsupported encoding 0x8c02
- samp.pvr: redrailing at 9458152: unsupported encoding 0x8c02
- samp.pvr: redstripes-16x16 at 9460924: unsupported encoding 0x8c02
- samp.pvr: RedWall1 at 9461136: unsupported encoding 0x8c02
- samp.pvr: reeedgrad32 at 9472100: unsupported encoding 0x8c02
- samp.pvr: rifa at 9472824: unsupported encoding 0x8c02
- samp.pvr: RightCurveSign at 9483746: unsupported encoding 0x8c02
- samp.pvr: RightTurnSign at 9486336: unsupported encoding 0x8c02
- samp.pvr: road1-3 at 9489024: unsupported encoding 0x8c02
- samp.pvr: RoadClosedSign at 9499988: unsupported encoding 0x8c02
- samp.pvr: roadguides at 9509814: unsupported encoding 0x8c02
- samp.pvr: RoadInters1 at 9512586: unsupported encoding 0x8c02
- samp.pvr: RoadWorkZoneSign at 9687390: unsupported encoding 0x8c02
- samp.pvr: RoadWorkZoneSign2 at 9690050: unsupported encoding 0x8c02
- samp.pvr: rockbrown1 at 9692710: unsupported encoding 0x8c02
- samp.pvr: rocktb128 at 9736442: unsupported encoding 0x8c02
- samp.pvr: rodpole2 at 9747406: unsupported encoding 0x8c02
- samp.pvr: rollin at 9748130: unsupported encoding 0x8c02
- samp.pvr: rustyboltpanel at 9758858: unsupported encoding 0x8c02
- samp.pvr: safetymesh at 9761630: unsupported encoding 0x8c02
- samp.pvr: SAMPBlack at 9805194: unsupported encoding 0x8c02
- samp.pvr: sampeasteregg at 9805978: unsupported encoding 0x8c02
- samp.pvr: SAMPKeycard1 at 9816942: unsupported encoding 0x8c02
- samp.pvr: SAMPLCDTV1 at 9825888: unsupported encoding 0x8c02
- samp.pvr: SAMPLCDTV1Screen at 9834486: unsupported encoding 0x8c02
- samp.pvr: samporange at 9834758: unsupported encoding 0x8c02
- samp.pvr: samppicture1 at 9835542: unsupported encoding 0x8c02
- samp.pvr: samppicture2 at 9879246: unsupported encoding 0x8c02
- samp.pvr: samppicture3 at 9922698: unsupported encoding 0x8c02
- samp.pvr: samppicture4 at 9966416: unsupported encoding 0x8c02
- samp.pvr: SAMPWhite at 10009336: unsupported encoding 0x8c02
- samp.pvr: santahat1 at 10010120: unsupported encoding 0x8c02
- samp.pvr: santahat2 at 10020900: unsupported encoding 0x8c02
- samp.pvr: santahat3 at 10031724: unsupported encoding 0x8c02
- samp.pvr: santall8s1 at 10042548: unsupported encoding 0x8c02
- samp.pvr: sanwel1 at 10045320: unsupported encoding 0x8c02
- samp.pvr: sanwel4 at 10056270: unsupported encoding 0x8c02
- samp.pvr: sanwel5 at 10058954: unsupported encoding 0x8c02
- samp.pvr: scarf01 at 10061726: unsupported encoding 0x8c02
- samp.pvr: scratchedmetal at 10062450: unsupported encoding 0x8c02
- samp.pvr: screw at 10073414: unsupported encoding 0x8c02
- samp.pvr: SeniorLeadOfficer at 10076186: unsupported encoding 0x8c02
- samp.pvr: Sergeant1 at 10078958: unsupported encoding 0x8c02
- samp.pvr: Sergeant2 at 10081730: unsupported encoding 0x8c02
- samp.pvr: seville at 10084502: unsupported encoding 0x8c02
- samp.pvr: sf_concrete1 at 10095466: unsupported encoding 0x8c02
- samp.pvr: shingles3 at 10139198: unsupported encoding 0x8c02
- samp.pvr: shingles4 at 10150162: unsupported encoding 0x8c02
- samp.pvr: shop_floor1 at 10161126: unsupported encoding 0x8c02
- samp.pvr: silk5-128x128 at 10172058: unsupported encoding 0x8c02
- samp.pvr: silk6-128x128 at 10174830: unsupported encoding 0x8c02
- samp.pvr: silk7-128x128 at 10177602: unsupported encoding 0x8c02
- samp.pvr: silk8-128x128 at 10180374: unsupported encoding 0x8c02
- samp.pvr: silk9-128x128 at 10183146: unsupported encoding 0x8c02
- samp.pvr: sillyhelmet1 at 10185918: unsupported encoding 0x8c02
- samp.pvr: sillyhelmet2 at 10188690: unsupported encoding 0x8c02
- samp.pvr: sillyhelmet3 at 10190384: unsupported encoding 0x8c02
- samp.pvr: simplewall256 at 10193156: unsupported encoding 0x8c02
- samp.pvr: skullyblk at 10204120: unsupported encoding 0x8c02
- samp.pvr: skullygrn at 10215056: unsupported encoding 0x8c02
- samp.pvr: sl_concretewall1 at 10226020: unsupported encoding 0x8c02
- samp.pvr: sl_stapldoor1 at 10269752: unsupported encoding 0x8c02
- samp.pvr: SledgeHammer1 at 10313162: unsupported encoding 0x8c02
- samp.pvr: Smileyface1 at 10350050: unsupported encoding 0x8c02
- samp.pvr: Smileyface2 at 10350756: unsupported encoding 0x8c02
- samp.pvr: SMYST at 10392488: unsupported encoding 0x8c02
- samp.pvr: snow2 at 10405646: unsupported encoding 0x8c02
- samp.pvr: SnowPlow1 at 10451888: unsupported encoding 0x8c02
- samp.pvr: SoapBar1 at 10495550: unsupported encoding 0x8c02
- samp.pvr: speed_bump01 at 10505730: unsupported encoding 0x8c02
- samp.pvr: speedcameramap1 at 10516652: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit5Sign at 10559698: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit10Sign at 10569400: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit15Sign at 10579660: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit20Sign at 10589892: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit25Sign at 10600128: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit30Sign at 10610350: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit35Sign at 10620712: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit40Sign at 10631004: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit45Sign at 10641310: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit50Sign at 10651490: unsupported encoding 0x8c02
- samp.pvr: SpeedLimit55Sign at 10661796: unsupported encoding 0x8c02
- samp.pvr: SpeedLimitBlankSign at 10672032: unsupported encoding 0x8c02
- samp.pvr: sphere at 10680186: unsupported encoding 0x8c02
- samp.pvr: steel64 at 10719970: unsupported encoding 0x8c02
- samp.pvr: steel256128 at 10722742: unsupported encoding 0x8c02
- samp.pvr: stonefloortile13 at 10732526: unsupported encoding 0x8c02
- samp.pvr: stonewall4 at 10776258: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-2 at 10819990: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-3 at 10830940: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-4 at 10841904: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-5 at 10852868: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-10 at 10896390: unsupported encoding 0x8c02
- samp.pvr: stonewalltile4 at 10907326: unsupported encoding 0x8c02
- samp.pvr: StopSign at 10951058: unsupported encoding 0x8c02
- samp.pvr: StopSignAhead at 10953830: unsupported encoding 0x8c02
- samp.pvr: stormdrain3_nt at 10956560: unsupported encoding 0x8c02
- samp.pvr: stormdrain6 at 10967524: unsupported encoding 0x8c02
- samp.pvr: stormdrain7 at 10970296: unsupported encoding 0x8c02
- samp.pvr: StreetSign at 10981260: unsupported encoding 0x8c02
- samp.pvr: studiowall4_law at 10986828: unsupported encoding 0x8c02
- samp.pvr: sw_policeline at 10997792: unsupported encoding 0x8c02
- samp.pvr: swat at 11041510: unsupported encoding 0x8c02
- samp.pvr: tarmacplain1 at 11085032: unsupported encoding 0x8c02
- samp.pvr: tasermap1 at 11095996: unsupported encoding 0x8c02
- samp.pvr: taxi01 at 11139574: unsupported encoding 0x8c02
- samp.pvr: taxi02 at 11141776: unsupported encoding 0x8c02
- samp.pvr: taxi03 at 11143744: unsupported encoding 0x8c02
- samp.pvr: taxi04 at 11146108: unsupported encoding 0x8c02
- samp.pvr: telepole2128 at 11148076: unsupported encoding 0x8c02
- samp.pvr: temple at 11159040: unsupported encoding 0x8c02
- samp.pvr: TileBlue1 at 11169818: unsupported encoding 0x8c02
- samp.pvr: Tiles7-128x128 at 11180782: unsupported encoding 0x8c02
- samp.pvr: TilesSwimmingPool2 at 11191746: unsupported encoding 0x8c02
- samp.pvr: TIntersectionSign at 11202710: unsupported encoding 0x8c02
- samp.pvr: ToiletPaperRoll1 at 11205412: unsupported encoding 0x8c02
- samp.pvr: Tomato1 at 11215854: unsupported encoding 0x8c02
- samp.pvr: tony at 11226790: unsupported encoding 0x8c02
- samp.pvr: toolwall1 at 11251244: unsupported encoding 0x8c02
- samp.pvr: tophat01 at 11294976: unsupported encoding 0x8c02
- samp.pvr: tophat02 at 11305940: unsupported encoding 0x8c02
- samp.pvr: torch-glass-64x64 at 11316904: unsupported encoding 0x8c02
- samp.pvr: TowAwayZoneSign at 11319676: unsupported encoding 0x8c02
- samp.pvr: TrafficCamera at 11329152: unsupported encoding 0x8c02
- samp.pvr: TrafficLightsSign at 11331756: unsupported encoding 0x8c02
- samp.pvr: truchettiling3-4 at 11334430: unsupported encoding 0x8c02
- samp.pvr: tubelite at 11337184: unsupported encoding 0x8c02
- samp.pvr: upt_fence_mesh at 11348148: unsupported encoding 0x8c02
- samp.pvr: vagos at 11391880: unsupported encoding 0x8c02
- samp.pvr: veg_hedge1_256 at 11402826: unsupported encoding 0x8c02
- samp.pvr: vehicle_barrier01 at 11446558: unsupported encoding 0x8c02
- samp.pvr: vehiclelights128 at 11457522: unsupported encoding 0x8c02
- samp.pvr: vendbox at 11468114: unsupported encoding 0x8c02
- samp.pvr: vendredmetal at 11479078: unsupported encoding 0x8c02
- samp.pvr: vent01_64 at 11490042: unsupported encoding 0x8c02
- samp.pvr: vgnlowbuild3_256 at 11492730: unsupported encoding 0x8c02
- samp.pvr: vgs_whitewall_128 at 11536462: unsupported encoding 0x8c02
- samp.pvr: vgsn_scrollsgn256 at 11580194: unsupported encoding 0x8c02
- samp.pvr: wall6 at 11605694: unsupported encoding 0x8c02
- samp.pvr: Wall7-256x256 at 11616658: unsupported encoding 0x8c02
- samp.pvr: Wall8 at 11660390: unsupported encoding 0x8c02
- samp.pvr: wallgarage at 11704122: unsupported encoding 0x8c02
- samp.pvr: WallOven1 at 11715086: unsupported encoding 0x8c02
- samp.pvr: wallsocketkb at 11750404: unsupported encoding 0x8c02
- samp.pvr: wallwhite2bot at 11761354: unsupported encoding 0x8c02
- samp.pvr: wallwhite2top at 11805086: unsupported encoding 0x8c02
- samp.pvr: warlock01 at 11848818: unsupported encoding 0x8c02
- samp.pvr: WarningSign at 11856462: unsupported encoding 0x8c02
- samp.pvr: Was_scrpyd_cyl_head at 11858376: unsupported encoding 0x8c02
- samp.pvr: washapartwall1_256 at 11869340: unsupported encoding 0x8c02
- samp.pvr: watchtype1map at 11913072: unsupported encoding 0x8c02
- samp.pvr: watchtype2map at 11924036: unsupported encoding 0x8c02
- samp.pvr: watchtype3map at 11935000: unsupported encoding 0x8c02
- samp.pvr: watchtype4map at 11945964: unsupported encoding 0x8c02
- samp.pvr: watchtype5map at 11956928: unsupported encoding 0x8c02
- samp.pvr: watchtype6map at 11967892: unsupported encoding 0x8c02
- samp.pvr: watchtype7map at 11978856: unsupported encoding 0x8c02
- samp.pvr: watchtype8map at 11989820: unsupported encoding 0x8c02
- samp.pvr: watchtype9map at 12000784: unsupported encoding 0x8c02
- samp.pvr: watchtype10map at 12011748: unsupported encoding 0x8c02
- samp.pvr: watchtype11map at 12022712: unsupported encoding 0x8c02
- samp.pvr: watchtype12map at 12033676: unsupported encoding 0x8c02
- samp.pvr: watchtype13map at 12044640: unsupported encoding 0x8c02
- samp.pvr: watchtype14map at 12055164: unsupported encoding 0x8c02
- samp.pvr: watchtype15map at 12065642: unsupported encoding 0x8c02
- samp.pvr: waterclear1 at 12076606: unsupported encoding 0x8c02
- samp.pvr: waterclear256 at 12087570: unsupported encoding 0x8c02
- samp.pvr: WeddingCake1 at 12098534: unsupported encoding 0x8c02
- samp.pvr: white-512x512 at 12139814: unsupported encoding 0x8c02
- samp.pvr: whiteconc01 at 12177916: unsupported encoding 0x8c02
- samp.pvr: whitephone at 12188880: unsupported encoding 0x8c02
- samp.pvr: whitephonefront at 12191638: unsupported encoding 0x8c02
- samp.pvr: Window1Edited at 12194410: unsupported encoding 0x8c02
- samp.pvr: WitchesHat1 at 12197112: unsupported encoding 0x8c02
- samp.pvr: WMOICE at 12207936: unsupported encoding 0x8c02
- samp.pvr: WMOMIB at 12224162: unsupported encoding 0x8c02
- samp.pvr: wood1 at 12265976: unsupported encoding 0x8c02
- samp.pvr: wood020 at 12309708: unsupported encoding 0x8c02
- samp.pvr: wood051 at 12312480: unsupported encoding 0x8c02
- samp.pvr: wood-64x64 at 12323444: unsupported encoding 0x8c02
- samp.pvr: WoodenStage1 at 12326216: unsupported encoding 0x8c02
- samp.pvr: woodpanel1 at 12368452: unsupported encoding 0x8c02
- samp.pvr: WorkZoneSign at 12379416: unsupported encoding 0x8c02
- samp.pvr: wrappingpaper1 at 12389498: unsupported encoding 0x8c02
- samp.pvr: wrappingpaper4-2 at 12400462: unsupported encoding 0x8c02
- samp.pvr: wrappingpaper16 at 12411426: unsupported encoding 0x8c02
- samp.pvr: wrappingpaper20 at 12422390: unsupported encoding 0x8c02
- samp.pvr: wrappingpaper28 at 12433322: unsupported encoding 0x8c02
- samp.pvr: Wrench1 at 12444286: unsupported encoding 0x8c02
- samp.pvr: ws_alley5_256_blank at 12447030: unsupported encoding 0x8c02
- samp.pvr: ws_carpark1 at 12490762: unsupported encoding 0x8c02
- samp.pvr: ws_carpark2 at 12534494: unsupported encoding 0x8c02
- samp.pvr: ws_carpark3 at 12578226: unsupported encoding 0x8c02
- samp.pvr: ws_carparkwall1 at 12753030: unsupported encoding 0x8c02
- samp.pvr: ws_drain at 12796762: unsupported encoding 0x8c02
- samp.pvr: ws_drysand at 12807726: unsupported encoding 0x8c02
- samp.pvr: ws_fluorescent1 at 12818690: unsupported encoding 0x8c02
- samp.pvr: ws_gayflag1 at 12829654: unsupported encoding 0x8c02
- samp.pvr: ws_sandstone2 at 12840520: unsupported encoding 0x8c02
- samp.pvr: ws_stationfloor at 12884252: unsupported encoding 0x8c02
- samp.pvr: ws_trainstationwin1 at 12895188: unsupported encoding 0x8c02
- samp.pvr: ws_wetdryblendsand at 12938444: unsupported encoding 0x8c02
- samp.pvr: ws_wetdryblendsand2 at 12949408: unsupported encoding 0x8c02
- samp.pvr: ws_wetsand at 13124212: unsupported encoding 0x8c02
- samp.pvr: yello007 at 13135176: unsupported encoding 0x8c02
- samp.pvr: yellograd32 at 13146140: unsupported encoding 0x8c02
- samp.pvr: yellow at 13146864: unsupported encoding 0x8c02
- samp.pvr: YellowDirt1 at 13147648: unsupported encoding 0x8c02
- samp.pvr: yellowvertical_64HV at 13191058: unsupported encoding 0x8c02
- samp.pvr: YieldSign at 13193830: unsupported encoding 0x8c02
- samp.pvr: zap at 13195762: unsupported encoding 0x8c02
- samp.pvr: ZombotechNew at 13198534: unsupported encoding 0x8c02
- samp.pvr: ZombotechNew2 at 13242210: unsupported encoding 0x8c02
- samp.pvr: block3 at 13285228: unsupported encoding 0x8c02
- samp.pvr: cj_black_metal2 at 13328960: unsupported encoding 0x8c02
- samp.pvr: cj_lightwood2 at 13339924: unsupported encoding 0x8c02
- samp.pvr: cj_lightwood3 at 13350888: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_carpet22 at 13353660: unsupported encoding 0x8c02
- samp.pvr: dts_elevator_woodpanel2 at 13364624: unsupported encoding 0x8c02
- samp.pvr: face_afro2 at 13375588: unsupported encoding 0x8c02
- samp.pvr: la_carp32 at 13384814: unsupported encoding 0x8c02
- samp.pvr: mp_burn_ceiling2 at 13428546: unsupported encoding 0x8c02
- samp.pvr: mp_furn_floor2 at 13439478: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-32 at 13483210: unsupported encoding 0x8c02
- samp.pvr: stonewalltile1-33 at 13494174: unsupported encoding 0x8c02
- samp.pvr: afk_icon at 13537906: unsupported encoding 0x8c02
- samp.pvr: menu_mainmp at 13540650: unsupported encoding 0x8c02
- samp.pvr: KEY_ALT_0 at 13543366: unsupported encoding 0x8c02
- samp.pvr: KEY_Y_0 at 13579518: unsupported encoding 0x8c02
- samp.pvr: KEY_N_0 at 13610772: unsupported encoding 0x8c02
- samp.pvr: KEY_ALT_1 at 13642572: unsupported encoding 0x8c02
- samp.pvr: KEY_Y_1 at 13679024: unsupported encoding 0x8c02
- samp.pvr: KEY_N_1 at 13710274: unsupported encoding 0x8c02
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
- txd.360: TOC size 1784378368 != DAT 7625578
- txd.360: gunshell at 0: payload out of bounds
- txd.360: splash_up1 at 671285248: header out of bounds
- txd.360: splash_up2 has negative offset
- txd.360: boatwake1 has negative offset
- txd.360: fireball6 at 2014314496: header out of bounds
- txd.360: wjet6 at 940900352: header out of bounds
- txd.360: sphere_CJ at 1881604096: header out of bounds
- txd.360: cloudmasked has negative offset
- txd.360: pointlight at 1380122624: header out of bounds
- txd.360: smoke has negative offset
- txd.360: coronaringa at 1213005824: header out of bounds
- txd.360: gensplash at 978714624: header out of bounds
- txd.360: boatsplash at 1852243968: header out of bounds
- txd.360: bubbles at 1249509376: header out of bounds
- txd.360: wjet4 at 410976256: header out of bounds
- txd.360: carsplash_02 has negative offset
- txd.360: splash_up at 1590624256: header out of bounds
- txd.360: collisionsmoke at 349241344: header out of bounds
- txd.360: beastie has negative offset
- txd.360: wjet2 at 417071104: header out of bounds
- txd.360: wgush1 at 418250752: header out of bounds
- txd.360: gameleaf01_64 at 1828651008: header out of bounds
- txd.360: cement at 1946812672: header out of bounds
- txd.360: cardebris_05 at 638517504: header out of bounds
- txd.360: cardebris_04 at 437453056: header out of bounds
- txd.360: cardebris_03 has negative offset
- txd.360: cardebris_02 has negative offset
- txd.360: cardebris_01 has negative offset
- txd.360: glassmall has negative offset
- txd.360: waterspark_16 at 2049310976: header out of bounds
- txd.360: bullethitsmoke1 at 1815609600: header out of bounds
- txd.360: sphere has negative offset
- txd.360: smoke4 has negative offset
- txd.360: bullethitsmoke at 1550057728: header out of bounds
- txd.360: smoke5 at 913703168: header out of bounds
- txd.360: bloodpool_64 has negative offset
- txd.360: carfx1 has negative offset
- txd.360: cloud1 has negative offset
- txd.360: cloudhigh has negative offset
- txd.360: coronaheadlightline has negative offset
- txd.360: coronamoon at 1554317568: header out of bounds
- txd.360: coronareflect at 1823408384: header out of bounds
- txd.360: coronaringb at 1991573760: header out of bounds
- txd.360: coronastar has negative offset
- txd.360: finishFlag at 1893400832: header out of bounds
- txd.360: handman at 953942272: header out of bounds
- txd.360: headlight at 2028339456: header out of bounds
- txd.360: headlight1 at 921633024: header out of bounds
- txd.360: lamp_shad_64 at 452395264: header out of bounds
- txd.360: lamp_shad_64_dark at 470417920: header out of bounds
- txd.360: lockon at 505217536: header out of bounds
- txd.360: lockonFire has negative offset
- txd.360: lunar has negative offset
- txd.360: particleskid has negative offset
- txd.360: roadsignfont at 574095872: header out of bounds
- txd.360: seabd32 at 1953563136: header out of bounds
- txd.360: shad_bike at 1014235648: header out of bounds
- txd.360: shad_bike_dark at 1015284224: header out of bounds
- txd.360: shad_car at 2090140160: header out of bounds
- txd.360: shad_car_dark has negative offset
- txd.360: shad_exp at 950927872: header out of bounds
- txd.360: shad_heli has negative offset
- txd.360: shad_heli_dark has negative offset
- txd.360: shad_ped has negative offset
- txd.360: shad_ped_dark at 215482880: header out of bounds
- txd.360: shad_rcbaron at 148701696: header out of bounds
- txd.360: shad_rcbaron_dark has negative offset
- txd.360: target256 at 216465920: header out of bounds
- txd.360: txgrassbig0 at 2062680576: header out of bounds
- txd.360: txgrassbig1 has negative offset
- txd.360: waterclear256 at 1988231936: header out of bounds
- txd.360: waterwake has negative offset
- txd.360: wincrack_32 at 1995244288: header out of bounds
- txd.360: crosshair at 351404800: header out of bounds
- txd.360: mouse has negative offset
- txd.360: arrow has negative offset
- txd.360: radio_bounce at 806159360: header out of bounds
- txd.360: radio_KDST at 2116682752: header out of bounds
- txd.360: radio_kjah at 4654080: payload out of bounds
- txd.360: radio_krose has negative offset
- txd.360: radio_mastersounds at 1921713152: header out of bounds
- txd.360: radio_playback has negative offset
- txd.360: radio_RADIOX at 1892549632: header out of bounds
- txd.360: radio_RLS at 1995047936: header out of bounds
- txd.360: radio_SFUR at 2013988096: header out of bounds
- txd.360: radio_WCTR has negative offset
- txd.360: radio_csr at 37946624: header out of bounds
- txd.360: radio_TPLAYER at 744621312: header out of bounds
- txd.360: map has negative offset
- txd.360: arrow_hud has negative offset
- txd.360: fist at 942999552: header out of bounds
- txd.360: radarRingPlane at 1654327296: header out of bounds
- txd.360: radar_airYard has negative offset
- txd.360: radar_ammugun at 112199680: header out of bounds
- txd.360: radar_barbers has negative offset
- txd.360: radar_BIGSMOKE at 1925842944: header out of bounds
- txd.360: radar_boatyard at 1658128384: header out of bounds
- txd.360: radar_bulldozer has negative offset
- txd.360: radar_burgerShot has negative offset
- txd.360: radar_cash at 788400128: header out of bounds
- txd.360: radar_CATALINAPINK at 638191872: header out of bounds
- txd.360: radar_centre has negative offset
- txd.360: radar_CESARVIAPANDO at 1511917824: header out of bounds
- txd.360: radar_chicken has negative offset
- txd.360: radar_CJ at 1916209408: header out of bounds
- txd.360: radar_CRASH1 has negative offset
- txd.360: radar_dateDisco at 273352960: header out of bounds
- txd.360: radar_dateDrink at 1482164480: header out of bounds
- txd.360: radar_dateFood at 610535680: header out of bounds
- txd.360: radar_diner has negative offset
- txd.360: radar_emmetGun has negative offset
- txd.360: radar_enemyAttack has negative offset
- txd.360: radar_fire has negative offset
- txd.360: radar_Flag has negative offset
- txd.360: radar_gangB has negative offset
- txd.360: radar_gangG has negative offset
- txd.360: radar_gangN at 348915968: header out of bounds
- txd.360: radar_gangP at 1255672064: header out of bounds
- txd.360: radar_gangY has negative offset
- txd.360: radar_girlfriend has negative offset
- txd.360: radar_gym at 1056770304: header out of bounds
- txd.360: radar_hostpital has negative offset
- txd.360: radar_impound at 1309805056: header out of bounds
- txd.360: radar_light at 1344211456: header out of bounds
- txd.360: radar_LocoSyndicate at 438962688: header out of bounds
- txd.360: radar_MADDOG has negative offset
- txd.360: radar_mafiaCasino has negative offset
- txd.360: radar_MCSTRAP has negative offset
- txd.360: radar_modGarage at 1146685952: header out of bounds
- txd.360: radar_north has negative offset
- txd.360: radar_OGLOC at 946801152: header out of bounds
- txd.360: radar_pizza at 1585056256: header out of bounds
- txd.360: radar_police has negative offset
- txd.360: radar_propertyG has negative offset
- txd.360: radar_propertyR at 1218578944: header out of bounds
- txd.360: radar_qmark has negative offset
- txd.360: radar_race at 817433088: header out of bounds
- txd.360: radar_runway has negative offset
- txd.360: radar_RYDER has negative offset
- txd.360: radar_saveGame at 47712768: header out of bounds
- txd.360: radar_school at 651954688: header out of bounds
- txd.360: radar_spray at 652544512: header out of bounds
- txd.360: radar_SWEET at 384895488: header out of bounds
- txd.360: radar_tattoo at 385485312: header out of bounds
- txd.360: radar_THETRUTH has negative offset
- txd.360: radar_TORENO at 168889088: header out of bounds
- txd.360: radar_TorenoRanch at 1947798272: header out of bounds
- txd.360: radar_triads has negative offset
- txd.360: radar_triadsCasino at 1244596992: header out of bounds
- txd.360: radar_truck has negative offset
- txd.360: radar_tshirt at 1716062976: header out of bounds
- txd.360: radar_waypoint at 1616186112: header out of bounds
- txd.360: radar_WOOZIE has negative offset
- txd.360: radar_ZERO has negative offset
- txd.360: siteM16 at 1920142080: header out of bounds
- txd.360: siterocket at 2088438528: header out of bounds
- txd.360: skipicon at 75369216: header out of bounds
- txd.360: radardisc at 916785920: header out of bounds
- txd.360: down has negative offset
- txd.360: left at 2128284416: header out of bounds
- txd.360: right at 671616000: header out of bounds
- txd.360: up has negative offset
- txd.360: font1 has negative offset
- txd.360: font2 at 1353193216: header out of bounds
- txd.360: gras07Si at 1491083520: header out of bounds
- txd.360: txgrass0_0 has negative offset
- txd.360: txgrass0_1 has negative offset
- txd.360: txgrass0_2 at 338764288: header out of bounds
- txd.360: txgrass0_3 has negative offset
- txd.360: txgrass1_0 at 341582336: header out of bounds
- txd.360: txgrass1_1 has negative offset
- txd.360: txgrass1_2 has negative offset
- txd.360: txgrass1_3 at 1251746304: header out of bounds
- txd.360: carpback has negative offset
- txd.360: carplate at 414196224: header out of bounds
- txd.360: white at 1085284864: header out of bounds
- txd.360: plateback1 at 1756373504: header out of bounds
- txd.360: plateback2 has negative offset
- txd.360: plateback3 at 1488658944: header out of bounds
- txd.360: platecharset has negative offset
- txd.360: vehicledash32 at 1120739840: header out of bounds
- txd.360: vehicleenvmap128 has negative offset
- txd.360: vehiclegeneric256 at 788210176: header out of bounds
- txd.360: vehiclegrunge256 has negative offset
- txd.360: vehiclelights128 has negative offset
- txd.360: vehiclelightson128 has negative offset
- txd.360: vehiclepoldecals128 at 2085037056: header out of bounds
- txd.360: vehiclescratch64 at 1989223424: header out of bounds
- txd.360: vehicleshatter128 has negative offset
- txd.360: vehiclespecdot64 at 1510483456: header out of bounds
- txd.360: vehiclesteering128 has negative offset
- txd.360: vehicletyres128 has negative offset
- txd.360: xvehicleenv128 at 914040320: header out of bounds
- txd.360: chit at 2055284224: header out of bounds
- txd.360: circle at 1015621120: header out of bounds
- txd.360: cring has negative offset
- txd.360: cross at 1354180096: header out of bounds
- txd.360: downl has negative offset
- txd.360: downr at 1827939840: header out of bounds
- txd.360: square at 70002432: header out of bounds
- txd.360: triang at 1278289664: header out of bounds
- txd.360: upl has negative offset
- txd.360: upr at 1819158272: header out of bounds
- txd.360: blkdot at 10888960: header out of bounds
- txd.360: bum1 at 681977600: header out of bounds
- txd.360: bum2 has negative offset
- txd.360: cd10c has negative offset
- txd.360: cd10d at 1917986816: header out of bounds
- txd.360: cd10h at 1084762112: header out of bounds
- txd.360: cd10s has negative offset
- txd.360: cd11c at 1683892480: header out of bounds
- txd.360: cd11d at 47196416: header out of bounds
- txd.360: cd11h has negative offset
- txd.360: cd11s at 1086204416: header out of bounds
- txd.360: cd12c at 304950016: header out of bounds
- txd.360: cd12d has negative offset
- txd.360: cd12h has negative offset
- txd.360: cd12s at 109980672: header out of bounds
- txd.360: cd13c at 235023616: header out of bounds
- txd.360: cd13d at 108145920: header out of bounds
- txd.360: cd13h has negative offset
- txd.360: cd13s at 2052402688: header out of bounds
- txd.360: cd1c has negative offset
- txd.360: cd1d at 318123520: header out of bounds
- txd.360: cd1h has negative offset
- txd.360: cd1s at 1817390848: header out of bounds
- txd.360: cd2c at 1554001664: header out of bounds
- txd.360: cd2d at 349449984: header out of bounds
- txd.360: cd2h at 1510420480: header out of bounds
- txd.360: cd2s at 3878912: payload out of bounds
- txd.360: cd3c at 812593152: header out of bounds
- txd.360: cd3d at 1319710720: header out of bounds
- txd.360: cd3h has negative offset
- txd.360: cd3s has negative offset
- txd.360: cd4c has negative offset
- txd.360: cd4d at 1921921280: header out of bounds
- txd.360: cd4h has negative offset
- txd.360: cd4s has negative offset
- txd.360: cd5c at 842609152: header out of bounds
- txd.360: cd5d at 410661376: header out of bounds
- txd.360: cd5h at 2025337344: header out of bounds
- txd.360: cd5s at 1459106304: header out of bounds
- txd.360: cd6c at 1043936000: header out of bounds
- txd.360: cd6d at 1182806784: header out of bounds
- txd.360: cd6h has negative offset
- txd.360: cd6s has negative offset
- txd.360: cd7c has negative offset
- txd.360: cd7d at 714748928: header out of bounds
- txd.360: cd7h at 1558197248: header out of bounds
- txd.360: cd7s at 438908160: header out of bounds
- txd.360: cd8c has negative offset
- txd.360: cd8d has negative offset
- txd.360: cd8h has negative offset
- txd.360: cd8s at 308491776: header out of bounds
- txd.360: cd9c at 112539136: header out of bounds
- txd.360: cd9d has negative offset
- txd.360: cd9h has negative offset
- txd.360: cd9s at 1085486848: header out of bounds
- txd.360: cdback at 2013804544: header out of bounds
- txd.360: badchat at 1286682624: header out of bounds
- txd.360: dpad_64 has negative offset
- txd.360: dpad_lr at 1991849984: header out of bounds
- txd.360: goodcha has negative offset
- txd.360: thumbdn at 1623275520: header out of bounds
- txd.360: thumbup has negative offset
- txd.360: brboat at 1389115392: header out of bounds
- txd.360: brfly at 1444690176: header out of bounds
- txd.360: bronze has negative offset
- txd.360: goboat has negative offset
- txd.360: gold has negative offset
- txd.360: golfly has negative offset
- txd.360: naward has negative offset
- txd.360: nawtxt has negative offset
- txd.360: ribb at 1819228928: header out of bounds
- txd.360: ribbw at 1189296896: header out of bounds
- txd.360: silboat at 821574400: header out of bounds
- txd.360: silfly has negative offset
- txd.360: silver has negative offset
- txd.360: tvbase at 317340672: header out of bounds
- txd.360: tvcorn has negative offset
- txd.360: bee1 at 585385216: header out of bounds
- txd.360: bee2 at 922043648: header out of bounds
- txd.360: beea has negative offset
- txd.360: bumble at 202655232: header out of bounds
- txd.360: exitw at 2059290112: header out of bounds
- txd.360: exity at 2127840768: header out of bounds
- txd.360: flwr at 2096055808: header out of bounds
- txd.360: flwra has negative offset
- txd.360: ghost at 519652864: header out of bounds
- txd.360: hiscorew has negative offset
- txd.360: hiscorey has negative offset
- txd.360: hive at 1647003392: header out of bounds
- txd.360: hon has negative offset
- txd.360: leaf has negative offset
- txd.360: playw at 475416320: header out of bounds
- txd.360: playy has negative offset
- txd.360: sky at 344344320: header out of bounds
- txd.360: thorn has negative offset
- txd.360: timer has negative offset
- txd.360: tvl at 1591559936: header out of bounds
- txd.360: tvr at 282937344: header out of bounds
- txd.360: explm01 at 1960397056: header out of bounds
- txd.360: explm02 at 48056576: header out of bounds
- txd.360: explm03 has negative offset
- txd.360: explm04 has negative offset
- txd.360: explm05 at 283724032: header out of bounds
- txd.360: explm06 has negative offset
- txd.360: explm07 at 1559382272: header out of bounds
- txd.360: explm08 at 183978240: header out of bounds
- txd.360: explm09 has negative offset
- txd.360: explm10 has negative offset
- txd.360: explm11 at 1376078336: header out of bounds
- txd.360: explm12 has negative offset
- txd.360: force has negative offset
- txd.360: light at 1041713664: header out of bounds
- txd.360: ship has negative offset
- txd.360: ship2 has negative offset
- txd.360: ship3 at 1177635328: header out of bounds
- txd.360: shoot has negative offset
- txd.360: shpnorm at 1178028544: header out of bounds
- txd.360: shpwarp has negative offset
- txd.360: title has negative offset
- txd.360: warp has negative offset
- txd.360: bckgrnd at 1355958784: header out of bounds
- txd.360: blue has negative offset
- txd.360: bride1 at 250563072: header out of bounds
- txd.360: bride2 has negative offset
- txd.360: bride3 has negative offset
- txd.360: bride4 at 705514240: header out of bounds
- txd.360: bride5 has negative offset
- txd.360: bride6 has negative offset
- txd.360: bride7 has negative offset
- txd.360: bride8 at 1446005504: header out of bounds
- txd.360: bushes at 540625664: header out of bounds
- txd.360: fen has negative offset
- txd.360: gride1 at 75320064: header out of bounds
- txd.360: gride2 has negative offset
- txd.360: gride3 has negative offset
- txd.360: gride4 at 312167168: header out of bounds
- txd.360: gride5 has negative offset
- txd.360: gride6 at 648825600: header out of bounds
- txd.360: gride7 has negative offset
- txd.360: gride8 at 1925008128: header out of bounds
- txd.360: hrs1 at 1019628288: header out of bounds
- txd.360: hrs2 at 303123456: header out of bounds
- txd.360: hrs3 at 171133952: header out of bounds
- txd.360: hrs4 at 1616268288: header out of bounds
- txd.360: hrs5 has negative offset
- txd.360: hrs6 at 1486900224: header out of bounds
- txd.360: hrs7 at 952585216: header out of bounds
- txd.360: hrs8 has negative offset
- txd.360: pole2 at 403787008: header out of bounds
- txd.360: pride1 has negative offset
- txd.360: pride2 has negative offset
- txd.360: pride3 has negative offset
- txd.360: pride4 at 206261760: header out of bounds
- txd.360: pride5 has negative offset
- txd.360: pride6 at 542920192: header out of bounds
- txd.360: pride7 has negative offset
- txd.360: pride8 at 1819102720: header out of bounds
- txd.360: rride1 at 913722880: header out of bounds
- txd.360: rride2 at 377572864: header out of bounds
- txd.360: rride3 at 613109248: header out of bounds
- txd.360: rride4 at 1385451008: header out of bounds
- txd.360: rride5 at 10309120: header out of bounds
- txd.360: rride6 at 1722109440: header out of bounds
- txd.360: rride7 has negative offset
- txd.360: rride8 has negative offset
- txd.360: trees at 2092912128: header out of bounds
- txd.360: yride1 at 403591168: header out of bounds
- txd.360: yride2 has negative offset
- txd.360: yride3 at 102977536: header out of bounds
- txd.360: yride4 at 875319296: header out of bounds
- txd.360: yride5 has negative offset
- txd.360: yride6 at 1211977728: header out of bounds
- txd.360: yride7 has negative offset
- txd.360: yride8 has negative offset
- txd.360: backbet at 1582780416: header out of bounds
- txd.360: addcoin has negative offset
- txd.360: backcyan at 1253527808: header out of bounds
- txd.360: backred at 314200320: header out of bounds
- txd.360: deal has negative offset
- txd.360: holdmid at 1086476544: header out of bounds
- txd.360: holdoff has negative offset
- txd.360: holdon at 214782208: header out of bounds
- txd.360: race00 at 1926385920: header out of bounds
- txd.360: race01 at 1048072704: header out of bounds
- txd.360: race02 has negative offset
- txd.360: race03 has negative offset
- txd.360: race04 at 39801856: header out of bounds
- txd.360: race05 has negative offset
- txd.360: race06 at 313218304: header out of bounds
- txd.360: race07 at 1213421056: header out of bounds
- txd.360: race08 has negative offset
- txd.360: race09 at 849499904: header out of bounds
- txd.360: race10 has negative offset
- txd.360: race11 at 485251072: header out of bounds
- txd.360: race12 at 1854953728: header out of bounds
- txd.360: race13 at 1076976128: header out of bounds
- txd.360: race14 has negative offset
- txd.360: race15 at 410934016: header out of bounds
- txd.360: race16 has negative offset
- txd.360: race17 at 1926257664: header out of bounds
- txd.360: race18 has negative offset
- txd.360: race19 has negative offset
- txd.360: race20 has negative offset
- txd.360: race21 has negative offset
- txd.360: race22 at 1478057984: header out of bounds
- txd.360: race23 has negative offset
- txd.360: race24 at 1785159936: header out of bounds
- txd.360: roulbla has negative offset
- txd.360: roulgre at 1213948416: header out of bounds
- txd.360: roulred has negative offset
- txd.360: bstars has negative offset
- txd.360: cbarl at 1914725120: header out of bounds
- txd.360: cbarm at 975266560: header out of bounds
- txd.360: cbarr at 35808000: header out of bounds
- txd.360: ex1 has negative offset
- txd.360: ex2 has negative offset
- txd.360: ex3 at 908813056: header out of bounds
- txd.360: ex4 at 305160960: header out of bounds
- txd.360: fire has negative offset
- txd.360: fstar has negative offset
- txd.360: hbarl at 2055037696: header out of bounds
- txd.360: hbarm at 1115579136: header out of bounds
- txd.360: hbarr at 176120576: header out of bounds
- txd.360: hi_a has negative offset
- txd.360: hi_b at 1485660928: header out of bounds
- txd.360: hi_c has negative offset
- txd.360: kami at 1386767104: header out of bounds
- txd.360: nmef has negative offset
- txd.360: pa has negative offset
- txd.360: pm2 at 1154900736: header out of bounds
- txd.360: pm3 has negative offset
- txd.360: ps1 at 920740608: header out of bounds
- txd.360: ps2 has negative offset
- txd.360: ps3 at 686580480: header out of bounds
- txd.360: ship_ld_shtr has negative offset
- txd.360: splsh has negative offset
- txd.360: ufo has negative offset
- txd.360: un_a has negative offset
- txd.360: un_b at 279536640: header out of bounds
- txd.360: un_c at 1823761408: header out of bounds
- txd.360: bar1_o has negative offset
- txd.360: bar2_o has negative offset
- txd.360: bell at 1008297216: header out of bounds
- txd.360: cherry has negative offset
- txd.360: grapes at 642606336: header out of bounds
- txd.360: r_69 at 410412288: header out of bounds
- txd.360: backgnd at 44918016: header out of bounds
- txd.360: black has negative offset
- txd.360: dark at 106456576: header out of bounds
- txd.360: layer at 979199488: header out of bounds
- txd.360: power at 176514560: header out of bounds
- txd.360: rockshp at 1652909568: header out of bounds
- txd.360: shoot_LD_SPAC at 1787454976: header out of bounds
- txd.360: 10ls has negative offset
- txd.360: 10ls2 at 1351640576: header out of bounds
- txd.360: 10ls3 at 1083598336: header out of bounds
- txd.360: 10ls4 at 211772928: header out of bounds
- txd.360: 10ls5 at 984049152: header out of bounds
- txd.360: 10og at 648963584: header out of bounds
- txd.360: 10weed at 1756784128: header out of bounds
- txd.360: 11dice at 1891460608: header out of bounds
- txd.360: 11dice2 at 1355048448: header out of bounds
- txd.360: 11ggift at 1187735040: header out of bounds
- txd.360: 11grov2 has negative offset
- txd.360: 11grov3 has negative offset
- txd.360: 11grove at 1323132416: header out of bounds
- txd.360: 11jail at 2061723136: header out of bounds
- txd.360: 12angel at 1726703104: header out of bounds
- txd.360: 12bndit at 1794401792: header out of bounds
- txd.360: 12cross at 586966528: header out of bounds
- txd.360: 12dager at 235169536: header out of bounds
- txd.360: 12maybr at 906520320: header out of bounds
- txd.360: 12myfac has negative offset
- txd.360: 4rip has negative offset
- txd.360: 4spider has negative offset
- txd.360: 4weed has negative offset
- txd.360: 5cross at 203974400: header out of bounds
- txd.360: 5cross2 at 405694208: header out of bounds
- txd.360: 5cross3 at 1110861568: header out of bounds
- txd.360: 5gun at 1212049152: header out of bounds
- txd.360: 6africa at 1413703424: header out of bounds
- txd.360: 6aztec at 1682597632: header out of bounds
- txd.360: 6clown has negative offset
- txd.360: 6crown at 207185664: header out of bounds
- txd.360: 7cross at 140601088: header out of bounds
- txd.360: 7cross2 at 1885693696: header out of bounds
- txd.360: 7cross3 at 40593152: header out of bounds
- txd.360: 7mary at 544237312: header out of bounds
- txd.360: 8gun at 1215719168: header out of bounds
- txd.360: 8poker has negative offset
- txd.360: 8sa at 578774784: header out of bounds
- txd.360: 8sa2 has negative offset
- txd.360: 8sa3 at 1787520768: header out of bounds
- txd.360: 8santos has negative offset
- txd.360: 8westsd at 244672256: header out of bounds
- txd.360: 9bullt at 10053376: header out of bounds
- txd.360: 9crown at 245196544: header out of bounds
- txd.360: 9gun at 1789159168: header out of bounds
- txd.360: 9gun2 has negative offset
- txd.360: 9homby at 1890543360: header out of bounds
- txd.360: 9rasta has negative offset
- txd.360: splash1 at 1253730048: header out of bounds
- txd.360: splash2 at 442263552: header out of bounds
- txd.360: healthlc at 1588619520: header out of bounds
- txd.360: dualitylc has negative offset
- txd.360: thrust has negative offset
- txd.360: Taptap_note at 919562496: header out of bounds
- txd.360: Taptap_button at 1526360320: header out of bounds
- txd.360: Taptap_bar has negative offset
- txd.360: airlogo has negative offset
- txd.360: butna has negative offset
- txd.360: butnao has negative offset
- txd.360: butnb at 1052666368: header out of bounds
- txd.360: butnbo has negative offset
- txd.360: butnc has negative offset
- txd.360: ball has negative offset
- txd.360: nib at 607087360: header out of bounds
- txd.360: bronze_bike at 1714645760: header out of bounds
- txd.360: silver_bike has negative offset
- txd.360: gold_bike at 886598400: header out of bounds
- txd.360: dance_bg at 1244294144: header out of bounds
- txd.360: pokerbg has negative offset
- txd.360: racingscreenbg has negative offset
- txd.360: racingheader has negative offset
- txd.360: riderdot at 645492480: header out of bounds
- txd.360: goldrim has negative offset
- txd.360: greenbg has negative offset
- txd.360: racetop has negative offset
- txd.360: racebottom at 309161984: header out of bounds
- txd.360: cabcorn has negative offset
- txd.360: accelerate at 1791586816: header out of bounds
- txd.360: rightB at 5796608: payload out of bounds
- txd.360: upy has negative offset
- txd.360: downa at 280916736: header out of bounds
- txd.360: leftx has negative offset
- txd.360: rightb has negative offset
- txd.360.tmb: bad record size at 0
- txd.360.tmb: record count 0 != 303

## Global warnings
- samp.unc: menu_mainmp TXT width 64 != DAT 256
- samp.unc: menu_mainmp TXT height 64 != DAT 256
- Texture index spelling is radar_hostpital, not radar_hospital

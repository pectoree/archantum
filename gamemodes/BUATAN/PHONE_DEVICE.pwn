// Archantum Phone device shell based on the supplied tdphone.txt layout.
new Text:PhoneMeiza[183];
new bool:PhoneDeviceReady;
new bool:PhoneDeviceVisible[MAX_PLAYERS],bool:PhoneDevicePlayerCreated[MAX_PLAYERS],bool:PhoneDeviceAttached[MAX_PLAYERS];
new PlayerText:PhoneDeviceAppIcon[MAX_PLAYERS][20];
new PlayerText:PhoneDeviceAppLabel[MAX_PLAYERS][20];
new PhoneDevicePowerLastTick[MAX_PLAYERS];
new PhoneDevicePowerTapCount[MAX_PLAYERS];

stock PhoneDevice_Init()
{
    if(PhoneDeviceReady) return 1;
    PhoneMeiza[0] = TextDrawCreate(485.000, 360.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[0], 48.000, 59.000);
    TextDrawAlignment(PhoneMeiza[0], 1);
    TextDrawColor(PhoneMeiza[0], 1600086015);
    TextDrawSetShadow(PhoneMeiza[0], 0);
    TextDrawSetOutline(PhoneMeiza[0], 0);
    TextDrawBackgroundColor(PhoneMeiza[0], 255);
    TextDrawFont(PhoneMeiza[0], 4);
    TextDrawSetProportional(PhoneMeiza[0], 1);

    PhoneMeiza[1] = TextDrawCreate(569.000, 360.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[1], 48.000, 59.000);
    TextDrawAlignment(PhoneMeiza[1], 1);
    TextDrawColor(PhoneMeiza[1], 1600086015);
    TextDrawSetShadow(PhoneMeiza[1], 0);
    TextDrawSetOutline(PhoneMeiza[1], 0);
    TextDrawBackgroundColor(PhoneMeiza[1], 255);
    TextDrawFont(PhoneMeiza[1], 4);
    TextDrawSetProportional(PhoneMeiza[1], 1);

    PhoneMeiza[2] = TextDrawCreate(508.000, 122.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[2], 86.000, 287.000);
    TextDrawAlignment(PhoneMeiza[2], 1);
    TextDrawColor(PhoneMeiza[2], 1600086015);
    TextDrawSetShadow(PhoneMeiza[2], 0);
    TextDrawSetOutline(PhoneMeiza[2], 0);
    TextDrawBackgroundColor(PhoneMeiza[2], 255);
    TextDrawFont(PhoneMeiza[2], 4);
    TextDrawSetProportional(PhoneMeiza[2], 1);

    PhoneMeiza[3] = TextDrawCreate(492.500, 140.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[3], 116.500, 251.000);
    TextDrawAlignment(PhoneMeiza[3], 1);
    TextDrawColor(PhoneMeiza[3], 1600086015);
    TextDrawSetShadow(PhoneMeiza[3], 0);
    TextDrawSetOutline(PhoneMeiza[3], 0);
    TextDrawBackgroundColor(PhoneMeiza[3], 255);
    TextDrawFont(PhoneMeiza[3], 4);
    TextDrawSetProportional(PhoneMeiza[3], 1);

    PhoneMeiza[4] = TextDrawCreate(485.000, 112.597, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[4], 48.000, 59.000);
    TextDrawAlignment(PhoneMeiza[4], 1);
    TextDrawColor(PhoneMeiza[4], 1600086015);
    TextDrawSetShadow(PhoneMeiza[4], 0);
    TextDrawSetOutline(PhoneMeiza[4], 0);
    TextDrawBackgroundColor(PhoneMeiza[4], 255);
    TextDrawFont(PhoneMeiza[4], 4);
    TextDrawSetProportional(PhoneMeiza[4], 1);

    PhoneMeiza[5] = TextDrawCreate(486.500, 115.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[5], 47.000, 54.000);
    TextDrawAlignment(PhoneMeiza[5], 1);
    TextDrawColor(PhoneMeiza[5], 255);
    TextDrawSetShadow(PhoneMeiza[5], 0);
    TextDrawSetOutline(PhoneMeiza[5], 0);
    TextDrawBackgroundColor(PhoneMeiza[5], 255);
    TextDrawFont(PhoneMeiza[5], 4);
    TextDrawSetProportional(PhoneMeiza[5], 1);

    PhoneMeiza[6] = TextDrawCreate(569.000, 112.597, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[6], 48.000, 59.000);
    TextDrawAlignment(PhoneMeiza[6], 1);
    TextDrawColor(PhoneMeiza[6], 1600086015);
    TextDrawSetShadow(PhoneMeiza[6], 0);
    TextDrawSetOutline(PhoneMeiza[6], 0);
    TextDrawBackgroundColor(PhoneMeiza[6], 255);
    TextDrawFont(PhoneMeiza[6], 4);
    TextDrawSetProportional(PhoneMeiza[6], 1);

    PhoneMeiza[7] = TextDrawCreate(509.000, 124.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[7], 82.000, 283.000);
    TextDrawAlignment(PhoneMeiza[7], 1);
    TextDrawColor(PhoneMeiza[7], 255);
    TextDrawSetShadow(PhoneMeiza[7], 0);
    TextDrawSetOutline(PhoneMeiza[7], 0);
    TextDrawBackgroundColor(PhoneMeiza[7], 255);
    TextDrawFont(PhoneMeiza[7], 4);
    TextDrawSetProportional(PhoneMeiza[7], 1);

    PhoneMeiza[8] = TextDrawCreate(494.000, 143.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[8], 113.500, 248.000);
    TextDrawAlignment(PhoneMeiza[8], 1);
    TextDrawColor(PhoneMeiza[8], 255);
    TextDrawSetShadow(PhoneMeiza[8], 0);
    TextDrawSetOutline(PhoneMeiza[8], 0);
    TextDrawBackgroundColor(PhoneMeiza[8], 255);
    TextDrawFont(PhoneMeiza[8], 4);
    TextDrawSetProportional(PhoneMeiza[8], 1);

    PhoneMeiza[9] = TextDrawCreate(568.299, 115.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[9], 47.000, 54.000);
    TextDrawAlignment(PhoneMeiza[9], 1);
    TextDrawColor(PhoneMeiza[9], 255);
    TextDrawSetShadow(PhoneMeiza[9], 0);
    TextDrawSetOutline(PhoneMeiza[9], 0);
    TextDrawBackgroundColor(PhoneMeiza[9], 255);
    TextDrawFont(PhoneMeiza[9], 4);
    TextDrawSetProportional(PhoneMeiza[9], 1);

    PhoneMeiza[10] = TextDrawCreate(486.500, 362.299, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[10], 47.000, 54.000);
    TextDrawAlignment(PhoneMeiza[10], 1);
    TextDrawColor(PhoneMeiza[10], 255);
    TextDrawSetShadow(PhoneMeiza[10], 0);
    TextDrawSetOutline(PhoneMeiza[10], 0);
    TextDrawBackgroundColor(PhoneMeiza[10], 255);
    TextDrawFont(PhoneMeiza[10], 4);
    TextDrawSetProportional(PhoneMeiza[10], 1);

    PhoneMeiza[11] = TextDrawCreate(568.299, 362.299, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[11], 47.000, 54.000);
    TextDrawAlignment(PhoneMeiza[11], 1);
    TextDrawColor(PhoneMeiza[11], 255);
    TextDrawSetShadow(PhoneMeiza[11], 0);
    TextDrawSetOutline(PhoneMeiza[11], 0);
    TextDrawBackgroundColor(PhoneMeiza[11], 255);
    TextDrawFont(PhoneMeiza[11], 4);
    TextDrawSetProportional(PhoneMeiza[11], 1);

    PhoneMeiza[12] = TextDrawCreate(490.500, 120.500, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[12], 41.000, 46.000);
    TextDrawAlignment(PhoneMeiza[12], 1);
    TextDrawColor(PhoneMeiza[12], 471539967);
    TextDrawSetShadow(PhoneMeiza[12], 0);
    TextDrawSetOutline(PhoneMeiza[12], 0);
    TextDrawBackgroundColor(PhoneMeiza[12], 255);
    TextDrawFont(PhoneMeiza[12], 4);
    TextDrawSetProportional(PhoneMeiza[12], 1);

    PhoneMeiza[13] = TextDrawCreate(497.299, 145.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[13], 107.000, 240.000);
    TextDrawAlignment(PhoneMeiza[13], 1);
    TextDrawColor(PhoneMeiza[13], 471539967);
    TextDrawSetShadow(PhoneMeiza[13], 0);
    TextDrawSetOutline(PhoneMeiza[13], 0);
    TextDrawBackgroundColor(PhoneMeiza[13], 255);
    TextDrawFont(PhoneMeiza[13], 4);
    TextDrawSetProportional(PhoneMeiza[13], 1);

    PhoneMeiza[14] = TextDrawCreate(510.299, 128.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[14], 82.000, 275.000);
    TextDrawAlignment(PhoneMeiza[14], 1);
    TextDrawColor(PhoneMeiza[14], 471539967);
    TextDrawSetShadow(PhoneMeiza[14], 0);
    TextDrawSetOutline(PhoneMeiza[14], 0);
    TextDrawBackgroundColor(PhoneMeiza[14], 255);
    TextDrawFont(PhoneMeiza[14], 4);
    TextDrawSetProportional(PhoneMeiza[14], 1);

    PhoneMeiza[15] = TextDrawCreate(570.000, 120.500, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[15], 41.000, 46.000);
    TextDrawAlignment(PhoneMeiza[15], 1);
    TextDrawColor(PhoneMeiza[15], 471539967);
    TextDrawSetShadow(PhoneMeiza[15], 0);
    TextDrawSetOutline(PhoneMeiza[15], 0);
    TextDrawBackgroundColor(PhoneMeiza[15], 255);
    TextDrawFont(PhoneMeiza[15], 4);
    TextDrawSetProportional(PhoneMeiza[15], 1);

    PhoneMeiza[16] = TextDrawCreate(490.500, 364.500, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[16], 41.000, 46.000);
    TextDrawAlignment(PhoneMeiza[16], 1);
    TextDrawColor(PhoneMeiza[16], 471539967);
    TextDrawSetShadow(PhoneMeiza[16], 0);
    TextDrawSetOutline(PhoneMeiza[16], 0);
    TextDrawBackgroundColor(PhoneMeiza[16], 255);
    TextDrawFont(PhoneMeiza[16], 4);
    TextDrawSetProportional(PhoneMeiza[16], 1);

    PhoneMeiza[17] = TextDrawCreate(570.000, 364.500, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[17], 41.000, 46.000);
    TextDrawAlignment(PhoneMeiza[17], 1);
    TextDrawColor(PhoneMeiza[17], 471539967);
    TextDrawSetShadow(PhoneMeiza[17], 0);
    TextDrawSetOutline(PhoneMeiza[17], 0);
    TextDrawBackgroundColor(PhoneMeiza[17], 255);
    TextDrawFont(PhoneMeiza[17], 4);
    TextDrawSetProportional(PhoneMeiza[17], 1);

    PhoneMeiza[18] = TextDrawCreate(529.000, 129.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[18], 13.000, 15.800);
    TextDrawAlignment(PhoneMeiza[18], 1);
    TextDrawColor(PhoneMeiza[18], 255);
    TextDrawSetShadow(PhoneMeiza[18], 0);
    TextDrawSetOutline(PhoneMeiza[18], 0);
    TextDrawBackgroundColor(PhoneMeiza[18], 255);
    TextDrawFont(PhoneMeiza[18], 4);
    TextDrawSetProportional(PhoneMeiza[18], 1);

    PhoneMeiza[19] = TextDrawCreate(562.000, 129.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[19], 13.000, 15.800);
    TextDrawAlignment(PhoneMeiza[19], 1);
    TextDrawColor(PhoneMeiza[19], 255);
    TextDrawSetShadow(PhoneMeiza[19], 0);
    TextDrawSetOutline(PhoneMeiza[19], 0);
    TextDrawBackgroundColor(PhoneMeiza[19], 255);
    TextDrawFont(PhoneMeiza[19], 4);
    TextDrawSetProportional(PhoneMeiza[19], 1);

    PhoneMeiza[20] = TextDrawCreate(536.000, 131.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[20], 32.000, 10.800);
    TextDrawAlignment(PhoneMeiza[20], 1);
    TextDrawColor(PhoneMeiza[20], 255);
    TextDrawSetShadow(PhoneMeiza[20], 0);
    TextDrawSetOutline(PhoneMeiza[20], 0);
    TextDrawBackgroundColor(PhoneMeiza[20], 255);
    TextDrawFont(PhoneMeiza[20], 4);
    TextDrawSetProportional(PhoneMeiza[20], 1);

    PhoneMeiza[21] = TextDrawCreate(566.000, 134.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[21], 4.000, 4.800);
    TextDrawAlignment(PhoneMeiza[21], 1);
    TextDrawColor(PhoneMeiza[21], 421075295);
    TextDrawSetShadow(PhoneMeiza[21], 0);
    TextDrawSetOutline(PhoneMeiza[21], 0);
    TextDrawBackgroundColor(PhoneMeiza[21], 255);
    TextDrawFont(PhoneMeiza[21], 4);
    TextDrawSetProportional(PhoneMeiza[21], 1);

    PhoneMeiza[22] = TextDrawCreate(567.000, 135.500, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[22], 2.000, 2.500);
    TextDrawAlignment(PhoneMeiza[22], 1);
    TextDrawColor(PhoneMeiza[22], 32842);
    TextDrawSetShadow(PhoneMeiza[22], 0);
    TextDrawSetOutline(PhoneMeiza[22], 0);
    TextDrawBackgroundColor(PhoneMeiza[22], 255);
    TextDrawFont(PhoneMeiza[22], 4);
    TextDrawSetProportional(PhoneMeiza[22], 1);

    PhoneMeiza[23] = TextDrawCreate(608.000, 206.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[23], 2.000, 39.000);
    TextDrawAlignment(PhoneMeiza[23], 1);
    TextDrawColor(PhoneMeiza[23], 1179010815);
    TextDrawSetShadow(PhoneMeiza[23], 0);
    TextDrawSetOutline(PhoneMeiza[23], 0);
    TextDrawBackgroundColor(PhoneMeiza[23], 255);
    TextDrawFont(PhoneMeiza[23], 4);
    TextDrawSetProportional(PhoneMeiza[23], 1);

    PhoneMeiza[24] = TextDrawCreate(491.500, 185.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[24], 2.000, 14.000);
    TextDrawAlignment(PhoneMeiza[24], 1);
    TextDrawColor(PhoneMeiza[24], 1179010815);
    TextDrawSetShadow(PhoneMeiza[24], 0);
    TextDrawSetOutline(PhoneMeiza[24], 0);
    TextDrawBackgroundColor(PhoneMeiza[24], 255);
    TextDrawFont(PhoneMeiza[24], 4);
    TextDrawSetProportional(PhoneMeiza[24], 1);

    PhoneMeiza[25] = TextDrawCreate(491.500, 208.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[25], 2.000, 22.000);
    TextDrawAlignment(PhoneMeiza[25], 1);
    TextDrawColor(PhoneMeiza[25], 1179010815);
    TextDrawSetShadow(PhoneMeiza[25], 0);
    TextDrawSetOutline(PhoneMeiza[25], 0);
    TextDrawBackgroundColor(PhoneMeiza[25], 255);
    TextDrawFont(PhoneMeiza[25], 4);
    TextDrawSetProportional(PhoneMeiza[25], 1);

    PhoneMeiza[26] = TextDrawCreate(491.500, 236.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[26], 2.000, 22.000);
    TextDrawAlignment(PhoneMeiza[26], 1);
    TextDrawColor(PhoneMeiza[26], 1179010815);
    TextDrawSetShadow(PhoneMeiza[26], 0);
    TextDrawSetOutline(PhoneMeiza[26], 0);
    TextDrawBackgroundColor(PhoneMeiza[26], 255);
    TextDrawFont(PhoneMeiza[26], 4);
    TextDrawSetProportional(PhoneMeiza[26], 1);

    PhoneMeiza[27] = TextDrawCreate(497.000, 357.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[27], 28.000, 33.500);
    TextDrawAlignment(PhoneMeiza[27], 1);
    TextDrawColor(PhoneMeiza[27], -1734894081);
    TextDrawSetShadow(PhoneMeiza[27], 0);
    TextDrawSetOutline(PhoneMeiza[27], 0);
    TextDrawBackgroundColor(PhoneMeiza[27], 255);
    TextDrawFont(PhoneMeiza[27], 4);
    TextDrawSetProportional(PhoneMeiza[27], 1);

    PhoneMeiza[28] = TextDrawCreate(497.000, 367.200, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[28], 28.000, 33.500);
    TextDrawAlignment(PhoneMeiza[28], 1);
    TextDrawColor(PhoneMeiza[28], -1734894081);
    TextDrawSetShadow(PhoneMeiza[28], 0);
    TextDrawSetOutline(PhoneMeiza[28], 0);
    TextDrawBackgroundColor(PhoneMeiza[28], 255);
    TextDrawFont(PhoneMeiza[28], 4);
    TextDrawSetProportional(PhoneMeiza[28], 1);

    PhoneMeiza[29] = TextDrawCreate(501.500, 373.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[29], 99.000, 10.500);
    TextDrawAlignment(PhoneMeiza[29], 1);
    TextDrawColor(PhoneMeiza[29], -1734894081);
    TextDrawSetShadow(PhoneMeiza[29], 0);
    TextDrawSetOutline(PhoneMeiza[29], 0);
    TextDrawBackgroundColor(PhoneMeiza[29], 255);
    TextDrawFont(PhoneMeiza[29], 4);
    TextDrawSetProportional(PhoneMeiza[29], 1);

    PhoneMeiza[30] = TextDrawCreate(577.000, 357.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[30], 28.000, 33.500);
    TextDrawAlignment(PhoneMeiza[30], 1);
    TextDrawColor(PhoneMeiza[30], -1734894081);
    TextDrawSetShadow(PhoneMeiza[30], 0);
    TextDrawSetOutline(PhoneMeiza[30], 0);
    TextDrawBackgroundColor(PhoneMeiza[30], 255);
    TextDrawFont(PhoneMeiza[30], 4);
    TextDrawSetProportional(PhoneMeiza[30], 1);

    PhoneMeiza[31] = TextDrawCreate(577.000, 367.200, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[31], 28.000, 33.500);
    TextDrawAlignment(PhoneMeiza[31], 1);
    TextDrawColor(PhoneMeiza[31], -1734894081);
    TextDrawSetShadow(PhoneMeiza[31], 0);
    TextDrawSetOutline(PhoneMeiza[31], 0);
    TextDrawBackgroundColor(PhoneMeiza[31], 255);
    TextDrawFont(PhoneMeiza[31], 4);
    TextDrawSetProportional(PhoneMeiza[31], 1);

    PhoneMeiza[32] = TextDrawCreate(511.500, 362.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[32], 80.000, 32.500);
    TextDrawAlignment(PhoneMeiza[32], 1);
    TextDrawColor(PhoneMeiza[32], -1734894081);
    TextDrawSetShadow(PhoneMeiza[32], 0);
    TextDrawSetOutline(PhoneMeiza[32], 0);
    TextDrawBackgroundColor(PhoneMeiza[32], 255);
    TextDrawFont(PhoneMeiza[32], 4);
    TextDrawSetProportional(PhoneMeiza[32], 1);

    PhoneMeiza[33] = TextDrawCreate(505.500, 366.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[33], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[33], 1);
    TextDrawColor(PhoneMeiza[33], 30671103);
    TextDrawSetShadow(PhoneMeiza[33], 0);
    TextDrawSetOutline(PhoneMeiza[33], 0);
    TextDrawBackgroundColor(PhoneMeiza[33], 255);
    TextDrawFont(PhoneMeiza[33], 4);
    TextDrawSetProportional(PhoneMeiza[33], 1);

    PhoneMeiza[34] = TextDrawCreate(518.499, 366.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[34], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[34], 1);
    TextDrawColor(PhoneMeiza[34], 30671103);
    TextDrawSetShadow(PhoneMeiza[34], 0);
    TextDrawSetOutline(PhoneMeiza[34], 0);
    TextDrawBackgroundColor(PhoneMeiza[34], 255);
    TextDrawFont(PhoneMeiza[34], 4);
    TextDrawSetProportional(PhoneMeiza[34], 1);

    PhoneMeiza[35] = TextDrawCreate(505.500, 380.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[35], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[35], 1);
    TextDrawColor(PhoneMeiza[35], 30671103);
    TextDrawSetShadow(PhoneMeiza[35], 0);
    TextDrawSetOutline(PhoneMeiza[35], 0);
    TextDrawBackgroundColor(PhoneMeiza[35], 255);
    TextDrawFont(PhoneMeiza[35], 4);
    TextDrawSetProportional(PhoneMeiza[35], 1);

    PhoneMeiza[36] = TextDrawCreate(518.499, 380.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[36], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[36], 1);
    TextDrawColor(PhoneMeiza[36], 30671103);
    TextDrawSetShadow(PhoneMeiza[36], 0);
    TextDrawSetOutline(PhoneMeiza[36], 0);
    TextDrawBackgroundColor(PhoneMeiza[36], 255);
    TextDrawFont(PhoneMeiza[36], 4);
    TextDrawSetProportional(PhoneMeiza[36], 1);

    PhoneMeiza[37] = TextDrawCreate(510.500, 368.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[37], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[37], 1);
    TextDrawColor(PhoneMeiza[37], 30671103);
    TextDrawSetShadow(PhoneMeiza[37], 0);
    TextDrawSetOutline(PhoneMeiza[37], 0);
    TextDrawBackgroundColor(PhoneMeiza[37], 255);
    TextDrawFont(PhoneMeiza[37], 4);
    TextDrawSetProportional(PhoneMeiza[37], 1);

    PhoneMeiza[38] = TextDrawCreate(507.000, 370.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[38], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[38], 1);
    TextDrawColor(PhoneMeiza[38], 30671103);
    TextDrawSetShadow(PhoneMeiza[38], 0);
    TextDrawSetOutline(PhoneMeiza[38], 0);
    TextDrawBackgroundColor(PhoneMeiza[38], 255);
    TextDrawFont(PhoneMeiza[38], 4);
    TextDrawSetProportional(PhoneMeiza[38], 1);

    PhoneMeiza[39] = TextDrawCreate(528.500, 366.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[39], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[39], 1);
    TextDrawColor(PhoneMeiza[39], -1448498689);
    TextDrawSetShadow(PhoneMeiza[39], 0);
    TextDrawSetOutline(PhoneMeiza[39], 0);
    TextDrawBackgroundColor(PhoneMeiza[39], 255);
    TextDrawFont(PhoneMeiza[39], 4);
    TextDrawSetProportional(PhoneMeiza[39], 1);

    PhoneMeiza[40] = TextDrawCreate(541.499, 366.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[40], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[40], 1);
    TextDrawColor(PhoneMeiza[40], -2139062017);
    TextDrawSetShadow(PhoneMeiza[40], 0);
    TextDrawSetOutline(PhoneMeiza[40], 0);
    TextDrawBackgroundColor(PhoneMeiza[40], 255);
    TextDrawFont(PhoneMeiza[40], 4);
    TextDrawSetProportional(PhoneMeiza[40], 1);
    
    PhoneMeiza[41] = TextDrawCreate(528.500, 380.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[41], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[41], 1);
    TextDrawColor(PhoneMeiza[41], -1448498689);
    TextDrawSetShadow(PhoneMeiza[41], 0);
    TextDrawSetOutline(PhoneMeiza[41], 0);
    TextDrawBackgroundColor(PhoneMeiza[41], 255);
    TextDrawFont(PhoneMeiza[41], 4);
    TextDrawSetProportional(PhoneMeiza[41], 1);

    PhoneMeiza[42] = TextDrawCreate(541.499, 380.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[42], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[42], 1);
    TextDrawColor(PhoneMeiza[42], 579543807);
    TextDrawSetShadow(PhoneMeiza[42], 0);
    TextDrawSetOutline(PhoneMeiza[42], 0);
    TextDrawBackgroundColor(PhoneMeiza[42], 255);
    TextDrawFont(PhoneMeiza[42], 4);
    TextDrawSetProportional(PhoneMeiza[42], 1);

    PhoneMeiza[43] = TextDrawCreate(533.500, 368.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[43], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[43], 1);
    TextDrawColor(PhoneMeiza[43], -1448498689);
    TextDrawSetShadow(PhoneMeiza[43], 0);
    TextDrawSetOutline(PhoneMeiza[43], 0);
    TextDrawBackgroundColor(PhoneMeiza[43], 255);
    TextDrawFont(PhoneMeiza[43], 4);
    TextDrawSetProportional(PhoneMeiza[43], 1);

    PhoneMeiza[44] = TextDrawCreate(530.000, 370.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[44], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[44], 1);
    TextDrawColor(PhoneMeiza[44], -1448498689);
    TextDrawSetShadow(PhoneMeiza[44], 0);
    TextDrawSetOutline(PhoneMeiza[44], 0);
    TextDrawBackgroundColor(PhoneMeiza[44], 255);
    TextDrawFont(PhoneMeiza[44], 4);
    TextDrawSetProportional(PhoneMeiza[44], 1);

    PhoneMeiza[45] = TextDrawCreate(551.398, 366.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[45], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[45], 1);
    TextDrawColor(PhoneMeiza[45], 30671103);
    TextDrawSetShadow(PhoneMeiza[45], 0);
    TextDrawSetOutline(PhoneMeiza[45], 0);
    TextDrawBackgroundColor(PhoneMeiza[45], 255);
    TextDrawFont(PhoneMeiza[45], 4);
    TextDrawSetProportional(PhoneMeiza[45], 1);

    PhoneMeiza[46] = TextDrawCreate(564.398, 366.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[46], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[46], 1);
    TextDrawColor(PhoneMeiza[46], 30671103);
    TextDrawSetShadow(PhoneMeiza[46], 0);
    TextDrawSetOutline(PhoneMeiza[46], 0);
    TextDrawBackgroundColor(PhoneMeiza[46], 255);
    TextDrawFont(PhoneMeiza[46], 4);
    TextDrawSetProportional(PhoneMeiza[46], 1);

    PhoneMeiza[47] = TextDrawCreate(551.398, 380.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[47], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[47], 1);
    TextDrawColor(PhoneMeiza[47], 30671103);
    TextDrawSetShadow(PhoneMeiza[47], 0);
    TextDrawSetOutline(PhoneMeiza[47], 0);
    TextDrawBackgroundColor(PhoneMeiza[47], 255);
    TextDrawFont(PhoneMeiza[47], 4);
    TextDrawSetProportional(PhoneMeiza[47], 1);

    PhoneMeiza[48] = TextDrawCreate(564.398, 380.079, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[48], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[48], 1);
    TextDrawColor(PhoneMeiza[48], 30671103);
    TextDrawSetShadow(PhoneMeiza[48], 0);
    TextDrawSetOutline(PhoneMeiza[48], 0);
    TextDrawBackgroundColor(PhoneMeiza[48], 255);
    TextDrawFont(PhoneMeiza[48], 4);
    TextDrawSetProportional(PhoneMeiza[48], 1);

    PhoneMeiza[49] = TextDrawCreate(556.398, 368.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[49], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[49], 1);
    TextDrawColor(PhoneMeiza[49], 30671103);
    TextDrawSetShadow(PhoneMeiza[49], 0);
    TextDrawSetOutline(PhoneMeiza[49], 0);
    TextDrawBackgroundColor(PhoneMeiza[49], 255);
    TextDrawFont(PhoneMeiza[49], 4);
    TextDrawSetProportional(PhoneMeiza[49], 1);

    PhoneMeiza[50] = TextDrawCreate(505.500, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[50], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[50], 1);
    TextDrawColor(PhoneMeiza[50], 512819199);
    TextDrawSetShadow(PhoneMeiza[50], 0);
    TextDrawSetOutline(PhoneMeiza[50], 0);
    TextDrawBackgroundColor(PhoneMeiza[50], 255);
    TextDrawFont(PhoneMeiza[50], 4);
    TextDrawSetProportional(PhoneMeiza[50], 1);

    PhoneMeiza[51] = TextDrawCreate(518.499, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[51], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[51], 1);
    TextDrawColor(PhoneMeiza[51], 512819199);
    TextDrawSetShadow(PhoneMeiza[51], 0);
    TextDrawSetOutline(PhoneMeiza[51], 0);
    TextDrawBackgroundColor(PhoneMeiza[51], 255);
    TextDrawFont(PhoneMeiza[51], 4);
    TextDrawSetProportional(PhoneMeiza[51], 1);

    PhoneMeiza[52] = TextDrawCreate(505.500, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[52], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[52], 1);
    TextDrawColor(PhoneMeiza[52], 512819199);
    TextDrawSetShadow(PhoneMeiza[52], 0);
    TextDrawSetOutline(PhoneMeiza[52], 0);
    TextDrawBackgroundColor(PhoneMeiza[52], 255);
    TextDrawFont(PhoneMeiza[52], 4);
    TextDrawSetProportional(PhoneMeiza[52], 1);

    PhoneMeiza[53] = TextDrawCreate(518.499, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[53], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[53], 1);
    TextDrawColor(PhoneMeiza[53], 512819199);
    TextDrawSetShadow(PhoneMeiza[53], 0);
    TextDrawSetOutline(PhoneMeiza[53], 0);
    TextDrawBackgroundColor(PhoneMeiza[53], 255);
    TextDrawFont(PhoneMeiza[53], 4);
    TextDrawSetProportional(PhoneMeiza[53], 1);

    PhoneMeiza[54] = TextDrawCreate(510.500, 162.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[54], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[54], 1);
    TextDrawColor(PhoneMeiza[54], 512819199);
    TextDrawSetShadow(PhoneMeiza[54], 0);
    TextDrawSetOutline(PhoneMeiza[54], 0);
    TextDrawBackgroundColor(PhoneMeiza[54], 255);
    TextDrawFont(PhoneMeiza[54], 4);
    TextDrawSetProportional(PhoneMeiza[54], 1);

    PhoneMeiza[55] = TextDrawCreate(507.000, 164.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[55], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[55], 1);
    TextDrawColor(PhoneMeiza[55], 512819199);
    TextDrawSetShadow(PhoneMeiza[55], 0);
    TextDrawSetOutline(PhoneMeiza[55], 0);
    TextDrawBackgroundColor(PhoneMeiza[55], 255);
    TextDrawFont(PhoneMeiza[55], 4);
    TextDrawSetProportional(PhoneMeiza[55], 1);

    PhoneMeiza[56] = TextDrawCreate(528.500, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[56], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[56], 1);
    TextDrawColor(PhoneMeiza[56], -2686721);
    TextDrawSetShadow(PhoneMeiza[56], 0);
    TextDrawSetOutline(PhoneMeiza[56], 0);
    TextDrawBackgroundColor(PhoneMeiza[56], 255);
    TextDrawFont(PhoneMeiza[56], 4);
    TextDrawSetProportional(PhoneMeiza[56], 1);

    PhoneMeiza[57] = TextDrawCreate(541.499, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[57], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[57], 1);
    TextDrawColor(PhoneMeiza[57], -2686721);
    TextDrawSetShadow(PhoneMeiza[57], 0);
    TextDrawSetOutline(PhoneMeiza[57], 0);
    TextDrawBackgroundColor(PhoneMeiza[57], 255);
    TextDrawFont(PhoneMeiza[57], 4);
    TextDrawSetProportional(PhoneMeiza[57], 1);

    PhoneMeiza[58] = TextDrawCreate(528.500, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[58], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[58], 1);
    TextDrawColor(PhoneMeiza[58], -2686721);
    TextDrawSetShadow(PhoneMeiza[58], 0);
    TextDrawSetOutline(PhoneMeiza[58], 0);
    TextDrawBackgroundColor(PhoneMeiza[58], 255);
    TextDrawFont(PhoneMeiza[58], 4);
    TextDrawSetProportional(PhoneMeiza[58], 1);

    PhoneMeiza[59] = TextDrawCreate(541.499, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[59], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[59], 1);
    TextDrawColor(PhoneMeiza[59], -2686721);
    TextDrawSetShadow(PhoneMeiza[59], 0);
    TextDrawSetOutline(PhoneMeiza[59], 0);
    TextDrawBackgroundColor(PhoneMeiza[59], 255);
    TextDrawFont(PhoneMeiza[59], 4);
    TextDrawSetProportional(PhoneMeiza[59], 1);

    PhoneMeiza[60] = TextDrawCreate(533.500, 162.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[60], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[60], 1);
    TextDrawColor(PhoneMeiza[60], -2686721);
    TextDrawSetShadow(PhoneMeiza[60], 0);
    TextDrawSetOutline(PhoneMeiza[60], 0);
    TextDrawBackgroundColor(PhoneMeiza[60], 255);
    TextDrawFont(PhoneMeiza[60], 4);
    TextDrawSetProportional(PhoneMeiza[60], 1);

    PhoneMeiza[61] = TextDrawCreate(530.000, 164.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[61], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[61], 1);
    TextDrawColor(PhoneMeiza[61], -2686721);
    TextDrawSetShadow(PhoneMeiza[61], 0);
    TextDrawSetOutline(PhoneMeiza[61], 0);
    TextDrawBackgroundColor(PhoneMeiza[61], 255);
    TextDrawFont(PhoneMeiza[61], 4);
    TextDrawSetProportional(PhoneMeiza[61], 1);

    PhoneMeiza[62] = TextDrawCreate(551.398, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[62], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[62], 1);
    TextDrawColor(PhoneMeiza[62], 512819199);
    TextDrawSetShadow(PhoneMeiza[62], 0);
    TextDrawSetOutline(PhoneMeiza[62], 0);
    TextDrawBackgroundColor(PhoneMeiza[62], 255);
    TextDrawFont(PhoneMeiza[62], 4);
    TextDrawSetProportional(PhoneMeiza[62], 1);

    PhoneMeiza[63] = TextDrawCreate(564.398, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[63], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[63], 1);
    TextDrawColor(PhoneMeiza[63], 512819199);
    TextDrawSetShadow(PhoneMeiza[63], 0);
    TextDrawSetOutline(PhoneMeiza[63], 0);
    TextDrawBackgroundColor(PhoneMeiza[63], 255);
    TextDrawFont(PhoneMeiza[63], 4);
    TextDrawSetProportional(PhoneMeiza[63], 1);

    PhoneMeiza[64] = TextDrawCreate(551.398, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[64], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[64], 1);
    TextDrawColor(PhoneMeiza[64], 512819199);
    TextDrawSetShadow(PhoneMeiza[64], 0);
    TextDrawSetOutline(PhoneMeiza[64], 0);
    TextDrawBackgroundColor(PhoneMeiza[64], 255);
    TextDrawFont(PhoneMeiza[64], 4);
    TextDrawSetProportional(PhoneMeiza[64], 1);

    PhoneMeiza[65] = TextDrawCreate(564.398, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[65], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[65], 1);
    TextDrawColor(PhoneMeiza[65], 512819199);
    TextDrawSetShadow(PhoneMeiza[65], 0);
    TextDrawSetOutline(PhoneMeiza[65], 0);
    TextDrawBackgroundColor(PhoneMeiza[65], 255);
    TextDrawFont(PhoneMeiza[65], 4);
    TextDrawSetProportional(PhoneMeiza[65], 1);

    PhoneMeiza[66] = TextDrawCreate(556.398, 162.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[66], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[66], 1);
    TextDrawColor(PhoneMeiza[66], 512819199);
    TextDrawSetShadow(PhoneMeiza[66], 0);
    TextDrawSetOutline(PhoneMeiza[66], 0);
    TextDrawBackgroundColor(PhoneMeiza[66], 255);
    TextDrawFont(PhoneMeiza[66], 4);
    TextDrawSetProportional(PhoneMeiza[66], 1);

    PhoneMeiza[67] = TextDrawCreate(552.898, 164.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[67], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[67], 1);
    TextDrawColor(PhoneMeiza[67], 512819199);
    TextDrawSetShadow(PhoneMeiza[67], 0);
    TextDrawSetOutline(PhoneMeiza[67], 0);
    TextDrawBackgroundColor(PhoneMeiza[67], 255);
    TextDrawFont(PhoneMeiza[67], 4);
    TextDrawSetProportional(PhoneMeiza[67], 1);

    PhoneMeiza[68] = TextDrawCreate(574.500, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[68], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[68], 1);
    TextDrawColor(PhoneMeiza[68], 421075455);
    TextDrawSetShadow(PhoneMeiza[68], 0);
    TextDrawSetOutline(PhoneMeiza[68], 0);
    TextDrawBackgroundColor(PhoneMeiza[68], 255);
    TextDrawFont(PhoneMeiza[68], 4);
    TextDrawSetProportional(PhoneMeiza[68], 1);

    PhoneMeiza[69] = TextDrawCreate(587.499, 160.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[69], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[69], 1);
    TextDrawColor(PhoneMeiza[69], 421075455);
    TextDrawSetShadow(PhoneMeiza[69], 0);
    TextDrawSetOutline(PhoneMeiza[69], 0);
    TextDrawBackgroundColor(PhoneMeiza[69], 255);
    TextDrawFont(PhoneMeiza[69], 4);
    TextDrawSetProportional(PhoneMeiza[69], 1);

    PhoneMeiza[70] = TextDrawCreate(574.500, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[70], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[70], 1);
    TextDrawColor(PhoneMeiza[70], 421075455);
    TextDrawSetShadow(PhoneMeiza[70], 0);
    TextDrawSetOutline(PhoneMeiza[70], 0);
    TextDrawBackgroundColor(PhoneMeiza[70], 255);
    TextDrawFont(PhoneMeiza[70], 4);
    TextDrawSetProportional(PhoneMeiza[70], 1);

    PhoneMeiza[71] = TextDrawCreate(587.499, 174.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[71], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[71], 1);
    TextDrawColor(PhoneMeiza[71], 421075455);
    TextDrawSetShadow(PhoneMeiza[71], 0);
    TextDrawSetOutline(PhoneMeiza[71], 0);
    TextDrawBackgroundColor(PhoneMeiza[71], 255);
    TextDrawFont(PhoneMeiza[71], 4);
    TextDrawSetProportional(PhoneMeiza[71], 1);

    PhoneMeiza[72] = TextDrawCreate(579.500, 162.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[72], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[72], 1);
    TextDrawColor(PhoneMeiza[72], 421075455);
    TextDrawSetShadow(PhoneMeiza[72], 0);
    TextDrawSetOutline(PhoneMeiza[72], 0);
    TextDrawBackgroundColor(PhoneMeiza[72], 255);
    TextDrawFont(PhoneMeiza[72], 4);
    TextDrawSetProportional(PhoneMeiza[72], 1);

    PhoneMeiza[73] = TextDrawCreate(576.000, 164.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[73], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[73], 1);
    TextDrawColor(PhoneMeiza[73], 421075455);
    TextDrawSetShadow(PhoneMeiza[73], 0);
    TextDrawSetOutline(PhoneMeiza[73], 0);
    TextDrawBackgroundColor(PhoneMeiza[73], 255);
    TextDrawFont(PhoneMeiza[73], 4);
    TextDrawSetProportional(PhoneMeiza[73], 1);

    PhoneMeiza[74] = TextDrawCreate(505.500, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[74], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[74], 1);
    TextDrawColor(PhoneMeiza[74], -1);
    TextDrawSetShadow(PhoneMeiza[74], 0);
    TextDrawSetOutline(PhoneMeiza[74], 0);
    TextDrawBackgroundColor(PhoneMeiza[74], 255);
    TextDrawFont(PhoneMeiza[74], 4);
    TextDrawSetProportional(PhoneMeiza[74], 1);

    PhoneMeiza[75] = TextDrawCreate(518.499, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[75], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[75], 1);
    TextDrawColor(PhoneMeiza[75], -1);
    TextDrawSetShadow(PhoneMeiza[75], 0);
    TextDrawSetOutline(PhoneMeiza[75], 0);
    TextDrawBackgroundColor(PhoneMeiza[75], 255);
    TextDrawFont(PhoneMeiza[75], 4);
    TextDrawSetProportional(PhoneMeiza[75], 1);

    PhoneMeiza[76] = TextDrawCreate(505.500, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[76], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[76], 1);
    TextDrawColor(PhoneMeiza[76], -1);
    TextDrawSetShadow(PhoneMeiza[76], 0);
    TextDrawSetOutline(PhoneMeiza[76], 0);
    TextDrawBackgroundColor(PhoneMeiza[76], 255);
    TextDrawFont(PhoneMeiza[76], 4);
    TextDrawSetProportional(PhoneMeiza[76], 1);

    PhoneMeiza[77] = TextDrawCreate(518.499, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[77], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[77], 1);
    TextDrawColor(PhoneMeiza[77], -1);
    TextDrawSetShadow(PhoneMeiza[77], 0);
    TextDrawSetOutline(PhoneMeiza[77], 0);
    TextDrawBackgroundColor(PhoneMeiza[77], 255);
    TextDrawFont(PhoneMeiza[77], 4);
    TextDrawSetProportional(PhoneMeiza[77], 1);

    PhoneMeiza[78] = TextDrawCreate(510.500, 197.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[78], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[78], 1);
    TextDrawColor(PhoneMeiza[78], -1);
    TextDrawSetShadow(PhoneMeiza[78], 0);
    TextDrawSetOutline(PhoneMeiza[78], 0);
    TextDrawBackgroundColor(PhoneMeiza[78], 255);
    TextDrawFont(PhoneMeiza[78], 4);
    TextDrawSetProportional(PhoneMeiza[78], 1);

    PhoneMeiza[79] = TextDrawCreate(507.000, 199.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[79], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[79], 1);
    TextDrawColor(PhoneMeiza[79], -1);
    TextDrawSetShadow(PhoneMeiza[79], 0);
    TextDrawSetOutline(PhoneMeiza[79], 0);
    TextDrawBackgroundColor(PhoneMeiza[79], 255);
    TextDrawFont(PhoneMeiza[79], 4);
    TextDrawSetProportional(PhoneMeiza[79], 1);

    PhoneMeiza[80] = TextDrawCreate(517.000, 185.000, "AidDrop");
    TextDrawLetterSize(PhoneMeiza[80], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[80], 2);
    TextDrawColor(PhoneMeiza[80], -1);
    TextDrawSetShadow(PhoneMeiza[80], 1);
    TextDrawSetOutline(PhoneMeiza[80], 1);
    TextDrawBackgroundColor(PhoneMeiza[80], 0);
    TextDrawFont(PhoneMeiza[80], 1);
    TextDrawSetProportional(PhoneMeiza[80], 1);

    PhoneMeiza[81] = TextDrawCreate(539.500, 185.000, "Service");
    TextDrawLetterSize(PhoneMeiza[81], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[81], 2);
    TextDrawColor(PhoneMeiza[81], -1);
    TextDrawSetShadow(PhoneMeiza[81], 1);
    TextDrawSetOutline(PhoneMeiza[81], 1);
    TextDrawBackgroundColor(PhoneMeiza[81], 0);
    TextDrawFont(PhoneMeiza[81], 1);
    TextDrawSetProportional(PhoneMeiza[81], 1);

    PhoneMeiza[82] = TextDrawCreate(562.398, 185.000, "Dana");
    TextDrawLetterSize(PhoneMeiza[82], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[82], 2);
    TextDrawColor(PhoneMeiza[82], -1);
    TextDrawSetShadow(PhoneMeiza[82], 1);
    TextDrawSetOutline(PhoneMeiza[82], 1);
    TextDrawBackgroundColor(PhoneMeiza[82], 0);
    TextDrawFont(PhoneMeiza[82], 1);
    TextDrawSetProportional(PhoneMeiza[82], 1);

    PhoneMeiza[83] = TextDrawCreate(584.898, 185.000, "Twitter");
    TextDrawLetterSize(PhoneMeiza[83], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[83], 2);
    TextDrawColor(PhoneMeiza[83], -1);
    TextDrawSetShadow(PhoneMeiza[83], 1);
    TextDrawSetOutline(PhoneMeiza[83], 1);
    TextDrawBackgroundColor(PhoneMeiza[83], 0);
    TextDrawFont(PhoneMeiza[83], 1);
    TextDrawSetProportional(PhoneMeiza[83], 1);

    PhoneMeiza[84] = TextDrawCreate(516.500, 220.000, "Gojek");
    TextDrawLetterSize(PhoneMeiza[84], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[84], 2);
    TextDrawColor(PhoneMeiza[84], -1);
    TextDrawSetShadow(PhoneMeiza[84], 1);
    TextDrawSetOutline(PhoneMeiza[84], 1);
    TextDrawBackgroundColor(PhoneMeiza[84], 0);
    TextDrawFont(PhoneMeiza[84], 1);
    TextDrawSetProportional(PhoneMeiza[84], 1);
    TextDrawSetSelectable(PhoneMeiza[84], 1);

    PhoneMeiza[85] = TextDrawCreate(510.000, 371.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[85], 6.000, 7.000);
    TextDrawAlignment(PhoneMeiza[85], 1);
    TextDrawColor(PhoneMeiza[85], -1);
    TextDrawSetShadow(PhoneMeiza[85], 0);
    TextDrawSetOutline(PhoneMeiza[85], 0);
    TextDrawBackgroundColor(PhoneMeiza[85], 255);
    TextDrawFont(PhoneMeiza[85], 4);
    TextDrawSetProportional(PhoneMeiza[85], 1);

    PhoneMeiza[86] = TextDrawCreate(516.000, 378.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[86], 6.000, 7.000);
    TextDrawAlignment(PhoneMeiza[86], 1);
    TextDrawColor(PhoneMeiza[86], -1);
    TextDrawSetShadow(PhoneMeiza[86], 0);
    TextDrawSetOutline(PhoneMeiza[86], 0);
    TextDrawBackgroundColor(PhoneMeiza[86], 255);
    TextDrawFont(PhoneMeiza[86], 4);
    TextDrawSetProportional(PhoneMeiza[86], 1);

    PhoneMeiza[87] = TextDrawCreate(519.197, 371.799, "/");
    TextDrawLetterSize(PhoneMeiza[87], -0.587, 1.299);
    TextDrawAlignment(PhoneMeiza[87], 1);
    TextDrawColor(PhoneMeiza[87], -1);
    TextDrawSetShadow(PhoneMeiza[87], 1);
    TextDrawSetOutline(PhoneMeiza[87], 1);
    TextDrawBackgroundColor(PhoneMeiza[87], 0);
    TextDrawFont(PhoneMeiza[87], 2);
    TextDrawSetProportional(PhoneMeiza[87], 1);

    PhoneMeiza[88] = TextDrawCreate(519.197, 371.799, "/");
    TextDrawLetterSize(PhoneMeiza[88], -0.587, 1.299);
    TextDrawAlignment(PhoneMeiza[88], 1);
    TextDrawColor(PhoneMeiza[88], -1);
    TextDrawSetShadow(PhoneMeiza[88], 1);
    TextDrawSetOutline(PhoneMeiza[88], 1);
    TextDrawBackgroundColor(PhoneMeiza[88], 0);
    TextDrawFont(PhoneMeiza[88], 2);
    TextDrawSetProportional(PhoneMeiza[88], 1);

    PhoneMeiza[89] = TextDrawCreate(513.197, 373.799, "/");
    TextDrawLetterSize(PhoneMeiza[89], 0.187, 0.499);
    TextDrawAlignment(PhoneMeiza[89], 1);
    TextDrawColor(PhoneMeiza[89], -1);
    TextDrawSetShadow(PhoneMeiza[89], 1);
    TextDrawSetOutline(PhoneMeiza[89], 1);
    TextDrawBackgroundColor(PhoneMeiza[89], 0);
    TextDrawFont(PhoneMeiza[89], 3);
    TextDrawSetProportional(PhoneMeiza[89], 1);

    PhoneMeiza[90] = TextDrawCreate(515.197, 378.799, "/");
    TextDrawLetterSize(PhoneMeiza[90], 0.330, 0.199);
    TextDrawAlignment(PhoneMeiza[90], 1);
    TextDrawColor(PhoneMeiza[90], -1);
    TextDrawSetShadow(PhoneMeiza[90], 1);
    TextDrawSetOutline(PhoneMeiza[90], 1);
    TextDrawBackgroundColor(PhoneMeiza[90], 0);
    TextDrawFont(PhoneMeiza[90], 3);
    TextDrawSetProportional(PhoneMeiza[90], 1);

    PhoneMeiza[91] = TextDrawCreate(513.197, 373.799, "/");
    TextDrawLetterSize(PhoneMeiza[91], 0.187, 0.499);
    TextDrawAlignment(PhoneMeiza[91], 1);
    TextDrawColor(PhoneMeiza[91], -1);
    TextDrawSetShadow(PhoneMeiza[91], 1);
    TextDrawSetOutline(PhoneMeiza[91], 1);
    TextDrawBackgroundColor(PhoneMeiza[91], 0);
    TextDrawFont(PhoneMeiza[91], 3);
    TextDrawSetProportional(PhoneMeiza[91], 1);

    PhoneMeiza[92] = TextDrawCreate(513.000, 374.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[92], 2.000, 5.000);
    TextDrawAlignment(PhoneMeiza[92], 1);
    TextDrawColor(PhoneMeiza[92], -1);
    TextDrawSetShadow(PhoneMeiza[92], 0);
    TextDrawSetOutline(PhoneMeiza[92], 0);
    TextDrawBackgroundColor(PhoneMeiza[92], 255);
    TextDrawFont(PhoneMeiza[92], 4);
    TextDrawSetProportional(PhoneMeiza[92], 1);

    PhoneMeiza[93] = TextDrawCreate(515.197, 378.799, "/");
    TextDrawLetterSize(PhoneMeiza[93], 0.330, 0.199);
    TextDrawAlignment(PhoneMeiza[93], 1);
    TextDrawColor(PhoneMeiza[93], -1);
    TextDrawSetShadow(PhoneMeiza[93], 1);
    TextDrawSetOutline(PhoneMeiza[93], 1);
    TextDrawBackgroundColor(PhoneMeiza[93], 0);
    TextDrawFont(PhoneMeiza[93], 3);
    TextDrawSetProportional(PhoneMeiza[93], 1);

    PhoneMeiza[94] = TextDrawCreate(530.000, 369.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[94], 15.000, 18.000);
    TextDrawAlignment(PhoneMeiza[94], 1);
    TextDrawColor(PhoneMeiza[94], 1768516095);
    TextDrawSetShadow(PhoneMeiza[94], 0);
    TextDrawSetOutline(PhoneMeiza[94], 0);
    TextDrawBackgroundColor(PhoneMeiza[94], 255);
    TextDrawFont(PhoneMeiza[94], 4);
    TextDrawSetProportional(PhoneMeiza[94], 1);

    PhoneMeiza[95] = TextDrawCreate(531.500, 371.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[95], 12.000, 14.000);
    TextDrawAlignment(PhoneMeiza[95], 1);
    TextDrawColor(PhoneMeiza[95], -1448498689);
    TextDrawSetShadow(PhoneMeiza[95], 0);
    TextDrawSetOutline(PhoneMeiza[95], 0);
    TextDrawBackgroundColor(PhoneMeiza[95], 255);
    TextDrawFont(PhoneMeiza[95], 4);
    TextDrawSetProportional(PhoneMeiza[95], 1);

    PhoneMeiza[96] = TextDrawCreate(533.500, 378.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[96], 8.000, 6.000);
    TextDrawAlignment(PhoneMeiza[96], 1);
    TextDrawColor(PhoneMeiza[96], 1768516095);
    TextDrawSetShadow(PhoneMeiza[96], 0);
    TextDrawSetOutline(PhoneMeiza[96], 0);
    TextDrawBackgroundColor(PhoneMeiza[96], 255);
    TextDrawFont(PhoneMeiza[96], 4);
    TextDrawSetProportional(PhoneMeiza[96], 1);

    PhoneMeiza[97] = TextDrawCreate(535.000, 374.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[97], 5.000, 6.000);
    TextDrawAlignment(PhoneMeiza[97], 1);
    TextDrawColor(PhoneMeiza[97], 1768516095);
    TextDrawSetShadow(PhoneMeiza[97], 0);
    TextDrawSetOutline(PhoneMeiza[97], 0);
    TextDrawBackgroundColor(PhoneMeiza[97], 255);
    TextDrawFont(PhoneMeiza[97], 4);
    TextDrawSetProportional(PhoneMeiza[97], 1);

    PhoneMeiza[98] = TextDrawCreate(545.499, 370.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[98], 3.500, 4.000);
    TextDrawAlignment(PhoneMeiza[98], 1);
    TextDrawColor(PhoneMeiza[98], -2139062017);
    TextDrawSetShadow(PhoneMeiza[98], 0);
    TextDrawSetOutline(PhoneMeiza[98], 0);
    TextDrawBackgroundColor(PhoneMeiza[98], 255);
    TextDrawFont(PhoneMeiza[98], 4);
    TextDrawSetProportional(PhoneMeiza[98], 1);

    PhoneMeiza[99] = TextDrawCreate(545.499, 374.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[99], 3.500, 6.000);
    TextDrawAlignment(PhoneMeiza[99], 1);
    TextDrawColor(PhoneMeiza[99], 512819199);
    TextDrawSetShadow(PhoneMeiza[99], 0);
    TextDrawSetOutline(PhoneMeiza[99], 0);
    TextDrawBackgroundColor(PhoneMeiza[99], 255);
    TextDrawFont(PhoneMeiza[99], 4);
    TextDrawSetProportional(PhoneMeiza[99], 1);

    PhoneMeiza[100] = TextDrawCreate(545.499, 380.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[100], 3.500, 5.000);
    TextDrawAlignment(PhoneMeiza[100], 1);
    TextDrawColor(PhoneMeiza[100], -12254977);
    TextDrawSetShadow(PhoneMeiza[100], 0);
    TextDrawSetOutline(PhoneMeiza[100], 0);
    TextDrawBackgroundColor(PhoneMeiza[100], 255);
    TextDrawFont(PhoneMeiza[100], 4);
    TextDrawSetProportional(PhoneMeiza[100], 1);

    PhoneMeiza[101] = TextDrawCreate(544.499, 368.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[101], 1.000, 21.500);
    TextDrawAlignment(PhoneMeiza[101], 1);
    TextDrawColor(PhoneMeiza[101], 1768516095);
    TextDrawSetShadow(PhoneMeiza[101], 0);
    TextDrawSetOutline(PhoneMeiza[101], 0);
    TextDrawBackgroundColor(PhoneMeiza[101], 255);
    TextDrawFont(PhoneMeiza[101], 4);
    TextDrawSetProportional(PhoneMeiza[101], 1);

    PhoneMeiza[102] = TextDrawCreate(553.000, 370.079, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[102], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[102], 1);
    TextDrawColor(PhoneMeiza[102], 30671103);
    TextDrawSetShadow(PhoneMeiza[102], 0);
    TextDrawSetOutline(PhoneMeiza[102], 0);
    TextDrawBackgroundColor(PhoneMeiza[102], 255);
    TextDrawFont(PhoneMeiza[102], 4);
    TextDrawSetProportional(PhoneMeiza[102], 1);

    PhoneMeiza[103] = TextDrawCreate(554.500, 371.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[103], 16.000, 14.000);
    TextDrawAlignment(PhoneMeiza[103], 1);
    TextDrawColor(PhoneMeiza[103], -1);
    TextDrawSetShadow(PhoneMeiza[103], 0);
    TextDrawSetOutline(PhoneMeiza[103], 0);
    TextDrawBackgroundColor(PhoneMeiza[103], 255);
    TextDrawFont(PhoneMeiza[103], 4);
    TextDrawSetProportional(PhoneMeiza[103], 1);

    PhoneMeiza[104] = TextDrawCreate(557.000, 381.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[104], 5.000, 3.000);
    TextDrawAlignment(PhoneMeiza[104], 1);
    TextDrawColor(PhoneMeiza[104], -1);
    TextDrawSetShadow(PhoneMeiza[104], 0);
    TextDrawSetOutline(PhoneMeiza[104], 0);
    TextDrawBackgroundColor(PhoneMeiza[104], 255);
    TextDrawFont(PhoneMeiza[104], 4);
    TextDrawSetProportional(PhoneMeiza[104], 1);

    PhoneMeiza[105] = TextDrawCreate(510.699, 161.000, "/");
    TextDrawLetterSize(PhoneMeiza[105], 0.619, 2.197);
    TextDrawAlignment(PhoneMeiza[105], 1);
    TextDrawColor(PhoneMeiza[105], -1);
    TextDrawSetShadow(PhoneMeiza[105], 1);
    TextDrawSetOutline(PhoneMeiza[105], 1);
    TextDrawBackgroundColor(PhoneMeiza[105], 0);
    TextDrawFont(PhoneMeiza[105], 2);
    TextDrawSetProportional(PhoneMeiza[105], 1);

    PhoneMeiza[106] = TextDrawCreate(522.700, 161.000, "/");
    TextDrawLetterSize(PhoneMeiza[106], -0.610, 2.190);
    TextDrawAlignment(PhoneMeiza[106], 1);
    TextDrawColor(PhoneMeiza[106], -1);
    TextDrawSetShadow(PhoneMeiza[106], 1);
    TextDrawSetOutline(PhoneMeiza[106], 1);
    TextDrawBackgroundColor(PhoneMeiza[106], 0);
    TextDrawFont(PhoneMeiza[106], 2);
    TextDrawSetProportional(PhoneMeiza[106], 1);

    PhoneMeiza[107] = TextDrawCreate(511.199, 174.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[107], 11.000, 1.500);
    TextDrawAlignment(PhoneMeiza[107], 1);
    TextDrawColor(PhoneMeiza[107], -1);
    TextDrawSetShadow(PhoneMeiza[107], 0);
    TextDrawSetOutline(PhoneMeiza[107], 0);
    TextDrawBackgroundColor(PhoneMeiza[107], 255);
    TextDrawFont(PhoneMeiza[107], 4);
    TextDrawSetProportional(PhoneMeiza[107], 1);

    PhoneMeiza[108] = TextDrawCreate(532.000, 163.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[108], 15.000, 16.000);
    TextDrawAlignment(PhoneMeiza[108], 1);
    TextDrawColor(PhoneMeiza[108], -1);
    TextDrawSetShadow(PhoneMeiza[108], 0);
    TextDrawSetOutline(PhoneMeiza[108], 0);
    TextDrawBackgroundColor(PhoneMeiza[108], 255);
    TextDrawFont(PhoneMeiza[108], 4);
    TextDrawSetProportional(PhoneMeiza[108], 1);

    PhoneMeiza[109] = TextDrawCreate(534.500, 171.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[109], 10.000, 6.000);
    TextDrawAlignment(PhoneMeiza[109], 1);
    TextDrawColor(PhoneMeiza[109], -1);
    TextDrawSetShadow(PhoneMeiza[109], 0);
    TextDrawSetOutline(PhoneMeiza[109], 0);
    TextDrawBackgroundColor(PhoneMeiza[109], 255);
    TextDrawFont(PhoneMeiza[109], 4);
    TextDrawSetProportional(PhoneMeiza[109], 1);

    PhoneMeiza[110] = TextDrawCreate(532.000, 163.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[110], 5.000, 5.000);
    TextDrawAlignment(PhoneMeiza[110], 1);
    TextDrawColor(PhoneMeiza[110], -1);
    TextDrawSetShadow(PhoneMeiza[110], 0);
    TextDrawSetOutline(PhoneMeiza[110], 0);
    TextDrawBackgroundColor(PhoneMeiza[110], 255);
    TextDrawFont(PhoneMeiza[110], 4);
    TextDrawSetProportional(PhoneMeiza[110], 1);

    PhoneMeiza[111] = TextDrawCreate(534.500, 178.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[111], 10.000, 2.000);
    TextDrawAlignment(PhoneMeiza[111], 1);
    TextDrawColor(PhoneMeiza[111], -1);
    TextDrawSetShadow(PhoneMeiza[111], 0);
    TextDrawSetOutline(PhoneMeiza[111], 0);
    TextDrawBackgroundColor(PhoneMeiza[111], 255);
    TextDrawFont(PhoneMeiza[111], 4);
    TextDrawSetProportional(PhoneMeiza[111], 1);

    PhoneMeiza[112] = TextDrawCreate(555.000, 163.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[112], 15.000, 18.000);
    TextDrawAlignment(PhoneMeiza[112], 1);
    TextDrawColor(PhoneMeiza[112], -1);
    TextDrawSetShadow(PhoneMeiza[112], 0);
    TextDrawSetOutline(PhoneMeiza[112], 0);
    TextDrawBackgroundColor(PhoneMeiza[112], 255);
    TextDrawFont(PhoneMeiza[112], 4);
    TextDrawSetProportional(PhoneMeiza[112], 1);

    PhoneMeiza[113] = TextDrawCreate(559.000, 170.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[113], 7.000, 4.000);
    TextDrawAlignment(PhoneMeiza[113], 1);
    TextDrawColor(PhoneMeiza[113], 512819199);
    TextDrawSetShadow(PhoneMeiza[113], 0);
    TextDrawSetOutline(PhoneMeiza[113], 0);
    TextDrawBackgroundColor(PhoneMeiza[113], 255);
    TextDrawFont(PhoneMeiza[113], 4);
    TextDrawSetProportional(PhoneMeiza[113], 1);

    PhoneMeiza[114] = TextDrawCreate(558.500, 168.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[114], 5.000, 4.000);
    TextDrawAlignment(PhoneMeiza[114], 1);
    TextDrawColor(PhoneMeiza[114], -1);
    TextDrawSetShadow(PhoneMeiza[114], 0);
    TextDrawSetOutline(PhoneMeiza[114], 0);
    TextDrawBackgroundColor(PhoneMeiza[114], 255);
    TextDrawFont(PhoneMeiza[114], 4);
    TextDrawSetProportional(PhoneMeiza[114], 1);

    PhoneMeiza[115] = TextDrawCreate(562.500, 172.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[115], 4.000, 4.000);
    TextDrawAlignment(PhoneMeiza[115], 1);
    TextDrawColor(PhoneMeiza[115], -1);
    TextDrawSetShadow(PhoneMeiza[115], 0);
    TextDrawSetOutline(PhoneMeiza[115], 0);
    TextDrawBackgroundColor(PhoneMeiza[115], 255);
    TextDrawFont(PhoneMeiza[115], 4);
    TextDrawSetProportional(PhoneMeiza[115], 1);

    PhoneMeiza[116] = TextDrawCreate(592.000, 166.000, "/");
    TextDrawLetterSize(PhoneMeiza[116], -0.837, 1.199);
    TextDrawAlignment(PhoneMeiza[116], 1);
    TextDrawColor(PhoneMeiza[116], -1);
    TextDrawSetShadow(PhoneMeiza[116], 1);
    TextDrawSetOutline(PhoneMeiza[116], 1);
    TextDrawBackgroundColor(PhoneMeiza[116], 0);
    TextDrawFont(PhoneMeiza[116], 3);
    TextDrawSetProportional(PhoneMeiza[116], 1);

    PhoneMeiza[117] = TextDrawCreate(590.000, 166.000, "/");
    TextDrawLetterSize(PhoneMeiza[117], -0.518, 1.299);
    TextDrawAlignment(PhoneMeiza[117], 1);
    TextDrawColor(PhoneMeiza[117], 421075455);
    TextDrawSetShadow(PhoneMeiza[117], 1);
    TextDrawSetOutline(PhoneMeiza[117], 1);
    TextDrawBackgroundColor(PhoneMeiza[117], 0);
    TextDrawFont(PhoneMeiza[117], 0);
    TextDrawSetProportional(PhoneMeiza[117], 1);

    PhoneMeiza[118] = TextDrawCreate(578.000, 164.000, "/");
    TextDrawLetterSize(PhoneMeiza[118], 0.919, 1.799);
    TextDrawAlignment(PhoneMeiza[118], 1);
    TextDrawColor(PhoneMeiza[118], -1);
    TextDrawSetShadow(PhoneMeiza[118], 1);
    TextDrawSetOutline(PhoneMeiza[118], 1);
    TextDrawBackgroundColor(PhoneMeiza[118], 0);
    TextDrawFont(PhoneMeiza[118], 0);
    TextDrawSetProportional(PhoneMeiza[118], 1);

    PhoneMeiza[119] = TextDrawCreate(507.000, 196.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[119], 19.000, 23.000);
    TextDrawAlignment(PhoneMeiza[119], 1);
    TextDrawColor(PhoneMeiza[119], 500654335);
    TextDrawSetShadow(PhoneMeiza[119], 0);
    TextDrawSetOutline(PhoneMeiza[119], 0);
    TextDrawBackgroundColor(PhoneMeiza[119], 255);
    TextDrawFont(PhoneMeiza[119], 4);
    TextDrawSetProportional(PhoneMeiza[119], 1);

    PhoneMeiza[120] = TextDrawCreate(510.500, 200.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[120], 12.000, 14.500);
    TextDrawAlignment(PhoneMeiza[120], 1);
    TextDrawColor(PhoneMeiza[120], -1);
    TextDrawSetShadow(PhoneMeiza[120], 0);
    TextDrawSetOutline(PhoneMeiza[120], 0);
    TextDrawBackgroundColor(PhoneMeiza[120], 255);
    TextDrawFont(PhoneMeiza[120], 4);
    TextDrawSetProportional(PhoneMeiza[120], 1);

    PhoneMeiza[121] = TextDrawCreate(512.500, 203.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[121], 8.000, 8.500);
    TextDrawAlignment(PhoneMeiza[121], 1);
    TextDrawColor(PhoneMeiza[121], 500654335);
    TextDrawSetShadow(PhoneMeiza[121], 0);
    TextDrawSetOutline(PhoneMeiza[121], 0);
    TextDrawBackgroundColor(PhoneMeiza[121], 255);
    TextDrawFont(PhoneMeiza[121], 4);
    TextDrawSetProportional(PhoneMeiza[121], 1);

    PhoneMeiza[122] = TextDrawCreate(515.500, 209.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[122], 2.000, 8.500);
    TextDrawAlignment(PhoneMeiza[122], 1);
    TextDrawColor(PhoneMeiza[122], -1);
    TextDrawSetShadow(PhoneMeiza[122], 0);
    TextDrawSetOutline(PhoneMeiza[122], 0);
    TextDrawBackgroundColor(PhoneMeiza[122], 255);
    TextDrawFont(PhoneMeiza[122], 4);
    TextDrawSetProportional(PhoneMeiza[122], 1);

    PhoneMeiza[123] = TextDrawCreate(515.000, 133.000, "15:15");
    TextDrawLetterSize(PhoneMeiza[123], 0.158, 0.799);
    TextDrawAlignment(PhoneMeiza[123], 2);
    TextDrawColor(PhoneMeiza[123], -1);
    TextDrawSetShadow(PhoneMeiza[123], 1);
    TextDrawSetOutline(PhoneMeiza[123], 1);
    TextDrawBackgroundColor(PhoneMeiza[123], 0);
    TextDrawFont(PhoneMeiza[123], 1);
    TextDrawSetProportional(PhoneMeiza[123], 1);

    PhoneMeiza[124] = TextDrawCreate(587.299, 135.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[124], 10.000, 4.000);
    TextDrawAlignment(PhoneMeiza[124], 1);
    TextDrawColor(PhoneMeiza[124], -1);
    TextDrawSetShadow(PhoneMeiza[124], 0);
    TextDrawSetOutline(PhoneMeiza[124], 0);
    TextDrawBackgroundColor(PhoneMeiza[124], 255);
    TextDrawFont(PhoneMeiza[124], 4);
    TextDrawSetProportional(PhoneMeiza[124], 1);

    PhoneMeiza[125] = TextDrawCreate(587.799, 135.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[125], 9.000, 3.000);
    TextDrawAlignment(PhoneMeiza[125], 1);
    TextDrawColor(PhoneMeiza[125], 471539967);
    TextDrawSetShadow(PhoneMeiza[125], 0);
    TextDrawSetOutline(PhoneMeiza[125], 0);
    TextDrawBackgroundColor(PhoneMeiza[125], 255);
    TextDrawFont(PhoneMeiza[125], 4);
    TextDrawSetProportional(PhoneMeiza[125], 1);

    PhoneMeiza[126] = TextDrawCreate(588.799, 137.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[126], 5.000, 1.000);
    TextDrawAlignment(PhoneMeiza[126], 1);
    TextDrawColor(PhoneMeiza[126], -1);
    TextDrawSetShadow(PhoneMeiza[126], 0);
    TextDrawSetOutline(PhoneMeiza[126], 0);
    TextDrawBackgroundColor(PhoneMeiza[126], 255);
    TextDrawFont(PhoneMeiza[126], 4);
    TextDrawSetProportional(PhoneMeiza[126], 1);

    PhoneMeiza[127] = TextDrawCreate(596.799, 136.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[127], 1.000, 2.000);
    TextDrawAlignment(PhoneMeiza[127], 1);
    TextDrawColor(PhoneMeiza[127], -1);
    TextDrawSetShadow(PhoneMeiza[127], 0);
    TextDrawSetOutline(PhoneMeiza[127], 0);
    TextDrawBackgroundColor(PhoneMeiza[127], 255);
    TextDrawFont(PhoneMeiza[127], 4);
    TextDrawSetProportional(PhoneMeiza[127], 1);

    PhoneMeiza[128] = TextDrawCreate(585.197, 135.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[128], 0.500, 5.000);
    TextDrawAlignment(PhoneMeiza[128], 1);
    TextDrawColor(PhoneMeiza[128], -1);
    TextDrawSetShadow(PhoneMeiza[128], 0);
    TextDrawSetOutline(PhoneMeiza[128], 0);
    TextDrawBackgroundColor(PhoneMeiza[128], 255);
    TextDrawFont(PhoneMeiza[128], 4);
    TextDrawSetProportional(PhoneMeiza[128], 1);

    PhoneMeiza[129] = TextDrawCreate(584.197, 136.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[129], 0.500, 4.000);
    TextDrawAlignment(PhoneMeiza[129], 1);
    TextDrawColor(PhoneMeiza[129], -1);
    TextDrawSetShadow(PhoneMeiza[129], 0);
    TextDrawSetOutline(PhoneMeiza[129], 0);
    TextDrawBackgroundColor(PhoneMeiza[129], 255);
    TextDrawFont(PhoneMeiza[129], 4);
    TextDrawSetProportional(PhoneMeiza[129], 1);

    PhoneMeiza[130] = TextDrawCreate(582.398, 138.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[130], 0.500, 2.000);
    TextDrawAlignment(PhoneMeiza[130], 1);
    TextDrawColor(PhoneMeiza[130], -1);
    TextDrawSetShadow(PhoneMeiza[130], 0);
    TextDrawSetOutline(PhoneMeiza[130], 0);
    TextDrawBackgroundColor(PhoneMeiza[130], 255);
    TextDrawFont(PhoneMeiza[130], 4);
    TextDrawSetProportional(PhoneMeiza[130], 1);

    PhoneMeiza[131] = TextDrawCreate(581.398, 139.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[131], 0.500, 0.500);
    TextDrawAlignment(PhoneMeiza[131], 1);
    TextDrawColor(PhoneMeiza[131], -1);
    TextDrawSetShadow(PhoneMeiza[131], 0);
    TextDrawSetOutline(PhoneMeiza[131], 0);
    TextDrawBackgroundColor(PhoneMeiza[131], 255);
    TextDrawFont(PhoneMeiza[131], 4);
    TextDrawSetProportional(PhoneMeiza[131], 1);

    PhoneMeiza[132] = TextDrawCreate(575.398, 135.000, "5G");
    TextDrawLetterSize(PhoneMeiza[132], 0.100, 0.597);
    TextDrawAlignment(PhoneMeiza[132], 1);
    TextDrawColor(PhoneMeiza[132], -1);
    TextDrawSetShadow(PhoneMeiza[132], 1);
    TextDrawSetOutline(PhoneMeiza[132], 1);
    TextDrawBackgroundColor(PhoneMeiza[132], 0);
    TextDrawFont(PhoneMeiza[132], 1);
    TextDrawSetProportional(PhoneMeiza[132], 1);

    PhoneMeiza[133] = TextDrawCreate(606.500, 201.500, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[133], 19.000, 48.000);
    TextDrawAlignment(PhoneMeiza[133], 1);
    TextDrawColor(PhoneMeiza[133], 0);
    TextDrawSetShadow(PhoneMeiza[133], 0);
    TextDrawSetOutline(PhoneMeiza[133], 0);
    TextDrawBackgroundColor(PhoneMeiza[133], 255);
    TextDrawFont(PhoneMeiza[133], 4);
    TextDrawSetProportional(PhoneMeiza[133], 1);
    TextDrawSetSelectable(PhoneMeiza[133], 1);

    PhoneMeiza[134] = TextDrawCreate(507.000, 162.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[134], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[134], 1);
    TextDrawColor(PhoneMeiza[134], 0);
    TextDrawSetShadow(PhoneMeiza[134], 0);
    TextDrawSetOutline(PhoneMeiza[134], 0);
    TextDrawBackgroundColor(PhoneMeiza[134], 255);
    TextDrawFont(PhoneMeiza[134], 4);
    TextDrawSetProportional(PhoneMeiza[134], 1);
    TextDrawSetSelectable(PhoneMeiza[134], 1);

    PhoneMeiza[135] = TextDrawCreate(531.000, 162.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[135], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[135], 1);
    TextDrawColor(PhoneMeiza[135], 0);
    TextDrawSetShadow(PhoneMeiza[135], 0);
    TextDrawSetOutline(PhoneMeiza[135], 0);
    TextDrawBackgroundColor(PhoneMeiza[135], 255);
    TextDrawFont(PhoneMeiza[135], 4);
    TextDrawSetProportional(PhoneMeiza[135], 1);
    TextDrawSetSelectable(PhoneMeiza[135], 1);

    PhoneMeiza[136] = TextDrawCreate(553.000, 162.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[136], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[136], 1);
    TextDrawColor(PhoneMeiza[136], 0);
    TextDrawSetShadow(PhoneMeiza[136], 0);
    TextDrawSetOutline(PhoneMeiza[136], 0);
    TextDrawBackgroundColor(PhoneMeiza[136], 255);
    TextDrawFont(PhoneMeiza[136], 4);
    TextDrawSetProportional(PhoneMeiza[136], 1);
    TextDrawSetSelectable(PhoneMeiza[136], 1);

    PhoneMeiza[137] = TextDrawCreate(577.000, 162.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[137], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[137], 1);
    TextDrawColor(PhoneMeiza[137], 0);
    TextDrawSetShadow(PhoneMeiza[137], 0);
    TextDrawSetOutline(PhoneMeiza[137], 0);
    TextDrawBackgroundColor(PhoneMeiza[137], 255);
    TextDrawFont(PhoneMeiza[137], 4);
    TextDrawSetProportional(PhoneMeiza[137], 1);
    TextDrawSetSelectable(PhoneMeiza[137], 1);

    PhoneMeiza[138] = TextDrawCreate(507.000, 197.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[138], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[138], 1);
    TextDrawColor(PhoneMeiza[138], 0);
    TextDrawSetShadow(PhoneMeiza[138], 0);
    TextDrawSetOutline(PhoneMeiza[138], 0);
    TextDrawBackgroundColor(PhoneMeiza[138], 255);
    TextDrawFont(PhoneMeiza[138], 4);
    TextDrawSetProportional(PhoneMeiza[138], 1);
    TextDrawSetSelectable(PhoneMeiza[138], 1);

    PhoneMeiza[139] = TextDrawCreate(507.000, 367.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[139], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[139], 1);
    TextDrawColor(PhoneMeiza[139], 0);
    TextDrawSetShadow(PhoneMeiza[139], 0);
    TextDrawSetOutline(PhoneMeiza[139], 0);
    TextDrawBackgroundColor(PhoneMeiza[139], 255);
    TextDrawFont(PhoneMeiza[139], 4);
    TextDrawSetProportional(PhoneMeiza[139], 1);
    TextDrawSetSelectable(PhoneMeiza[139], 1);

    PhoneMeiza[140] = TextDrawCreate(530.000, 367.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[140], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[140], 1);
    TextDrawColor(PhoneMeiza[140], 0);
    TextDrawSetShadow(PhoneMeiza[140], 0);
    TextDrawSetOutline(PhoneMeiza[140], 0);
    TextDrawBackgroundColor(PhoneMeiza[140], 255);
    TextDrawFont(PhoneMeiza[140], 4);
    TextDrawSetProportional(PhoneMeiza[140], 1);
    TextDrawSetSelectable(PhoneMeiza[140], 1);

    PhoneMeiza[141] = TextDrawCreate(553.000, 367.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[141], 19.000, 21.000);
    TextDrawAlignment(PhoneMeiza[141], 1);
    TextDrawColor(PhoneMeiza[141], 0);
    TextDrawSetShadow(PhoneMeiza[141], 0);
    TextDrawSetOutline(PhoneMeiza[141], 0);
    TextDrawBackgroundColor(PhoneMeiza[141], 255);
    TextDrawFont(PhoneMeiza[141], 4);
    TextDrawSetProportional(PhoneMeiza[141], 1);
    TextDrawSetSelectable(PhoneMeiza[141], 1);

    PhoneMeiza[142] = TextDrawCreate(529.500, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[142], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[142], 1);
    TextDrawColor(PhoneMeiza[142], -1);
    TextDrawSetShadow(PhoneMeiza[142], 0);
    TextDrawSetOutline(PhoneMeiza[142], 0);
    TextDrawBackgroundColor(PhoneMeiza[142], 255);
    TextDrawFont(PhoneMeiza[142], 4);
    TextDrawSetProportional(PhoneMeiza[142], 1);

    PhoneMeiza[143] = TextDrawCreate(542.499, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[143], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[143], 1);
    TextDrawColor(PhoneMeiza[143], -1);
    TextDrawSetShadow(PhoneMeiza[143], 0);
    TextDrawSetOutline(PhoneMeiza[143], 0);
    TextDrawBackgroundColor(PhoneMeiza[143], 255);
    TextDrawFont(PhoneMeiza[143], 4);
    TextDrawSetProportional(PhoneMeiza[143], 1);

    PhoneMeiza[144] = TextDrawCreate(529.500, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[144], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[144], 1);
    TextDrawColor(PhoneMeiza[144], -1);
    TextDrawSetShadow(PhoneMeiza[144], 0);
    TextDrawSetOutline(PhoneMeiza[144], 0);
    TextDrawBackgroundColor(PhoneMeiza[144], 255);
    TextDrawFont(PhoneMeiza[144], 4);
    TextDrawSetProportional(PhoneMeiza[144], 1);

    PhoneMeiza[145] = TextDrawCreate(542.499, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[145], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[145], 1);
    TextDrawColor(PhoneMeiza[145], -1);
    TextDrawSetShadow(PhoneMeiza[145], 0);
    TextDrawSetOutline(PhoneMeiza[145], 0);
    TextDrawBackgroundColor(PhoneMeiza[145], 255);
    TextDrawFont(PhoneMeiza[145], 4);
    TextDrawSetProportional(PhoneMeiza[145], 1);

    PhoneMeiza[146] = TextDrawCreate(534.500, 197.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[146], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[146], 1);
    TextDrawColor(PhoneMeiza[146], -1);
    TextDrawSetShadow(PhoneMeiza[146], 0);
    TextDrawSetOutline(PhoneMeiza[146], 0);
    TextDrawBackgroundColor(PhoneMeiza[146], 255);
    TextDrawFont(PhoneMeiza[146], 4);
    TextDrawSetProportional(PhoneMeiza[146], 1);

    PhoneMeiza[147] = TextDrawCreate(531.000, 199.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[147], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[147], 1);
    TextDrawColor(PhoneMeiza[147], -1);
    TextDrawSetShadow(PhoneMeiza[147], 0);
    TextDrawSetOutline(PhoneMeiza[147], 0);
    TextDrawBackgroundColor(PhoneMeiza[147], 255);
    TextDrawFont(PhoneMeiza[147], 4);
    TextDrawSetProportional(PhoneMeiza[147], 1);

    PhoneMeiza[148] = TextDrawCreate(532.000, 198.000, "LD_SPAC:white");
    TextDrawTextSize(PhoneMeiza[148], 17.000, 20.000);
    TextDrawAlignment(PhoneMeiza[148], 1);
    TextDrawColor(PhoneMeiza[148], -1);
    TextDrawSetShadow(PhoneMeiza[148], 0);
    TextDrawSetOutline(PhoneMeiza[148], 0);
    TextDrawBackgroundColor(PhoneMeiza[148], 255);
    TextDrawFont(PhoneMeiza[148], 4);
    TextDrawSetProportional(PhoneMeiza[148], 1);
    TextDrawSetSelectable(PhoneMeiza[148], 1);

    PhoneMeiza[149] = TextDrawCreate(530.000, 195.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[149], 20.000, 24.000);
    TextDrawAlignment(PhoneMeiza[149], 1);
    TextDrawColor(PhoneMeiza[149], 546439167);
    TextDrawSetShadow(PhoneMeiza[149], 0);
    TextDrawSetOutline(PhoneMeiza[149], 0);
    TextDrawBackgroundColor(PhoneMeiza[149], 255);
    TextDrawFont(PhoneMeiza[149], 4);
    TextDrawSetProportional(PhoneMeiza[149], 1);

    PhoneMeiza[150] = TextDrawCreate(531.000, 196.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[150], 18.000, 22.000);
    TextDrawAlignment(PhoneMeiza[150], 1);
    TextDrawColor(PhoneMeiza[150], -1);
    TextDrawSetShadow(PhoneMeiza[150], 0);
    TextDrawSetOutline(PhoneMeiza[150], 0);
    TextDrawBackgroundColor(PhoneMeiza[150], 255);
    TextDrawFont(PhoneMeiza[150], 4);
    TextDrawSetProportional(PhoneMeiza[150], 1);

    PhoneMeiza[151] = TextDrawCreate(532.000, 197.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[151], 16.000, 20.000);
    TextDrawAlignment(PhoneMeiza[151], 1);
    TextDrawColor(PhoneMeiza[151], 546439167);
    TextDrawSetShadow(PhoneMeiza[151], 0);
    TextDrawSetOutline(PhoneMeiza[151], 0);
    TextDrawBackgroundColor(PhoneMeiza[151], 255);
    TextDrawFont(PhoneMeiza[151], 4);
    TextDrawSetProportional(PhoneMeiza[151], 1);

    PhoneMeiza[152] = TextDrawCreate(539.000, 202.000, "/");
    TextDrawLetterSize(PhoneMeiza[152], 0.238, 0.597);
    TextDrawAlignment(PhoneMeiza[152], 1);
    TextDrawColor(PhoneMeiza[152], -16776961);
    TextDrawSetShadow(PhoneMeiza[152], 0);
    TextDrawSetOutline(PhoneMeiza[152], 0);
    TextDrawBackgroundColor(PhoneMeiza[152], 150);
    TextDrawFont(PhoneMeiza[152], 1);
    TextDrawSetProportional(PhoneMeiza[152], 1);

    PhoneMeiza[153] = TextDrawCreate(537.000, 206.000, "/");
    TextDrawLetterSize(PhoneMeiza[153], 0.238, 0.597);
    TextDrawAlignment(PhoneMeiza[153], 1);
    TextDrawColor(PhoneMeiza[153], -1);
    TextDrawSetShadow(PhoneMeiza[153], 0);
    TextDrawSetOutline(PhoneMeiza[153], 0);
    TextDrawBackgroundColor(PhoneMeiza[153], 150);
    TextDrawFont(PhoneMeiza[153], 1);
    TextDrawSetProportional(PhoneMeiza[153], 1);

    PhoneMeiza[154] = TextDrawCreate(540.500, 220.000, "Maps");
    TextDrawLetterSize(PhoneMeiza[154], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[154], 2);
    TextDrawColor(PhoneMeiza[154], -1);
    TextDrawSetShadow(PhoneMeiza[154], 1);
    TextDrawSetOutline(PhoneMeiza[154], 1);
    TextDrawBackgroundColor(PhoneMeiza[154], 0);
    TextDrawFont(PhoneMeiza[154], 1);
    TextDrawSetProportional(PhoneMeiza[154], 1);

    PhoneMeiza[155] = TextDrawCreate(575.500, 366.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[155], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[155], 1);
    TextDrawColor(PhoneMeiza[155], -1);
    TextDrawSetShadow(PhoneMeiza[155], 0);
    TextDrawSetOutline(PhoneMeiza[155], 0);
    TextDrawBackgroundColor(PhoneMeiza[155], 255);
    TextDrawFont(PhoneMeiza[155], 4);
    TextDrawSetProportional(PhoneMeiza[155], 1);

    PhoneMeiza[156] = TextDrawCreate(588.499, 366.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[156], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[156], 1);
    TextDrawColor(PhoneMeiza[156], -1);
    TextDrawSetShadow(PhoneMeiza[156], 0);
    TextDrawSetOutline(PhoneMeiza[156], 0);
    TextDrawBackgroundColor(PhoneMeiza[156], 255);
    TextDrawFont(PhoneMeiza[156], 4);
    TextDrawSetProportional(PhoneMeiza[156], 1);

    PhoneMeiza[157] = TextDrawCreate(575.500, 380.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[157], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[157], 1);
    TextDrawColor(PhoneMeiza[157], -1);
    TextDrawSetShadow(PhoneMeiza[157], 0);
    TextDrawSetOutline(PhoneMeiza[157], 0);
    TextDrawBackgroundColor(PhoneMeiza[157], 255);
    TextDrawFont(PhoneMeiza[157], 4);
    TextDrawSetProportional(PhoneMeiza[157], 1);

    PhoneMeiza[158] = TextDrawCreate(588.499, 380.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[158], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[158], 1);
    TextDrawColor(PhoneMeiza[158], -1);
    TextDrawSetShadow(PhoneMeiza[158], 0);
    TextDrawSetOutline(PhoneMeiza[158], 0);
    TextDrawBackgroundColor(PhoneMeiza[158], 255);
    TextDrawFont(PhoneMeiza[158], 4);
    TextDrawSetProportional(PhoneMeiza[158], 1);

    PhoneMeiza[159] = TextDrawCreate(580.500, 368.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[159], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[159], 1);
    TextDrawColor(PhoneMeiza[159], -1);
    TextDrawSetShadow(PhoneMeiza[159], 0);
    TextDrawSetOutline(PhoneMeiza[159], 0);
    TextDrawBackgroundColor(PhoneMeiza[159], 255);
    TextDrawFont(PhoneMeiza[159], 4);
    TextDrawSetProportional(PhoneMeiza[159], 1);

    PhoneMeiza[160] = TextDrawCreate(577.000, 370.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[160], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[160], 1);
    TextDrawColor(PhoneMeiza[160], -1);
    TextDrawSetShadow(PhoneMeiza[160], 0);
    TextDrawSetOutline(PhoneMeiza[160], 0);
    TextDrawBackgroundColor(PhoneMeiza[160], 255);
    TextDrawFont(PhoneMeiza[160], 4);
    TextDrawSetProportional(PhoneMeiza[160], 1);

    PhoneMeiza[161] = TextDrawCreate(577.000, 370.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[161], 18.000, 17.000);
    TextDrawAlignment(PhoneMeiza[161], 1);
    TextDrawColor(PhoneMeiza[161], 1768516095);
    TextDrawSetShadow(PhoneMeiza[161], 0);
    TextDrawSetOutline(PhoneMeiza[161], 0);
    TextDrawBackgroundColor(PhoneMeiza[161], 255);
    TextDrawFont(PhoneMeiza[161], 4);
    TextDrawSetProportional(PhoneMeiza[161], 1);

    PhoneMeiza[162] = TextDrawCreate(580.000, 373.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[162], 12.000, 11.000);
    TextDrawAlignment(PhoneMeiza[162], 1);
    TextDrawColor(PhoneMeiza[162], 255);
    TextDrawSetShadow(PhoneMeiza[162], 0);
    TextDrawSetOutline(PhoneMeiza[162], 0);
    TextDrawBackgroundColor(PhoneMeiza[162], 255);
    TextDrawFont(PhoneMeiza[162], 4);
    TextDrawSetProportional(PhoneMeiza[162], 1);

    PhoneMeiza[163] = TextDrawCreate(584.000, 373.000, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[163], 8.000, 6.000);
    TextDrawAlignment(PhoneMeiza[163], 1);
    TextDrawColor(PhoneMeiza[163], -1);
    TextDrawSetShadow(PhoneMeiza[163], 0);
    TextDrawSetOutline(PhoneMeiza[163], 0);
    TextDrawBackgroundColor(PhoneMeiza[163], 255);
    TextDrawFont(PhoneMeiza[163], 4);
    TextDrawSetProportional(PhoneMeiza[163], 1);

    PhoneMeiza[164] = TextDrawCreate(551.500, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[164], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[164], 1);
    TextDrawColor(PhoneMeiza[164], -1);
    TextDrawSetShadow(PhoneMeiza[164], 0);
    TextDrawSetOutline(PhoneMeiza[164], 0);
    TextDrawBackgroundColor(PhoneMeiza[164], 255);
    TextDrawFont(PhoneMeiza[164], 4);
    TextDrawSetProportional(PhoneMeiza[164], 1);

    PhoneMeiza[165] = TextDrawCreate(564.499, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[165], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[165], 1);
    TextDrawColor(PhoneMeiza[165], -1);
    TextDrawSetShadow(PhoneMeiza[165], 0);
    TextDrawSetOutline(PhoneMeiza[165], 0);
    TextDrawBackgroundColor(PhoneMeiza[165], 255);
    TextDrawFont(PhoneMeiza[165], 4);
    TextDrawSetProportional(PhoneMeiza[165], 1);

    PhoneMeiza[166] = TextDrawCreate(551.500, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[166], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[166], 1);
    TextDrawColor(PhoneMeiza[166], -1);
    TextDrawSetShadow(PhoneMeiza[166], 0);
    TextDrawSetOutline(PhoneMeiza[166], 0);
    TextDrawBackgroundColor(PhoneMeiza[166], 255);
    TextDrawFont(PhoneMeiza[166], 4);
    TextDrawSetProportional(PhoneMeiza[166], 1);

    PhoneMeiza[167] = TextDrawCreate(564.499, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[167], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[167], 1);
    TextDrawColor(PhoneMeiza[167], -1);
    TextDrawSetShadow(PhoneMeiza[167], 0);
    TextDrawSetOutline(PhoneMeiza[167], 0);
    TextDrawBackgroundColor(PhoneMeiza[167], 255);
    TextDrawFont(PhoneMeiza[167], 4);
    TextDrawSetProportional(PhoneMeiza[167], 1);

    PhoneMeiza[168] = TextDrawCreate(556.500, 197.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[168], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[168], 1);
    TextDrawColor(PhoneMeiza[168], -1);
    TextDrawSetShadow(PhoneMeiza[168], 0);
    TextDrawSetOutline(PhoneMeiza[168], 0);
    TextDrawBackgroundColor(PhoneMeiza[168], 255);
    TextDrawFont(PhoneMeiza[168], 4);
    TextDrawSetProportional(PhoneMeiza[168], 1);

    PhoneMeiza[169] = TextDrawCreate(553.000, 198.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[169], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[169], 1);
    TextDrawColor(PhoneMeiza[169], -1);
    TextDrawSetShadow(PhoneMeiza[169], 0);
    TextDrawSetOutline(PhoneMeiza[169], 0);
    TextDrawBackgroundColor(PhoneMeiza[169], 255);
    TextDrawFont(PhoneMeiza[169], 4);
    TextDrawSetProportional(PhoneMeiza[169], 1);

    PhoneMeiza[170] = TextDrawCreate(553.000, 197.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[170], 19.000, 22.000);
    TextDrawAlignment(PhoneMeiza[170], 1);
    TextDrawColor(PhoneMeiza[170], 0);
    TextDrawSetShadow(PhoneMeiza[170], 0);
    TextDrawSetOutline(PhoneMeiza[170], 0);
    TextDrawBackgroundColor(PhoneMeiza[170], 255);
    TextDrawFont(PhoneMeiza[170], 4);
    TextDrawSetProportional(PhoneMeiza[170], 1);
    TextDrawSetSelectable(PhoneMeiza[170], 1);

    PhoneMeiza[171] = TextDrawCreate(577.000, 367.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[171], 19.000, 22.000);
    TextDrawAlignment(PhoneMeiza[171], 1);
    TextDrawColor(PhoneMeiza[171], 0);
    TextDrawSetShadow(PhoneMeiza[171], 0);
    TextDrawSetOutline(PhoneMeiza[171], 0);
    TextDrawBackgroundColor(PhoneMeiza[171], 255);
    TextDrawFont(PhoneMeiza[171], 4);
    TextDrawSetProportional(PhoneMeiza[171], 1);
    TextDrawSetSelectable(PhoneMeiza[171], 1);

    PhoneMeiza[172] = TextDrawCreate(558.000, 203.000, "HUD:radar_airYard");
    TextDrawTextSize(PhoneMeiza[172], 9.000, 9.000);
    TextDrawAlignment(PhoneMeiza[172], 1);
    TextDrawColor(PhoneMeiza[172], -1);
    TextDrawSetShadow(PhoneMeiza[172], 0);
    TextDrawSetOutline(PhoneMeiza[172], 0);
    TextDrawBackgroundColor(PhoneMeiza[172], 255);
    TextDrawFont(PhoneMeiza[172], 4);
    TextDrawSetProportional(PhoneMeiza[172], 1);

    PhoneMeiza[173] = TextDrawCreate(562.500, 220.000, "Settings");
    TextDrawLetterSize(PhoneMeiza[173], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[173], 2);
    TextDrawColor(PhoneMeiza[173], -1);
    TextDrawSetShadow(PhoneMeiza[173], 1);
    TextDrawSetOutline(PhoneMeiza[173], 1);
    TextDrawBackgroundColor(PhoneMeiza[173], 0);
    TextDrawFont(PhoneMeiza[173], 1);
    TextDrawSetProportional(PhoneMeiza[173], 1);

    PhoneMeiza[174] = TextDrawCreate(574.500, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[174], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[174], 1);
    TextDrawColor(PhoneMeiza[174], -7601921);
    TextDrawSetShadow(PhoneMeiza[174], 0);
    TextDrawSetOutline(PhoneMeiza[174], 0);
    TextDrawBackgroundColor(PhoneMeiza[174], 255);
    TextDrawFont(PhoneMeiza[174], 4);
    TextDrawSetProportional(PhoneMeiza[174], 1);

    PhoneMeiza[175] = TextDrawCreate(587.499, 195.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[175], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[175], 1);
    TextDrawColor(PhoneMeiza[175], -7601921);
    TextDrawSetShadow(PhoneMeiza[175], 0);
    TextDrawSetOutline(PhoneMeiza[175], 0);
    TextDrawBackgroundColor(PhoneMeiza[175], 255);
    TextDrawFont(PhoneMeiza[175], 4);
    TextDrawSetProportional(PhoneMeiza[175], 1);

    PhoneMeiza[176] = TextDrawCreate(574.500, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[176], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[176], 1);
    TextDrawColor(PhoneMeiza[176], -7601921);
    TextDrawSetShadow(PhoneMeiza[176], 0);
    TextDrawSetOutline(PhoneMeiza[176], 0);
    TextDrawBackgroundColor(PhoneMeiza[176], 255);
    TextDrawFont(PhoneMeiza[176], 4);
    TextDrawSetProportional(PhoneMeiza[176], 1);

    PhoneMeiza[177] = TextDrawCreate(587.499, 209.078, "LD_BEAT:chit");
    TextDrawTextSize(PhoneMeiza[177], 9.000, 11.000);
    TextDrawAlignment(PhoneMeiza[177], 1);
    TextDrawColor(PhoneMeiza[177], -7601921);
    TextDrawSetShadow(PhoneMeiza[177], 0);
    TextDrawSetOutline(PhoneMeiza[177], 0);
    TextDrawBackgroundColor(PhoneMeiza[177], 255);
    TextDrawFont(PhoneMeiza[177], 4);
    TextDrawSetProportional(PhoneMeiza[177], 1);

    PhoneMeiza[178] = TextDrawCreate(579.500, 197.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[178], 12.000, 21.500);
    TextDrawAlignment(PhoneMeiza[178], 1);
    TextDrawColor(PhoneMeiza[178], -7601921);
    TextDrawSetShadow(PhoneMeiza[178], 0);
    TextDrawSetOutline(PhoneMeiza[178], 0);
    TextDrawBackgroundColor(PhoneMeiza[178], 255);
    TextDrawFont(PhoneMeiza[178], 4);
    TextDrawSetProportional(PhoneMeiza[178], 1);

    PhoneMeiza[179] = TextDrawCreate(576.000, 199.078, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[179], 19.000, 15.500);
    TextDrawAlignment(PhoneMeiza[179], 1);
    TextDrawColor(PhoneMeiza[179], -7601921);
    TextDrawSetShadow(PhoneMeiza[179], 0);
    TextDrawSetOutline(PhoneMeiza[179], 0);
    TextDrawBackgroundColor(PhoneMeiza[179], 255);
    TextDrawFont(PhoneMeiza[179], 4);
    TextDrawSetProportional(PhoneMeiza[179], 1);

    PhoneMeiza[180] = TextDrawCreate(583.000, 200.000, "Y");
    TextDrawLetterSize(PhoneMeiza[180], 0.209, 1.598);
    TextDrawAlignment(PhoneMeiza[180], 1);
    TextDrawColor(PhoneMeiza[180], -1);
    TextDrawSetShadow(PhoneMeiza[180], 0);
    TextDrawSetOutline(PhoneMeiza[180], 0);
    TextDrawBackgroundColor(PhoneMeiza[180], 150);
    TextDrawFont(PhoneMeiza[180], 1);
    TextDrawSetProportional(PhoneMeiza[180], 1);

    PhoneMeiza[181] = TextDrawCreate(585.500, 220.000, "Yellow");
    TextDrawLetterSize(PhoneMeiza[181], 0.119, 0.597);
    TextDrawAlignment(PhoneMeiza[181], 2);
    TextDrawColor(PhoneMeiza[181], -1);
    TextDrawSetShadow(PhoneMeiza[181], 1);
    TextDrawSetOutline(PhoneMeiza[181], 1);
    TextDrawBackgroundColor(PhoneMeiza[181], 0);
    TextDrawFont(PhoneMeiza[181], 1);
    TextDrawSetProportional(PhoneMeiza[181], 1);

    PhoneMeiza[182] = TextDrawCreate(576.000, 197.000, "LD_BUM:blkdot");
    TextDrawTextSize(PhoneMeiza[182], 19.000, 22.000);
    TextDrawAlignment(PhoneMeiza[182], 1);
    TextDrawColor(PhoneMeiza[182], 0);
    TextDrawSetShadow(PhoneMeiza[182], 0);
    TextDrawSetOutline(PhoneMeiza[182], 0);
    TextDrawBackgroundColor(PhoneMeiza[182], 255);
    TextDrawFont(PhoneMeiza[182], 4);
    TextDrawSetProportional(PhoneMeiza[182], 1);
    TextDrawSetSelectable(PhoneMeiza[182], 1);
    TextDrawSetSelectable(PhoneMeiza[134],1);
    TextDrawSetSelectable(PhoneMeiza[135],1);
    TextDrawSetSelectable(PhoneMeiza[136],1);
    TextDrawSetSelectable(PhoneMeiza[137],1);
    TextDrawSetSelectable(PhoneMeiza[138],1);
    TextDrawSetSelectable(PhoneMeiza[139],1);
    TextDrawSetSelectable(PhoneMeiza[140],1);
    TextDrawSetSelectable(PhoneMeiza[141],1);
    TextDrawSetSelectable(PhoneMeiza[148],1);
    TextDrawSetSelectable(PhoneMeiza[170],1);
    TextDrawSetSelectable(PhoneMeiza[171],1);
    TextDrawSetSelectable(PhoneMeiza[182],1);
    PhoneDeviceReady=true;
    print("[PHONE DEVICE] 183 TextDraws loaded from tdphone layout.");
    return 1;
}

stock PhoneDevice_AppTexture(appid, texture[], length)
{
    switch(appid)
    {
        case PUI_MAIN_AIRDROP: format(texture,length,"HUD:radar_airYard");
        case PUI_MAIN_SERVICE: format(texture,length,"HUD:radar_fire");
        case PUI_MAIN_DANA: format(texture,length,"HUD:radar_cash");
        case PUI_MAIN_TWITTER: format(texture,length,"HUD:radar_centre");
        case PUI_MAIN_GOJEK: format(texture,length,"HUD:radar_truck");
        case PUI_MAIN_GPS: format(texture,length,"HUD:radar_waypoint");
        case PUI_MAIN_SETTINGS: format(texture,length,"HUD:radar_modGarage");
        case PUI_MAIN_YELLOW: format(texture,length,"HUD:radar_qmark");
        case PUI_MAIN_CALL: format(texture,length,"HUD:radar_girlfriend");
        case PUI_MAIN_CONTACTS: format(texture,length,"HUD:radar_barbers");
        case PUI_MAIN_SMS: format(texture,length,"HUD:radar_dateDisco");
        case PUI_MAIN_SELFIE: format(texture,length,"HUD:radar_tshirt");
        case PUI_MAIN_STORE: format(texture,length,"HUD:radar_saveGame");
        case PUI_MAIN_INVOICE: format(texture,length,"HUD:radar_propertyG");
        case PUI_MAIN_MYTAX: format(texture,length,"HUD:radar_school");
        case PUI_MAIN_MYFACTION: format(texture,length,"HUD:radar_triads");
        case PUI_MAIN_NEWS: format(texture,length,"HUD:radar_diner");
        case PUI_MAIN_FISHING: format(texture,length,"HUD:radar_boatyard");
        case PUI_MAIN_SHARELOC: format(texture,length,"HUD:radar_flag");
        default: format(texture,length,"HUD:radar_qmark");
    }
    return 1;
}

stock PhoneDevice_CreatePlayer(playerid)
{
    if(PhoneDevicePlayerCreated[playerid]) return 1;
    new Float:iconX[20]={500.0,527.0,554.0,581.0,500.0,527.0,554.0,581.0,500.0,527.0,554.0,581.0,500.0,527.0,554.0,581.0,500.0,527.0,554.0,581.0};
    new Float:iconY[20]={155.0,155.0,155.0,155.0,197.0,197.0,197.0,197.0,239.0,239.0,239.0,239.0,281.0,281.0,281.0,281.0,323.0,323.0,323.0,323.0};
    for(new i;i<20;i++)
    {
        PhoneDeviceAppIcon[playerid][i]=CreatePlayerTextDraw(playerid,iconX[i],iconY[i],"HUD:radar_qmark");
        PlayerTextDrawTextSize(playerid,PhoneDeviceAppIcon[playerid][i],18.0,18.0);
        PlayerTextDrawAlignment(playerid,PhoneDeviceAppIcon[playerid][i],1);
        PlayerTextDrawColor(playerid,PhoneDeviceAppIcon[playerid][i],0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid,PhoneDeviceAppIcon[playerid][i],0);
        PlayerTextDrawSetOutline(playerid,PhoneDeviceAppIcon[playerid][i],0);
        PlayerTextDrawBackgroundColor(playerid,PhoneDeviceAppIcon[playerid][i],0x00000000);
        PlayerTextDrawFont(playerid,PhoneDeviceAppIcon[playerid][i],4);
        PlayerTextDrawSetProportional(playerid,PhoneDeviceAppIcon[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,PhoneDeviceAppIcon[playerid][i],1);

        PhoneDeviceAppLabel[playerid][i]=CreatePlayerTextDraw(playerid,iconX[i]+9.0,iconY[i]+19.0,"");
        PlayerTextDrawAlignment(playerid,PhoneDeviceAppLabel[playerid][i],2);
        PlayerTextDrawFont(playerid,PhoneDeviceAppLabel[playerid][i],1);
        PlayerTextDrawLetterSize(playerid,PhoneDeviceAppLabel[playerid][i],0.105,0.42);
        PlayerTextDrawColor(playerid,PhoneDeviceAppLabel[playerid][i],0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid,PhoneDeviceAppLabel[playerid][i],1);
        PlayerTextDrawSetOutline(playerid,PhoneDeviceAppLabel[playerid][i],1);
        PlayerTextDrawBackgroundColor(playerid,PhoneDeviceAppLabel[playerid][i],0x00000000);
        PlayerTextDrawSetProportional(playerid,PhoneDeviceAppLabel[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,PhoneDeviceAppLabel[playerid][i],0);
    }
    PhoneDevicePlayerCreated[playerid]=true;
    return 1;
}

stock PhoneDevice_Render(playerid)
{
    if(!PhoneDeviceReady) PhoneDevice_Init();
    PhoneDevice_CreatePlayer(playerid);

    // Replace the previous repeated artwork with one unique sprite per app.
    for(new i=27;i<=122;i++) TextDrawHideForPlayer(playerid,PhoneMeiza[i]);
    for(new i=134;i<183;i++)
    {
        TextDrawHideForPlayer(playerid,PhoneMeiza[i]);
        TextDrawSetSelectable(PhoneMeiza[i],0);
    }
    TextDrawSetSelectable(PhoneMeiza[133],1);

    for(new i;i<20;i++)
    {
        if(i<PhoneUIAppCount[playerid])
        {
            new texture[40],appid=PhoneUIAppMap[playerid][i];
            PhoneDevice_AppTexture(appid,texture,sizeof(texture));
            PlayerTextDrawSetString(playerid,PhoneDeviceAppIcon[playerid][i],texture);
            PlayerTextDrawColor(playerid,PhoneDeviceAppIcon[playerid][i],
                pData[playerid][pUsePhone]?0xFFFFFFFF:0x7F8790AA);
            PlayerTextDrawSetString(playerid,PhoneDeviceAppLabel[playerid][i],PhoneUIAppLabel[playerid][i]);
            PlayerTextDrawShow(playerid,PhoneDeviceAppIcon[playerid][i]);
            PlayerTextDrawShow(playerid,PhoneDeviceAppLabel[playerid][i]);
        }
        else
        {
            PlayerTextDrawHide(playerid,PhoneDeviceAppIcon[playerid][i]);
            PlayerTextDrawHide(playerid,PhoneDeviceAppLabel[playerid][i]);
        }
    }
    PhoneUIMainOpen[playerid]=true;
    PhoneDeviceVisible[playerid]=true;
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}

stock PhoneDevice_Show(playerid)
{
    if(!PhoneDeviceReady) PhoneDevice_Init();
    if(!IsPlayerAttachedObjectSlotUsed(playerid,9))
    {
        SetPlayerAttachedObject(playerid,9,18871,5,0.056,0.039,-0.015,-18.100,-108.600,93.000,1.0,1.0,1.0);
        PhoneDeviceAttached[playerid]=true;
    }
    PhoneDevicePowerLastTick[playerid]=0;
    PhoneDevicePowerTapCount[playerid]=0;
    ApplyAnimation(playerid,"CASINO","cards_loop",4.1,0,0,0,1,0,1);
    ARHUD_Hide(playerid);
    for(new i;i<183;i++) TextDrawShowForPlayer(playerid,PhoneMeiza[i]);
    return PhoneDevice_Render(playerid);
}

stock PhoneDevice_Hide(playerid)
{
    if(!PhoneDeviceVisible[playerid]) return 0;
    for(new i;i<183;i++) TextDrawHideForPlayer(playerid,PhoneMeiza[i]);
    for(new i;i<20;i++)
    {
        PlayerTextDrawHide(playerid,PhoneDeviceAppIcon[playerid][i]);
        PlayerTextDrawHide(playerid,PhoneDeviceAppLabel[playerid][i]);
    }
    CancelSelectTextDraw(playerid);
    if(PhoneDeviceAttached[playerid] && IsPlayerAttachedObjectSlotUsed(playerid,9))
        RemovePlayerAttachedObject(playerid,9);
    PhoneDeviceAttached[playerid]=false;
    if(pData[playerid][IsLoggedIn] && pData[playerid][pHBEMode]>0)
    {
        ARHUD_Show(playerid);
        if(GetPlayerState(playerid)==PLAYER_STATE_DRIVER) ARHUD_ShowSpeed(playerid);
    }
    ClearAnimations(playerid);
    ApplyAnimation(playerid,"BD_FIRE","BD_Fire1",4.1,0,1,1,1,1,1);
    PhoneDeviceVisible[playerid]=false;
    PhoneUIMainOpen[playerid]=false;
    return 1;
}

stock PhoneDevice_HandleClick(playerid,Text:clickedid)
{
    if(!PhoneDeviceVisible[playerid]) return 0;
    if(clickedid==PhoneMeiza[133])
    {
        new tick=GetTickCount();
        if(PhoneDevicePowerLastTick[playerid]==0 ||
            tick<PhoneDevicePowerLastTick[playerid] ||
            tick-PhoneDevicePowerLastTick[playerid]>3000)
            PhoneDevicePowerTapCount[playerid]=0;

        PhoneDevicePowerLastTick[playerid]=tick;
        PhoneDevicePowerTapCount[playerid]++;
        if(PhoneDevicePowerTapCount[playerid]<5)
        {
            new powerMessage[104];
            format(powerMessage,sizeof(powerMessage),
                "Power: %d/5 ketukan. Ketuk tombol Power lima kali untuk mengubah status.",
                PhoneDevicePowerTapCount[playerid]);
            SendClientMessageEx(playerid,COLOR_WHITEP,powerMessage);
            return 1;
        }

        PhoneDevicePowerTapCount[playerid]=0;
        PhoneDevicePowerLastTick[playerid]=0;
        pData[playerid][pUsePhone]=!pData[playerid][pUsePhone];
        if(pData[playerid][pUsePhone])
            Info(playerid,"Ponsel berhasil dinyalakan.");
        else
            Info(playerid,"Ponsel dimatikan. Pengaturan tetap bisa dibuka untuk menyalakan kembali.");

        return PhoneDevice_Render(playerid);
    }
    return 0;
}

stock PhoneDevice_Reset(playerid)
{
    if(PhoneDeviceVisible[playerid]) PhoneDevice_Hide(playerid);
    if(PhoneDevicePlayerCreated[playerid])
    {
        for(new i;i<20;i++)
        {
            PlayerTextDrawDestroy(playerid,PhoneDeviceAppIcon[playerid][i]);
            PlayerTextDrawDestroy(playerid,PhoneDeviceAppLabel[playerid][i]);
        }
    }
    PhoneDevicePlayerCreated[playerid]=false;
    PhoneDeviceVisible[playerid]=false;
    PhoneUIMainOpen[playerid]=false;
    PhoneUIMainPage[playerid]=0;
    PhoneDeviceAttached[playerid]=false;
    PhoneDevicePowerLastTick[playerid]=0;
    PhoneDevicePowerTapCount[playerid]=0;
    return 1;
}

stock PhoneDevice_HandlePlayerClick(playerid,PlayerText:clicked)
{
    if(!PhoneDeviceVisible[playerid]) return 0;
    for(new i;i<20;i++)
    {
        if(clicked==PhoneDeviceAppIcon[playerid][i])
        {
            if(i>=PhoneUIAppCount[playerid]) return 1;
            return PhoneUI_HandleDialog(playerid,PHONE_UI_MAIN,1,i,"");
        }
    }
    return 0;
}

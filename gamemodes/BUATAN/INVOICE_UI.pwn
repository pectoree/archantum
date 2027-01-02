// Archantum invoice detail card. Actions route to existing faction invoice procedures.
new PlayerText:InvoiceUI_TD[MAX_PLAYERS][66];
new bool:InvoiceUI_Created[MAX_PLAYERS],bool:InvoiceUI_OpenState[MAX_PLAYERS];
new InvoiceUI_CurrentId[MAX_PLAYERS],InvoiceUI_CurrentStatus[MAX_PLAYERS],InvoiceUI_Amount[MAX_PLAYERS];
new InvoiceUI_Employee[MAX_PLAYERS][48],InvoiceUI_Faction[MAX_PLAYERS][48];
new InvoiceUI_Service[MAX_PLAYERS][64],InvoiceUI_CreatedAt[MAX_PLAYERS][32];

forward InvoiceUI_OnLoad(playerid,playerdbid,invoiceid);

stock InvoiceUI_Create(playerid)
{
    if(InvoiceUI_Created[playerid]) return 1;
    InvoiceUI_TD[playerid][0] = CreatePlayerTextDraw(playerid, 224.000, 87.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][0], 188.000, 308.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][0], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][0], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][0], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][0], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][0], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][0], 1);

    InvoiceUI_TD[playerid][1] = CreatePlayerTextDraw(playerid, 225.000, 88.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][1], 186.000, 306.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][1], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][1], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][1], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][1], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][1], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][1], 1);

    InvoiceUI_TD[playerid][2] = CreatePlayerTextDraw(playerid, 230.000, 94.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][2], 14.000, 18.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][2], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][2], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][2], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][2], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][2], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][2], 1);

    InvoiceUI_TD[playerid][3] = CreatePlayerTextDraw(playerid, 232.000, 97.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][3], 10.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][3], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][3], 336860415);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][3], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][3], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][3], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][3], 1);

    InvoiceUI_TD[playerid][4] = CreatePlayerTextDraw(playerid, 232.000, 101.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][4], 10.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][4], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][4], 336860415);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][4], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][4], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][4], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][4], 1);

    InvoiceUI_TD[playerid][5] = CreatePlayerTextDraw(playerid, 232.000, 105.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][5], 10.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][5], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][5], 336860415);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][5], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][5], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][5], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][5], 1);

    InvoiceUI_TD[playerid][6] = CreatePlayerTextDraw(playerid, 248.000, 96.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][6], 1.000, 14.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][6], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][6], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][6], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][6], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][6], 1);

    InvoiceUI_TD[playerid][7] = CreatePlayerTextDraw(playerid, 254.000, 97.000, "INVOICE");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][7], 0.200, 1.199);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][7], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][7], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][7], 4);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][7], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][7], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][7], 1);

    InvoiceUI_TD[playerid][8] = CreatePlayerTextDraw(playerid, 230.000, 123.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][8], 176.000, 1.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][8], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][8], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][8], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][8], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][8], 1);

    InvoiceUI_TD[playerid][9] = CreatePlayerTextDraw(playerid, 232.000, 128.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][9], 32.000, 36.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][9], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][9], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][9], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][9], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][9], 1);

    InvoiceUI_TD[playerid][10] = CreatePlayerTextDraw(playerid, 233.000, 129.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][10], 30.000, 34.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][10], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][10], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][10], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][10], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][10], 1);

    InvoiceUI_TD[playerid][11] = CreatePlayerTextDraw(playerid, 241.000, 144.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][11], 14.000, 10.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][11], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][11], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][11], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][11], 1);

    InvoiceUI_TD[playerid][12] = CreatePlayerTextDraw(playerid, 245.000, 138.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][12], 6.000, 7.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][12], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][12], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][12], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][12], 1);

    InvoiceUI_TD[playerid][13] = CreatePlayerTextDraw(playerid, 264.000, 131.000, "FROM");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][13], 0.170, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][13], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][13], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][13], 4);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][13], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][13], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][13], 1);

    InvoiceUI_TD[playerid][14] = CreatePlayerTextDraw(playerid, 370.000, 131.000, "BILL ID");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][14], 0.170, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][14], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][14], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][14], 4);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][14], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][14], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][14], 1);

    InvoiceUI_TD[playerid][15] = CreatePlayerTextDraw(playerid, 230.000, 174.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][15], 176.000, 30.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][15], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][15], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][15], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][15], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][15], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][15], 1);

    InvoiceUI_TD[playerid][16] = CreatePlayerTextDraw(playerid, 231.000, 175.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][16], 174.000, 28.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][16], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][16], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][16], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][16], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][16], 1);

    InvoiceUI_TD[playerid][17] = CreatePlayerTextDraw(playerid, 235.000, 178.000, "STATUS");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][17], 0.119, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][17], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][17], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][17], 4);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][17], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][17], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][17], 1);

    InvoiceUI_TD[playerid][18] = CreatePlayerTextDraw(playerid, 235.000, 188.000, "UNPAID");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][18], 0.209, 1.199);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][18], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][18], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][18], 2);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][18], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][18], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][18], 1);

    InvoiceUI_TD[playerid][19] = CreatePlayerTextDraw(playerid, 360.000, 178.000, "DUE AMMOUNT");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][19], 0.119, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][19], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][19], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][19], 4);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][19], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][19], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][19], 1);

    InvoiceUI_TD[playerid][20] = CreatePlayerTextDraw(playerid, 236.000, 219.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][20], 15.000, 18.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][20], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][20], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][20], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][20], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][20], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][20], 1);

    InvoiceUI_TD[playerid][21] = CreatePlayerTextDraw(playerid, 235.000, 222.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][21], 17.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][21], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][21], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][21], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][21], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][21], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][21], 1);

    InvoiceUI_TD[playerid][22] = CreatePlayerTextDraw(playerid, 239.000, 217.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][22], 3.000, 5.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][22], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][22], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][22], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][22], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][22], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][22], 1);

    InvoiceUI_TD[playerid][23] = CreatePlayerTextDraw(playerid, 245.000, 217.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][23], 3.000, 5.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][23], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][23], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][23], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][23], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][23], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][23], 1);

    InvoiceUI_TD[playerid][24] = CreatePlayerTextDraw(playerid, 238.000, 226.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][24], 3.000, 4.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][24], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][24], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][24], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][24], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][24], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][24], 1);

    InvoiceUI_TD[playerid][25] = CreatePlayerTextDraw(playerid, 242.000, 226.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][25], 3.000, 4.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][25], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][25], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][25], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][25], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][25], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][25], 1);

    InvoiceUI_TD[playerid][26] = CreatePlayerTextDraw(playerid, 246.000, 226.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][26], 3.000, 4.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][26], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][26], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][26], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][26], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][26], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][26], 1);

    InvoiceUI_TD[playerid][27] = CreatePlayerTextDraw(playerid, 238.000, 231.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][27], 3.000, 4.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][27], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][27], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][27], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][27], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][27], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][27], 1);

    InvoiceUI_TD[playerid][28] = CreatePlayerTextDraw(playerid, 242.000, 231.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][28], 3.000, 4.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][28], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][28], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][28], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][28], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][28], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][28], 1);

    InvoiceUI_TD[playerid][29] = CreatePlayerTextDraw(playerid, 246.000, 231.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][29], 3.000, 4.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][29], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][29], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][29], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][29], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][29], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][29], 1);

    InvoiceUI_TD[playerid][30] = CreatePlayerTextDraw(playerid, 255.000, 217.000, "DATE ISSUED");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][30], 0.128, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][30], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][30], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][30], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][30], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][30], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][30], 1);

    InvoiceUI_TD[playerid][31] = CreatePlayerTextDraw(playerid, 330.000, 214.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][31], 1.000, 30.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][31], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][31], 623191551);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][31], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][31], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][31], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][31], 1);

    InvoiceUI_TD[playerid][32] = CreatePlayerTextDraw(playerid, 345.000, 217.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][32], 14.000, 10.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][32], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][32], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][32], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][32], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][32], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][32], 1);

    InvoiceUI_TD[playerid][33] = CreatePlayerTextDraw(playerid, 347.000, 218.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][33], 14.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][33], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][33], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][33], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][33], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][33], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][33], 1);

    InvoiceUI_TD[playerid][34] = CreatePlayerTextDraw(playerid, 346.000, 224.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][34], 2.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][34], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][34], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][34], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][34], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][34], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][34], 1);

    InvoiceUI_TD[playerid][35] = CreatePlayerTextDraw(playerid, 366.000, 217.000, "PAYMENT");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][35], 0.128, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][35], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][35], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][35], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][35], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][35], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][35], 1);

    InvoiceUI_TD[playerid][36] = CreatePlayerTextDraw(playerid, 367.000, 232.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][36], 26.000, 11.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][36], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][36], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][36], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][36], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][36], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][36], 1);

    InvoiceUI_TD[playerid][37] = CreatePlayerTextDraw(playerid, 360.000, 229.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][37], 12.000, 17.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][37], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][37], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][37], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][37], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][37], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][37], 1);

    InvoiceUI_TD[playerid][38] = CreatePlayerTextDraw(playerid, 387.000, 229.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][38], 12.000, 17.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][38], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][38], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][38], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][38], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][38], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][38], 1);

    InvoiceUI_TD[playerid][39] = CreatePlayerTextDraw(playerid, 373.000, 233.000, "BANK");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][39], 0.128, 0.898);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][39], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][39], 255);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][39], 1);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][39], 16423679);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][39], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][39], 1);

    InvoiceUI_TD[playerid][40] = CreatePlayerTextDraw(playerid, 230.000, 268.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][40], 176.000, 1.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][40], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][40], 623191551);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][40], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][40], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][40], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][40], 1);

    InvoiceUI_TD[playerid][41] = CreatePlayerTextDraw(playerid, 238.000, 280.000, "AMMOUNT");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][41], 0.128, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][41], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][41], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][41], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][41], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][41], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][41], 1);

    InvoiceUI_TD[playerid][42] = CreatePlayerTextDraw(playerid, 399.000, 280.000, "TAX");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][42], 0.128, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][42], 3);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][42], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][42], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][42], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][42], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][42], 1);

    InvoiceUI_TD[playerid][43] = CreatePlayerTextDraw(playerid, 230.000, 314.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][43], 176.000, 1.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][43], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][43], 623191551);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][43], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][43], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][43], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][43], 1);

    InvoiceUI_TD[playerid][44] = CreatePlayerTextDraw(playerid, 238.000, 322.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][44], 9.000, 12.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][44], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][44], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][44], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][44], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][44], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][44], 1);

    InvoiceUI_TD[playerid][45] = CreatePlayerTextDraw(playerid, 239.000, 324.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][45], 7.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][45], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][45], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][45], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][45], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][45], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][45], 1);

    InvoiceUI_TD[playerid][46] = CreatePlayerTextDraw(playerid, 239.000, 327.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][46], 7.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][46], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][46], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][46], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][46], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][46], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][46], 1);

    InvoiceUI_TD[playerid][47] = CreatePlayerTextDraw(playerid, 239.000, 330.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][47], 7.000, 2.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][47], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][47], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][47], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][47], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][47], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][47], 1);

    InvoiceUI_TD[playerid][48] = CreatePlayerTextDraw(playerid, 242.000, 338.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][48], 1.000, 16.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][48], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][48], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][48], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][48], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][48], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][48], 1);

    InvoiceUI_TD[playerid][49] = CreatePlayerTextDraw(playerid, 243.000, 338.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][49], 162.000, 16.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][49], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][49], 623191551);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][49], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][49], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][49], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][49], 1);

    InvoiceUI_TD[playerid][50] = CreatePlayerTextDraw(playerid, 251.000, 323.000, "DESCRIPTION");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][50], 0.128, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][50], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][50], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][50], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][50], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][50], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][50], 1);

    InvoiceUI_TD[playerid][51] = CreatePlayerTextDraw(playerid, 230.000, 365.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][51], 176.000, 1.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][51], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][51], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][51], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][51], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][51], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][51], 1);

    InvoiceUI_TD[playerid][52] = CreatePlayerTextDraw(playerid, 340.000, 372.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][52], 44.000, 16.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][52], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][52], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][52], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][52], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][52], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][52], 1);

    InvoiceUI_TD[playerid][53] = CreatePlayerTextDraw(playerid, 341.000, 373.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][53], 42.000, 14.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][53], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][53], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][53], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][53], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][53], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][53], 1);
    PlayerTextDrawSetSelectable(playerid, InvoiceUI_TD[playerid][53], 1);

    InvoiceUI_TD[playerid][54] = CreatePlayerTextDraw(playerid, 388.000, 372.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][54], 18.000, 16.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][54], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][54], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][54], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][54], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][54], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][54], 1);

    InvoiceUI_TD[playerid][55] = CreatePlayerTextDraw(playerid, 389.000, 373.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, InvoiceUI_TD[playerid][55], 16.000, 14.000);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][55], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][55], 421075455);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][55], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][55], 255);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][55], 4);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][55], 1);
    PlayerTextDrawSetSelectable(playerid, InvoiceUI_TD[playerid][55], 1);

    InvoiceUI_TD[playerid][56] = CreatePlayerTextDraw(playerid, 351.000, 375.000, "PAYBILL");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][56], 0.128, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][56], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][56], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][56], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][56], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][56], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][56], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][56], 1);

    InvoiceUI_TD[playerid][57] = CreatePlayerTextDraw(playerid, 395.000, 375.000, "X");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][57], 0.188, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][57], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][57], -602653441);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][57], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][57], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][57], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][57], 2);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][57], 1);

    InvoiceUI_TD[playerid][58] = CreatePlayerTextDraw(playerid, 264.000, 141.000, "Samba_Bee");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][58], 0.170, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][58], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][58], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][58], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][58], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][58], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][58], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][58], 1);

    InvoiceUI_TD[playerid][59] = CreatePlayerTextDraw(playerid, 264.000, 151.000, "(Kepolisian)");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][59], 0.170, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][59], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][59], -1448498689);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][59], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][59], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][59], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][59], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][59], 1);

    InvoiceUI_TD[playerid][60] = CreatePlayerTextDraw(playerid, 397.000, 144.000, "12");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][60], 0.230, 1.199);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][60], 3);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][60], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][60], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][60], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][60], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][60], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][60], 1);

    InvoiceUI_TD[playerid][61] = CreatePlayerTextDraw(playerid, 400.000, 188.000, "$5,000");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][61], 0.209, 1.199);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][61], 3);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][61], 16423679);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][61], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][61], 2);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][61], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][61], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][61], 1);

    InvoiceUI_TD[playerid][62] = CreatePlayerTextDraw(playerid, 255.000, 228.000, "25, Juli, 2026");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][62], 0.170, 0.999);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][62], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][62], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][62], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][62], 0);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][62], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][62], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][62], 1);

    InvoiceUI_TD[playerid][63] = CreatePlayerTextDraw(playerid, 238.000, 291.000, "$5,000");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][63], 0.250, 1.399);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][63], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][63], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][63], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][63], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][63], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][63], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][63], 1);

    InvoiceUI_TD[playerid][64] = CreatePlayerTextDraw(playerid, 400.000, 291.000, "$100");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][64], 0.250, 1.399);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][64], 3);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][64], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][64], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][64], 3);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][64], 421075455);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][64], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][64], 1);

    InvoiceUI_TD[playerid][65] = CreatePlayerTextDraw(playerid, 246.000, 342.000, "Jangan lupa bayar wokkk");
    PlayerTextDrawLetterSize(playerid, InvoiceUI_TD[playerid][65], 0.128, 0.799);
    PlayerTextDrawAlignment(playerid, InvoiceUI_TD[playerid][65], 1);
    PlayerTextDrawColor(playerid, InvoiceUI_TD[playerid][65], -1);
    PlayerTextDrawSetShadow(playerid, InvoiceUI_TD[playerid][65], 0);
    PlayerTextDrawSetOutline(playerid, InvoiceUI_TD[playerid][65], 1);
    PlayerTextDrawBackgroundColor(playerid, InvoiceUI_TD[playerid][65], 623191551);
    PlayerTextDrawFont(playerid, InvoiceUI_TD[playerid][65], 1);
    PlayerTextDrawSetProportional(playerid, InvoiceUI_TD[playerid][65], 1);
    PlayerTextDrawSetSelectable(playerid,InvoiceUI_TD[playerid][53],1);
    PlayerTextDrawSetSelectable(playerid,InvoiceUI_TD[playerid][55],1);
    InvoiceUI_Created[playerid]=true;
    return 1;
}
stock InvoiceUI_Show(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    // Keep the invoice card clear of the phone shell and the persistent HUD.
    if(PhoneDeviceVisible[playerid]) PhoneDevice_Hide(playerid);
    ARHUD_Hide(playerid);
    InvoiceUI_Create(playerid);
    for(new i;i<66;i++) PlayerTextDrawShow(playerid,InvoiceUI_TD[playerid][i]);
    InvoiceUI_OpenState[playerid]=true;
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}
stock InvoiceUI_Hide(playerid)
{
    if(InvoiceUI_Created[playerid])
        for(new i;i<66;i++) PlayerTextDrawHide(playerid,InvoiceUI_TD[playerid][i]);
    if(InvoiceUI_OpenState[playerid]) CancelSelectTextDraw(playerid);
    InvoiceUI_OpenState[playerid]=false;
    if(IsPlayerConnected(playerid)&&pData[playerid][IsLoggedIn]&&pData[playerid][pHBEMode]>0)
    {
        ARHUD_Show(playerid);
        if(GetPlayerState(playerid)==PLAYER_STATE_DRIVER) ARHUD_ShowSpeed(playerid);
    }
    return 1;
}
stock InvoiceUI_Open(playerid,invoiceid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    if(pData[playerid][pBankCardExpiry]<=gettime())
        return Error(playerid,"Arch Bank Card belum aktif.");
    InvoiceUI_CurrentId[playerid]=invoiceid;
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT i.id,i.amount,i.service,i.status,i.created_at,i.due_at,f.name AS faction_name,COALESCE(NULLIF(s.username,''),'Public Service System') AS employee FROM faction_invoices i JOIN factions f ON f.id=i.faction_id LEFT JOIN players s ON s.reg_id=i.sender_id WHERE i.id=%d AND i.receiver_id=%d LIMIT 1",
        invoiceid,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"InvoiceUI_OnLoad","ddd",playerid,pData[playerid][pID],invoiceid);
    return 1;
}
public InvoiceUI_OnLoad(playerid,playerdbid,invoiceid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||InvoiceUI_CurrentId[playerid]!=invoiceid) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Invoice tidak ditemukan atau bukan milik karakter kamu.");
    cache_get_value_name_int(0,"id",InvoiceUI_CurrentId[playerid]);
    cache_get_value_name_int(0,"amount",InvoiceUI_Amount[playerid]);
    cache_get_value_name_int(0,"status",InvoiceUI_CurrentStatus[playerid]);
    cache_get_value_name(0,"employee",InvoiceUI_Employee[playerid],48);
    cache_get_value_name(0,"faction_name",InvoiceUI_Faction[playerid],48);
    cache_get_value_name(0,"service",InvoiceUI_Service[playerid],64);
    cache_get_value_name(0,"created_at",InvoiceUI_CreatedAt[playerid],32);

    new idText[24],statusText[20],amountText[32],taxText[16],buttonText[16];
    format(idText,sizeof(idText),"#%d",InvoiceUI_CurrentId[playerid]);
    format(amountText,sizeof(amountText),"%s",FormatMoney(InvoiceUI_Amount[playerid]));
    format(taxText,sizeof(taxText),"N/A");
    switch(InvoiceUI_CurrentStatus[playerid])
    {
        case 0: { format(statusText,sizeof(statusText),"PENDING"); format(buttonText,sizeof(buttonText),"ACCEPT"); }
        case 1: { format(statusText,sizeof(statusText),"ACCEPTED"); format(buttonText,sizeof(buttonText),"PAY BILL"); }
        case 2: { format(statusText,sizeof(statusText),"PAID"); format(buttonText,sizeof(buttonText),"CLOSE"); }
        default:{ format(statusText,sizeof(statusText),"CANCELLED"); format(buttonText,sizeof(buttonText),"CLOSE"); }
    }
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][18],statusText);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][19],"TOTAL DUE");
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][39],"ARCH BANK");
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][42],"TAX");
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][56],buttonText);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][58],InvoiceUI_Employee[playerid]);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][59],InvoiceUI_Faction[playerid]);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][60],idText);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][61],amountText);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][62],InvoiceUI_CreatedAt[playerid]);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][63],amountText);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][64],taxText);
    PlayerTextDrawSetString(playerid,InvoiceUI_TD[playerid][65],InvoiceUI_Service[playerid]);
    return InvoiceUI_Show(playerid);
}
stock InvoiceUI_Act(playerid)
{
    if(!InvoiceUI_OpenState[playerid]) return 0;
    new invoiceid=InvoiceUI_CurrentId[playerid],query[256];
    new dbid=pData[playerid][pID];
    new status=InvoiceUI_CurrentStatus[playerid];
    InvoiceUI_Hide(playerid);
    if(status==0)
    {
        mysql_format(g_SQL,query,sizeof(query),
            "CALL Faction_AcceptInvoice(%d,%d)",dbid,invoiceid);
        mysql_tquery(g_SQL,query,"FactionCore_OnAcceptInvoice","dd",playerid,invoiceid);
        return 1;
    }
    if(status==1)
    {
        FC_PayId[playerid]=invoiceid;
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT amount FROM faction_invoices WHERE id=%d AND receiver_id=%d AND status=1 LIMIT 1",
            invoiceid,dbid);
        mysql_tquery(g_SQL,query,"FactionCore_OnPayConfirm","dd",playerid,invoiceid);
        return 1;
    }
    return 1;
}
stock InvoiceUI_HandleClick(playerid,PlayerText:clicked)
{
    if(!InvoiceUI_OpenState[playerid]) return 0;
    if(clicked==InvoiceUI_TD[playerid][55])
        return InvoiceUI_Hide(playerid);
    if(clicked==InvoiceUI_TD[playerid][53])
        return InvoiceUI_Act(playerid);
    return 0;
}
stock InvoiceUI_Disconnect(playerid)
{
    InvoiceUI_OpenState[playerid]=false;
    InvoiceUI_Created[playerid]=false;
    InvoiceUI_CurrentId[playerid]=0;
    InvoiceUI_CurrentStatus[playerid]=0;
    return 1;
}


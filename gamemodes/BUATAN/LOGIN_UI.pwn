// Modern Archantum login panel. TextDraw Login performs password verification.
#define LOGIN_UI_PASSWORD 0x7E41
new LoginUIPendingPassword[MAX_PLAYERS][65];
new PlayerText: ModernLogin[MAX_PLAYERS][40];
new bool:LoginUICreated[MAX_PLAYERS];

stock LoginUI_Create(playerid)
{
    if(LoginUICreated[playerid]) return 1;
    ModernLogin[playerid][0] = CreatePlayerTextDraw(playerid, -27.000, -14.000, "_");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][0], 668.000, 496.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][0], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][0], 110);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][0], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][0], 85);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][0], 5);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][0], 0);
    PlayerTextDrawSetPreviewModel(playerid, ModernLogin[playerid][0], 272);
    PlayerTextDrawSetPreviewRot(playerid, ModernLogin[playerid][0], 0.000, 0.000, 0.000, 0.099);
    PlayerTextDrawSetPreviewVehCol(playerid, ModernLogin[playerid][0], 0, 0);
    
    ModernLogin[playerid][1] = CreatePlayerTextDraw(playerid, 241.000, 143.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][1], 180.000, 129.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][1], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][1], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][1], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][1], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][1], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][1], 1);
    
    ModernLogin[playerid][2] = CreatePlayerTextDraw(playerid, 234.000, 121.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][2], 42.000, 44.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][2], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][2], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][2], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][2], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][2], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][2], 1);
    
    ModernLogin[playerid][3] = CreatePlayerTextDraw(playerid, 234.000, 251.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][3], 42.000, 44.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][3], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][3], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][3], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][3], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][3], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][3], 1);
    
    ModernLogin[playerid][4] = CreatePlayerTextDraw(playerid, 386.000, 121.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][4], 42.000, 44.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][4], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][4], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][4], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][4], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][4], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][4], 1);
    
    ModernLogin[playerid][5] = CreatePlayerTextDraw(playerid, 386.000, 251.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][5], 42.000, 44.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][5], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][5], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][5], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][5], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][5], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][5], 1);
    
    ModernLogin[playerid][6] = CreatePlayerTextDraw(playerid, 257.000, 128.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][6], 150.000, 160.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][6], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][6], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][6], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][6], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][6], 1);
    
    ModernLogin[playerid][7] = CreatePlayerTextDraw(playerid, 245.000, 148.000, "Account");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][7], 0.190, 0.899);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][7], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][7], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][7], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][7], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][7], 1);
    
    ModernLogin[playerid][8] = CreatePlayerTextDraw(playerid, 241.000, 160.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][8], 180.000, 1.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][8], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][8], 1887473919);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][8], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][8], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][8], 1);
    
    ModernLogin[playerid][9] = CreatePlayerTextDraw(playerid, 398.000, 130.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][9], 21.000, 23.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][9], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][9], -1550143489);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][9], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][9], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][9], 1);
    
    ModernLogin[playerid][10] = CreatePlayerTextDraw(playerid, 405.000, 133.000, "x");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][10], 0.329, 1.399);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][10], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][10], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][10], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][10], 1);
    PlayerTextDrawSetSelectable(playerid, ModernLogin[playerid][10], 1);
    
    ModernLogin[playerid][11] = CreatePlayerTextDraw(playerid, 248.000, 131.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][11], 15.000, 15.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][11], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][11], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][11], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][11], 1);
    
    ModernLogin[playerid][12] = CreatePlayerTextDraw(playerid, 245.000, 138.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][12], 22.000, 17.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][12], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][12], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][12], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][12], 1);
    
    ModernLogin[playerid][13] = CreatePlayerTextDraw(playerid, 247.000, 148.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][13], 36.000, 8.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][13], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][13], 673069055);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][13], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][13], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][13], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][13], 1);
    
    ModernLogin[playerid][14] = CreatePlayerTextDraw(playerid, 315.000, 138.000, "AzurePride");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][14], 0.220, 1.099);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][14], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][14], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][14], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][14], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][14], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][14], 1);
    
    ModernLogin[playerid][15] = CreatePlayerTextDraw(playerid, 365.000, 196.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][15], 14.000, 19.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][15], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][15], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][15], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][15], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][15], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][15], 1);
    
    ModernLogin[playerid][16] = CreatePlayerTextDraw(playerid, 297.000, 199.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][16], 75.000, 8.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][16], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][16], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][16], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][16], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][16], 1);
    
    ModernLogin[playerid][17] = CreatePlayerTextDraw(playerid, 290.000, 196.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][17], 14.000, 19.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][17], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][17], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][17], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][17], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][17], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][17], 1);
    
    ModernLogin[playerid][18] = CreatePlayerTextDraw(playerid, 297.000, 203.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][18], 75.000, 8.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][18], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][18], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][18], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][18], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][18], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][18], 1);
    
    ModernLogin[playerid][19] = CreatePlayerTextDraw(playerid, 365.000, 198.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][19], 14.000, 16.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][19], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][19], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][19], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][19], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][19], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][19], 1);
    
    ModernLogin[playerid][20] = CreatePlayerTextDraw(playerid, 290.000, 198.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][20], 14.000, 16.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][20], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][20], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][20], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][20], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][20], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][20], 1);
    
    ModernLogin[playerid][21] = CreatePlayerTextDraw(playerid, 290.000, 178.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][21], 14.000, 17.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][21], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][21], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][21], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][21], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][21], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][21], 1);
    
    ModernLogin[playerid][22] = CreatePlayerTextDraw(playerid, 297.000, 181.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][22], 75.000, 8.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][22], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][22], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][22], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][22], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][22], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][22], 1);
    
    ModernLogin[playerid][23] = CreatePlayerTextDraw(playerid, 365.000, 178.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][23], 14.000, 17.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][23], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][23], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][23], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][23], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][23], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][23], 1);
    
    ModernLogin[playerid][24] = CreatePlayerTextDraw(playerid, 297.000, 185.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][24], 75.000, 8.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][24], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][24], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][24], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][24], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][24], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][24], 1);
    
    ModernLogin[playerid][25] = CreatePlayerTextDraw(playerid, 365.000, 180.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][25], 14.000, 16.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][25], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][25], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][25], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][25], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][25], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][25], 1);
    
    ModernLogin[playerid][26] = CreatePlayerTextDraw(playerid, 290.000, 180.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][26], 14.000, 16.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][26], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][26], 1211993087);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][26], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][26], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][26], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][26], 1);
    
    ModernLogin[playerid][27] = CreatePlayerTextDraw(playerid, 296.000, 205.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][27], 5.000, 3.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][27], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][27], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][27], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][27], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][27], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][27], 1);
    
    ModernLogin[playerid][28] = CreatePlayerTextDraw(playerid, 296.000, 202.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][28], 1.000, 4.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][28], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][28], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][28], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][28], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][28], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][28], 1);
    
    ModernLogin[playerid][29] = CreatePlayerTextDraw(playerid, 300.000, 202.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][29], 1.000, 4.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][29], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][29], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][29], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][29], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][29], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][29], 1);
    
    ModernLogin[playerid][30] = CreatePlayerTextDraw(playerid, 296.000, 202.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][30], 5.000, 1.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][30], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][30], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][30], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][30], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][30], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][30], 1);
    
    ModernLogin[playerid][31] = CreatePlayerTextDraw(playerid, 295.000, 182.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][31], 6.000, 6.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][31], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][31], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][31], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][31], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][31], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][31], 1);
    
    ModernLogin[playerid][32] = CreatePlayerTextDraw(playerid, 294.000, 185.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][32], 8.000, 6.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][32], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][32], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][32], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][32], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][32], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][32], 1);
    
    ModernLogin[playerid][33] = CreatePlayerTextDraw(playerid, 306.000, 182.000, "username");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][33], 0.190, 0.899);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][33], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][33], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][33], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][33], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][33], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][33], 1);
    PlayerTextDrawSetSelectable(playerid, ModernLogin[playerid][33], 1);
    
    ModernLogin[playerid][34] = CreatePlayerTextDraw(playerid, 306.000, 200.000, "password");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][34], 0.190, 0.899);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][34], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][34], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][34], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][34], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][34], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][34], 1);
    PlayerTextDrawSetSelectable(playerid, ModernLogin[playerid][34], 1);
    
    ModernLogin[playerid][35] = CreatePlayerTextDraw(playerid, 311.000, 215.000, "forgot_your_password?");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][35], 0.129, 0.699);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][35], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][35], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][35], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][35], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][35], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][35], 1);
    PlayerTextDrawSetSelectable(playerid, ModernLogin[playerid][35], 1);
    
    ModernLogin[playerid][36] = CreatePlayerTextDraw(playerid, 297.000, 232.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][36], 16.000, 24.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][36], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][36], 2135155711);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][36], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][36], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][36], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][36], 1);
    
    ModernLogin[playerid][37] = CreatePlayerTextDraw(playerid, 305.000, 236.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][37], 54.000, 16.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][37], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][37], 2135155711);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][37], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][37], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][37], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][37], 1);
    
    ModernLogin[playerid][38] = CreatePlayerTextDraw(playerid, 352.000, 232.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, ModernLogin[playerid][38], 16.000, 24.000);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][38], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][38], 2135155711);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][38], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][38], 255);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][38], 4);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][38], 1);
    
    ModernLogin[playerid][39] = CreatePlayerTextDraw(playerid, 322.000, 238.000, "Login");
    PlayerTextDrawLetterSize(playerid, ModernLogin[playerid][39], 0.260, 1.099);
    PlayerTextDrawAlignment(playerid, ModernLogin[playerid][39], 1);
    PlayerTextDrawColor(playerid, ModernLogin[playerid][39], -1);
    PlayerTextDrawSetShadow(playerid, ModernLogin[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, ModernLogin[playerid][39], 0);
    PlayerTextDrawBackgroundColor(playerid, ModernLogin[playerid][39], 150);
    PlayerTextDrawFont(playerid, ModernLogin[playerid][39], 1);
    PlayerTextDrawSetProportional(playerid, ModernLogin[playerid][39], 1);
    PlayerTextDrawSetSelectable(playerid, ModernLogin[playerid][39], 1);
    LoginUICreated[playerid]=true;
    return 1;
}

stock LoginUI_Show(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(!LoginUICreated[playerid]) LoginUI_Create(playerid);
    PlayerTextDrawSetString(playerid, ModernLogin[playerid][14], "Archantum");
    PlayerTextDrawSetString(playerid, ModernLogin[playerid][33], pData[playerid][pName]);
    if(strlen(LoginUIPendingPassword[playerid])>0)
        PlayerTextDrawSetString(playerid, ModernLogin[playerid][34], "********");
    else
        PlayerTextDrawSetString(playerid, ModernLogin[playerid][34], "Tap to enter password");
    PlayerTextDrawSetString(playerid, ModernLogin[playerid][35], "Forgot password?");
    for(new i; i < 40; i++) PlayerTextDrawShow(playerid, ModernLogin[playerid][i]);
    SelectTextDraw(playerid, 0xD69E36FF);
    return 1;
}

stock LoginUI_Hide(playerid)
{
    if(LoginUICreated[playerid])
    {
        CancelSelectTextDraw(playerid);
        for(new i;i<40;i++) PlayerTextDrawDestroy(playerid,ModernLogin[playerid][i]);
        LoginUICreated[playerid]=false;
    }
    LoginUIPendingPassword[playerid][0]=EOS;
    return 1;
}
stock LoginUI_Reset(playerid)
{
    LoginUI_Hide(playerid);
    LoginUIPendingPassword[playerid][0]=EOS;
    return 1;
}
stock LoginUI_SetPassword(playerid,const password[])
{
    if(isnull(password)) return Error(playerid,"Password tidak boleh kosong.");
    if(strlen(password)>64) return Error(playerid,"Password terlalu panjang.");
    format(LoginUIPendingPassword[playerid],65,"%s",password);
    if(LoginUICreated[playerid])
        PlayerTextDrawSetString(playerid,ModernLogin[playerid][34],"********");
    return LoginUI_Show(playerid);
}
stock LoginUI_VerifyPassword(playerid)
{
    if(strlen(LoginUIPendingPassword[playerid])<1)
    {
        Info(playerid,"Masukkan password melalui kolom Password terlebih dahulu.");
        return LoginUI_Show(playerid);
    }
    new hashed_pass[65];
    SHA256_PassHash(LoginUIPendingPassword[playerid],pData[playerid][pSalt],hashed_pass,sizeof(hashed_pass));
    if(strcmp(hashed_pass,pData[playerid][pPassword])==0)
    {
        new query[512];
        printf("[LOGIN] %s(%d) berhasil login melalui TextDraw.",pData[playerid][pName],playerid);
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO loglogin (username,reg_id,password,time) VALUES('%e',%d,'[REDACTED]',CURRENT_TIMESTAMP())",
            pData[playerid][pName],pData[playerid][pUcpID]);
        mysql_tquery(g_SQL,query);
        LoginUI_Hide(playerid);
        return MySQL_LoadUcpCharacter(playerid);
    }
    LoginUIPendingPassword[playerid][0]=EOS;
    pData[playerid][pAttemps]++;
    if(pData[playerid][pAttemps]>=3)
    {
        LoginUI_Hide(playerid);
        ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,
            "Account Login","You have mistyped your password too often (3 times).","Okay","");
        return KickEx(playerid);
    }
    new failMessage[64];
    format(failMessage,sizeof(failMessage),"Password salah. Percobaan %d/3.",pData[playerid][pAttemps]);
    SendClientMessageEx(playerid,COLOR_WHITEP,failMessage);
    return LoginUI_Show(playerid);
}
stock LoginUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused listitem
    if(dialogid!=LOGIN_UI_PASSWORD) return 0;
    if(!response) return LoginUI_Show(playerid);
    if(!strlen(inputtext))
    {
        Error(playerid,"Password tidak boleh kosong.");
        return LoginUI_Show(playerid);
    }
    return LoginUI_SetPassword(playerid,inputtext);
}

stock LoginUI_HandleClick(playerid, PlayerText:clicked)
{
    if(!LoginUICreated[playerid]) return 0;
    if(clicked == ModernLogin[playerid][10])
    {
        LoginUI_Hide(playerid);
        KickEx(playerid);
        return 1;
    }
    if(clicked == ModernLogin[playerid][35])
    {
        ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,
            "Archantum | Password Recovery",
            "Untuk reset password UCP, hubungi pengelola melalui kanal resmi Archantum. Jangan pernah membagikan PIN atau password kepada pemain lain.",
            "Close","");
        return 1;
    }
    if(clicked == ModernLogin[playerid][34])
    {
        return ShowPlayerDialog(playerid,LOGIN_UI_PASSWORD,DIALOG_STYLE_PASSWORD,
            "Archantum | Password","Masukkan password UCP. Setelah disimpan, tekan tombol LOGIN pada TextDraw.",
            "Set","Back");
    }
    if(clicked == ModernLogin[playerid][39])
        return LoginUI_VerifyPassword(playerid);
    return 0;
}

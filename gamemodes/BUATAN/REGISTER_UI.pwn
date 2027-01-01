// Archantum character registration TextDraw with live values and editable fields.
new PlayerText:RegGabutSambabee[MAX_PLAYERS][42];
new bool:RegisterUICreated[MAX_PLAYERS];
new RegisterUIName[MAX_PLAYERS][MAX_PLAYER_NAME];
new RegisterMaleSkinIndex[MAX_PLAYERS], RegisterFemaleSkinIndex[MAX_PLAYERS];
static const RegisterMaleSkins[] = {59,60,66,67,68,72,73,78,79,82};
static const RegisterFemaleSkins[] = {9,10,11,12,13,31,40,41,55,56};

stock RegisterUI_SetName(playerid,const name[])
{
    format(RegisterUIName[playerid],MAX_PLAYER_NAME,"%s",name);
    return 1;
}

stock RegisterUI_Create(playerid)
{
    if(RegisterUICreated[playerid]) return 1;
    RegGabutSambabee[playerid][0] = CreatePlayerTextDraw(playerid, 0.0, 0.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][0], 0x0000007A);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][0], 640.0, 480.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][0], 0.0, 53.5);
    
    RegGabutSambabee[playerid][1] = CreatePlayerTextDraw(playerid, 232.0, 92.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][1], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][1], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][1], 408.0, 1.5);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][1], 0.0, 0.18);
    
    RegGabutSambabee[playerid][2] = CreatePlayerTextDraw(playerid, 232.0, 93.5, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][2], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][2], 0x0E1117F2);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][2], 408.0, 296.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][2], 0.0, 32.8);
    
    RegGabutSambabee[playerid][3] = CreatePlayerTextDraw(playerid, 320.0, 101.0, "NGAWI PRIDE // IDENTITY");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][3], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][3], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][3], 0.16, 0.72);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][3], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][3], 0);
    
    RegGabutSambabee[playerid][4] = CreatePlayerTextDraw(playerid, 320.0, 112.0, "CREATE CHARACTER");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][4], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][4], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][4], 0.25, 1.05);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][4], 0xFFF7E6FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][4], 0);
    
    RegGabutSambabee[playerid][5] = CreatePlayerTextDraw(playerid, 286.0, 127.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][5], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][5], 0xD69E3680);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][5], 354.0, 1.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][5], 0.0, 0.10);
    
    RegGabutSambabee[playerid][6] = CreatePlayerTextDraw(playerid, 244.0, 135.0, "FULL NAME");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][6], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][6], 0.15, 0.68);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][6], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][6], 0);
    
    RegGabutSambabee[playerid][7] = CreatePlayerTextDraw(playerid, 244.0, 145.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][7], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][7], 0x1A1F29FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][7], 396.0, 17.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][7], 0.0, 1.85);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][7], 1);
    
    RegGabutSambabee[playerid][8] = CreatePlayerTextDraw(playerid, 250.0, 149.0, "Ketik nama");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][8], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][8], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][8], 0xA8B0BEFF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][8], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][8], 1);
    
    RegGabutSambabee[playerid][9] = CreatePlayerTextDraw(playerid, 244.0, 170.0, "ORIGIN");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][9], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][9], 0.15, 0.68);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][9], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][9], 0);
    
    RegGabutSambabee[playerid][10] = CreatePlayerTextDraw(playerid, 244.0, 180.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][10], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][10], 0x1A1F29FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][10], 396.0, 17.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][10], 0.0, 1.85);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][10], 1);
    
    RegGabutSambabee[playerid][11] = CreatePlayerTextDraw(playerid, 250.0, 184.0, "Pilih asal...");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][11], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][11], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][11], 0xA8B0BEFF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][11], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][11], 1);
    
    RegGabutSambabee[playerid][12] = CreatePlayerTextDraw(playerid, 244.0, 205.0, "DATE OF BIRTH");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][12], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][12], 0.15, 0.68);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][12], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][12], 0);
    
    RegGabutSambabee[playerid][13] = CreatePlayerTextDraw(playerid, 244.0, 215.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][13], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][13], 0x1A1F29FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][13], 396.0, 17.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][13], 0.0, 1.85);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][13], 1);
    
    RegGabutSambabee[playerid][14] = CreatePlayerTextDraw(playerid, 250.0, 219.0, "hh/bb/tttt (umur)");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][14], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][14], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][14], 0xA8B0BEFF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][14], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][14], 1);
    
    RegGabutSambabee[playerid][15] = CreatePlayerTextDraw(playerid, 244.0, 240.0, "WEIGHT (KG)");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][15], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][15], 0.15, 0.68);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][15], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][15], 0);
    
    RegGabutSambabee[playerid][16] = CreatePlayerTextDraw(playerid, 244.0, 250.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][16], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][16], 0x1A1F29FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][16], 396.0, 17.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][16], 0.0, 1.85);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][16], 1);
    
    RegGabutSambabee[playerid][17] = CreatePlayerTextDraw(playerid, 250.0, 254.0, "Isi berat (kg)...");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][17], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][17], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][17], 0xA8B0BEFF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][17], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][17], 1);
    
    RegGabutSambabee[playerid][18] = CreatePlayerTextDraw(playerid, 244.0, 275.0, "HEIGHT (CM)");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][18], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][18], 0.15, 0.68);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][18], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][18], 0);
    
    RegGabutSambabee[playerid][19] = CreatePlayerTextDraw(playerid, 244.0, 285.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][19], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][19], 0x1A1F29FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][19], 396.0, 17.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][19], 0.0, 1.85);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][19], 1);
    
    RegGabutSambabee[playerid][20] = CreatePlayerTextDraw(playerid, 250.0, 289.0, "Isi tinggi (cm)...");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][20], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][20], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][20], 0xA8B0BEFF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][20], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][20], 1);
    
    RegGabutSambabee[playerid][21] = CreatePlayerTextDraw(playerid, 244.0, 315.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][21], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][21], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][21], 396.0, 26.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][21], 0.0, 2.9);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][21], 1);
    
    RegGabutSambabee[playerid][22] = CreatePlayerTextDraw(playerid, 320.0, 322.0, "REGISTER");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][22], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][22], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][22], 0.22, 0.92);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][22], 0x0E1117FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][22], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][22], 1);
    
    RegGabutSambabee[playerid][23] = CreatePlayerTextDraw(playerid, 108.0, 118.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][23], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][23], 0xD69E3699);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][23], 216.0, 1.5);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][23], 0.0, 0.16);
    
    RegGabutSambabee[playerid][24] = CreatePlayerTextDraw(playerid, 108.0, 119.5, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][24], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][24], 0x101319EB);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][24], 216.0, 224.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][24], 0.0, 24.8);
    
    RegGabutSambabee[playerid][25] = CreatePlayerTextDraw(playerid, 162.0, 128.0, "MALE");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][25], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][25], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][25], 0.20, 0.90);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][25], 0xF5E6C4FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][25], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][25], 1);
    
    RegGabutSambabee[playerid][26] = CreatePlayerTextDraw(playerid, 118.0, 144.0, "");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][26], 5);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][26], 88.0, 152.0);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][26], 0xFFFFFFFF);
    PlayerTextDrawBackgroundColor(playerid, RegGabutSambabee[playerid][26], 0x0A0C10FF);
    PlayerTextDrawSetPreviewModel(playerid, RegGabutSambabee[playerid][26], 59);
    PlayerTextDrawSetPreviewRot(playerid, RegGabutSambabee[playerid][26], 0.0, 0.0, 0.0, 1.35);
    
    RegGabutSambabee[playerid][27] = CreatePlayerTextDraw(playerid, 124.0, 304.0, "<");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][27], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][27], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][27], 0.25, 1.05);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][27], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][27], 14.0, 16.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][27], 1);
    
    RegGabutSambabee[playerid][28] = CreatePlayerTextDraw(playerid, 162.0, 306.0, "SKIN 59");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][28], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][28], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][28], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][28], 0xC8B898FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][28], 0);
    
    RegGabutSambabee[playerid][29] = CreatePlayerTextDraw(playerid, 200.0, 304.0, ">");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][29], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][29], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][29], 0.25, 1.05);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][29], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][29], 14.0, 16.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][29], 1);
    
    RegGabutSambabee[playerid][30] = CreatePlayerTextDraw(playerid, 124.0, 323.0, "GESER");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][30], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][30], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][30], 0.14, 0.65);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][30], 0x9AA3B2FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][30], 18.0, 12.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][30], 1);
    
    RegGabutSambabee[playerid][31] = CreatePlayerTextDraw(playerid, 200.0, 323.0, "GESER");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][31], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][31], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][31], 0.14, 0.65);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][31], 0x9AA3B2FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][31], 18.0, 12.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][31], 1);
    
    RegGabutSambabee[playerid][32] = CreatePlayerTextDraw(playerid, 424.0, 118.0, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][32], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][32], 0xD69E3699);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][32], 532.0, 1.5);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][32], 0.0, 0.16);
    
    RegGabutSambabee[playerid][33] = CreatePlayerTextDraw(playerid, 424.0, 119.5, "_");
    PlayerTextDrawUseBox(playerid, RegGabutSambabee[playerid][33], 1);
    PlayerTextDrawBoxColor(playerid, RegGabutSambabee[playerid][33], 0x101319EB);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][33], 532.0, 224.0);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][33], 0.0, 24.8);
    
    RegGabutSambabee[playerid][34] = CreatePlayerTextDraw(playerid, 478.0, 128.0, "FEMALE");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][34], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][34], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][34], 0.20, 0.90);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][34], 0xF5E6C4FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][34], 0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][34], 1);
    
    RegGabutSambabee[playerid][35] = CreatePlayerTextDraw(playerid, 434.0, 144.0, "");
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][35], 5);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][35], 88.0, 152.0);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][35], 0xFFFFFFFF);
    PlayerTextDrawBackgroundColor(playerid, RegGabutSambabee[playerid][35], 0x0A0C10FF);
    PlayerTextDrawSetPreviewModel(playerid, RegGabutSambabee[playerid][35], 193);
    PlayerTextDrawSetPreviewRot(playerid, RegGabutSambabee[playerid][35], 0.0, 0.0, 0.0, 1.35);
    
    RegGabutSambabee[playerid][36] = CreatePlayerTextDraw(playerid, 440.0, 304.0, "<");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][36], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][36], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][36], 0.25, 1.05);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][36], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][36], 14.0, 16.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][36], 1);
    
    RegGabutSambabee[playerid][37] = CreatePlayerTextDraw(playerid, 478.0, 306.0, "SKIN 193");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][37], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][37], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][37], 0.17, 0.80);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][37], 0xC8B898FF);
    PlayerTextDrawSetShadow(playerid, RegGabutSambabee[playerid][37], 0);
    
    RegGabutSambabee[playerid][38] = CreatePlayerTextDraw(playerid, 516.0, 304.0, ">");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][38], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][38], 2);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][38], 0.25, 1.05);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][38], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][38], 14.0, 16.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][38], 1);
    
    RegGabutSambabee[playerid][39] = CreatePlayerTextDraw(playerid, 440.0, 323.0, "GESER");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][39], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][39], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][39], 0.14, 0.65);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][39], 0x9AA3B2FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][39], 18.0, 12.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][39], 1);
    
    RegGabutSambabee[playerid][40] = CreatePlayerTextDraw(playerid, 516.0, 323.0, "GESER");
    PlayerTextDrawAlignment(playerid, RegGabutSambabee[playerid][40], 2);
    PlayerTextDrawFont(playerid, RegGabutSambabee[playerid][40], 1);
    PlayerTextDrawLetterSize(playerid, RegGabutSambabee[playerid][40], 0.14, 0.65);
    PlayerTextDrawColor(playerid, RegGabutSambabee[playerid][40], 0x9AA3B2FF);
    PlayerTextDrawTextSize(playerid, RegGabutSambabee[playerid][40], 18.0, 12.0);
    PlayerTextDrawSetSelectable(playerid, RegGabutSambabee[playerid][40], 1);
    
    RegisterUICreated[playerid] = true;
    return 1;
}

stock RegisterUI_Refresh(playerid)
{
    new value[96];
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][3], "ARCHANTUM // IDENTITY");
    if(RegisterUIName[playerid][0])
        PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][8], RegisterUIName[playerid]);
    else
        PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][8], "Tap to enter name");
    if(pData[playerid][pOrigin][0]) PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][11], pData[playerid][pOrigin]);
    else PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][11], "Choose origin...");
    if(pData[playerid][pAge][0]) PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][14], pData[playerid][pAge]);
    else PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][14], "DD/MM/YYYY");
    if(pData[playerid][pWeight] > 0) format(value,sizeof(value),"%d kg",pData[playerid][pWeight]);
    else format(value,sizeof(value),"Enter weight...");
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][17], value);
    if(pData[playerid][pHeight] > 0) format(value,sizeof(value),"%d cm",pData[playerid][pHeight]);
    else format(value,sizeof(value),"Enter height...");
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][20], value);
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][28], "SKIN");
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][37], "SKIN");
    PlayerTextDrawSetPreviewModel(playerid, RegGabutSambabee[playerid][26], RegisterMaleSkins[RegisterMaleSkinIndex[playerid]]);
    PlayerTextDrawSetPreviewModel(playerid, RegGabutSambabee[playerid][35], RegisterFemaleSkins[RegisterFemaleSkinIndex[playerid]]);
    format(value,sizeof(value),"SKIN %d",RegisterMaleSkins[RegisterMaleSkinIndex[playerid]]);
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][28],value);
    format(value,sizeof(value),"SKIN %d",RegisterFemaleSkins[RegisterFemaleSkinIndex[playerid]]);
    PlayerTextDrawSetString(playerid, RegGabutSambabee[playerid][37],value);
    PlayerTextDrawColor(playerid,RegGabutSambabee[playerid][25],pData[playerid][pGender]==1?0xD69E36FF:0xF5E6C4FF);
    PlayerTextDrawColor(playerid,RegGabutSambabee[playerid][34],pData[playerid][pGender]==2?0xD69E36FF:0xF5E6C4FF);
    return 1;
}

stock RegisterUI_Show(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    RegisterUI_Create(playerid);
    RegisterUI_Refresh(playerid);
    for(new i; i < 41; i++) PlayerTextDrawShow(playerid,RegGabutSambabee[playerid][i]);
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}

stock RegisterUI_Hide(playerid)
{
    if(!RegisterUICreated[playerid]) return 1;
    CancelSelectTextDraw(playerid);
    for(new i;i<41;i++) PlayerTextDrawDestroy(playerid,RegGabutSambabee[playerid][i]);
    RegisterUICreated[playerid]=false;
    return 1;
}

stock RegisterUI_Reset(playerid)
{
    RegisterUI_Hide(playerid);
    RegisterUICreated[playerid]=false;
    RegisterUIName[playerid][0]=EOS;
    RegisterMaleSkinIndex[playerid]=0;
    RegisterFemaleSkinIndex[playerid]=0;
    return 1;
}

stock RegisterUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused listitem
    if(dialogid!=REGISTER_UI_NAME_DIALOG) return 0;
    if(!response) return RegisterUI_Show(playerid);
    if(!IsValidRoleplayName(inputtext)||strlen(inputtext)>MAX_PLAYER_NAME)
    {
        Error(playerid,"Invalid name. Use First_Last and keep it within the character name limit.");
        RegisterUI_Show(playerid);
        return ShowPlayerDialog(playerid,REGISTER_UI_NAME_DIALOG,DIALOG_STYLE_INPUT,
            "Character Name","Enter a valid roleplay name in First_Last format:","Save","Back");
    }
    RegisterUI_SetName(playerid,inputtext);
    RegisterUI_Refresh(playerid);
    Info(playerid,"Character name set to %s.",RegisterUIName[playerid]);
    return 1;
}

stock RegisterUI_HandleClick(playerid,PlayerText:clicked)
{
    if(!RegisterUICreated[playerid]) return 0;
    if(clicked==RegGabutSambabee[playerid][7]||clicked==RegGabutSambabee[playerid][8])
        return ShowPlayerDialog(playerid,REGISTER_UI_NAME_DIALOG,DIALOG_STYLE_INPUT,
            "Character Name","Enter your roleplay name in First_Last format:","Save","Back");
    if(clicked==RegGabutSambabee[playerid][10]||clicked==RegGabutSambabee[playerid][11])
        return Profile_CountryOpen(playerid);
    if(clicked==RegGabutSambabee[playerid][13]||clicked==RegGabutSambabee[playerid][14])
        return ShowPlayerDialog(playerid,DIALOG_PROFILE_CREATE_DOB,DIALOG_STYLE_INPUT,"Date of Birth","Masukkan tanggal lahir DD/MM/YYYY:","Save","Back");
    if(clicked==RegGabutSambabee[playerid][16]||clicked==RegGabutSambabee[playerid][17])
        return ShowPlayerDialog(playerid,DIALOG_PROFILE_CREATE_WEIGHT,DIALOG_STYLE_INPUT,"Weight","Masukkan berat karakter dalam kg (20-300):","Save","Back");
    if(clicked==RegGabutSambabee[playerid][19]||clicked==RegGabutSambabee[playerid][20])
        return ShowPlayerDialog(playerid,DIALOG_PROFILE_CREATE_HEIGHT,DIALOG_STYLE_INPUT,"Height","Masukkan tinggi karakter dalam cm (100-250):","Save","Back");
    if(clicked==RegGabutSambabee[playerid][25])
    {
        pData[playerid][pGender]=1;
        pData[playerid][pSkin]=RegisterMaleSkins[RegisterMaleSkinIndex[playerid]];
        return RegisterUI_Refresh(playerid);
    }
    if(clicked==RegGabutSambabee[playerid][34])
    {
        pData[playerid][pGender]=2;
        pData[playerid][pSkin]=RegisterFemaleSkins[RegisterFemaleSkinIndex[playerid]];
        return RegisterUI_Refresh(playerid);
    }
    if(clicked==RegGabutSambabee[playerid][27]||clicked==RegGabutSambabee[playerid][29])
    {
        new count=sizeof(RegisterMaleSkins);
        RegisterMaleSkinIndex[playerid]=(RegisterMaleSkinIndex[playerid]+(clicked==RegGabutSambabee[playerid][29]?1:count-1))%count;
        if(pData[playerid][pGender]==1) pData[playerid][pSkin]=RegisterMaleSkins[RegisterMaleSkinIndex[playerid]];
        return RegisterUI_Refresh(playerid);
    }
    if(clicked==RegGabutSambabee[playerid][36]||clicked==RegGabutSambabee[playerid][38])
    {
        new count=sizeof(RegisterFemaleSkins);
        RegisterFemaleSkinIndex[playerid]=(RegisterFemaleSkinIndex[playerid]+(clicked==RegGabutSambabee[playerid][38]?1:count-1))%count;
        if(pData[playerid][pGender]==2) pData[playerid][pSkin]=RegisterFemaleSkins[RegisterFemaleSkinIndex[playerid]];
        return RegisterUI_Refresh(playerid);
    }
    if(clicked==RegGabutSambabee[playerid][22])
    {
        if(!IsValidRoleplayName(RegisterUIName[playerid])||strlen(RegisterUIName[playerid])>MAX_PLAYER_NAME)
            return ShowPlayerDialog(playerid,REGISTER_UI_NAME_DIALOG,DIALOG_STYLE_INPUT,
                "Character Name","Enter your roleplay name in First_Last format:","Save","Back");
        if(!pData[playerid][pAge][0]) return Error(playerid,"Tanggal lahir wajib diisi.");
        if(!pData[playerid][pOrigin][0]) return Error(playerid,"Origin wajib dipilih.");
        if(pData[playerid][pWeight]<20||pData[playerid][pWeight]>300) return Error(playerid,"Berat karakter belum valid.");
        if(pData[playerid][pHeight]<100||pData[playerid][pHeight]>250) return Error(playerid,"Tinggi karakter belum valid.");
        if(pData[playerid][pGender]<1||pData[playerid][pGender]>2) return Error(playerid,"Pilih gender terlebih dahulu.");
        if(pData[playerid][pSkin]<1) pData[playerid][pSkin]=(pData[playerid][pGender]==2?193:59);
        format(pData[playerid][pEthnic],24,"Other");
        SetPVarInt(playerid,"NewCharFirstSpawnPending",1);
        RegisterUI_Hide(playerid);
        MySQL_CheckCharacterCreate(playerid,RegisterUIName[playerid]);
        return 1;
    }
    return 0;
}

#if 0
// Archantum radial interaction menu, shown by N (also mapped by mobile key state where supported).
new Text:RADIALKUNINGBEE[60];
new bool:RadialCreated, bool:RadialOpen[MAX_PLAYERS];
new RadialHandshakeTarget[MAX_PLAYERS];

#define RADIAL_MENU_MAIN 0x7E30
#define RADIAL_MENU_PLAYER 0x7E31
#define RADIAL_MENU_FACTION 0x7E32
#define RADIAL_MENU_ACTION 0x7E33
#define RADIAL_INPUT_TARGET 0x7E34
#define RADIAL_INPUT_MONEY 0x7E35
#define RADIAL_INPUT_HANDSHAKE 0x7E36
#define RADIAL_HANDSHAKE_STYLE 0x7E37
#define RADIAL_DOC_MENU 0x7E38

stock Radial_Create()
{
    if(RadialCreated) return 1;
    RADIALKUNINGBEE[0] = TextDrawCreate(-4.000, -5.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[0], 726.000, 470.000);
    	TextDrawAlignment(RADIALKUNINGBEE[0], 1);
    	TextDrawColor(RADIALKUNINGBEE[0], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[0], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[0], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[0], 120);
    	TextDrawFont(RADIALKUNINGBEE[0], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[0], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[0], 19482);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[0], 0.000, 0.000, 0.000, 1.000);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[0], 0, 0);
    
    	RADIALKUNINGBEE[1] = TextDrawCreate(287.500, 178.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[1], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[1], 1);
    	TextDrawColor(RADIALKUNINGBEE[1], 180);
    	TextDrawSetShadow(RADIALKUNINGBEE[1], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[1], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[1], 0);
    	TextDrawFont(RADIALKUNINGBEE[1], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[1], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[1], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[1], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[1], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[1], 1);
    
    	RADIALKUNINGBEE[2] = TextDrawCreate(265.500, 223.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[2], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[2], 1);
    	TextDrawColor(RADIALKUNINGBEE[2], 168430260);
    	TextDrawSetShadow(RADIALKUNINGBEE[2], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[2], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[2], 0);
    	TextDrawFont(RADIALKUNINGBEE[2], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[2], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[2], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[2], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[2], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[2], 1);
    
    	RADIALKUNINGBEE[3] = TextDrawCreate(242.500, 178.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[3], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[3], 1);
    	TextDrawColor(RADIALKUNINGBEE[3], 168430260);
    	TextDrawSetShadow(RADIALKUNINGBEE[3], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[3], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[3], 0);
    	TextDrawFont(RADIALKUNINGBEE[3], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[3], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[3], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[3], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[3], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[3], 1);
    
    	RADIALKUNINGBEE[4] = TextDrawCreate(264.500, 133.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[4], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[4], 1);
    	TextDrawColor(RADIALKUNINGBEE[4], 168430260);
    	TextDrawSetShadow(RADIALKUNINGBEE[4], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[4], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[4], 0);
    	TextDrawFont(RADIALKUNINGBEE[4], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[4], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[4], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[4], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[4], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[4], 1);
    
    	RADIALKUNINGBEE[5] = TextDrawCreate(310.500, 223.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[5], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[5], 1);
    	TextDrawColor(RADIALKUNINGBEE[5], 168430260);
    	TextDrawSetShadow(RADIALKUNINGBEE[5], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[5], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[5], 0);
    	TextDrawFont(RADIALKUNINGBEE[5], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[5], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[5], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[5], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[5], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[5], 1);
    
    	RADIALKUNINGBEE[6] = TextDrawCreate(332.500, 178.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[6], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[6], 1);
    	TextDrawColor(RADIALKUNINGBEE[6], 168430260);
    	TextDrawSetShadow(RADIALKUNINGBEE[6], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[6], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[6], 0);
    	TextDrawFont(RADIALKUNINGBEE[6], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[6], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[6], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[6], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[6], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[6], 1);
    
    	RADIALKUNINGBEE[7] = TextDrawCreate(309.500, 133.000, "_");
    	TextDrawTextSize(RADIALKUNINGBEE[7], 60.000, 70.000);
    	TextDrawAlignment(RADIALKUNINGBEE[7], 1);
    	TextDrawColor(RADIALKUNINGBEE[7], 168430260);
    	TextDrawSetShadow(RADIALKUNINGBEE[7], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[7], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[7], 0);
    	TextDrawFont(RADIALKUNINGBEE[7], 5);
    	TextDrawSetProportional(RADIALKUNINGBEE[7], 0);
    	TextDrawSetPreviewModel(RADIALKUNINGBEE[7], 2751);
    	TextDrawSetPreviewRot(RADIALKUNINGBEE[7], -90.000, 0.000, 30.000, 0.828);
    	TextDrawSetPreviewVehCol(RADIALKUNINGBEE[7], 0, 0);
    	TextDrawSetSelectable(RADIALKUNINGBEE[7], 1);
    
    	RADIALKUNINGBEE[8] = TextDrawCreate(286.500, 162.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[8], 0.340, 1.447);
    	TextDrawTextSize(RADIALKUNINGBEE[8], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[8], 1);
    	TextDrawColor(RADIALKUNINGBEE[8], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[8], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[8], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[8], 255);
    	TextDrawFont(RADIALKUNINGBEE[8], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[8], 1);
    
    	RADIALKUNINGBEE[9] = TextDrawCreate(305.500, 170.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[9], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[9], 3.000, 5.000);
    	TextDrawAlignment(RADIALKUNINGBEE[9], 1);
    	TextDrawColor(RADIALKUNINGBEE[9], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[9], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[9], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[9], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[9], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[9], 255);
    	TextDrawFont(RADIALKUNINGBEE[9], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[9], 1);
    
    	RADIALKUNINGBEE[10] = TextDrawCreate(302.500, 181.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[10], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[10], 3.000, 5.000);
    	TextDrawAlignment(RADIALKUNINGBEE[10], 1);
    	TextDrawColor(RADIALKUNINGBEE[10], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[10], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[10], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[10], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[10], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[10], 255);
    	TextDrawFont(RADIALKUNINGBEE[10], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[10], 1);
    
    	RADIALKUNINGBEE[11] = TextDrawCreate(287.500, 156.000, "-");
    	TextDrawLetterSize(RADIALKUNINGBEE[11], 1.190, 1.598);
    	TextDrawTextSize(RADIALKUNINGBEE[11], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[11], 1);
    	TextDrawColor(RADIALKUNINGBEE[11], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[11], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[11], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[11], 255);
    	TextDrawFont(RADIALKUNINGBEE[11], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[11], 1);
    
    	RADIALKUNINGBEE[12] = TextDrawCreate(287.500, 181.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[12], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[12], 3.000, 5.000);
    	TextDrawAlignment(RADIALKUNINGBEE[12], 1);
    	TextDrawColor(RADIALKUNINGBEE[12], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[12], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[12], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[12], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[12], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[12], 255);
    	TextDrawFont(RADIALKUNINGBEE[12], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[12], 1);
    
    	RADIALKUNINGBEE[13] = TextDrawCreate(286.500, 175.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[13], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[13], 20.000, 7.000);
    	TextDrawAlignment(RADIALKUNINGBEE[13], 1);
    	TextDrawColor(RADIALKUNINGBEE[13], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[13], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[13], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[13], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[13], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[13], 255);
    	TextDrawFont(RADIALKUNINGBEE[13], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[13], 1);
    
    	RADIALKUNINGBEE[14] = TextDrawCreate(284.500, 170.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[14], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[14], 3.000, 5.000);
    	TextDrawAlignment(RADIALKUNINGBEE[14], 1);
    	TextDrawColor(RADIALKUNINGBEE[14], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[14], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[14], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[14], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[14], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[14], 255);
    	TextDrawFont(RADIALKUNINGBEE[14], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[14], 1);
    
    	RADIALKUNINGBEE[15] = TextDrawCreate(288.500, 177.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[15], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[15], 2.500, 3.000);
    	TextDrawAlignment(RADIALKUNINGBEE[15], 1);
    	TextDrawColor(RADIALKUNINGBEE[15], 1061109644);
    	TextDrawUseBox(RADIALKUNINGBEE[15], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[15], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[15], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[15], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[15], 255);
    	TextDrawFont(RADIALKUNINGBEE[15], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[15], 1);
    
    	RADIALKUNINGBEE[16] = TextDrawCreate(301.500, 177.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[16], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[16], 2.500, 3.000);
    	TextDrawAlignment(RADIALKUNINGBEE[16], 1);
    	TextDrawColor(RADIALKUNINGBEE[16], 1061109644);
    	TextDrawUseBox(RADIALKUNINGBEE[16], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[16], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[16], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[16], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[16], 255);
    	TextDrawFont(RADIALKUNINGBEE[16], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[16], 1);
    
    	RADIALKUNINGBEE[17] = TextDrawCreate(306.500, 162.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[17], -0.398, 1.440);
    	TextDrawTextSize(RADIALKUNINGBEE[17], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[17], 1);
    	TextDrawColor(RADIALKUNINGBEE[17], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[17], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[17], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[17], 255);
    	TextDrawFont(RADIALKUNINGBEE[17], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[17], 1);
    
    	RADIALKUNINGBEE[18] = TextDrawCreate(332.000, 169.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[18], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[18], 20.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[18], 1);
    	TextDrawColor(RADIALKUNINGBEE[18], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[18], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[18], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[18], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[18], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[18], 255);
    	TextDrawFont(RADIALKUNINGBEE[18], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[18], 1);
    
    	RADIALKUNINGBEE[19] = TextDrawCreate(337.000, 171.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[19], 0.250, 0.898);
    	TextDrawTextSize(RADIALKUNINGBEE[19], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[19], 1);
    	TextDrawColor(RADIALKUNINGBEE[19], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[19], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[19], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[19], 255);
    	TextDrawFont(RADIALKUNINGBEE[19], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[19], 1);
    
    	RADIALKUNINGBEE[20] = TextDrawCreate(342.000, 161.500, ")");
    	TextDrawLetterSize(RADIALKUNINGBEE[20], 0.250, 0.898);
    	TextDrawTextSize(RADIALKUNINGBEE[20], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[20], 1);
    	TextDrawColor(RADIALKUNINGBEE[20], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[20], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[20], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[20], 255);
    	TextDrawFont(RADIALKUNINGBEE[20], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[20], 1);
    
    	RADIALKUNINGBEE[21] = TextDrawCreate(339.500, 158.500, "-");
    	TextDrawLetterSize(RADIALKUNINGBEE[21], 0.287, 0.898);
    	TextDrawTextSize(RADIALKUNINGBEE[21], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[21], 1);
    	TextDrawColor(RADIALKUNINGBEE[21], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[21], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[21], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[21], 255);
    	TextDrawFont(RADIALKUNINGBEE[21], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[21], 1);
    
    	RADIALKUNINGBEE[22] = TextDrawCreate(332.000, 183.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[22], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[22], 20.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[22], 1);
    	TextDrawColor(RADIALKUNINGBEE[22], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[22], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[22], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[22], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[22], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[22], 255);
    	TextDrawFont(RADIALKUNINGBEE[22], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[22], 1);
    
    	RADIALKUNINGBEE[23] = TextDrawCreate(351.000, 169.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[23], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[23], 1.000, 14.000);
    	TextDrawAlignment(RADIALKUNINGBEE[23], 1);
    	TextDrawColor(RADIALKUNINGBEE[23], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[23], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[23], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[23], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[23], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[23], 255);
    	TextDrawFont(RADIALKUNINGBEE[23], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[23], 1);
    
    	RADIALKUNINGBEE[24] = TextDrawCreate(342.000, 171.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[24], 0.250, 0.898);
    	TextDrawTextSize(RADIALKUNINGBEE[24], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[24], 1);
    	TextDrawColor(RADIALKUNINGBEE[24], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[24], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[24], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[24], 255);
    	TextDrawFont(RADIALKUNINGBEE[24], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[24], 1);
    
    	RADIALKUNINGBEE[25] = TextDrawCreate(332.000, 169.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[25], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[25], 1.000, 14.000);
    	TextDrawAlignment(RADIALKUNINGBEE[25], 1);
    	TextDrawColor(RADIALKUNINGBEE[25], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[25], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[25], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[25], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[25], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[25], 255);
    	TextDrawFont(RADIALKUNINGBEE[25], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[25], 1);
    
    	RADIALKUNINGBEE[26] = TextDrawCreate(338.000, 161.500, "(");
    	TextDrawLetterSize(RADIALKUNINGBEE[26], 0.250, 0.898);
    	TextDrawTextSize(RADIALKUNINGBEE[26], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[26], 1);
    	TextDrawColor(RADIALKUNINGBEE[26], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[26], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[26], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[26], 255);
    	TextDrawFont(RADIALKUNINGBEE[26], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[26], 1);
    
    	RADIALKUNINGBEE[27] = TextDrawCreate(273.500, 224.000, "LD_BEAT:chit");
    	TextDrawTextSize(RADIALKUNINGBEE[27], 4.000, 5.000);
    	TextDrawAlignment(RADIALKUNINGBEE[27], 1);
    	TextDrawColor(RADIALKUNINGBEE[27], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[27], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[27], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[27], 255);
    	TextDrawFont(RADIALKUNINGBEE[27], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[27], 1);
    
    	RADIALKUNINGBEE[28] = TextDrawCreate(281.000, 208.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[28], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[28], 1.000, 24.000);
    	TextDrawAlignment(RADIALKUNINGBEE[28], 1);
    	TextDrawColor(RADIALKUNINGBEE[28], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[28], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[28], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[28], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[28], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[28], 255);
    	TextDrawFont(RADIALKUNINGBEE[28], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[28], 1);
    
    	RADIALKUNINGBEE[29] = TextDrawCreate(269.000, 208.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[29], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[29], 1.000, 24.000);
    	TextDrawAlignment(RADIALKUNINGBEE[29], 1);
    	TextDrawColor(RADIALKUNINGBEE[29], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[29], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[29], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[29], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[29], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[29], 255);
    	TextDrawFont(RADIALKUNINGBEE[29], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[29], 1);
    
    	RADIALKUNINGBEE[30] = TextDrawCreate(270.000, 230.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[30], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[30], 11.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[30], 1);
    	TextDrawColor(RADIALKUNINGBEE[30], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[30], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[30], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[30], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[30], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[30], 255);
    	TextDrawFont(RADIALKUNINGBEE[30], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[30], 1);
    
    	RADIALKUNINGBEE[31] = TextDrawCreate(269.000, 207.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[31], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[31], 13.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[31], 1);
    	TextDrawColor(RADIALKUNINGBEE[31], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[31], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[31], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[31], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[31], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[31], 255);
    	TextDrawFont(RADIALKUNINGBEE[31], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[31], 1);
    
    	RADIALKUNINGBEE[32] = TextDrawCreate(353.000, 213.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[32], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[32], 25.000, 15.000);
    	TextDrawAlignment(RADIALKUNINGBEE[32], 1);
    	TextDrawColor(RADIALKUNINGBEE[32], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[32], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[32], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[32], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[32], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[32], 255);
    	TextDrawFont(RADIALKUNINGBEE[32], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[32], 1);
    
    	RADIALKUNINGBEE[33] = TextDrawCreate(354.500, 216.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[33], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[33], 8.500, 8.500);
    	TextDrawAlignment(RADIALKUNINGBEE[33], 1);
    	TextDrawColor(RADIALKUNINGBEE[33], 1061109644);
    	TextDrawUseBox(RADIALKUNINGBEE[33], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[33], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[33], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[33], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[33], 255);
    	TextDrawFont(RADIALKUNINGBEE[33], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[33], 1);
    
    	RADIALKUNINGBEE[34] = TextDrawCreate(364.500, 216.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[34], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[34], 12.000, 1.000);
    	TextDrawAlignment(RADIALKUNINGBEE[34], 1);
    	TextDrawColor(RADIALKUNINGBEE[34], 1061109644);
    	TextDrawUseBox(RADIALKUNINGBEE[34], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[34], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[34], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[34], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[34], 255);
    	TextDrawFont(RADIALKUNINGBEE[34], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[34], 1);
    
    	RADIALKUNINGBEE[35] = TextDrawCreate(364.500, 223.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[35], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[35], 12.000, 1.000);
    	TextDrawAlignment(RADIALKUNINGBEE[35], 1);
    	TextDrawColor(RADIALKUNINGBEE[35], 1061109644);
    	TextDrawUseBox(RADIALKUNINGBEE[35], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[35], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[35], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[35], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[35], 255);
    	TextDrawFont(RADIALKUNINGBEE[35], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[35], 1);
    
    	RADIALKUNINGBEE[36] = TextDrawCreate(364.500, 219.500, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[36], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[36], 12.000, 1.000);
    	TextDrawAlignment(RADIALKUNINGBEE[36], 1);
    	TextDrawColor(RADIALKUNINGBEE[36], 1061109644);
    	TextDrawUseBox(RADIALKUNINGBEE[36], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[36], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[36], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[36], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[36], 255);
    	TextDrawFont(RADIALKUNINGBEE[36], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[36], 1);
    
    	RADIALKUNINGBEE[37] = TextDrawCreate(292.000, 250.000, "LD_BEAT:chit");
    	TextDrawTextSize(RADIALKUNINGBEE[37], 12.000, 16.000);
    	TextDrawAlignment(RADIALKUNINGBEE[37], 1);
    	TextDrawColor(RADIALKUNINGBEE[37], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[37], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[37], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[37], 255);
    	TextDrawFont(RADIALKUNINGBEE[37], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[37], 1);
    
    	RADIALKUNINGBEE[38] = TextDrawCreate(286.000, 261.000, "LD_BEAT:chit");
    	TextDrawTextSize(RADIALKUNINGBEE[38], 24.000, 20.000);
    	TextDrawAlignment(RADIALKUNINGBEE[38], 1);
    	TextDrawColor(RADIALKUNINGBEE[38], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[38], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[38], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[38], 255);
    	TextDrawFont(RADIALKUNINGBEE[38], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[38], 1);
    
    	RADIALKUNINGBEE[39] = TextDrawCreate(333.000, 254.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[39], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[39], 20.000, 21.000);
    	TextDrawAlignment(RADIALKUNINGBEE[39], 1);
    	TextDrawColor(RADIALKUNINGBEE[39], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[39], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[39], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[39], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[39], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[39], 255);
    	TextDrawFont(RADIALKUNINGBEE[39], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[39], 1);
    
    	RADIALKUNINGBEE[40] = TextDrawCreate(339.600, 258.000, "$");
    	TextDrawLetterSize(RADIALKUNINGBEE[40], 0.319, 1.299);
    	TextDrawAlignment(RADIALKUNINGBEE[40], 1);
    	TextDrawColor(RADIALKUNINGBEE[40], 1061109644);
    	TextDrawSetShadow(RADIALKUNINGBEE[40], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[40], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[40], 150);
    	TextDrawFont(RADIALKUNINGBEE[40], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[40], 1);
    
    	RADIALKUNINGBEE[41] = TextDrawCreate(320.000, 204.000, "X");
    	TextDrawLetterSize(RADIALKUNINGBEE[41], 0.759, 3.197);
    	TextDrawAlignment(RADIALKUNINGBEE[41], 2);
    	TextDrawColor(RADIALKUNINGBEE[41], -16776961);
    	TextDrawSetShadow(RADIALKUNINGBEE[41], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[41], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[41], 150);
    	TextDrawFont(RADIALKUNINGBEE[41], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[41], 1);
    
    	RADIALKUNINGBEE[42] = TextDrawCreate(271.000, 175.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[42], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[42], -50.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[42], 1);
    	TextDrawColor(RADIALKUNINGBEE[42], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[42], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[42], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[42], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[42], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[42], 255);
    	TextDrawFont(RADIALKUNINGBEE[42], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[42], 1);
    
    	RADIALKUNINGBEE[43] = TextDrawCreate(415.500, 167.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[43], 0.439, 1.046);
    	TextDrawTextSize(RADIALKUNINGBEE[43], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[43], 1);
    	TextDrawColor(RADIALKUNINGBEE[43], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[43], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[43], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[43], 255);
    	TextDrawFont(RADIALKUNINGBEE[43], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[43], 1);
    
    	RADIALKUNINGBEE[44] = TextDrawCreate(246.000, 162.500, "VEHICLE");
    	TextDrawLetterSize(RADIALKUNINGBEE[44], 0.187, 1.199);
    	TextDrawAlignment(RADIALKUNINGBEE[44], 2);
    	TextDrawColor(RADIALKUNINGBEE[44], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[44], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[44], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[44], 150);
    	TextDrawFont(RADIALKUNINGBEE[44], 2);
    	TextDrawSetProportional(RADIALKUNINGBEE[44], 1);
    
    	RADIALKUNINGBEE[45] = TextDrawCreate(249.000, 218.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[45], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[45], -50.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[45], 1);
    	TextDrawColor(RADIALKUNINGBEE[45], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[45], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[45], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[45], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[45], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[45], 255);
    	TextDrawFont(RADIALKUNINGBEE[45], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[45], 1);
    
    	RADIALKUNINGBEE[46] = TextDrawCreate(437.500, 210.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[46], 0.439, 1.046);
    	TextDrawTextSize(RADIALKUNINGBEE[46], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[46], 1);
    	TextDrawColor(RADIALKUNINGBEE[46], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[46], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[46], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[46], 255);
    	TextDrawFont(RADIALKUNINGBEE[46], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[46], 1);
    
    	RADIALKUNINGBEE[47] = TextDrawCreate(225.000, 204.500, "HANDPHONE");
    	TextDrawLetterSize(RADIALKUNINGBEE[47], 0.187, 1.199);
    	TextDrawAlignment(RADIALKUNINGBEE[47], 2);
    	TextDrawColor(RADIALKUNINGBEE[47], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[47], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[47], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[47], 150);
    	TextDrawFont(RADIALKUNINGBEE[47], 2);
    	TextDrawSetProportional(RADIALKUNINGBEE[47], 1);
    
    	RADIALKUNINGBEE[48] = TextDrawCreate(271.000, 264.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[48], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[48], -50.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[48], 1);
    	TextDrawColor(RADIALKUNINGBEE[48], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[48], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[48], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[48], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[48], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[48], 255);
    	TextDrawFont(RADIALKUNINGBEE[48], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[48], 1);
    
    	RADIALKUNINGBEE[49] = TextDrawCreate(415.500, 256.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[49], 0.439, 1.046);
    	TextDrawTextSize(RADIALKUNINGBEE[49], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[49], 1);
    	TextDrawColor(RADIALKUNINGBEE[49], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[49], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[49], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[49], 255);
    	TextDrawFont(RADIALKUNINGBEE[49], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[49], 1);
    
    	RADIALKUNINGBEE[50] = TextDrawCreate(246.000, 250.500, "INTERACTION");
    	TextDrawLetterSize(RADIALKUNINGBEE[50], 0.187, 1.199);
    	TextDrawAlignment(RADIALKUNINGBEE[50], 2);
    	TextDrawColor(RADIALKUNINGBEE[50], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[50], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[50], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[50], 150);
    	TextDrawFont(RADIALKUNINGBEE[50], 2);
    	TextDrawSetProportional(RADIALKUNINGBEE[50], 1);
    
    	RADIALKUNINGBEE[51] = TextDrawCreate(418.000, 175.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[51], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[51], -50.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[51], 1);
    	TextDrawColor(RADIALKUNINGBEE[51], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[51], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[51], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[51], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[51], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[51], 255);
    	TextDrawFont(RADIALKUNINGBEE[51], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[51], 1);
    
    	RADIALKUNINGBEE[52] = TextDrawCreate(222.500, 167.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[52], -0.439, 1.046);
    	TextDrawTextSize(RADIALKUNINGBEE[52], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[52], 1);
    	TextDrawColor(RADIALKUNINGBEE[52], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[52], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[52], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[52], 255);
    	TextDrawFont(RADIALKUNINGBEE[52], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[52], 1);
    
    	RADIALKUNINGBEE[53] = TextDrawCreate(394.000, 162.500, "INVENTORY");
    	TextDrawLetterSize(RADIALKUNINGBEE[53], 0.187, 1.199);
    	TextDrawAlignment(RADIALKUNINGBEE[53], 2);
    	TextDrawColor(RADIALKUNINGBEE[53], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[53], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[53], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[53], 150);
    	TextDrawFont(RADIALKUNINGBEE[53], 2);
    	TextDrawSetProportional(RADIALKUNINGBEE[53], 1);
    
    	RADIALKUNINGBEE[54] = TextDrawCreate(440.000, 218.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[54], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[54], -50.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[54], 1);
    	TextDrawColor(RADIALKUNINGBEE[54], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[54], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[54], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[54], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[54], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[54], 255);
    	TextDrawFont(RADIALKUNINGBEE[54], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[54], 1);
    
    	RADIALKUNINGBEE[55] = TextDrawCreate(200.500, 210.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[55], -0.439, 1.046);
    	TextDrawTextSize(RADIALKUNINGBEE[55], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[55], 1);
    	TextDrawColor(RADIALKUNINGBEE[55], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[55], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[55], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[55], 255);
    	TextDrawFont(RADIALKUNINGBEE[55], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[55], 1);
    
    	RADIALKUNINGBEE[56] = TextDrawCreate(416.000, 204.500, "DOCUMENT");
    	TextDrawLetterSize(RADIALKUNINGBEE[56], 0.187, 1.199);
    	TextDrawAlignment(RADIALKUNINGBEE[56], 2);
    	TextDrawColor(RADIALKUNINGBEE[56], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[56], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[56], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[56], 150);
    	TextDrawFont(RADIALKUNINGBEE[56], 2);
    	TextDrawSetProportional(RADIALKUNINGBEE[56], 1);
    
    	RADIALKUNINGBEE[57] = TextDrawCreate(418.000, 264.000, "LD_BUM:blkdot");
    	TextDrawLetterSize(RADIALKUNINGBEE[57], 0.600, 2.000);
    	TextDrawTextSize(RADIALKUNINGBEE[57], -50.000, 2.000);
    	TextDrawAlignment(RADIALKUNINGBEE[57], 1);
    	TextDrawColor(RADIALKUNINGBEE[57], -65281);
    	TextDrawUseBox(RADIALKUNINGBEE[57], 1);
    	TextDrawBoxColor(RADIALKUNINGBEE[57], 50);
    	TextDrawSetShadow(RADIALKUNINGBEE[57], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[57], 1);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[57], 255);
    	TextDrawFont(RADIALKUNINGBEE[57], 4);
    	TextDrawSetProportional(RADIALKUNINGBEE[57], 1);
    
    	RADIALKUNINGBEE[58] = TextDrawCreate(222.500, 256.000, "/");
    	TextDrawLetterSize(RADIALKUNINGBEE[58], -0.439, 1.046);
    	TextDrawTextSize(RADIALKUNINGBEE[58], 400.000, 17.000);
    	TextDrawAlignment(RADIALKUNINGBEE[58], 1);
    	TextDrawColor(RADIALKUNINGBEE[58], -65281);
    	TextDrawSetShadow(RADIALKUNINGBEE[58], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[58], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[58], 255);
    	TextDrawFont(RADIALKUNINGBEE[58], 1);
    	TextDrawSetProportional(RADIALKUNINGBEE[58], 1);
    
    	RADIALKUNINGBEE[59] = TextDrawCreate(394.000, 250.500, "INVOICE");
    	TextDrawLetterSize(RADIALKUNINGBEE[59], 0.187, 1.199);
    	TextDrawAlignment(RADIALKUNINGBEE[59], 2);
    	TextDrawColor(RADIALKUNINGBEE[59], -1);
    	TextDrawSetShadow(RADIALKUNINGBEE[59], 0);
    	TextDrawSetOutline(RADIALKUNINGBEE[59], 0);
    	TextDrawBackgroundColor(RADIALKUNINGBEE[59], 150);
    	TextDrawFont(RADIALKUNINGBEE[59], 2);
    	TextDrawSetProportional(RADIALKUNINGBEE[59], 1);
    RadialCreated = true;
    return 1;
}

stock Radial_Hide(playerid)
{
    if(!RadialCreated) return 1;
    for(new i; i < 60; i++) TextDrawHideForPlayer(playerid,RADIALKUNINGBEE[i]);
    RadialOpen[playerid]=false;
    CancelSelectTextDraw(playerid);
    return 1;
}

stock Radial_Show(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    if(RadialOpen[playerid]) return Radial_Hide(playerid);
    Radial_Create();
    TextDrawSetString(RADIALKUNINGBEE[44],"VEHICLE");
    TextDrawSetString(RADIALKUNINGBEE[47],"PHONE");
    TextDrawSetString(RADIALKUNINGBEE[50],"ACTION");
    TextDrawSetString(RADIALKUNINGBEE[53],"INVENTORY");
    TextDrawSetString(RADIALKUNINGBEE[56],"DOCUMENT");
    TextDrawSetString(RADIALKUNINGBEE[59],"INVOICE");
    for(new i; i < 60; i++) TextDrawShowForPlayer(playerid,RADIALKUNINGBEE[i]);
    SelectTextDraw(playerid,0xE6B44CFF);
    RadialOpen[playerid]=true;
    return 1;
}

stock Radial_FindNearest(playerid,Float:maxDistance)
{
    new nearest=INVALID_PLAYER_ID;
    new Float:best=maxDistance,Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    foreach(new targetid:Player)
    {
        if(targetid==playerid||!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn]) continue;
        if(GetPlayerVirtualWorld(targetid)!=GetPlayerVirtualWorld(playerid)||GetPlayerInterior(targetid)!=GetPlayerInterior(playerid)) continue;
        new Float:dist=GetPlayerDistanceFromPoint(targetid,x,y,z);
        if(dist<best) { best=dist; nearest=targetid; }
    }
    return nearest;
}

stock Radial_ShowActionRoot(playerid)
{
    Radial_Hide(playerid);
    return ShowPlayerDialog(playerid,RADIAL_MENU_MAIN,DIALOG_STYLE_LIST,
        "Archantum | Interaction","Player\nFaction\nAction","Select","Close");
}

stock Radial_HandleClick(playerid,Text:clickedid)
{
    if(!RadialOpen[playerid]) return 0;
    if(clickedid==Text:INVALID_TEXT_DRAW) { RadialOpen[playerid]=false; return 1; }
    if(clickedid==RADIALKUNINGBEE[1]) { Radial_Hide(playerid); return 1; }
    if(clickedid==RADIALKUNINGBEE[2]) return Radial_ShowActionRoot(playerid);
    if(clickedid==RADIALKUNINGBEE[3]) { Radial_Hide(playerid); return callcmd::phone(playerid,""); }
    if(clickedid==RADIALKUNINGBEE[4]) { Radial_Hide(playerid); return callcmd::apv(playerid,""); }
    if(clickedid==RADIALKUNINGBEE[5]) { Radial_Hide(playerid); return FactionCore_ShowInvoices(playerid); }
    if(clickedid==RADIALKUNINGBEE[6])
    {
        Radial_Hide(playerid);
        return ShowPlayerDialog(playerid,RADIAL_DOC_MENU,DIALOG_STYLE_LIST,
            "Archantum | Documents","Arch ID Card\nArch Bank Card\nDriving License\nCommercial License\nCertificate","Select","Close");
    }
    if(clickedid==RADIALKUNINGBEE[7]) { Radial_Hide(playerid); return callcmd::inv(playerid,""); }
    return 0;
}

stock Radial_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==RADIAL_MENU_MAIN)
    {
        if(!response) return 1;
        switch(listitem)
        {
            case 0: return ShowPlayerDialog(playerid,RADIAL_MENU_PLAYER,DIALOG_STYLE_LIST,"Player Actions",
                "Handshake\nDrag nearest player\nUndrag nearest player\nGive Money","Select","Back");
            case 1: return ShowPlayerDialog(playerid,RADIAL_MENU_FACTION,DIALOG_STYLE_LIST,"Faction Actions",
                "Cuff nearest player\nUncuff nearest player\nRevive nearest player\nFaction Invoice","Select","Back");
            case 2: return ShowPlayerDialog(playerid,RADIAL_MENU_ACTION,DIALOG_STYLE_LIST,"Actions",
                "Share Location (open Phone)\nOpen /gps\nOpen /inv\nOpen Documents","Select","Back");
        }
        return 1;
    }
    if(dialogid==RADIAL_MENU_PLAYER)
    {
        if(!response) return Radial_ShowActionRoot(playerid);
        new target=Radial_FindNearest(playerid,3.0);
        switch(listitem)
        {
            case 0: return ShowPlayerDialog(playerid,RADIAL_INPUT_HANDSHAKE,DIALOG_STYLE_INPUT,"Handshake",
                "Masukkan ID pemain tujuan (jarak maksimal 5 meter):","Send","Cancel");
            case 1:
            {
                if(target==INVALID_PLAYER_ID) return Error(playerid,"Tidak ada pemain dalam jarak 3 meter.");
                new params[16];
                format(params,sizeof(params),"%d",target);
                return callcmd::drag(playerid,params);
            }
            case 2:
            {
                if(target==INVALID_PLAYER_ID) return Error(playerid,"Tidak ada pemain dalam jarak 3 meter.");
                new params[16];
                format(params,sizeof(params),"%d",target);
                return callcmd::undrag(playerid,params);
            }
            case 3: return ShowPlayerDialog(playerid,RADIAL_INPUT_TARGET,DIALOG_STYLE_INPUT,"Give Money",
                "Masukkan Player ID dan jumlah uang: ID JUMLAH","Continue","Cancel");
        }
        return 1;
    }
    if(dialogid==RADIAL_MENU_FACTION)
    {
        if(!response) return Radial_ShowActionRoot(playerid);
        new target=Radial_FindNearest(playerid,3.0);
        if(listitem==3) return FactionCore_ShowInvoices(playerid);
        if(target==INVALID_PLAYER_ID) return Error(playerid,"Tidak ada pemain dalam jarak 3 meter.");
        new params[24];
        format(params,sizeof(params),"%d",target);
        if(listitem==0) return callcmd::cuff(playerid,params);
        if(listitem==1) return callcmd::uncuff(playerid,params);
        if(listitem==2) return callcmd::revive(playerid,params);
        return 1;
    }
    if(dialogid==RADIAL_DOC_MENU)
    {
        if(!response) return 1;
        if(listitem==0||listitem==1)
        {
            SetPVarInt(playerid,"ProfileCardType",listitem+1);
            return ShowPlayerDialog(playerid,DIALOG_PROFILE_CARD_ACTION,DIALOG_STYLE_LIST,
                listitem==0?("Arch ID Card"):("Arch Bank Card"),"Show\nShow To","Select","Back");
        }
        if(listitem==2)
            return ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Driving License",
                pData[playerid][pDriveLic]?"Basic Driving License: ACTIVE":"Basic Driving License: NOT OWNED","Close","");
        if(listitem==3)
            return ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Commercial License",
                pData[playerid][pTruckLic]?"Commercial License: ACTIVE":"Commercial License: NOT OWNED","Close","");
        if(listitem==4)
            return ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Certificates",
                "Certificate status can be checked through the issuing faction's Service desk.","Close","");
        return 1;
    }
    if(dialogid==RADIAL_MENU_ACTION)
    {
        if(!response) return Radial_ShowActionRoot(playerid);
        switch(listitem)
        {
            case 0: return callcmd::phone(playerid,"");
            case 1: return callcmd::gps(playerid,"");
            case 2: return callcmd::inv(playerid,"");
            case 3: return callcmd::mycard(playerid,"");
        }
        return 1;
    }
    if(dialogid==RADIAL_INPUT_HANDSHAKE)
    {
        if(!response) return ShowPlayerDialog(playerid,RADIAL_MENU_PLAYER,DIALOG_STYLE_LIST,"Player Actions",
            "Handshake\nDrag nearest player\nUndrag nearest player\nGive Money","Select","Back");
        new target=strval(inputtext);
        if(target<0||target>=MAX_PLAYERS||!IsPlayerConnected(target)||target==playerid||!NearPlayer(playerid,target,5.0))
            return Error(playerid,"Target handshake tidak valid atau terlalu jauh.");
        RadialHandshakeTarget[playerid]=target;
        return ShowPlayerDialog(playerid,RADIAL_HANDSHAKE_STYLE,DIALOG_STYLE_LIST,"Handshake Style",
            "Formal\nCasual\nFriendly\nProfessional\nQuick\nBusiness","Send","Cancel");
    }
    if(dialogid==RADIAL_HANDSHAKE_STYLE)
    {
        if(!response) return ShowPlayerDialog(playerid,RADIAL_MENU_PLAYER,DIALOG_STYLE_LIST,"Player Actions",
            "Handshake\nDrag nearest player\nUndrag nearest player\nGive Money","Select","Back");
        new target=RadialHandshakeTarget[playerid],params[24];
        if(target<0||target>=MAX_PLAYERS||!IsPlayerConnected(target)||!NearPlayer(playerid,target,5.0))
            return Error(playerid,"Target handshake sudah tidak valid atau terlalu jauh.");
        format(params,sizeof(params),"%d %d",target,listitem+1);
        return callcmd::shakehand(playerid,params);
    }
    if(dialogid==RADIAL_INPUT_TARGET)
    {
        if(!response) return ShowPlayerDialog(playerid,RADIAL_MENU_PLAYER,DIALOG_STYLE_LIST,"Player Actions",
            "Handshake\nDrag nearest player\nUndrag nearest player\nGive Money","Select","Back");
        new target,amount;
        if(sscanf(inputtext,"dd",target,amount)) return Error(playerid,"Format: PLAYERID JUMLAH.");
        if(target<0||target>=MAX_PLAYERS||!IsPlayerConnected(target)||target==playerid||!NearPlayer(playerid,target,5.0))
            return Error(playerid,"Target Give Money tidak valid atau terlalu jauh.");
        if(amount<1||amount>pData[playerid][pMoney]) return Error(playerid,"Jumlah uang tidak valid atau saldo tidak cukup.");
        GivePlayerMoneyEx(playerid,-amount);
        GivePlayerMoneyEx(target,amount);
        Info(playerid,"Kamu memberikan %s kepada %s.",FormatMoney(amount),pData[target][pName]);
        Info(target,"%s memberikan %s kepadamu.",pData[playerid][pName],FormatMoney(amount));
        return 1;
    }
    return 0;
}

#else
stock Radial_Create() { return 1; }
stock Radial_Show(playerid)
{
    #pragma unused playerid
    return 1;
}
stock Radial_HandleClick(playerid,Text:clickedid)
{
    #pragma unused playerid,clickedid
    return 0;
}
stock Radial_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused playerid,dialogid,response,listitem,inputtext
    return 0;
}
#endif

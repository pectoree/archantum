// Full 44-TextDraw model catalog cloned from the supplied project asset.
#define MODEL_CATALOG_PAGE_SIZE 12
#define MODEL_CATALOG_TD_COUNT 44
static const ModelCatalogPreviewIndex[12] = {20,21,22,23,24,25,26,27,28,29,30,31};
static const ModelCatalogIdIndex[12] = {32,33,34,35,36,37,38,39,40,41,42,43};

#define MODEL_CATALOG_PREV_INDEX 17
#define MODEL_CATALOG_NEXT_INDEX 18
#define MODEL_CATALOG_CLOSE_INDEX 19

new PlayerText:ModelCatalogTD[MAX_PLAYERS][MODEL_CATALOG_TD_COUNT];
new bool:ModelCatalogCreated[MAX_PLAYERS],bool:ModelCatalogOpen[MAX_PLAYERS];
new ModelCatalogType[MAX_PLAYERS],ModelCatalogPage[MAX_PLAYERS],ModelCatalogSelected[MAX_PLAYERS];

stock ModelCatalog_Min(type)
{
    return type==MODEL_CATALOG_VEHICLE ? 400 : 0;
}
stock ModelCatalog_Max(type)
{
    return type==MODEL_CATALOG_VEHICLE ? 611 : 311;
}
stock ModelCatalog_Create(playerid)
{
    if(ModelCatalogCreated[playerid]) return 1;

    ModelCatalogTD[playerid][0] = CreatePlayerTextDraw(playerid,126.716, 127.944, "_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][0], 0.000, 19.886);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][0], 463.428, 284.424);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][0], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][0], 0x00000000);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][0], 0x000000A0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][0], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][0], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][0], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][0], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][0], 0);

    ModelCatalogTD[playerid][1] = CreatePlayerTextDraw(playerid,146.204, 136.428, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][1], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][1], 148.093, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][1], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][1], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][1], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][1], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][1], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][1], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][1], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][1], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][1], 0);

    ModelCatalogTD[playerid][2] = CreatePlayerTextDraw(playerid,206.013, 136.260, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][2], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][2], 207.901, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][2], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][2], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][2], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][2], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][2], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][2], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][2], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][2], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][2], 0);

    ModelCatalogTD[playerid][3] = CreatePlayerTextDraw(playerid,263.805, 136.428, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][3], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][3], 265.693, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][3], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][3], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][3], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][3], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][3], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][3], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][3], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][3], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][3], 0);

    ModelCatalogTD[playerid][4] = CreatePlayerTextDraw(playerid,322.605, 136.428, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][4], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][4], 324.493, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][4], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][4], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][4], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][4], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][4], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][4], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][4], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][4], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][4], 0);

    ModelCatalogTD[playerid][5] = CreatePlayerTextDraw(playerid,381.405, 136.428, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][5], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][5], 383.293, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][5], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][5], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][5], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][5], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][5], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][5], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][5], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][5], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][5], 0);

    ModelCatalogTD[playerid][6] = CreatePlayerTextDraw(playerid,440.373, 136.428, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][6], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][6], 442.258, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][6], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][6], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][6], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][6], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][6], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][6], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][6], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][6], 0);

    ModelCatalogTD[playerid][7] = CreatePlayerTextDraw(playerid,146.204, 228.744, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][7], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][7], 148.092, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][7], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][7], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][7], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][7], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][7], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][7], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][7], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][7], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][7], 0);

    ModelCatalogTD[playerid][8] = CreatePlayerTextDraw(playerid,205.004, 228.744, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][8], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][8], 206.892, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][8], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][8], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][8], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][8], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][8], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][8], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][8], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][8], 0);

    ModelCatalogTD[playerid][9] = CreatePlayerTextDraw(playerid,263.804, 228.744, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][9], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][9], 265.692, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][9], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][9], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][9], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][9], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][9], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][9], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][9], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][9], 0);

    ModelCatalogTD[playerid][10] = CreatePlayerTextDraw(playerid,322.604, 228.744, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][10], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][10], 324.492, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][10], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][10], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][10], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][10], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][10], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][10], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][10], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][10], 0);

    ModelCatalogTD[playerid][11] = CreatePlayerTextDraw(playerid,381.404, 228.744, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][11], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][11], 383.292, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][11], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][11], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][11], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][11], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][11], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][11], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][11], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][11], 0);

    ModelCatalogTD[playerid][12] = CreatePlayerTextDraw(playerid,440.204, 228.744, "_~w~");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][12], 0.000, 8.417);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][12], 442.092, 195.048);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][12], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][12], 0xEDE6E600);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][12], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][12], 0x968A8AA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][12], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][12], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][12], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][12], 0);

    ModelCatalogTD[playerid][13] = CreatePlayerTextDraw(playerid,196.520, 333.744, "_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][13], 0.000, 3.735);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][13], 393.708, 341.712);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][13], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][13], 0x00000000);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][13], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][13], 0x887B7BA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][13], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][13], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][13], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][13], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][13], 0);

    ModelCatalogTD[playerid][14] = CreatePlayerTextDraw(playerid,201.812, 338.784, "_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][14], 0.000, 2.745);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][14], 227.136, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][14], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][14], 0x00000000);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][14], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][14], 0x560068A0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][14], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][14], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][14], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][14], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][14], 0);

    ModelCatalogTD[playerid][15] = CreatePlayerTextDraw(playerid,362.084, 338.868, "_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][15], 0.000, 2.745);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][15], 387.408, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][15], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][15], 0x00000000);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][15], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][15], 0x560068A0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][15], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][15], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][15], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][15], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][15], 0);

    ModelCatalogTD[playerid][16] = CreatePlayerTextDraw(playerid,299.336, 338.196, "_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][16], 0.000, 2.772);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][16], 289.716, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][16], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][16], 0x00000000);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][16], 1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][16], 0x000000A0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][16], 0x000000FF);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][16], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][16], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][16], 0);

    ModelCatalogTD[playerid][17] = CreatePlayerTextDraw(playerid,211.556, 335.088, "<<Prev");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][17], 0.573, 1.485);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][17], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][17], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][17], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][17], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][17], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][17], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][17], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][17], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][17], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][17], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][17], 1);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][17], 48.0, 22.0);

    ModelCatalogTD[playerid][18] = CreatePlayerTextDraw(playerid,375.776, 334.500, "Next>>");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][18], 0.573, 1.485);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][18], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][18], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][18], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][18], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][18], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][18], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][18], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][18], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][18], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][18], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][18], 1);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][18], 52.0, 22.0);

    ModelCatalogTD[playerid][19] = CreatePlayerTextDraw(playerid,309.416, 333.660, "X");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][19], 1.125, 1.665);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][19], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][19], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][19], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][19], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][19], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][19], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][19], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][19], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][19], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][19], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][19], 1);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][19], 24.0, 24.0);

    ModelCatalogTD[playerid][20] = CreatePlayerTextDraw(playerid,146.456, 136.680, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][20], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][20], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][20], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][20], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][20], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][20], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][20], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][20], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][20], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][20], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][20], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][20], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][20], 0);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][20], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][20], 1, 1);

    ModelCatalogTD[playerid][21] = CreatePlayerTextDraw(playerid,206.096, 136.260, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][21], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][21], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][21], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][21], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][21], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][21], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][21], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][21], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][21], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][21], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][21], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][21], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][21], 1);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][21], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][21], 1, 1);

    ModelCatalogTD[playerid][22] = CreatePlayerTextDraw(playerid,263.804, 136.680, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][22], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][22], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][22], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][22], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][22], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][22], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][22], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][22], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][22], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][22], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][22], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][22], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][22], 2);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][22], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][22], 1, 1);

    ModelCatalogTD[playerid][23] = CreatePlayerTextDraw(playerid,322.520, 136.764, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][23], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][23], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][23], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][23], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][23], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][23], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][23], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][23], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][23], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][23], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][23], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][23], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][23], 3);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][23], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][23], 1, 1);

    ModelCatalogTD[playerid][24] = CreatePlayerTextDraw(playerid,381.320, 136.680, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][24], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][24], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][24], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][24], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][24], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][24], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][24], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][24], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][24], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][24], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][24], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][24], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][24], 4);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][24], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][24], 1, 1);

    ModelCatalogTD[playerid][25] = CreatePlayerTextDraw(playerid,440.204, 136.680, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][25], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][25], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][25], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][25], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][25], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][25], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][25], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][25], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][25], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][25], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][25], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][25], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][25], 5);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][25], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][25], 1, 1);

    ModelCatalogTD[playerid][26] = CreatePlayerTextDraw(playerid,146.372, 228.324, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][26], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][26], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][26], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][26], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][26], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][26], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][26], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][26], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][26], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][26], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][26], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][26], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][26], 6);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][26], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][26], 1, 1);

    ModelCatalogTD[playerid][27] = CreatePlayerTextDraw(playerid,205.340, 228.324, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][27], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][27], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][27], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][27], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][27], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][27], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][27], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][27], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][27], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][27], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][27], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][27], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][27], 7);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][27], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][27], 1, 1);

    ModelCatalogTD[playerid][28] = CreatePlayerTextDraw(playerid,264.056, 228.324, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][28], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][28], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][28], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][28], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][28], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][28], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][28], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][28], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][28], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][28], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][28], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][28], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][28], 8);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][28], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][28], 1, 1);

    ModelCatalogTD[playerid][29] = CreatePlayerTextDraw(playerid,322.520, 228.324, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][29], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][29], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][29], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][29], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][29], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][29], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][29], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][29], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][29], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][29], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][29], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][29], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][29], 9);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][29], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][29], 1, 1);

    ModelCatalogTD[playerid][30] = CreatePlayerTextDraw(playerid,381.320, 228.324, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][30], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][30], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][30], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][30], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][30], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][30], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][30], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][30], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][30], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][30], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][30], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][30], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][30], 10);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][30], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][30], 1, 1);

    ModelCatalogTD[playerid][31] = CreatePlayerTextDraw(playerid,440.288, 228.324, "New Textdraw");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][31], 0.270, 1.350);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][31], 52.920, 83.160);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][31], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][31], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][31], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][31], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][31], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][31], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][31], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][31], 5);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][31], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][31], 1);
    PlayerTextDrawSetPreviewModel(playerid,ModelCatalogTD[playerid][31], 11);
    PlayerTextDrawSetPreviewRot(playerid,ModelCatalogTD[playerid][31], 0.000000, 0.000000, 0.000000, 1.000000);
    PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogTD[playerid][31], 1, 1);

    ModelCatalogTD[playerid][32] = CreatePlayerTextDraw(playerid,156.284, 201.780, "ID:0");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][32], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][32], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][32], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][32], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][32], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][32], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][32], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][32], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][32], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][32], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][32], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][32], 0);

    ModelCatalogTD[playerid][33] = CreatePlayerTextDraw(playerid,215.252, 201.780, "ID:1");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][33], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][33], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][33], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][33], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][33], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][33], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][33], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][33], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][33], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][33], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][33], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][33], 0);

    ModelCatalogTD[playerid][34] = CreatePlayerTextDraw(playerid,273.296, 201.780, "ID:2");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][34], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][34], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][34], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][34], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][34], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][34], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][34], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][34], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][34], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][34], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][34], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][34], 0);

    ModelCatalogTD[playerid][35] = CreatePlayerTextDraw(playerid,331.340, 201.780, "ID:3");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][35], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][35], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][35], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][35], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][35], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][35], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][35], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][35], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][35], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][35], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][35], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][35], 0);

    ModelCatalogTD[playerid][36] = CreatePlayerTextDraw(playerid,391.484, 201.780, "ID:4");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][36], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][36], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][36], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][36], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][36], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][36], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][36], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][36], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][36], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][36], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][36], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][36], 0);

    ModelCatalogTD[playerid][37] = CreatePlayerTextDraw(playerid,451.040, 201.696, "ID:5");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][37], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][37], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][37], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][37], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][37], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][37], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][37], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][37], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][37], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][37], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][37], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][37], 0);

    ModelCatalogTD[playerid][38] = CreatePlayerTextDraw(playerid,155.108, 294.348, "ID:6");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][38], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][38], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][38], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][38], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][38], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][38], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][38], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][38], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][38], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][38], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][38], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][38], 0);

    ModelCatalogTD[playerid][39] = CreatePlayerTextDraw(playerid,215.000, 294.852, "ID:7");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][39], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][39], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][39], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][39], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][39], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][39], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][39], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][39], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][39], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][39], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][39], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][39], 0);

    ModelCatalogTD[playerid][40] = CreatePlayerTextDraw(playerid,273.968, 295.104, "ID:8");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][40], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][40], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][40], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][40], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][40], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][40], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][40], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][40], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][40], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][40], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][40], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][40], 0);

    ModelCatalogTD[playerid][41] = CreatePlayerTextDraw(playerid,332.684, 295.272, "ID:9");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][41], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][41], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][41], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][41], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][41], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][41], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][41], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][41], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][41], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][41], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][41], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][41], 0);

    ModelCatalogTD[playerid][42] = CreatePlayerTextDraw(playerid,391.316, 294.936, "ID:10");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][42], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][42], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][42], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][42], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][42], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][42], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][42], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][42], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][42], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][42], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][42], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][42], 0);

    ModelCatalogTD[playerid][43] = CreatePlayerTextDraw(playerid,450.116, 295.020, "ID:11");
    PlayerTextDrawLetterSize(playerid,ModelCatalogTD[playerid][43], 0.662, 0.823);
    PlayerTextDrawTextSize(playerid,ModelCatalogTD[playerid][43], 0.000, 0.000);
    PlayerTextDrawAlignment(playerid,ModelCatalogTD[playerid][43], 1);
    PlayerTextDrawColor(playerid,ModelCatalogTD[playerid][43], 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid,ModelCatalogTD[playerid][43], 0);
    PlayerTextDrawBoxColor(playerid,ModelCatalogTD[playerid][43], 0x00000080);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTD[playerid][43], 1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogTD[playerid][43], 1);
    PlayerTextDrawBackgroundColor(playerid,ModelCatalogTD[playerid][43], 0x00000096);
    PlayerTextDrawFont(playerid,ModelCatalogTD[playerid][43], 1);
    PlayerTextDrawSetProportional(playerid,ModelCatalogTD[playerid][43], 1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogTD[playerid][43], 0);

    ModelCatalogCreated[playerid]=true;
    return 1;
}
stock ModelCatalog_Render(playerid)
{
    ModelCatalog_Create(playerid);
    new modelMin=ModelCatalog_Min(ModelCatalogType[playerid]);
    new modelMax=ModelCatalog_Max(ModelCatalogType[playerid]);
    new total=(modelMax-modelMin)+1;
    new pages=(total+MODEL_CATALOG_PAGE_SIZE-1)/MODEL_CATALOG_PAGE_SIZE;
    if(ModelCatalogPage[playerid]>=pages) ModelCatalogPage[playerid]=pages-1;
    if(ModelCatalogPage[playerid]<0) ModelCatalogPage[playerid]=0;

    for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
    {
        new modelid=modelMin+(ModelCatalogPage[playerid]*MODEL_CATALOG_PAGE_SIZE)+i;
        new PlayerText:preview=ModelCatalogTD[playerid][ModelCatalogPreviewIndex[i]];
        new PlayerText:idLabel=ModelCatalogTD[playerid][ModelCatalogIdIndex[i]];
        if(modelid<=modelMax)
        {
            PlayerTextDrawSetPreviewModel(playerid,preview,modelid);
            if(ModelCatalogType[playerid]==MODEL_CATALOG_VEHICLE)
            {
                PlayerTextDrawSetPreviewRot(playerid,preview,0.0,0.0,-24.0,0.76);
                PlayerTextDrawSetPreviewVehCol(playerid,preview,1,1);
            }
            else
            {
                PlayerTextDrawSetPreviewRot(playerid,preview,0.0,0.0,0.0,1.0);
                PlayerTextDrawSetPreviewVehCol(playerid,preview,1,1);
            }
            new label[16];
            format(label,sizeof(label),"ID:%d",modelid);
            PlayerTextDrawSetString(playerid,idLabel,label);
            PlayerTextDrawShow(playerid,preview);
            PlayerTextDrawShow(playerid,idLabel);
        }
        else
        {
            PlayerTextDrawHide(playerid,preview);
            PlayerTextDrawHide(playerid,idLabel);
        }
    }

    for(new td;td<MODEL_CATALOG_TD_COUNT;td++)
    {
        new bool:isDynamicSlot=false;
        for(new slot;slot<MODEL_CATALOG_PAGE_SIZE;slot++)
        {
            if(td==ModelCatalogPreviewIndex[slot] || td==ModelCatalogIdIndex[slot])
            {
                isDynamicSlot=true;
                break;
            }
        }
        if(!isDynamicSlot && td!=MODEL_CATALOG_PREV_INDEX &&
            td!=MODEL_CATALOG_NEXT_INDEX && td!=MODEL_CATALOG_CLOSE_INDEX)
            PlayerTextDrawShow(playerid,ModelCatalogTD[playerid][td]);
    }
    PlayerTextDrawShow(playerid,ModelCatalogTD[playerid][MODEL_CATALOG_PREV_INDEX]);
    PlayerTextDrawShow(playerid,ModelCatalogTD[playerid][MODEL_CATALOG_NEXT_INDEX]);
    PlayerTextDrawShow(playerid,ModelCatalogTD[playerid][MODEL_CATALOG_CLOSE_INDEX]);
    ModelCatalogOpen[playerid]=true;
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}
stock ModelCatalog_Open(playerid,type)
{
    if(type!=MODEL_CATALOG_SKIN&&type!=MODEL_CATALOG_VEHICLE) return 0;
    ModelCatalogType[playerid]=type;
    ModelCatalogPage[playerid]=0;
    ModelCatalogSelected[playerid]=-1;
    return ModelCatalog_Render(playerid);
}
stock ModelCatalog_Close(playerid)
{
    if(!ModelCatalogOpen[playerid]) return 0;
    for(new i;i<MODEL_CATALOG_TD_COUNT;i++)
        PlayerTextDrawHide(playerid,ModelCatalogTD[playerid][i]);
    CancelSelectTextDraw(playerid);
    ModelCatalogOpen[playerid]=false;
    return 1;
}
stock ModelCatalog_HandleClick(playerid,PlayerText:clicked)
{
    if(!ModelCatalogOpen[playerid]) return 0;
    if(clicked==ModelCatalogTD[playerid][MODEL_CATALOG_CLOSE_INDEX])
        return ModelCatalog_Close(playerid);
    if(clicked==ModelCatalogTD[playerid][MODEL_CATALOG_PREV_INDEX])
    {
        if(ModelCatalogPage[playerid]>0) ModelCatalogPage[playerid]--;
        return ModelCatalog_Render(playerid);
    }
    if(clicked==ModelCatalogTD[playerid][MODEL_CATALOG_NEXT_INDEX])
    {
        new total=(ModelCatalog_Max(ModelCatalogType[playerid])-ModelCatalog_Min(ModelCatalogType[playerid]))+1;
        new pages=(total+MODEL_CATALOG_PAGE_SIZE-1)/MODEL_CATALOG_PAGE_SIZE;
        if(ModelCatalogPage[playerid]<pages-1) ModelCatalogPage[playerid]++;
        return ModelCatalog_Render(playerid);
    }
    for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
    {
        if(clicked==ModelCatalogTD[playerid][ModelCatalogPreviewIndex[i]])
        {
            new modelid=ModelCatalog_Min(ModelCatalogType[playerid])+(ModelCatalogPage[playerid]*MODEL_CATALOG_PAGE_SIZE)+i;
            if(modelid>ModelCatalog_Max(ModelCatalogType[playerid])) return 1;
            ModelCatalogSelected[playerid]=modelid;
            if(ModelCatalogType[playerid]==MODEL_CATALOG_SKIN)
            {
                SetPVarInt(playerid,"ModelCatalogSkin",modelid);
                Info(playerid,"Preview skin ID %d. Skin karakter tidak diubah.",modelid);
            }
            else
            {
                SetPVarInt(playerid,"ModelCatalogVehicle",modelid);
                Info(playerid,"Preview vehicle ID %d. Kendaraan tidak diubah.",modelid);
            }
            return 1;
        }
    }
    return 0;
}
stock ModelCatalog_Reset(playerid)
{
    if(ModelCatalogOpen[playerid]) ModelCatalog_Close(playerid);
    if(ModelCatalogCreated[playerid])
    {
        for(new i;i<MODEL_CATALOG_TD_COUNT;i++)
            PlayerTextDrawDestroy(playerid,ModelCatalogTD[playerid][i]);
    }
    ModelCatalogCreated[playerid]=false;
    ModelCatalogSelected[playerid]=-1;
    ModelCatalogPage[playerid]=0;
    return 1;
}

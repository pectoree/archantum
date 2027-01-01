// Paginated 12-slot model catalog using the supplied 44-TextDraw layout.
#define MODEL_CATALOG_PAGE_SIZE 12

static const Float:ModelCatalogSlotX[MODEL_CATALOG_PAGE_SIZE] =
{
    113.1, 184.3, 253.1, 323.1, 393.1, 463.3,
    113.1, 183.1, 253.1, 323.1, 393.1, 463.1
};
static const Float:ModelCatalogSlotY[MODEL_CATALOG_PAGE_SIZE] =
{
    116.7, 116.5, 116.7, 116.7, 116.7, 116.7,
    226.6, 226.6, 226.6, 226.6, 226.6, 226.6
};
static const Float:ModelCatalogIdX[MODEL_CATALOG_PAGE_SIZE] =
{
    125.1, 195.3, 264.4, 333.5, 405.1, 476.0,
    123.7, 195.0, 265.2, 335.1, 404.9, 474.9
};
static const Float:ModelCatalogIdY[MODEL_CATALOG_PAGE_SIZE] =
{
    194.5, 194.5, 194.5, 194.5, 194.5, 194.4,
    304.7, 305.3, 305.6, 305.8, 305.4, 305.5
};

new bool:ModelCatalogOpen[MAX_PLAYERS],bool:ModelCatalogCreated[MAX_PLAYERS];
new ModelCatalogType[MAX_PLAYERS],ModelCatalogPage[MAX_PLAYERS],ModelCatalogSelected[MAX_PLAYERS];
new PlayerText:ModelCatalogPanel[MAX_PLAYERS];
new PlayerText:ModelCatalogFooter[MAX_PLAYERS];
new PlayerText:ModelCatalogSlotBG[MAX_PLAYERS][MODEL_CATALOG_PAGE_SIZE];
new PlayerText:ModelCatalogPreview[MAX_PLAYERS][MODEL_CATALOG_PAGE_SIZE];
new PlayerText:ModelCatalogId[MAX_PLAYERS][MODEL_CATALOG_PAGE_SIZE];
new PlayerText:ModelCatalogPrev[MAX_PLAYERS];
new PlayerText:ModelCatalogNext[MAX_PLAYERS];
new PlayerText:ModelCatalogClose[MAX_PLAYERS];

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

    ModelCatalogPanel[playerid]=CreatePlayerTextDraw(playerid,89.9,106.6,"_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogPanel[playerid],0.0,22.095238);
    PlayerTextDrawTextSize(playerid,ModelCatalogPanel[playerid],551.7,338.6);
    PlayerTextDrawUseBox(playerid,ModelCatalogPanel[playerid],1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogPanel[playerid],0x000000A0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogPanel[playerid],0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogPanel[playerid],0);

    ModelCatalogFooter[playerid]=CreatePlayerTextDraw(playerid,173.0,351.6,"_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogFooter[playerid],0.0,4.15);
    PlayerTextDrawTextSize(playerid,ModelCatalogFooter[playerid],468.7,406.8);
    PlayerTextDrawUseBox(playerid,ModelCatalogFooter[playerid],1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogFooter[playerid],0x887B7BA0);
    PlayerTextDrawSetShadow(playerid,ModelCatalogFooter[playerid],0);
    PlayerTextDrawSetOutline(playerid,ModelCatalogFooter[playerid],0);

    for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
    {
        new Float:x=ModelCatalogSlotX[i];
        new Float:y=ModelCatalogSlotY[i];

        ModelCatalogSlotBG[playerid][i]=CreatePlayerTextDraw(playerid,x,y,"_~w~");
        PlayerTextDrawLetterSize(playerid,ModelCatalogSlotBG[playerid][i],0.0,9.352381);
        PlayerTextDrawTextSize(playerid,ModelCatalogSlotBG[playerid][i],x+63.2,y+105.6);
        PlayerTextDrawAlignment(playerid,ModelCatalogSlotBG[playerid][i],1);
        PlayerTextDrawColor(playerid,ModelCatalogSlotBG[playerid][i],0xEDE6E600);
        PlayerTextDrawUseBox(playerid,ModelCatalogSlotBG[playerid][i],1);
        PlayerTextDrawBoxColor(playerid,ModelCatalogSlotBG[playerid][i],0x968A8AA0);
        PlayerTextDrawSetShadow(playerid,ModelCatalogSlotBG[playerid][i],0);
        PlayerTextDrawSetOutline(playerid,ModelCatalogSlotBG[playerid][i],0);
        PlayerTextDrawBackgroundColor(playerid,ModelCatalogSlotBG[playerid][i],0x000000FF);
        PlayerTextDrawFont(playerid,ModelCatalogSlotBG[playerid][i],1);
        PlayerTextDrawSetProportional(playerid,ModelCatalogSlotBG[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,ModelCatalogSlotBG[playerid][i],0);

        ModelCatalogPreview[playerid][i]=CreatePlayerTextDraw(playerid,x,y,"_~w~");
        PlayerTextDrawFont(playerid,ModelCatalogPreview[playerid][i],5);
        PlayerTextDrawTextSize(playerid,ModelCatalogPreview[playerid][i],63.0,99.0);
        PlayerTextDrawColor(playerid,ModelCatalogPreview[playerid][i],0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid,ModelCatalogPreview[playerid][i],1);
        PlayerTextDrawSetOutline(playerid,ModelCatalogPreview[playerid][i],1);
        PlayerTextDrawBackgroundColor(playerid,ModelCatalogPreview[playerid][i],0x00000096);
        PlayerTextDrawSetProportional(playerid,ModelCatalogPreview[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,ModelCatalogPreview[playerid][i],1);

        ModelCatalogId[playerid][i]=CreatePlayerTextDraw(playerid,ModelCatalogIdX[i],ModelCatalogIdY[i],"ID:0");
        PlayerTextDrawLetterSize(playerid,ModelCatalogId[playerid][i],0.735058,0.914286);
        PlayerTextDrawAlignment(playerid,ModelCatalogId[playerid][i],1);
        PlayerTextDrawColor(playerid,ModelCatalogId[playerid][i],0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid,ModelCatalogId[playerid][i],1);
        PlayerTextDrawSetOutline(playerid,ModelCatalogId[playerid][i],1);
        PlayerTextDrawBackgroundColor(playerid,ModelCatalogId[playerid][i],0x00000096);
        PlayerTextDrawFont(playerid,ModelCatalogId[playerid][i],1);
        PlayerTextDrawSetProportional(playerid,ModelCatalogId[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,ModelCatalogId[playerid][i],0);
    }

    ModelCatalogPrev[playerid]=CreatePlayerTextDraw(playerid,190.9,353.2,"<< Prev");
    PlayerTextDrawFont(playerid,ModelCatalogPrev[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogPrev[playerid],0.637,1.65);
    PlayerTextDrawColor(playerid,ModelCatalogPrev[playerid],0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid,ModelCatalogPrev[playerid],1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogPrev[playerid],1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogPrev[playerid],1);

    ModelCatalogNext[playerid]=CreatePlayerTextDraw(playerid,386.4,352.5,"Next>>");
    PlayerTextDrawFont(playerid,ModelCatalogNext[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogNext[playerid],0.637,1.65);
    PlayerTextDrawColor(playerid,ModelCatalogNext[playerid],0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid,ModelCatalogNext[playerid],1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogNext[playerid],1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogNext[playerid],1);

    ModelCatalogClose[playerid]=CreatePlayerTextDraw(playerid,307.4,351.5,"X");
    PlayerTextDrawFont(playerid,ModelCatalogClose[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogClose[playerid],1.25,1.85);
    PlayerTextDrawColor(playerid,ModelCatalogClose[playerid],0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid,ModelCatalogClose[playerid],1);
    PlayerTextDrawSetOutline(playerid,ModelCatalogClose[playerid],1);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogClose[playerid],1);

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
        if(modelid<=modelMax)
        {
            PlayerTextDrawSetPreviewModel(playerid,ModelCatalogPreview[playerid][i],modelid);
            if(ModelCatalogType[playerid]==MODEL_CATALOG_VEHICLE)
            {
                // Three-quarter view: show the vehicle body instead of its front grille.
                PlayerTextDrawSetPreviewRot(playerid,ModelCatalogPreview[playerid][i],0.0,0.0,-32.0,0.82);
                PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogPreview[playerid][i],1,1);
            }
            else
            {
                // Zoom out so the skin preview shows the full character, not only the head.
                PlayerTextDrawSetPreviewRot(playerid,ModelCatalogPreview[playerid][i],0.0,0.0,0.0,0.48);
            }
            new label[16];
            format(label,sizeof(label),"ID:%d",modelid);
            PlayerTextDrawSetString(playerid,ModelCatalogId[playerid][i],label);
            PlayerTextDrawShow(playerid,ModelCatalogSlotBG[playerid][i]);
            PlayerTextDrawShow(playerid,ModelCatalogPreview[playerid][i]);
            PlayerTextDrawShow(playerid,ModelCatalogId[playerid][i]);
        }
        else
        {
            PlayerTextDrawHide(playerid,ModelCatalogSlotBG[playerid][i]);
            PlayerTextDrawHide(playerid,ModelCatalogPreview[playerid][i]);
            PlayerTextDrawHide(playerid,ModelCatalogId[playerid][i]);
        }
    }
    PlayerTextDrawShow(playerid,ModelCatalogPanel[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogFooter[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogPrev[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogNext[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogClose[playerid]);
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
    for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
    {
        PlayerTextDrawHide(playerid,ModelCatalogSlotBG[playerid][i]);
        PlayerTextDrawHide(playerid,ModelCatalogPreview[playerid][i]);
        PlayerTextDrawHide(playerid,ModelCatalogId[playerid][i]);
    }
    PlayerTextDrawHide(playerid,ModelCatalogPanel[playerid]);
    PlayerTextDrawHide(playerid,ModelCatalogFooter[playerid]);
    PlayerTextDrawHide(playerid,ModelCatalogPrev[playerid]);
    PlayerTextDrawHide(playerid,ModelCatalogNext[playerid]);
    PlayerTextDrawHide(playerid,ModelCatalogClose[playerid]);
    CancelSelectTextDraw(playerid);
    ModelCatalogOpen[playerid]=false;
    return 1;
}
stock ModelCatalog_HandleClick(playerid,PlayerText:clicked)
{
    if(!ModelCatalogOpen[playerid]) return 0;
    if(clicked==ModelCatalogClose[playerid]) return ModelCatalog_Close(playerid);
    if(clicked==ModelCatalogPrev[playerid])
    {
        if(ModelCatalogPage[playerid]>0) ModelCatalogPage[playerid]--;
        return ModelCatalog_Render(playerid);
    }
    if(clicked==ModelCatalogNext[playerid])
    {
        new total=(ModelCatalog_Max(ModelCatalogType[playerid])-ModelCatalog_Min(ModelCatalogType[playerid]))+1;
        new pages=(total+MODEL_CATALOG_PAGE_SIZE-1)/MODEL_CATALOG_PAGE_SIZE;
        if(ModelCatalogPage[playerid]<pages-1) ModelCatalogPage[playerid]++;
        return ModelCatalog_Render(playerid);
    }
    for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
    {
        if(clicked==ModelCatalogPreview[playerid][i])
        {
            new modelid=ModelCatalog_Min(ModelCatalogType[playerid])+(ModelCatalogPage[playerid]*MODEL_CATALOG_PAGE_SIZE)+i;
            if(modelid>ModelCatalog_Max(ModelCatalogType[playerid])) return 1;
            ModelCatalogSelected[playerid]=modelid;
            if(ModelCatalogType[playerid]==MODEL_CATALOG_SKIN)
            {
                pData[playerid][pSkin]=modelid;
                SetPlayerSkin(playerid,modelid);
                UpdatePlayerData(playerid);
                Info(playerid,"Skin ID %d dipilih.",modelid);
            }
            else
            {
                SetPVarInt(playerid,"ModelCatalogVehicle",modelid);
                Info(playerid,"Vehicle model ID %d dipilih untuk referensi.",modelid);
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
        PlayerTextDrawDestroy(playerid,ModelCatalogPanel[playerid]);
        PlayerTextDrawDestroy(playerid,ModelCatalogFooter[playerid]);
        for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
        {
            PlayerTextDrawDestroy(playerid,ModelCatalogSlotBG[playerid][i]);
            PlayerTextDrawDestroy(playerid,ModelCatalogPreview[playerid][i]);
            PlayerTextDrawDestroy(playerid,ModelCatalogId[playerid][i]);
        }
        PlayerTextDrawDestroy(playerid,ModelCatalogPrev[playerid]);
        PlayerTextDrawDestroy(playerid,ModelCatalogNext[playerid]);
        PlayerTextDrawDestroy(playerid,ModelCatalogClose[playerid]);
    }
    ModelCatalogCreated[playerid]=false;
    ModelCatalogSelected[playerid]=-1;
    return 1;
}

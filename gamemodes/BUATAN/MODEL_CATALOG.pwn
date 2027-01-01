// Paginated 12-slot catalog aligned to the supplied skin.txt 6x2 layout.
#define MODEL_CATALOG_PAGE_SIZE 12

static const Float:ModelCatalogSlotX[MODEL_CATALOG_PAGE_SIZE] =
{
    113.3, 184.4, 253.3, 323.1, 393.1, 463.3,
    113.3, 183.1, 253.0, 323.1, 393.1, 463.1
};
static const Float:ModelCatalogSlotY[MODEL_CATALOG_PAGE_SIZE] =
{
    116.6, 116.2, 116.6, 116.6, 116.6, 116.4,
    224.9, 224.9, 224.9, 224.9, 224.9, 224.9
};

new bool:ModelCatalogOpen[MAX_PLAYERS],bool:ModelCatalogCreated[MAX_PLAYERS];
new ModelCatalogType[MAX_PLAYERS],ModelCatalogPage[MAX_PLAYERS],ModelCatalogSelected[MAX_PLAYERS];
new PlayerText:ModelCatalogPanel[MAX_PLAYERS];
new PlayerText:ModelCatalogFooter[MAX_PLAYERS];
new PlayerText:ModelCatalogTitle[MAX_PLAYERS];
new PlayerText:ModelCatalogSlotBG[MAX_PLAYERS][MODEL_CATALOG_PAGE_SIZE];
new PlayerText:ModelCatalogPreview[MAX_PLAYERS][MODEL_CATALOG_PAGE_SIZE];
new PlayerText:ModelCatalogId[MAX_PLAYERS][MODEL_CATALOG_PAGE_SIZE];
new PlayerText:ModelCatalogPrev[MAX_PLAYERS];
new PlayerText:ModelCatalogNext[MAX_PLAYERS];
new PlayerText:ModelCatalogClose[MAX_PLAYERS];
new PlayerText:ModelCatalogPageText[MAX_PLAYERS];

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
    PlayerTextDrawLetterSize(playerid,ModelCatalogPanel[playerid],0.0,22.1);
    PlayerTextDrawTextSize(playerid,ModelCatalogPanel[playerid],551.7,338.6);
    PlayerTextDrawUseBox(playerid,ModelCatalogPanel[playerid],1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogPanel[playerid],0x0E1117E8);
    PlayerTextDrawSetShadow(playerid,ModelCatalogPanel[playerid],0);

    ModelCatalogFooter[playerid]=CreatePlayerTextDraw(playerid,173.0,351.6,"_");
    PlayerTextDrawLetterSize(playerid,ModelCatalogFooter[playerid],0.0,4.15);
    PlayerTextDrawTextSize(playerid,ModelCatalogFooter[playerid],468.7,406.8);
    PlayerTextDrawUseBox(playerid,ModelCatalogFooter[playerid],1);
    PlayerTextDrawBoxColor(playerid,ModelCatalogFooter[playerid],0x17202DE8);
    PlayerTextDrawSetShadow(playerid,ModelCatalogFooter[playerid],0);

    ModelCatalogTitle[playerid]=CreatePlayerTextDraw(playerid,320.0,91.0,"MODEL CATALOG");
    PlayerTextDrawAlignment(playerid,ModelCatalogTitle[playerid],2);
    PlayerTextDrawFont(playerid,ModelCatalogTitle[playerid],2);
    PlayerTextDrawLetterSize(playerid,ModelCatalogTitle[playerid],0.22,1.0);
    PlayerTextDrawColor(playerid,ModelCatalogTitle[playerid],0xD69E36FF);
    PlayerTextDrawSetShadow(playerid,ModelCatalogTitle[playerid],0);

    for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
    {
        new Float:x=ModelCatalogSlotX[i];
        new Float:y=ModelCatalogSlotY[i];
        ModelCatalogSlotBG[playerid][i]=CreatePlayerTextDraw(playerid,x,y,"_");
        PlayerTextDrawLetterSize(playerid,ModelCatalogSlotBG[playerid][i],0.0,9.35);
        PlayerTextDrawTextSize(playerid,ModelCatalogSlotBG[playerid][i],x+63.0,y+100.0);
        PlayerTextDrawUseBox(playerid,ModelCatalogSlotBG[playerid][i],1);
        PlayerTextDrawBoxColor(playerid,ModelCatalogSlotBG[playerid][i],0x1A2430CC);
        PlayerTextDrawSetShadow(playerid,ModelCatalogSlotBG[playerid][i],0);

        ModelCatalogPreview[playerid][i]=CreatePlayerTextDraw(playerid,x,y,"");
        PlayerTextDrawFont(playerid,ModelCatalogPreview[playerid][i],5);
        PlayerTextDrawTextSize(playerid,ModelCatalogPreview[playerid][i],63.0,100.0);
        PlayerTextDrawColor(playerid,ModelCatalogPreview[playerid][i],0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid,ModelCatalogPreview[playerid][i],0);
        PlayerTextDrawSetSelectable(playerid,ModelCatalogPreview[playerid][i],1);

        ModelCatalogId[playerid][i]=CreatePlayerTextDraw(playerid,x+31.5,y+100.0,"ID: 0");
        PlayerTextDrawAlignment(playerid,ModelCatalogId[playerid][i],2);
        PlayerTextDrawFont(playerid,ModelCatalogId[playerid][i],1);
        PlayerTextDrawLetterSize(playerid,ModelCatalogId[playerid][i],0.12,0.55);
        PlayerTextDrawColor(playerid,ModelCatalogId[playerid][i],0xF5F7FAFF);
        PlayerTextDrawSetShadow(playerid,ModelCatalogId[playerid][i],1);
    }

    ModelCatalogPrev[playerid]=CreatePlayerTextDraw(playerid,190.9,353.2,"<< Prev");
    PlayerTextDrawFont(playerid,ModelCatalogPrev[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogPrev[playerid],0.25,1.0);
    PlayerTextDrawTextSize(playerid,ModelCatalogPrev[playerid],250.0,380.0);
    PlayerTextDrawColor(playerid,ModelCatalogPrev[playerid],0xD69E36FF);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogPrev[playerid],1);

    ModelCatalogPageText[playerid]=CreatePlayerTextDraw(playerid,320.0,384.0,"1 / 1");
    PlayerTextDrawAlignment(playerid,ModelCatalogPageText[playerid],2);
    PlayerTextDrawFont(playerid,ModelCatalogPageText[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogPageText[playerid],0.14,0.65);
    PlayerTextDrawColor(playerid,ModelCatalogPageText[playerid],0xF5F7FAFF);

    ModelCatalogNext[playerid]=CreatePlayerTextDraw(playerid,386.4,352.5,"Next >>");
    PlayerTextDrawFont(playerid,ModelCatalogNext[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogNext[playerid],0.25,1.0);
    PlayerTextDrawTextSize(playerid,ModelCatalogNext[playerid],462.0,380.0);
    PlayerTextDrawColor(playerid,ModelCatalogNext[playerid],0xD69E36FF);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogNext[playerid],1);

    ModelCatalogClose[playerid]=CreatePlayerTextDraw(playerid,307.4,351.5,"X");
    PlayerTextDrawFont(playerid,ModelCatalogClose[playerid],1);
    PlayerTextDrawLetterSize(playerid,ModelCatalogClose[playerid],0.4,1.2);
    PlayerTextDrawTextSize(playerid,ModelCatalogClose[playerid],330.0,380.0);
    PlayerTextDrawColor(playerid,ModelCatalogClose[playerid],0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid,ModelCatalogClose[playerid],1);
    ModelCatalogCreated[playerid]=true;
    return 1;
}
stock ModelCatalog_Render(playerid)
{
    ModelCatalog_Create(playerid);
    if(ModelCatalogType[playerid]==MODEL_CATALOG_SKIN)
        PlayerTextDrawSetString(playerid,ModelCatalogTitle[playerid],"SKIN CATALOG");
    else
        PlayerTextDrawSetString(playerid,ModelCatalogTitle[playerid],"VEHICLE CATALOG");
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
            PlayerTextDrawSetPreviewRot(playerid,ModelCatalogPreview[playerid][i],0.0,0.0,0.0,1.0);
            if(ModelCatalogType[playerid]==MODEL_CATALOG_VEHICLE)
                PlayerTextDrawSetPreviewVehCol(playerid,ModelCatalogPreview[playerid][i],1,1);
            new label[24];
            format(label,sizeof(label),"ID: %d",modelid);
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
    new pageLabel[24];
    format(pageLabel,sizeof(pageLabel),"%d / %d",ModelCatalogPage[playerid]+1,pages);
    PlayerTextDrawSetString(playerid,ModelCatalogPageText[playerid],pageLabel);
    PlayerTextDrawShow(playerid,ModelCatalogPanel[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogFooter[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogTitle[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogPrev[playerid]);
    PlayerTextDrawShow(playerid,ModelCatalogPageText[playerid]);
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
    PlayerTextDrawHide(playerid,ModelCatalogTitle[playerid]);
    PlayerTextDrawHide(playerid,ModelCatalogPrev[playerid]);
    PlayerTextDrawHide(playerid,ModelCatalogPageText[playerid]);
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
        PlayerTextDrawDestroy(playerid,ModelCatalogTitle[playerid]);
        for(new i;i<MODEL_CATALOG_PAGE_SIZE;i++)
        {
            PlayerTextDrawDestroy(playerid,ModelCatalogSlotBG[playerid][i]);
            PlayerTextDrawDestroy(playerid,ModelCatalogPreview[playerid][i]);
            PlayerTextDrawDestroy(playerid,ModelCatalogId[playerid][i]);
        }
        PlayerTextDrawDestroy(playerid,ModelCatalogPrev[playerid]);
        PlayerTextDrawDestroy(playerid,ModelCatalogPageText[playerid]);
        PlayerTextDrawDestroy(playerid,ModelCatalogNext[playerid]);
        PlayerTextDrawDestroy(playerid,ModelCatalogClose[playerid]);
    }
    ModelCatalogCreated[playerid]=false;
    ModelCatalogSelected[playerid]=-1;
    return 1;
}

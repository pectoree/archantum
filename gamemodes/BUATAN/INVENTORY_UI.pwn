// Archantum inventory TextDraw. Backend capacity and data stay in InventoryData.
#define INV_UI_AMOUNT 0x7E60
#define INV_UI_PAGE_SIZE 20
new bool:InventoryUI_Created[MAX_PLAYERS],bool:InventoryUI_OpenState[MAX_PLAYERS];
new bool:InventoryUI_BackpackPage[MAX_PLAYERS];
new InventoryUI_BackpackId[MAX_PLAYERS];
new InventoryUI_Page[MAX_PLAYERS],InventoryUI_SelectedSlot[MAX_PLAYERS],InventoryUI_Amount[MAX_PLAYERS];
new InventoryUI_SlotMap[MAX_PLAYERS][INV_UI_PAGE_SIZE];
new PlayerText:Inv_PagePrev[MAX_PLAYERS],PlayerText:Inv_PageNext[MAX_PLAYERS];
new PlayerText:Inv_TabPlayer[MAX_PLAYERS],PlayerText:Inv_TabBackpack[MAX_PLAYERS];

/* 
    Author : Sambabee
    YT : https://youtube.com/@sambabee?si=V-0PdwSzYgLsntSI
    Discord : https://discord.gg/6qSperUkKC
*/

new PlayerText:Inv_CharBG[MAX_PLAYERS];
new PlayerText:Inv_CharPreview[MAX_PLAYERS];
new PlayerText:Inv_NameBar[MAX_PLAYERS];
new PlayerText:Inv_NameText[MAX_PLAYERS];

new PlayerText:Inv_WeightBG[MAX_PLAYERS];
new PlayerText:Inv_WeightFill[MAX_PLAYERS];
new PlayerText:Inv_WeightText[MAX_PLAYERS];

new PlayerText:Inv_SlotBG[MAX_PLAYERS][20];
new PlayerText:Inv_SlotBar[MAX_PLAYERS][20];
new PlayerText:Inv_SlotModel[MAX_PLAYERS][20];
new PlayerText:Inv_SlotAmount[MAX_PLAYERS][20];
new PlayerText:Inv_SlotName[MAX_PLAYERS][20];

new PlayerText:Inv_BtnAmount[MAX_PLAYERS];
new PlayerText:Inv_BtnUse[MAX_PLAYERS];
new PlayerText:Inv_BtnGive[MAX_PLAYERS];
new PlayerText:Inv_BtnDrop[MAX_PLAYERS];
new PlayerText:Inv_BtnClose[MAX_PLAYERS];

forward InventoryUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[]);

stock InventoryUI_Create(playerid)
{
    if(InventoryUI_Created[playerid]) return 1;
    Inv_CharBG[playerid] = CreatePlayerTextDraw(playerid, 136.0, 112.0, "_");
    PlayerTextDrawFont(playerid, Inv_CharBG[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_CharBG[playerid], 0.0, 21.8);
    PlayerTextDrawTextSize(playerid, Inv_CharBG[playerid], 242.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_CharBG[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_CharBG[playerid], 0x0E1117EE);
    
    Inv_CharPreview[playerid] = CreatePlayerTextDraw(playerid, 136.0, 112.0, "");
    PlayerTextDrawFont(playerid, Inv_CharPreview[playerid], 5);
    PlayerTextDrawTextSize(playerid, Inv_CharPreview[playerid], 106.0, 192.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_CharPreview[playerid], 0x00000000);
    PlayerTextDrawColor(playerid, Inv_CharPreview[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetPreviewModel(playerid, Inv_CharPreview[playerid], 299);
    PlayerTextDrawSetPreviewRot(playerid, Inv_CharPreview[playerid], -10.0, 0.0, -15.0, 1.0);
    
    Inv_NameBar[playerid] = CreatePlayerTextDraw(playerid, 136.0, 308.0, "_");
    PlayerTextDrawFont(playerid, Inv_NameBar[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_NameBar[playerid], 0.0, 1.55);
    PlayerTextDrawTextSize(playerid, Inv_NameBar[playerid], 242.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_NameBar[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_NameBar[playerid], 0xD69E36FF);
    
    Inv_NameText[playerid] = CreatePlayerTextDraw(playerid, 189.0, 310.5, "Babe_Elboseng");
    PlayerTextDrawFont(playerid, Inv_NameText[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_NameText[playerid], 0.22, 1.0);
    PlayerTextDrawAlignment(playerid, Inv_NameText[playerid], 2);
    PlayerTextDrawColor(playerid, Inv_NameText[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_NameText[playerid], 0);
    
    Inv_WeightBG[playerid] = CreatePlayerTextDraw(playerid, 250.0, 114.0, "_");
    PlayerTextDrawFont(playerid, Inv_WeightBG[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_WeightBG[playerid], 0.0, 1.3);
    PlayerTextDrawTextSize(playerid, Inv_WeightBG[playerid], 502.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_WeightBG[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_WeightBG[playerid], 0x1A2430AA);
    
    Inv_WeightFill[playerid] = CreatePlayerTextDraw(playerid, 250.0, 114.0, "_");
    PlayerTextDrawFont(playerid, Inv_WeightFill[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_WeightFill[playerid], 0.0, 1.3);
    PlayerTextDrawTextSize(playerid, Inv_WeightFill[playerid], 350.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_WeightFill[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_WeightFill[playerid], 0xD69E36CC);
    
    Inv_WeightText[playerid] = CreatePlayerTextDraw(playerid, 376.0, 115.5, "1.20 / 20.00 KG");
    PlayerTextDrawFont(playerid, Inv_WeightText[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_WeightText[playerid], 0.20, 0.95);
    PlayerTextDrawAlignment(playerid, Inv_WeightText[playerid], 2);
    PlayerTextDrawColor(playerid, Inv_WeightText[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_WeightText[playerid], 1);
    PlayerTextDrawSetShadow(playerid, Inv_WeightText[playerid], 0);
    
    Inv_SlotBG[playerid][0] = CreatePlayerTextDraw(playerid, 250.0, 132.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][0], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][0], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][0], 296.0, 165.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][0], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][0], 1);
    
    Inv_SlotBar[playerid][0] = CreatePlayerTextDraw(playerid, 250.0, 165.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][0], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][0], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][0], 296.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][0], 0xD69E36FF);
    
    Inv_SlotModel[playerid][0] = CreatePlayerTextDraw(playerid, 255.0, 133.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][0], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][0], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][0], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][0], 1212);
    
    Inv_SlotAmount[playerid][0] = CreatePlayerTextDraw(playerid, 294.0, 133.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][0], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][0], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][0], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][0], 1);
    
    Inv_SlotName[playerid][0] = CreatePlayerTextDraw(playerid, 273.0, 165.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][0], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][0], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][0], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][0], 0);
    
    Inv_SlotBG[playerid][1] = CreatePlayerTextDraw(playerid, 301.0, 132.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][1], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][1], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][1], 347.0, 165.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][1], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][1], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][1], 1);
    
    Inv_SlotBar[playerid][1] = CreatePlayerTextDraw(playerid, 301.0, 165.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][1], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][1], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][1], 347.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][1], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][1], 0xD69E36FF);
    
    Inv_SlotModel[playerid][1] = CreatePlayerTextDraw(playerid, 306.0, 133.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][1], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][1], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][1], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][1], 11738);
    
    Inv_SlotAmount[playerid][1] = CreatePlayerTextDraw(playerid, 345.0, 133.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][1], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][1], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][1], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][1], 1);
    
    Inv_SlotName[playerid][1] = CreatePlayerTextDraw(playerid, 324.0, 165.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][1], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][1], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][1], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][1], 0);
    
    Inv_SlotBG[playerid][2] = CreatePlayerTextDraw(playerid, 352.0, 132.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][2], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][2], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][2], 398.0, 165.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][2], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][2], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][2], 1);
    
    Inv_SlotBar[playerid][2] = CreatePlayerTextDraw(playerid, 352.0, 165.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][2], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][2], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][2], 398.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][2], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][2], 0xD69E36FF);
    
    Inv_SlotModel[playerid][2] = CreatePlayerTextDraw(playerid, 357.0, 133.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][2], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][2], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][2], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][2], 11738);
    
    Inv_SlotAmount[playerid][2] = CreatePlayerTextDraw(playerid, 396.0, 133.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][2], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][2], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][2], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][2], 1);
    
    Inv_SlotName[playerid][2] = CreatePlayerTextDraw(playerid, 375.0, 165.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][2], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][2], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][2], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][2], 0);
    
    Inv_SlotBG[playerid][3] = CreatePlayerTextDraw(playerid, 403.0, 132.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][3], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][3], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][3], 449.0, 165.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][3], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][3], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][3], 1);
    
    Inv_SlotBar[playerid][3] = CreatePlayerTextDraw(playerid, 403.0, 165.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][3], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][3], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][3], 449.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][3], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][3], 0xD69E36FF);
    
    Inv_SlotModel[playerid][3] = CreatePlayerTextDraw(playerid, 408.0, 133.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][3], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][3], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][3], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][3], 11738);
    
    Inv_SlotAmount[playerid][3] = CreatePlayerTextDraw(playerid, 447.0, 133.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][3], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][3], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][3], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][3], 1);
    
    Inv_SlotName[playerid][3] = CreatePlayerTextDraw(playerid, 426.0, 165.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][3], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][3], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][3], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][3], 0);
    
    Inv_SlotBG[playerid][4] = CreatePlayerTextDraw(playerid, 454.0, 132.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][4], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][4], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][4], 500.0, 165.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][4], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][4], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][4], 1);
    
    Inv_SlotBar[playerid][4] = CreatePlayerTextDraw(playerid, 454.0, 165.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][4], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][4], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][4], 500.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][4], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][4], 0xD69E36FF);
    
    Inv_SlotModel[playerid][4] = CreatePlayerTextDraw(playerid, 459.0, 133.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][4], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][4], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][4], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][4], 11738);
    
    Inv_SlotAmount[playerid][4] = CreatePlayerTextDraw(playerid, 498.0, 133.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][4], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][4], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][4], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][4], 1);
    
    Inv_SlotName[playerid][4] = CreatePlayerTextDraw(playerid, 477.0, 165.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][4], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][4], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][4], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][4], 0);
    
    Inv_SlotBG[playerid][5] = CreatePlayerTextDraw(playerid, 250.0, 179.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][5], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][5], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][5], 296.0, 212.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][5], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][5], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][5], 1);
    
    Inv_SlotBar[playerid][5] = CreatePlayerTextDraw(playerid, 250.0, 212.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][5], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][5], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][5], 296.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][5], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][5], 0xD69E36FF);
    
    Inv_SlotModel[playerid][5] = CreatePlayerTextDraw(playerid, 255.0, 180.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][5], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][5], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][5], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][5], 11738);
    
    Inv_SlotAmount[playerid][5] = CreatePlayerTextDraw(playerid, 294.0, 180.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][5], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][5], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][5], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][5], 1);
    
    Inv_SlotName[playerid][5] = CreatePlayerTextDraw(playerid, 273.0, 212.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][5], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][5], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][5], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][5], 0);
    
    Inv_SlotBG[playerid][6] = CreatePlayerTextDraw(playerid, 301.0, 179.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][6], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][6], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][6], 347.0, 212.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][6], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][6], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][6], 1);
    
    Inv_SlotBar[playerid][6] = CreatePlayerTextDraw(playerid, 301.0, 212.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][6], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][6], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][6], 347.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][6], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][6], 0xD69E36FF);
    
    Inv_SlotModel[playerid][6] = CreatePlayerTextDraw(playerid, 306.0, 180.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][6], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][6], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][6], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][6], 11738);
    
    Inv_SlotAmount[playerid][6] = CreatePlayerTextDraw(playerid, 345.0, 180.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][6], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][6], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][6], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][6], 1);
    
    Inv_SlotName[playerid][6] = CreatePlayerTextDraw(playerid, 324.0, 212.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][6], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][6], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][6], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][6], 0);
    
    Inv_SlotBG[playerid][7] = CreatePlayerTextDraw(playerid, 352.0, 179.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][7], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][7], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][7], 398.0, 212.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][7], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][7], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][7], 1);
    
    Inv_SlotBar[playerid][7] = CreatePlayerTextDraw(playerid, 352.0, 212.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][7], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][7], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][7], 398.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][7], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][7], 0xD69E36FF);
    
    Inv_SlotModel[playerid][7] = CreatePlayerTextDraw(playerid, 357.0, 180.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][7], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][7], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][7], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][7], 11738);
    
    Inv_SlotAmount[playerid][7] = CreatePlayerTextDraw(playerid, 396.0, 180.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][7], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][7], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][7], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][7], 1);
    
    Inv_SlotName[playerid][7] = CreatePlayerTextDraw(playerid, 375.0, 212.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][7], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][7], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][7], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][7], 0);
    
    Inv_SlotBG[playerid][8] = CreatePlayerTextDraw(playerid, 403.0, 179.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][8], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][8], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][8], 449.0, 212.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][8], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][8], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][8], 1);
    
    Inv_SlotBar[playerid][8] = CreatePlayerTextDraw(playerid, 403.0, 212.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][8], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][8], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][8], 449.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][8], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][8], 0xD69E36FF);
    
    Inv_SlotModel[playerid][8] = CreatePlayerTextDraw(playerid, 408.0, 180.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][8], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][8], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][8], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][8], 11738);
    
    Inv_SlotAmount[playerid][8] = CreatePlayerTextDraw(playerid, 447.0, 180.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][8], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][8], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][8], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][8], 1);
    
    Inv_SlotName[playerid][8] = CreatePlayerTextDraw(playerid, 426.0, 212.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][8], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][8], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][8], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][8], 0);
    
    Inv_SlotBG[playerid][9] = CreatePlayerTextDraw(playerid, 454.0, 179.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][9], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][9], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][9], 500.0, 212.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][9], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][9], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][9], 1);
    
    Inv_SlotBar[playerid][9] = CreatePlayerTextDraw(playerid, 454.0, 212.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][9], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][9], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][9], 500.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][9], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][9], 0xD69E36FF);
    
    Inv_SlotModel[playerid][9] = CreatePlayerTextDraw(playerid, 459.0, 180.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][9], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][9], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][9], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][9], 11738);
    
    Inv_SlotAmount[playerid][9] = CreatePlayerTextDraw(playerid, 498.0, 180.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][9], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][9], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][9], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][9], 1);
    
    Inv_SlotName[playerid][9] = CreatePlayerTextDraw(playerid, 477.0, 212.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][9], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][9], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][9], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][9], 0);
    
    Inv_SlotBG[playerid][10] = CreatePlayerTextDraw(playerid, 250.0, 226.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][10], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][10], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][10], 296.0, 259.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][10], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][10], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][10], 1);
    
    Inv_SlotBar[playerid][10] = CreatePlayerTextDraw(playerid, 250.0, 259.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][10], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][10], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][10], 296.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][10], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][10], 0xD69E36FF);
    
    Inv_SlotModel[playerid][10] = CreatePlayerTextDraw(playerid, 255.0, 227.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][10], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][10], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][10], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][10], 11738);
    
    Inv_SlotAmount[playerid][10] = CreatePlayerTextDraw(playerid, 294.0, 227.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][10], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][10], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][10], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][10], 1);
    
    Inv_SlotName[playerid][10] = CreatePlayerTextDraw(playerid, 273.0, 259.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][10], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][10], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][10], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][10], 0);
    
    Inv_SlotBG[playerid][11] = CreatePlayerTextDraw(playerid, 301.0, 226.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][11], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][11], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][11], 347.0, 259.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][11], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][11], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][11], 1);
    
    Inv_SlotBar[playerid][11] = CreatePlayerTextDraw(playerid, 301.0, 259.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][11], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][11], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][11], 347.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][11], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][11], 0xD69E36FF);
    
    Inv_SlotModel[playerid][11] = CreatePlayerTextDraw(playerid, 306.0, 227.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][11], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][11], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][11], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][11], 11738);
    
    Inv_SlotAmount[playerid][11] = CreatePlayerTextDraw(playerid, 345.0, 227.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][11], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][11], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][11], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][11], 1);
    
    Inv_SlotName[playerid][11] = CreatePlayerTextDraw(playerid, 324.0, 259.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][11], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][11], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][11], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][11], 0);
    
    Inv_SlotBG[playerid][12] = CreatePlayerTextDraw(playerid, 352.0, 226.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][12], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][12], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][12], 398.0, 259.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][12], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][12], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][12], 1);
    
    Inv_SlotBar[playerid][12] = CreatePlayerTextDraw(playerid, 352.0, 259.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][12], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][12], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][12], 398.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][12], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][12], 0xD69E36FF);
    
    Inv_SlotModel[playerid][12] = CreatePlayerTextDraw(playerid, 357.0, 227.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][12], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][12], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][12], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][12], 11738);
    
    Inv_SlotAmount[playerid][12] = CreatePlayerTextDraw(playerid, 396.0, 227.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][12], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][12], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][12], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][12], 1);
    
    Inv_SlotName[playerid][12] = CreatePlayerTextDraw(playerid, 375.0, 259.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][12], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][12], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][12], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][12], 0);
    
    Inv_SlotBG[playerid][13] = CreatePlayerTextDraw(playerid, 403.0, 226.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][13], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][13], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][13], 449.0, 259.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][13], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][13], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][13], 1);
    
    Inv_SlotBar[playerid][13] = CreatePlayerTextDraw(playerid, 403.0, 259.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][13], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][13], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][13], 449.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][13], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][13], 0xD69E36FF);
    
    Inv_SlotModel[playerid][13] = CreatePlayerTextDraw(playerid, 408.0, 227.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][13], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][13], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][13], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][13], 11738);
    
    Inv_SlotAmount[playerid][13] = CreatePlayerTextDraw(playerid, 447.0, 227.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][13], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][13], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][13], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][13], 1);
    
    Inv_SlotName[playerid][13] = CreatePlayerTextDraw(playerid, 426.0, 259.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][13], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][13], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][13], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][13], 0);
    
    Inv_SlotBG[playerid][14] = CreatePlayerTextDraw(playerid, 454.0, 226.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][14], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][14], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][14], 500.0, 259.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][14], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][14], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][14], 1);
    
    Inv_SlotBar[playerid][14] = CreatePlayerTextDraw(playerid, 454.0, 259.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][14], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][14], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][14], 500.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][14], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][14], 0xD69E36FF);
    
    Inv_SlotModel[playerid][14] = CreatePlayerTextDraw(playerid, 459.0, 227.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][14], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][14], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][14], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][14], 11738);
    
    Inv_SlotAmount[playerid][14] = CreatePlayerTextDraw(playerid, 498.0, 227.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][14], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][14], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][14], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][14], 1);
    
    Inv_SlotName[playerid][14] = CreatePlayerTextDraw(playerid, 477.0, 259.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][14], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][14], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][14], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][14], 0);
    
    Inv_SlotBG[playerid][15] = CreatePlayerTextDraw(playerid, 250.0, 273.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][15], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][15], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][15], 296.0, 306.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][15], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][15], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][15], 1);
    
    Inv_SlotBar[playerid][15] = CreatePlayerTextDraw(playerid, 250.0, 306.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][15], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][15], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][15], 296.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][15], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][15], 0xD69E36FF);
    
    Inv_SlotModel[playerid][15] = CreatePlayerTextDraw(playerid, 255.0, 274.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][15], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][15], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][15], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][15], 11738);
    
    Inv_SlotAmount[playerid][15] = CreatePlayerTextDraw(playerid, 294.0, 274.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][15], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][15], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][15], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][15], 1);
    
    Inv_SlotName[playerid][15] = CreatePlayerTextDraw(playerid, 273.0, 306.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][15], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][15], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][15], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][15], 0);
    
    Inv_SlotBG[playerid][16] = CreatePlayerTextDraw(playerid, 301.0, 273.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][16], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][16], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][16], 347.0, 306.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][16], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][16], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][16], 1);
    
    Inv_SlotBar[playerid][16] = CreatePlayerTextDraw(playerid, 301.0, 306.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][16], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][16], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][16], 347.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][16], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][16], 0xD69E36FF);
    
    Inv_SlotModel[playerid][16] = CreatePlayerTextDraw(playerid, 306.0, 274.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][16], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][16], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][16], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][16], 11738);
    
    Inv_SlotAmount[playerid][16] = CreatePlayerTextDraw(playerid, 345.0, 274.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][16], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][16], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][16], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][16], 1);
    
    Inv_SlotName[playerid][16] = CreatePlayerTextDraw(playerid, 324.0, 306.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][16], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][16], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][16], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][16], 0);
    
    Inv_SlotBG[playerid][17] = CreatePlayerTextDraw(playerid, 352.0, 273.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][17], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][17], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][17], 398.0, 306.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][17], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][17], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][17], 1);
    
    Inv_SlotBar[playerid][17] = CreatePlayerTextDraw(playerid, 352.0, 306.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][17], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][17], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][17], 398.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][17], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][17], 0xD69E36FF);
    
    Inv_SlotModel[playerid][17] = CreatePlayerTextDraw(playerid, 357.0, 274.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][17], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][17], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][17], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][17], 11738);
    
    Inv_SlotAmount[playerid][17] = CreatePlayerTextDraw(playerid, 396.0, 274.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][17], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][17], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][17], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][17], 1);
    
    Inv_SlotName[playerid][17] = CreatePlayerTextDraw(playerid, 375.0, 306.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][17], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][17], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][17], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][17], 0);
    
    Inv_SlotBG[playerid][18] = CreatePlayerTextDraw(playerid, 403.0, 273.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][18], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][18], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][18], 449.0, 306.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][18], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][18], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][18], 1);
    
    Inv_SlotBar[playerid][18] = CreatePlayerTextDraw(playerid, 403.0, 306.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][18], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][18], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][18], 449.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][18], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][18], 0xD69E36FF);
    
    Inv_SlotModel[playerid][18] = CreatePlayerTextDraw(playerid, 408.0, 274.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][18], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][18], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][18], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][18], 11738);
    
    Inv_SlotAmount[playerid][18] = CreatePlayerTextDraw(playerid, 447.0, 274.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][18], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][18], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][18], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][18], 1);
    
    Inv_SlotName[playerid][18] = CreatePlayerTextDraw(playerid, 426.0, 306.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][18], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][18], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][18], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][18], 0);
    
    Inv_SlotBG[playerid][19] = CreatePlayerTextDraw(playerid, 454.0, 273.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBG[playerid][19], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBG[playerid][19], 0.0, 4.45);
    PlayerTextDrawTextSize(playerid, Inv_SlotBG[playerid][19], 500.0, 306.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBG[playerid][19], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBG[playerid][19], 0x202A3699);
    PlayerTextDrawSetSelectable(playerid, Inv_SlotBG[playerid][19], 1);
    
    Inv_SlotBar[playerid][19] = CreatePlayerTextDraw(playerid, 454.0, 306.0, "_");
    PlayerTextDrawFont(playerid, Inv_SlotBar[playerid][19], 1);
    PlayerTextDrawLetterSize(playerid, Inv_SlotBar[playerid][19], 0.0, 0.9);
    PlayerTextDrawTextSize(playerid, Inv_SlotBar[playerid][19], 500.0, 0.0);
    PlayerTextDrawUseBox(playerid, Inv_SlotBar[playerid][19], 1);
    PlayerTextDrawBoxColor(playerid, Inv_SlotBar[playerid][19], 0xD69E36FF);
    
    Inv_SlotModel[playerid][19] = CreatePlayerTextDraw(playerid, 459.0, 274.0, "");
    PlayerTextDrawFont(playerid, Inv_SlotModel[playerid][19], 5);
    PlayerTextDrawTextSize(playerid, Inv_SlotModel[playerid][19], 36.0, 30.0);
    PlayerTextDrawBackgroundColor(playerid, Inv_SlotModel[playerid][19], 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, Inv_SlotModel[playerid][19], 11738);
    
    Inv_SlotAmount[playerid][19] = CreatePlayerTextDraw(playerid, 498.0, 274.0, "1x");
    PlayerTextDrawLetterSize(playerid, Inv_SlotAmount[playerid][19], 0.16, 0.78);
    PlayerTextDrawAlignment(playerid, Inv_SlotAmount[playerid][19], 3);
    PlayerTextDrawColor(playerid, Inv_SlotAmount[playerid][19], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, Inv_SlotAmount[playerid][19], 1);
    
    Inv_SlotName[playerid][19] = CreatePlayerTextDraw(playerid, 477.0, 306.2, "Bandage");
    PlayerTextDrawLetterSize(playerid, Inv_SlotName[playerid][19], 0.15, 0.75);
    PlayerTextDrawAlignment(playerid, Inv_SlotName[playerid][19], 2);
    PlayerTextDrawColor(playerid, Inv_SlotName[playerid][19], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_SlotName[playerid][19], 0);
    
    Inv_BtnAmount[playerid] = CreatePlayerTextDraw(playerid, 250.0, 326.0, "AMOUNT");
    PlayerTextDrawFont(playerid, Inv_BtnAmount[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_BtnAmount[playerid], 0.18, 1.15);
    PlayerTextDrawTextSize(playerid, Inv_BtnAmount[playerid], 296.0, 341.0);
    PlayerTextDrawUseBox(playerid, Inv_BtnAmount[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_BtnAmount[playerid], 0x202A36EE);
    PlayerTextDrawColor(playerid, Inv_BtnAmount[playerid], 0xD69E36FF);
    PlayerTextDrawSetSelectable(playerid, Inv_BtnAmount[playerid], 1);
    
    Inv_BtnUse[playerid] = CreatePlayerTextDraw(playerid, 301.0, 326.0, "  USE");
    PlayerTextDrawFont(playerid, Inv_BtnUse[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_BtnUse[playerid], 0.18, 1.15);
    PlayerTextDrawTextSize(playerid, Inv_BtnUse[playerid], 347.0, 341.0);
    PlayerTextDrawUseBox(playerid, Inv_BtnUse[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_BtnUse[playerid], 0xD69E36EE);
    PlayerTextDrawColor(playerid, Inv_BtnUse[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid, Inv_BtnUse[playerid], 1);
    
    Inv_BtnGive[playerid] = CreatePlayerTextDraw(playerid, 352.0, 326.0, " GIVE");
    PlayerTextDrawFont(playerid, Inv_BtnGive[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_BtnGive[playerid], 0.18, 1.15);
    PlayerTextDrawTextSize(playerid, Inv_BtnGive[playerid], 398.0, 341.0);
    PlayerTextDrawUseBox(playerid, Inv_BtnGive[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_BtnGive[playerid], 0xD69E36EE);
    PlayerTextDrawColor(playerid, Inv_BtnGive[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid, Inv_BtnGive[playerid], 1);
    
    Inv_BtnDrop[playerid] = CreatePlayerTextDraw(playerid, 403.0, 326.0, " DROP");
    PlayerTextDrawFont(playerid, Inv_BtnDrop[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_BtnDrop[playerid], 0.18, 1.15);
    PlayerTextDrawTextSize(playerid, Inv_BtnDrop[playerid], 449.0, 341.0);
    PlayerTextDrawUseBox(playerid, Inv_BtnDrop[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_BtnDrop[playerid], 0xC0392BEE);
    PlayerTextDrawColor(playerid, Inv_BtnDrop[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid, Inv_BtnDrop[playerid], 1);
    
    Inv_BtnClose[playerid] = CreatePlayerTextDraw(playerid, 454.0, 326.0, "CLOSE");
    PlayerTextDrawFont(playerid, Inv_BtnClose[playerid], 1);
    PlayerTextDrawLetterSize(playerid, Inv_BtnClose[playerid], 0.18, 1.15);
    PlayerTextDrawTextSize(playerid, Inv_BtnClose[playerid], 500.0, 341.0);
    PlayerTextDrawUseBox(playerid, Inv_BtnClose[playerid], 1);
    PlayerTextDrawBoxColor(playerid, Inv_BtnClose[playerid], 0x1A2430EE);
    PlayerTextDrawColor(playerid, Inv_BtnClose[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid, Inv_BtnClose[playerid], 1);

    Inv_PagePrev[playerid] = CreatePlayerTextDraw(playerid, 474.0, 115.0, "<");
    PlayerTextDrawFont(playerid, Inv_PagePrev[playerid], 2);
    PlayerTextDrawLetterSize(playerid, Inv_PagePrev[playerid], 0.20, 0.95);
    PlayerTextDrawAlignment(playerid, Inv_PagePrev[playerid], 2);
    PlayerTextDrawColor(playerid, Inv_PagePrev[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_PagePrev[playerid], 0);
    PlayerTextDrawSetOutline(playerid, Inv_PagePrev[playerid], 1);
    PlayerTextDrawTextSize(playerid, Inv_PagePrev[playerid], 14.0, 13.0);
    PlayerTextDrawSetSelectable(playerid, Inv_PagePrev[playerid], 1);

    Inv_PageNext[playerid] = CreatePlayerTextDraw(playerid, 492.0, 115.0, ">");
    PlayerTextDrawFont(playerid, Inv_PageNext[playerid], 2);
    PlayerTextDrawLetterSize(playerid, Inv_PageNext[playerid], 0.20, 0.95);
    PlayerTextDrawAlignment(playerid, Inv_PageNext[playerid], 2);
    PlayerTextDrawColor(playerid, Inv_PageNext[playerid], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, Inv_PageNext[playerid], 0);
    PlayerTextDrawSetOutline(playerid, Inv_PageNext[playerid], 1);
    PlayerTextDrawTextSize(playerid, Inv_PageNext[playerid], 14.0, 13.0);
    PlayerTextDrawSetSelectable(playerid, Inv_PageNext[playerid], 1);

    Inv_TabPlayer[playerid]=CreatePlayerTextDraw(playerid,263.0,91.0,"PLAYER");
    PlayerTextDrawFont(playerid,Inv_TabPlayer[playerid],1);
    PlayerTextDrawLetterSize(playerid,Inv_TabPlayer[playerid],0.18,0.9);
    PlayerTextDrawTextSize(playerid,Inv_TabPlayer[playerid],310.0,105.0);
    PlayerTextDrawUseBox(playerid,Inv_TabPlayer[playerid],1);
    PlayerTextDrawBoxColor(playerid,Inv_TabPlayer[playerid],0xD69E36EE);
    PlayerTextDrawColor(playerid,Inv_TabPlayer[playerid],0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid,Inv_TabPlayer[playerid],1);

    Inv_TabBackpack[playerid]=CreatePlayerTextDraw(playerid,335.0,91.0,"BACKPACK");
    PlayerTextDrawFont(playerid,Inv_TabBackpack[playerid],1);
    PlayerTextDrawLetterSize(playerid,Inv_TabBackpack[playerid],0.18,0.9);
    PlayerTextDrawTextSize(playerid,Inv_TabBackpack[playerid],397.0,105.0);
    PlayerTextDrawUseBox(playerid,Inv_TabBackpack[playerid],1);
    PlayerTextDrawBoxColor(playerid,Inv_TabBackpack[playerid],0x202A36EE);
    PlayerTextDrawColor(playerid,Inv_TabBackpack[playerid],0xF5F7FAFF);
    PlayerTextDrawSetSelectable(playerid,Inv_TabBackpack[playerid],1);

    InventoryUI_Created[playerid]=true;
    return 1;
}
stock InventoryUI_Hide(playerid)
{
    if(InventoryUI_Created[playerid])
    {
        if(InventoryUI_OpenState[playerid]) CancelSelectTextDraw(playerid);
        PlayerTextDrawDestroy(playerid,Inv_CharBG[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_CharPreview[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_NameBar[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_NameText[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_WeightBG[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_WeightFill[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_WeightText[playerid]);
        for(new i;i<INV_UI_PAGE_SIZE;i++)
        {
            PlayerTextDrawDestroy(playerid,Inv_SlotBG[playerid][i]);
            PlayerTextDrawDestroy(playerid,Inv_SlotBar[playerid][i]);
            PlayerTextDrawDestroy(playerid,Inv_SlotModel[playerid][i]);
            PlayerTextDrawDestroy(playerid,Inv_SlotAmount[playerid][i]);
            PlayerTextDrawDestroy(playerid,Inv_SlotName[playerid][i]);
        }
        PlayerTextDrawDestroy(playerid,Inv_BtnAmount[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_BtnUse[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_BtnGive[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_BtnDrop[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_BtnClose[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_PagePrev[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_PageNext[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_TabPlayer[playerid]);
        PlayerTextDrawDestroy(playerid,Inv_TabBackpack[playerid]);
        InventoryUI_Created[playerid]=false;
    }
    InventoryUI_OpenState[playerid]=false;
    return 1;
}
stock InventoryUI_HasBackpack(playerid)
{
    return (Inventory_GetItemID(playerid,"Backpack")!=-1 ||
        Inventory_GetItemID(playerid,"Tas")!=-1);
}
stock InventoryUI_GetBackpackId(playerid)
{
    new bagSlot=Inventory_GetItemID(playerid,"Backpack");
    if(bagSlot==-1) bagSlot=Inventory_GetItemID(playerid,"Tas");
    if(bagSlot==-1) return 0;
    return InventoryData[playerid][bagSlot][invID];
}
stock InventoryUI_Render(playerid)
{
    if(!InventoryUI_Created[playerid]) InventoryUI_Create(playerid);
    new name[32],shortName[20],amountText[16],weightText[48];
    new capacity,maxWeight,weight=0;
    if(InventoryUI_BackpackPage[playerid])
    {
        capacity=MAX_BACKPACK_SLOTS;
        maxWeight=50000;
        for(new slot;slot<MAX_BACKPACK_SLOTS;slot++)
            if(ItemStorageSlotQuantity[playerid][slot]>0)
                weight+=Inventory_GetItemWeight(ItemStorageSlotItem[playerid][slot])*
                    ItemStorageSlotQuantity[playerid][slot];
    }
    else
    {
        capacity=MAX_INVENTORY_BASE;
        maxWeight=80000;
        weight=Inventory_GetWeight(playerid);
    }
    new Float:ratio=float(weight)/float(maxWeight);
    if(ratio<0.0) ratio=0.0;
    if(ratio>1.0) ratio=1.0;
    new Float:fillX=250.0+(252.0*ratio);
    PlayerTextDrawTextSize(playerid,Inv_WeightFill[playerid],fillX,0.0);
    format(weightText,sizeof(weightText),"%.2f / %.2f KG",float(weight)/1000.0,float(maxWeight)/1000.0);
    PlayerTextDrawSetString(playerid,Inv_WeightText[playerid],weightText);
    PlayerTextDrawSetPreviewModel(playerid,Inv_CharPreview[playerid],GetPlayerSkin(playerid));
    PlayerTextDrawSetString(playerid,Inv_NameText[playerid],pData[playerid][pName]);

    new pageCount=(capacity+INV_UI_PAGE_SIZE-1)/INV_UI_PAGE_SIZE;
    if(InventoryUI_Page[playerid]>=pageCount) InventoryUI_Page[playerid]=pageCount-1;
    if(InventoryUI_Page[playerid]<0) InventoryUI_Page[playerid]=0;

    for(new i;i<INV_UI_PAGE_SIZE;i++)
    {
        new slot=(InventoryUI_Page[playerid]*INV_UI_PAGE_SIZE)+i;
        InventoryUI_SlotMap[playerid][i]=slot;
        if(slot<capacity)
        {
            PlayerTextDrawShow(playerid,Inv_SlotBG[playerid][i]);
            PlayerTextDrawShow(playerid,Inv_SlotBar[playerid][i]);
            PlayerTextDrawShow(playerid,Inv_SlotAmount[playerid][i]);
            PlayerTextDrawShow(playerid,Inv_SlotName[playerid][i]);
            new bool:hasItem=false;
            if(InventoryUI_BackpackPage[playerid])
            {
                if(ItemStorageSlotQuantity[playerid][slot]>0)
                {
                    format(name,sizeof(name),"%s",ItemStorageSlotItem[playerid][slot]);
                    format(amountText,sizeof(amountText),"%dx",ItemStorageSlotQuantity[playerid][slot]);
                    PlayerTextDrawSetPreviewModel(playerid,Inv_SlotModel[playerid][i],ItemStorageSlotModel[playerid][slot]);
                    hasItem=true;
                }
            }
            else if(InventoryData[playerid][slot][invExists]&&InventoryData[playerid][slot][invQuantity]>0)
            {
                strunpack(name,InventoryData[playerid][slot][invItem]);
                format(amountText,sizeof(amountText),"%dx",InventoryData[playerid][slot][invQuantity]);
                PlayerTextDrawSetPreviewModel(playerid,Inv_SlotModel[playerid][i],InventoryData[playerid][slot][invModel]);
                hasItem=true;
            }
            if(hasItem)
            {
                format(shortName,sizeof(shortName),"%.16s",name);
                PlayerTextDrawSetString(playerid,Inv_SlotName[playerid][i],shortName);
                PlayerTextDrawSetString(playerid,Inv_SlotAmount[playerid][i],amountText);
                PlayerTextDrawSetPreviewRot(playerid,Inv_SlotModel[playerid][i],-10.0,0.0,-15.0,1.0);
                PlayerTextDrawShow(playerid,Inv_SlotModel[playerid][i]);
                PlayerTextDrawBoxColor(playerid,Inv_SlotBar[playerid][i],0xD69E36FF);
            }
            else
            {
                PlayerTextDrawSetString(playerid,Inv_SlotName[playerid][i],"");
                PlayerTextDrawSetString(playerid,Inv_SlotAmount[playerid][i],"");
                PlayerTextDrawHide(playerid,Inv_SlotModel[playerid][i]);
                PlayerTextDrawBoxColor(playerid,Inv_SlotBar[playerid][i],0x1A243099);
            }
            if(slot==InventoryUI_SelectedSlot[playerid])
                PlayerTextDrawBoxColor(playerid,Inv_SlotBG[playerid][i],0xD69E3677);
            else
                PlayerTextDrawBoxColor(playerid,Inv_SlotBG[playerid][i],0x202A3699);
        }
        else
        {
            PlayerTextDrawHide(playerid,Inv_SlotBG[playerid][i]);
            PlayerTextDrawHide(playerid,Inv_SlotBar[playerid][i]);
            PlayerTextDrawHide(playerid,Inv_SlotAmount[playerid][i]);
            PlayerTextDrawHide(playerid,Inv_SlotName[playerid][i]);
            PlayerTextDrawHide(playerid,Inv_SlotModel[playerid][i]);
        }
    }

    if(InventoryUI_BackpackPage[playerid])
    {
        PlayerTextDrawSetString(playerid,Inv_BtnUse[playerid]," TAKE");
        PlayerTextDrawHide(playerid,Inv_BtnAmount[playerid]);
        PlayerTextDrawHide(playerid,Inv_BtnGive[playerid]);
        PlayerTextDrawHide(playerid,Inv_BtnDrop[playerid]);
        PlayerTextDrawHide(playerid,Inv_PagePrev[playerid]);
        PlayerTextDrawHide(playerid,Inv_PageNext[playerid]);
        PlayerTextDrawBoxColor(playerid,Inv_TabPlayer[playerid],0x202A36EE);
        PlayerTextDrawBoxColor(playerid,Inv_TabBackpack[playerid],0xD69E36EE);
    }
    else
    {
        PlayerTextDrawSetString(playerid,Inv_BtnUse[playerid],"  USE");
        PlayerTextDrawShow(playerid,Inv_BtnAmount[playerid]);
        PlayerTextDrawShow(playerid,Inv_BtnGive[playerid]);
        PlayerTextDrawShow(playerid,Inv_BtnDrop[playerid]);
        PlayerTextDrawShow(playerid,Inv_PagePrev[playerid]);
        PlayerTextDrawShow(playerid,Inv_PageNext[playerid]);
        PlayerTextDrawColor(playerid,Inv_PagePrev[playerid],InventoryUI_Page[playerid]>0?0xF5F7FAFF:0xA8B0BEAA);
        PlayerTextDrawColor(playerid,Inv_PageNext[playerid],InventoryUI_Page[playerid]<pageCount-1?0xF5F7FAFF:0xA8B0BEAA);
        PlayerTextDrawBoxColor(playerid,Inv_TabPlayer[playerid],0xD69E36EE);
        PlayerTextDrawBoxColor(playerid,Inv_TabBackpack[playerid],0x202A36EE);
    }
    PlayerTextDrawColor(playerid,Inv_TabBackpack[playerid],
        InventoryUI_HasBackpack(playerid)?0xF5F7FAFF:0x77808AFF);
    PlayerTextDrawSetSelectable(playerid,Inv_TabBackpack[playerid],InventoryUI_HasBackpack(playerid));

    PlayerTextDrawShow(playerid,Inv_CharBG[playerid]);
    PlayerTextDrawShow(playerid,Inv_CharPreview[playerid]);
    PlayerTextDrawShow(playerid,Inv_NameBar[playerid]);
    PlayerTextDrawShow(playerid,Inv_NameText[playerid]);
    PlayerTextDrawShow(playerid,Inv_WeightBG[playerid]);
    PlayerTextDrawShow(playerid,Inv_WeightFill[playerid]);
    PlayerTextDrawShow(playerid,Inv_WeightText[playerid]);
    PlayerTextDrawShow(playerid,Inv_BtnUse[playerid]);
    PlayerTextDrawShow(playerid,Inv_BtnClose[playerid]);
    PlayerTextDrawShow(playerid,Inv_TabPlayer[playerid]);
    PlayerTextDrawShow(playerid,Inv_TabBackpack[playerid]);
    return 1;
}
stock InventoryUI_OnBackpackLoaded(playerid,ownerid)
{
    if(!InventoryUI_OpenState[playerid] || !InventoryUI_BackpackPage[playerid] ||
        InventoryUI_BackpackId[playerid]!=ownerid) return 0;
    InventoryUI_Render(playerid);
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}
stock InventoryUI_OpenBackpackPage(playerid)
{
    if(!InventoryUI_HasBackpack(playerid))
        return Error(playerid,"Halaman Backpack hanya tersedia jika kamu membawa Backpack.");
    new bagid=InventoryUI_GetBackpackId(playerid);
    if(bagid<1) return Error(playerid,"ID Backpack tidak valid. Hubungi administrator.");
    InventoryUI_BackpackId[playerid]=bagid;
    InventoryUI_BackpackPage[playerid]=true;
    InventoryUI_Page[playerid]=0;
    InventoryUI_SelectedSlot[playerid]=-1;
    InventoryUI_Amount[playerid]=1;
    for(new i;i<MAX_BACKPACK_SLOTS;i++)
    {
        ItemStorageSlotItem[playerid][i][0]=EOS;
        ItemStorageSlotModel[playerid][i]=0;
        ItemStorageSlotQuantity[playerid][i]=0;
    }
    InventoryUI_Render(playerid);
    if(!ItemStorage_Open(playerid,ITEM_STORAGE_BACKPACK,bagid,false))
    {
        InventoryUI_BackpackPage[playerid]=false;
        InventoryUI_Render(playerid);
        return 1;
    }
    return 1;
}
stock InventoryUI_Open(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"Kamu harus login untuk membuka Inventory.");
    if(InventoryTransferBusy[playerid])
        return Error(playerid,"Inventory sedang memproses transaksi.");
    InventoryUI_BackpackPage[playerid]=false;
    InventoryUI_BackpackId[playerid]=0;
    InventoryUI_Page[playerid]=0;
    InventoryUI_SelectedSlot[playerid]=-1;
    InventoryUI_Amount[playerid]=1;
    InventoryUI_Create(playerid);
    InventoryUI_OpenState[playerid]=true;
    InventoryUI_Render(playerid);
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}
stock InventoryUI_SelectSlot(playerid,slot)
{
    if(InventoryUI_BackpackPage[playerid])
    {
        if(slot<0||slot>=MAX_BACKPACK_SLOTS||ItemStorageSlotQuantity[playerid][slot]<1)
        {
            InventoryUI_SelectedSlot[playerid]=-1;
            InventoryUI_Amount[playerid]=1;
            InventoryUI_Render(playerid);
            return Error(playerid,"Slot Backpack kosong.");
        }
    }
    else if(slot<0||slot>=MAX_INVENTORY_BASE||!InventoryData[playerid][slot][invExists]||
        InventoryData[playerid][slot][invQuantity]<1)
    {
        InventoryUI_SelectedSlot[playerid]=-1;
        InventoryUI_Amount[playerid]=1;
        InventoryUI_Render(playerid);
        return Error(playerid,"Slot kosong. Pilih item yang tersedia.");
    }
    InventoryUI_SelectedSlot[playerid]=slot;
    InventoryUI_Amount[playerid]=1;
    return InventoryUI_Render(playerid);
}
stock InventoryUI_RequireSelection(playerid)
{
    new slot=InventoryUI_SelectedSlot[playerid];
    if(InventoryUI_BackpackPage[playerid])
    {
        if(slot<0||slot>=MAX_BACKPACK_SLOTS||ItemStorageSlotQuantity[playerid][slot]<1)
            return Error(playerid,"Pilih item Backpack terlebih dahulu.");
        return 1;
    }
    if(slot<0||slot>=MAX_INVENTORY_BASE||!InventoryData[playerid][slot][invExists]||
        InventoryData[playerid][slot][invQuantity]<1)
        return Error(playerid,"Pilih item terlebih dahulu.");
    return 1;
}
stock InventoryUI_HandleClick(playerid,PlayerText:clicked)
{
    if(!InventoryUI_OpenState[playerid]) return 0;
    if(clicked==Inv_BtnClose[playerid])
        return InventoryUI_Hide(playerid);
    if(clicked==Inv_TabPlayer[playerid])
    {
        InventoryUI_BackpackPage[playerid]=false;
        InventoryUI_Page[playerid]=0;
        InventoryUI_SelectedSlot[playerid]=-1;
        InventoryUI_Amount[playerid]=1;
        InventoryUI_Render(playerid);
        SelectTextDraw(playerid,0xD69E36FF);
        return 1;
    }
    if(clicked==Inv_TabBackpack[playerid])
        return InventoryUI_OpenBackpackPage(playerid);
    if(clicked==Inv_PagePrev[playerid])
    {
        if(InventoryUI_BackpackPage[playerid]) return 1;
        if(InventoryUI_Page[playerid]>0)
        {
            InventoryUI_Page[playerid]--;
            InventoryUI_SelectedSlot[playerid]=-1;
            InventoryUI_Amount[playerid]=1;
            return InventoryUI_Render(playerid);
        }
        return 1;
    }
    if(clicked==Inv_PageNext[playerid])
    {
        if(InventoryUI_BackpackPage[playerid]) return 1;
        new pageCount=(MAX_INVENTORY_BASE+INV_UI_PAGE_SIZE-1)/INV_UI_PAGE_SIZE;
        if(InventoryUI_Page[playerid]<pageCount-1)
        {
            InventoryUI_Page[playerid]++;
            InventoryUI_SelectedSlot[playerid]=-1;
            InventoryUI_Amount[playerid]=1;
            return InventoryUI_Render(playerid);
        }
        return 1;
    }
    for(new i;i<INV_UI_PAGE_SIZE;i++)
        if(clicked==Inv_SlotBG[playerid][i])
            return InventoryUI_SelectSlot(playerid,InventoryUI_SlotMap[playerid][i]);

    if(clicked==Inv_BtnAmount[playerid])
    {
        if(InventoryUI_BackpackPage[playerid]) return 1;
        if(!InventoryUI_RequireSelection(playerid)) return 1;
        new slot=InventoryUI_SelectedSlot[playerid],message[128];
        format(message,sizeof(message),"Jumlah item yang akan dijatuhkan (1-%d):",InventoryData[playerid][slot][invQuantity]);
        return ShowPlayerDialog(playerid,INV_UI_AMOUNT,DIALOG_STYLE_INPUT,"Inventory | Amount",message,"Set","Cancel");
    }
    if(clicked==Inv_BtnUse[playerid])
    {
        if(!InventoryUI_RequireSelection(playerid)) return 1;
        if(InventoryUI_BackpackPage[playerid])
        {
            new slot=InventoryUI_SelectedSlot[playerid];
            ItemStorageSelectedSlot[playerid]=slot;
            format(ItemStoragePendingItem[playerid],32,"%s",ItemStorageSlotItem[playerid][slot]);
            ItemStoragePendingModel[playerid]=ItemStorageSlotModel[playerid][slot];
            ItemStorageDirection[playerid]=ITEM_STORAGE_WITHDRAW;
            return ItemStorage_ShowAmount(playerid);
        }
        new slot=InventoryUI_SelectedSlot[playerid],name[32];
        strunpack(name,InventoryData[playerid][slot][invItem]);
        InventoryDialogSelectedSlot[playerid]=slot;
        pData[playerid][pListitem]=slot;
        InventoryUI_Hide(playerid);
        return CallLocalFunction("OnPlayerUseItem","dds",playerid,slot,name);
    }
    if(clicked==Inv_BtnGive[playerid])
    {
        if(InventoryUI_BackpackPage[playerid]) return 1;
        if(!InventoryUI_RequireSelection(playerid)) return 1;
        new slot=InventoryUI_SelectedSlot[playerid];
        InventoryDialogSelectedSlot[playerid]=slot;
        pData[playerid][pListitem]=slot;
        InventoryUI_Hide(playerid);
        return ShowPlayerDialog(playerid,DIALOG_GIVEITEM,DIALOG_STYLE_INPUT,
            "Give Item","Please enter the name or the ID of the player:","Submit","Cancel");
    }
    if(clicked==Inv_BtnDrop[playerid])
    {
        if(InventoryUI_BackpackPage[playerid]) return 1;
        if(!InventoryUI_RequireSelection(playerid)) return 1;
        new slot=InventoryUI_SelectedSlot[playerid],quantity=InventoryUI_Amount[playerid];
        if(quantity<1||quantity>InventoryData[playerid][slot][invQuantity])
            return Error(playerid,"Jumlah item berubah. Atur ulang Amount.");
        InventoryUI_Hide(playerid);
        return Inventory_DropItem(playerid,slot,quantity);
    }
    return 0;
}
stock InventoryUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused listitem
    if(dialogid!=INV_UI_AMOUNT) return 0;
    if(!response)
    {
        InventoryUI_Render(playerid);
        SelectTextDraw(playerid,0xD69E36FF);
        return 1;
    }
    if(!InventoryUI_RequireSelection(playerid))
    {
        InventoryUI_Render(playerid);
        SelectTextDraw(playerid,0xD69E36FF);
        return 1;
    }
    new amount;
    if(sscanf(inputtext,"d",amount)||amount<1||
        amount>InventoryData[playerid][InventoryUI_SelectedSlot[playerid]][invQuantity])
        return ShowPlayerDialog(playerid,INV_UI_AMOUNT,DIALOG_STYLE_INPUT,
            "Inventory | Amount","Jumlah tidak valid untuk item yang dipilih.","Set","Cancel");
    InventoryUI_Amount[playerid]=amount;
    new amountMessage[64];
    format(amountMessage,sizeof(amountMessage),"Jumlah untuk Drop diatur ke %d.",amount);
    SendClientMessageEx(playerid,COLOR_WHITEP,amountMessage);
    InventoryUI_Render(playerid);
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}
stock InventoryUI_Disconnect(playerid)
{
    InventoryUI_Hide(playerid);
    InventoryUI_OpenState[playerid]=false;
    InventoryUI_Created[playerid]=false;
    InventoryUI_Page[playerid]=0;
    InventoryUI_BackpackPage[playerid]=false;
    InventoryUI_BackpackId[playerid]=0;
    InventoryUI_SelectedSlot[playerid]=-1;
    InventoryUI_Amount[playerid]=1;
    return 1;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if(playertextid==PlayerText:INVALID_PLAYER_TEXT_DRAW && ModelCatalog_Close(playerid)) return 1;
    if(ModelCatalog_HandleClick(playerid,playertextid)) return 1;
    if(PhoneDevice_HandlePlayerClick(playerid,playertextid)) return 1;
    if(PhoneUI_HandleClick(playerid,playertextid)) return 1;
    if(InventoryUI_HandleClick(playerid,playertextid)) return 1;
    if(InvoiceUI_HandleClick(playerid,playertextid)) return 1;
    if(SpecUI_HandleClick(playerid,playertextid)) return 1;
    if(Paytoll_HandleClick(playerid,playertextid)) return 1;
    // Model catalog page controls are handled before other player TextDraws.
    if(FactionCatalog_OnClick(playerid,_:playertextid)) return 1;
    if(FactionUI_OnClick(playerid,_:playertextid)) return 1;
    if(FactionColor_OnClick(playerid,_:playertextid)) return 1;
    if(CallLocalFunction("FishGame_HandleClick","dd",playerid,_:playertextid)) return 1;
    CallLocalFunction("FishCenter_HandleAdminClick","dd",playerid,_:playertextid);

    if(LoginUI_HandleClick(playerid,playertextid)) return 1;
    if(RegisterUI_HandleClick(playerid,playertextid)) return 1;
    return 1;
}

hook OnPlayerDisconnect(playerid,reason)
{
    #pragma unused reason
    SpecUI_Disconnect(playerid);
    InvoiceUI_Disconnect(playerid);
    InventoryUI_Disconnect(playerid);
    Phonebook_Disconnect(playerid);
    FactionCatalog_Reset(playerid);
    ModelCatalog_Reset(playerid);
    FactionUI_Cancel(playerid);
    FactionColor_Cancel(playerid);
    RegisterUI_Reset(playerid);
    Radial_Reset(playerid);
    CallLocalFunction("FactionActivity_Disconnect","d",playerid);
    return 1;
}

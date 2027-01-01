// Server announcement UI based on the supplied 8-TextDraw layout.
new Text:AnnouncementTD[8];
new AnnouncementTimer;

stock Announcement_Init()
{
    AnnouncementTD[0] = TextDrawCreate(218.000000, 51.000000, "LD_SPAC:white");
        TextDrawFont(AnnouncementTD[0], 4);
        TextDrawTextSize(AnnouncementTD[0], 214.000000, 57.000000);
        TextDrawColor(AnnouncementTD[0], 0x000000FF);
        TextDrawBackgroundColor(AnnouncementTD[0], 0x000000FF);
        TextDrawSetSelectable(AnnouncementTD[0], 0);
    
        AnnouncementTD[1] = TextDrawCreate(212.000000, 43.000000, "LD_SPAC:white");
        TextDrawFont(AnnouncementTD[1], 4);
        TextDrawTextSize(AnnouncementTD[1], 216.000000, 59.000000);
        TextDrawColor(AnnouncementTD[1], 0xFFFFFFFF);
        TextDrawBackgroundColor(AnnouncementTD[1], 0x000000FF);
        TextDrawSetSelectable(AnnouncementTD[1], 0);
    
        AnnouncementTD[2] = TextDrawCreate(213.000000, 44.000000, "LD_SPAC:white");
        TextDrawFont(AnnouncementTD[2], 4);
        TextDrawTextSize(AnnouncementTD[2], 214.000000, 57.000000);
        TextDrawColor(AnnouncementTD[2], 0xFFA541FF);
        TextDrawBackgroundColor(AnnouncementTD[2], 0x000000FF);
        TextDrawSetSelectable(AnnouncementTD[2], 0);
    
        AnnouncementTD[3] = TextDrawCreate(320.000000, 48.000000, "SERVER_ANNOUNCEMENT");
        TextDrawLetterSize(AnnouncementTD[3], 0.247136, 1.234445);
        TextDrawTextSize(AnnouncementTD[3], 640.000000, 0.000000);
        TextDrawAlignment(AnnouncementTD[3], 2);
        TextDrawColor(AnnouncementTD[3], 0xFFFFFFFF);
        TextDrawSetShadow(AnnouncementTD[3], 1);
        TextDrawSetOutline(AnnouncementTD[3], 1);
        TextDrawBackgroundColor(AnnouncementTD[3], 0x00000096);
        TextDrawFont(AnnouncementTD[3], 1);
        TextDrawSetProportional(AnnouncementTD[3], 1);
        TextDrawSetSelectable(AnnouncementTD[3], 0);
    
        AnnouncementTD[4] = TextDrawCreate(219.000000, 67.000000, "YANG MAU BANSOS KE KARNAVAL SEKARANG!!!");
        TextDrawLetterSize(AnnouncementTD[4], 0.209000, 0.898000);
        TextDrawTextSize(AnnouncementTD[4], 416.000000, 61.000000);
        TextDrawAlignment(AnnouncementTD[4], 1);
        TextDrawColor(AnnouncementTD[4], 0xFFFFFFFF);
        TextDrawSetShadow(AnnouncementTD[4], 1);
        TextDrawSetOutline(AnnouncementTD[4], 1);
        TextDrawBackgroundColor(AnnouncementTD[4], 0x00000096);
        TextDrawFont(AnnouncementTD[4], 1);
        TextDrawSetProportional(AnnouncementTD[4], 1);
        TextDrawSetSelectable(AnnouncementTD[4], 0);
    
        AnnouncementTD[5] = TextDrawCreate(320.000000, 92.000000, "By_Admin:_SuperJR");
        TextDrawLetterSize(AnnouncementTD[5], 0.134578, 0.760067);
        TextDrawTextSize(AnnouncementTD[5], 640.000000, 0.000000);
        TextDrawAlignment(AnnouncementTD[5], 2);
        TextDrawColor(AnnouncementTD[5], 0xFFFFFFFF);
        TextDrawSetShadow(AnnouncementTD[5], 1);
        TextDrawSetOutline(AnnouncementTD[5], 1);
        TextDrawBackgroundColor(AnnouncementTD[5], 0x00000096);
        TextDrawFont(AnnouncementTD[5], 1);
        TextDrawSetProportional(AnnouncementTD[5], 1);
        TextDrawSetSelectable(AnnouncementTD[5], 0);
    
        AnnouncementTD[6] = TextDrawCreate(277.500000, 61.000000, "LD_SPAC:white");
        TextDrawFont(AnnouncementTD[6], 4);
        TextDrawTextSize(AnnouncementTD[6], 85.000000, 2.000000);
        TextDrawColor(AnnouncementTD[6], 0x000000FF);
        TextDrawBackgroundColor(AnnouncementTD[6], 0x000000FF);
        TextDrawSetSelectable(AnnouncementTD[6], 0);
    
        AnnouncementTD[7] = TextDrawCreate(257.065613, 47.065628, "LD_CHAT:badchat");
        TextDrawFont(AnnouncementTD[7], 4);
        TextDrawTextSize(AnnouncementTD[7], 15.868748, 15.868748);
        TextDrawColor(AnnouncementTD[7], 0xFFFFFFFF);
        TextDrawBackgroundColor(AnnouncementTD[7], 0x000000FF);
        TextDrawSetSelectable(AnnouncementTD[7], 0);
    return 1;
}

stock Announcement_Show(const message[], const author[])
{
    new messageText[128], authorText[32];
    format(messageText, sizeof(messageText), "%s", message);
    format(authorText, sizeof(authorText), "%s", author);
    TextDrawSetString(AnnouncementTD[4], messageText);
    TextDrawSetString(AnnouncementTD[5], authorText);
    if(AnnouncementTimer) KillTimer(AnnouncementTimer);
    for(new i; i < 8; i++) TextDrawShowForAll(AnnouncementTD[i]);
    AnnouncementTimer = SetTimer("Announcement_Hide", 6500, false);
    return 1;
}

forward Announcement_Hide();
public Announcement_Hide()
{
    for(new i; i < 8; i++) TextDrawHideForAll(AnnouncementTD[i]);
    AnnouncementTimer = 0;
    return 1;
}

hook OnGameModeInit()
{
    Announcement_Init();
    return 1;
}

hook OnGameModeExit()
{
    if(AnnouncementTimer) KillTimer(AnnouncementTimer);
    return 1;
}

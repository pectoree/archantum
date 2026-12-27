// Colour IDs for faction UI and GTA San Andreas vehicles.
#define FC_COLOR_MAIN 30080
#define FC_COLOR_PALETTE 30081
#define FC_COLOR_VEHICLE 30082
#define FC_COLOR_DETAIL 30083
#define FC_COLOR_PAGE_SIZE 36

new const FC_PaletteName[][20] =
{
    "White",
    "White Pearl",
    "Orange",
    "Orange 2",
    "Ivory",
    "Lime",
    "Blue",
    "Sky Blue",
    "Light Blue",
    "Purple 2",
    "Purple",
    "Red",
    "Light Red",
    "Light Green",
    "Yellow",
    "Yellow 2",
    "Light Blue Cyan",
    "Pink",
    "Pink 2",
    "Gold",
    "Firebrick",
    "Green",
    "Grey",
    "Grey 2",
    "Grey 3",
    "Dark Grey",
    "Brown",
    "System",
    "Radio",
    "Family",
    "Sky",
    "Aqua",
    "Dark Orange",
    "Light Sky Blue",
    "Tomato",
    "Hospital"
};
new const FC_PaletteRGB[] =
{
    0xFFFFFF,
    0xFFE4C4,
    0xDB881A,
    0xFF5000,
    0xFFFF82,
    0xD2D2AB,
    0x004BFF,
    0x56A4E4,
    0x33CCFF,
    0x5A00FF,
    0xD0AEEB,
    0xFF0000,
    0xE65555,
    0x00FF00,
    0xFFFF00,
    0xF5DEB3,
    0x15D4ED,
    0xEE82EE,
    0xFF8282,
    0xFFD700,
    0xB22222,
    0x3BBD44,
    0xBABABA,
    0x778899,
    0xC8C8C8,
    0x7A7A7A,
    0x8B4513,
    0xEFEFF7,
    0x8D8DFF,
    0x00F77A,
    0xC6E2FF,
    0x00FFFF,
    0xFF8C00,
    0xB0E2FF,
    0xFF6347,
    0xFF8282
};
new const FC_VehicleHex[][7] =
{
    "000000",
    "F5F5F5",
    "2A77A1",
    "840410",
    "263739",
    "86446E",
    "D78E10",
    "4C75B7",
    "BDBEC6",
    "5E7072",
    "46597A",
    "656A79",
    "5D7E8D",
    "58595A",
    "D6DAD6",
    "9CA1A3",
    "335F3F",
    "730E1A",
    "7B0A2A",
    "9F9D94",
    "3B4E78",
    "732E3E",
    "691E3B",
    "96918C",
    "515459",
    "3F3E45",
    "A5A9A7",
    "635C5A",
    "3D4A68",
    "979592",
    "421F21",
    "5F272B",
    "8494AB",
    "767B7C",
    "646464",
    "5A5752",
    "252527",
    "2D3A35",
    "93A396",
    "6D7A88",
    "221918",
    "6F675F",
    "7C1C2A",
    "5F0A15",
    "193826",
    "5D1B20",
    "9D9872",
    "7A7560",
    "989586",
    "ADB0B0",
    "848988",
    "304F45",
    "4D6268",
    "162248",
    "272F4B",
    "7D6256",
    "9EA4AB",
    "9C8D71",
    "6D1822",
    "4E6881",
    "9C9C98",
    "917347",
    "661C26",
    "949D9F",
    "A4A7A5",
    "8E8C46",
    "341A1E",
    "6A7A8C",
    "AAAD8E",
    "AB988F",
    "851F2E",
    "6F8297",
    "585853",
    "9AA790",
    "601A23",
    "20202C",
    "A4A096",
    "AA9D84",
    "78222B",
    "0E316D",
    "722A3F",
    "7B715E",
    "741D28",
    "1E2E32",
    "4D322F",
    "7C1B44",
    "2E5B20",
    "395A83",
    "6D2837",
    "A7A28F",
    "AFB1B1",
    "364155",
    "6D6C6E",
    "0F6A89",
    "204B6B",
    "2B3E57",
    "9B9F9D",
    "6C8495",
    "4D8495",
    "AE9B7F",
    "406C8F",
    "1F253B",
    "AB9276",
    "134573",
    "96816C",
    "64686A",
    "105082",
    "A19983",
    "385694",
    "525661",
    "7F6956",
    "8C929A",
    "596E87",
    "473532",
    "44624F",
    "730A27",
    "223457",
    "640D1B",
    "A3ADC6",
    "695853",
    "9B8B80",
    "620B1C",
    "5B5D5E",
    "624428",
    "731827",
    "1B376D",
    "EC6AAE",
    "000000",
    "177517",
    "210606",
    "125478",
    "452A0D",
    "571E1E",
    "010701",
    "25225A",
    "2C89AA",
    "8A4DBD",
    "35963A",
    "B7B7B7",
    "464C8D",
    "84888C",
    "817867",
    "817A26",
    "6A506F",
    "583E6F",
    "8CB972",
    "824F78",
    "6D276A",
    "1E1D13",
    "1E1306",
    "1F2518",
    "2C4531",
    "1E4C99",
    "2E5F43",
    "1E9948",
    "1E9999",
    "999976",
    "7C8499",
    "992E1E",
    "2C1E08",
    "142407",
    "993E4D",
    "1E4C99",
    "198181",
    "1A292A",
    "16616F",
    "1B6687",
    "6C3F99",
    "481A0E",
    "7A7399",
    "746D99",
    "53387E",
    "222407",
    "3E190C",
    "46210E",
    "991E1E",
    "8D4C8D",
    "805B80",
    "7B3E7E",
    "3C1737",
    "733517",
    "781818",
    "83341A",
    "8E2F1C",
    "7E3E53",
    "7C6D7C",
    "020C02",
    "072407",
    "163012",
    "16301B",
    "642B4F",
    "368452",
    "999590",
    "818D96",
    "99991E",
    "7F994C",
    "839292",
    "788222",
    "2B3C99",
    "3A3A0B",
    "8A794E",
    "0E1F49",
    "15371C",
    "15273A",
    "375775",
    "060820",
    "071326",
    "20394B",
    "2C5089",
    "15426C",
    "103250",
    "241663",
    "692015",
    "8C8D94",
    "516013",
    "090F02",
    "8C573A",
    "52888E",
    "995C52",
    "99581E",
    "993A63",
    "998F4E",
    "99311E",
    "0D1842",
    "521E1E",
    "42420D",
    "4C991E",
    "082A1D",
    "96821D",
    "197F19",
    "3B141F",
    "745217",
    "893F8D",
    "7E1A6C",
    "0B370B",
    "27450D",
    "071F24",
    "784573",
    "8A653A",
    "732617",
    "319490",
    "56941D",
    "59163D",
    "1B8A2F",
    "38160B",
    "041804",
    "355D8E",
    "2E3F5B",
    "561A28",
    "4E0E27",
    "706C67",
    "3B3E42",
    "2E2D33",
    "7B7E7D",
    "4A4442",
    "28344E"
};

#define FC_COLOR_CELLS 25
new bool:FC_ColorGridActive[MAX_PLAYERS];
new PlayerText:FC_ColorPanel[MAX_PLAYERS];
new PlayerText:FC_ColorTitle[MAX_PLAYERS];
new PlayerText:FC_ColorHint[MAX_PLAYERS];
new PlayerText:FC_ColorCells[MAX_PLAYERS][FC_COLOR_CELLS];
new PlayerText:FC_ColorPrev[MAX_PLAYERS];
new PlayerText:FC_ColorNext[MAX_PLAYERS];
new PlayerText:FC_ColorPageText[MAX_PLAYERS];
new PlayerText:FC_ColorClose[MAX_PLAYERS];
new FC_ColorPage[MAX_PLAYERS],FC_ColorMode[MAX_PLAYERS],FC_ColorSelected[MAX_PLAYERS];

stock FactionCore_ColorIdToRGB(id,&color)
{
    if(id<0||id>=sizeof(FC_PaletteRGB)) return 0;
    color=FC_PaletteRGB[id];
    return 1;
}
stock FC_ColorRgba(rgb)
{
    return (rgb<<8)|0xFF;
}
stock FC_HexRgb(const hex[])
{
    new value=0,nibble;
    for(new i;i<6&&hex[i];i++)
    {
        if(hex[i]>='0'&&hex[i]<='9') nibble=hex[i]-'0';
        else if(hex[i]>='A'&&hex[i]<='F') nibble=hex[i]-'A'+10;
        else if(hex[i]>='a'&&hex[i]<='f') nibble=hex[i]-'a'+10;
        else return 0;
        value=(value<<4)|nibble;
    }
    return value;
}
stock FC_ColorDestroyGrid(playerid,bool:cancel=true)
{
    if(!FC_ColorGridActive[playerid]) return 1;
    if(cancel) CancelSelectTextDraw(playerid);
    PlayerTextDrawDestroy(playerid,FC_ColorPanel[playerid]);
    PlayerTextDrawDestroy(playerid,FC_ColorTitle[playerid]);
    PlayerTextDrawDestroy(playerid,FC_ColorHint[playerid]);
    for(new i;i<FC_COLOR_CELLS;i++)
        PlayerTextDrawDestroy(playerid,FC_ColorCells[playerid][i]);
    PlayerTextDrawDestroy(playerid,FC_ColorPrev[playerid]);
    PlayerTextDrawDestroy(playerid,FC_ColorNext[playerid]);
    PlayerTextDrawDestroy(playerid,FC_ColorPageText[playerid]);
    PlayerTextDrawDestroy(playerid,FC_ColorClose[playerid]);
    FC_ColorGridActive[playerid]=false;
    return 1;
}
stock FC_ColorTotal(mode)
{
    if(mode==0) return sizeof(FC_PaletteRGB);
    return sizeof(FC_VehicleHex);
}
stock FC_FormatHex(rgb,hex[],hexSize)
{
    if(hexSize<7) return 0;
    static const digits[]="0123456789ABCDEF";
    for(new i=5;i>=0;i--)
    {
        hex[i]=digits[rgb&0x0F];
        rgb>>=4;
    }
    hex[6]=EOS;
    return 1;
}
stock FC_ColorOpenGrid(playerid,mode,page)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)) return 0;
    if(mode<0||mode>1) return 0;
    FC_ColorDestroyGrid(playerid);
    mS_DestroySelectionMenu(playerid);
    CancelSelectTextDraw(playerid);
    FactionUI_ClearChat(playerid);
    new total=FC_ColorTotal(mode);
    new pages=(total+FC_COLOR_CELLS-1)/FC_COLOR_CELLS;
    if(page<0) page=0;
    if(page>=pages) page=pages-1;
    FC_ColorMode[playerid]=mode;
    FC_ColorPage[playerid]=page;

    FC_ColorPanel[playerid]=CreatePlayerTextDraw(playerid,133.0,48.0,"_");
    PlayerTextDrawFont(playerid,FC_ColorPanel[playerid],1);
    PlayerTextDrawLetterSize(playerid,FC_ColorPanel[playerid],0.0,0.0);
    PlayerTextDrawTextSize(playerid,FC_ColorPanel[playerid],372.0,317.0);
    PlayerTextDrawUseBox(playerid,FC_ColorPanel[playerid],1);
    PlayerTextDrawBoxColor(playerid,FC_ColorPanel[playerid],0x101820EE);
    PlayerTextDrawColor(playerid,FC_ColorPanel[playerid],0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid,FC_ColorPanel[playerid],0);
    PlayerTextDrawSetShadow(playerid,FC_ColorPanel[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FC_ColorPanel[playerid],0);
    PlayerTextDrawShow(playerid,FC_ColorPanel[playerid]);

    FC_ColorTitle[playerid]=CreatePlayerTextDraw(playerid,154.0,58.0,
        mode==0?"SERVER PALETTE":"GTA VEHICLE COLORS");
    PlayerTextDrawFont(playerid,FC_ColorTitle[playerid],1);
    PlayerTextDrawLetterSize(playerid,FC_ColorTitle[playerid],0.23,1.0);
    PlayerTextDrawTextSize(playerid,FC_ColorTitle[playerid],340.0,18.0);
    PlayerTextDrawColor(playerid,FC_ColorTitle[playerid],0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid,FC_ColorTitle[playerid],1);
    PlayerTextDrawSetSelectable(playerid,FC_ColorTitle[playerid],0);

    FC_ColorHint[playerid]=CreatePlayerTextDraw(playerid,154.0,80.0,
        mode==0?"Select a swatch to inspect its name, HEX and RGB":"Select a swatch to inspect vehicle color ID, HEX and RGB");
    PlayerTextDrawFont(playerid,FC_ColorHint[playerid],1);
    PlayerTextDrawLetterSize(playerid,FC_ColorHint[playerid],0.15,0.8);
    PlayerTextDrawTextSize(playerid,FC_ColorHint[playerid],340.0,15.0);
    PlayerTextDrawColor(playerid,FC_ColorHint[playerid],0xC9D2DCFF);
    PlayerTextDrawSetOutline(playerid,FC_ColorHint[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FC_ColorHint[playerid],0);

    for(new i;i<FC_COLOR_CELLS;i++)
    {
        new index=page*FC_COLOR_CELLS+i;
        if(index>=total) break;
        new col=i%5,row=i/5,rgb,label[8];
        if(mode==0)
        {
            rgb=FC_PaletteRGB[index];
            format(label,sizeof(label),"%d",index);
        }
        else
        {
            rgb=FC_HexRgb(FC_VehicleHex[index]);
            format(label,sizeof(label),"%d",index);
        }
        FC_ColorCells[playerid][i]=CreatePlayerTextDraw(playerid,
            177.0+(float(col)*58.0),108.0+(float(row)*35.0),label);
        PlayerTextDrawFont(playerid,FC_ColorCells[playerid][i],1);
        PlayerTextDrawLetterSize(playerid,FC_ColorCells[playerid][i],0.16,0.76);
        PlayerTextDrawTextSize(playerid,FC_ColorCells[playerid][i],56.0,31.0);
        PlayerTextDrawAlignment(playerid,FC_ColorCells[playerid][i],2);
        PlayerTextDrawUseBox(playerid,FC_ColorCells[playerid][i],1);
        PlayerTextDrawBoxColor(playerid,FC_ColorCells[playerid][i],FC_ColorRgba(rgb));
        PlayerTextDrawBackgroundColor(playerid,FC_ColorCells[playerid][i],0x000000FF);
        PlayerTextDrawColor(playerid,FC_ColorCells[playerid][i],0xFFFFFFFF);
        PlayerTextDrawSetOutline(playerid,FC_ColorCells[playerid][i],1);
        PlayerTextDrawSetShadow(playerid,FC_ColorCells[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,FC_ColorCells[playerid][i],1);
        PlayerTextDrawShow(playerid,FC_ColorCells[playerid][i]);
    }
    FC_ColorPrev[playerid]=CreatePlayerTextDraw(playerid,164.0,326.0,"< PREV");
    FC_ColorNext[playerid]=CreatePlayerTextDraw(playerid,253.0,326.0,"NEXT >");
    FC_ColorClose[playerid]=CreatePlayerTextDraw(playerid,421.0,326.0,"CLOSE");
    new PlayerText:buttons[3];
    buttons[0]=FC_ColorPrev[playerid];
    buttons[1]=FC_ColorNext[playerid];
    buttons[2]=FC_ColorClose[playerid];
    for(new b;b<3;b++)
    {
        PlayerTextDrawFont(playerid,buttons[b],1);
        PlayerTextDrawLetterSize(playerid,buttons[b],0.19,0.95);
        PlayerTextDrawTextSize(playerid,buttons[b],78.0,28.0);
        PlayerTextDrawAlignment(playerid,buttons[b],2);
        PlayerTextDrawUseBox(playerid,buttons[b],1);
        PlayerTextDrawBoxColor(playerid,buttons[b],b==2?0x8E4148FF:0xA87B32FF);
        PlayerTextDrawBackgroundColor(playerid,buttons[b],0x18283BFF);
        PlayerTextDrawColor(playerid,buttons[b],0xF7F8FAFF);
        PlayerTextDrawSetOutline(playerid,buttons[b],0);
        PlayerTextDrawSetShadow(playerid,buttons[b],1);
        PlayerTextDrawSetSelectable(playerid,buttons[b],1);
    }
    FC_ColorPageText[playerid]=CreatePlayerTextDraw(playerid,340.0,329.0,"1/1");
    PlayerTextDrawFont(playerid,FC_ColorPageText[playerid],1);
    PlayerTextDrawLetterSize(playerid,FC_ColorPageText[playerid],0.17,0.85);
    PlayerTextDrawTextSize(playerid,FC_ColorPageText[playerid],45.0,20.0);
    PlayerTextDrawAlignment(playerid,FC_ColorPageText[playerid],2);
    PlayerTextDrawColor(playerid,FC_ColorPageText[playerid],0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid,FC_ColorPageText[playerid],1);
    PlayerTextDrawSetSelectable(playerid,FC_ColorPageText[playerid],0);

    new pageText[16];
    format(pageText,sizeof(pageText),"%d/%d",page+1,pages);
    PlayerTextDrawSetString(playerid,FC_ColorPageText[playerid],pageText);
    FC_ColorGridActive[playerid]=true;
    PlayerTextDrawShow(playerid,FC_ColorTitle[playerid]);
    PlayerTextDrawShow(playerid,FC_ColorHint[playerid]);
    PlayerTextDrawShow(playerid,FC_ColorPrev[playerid]);
    PlayerTextDrawShow(playerid,FC_ColorNext[playerid]);
    PlayerTextDrawShow(playerid,FC_ColorPageText[playerid]);
    PlayerTextDrawShow(playerid,FC_ColorClose[playerid]);
    SelectTextDraw(playerid,0xEDBE66FF);
    return 1;
}
stock FC_ColorShowDetail(playerid,index)
{
    new total=FC_ColorTotal(FC_ColorMode[playerid]);
    if(index<0||index>=total) return Error(playerid,"ID warna tidak valid.");
    FC_ColorSelected[playerid]=index;
    new rgb,hex[7],detail[192],title[48];
    if(FC_ColorMode[playerid]==0)
    {
        rgb=FC_PaletteRGB[index];
        FC_FormatHex(rgb,hex,sizeof(hex));
        format(title,sizeof(title),"Server Color #%d",index);
        format(detail,sizeof(detail),"Name: %s\nID: %d\nPreview: {%s}########{FFFFFF}\nHEX: #%s\nRGB: %d, %d, %d",
            FC_PaletteName[index],index,hex,hex,(rgb>>16)&0xFF,(rgb>>8)&0xFF,rgb&0xFF);
    }
    else
    {
        format(hex,sizeof(hex),"%s",FC_VehicleHex[index]);
        rgb=FC_HexRgb(hex);
        format(title,sizeof(title),"Vehicle Color #%d",index);
        format(detail,sizeof(detail),"GTA Vehicle Color ID: %d\nPreview: {%s}########{FFFFFF}\nHEX: #%s\nRGB: %d, %d, %d",
            index,hex,hex,(rgb>>16)&0xFF,(rgb>>8)&0xFF,rgb&0xFF);
    }
    FC_ColorDestroyGrid(playerid);
    return ShowPlayerDialog(playerid,FC_COLOR_DETAIL,DIALOG_STYLE_MSGBOX,title,detail,"Back","Close");
}
stock FactionColor_ShowMain(playerid)
{
    FactionUI_ClearChat(playerid);
    if(FC_ColorGridActive[playerid]) FC_ColorDestroyGrid(playerid);
    return ShowPlayerDialog(playerid,FC_COLOR_MAIN,DIALOG_STYLE_LIST,"Color Reference",
        "Server Color Palette (36 colors)\nVehicle Color Palette (256 colors)","Open","Close");
}
CMD:listcolor(playerid,params[])
{
    #pragma unused params
    return FactionColor_ShowMain(playerid);
}
stock FactionColor_Cancel(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!FC_ColorGridActive[playerid]) return 0;
    FC_ColorDestroyGrid(playerid,false);
    return 1;
}
public FactionColor_OnClick(playerid,playertextid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!FC_ColorGridActive[playerid]) return 0;
    printf("[COLOR UI CLICK] player=%d mode=%d page=%d td=%d prev=%d next=%d close=%d",
        playerid,FC_ColorMode[playerid],FC_ColorPage[playerid],playertextid,
        _:FC_ColorPrev[playerid],_:FC_ColorNext[playerid],_:FC_ColorClose[playerid]);
    if(playertextid==_:FC_ColorClose[playerid])
    {
        FC_ColorDestroyGrid(playerid);
        return FactionColor_ShowMain(playerid);
    }
    if(playertextid==_:FC_ColorPrev[playerid])
    {
        if(FC_ColorPage[playerid]>0) return FC_ColorOpenGrid(playerid,FC_ColorMode[playerid],FC_ColorPage[playerid]-1);
        return 1;
    }
    if(playertextid==_:FC_ColorNext[playerid])
    {
        new pages=(FC_ColorTotal(FC_ColorMode[playerid])+FC_COLOR_CELLS-1)/FC_COLOR_CELLS;
        if(FC_ColorPage[playerid]+1<pages)
            return FC_ColorOpenGrid(playerid,FC_ColorMode[playerid],FC_ColorPage[playerid]+1);
        return 1;
    }
    for(new i;i<FC_COLOR_CELLS;i++)
    {
        if(playertextid==_:FC_ColorCells[playerid][i])
            return FC_ColorShowDetail(playerid,FC_ColorPage[playerid]*FC_COLOR_CELLS+i);
    }
    return 0;
}
stock FactionColor_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused inputtext
    if(dialogid==FC_COLOR_MAIN)
    {
        if(!response) return 1;
        if(listitem==0) return FC_ColorOpenGrid(playerid,0,0);
        if(listitem==1) return FC_ColorOpenGrid(playerid,1,0);
        return 1;
    }
    if(dialogid==FC_COLOR_DETAIL)
    {
        if(!response) return 1;
        return FC_ColorOpenGrid(playerid,FC_ColorMode[playerid],FC_ColorPage[playerid]);
    }
    return 0;
}


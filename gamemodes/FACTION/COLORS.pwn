// Colour IDs for faction UI and GTA San Andreas vehicles.
#define FC_COLOR_MAIN 61700
#define FC_COLOR_PALETTE 61701
#define FC_COLOR_VEHICLE 61702
#define FC_COLOR_DETAIL 61703
#define FC_COLOR_PAGE_SIZE 32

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
new FC_ColorRows[MAX_PLAYERS][FC_COLOR_PAGE_SIZE+2];
new FC_ColorCount[MAX_PLAYERS], FC_ColorPage[MAX_PLAYERS], FC_ColorMode[MAX_PLAYERS];

stock FactionCore_ColorIdToRGB(id,&color)
{
    if(id<0||id>=sizeof(FC_PaletteRGB)) return 0;
    color=FC_PaletteRGB[id];
    return 1;
}

stock FactionColor_ShowMain(playerid)
{
    return ShowPlayerDialog(playerid,FC_COLOR_MAIN,DIALOG_STYLE_LIST,"Color Reference",
        "ID Color (Server Palette)\nVehicle Color ID (GTA SA 0-255)","Open","Close");
}
CMD:listcolor(playerid,params[])
{
    #pragma unused params
    return FactionColor_ShowMain(playerid);
}
stock FactionColor_ShowPalette(playerid)
{
    new list[3000],line[128],hex[7];
    format(list,sizeof(list),"ID\tPreview\tName\tHEX\t0xHEX\n");
    FC_ColorCount[playerid]=sizeof(FC_PaletteRGB);
    for(new i;i<FC_ColorCount[playerid];i++)
    {
        format(hex,sizeof(hex),"%06X",FC_PaletteRGB[i]);
        format(line,sizeof(line),"%d\t{%s}####{FFFFFF}\t%s\t#%s\t0x%s\n",i,hex,FC_PaletteName[i],hex,hex);
        strcat(list,line);
    }
    return ShowPlayerDialog(playerid,FC_COLOR_PALETTE,DIALOG_STYLE_TABLIST_HEADERS,"Server Color IDs",list,"Detail","Back");
}
stock FactionColor_ShowVehicles(playerid,page)
{
    new pages=(sizeof(FC_VehicleHex)+FC_COLOR_PAGE_SIZE-1)/FC_COLOR_PAGE_SIZE;
    if(page<0) page=0;
    if(page>=pages) page=pages-1;
    FC_ColorPage[playerid]=page;
    new list[2600],line[96],row=0,start=page*FC_COLOR_PAGE_SIZE,end=start+FC_COLOR_PAGE_SIZE;
    if(end>sizeof(FC_VehicleHex)) end=sizeof(FC_VehicleHex);
    format(list,sizeof(list),"ID\tPreview\tHEX\n");
    if(page>0)
    {
        FC_ColorRows[playerid][row++]=-1;
        strcat(list,"< Previous Page\t\t\n");
    }
    for(new i=start;i<end;i++)
    {
        FC_ColorRows[playerid][row++]=i;
        format(line,sizeof(line),"%d\t{%s}####{FFFFFF}\t#%s / 0x%s\n",i,FC_VehicleHex[i],FC_VehicleHex[i],FC_VehicleHex[i]);
        strcat(list,line);
    }
    if(page+1<pages)
    {
        FC_ColorRows[playerid][row++]=-2;
        strcat(list,"Next Page >\t\t\n");
    }
    FC_ColorCount[playerid]=row;
    new title[48];
    format(title,sizeof(title),"Vehicle Color ID (%d/%d)",page+1,pages);
    return ShowPlayerDialog(playerid,FC_COLOR_VEHICLE,DIALOG_STYLE_TABLIST_HEADERS,title,list,"Detail","Back");
}
stock FactionColor_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused inputtext
    if(dialogid==FC_COLOR_MAIN)
    {
        if(!response) return 1;
        if(listitem==0) return FactionColor_ShowPalette(playerid);
        if(listitem==1) return FactionColor_ShowVehicles(playerid,0);
        return 1;
    }
    if(dialogid==FC_COLOR_PALETTE)
    {
        if(!response) return FactionColor_ShowMain(playerid);
        if(listitem<0||listitem>=sizeof(FC_PaletteRGB)) return Error(playerid,"ID warna tidak valid.");
        new hex[7],detail[160];
        format(hex,sizeof(hex),"%06X",FC_PaletteRGB[listitem]);
        format(detail,sizeof(detail),"ID Color: %d\nPreview: {%s}########{FFFFFF}\nName: %s\nHEX: #%s\n0xHEX: 0x%s",listitem,hex,FC_PaletteName[listitem],hex,hex);
        FC_ColorMode[playerid]=0;
        return ShowPlayerDialog(playerid,FC_COLOR_DETAIL,DIALOG_STYLE_MSGBOX,"Color Detail",detail,"Back","");
    }
    if(dialogid==FC_COLOR_VEHICLE)
    {
        if(!response) return FactionColor_ShowMain(playerid);
        if(listitem<0||listitem>=FC_ColorCount[playerid]) return Error(playerid,"Vehicle color tidak valid.");
        new id=FC_ColorRows[playerid][listitem],detail[128];
        if(id==-1) return FactionColor_ShowVehicles(playerid,FC_ColorPage[playerid]-1);
        if(id==-2) return FactionColor_ShowVehicles(playerid,FC_ColorPage[playerid]+1);
        format(detail,sizeof(detail),"Vehicle Color ID: %d\nPreview: {%s}########{FFFFFF}\nHEX: #%s\n0xHEX: 0x%s",id,FC_VehicleHex[id],FC_VehicleHex[id],FC_VehicleHex[id]);
        FC_ColorMode[playerid]=1;
        return ShowPlayerDialog(playerid,FC_COLOR_DETAIL,DIALOG_STYLE_MSGBOX,"Vehicle Color Detail",detail,"Back","");
    }
    if(dialogid==FC_COLOR_DETAIL)
    {
        if(!response) return 1;
        if(FC_ColorMode[playerid]) return FactionColor_ShowVehicles(playerid,FC_ColorPage[playerid]);
        return FactionColor_ShowPalette(playerid);
    }
    return 0;
}

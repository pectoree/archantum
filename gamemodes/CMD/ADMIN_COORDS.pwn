// Temporary admin coordinate list. Entries live in memory and reset on server restart.
#define ACO_MAX 50
#define ACO_DLG_LIST 31980
#define ACO_DLG_ACTION 31981
#define ACO_DLG_CLEAR 31982

new ACO_Count;
new Float:ACO_X[ACO_MAX],Float:ACO_Y[ACO_MAX],Float:ACO_Z[ACO_MAX],Float:ACO_A[ACO_MAX];
new ACO_World[ACO_MAX],ACO_Interior[ACO_MAX];
new ACO_Location[ACO_MAX][MAX_ZONE_NAME];
new ACO_Selected[MAX_PLAYERS];

stock ACO_ShowList(playerid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pAdmin]<2)
        return PermissionError(playerid);
    if(ACO_Count<1) return Error(playerid,"Belum ada koordinat tersimpan. Gunakan /getco terlebih dahulu.");
    new list[4096],line[160];
    format(list,sizeof(list),"No\tKoordinat\tLocation\n");
    for(new i;i<ACO_Count;i++)
    {
        format(line,sizeof(line),"%d\t%.2f, %.2f, %.2f\t%s\n",
            i+1,ACO_X[i],ACO_Y[i],ACO_Z[i],ACO_Location[i]);
        strcat(list,line,sizeof(list));
    }
    format(line,sizeof(line),"DELETE ALL\t-\tHapus semua koordinat");
    strcat(list,line,sizeof(list));
    return ShowPlayerDialog(playerid,ACO_DLG_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Saved Coordinates",list,"Pilih","Close");
}

stock ACO_Swap(first,second)
{
    new Float:tf;
    tf=ACO_X[first]; ACO_X[first]=ACO_X[second]; ACO_X[second]=tf;
    tf=ACO_Y[first]; ACO_Y[first]=ACO_Y[second]; ACO_Y[second]=tf;
    tf=ACO_Z[first]; ACO_Z[first]=ACO_Z[second]; ACO_Z[second]=tf;
    tf=ACO_A[first]; ACO_A[first]=ACO_A[second]; ACO_A[second]=tf;
    new ti;
    ti=ACO_World[first]; ACO_World[first]=ACO_World[second]; ACO_World[second]=ti;
    ti=ACO_Interior[first]; ACO_Interior[first]=ACO_Interior[second]; ACO_Interior[second]=ti;
    new location[MAX_ZONE_NAME];
    format(location,sizeof(location),"%s",ACO_Location[first]);
    format(ACO_Location[first],MAX_ZONE_NAME,"%s",ACO_Location[second]);
    format(ACO_Location[second],MAX_ZONE_NAME,"%s",location);
    return 1;
}

CMD:getco(playerid,params[])
{
    #pragma unused params
    if(pData[playerid][pAdmin]<2) return PermissionError(playerid);
    if(ACO_Count>=ACO_MAX) return Error(playerid,"Daftar koordinat penuh. Hapus beberapa koordinat dari /myco.");
    new index=ACO_Count,location[MAX_ZONE_NAME];
    GetPlayerPos(playerid,ACO_X[index],ACO_Y[index],ACO_Z[index]);
    GetPlayerFacingAngle(playerid,ACO_A[index]);
    ACO_World[index]=GetPlayerVirtualWorld(playerid);
    ACO_Interior[index]=GetPlayerInterior(playerid);
    GetPlayer3DZone(playerid,location,sizeof(location));
    if(isnull(location)) format(location,sizeof(location),"Unknown");
    format(ACO_Location[index],MAX_ZONE_NAME,"%s",location);
    ACO_Count++;
    SendClientMessageEx(playerid,COLOR_WHITE,"Koordinat #%d tersimpan: %.2f, %.2f, %.2f | %s",
        ACO_Count,ACO_X[index],ACO_Y[index],ACO_Z[index],ACO_Location[index]);
    return 1;
}

CMD:myco(playerid,params[])
{
    #pragma unused params
    return ACO_ShowList(playerid);
}

stock AdminCoords_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused inputtext
    if(dialogid==ACO_DLG_LIST)
    {
        if(!response) return 1;
        if(listitem==ACO_Count)
            return ShowPlayerDialog(playerid,ACO_DLG_CLEAR,DIALOG_STYLE_MSGBOX,
                "Delete All Coordinates","Hapus seluruh koordinat sementara yang tersimpan?", "Delete All","Cancel");
        if(listitem<0||listitem>=ACO_Count) return Error(playerid,"Koordinat tidak valid.");
        ACO_Selected[playerid]=listitem;
        new title[48],menu[80];
        format(title,sizeof(title),"Coordinate #%d",listitem+1);
        format(menu,sizeof(menu),"Delete\nUp\nDown\nTP");
        return ShowPlayerDialog(playerid,ACO_DLG_ACTION,DIALOG_STYLE_LIST,title,menu,"Select","Close");
    }
    if(dialogid==ACO_DLG_CLEAR)
    {
        if(!response) return ACO_ShowList(playerid);
        ACO_Count=0;
        ACO_Selected[playerid]=-1;
        SendClientMessageEx(playerid,COLOR_WHITE,"Seluruh koordinat sementara sudah dihapus.");
        return 1;
    }
    if(dialogid==ACO_DLG_ACTION)
    {
        if(!response) return ACO_ShowList(playerid);
        new index=ACO_Selected[playerid];
        if(index<0||index>=ACO_Count) return Error(playerid,"Pilihan koordinat sudah tidak valid.");
        switch(listitem)
        {
            case 0:
            {
                for(new i=index;i<ACO_Count-1;i++) ACO_Swap(i,i+1);
                ACO_Count--;
                ACO_Selected[playerid]=-1;
                SendClientMessageEx(playerid,COLOR_WHITE,"Koordinat berhasil dihapus.");
                return ACO_ShowList(playerid);
            }
            case 1:
            {
                if(index<=0) return Error(playerid,"Koordinat sudah berada di urutan paling atas.");
                ACO_Swap(index,index-1);
                ACO_Selected[playerid]=index-1;
                SendClientMessageEx(playerid,COLOR_WHITE,"Urutan koordinat dinaikkan satu posisi.");
                return ACO_ShowList(playerid);
            }
            case 2:
            {
                if(index>=ACO_Count-1) return Error(playerid,"Koordinat sudah berada di urutan paling bawah.");
                ACO_Swap(index,index+1);
                ACO_Selected[playerid]=index+1;
                SendClientMessageEx(playerid,COLOR_WHITE,"Urutan koordinat diturunkan satu posisi.");
                return ACO_ShowList(playerid);
            }
            case 3:
            {
                SetPlayerVirtualWorld(playerid,ACO_World[index]);
                SetPlayerInterior(playerid,ACO_Interior[index]);
                SetPlayerPos(playerid,ACO_X[index],ACO_Y[index],ACO_Z[index]);
                SetPlayerFacingAngle(playerid,ACO_A[index]);
                SetCameraBehindPlayer(playerid);
                SendClientMessageEx(playerid,COLOR_WHITE,"Teleport ke koordinat #%d (%s).",index+1,ACO_Location[index]);
                return 1;
            }
        }
        return 1;
    }
    return 0;
}

#define PHONEBOOK_MAX_CONTACTS 30
#define PHONEBOOK_LIST 0x7E20
#define PHONEBOOK_ACTION 0x7E21
#define PHONEBOOK_ADD_NAME 0x7E22
#define PHONEBOOK_ADD_NUMBER 0x7E23
#define PHONEBOOK_RENAME 0x7E24
#define PHONEBOOK_SMS 0x7E25
#define PHONEBOOK_AIRDROP 0x7E26
#define PHONEBOOK_DELETE 0x7E27

new PhonebookContactIds[MAX_PLAYERS][PHONEBOOK_MAX_CONTACTS];
new PhonebookContactNumbers[MAX_PLAYERS][PHONEBOOK_MAX_CONTACTS];
new PhonebookContactNames[MAX_PLAYERS][PHONEBOOK_MAX_CONTACTS][40];
new PhonebookContactCount[MAX_PLAYERS],PhonebookSelected[MAX_PLAYERS];
new PhonebookTempName[MAX_PLAYERS][40];
new PhonebookAirdropFrom[MAX_PLAYERS],PhonebookAirdropFromDB[MAX_PLAYERS];

forward Phonebook_OnContactSaved(playerid,showList);
forward Phonebook_OnContactUpdated(playerid);

stock Phonebook_PhoneReady(playerid)
{
    return IsPlayerConnected(playerid) && pData[playerid][IsLoggedIn] &&
        Inventory_Count(playerid,"Phone")>0 && pData[playerid][pUsePhone] &&
        pData[playerid][pPhone]>0;
}
stock Phonebook_DeviceReady(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"You must be logged in to use Contacts.");
    if(Inventory_Count(playerid,"Phone")<1||!pData[playerid][pUsePhone])
        return Error(playerid,"Turn on your phone and make sure you have a Phone item.");
    if(pData[playerid][pPhone]<=0)
        return Error(playerid,"Pasang SIM card terlebih dahulu.");
    return 1;
}
stock Phonebook_HasNumber(playerid,number)
{
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id FROM phonebook WHERE owner=%d AND cnumber=%d LIMIT 1",
        pData[playerid][pID],number);
    mysql_query(g_SQL,query);
    return cache_num_rows()>0;
}
stock Player_ContactCount(playerid)
{
    new query[256],count;
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT COUNT(*) AS total FROM phonebook WHERE owner=%d",pData[playerid][pID]);
    mysql_query(g_SQL,query);
    if(cache_num_rows()) cache_get_value_name_int(0,"total",count);
    return count;
}
stock ReturnPlayerContactID(playerid,hslot)
{
    if(hslot<1||hslot>PHONEBOOK_MAX_CONTACTS) return -1;
    new query[256],dbid;
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id FROM phonebook WHERE owner=%d ORDER BY id ASC LIMIT %d,1",
        pData[playerid][pID],hslot-1);
    mysql_query(g_SQL,query);
    if(cache_num_rows()) cache_get_value_name_int(0,"id",dbid);
    return cache_num_rows()?dbid:-1;
}
stock Player_OwnsContact(playerid,id)
{
    if(!IsPlayerConnected(playerid)||id<1) return 0;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id FROM phonebook WHERE owner=%d AND id=%d LIMIT 1",
        pData[playerid][pID],id);
    mysql_query(g_SQL,query);
    return cache_num_rows()>0;
}
stock Phonebook_SaveContact(playerid,const cname[],number,bool:showList)
{
    if(!Phonebook_PhoneReady(playerid)) return Error(playerid,"Phone or SIM card is not available.");
    if(number<1||number>999999999) return Error(playerid,"Invalid phone number.");
    if(isnull(cname)||strlen(cname)>39) return Error(playerid,"Contact name must be 1-39 characters.");
    if(Phonebook_HasNumber(playerid,number)) return Error(playerid,"This number is already in Contacts.");
    if(Player_ContactCount(playerid)>=PHONEBOOK_MAX_CONTACTS)
        return Error(playerid,"Contacts penuh. Maksimal 30 nomor.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO phonebook (owner,cname,cnumber) VALUES (%d,'%e',%d)",
        pData[playerid][pID],cname,number);
    mysql_tquery(g_SQL,query,"Phonebook_OnContactSaved","dd",playerid,showList);
    return 1;
}
stock AddPlayerContact(playerid,const cname[],cnumber)
{
    return Phonebook_SaveContact(playerid,cname,cnumber,false);
}
public Phonebook_OnContactSaved(playerid,showList)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Contact could not be saved.");
    Info(playerid,"Contact saved successfully.");
    if(showList) DisplayContact(playerid);
    return 1;
}
public Phonebook_OnContactUpdated(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Contact could not be updated.");
    return DisplayContact(playerid);
}
stock DisplayContact(playerid)
{
    if(!Phonebook_DeviceReady(playerid)) return 1;
    new query[512],list[3000],line[128];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,cname,cnumber FROM phonebook WHERE owner=%d ORDER BY id ASC LIMIT %d",
        pData[playerid][pID],PHONEBOOK_MAX_CONTACTS);
    mysql_query(g_SQL,query);
    if(mysql_errno(g_SQL)) return Error(playerid,"Contacts could not be loaded.");
    PhonebookContactCount[playerid]=0;
    format(list,sizeof(list),"Name\tNumber\nAirdrop Nearby\t-\nAdd Contact\t-\n");
    new rows=cache_num_rows();
    if(rows>PHONEBOOK_MAX_CONTACTS) rows=PHONEBOOK_MAX_CONTACTS;
    for(new i;i<rows;i++)
    {
        cache_get_value_name_int(i,"id",PhonebookContactIds[playerid][i]);
        cache_get_value_name(i,"cname",PhonebookContactNames[playerid][i],40);
        cache_get_value_name_int(i,"cnumber",PhonebookContactNumbers[playerid][i]);
        format(line,sizeof(line),"%s\t%d\n",
            PhonebookContactNames[playerid][i],PhonebookContactNumbers[playerid][i]);
        strcat(list,line);
        PhonebookContactCount[playerid]++;
    }
    return ShowPlayerDialog(playerid,PHONEBOOK_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Phone | Contacts",list,"Select","Close");
}
stock Phonebook_ShowActions(playerid,index)
{
    if(index<0||index>=PhonebookContactCount[playerid]) return DisplayContact(playerid);
    PhonebookSelected[playerid]=index;
    new detail[160];
    format(detail,sizeof(detail),"Call\nSend SMS\nRename Contact\nDelete Contact");
    return ShowPlayerDialog(playerid,PHONEBOOK_ACTION,DIALOG_STYLE_LIST,
        PhonebookContactNames[playerid][index],detail,"Select","Back");
}
stock Phonebook_Airdrop(playerid)
{
    if(!Phonebook_DeviceReady(playerid)) return 1;
    new Float:x,Float:y,Float:z,Float:distance,Float:nearest=10.0;
    new target=INVALID_PLAYER_ID;
    GetPlayerPos(playerid,x,y,z);
    foreach(new i:Player)
    {
        if(i==playerid||!Phonebook_PhoneReady(i)) continue;
        if(GetPlayerInterior(i)!=GetPlayerInterior(playerid)||
            GetPlayerVirtualWorld(i)!=GetPlayerVirtualWorld(playerid)) continue;
        distance=GetPlayerDistanceFromPoint(i,x,y,z);
        if(distance<=nearest)
        {
            nearest=distance;
            target=i;
        }
    }
    if(target==INVALID_PLAYER_ID)
        return Error(playerid,"No active phone with a SIM card is within 10 meters.");
    if(PhonebookAirdropFrom[target]!=INVALID_PLAYER_ID)
        return Error(playerid,"Pemain terdekat sedang memiliki permintaan Airdrop lain.");
    PhonebookAirdropFrom[target]=playerid;
    PhonebookAirdropFromDB[target]=pData[playerid][pID];
    new message[256];
    format(message,sizeof(message),
        "%s (ID: %d, nomor: %d) wants to exchange contacts with you. If accepted, both phone numbers will be saved.",
        pData[playerid][pName],playerid,pData[playerid][pPhone]);
    ShowPlayerDialog(target,PHONEBOOK_AIRDROP,DIALOG_STYLE_MSGBOX,
        "Phone | Airdrop",message,"Accept","Decline");
    Info(playerid,"Permintaan Airdrop dikirim ke %s.",pData[target][pName]);
    return 1;
}
stock Phonebook_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==PHONEBOOK_LIST)
    {
        if(!response) return 1;
        if(listitem==0) return Phonebook_Airdrop(playerid);
        if(listitem==1)
            return ShowPlayerDialog(playerid,PHONEBOOK_ADD_NAME,DIALOG_STYLE_INPUT,
                "Contacts | Add","Enter the contact name:","Next","Cancel");
        return Phonebook_ShowActions(playerid,listitem-2);
    }
    if(dialogid==PHONEBOOK_ACTION)
    {
        if(!response) return DisplayContact(playerid);
        new index=PhonebookSelected[playerid];
        if(index<0||index>=PhonebookContactCount[playerid]) return DisplayContact(playerid);
        new number=PhonebookContactNumbers[playerid][index],params[180];
        switch(listitem)
        {
            case 0:
            {
                format(params,sizeof(params),"%d",number);
                return callcmd::call(playerid,params);
            }
            case 1:
                return ShowPlayerDialog(playerid,PHONEBOOK_SMS,DIALOG_STYLE_INPUT,
                    "Contacts | SMS","Write a message (up to 50 characters):","Send","Cancel");
            case 2:
                return ShowPlayerDialog(playerid,PHONEBOOK_RENAME,DIALOG_STYLE_INPUT,
                    "Contacts | Rename","Enter the new name:","Save","Cancel");
            case 3:
                return ShowPlayerDialog(playerid,PHONEBOOK_DELETE,DIALOG_STYLE_MSGBOX,
                    "Contacts | Delete","Delete the selected contact?","Delete","Cancel");
        }
        return 1;
    }
    if(dialogid==PHONEBOOK_ADD_NAME)
    {
        if(!response) return DisplayContact(playerid);
        if(isnull(inputtext)||strlen(inputtext)>39)
            return ShowPlayerDialog(playerid,PHONEBOOK_ADD_NAME,DIALOG_STYLE_INPUT,
                "Contacts | Add","Name must be 1-39 characters.","Next","Cancel");
        format(PhonebookTempName[playerid],40,"%s",inputtext);
        return ShowPlayerDialog(playerid,PHONEBOOK_ADD_NUMBER,DIALOG_STYLE_INPUT,
            "Contacts | Add","Enter the phone number:","Save","Cancel");
    }
    if(dialogid==PHONEBOOK_ADD_NUMBER)
    {
        if(!response) return DisplayContact(playerid);
        new number;
        if(sscanf(inputtext,"d",number)||number<1||number>999999999)
            return ShowPlayerDialog(playerid,PHONEBOOK_ADD_NUMBER,DIALOG_STYLE_INPUT,
                "Contacts | Add","Invalid number. Enter a valid phone number.","Save","Cancel");
        return Phonebook_SaveContact(playerid,PhonebookTempName[playerid],number,true);
    }
    if(dialogid==PHONEBOOK_RENAME)
    {
        if(!response) return Phonebook_ShowActions(playerid,PhonebookSelected[playerid]);
        if(isnull(inputtext)||strlen(inputtext)>39)
            return ShowPlayerDialog(playerid,PHONEBOOK_RENAME,DIALOG_STYLE_INPUT,
                "Contacts | Rename","Name must be 1-39 characters.","Save","Cancel");
        new index=PhonebookSelected[playerid],query[512];
        if(index<0||index>=PhonebookContactCount[playerid]) return DisplayContact(playerid);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE phonebook SET cname='%e' WHERE owner=%d AND id=%d",
            inputtext,pData[playerid][pID],PhonebookContactIds[playerid][index]);
        mysql_tquery(g_SQL,query,"Phonebook_OnContactUpdated","d",playerid);
        return 1;
    }
    if(dialogid==PHONEBOOK_SMS)
    {
        if(!response) return Phonebook_ShowActions(playerid,PhonebookSelected[playerid]);
        if(isnull(inputtext)||strlen(inputtext)>50)
            return ShowPlayerDialog(playerid,PHONEBOOK_SMS,DIALOG_STYLE_INPUT,
                "Contacts | SMS","Pesan harus 1-50 karakter.","Send","Cancel");
        new index=PhonebookSelected[playerid],params[180];
        if(index<0||index>=PhonebookContactCount[playerid]) return DisplayContact(playerid);
        format(params,sizeof(params),"%d %s",PhonebookContactNumbers[playerid][index],inputtext);
        return callcmd::sms(playerid,params);
    }
    if(dialogid==PHONEBOOK_DELETE)
    {
        if(!response) return DisplayContact(playerid);
        new index=PhonebookSelected[playerid],query[256];
        if(index<0||index>=PhonebookContactCount[playerid]) return DisplayContact(playerid);
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM phonebook WHERE owner=%d AND id=%d",
            pData[playerid][pID],PhonebookContactIds[playerid][index]);
        mysql_tquery(g_SQL,query,"Phonebook_OnContactUpdated","d",playerid);
        return 1;
    }
    if(dialogid==PHONEBOOK_AIRDROP)
    {
        new sender=PhonebookAirdropFrom[playerid];
        if(!response)
        {
            if(sender>=0&&sender<MAX_PLAYERS&&IsPlayerConnected(sender))
                Info(sender,"%s menolak permintaan Airdrop.",pData[playerid][pName]);
            PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
            PhonebookAirdropFromDB[playerid]=0;
            return 1;
        }
        if(sender<0||sender>=MAX_PLAYERS||!Phonebook_PhoneReady(sender)||
            !Phonebook_PhoneReady(playerid)||pData[sender][pID]!=PhonebookAirdropFromDB[playerid])
        {
            PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
            return Error(playerid,"This Airdrop request is no longer valid. Make sure both phones are active.");
        }
        if(GetPlayerInterior(sender)!=GetPlayerInterior(playerid)||
            GetPlayerVirtualWorld(sender)!=GetPlayerVirtualWorld(playerid))
        {
            PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
            return Error(playerid,"Airdrop cancelled because one of you changed location.");
        }
        new Float:x,Float:y,Float:z;
        GetPlayerPos(sender,x,y,z);
        if(GetPlayerDistanceFromPoint(playerid,x,y,z)>10.0)
        {
            PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
            return Error(playerid,"Airdrop cancelled because the distance is over 10 meters.");
        }
        new bool:saveReceiver=!Phonebook_HasNumber(playerid,pData[sender][pPhone]) &&
            Player_ContactCount(playerid)<PHONEBOOK_MAX_CONTACTS;
        new bool:saveSender=!Phonebook_HasNumber(sender,pData[playerid][pPhone]) &&
            Player_ContactCount(sender)<PHONEBOOK_MAX_CONTACTS;
        if(saveReceiver) Phonebook_SaveContact(playerid,pData[sender][pName],pData[sender][pPhone],false);
        else Info(playerid,"Sender's number is already saved or your Contacts list is full.");
        if(saveSender) Phonebook_SaveContact(sender,pData[playerid][pName],pData[playerid][pPhone],false);
        else Info(sender,"Recipient's number is already saved or your Contacts list is full.");
        if(!saveReceiver&&!saveSender)
        {
            Info(playerid,"There are no new contacts to save.");
            Info(sender,"There are no new contacts to save.");
        }
        PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
        PhonebookAirdropFromDB[playerid]=0;
        return 1;
    }
    return 0;
}
hook OnPlayerConnect(playerid)
{
    PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
    PhonebookAirdropFromDB[playerid]=0;
    PhonebookTempName[playerid][0]=EOS;
    PhonebookContactCount[playerid]=0;
    PhonebookSelected[playerid]=-1;
    return 1;
}

CMD:phonebook(playerid,params[])
{
    #pragma unused params
    return DisplayContact(playerid);
}

/*

//ENUM DIALOG

	//CONTACT
	DIALOG_PHONECT,
	DIALOG_ADDCTRESPONSE,
	DIALOG_ADDCT,
	DIALOG_EDITCTRESPONSE,
	DIALOG_EDITCTMENU,
	DIALOG_EDITNAMECT,
	DIALOG_EDITNUMBERCT,
	DIALOG_SENDMSGCT

//DIALOGID

	if(dialogid == DIALOG_PHONECT)
	{
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					DisplayContact(playerid);
				}
				case 1:
				{
					ShowPlayerDialog(playerid, DIALOG_ADDCT, DIALOG_STYLE_INPUT, "Add Contact", "Tulis nomor kontak baru yang ingin kamu tambahkan:", "Add", "No");
				}
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_ADDCTRESPONSE)
	{
		if(!response)
			return 1;
		{
			ShowPlayerDialog(playerid, DIALOG_ADDCT, DIALOG_STYLE_INPUT, "Add Contact", "Tulis nomor kontak baru yang ingin kamu tambahkan:", "Add", "No");
		}
	}
	if(dialogid == DIALOG_ADDCT)
	{
		if(Player_ContactCount(playerid) + 1 > 6)
			return Error(playerid, "Kamu tidak dapat menyimpan lebih dari 6 contact");

		if(response)
		{
			new number;
			if(sscanf(inputtext, "d", number))
            {
				new mstr[512];
				format(mstr,sizeof(mstr),"NOTE: Nomor Contact tidak di perbolehkan kosong!");
				ShowPlayerDialog(playerid, DIALOG_ADDCT, DIALOG_STYLE_INPUT,"Add Contact", mstr,"Change","Back");
			}
			else if(number < 1 || number > 9999)
			{
				new mstr[512];
				format(mstr,sizeof(mstr),"NOTE: Nomor Contact harus 1 sampai 4 karakter.");
				ShowPlayerDialog(playerid, DIALOG_ADDCT, DIALOG_STYLE_INPUT,"Add Contact", mstr,"Change","Back");
			}
			else
			{
				AddPlayerContact(playerid, "No Name", number);
				Info(playerid, "Nomor Contact (%d) berhasil ditambahkan", number);
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_EDITCTRESPONSE)
	{
		if(!response)
			return 1;
		{
			SetPVarInt(playerid, "ClickedContact", ReturnPlayerContactID(playerid, (listitem + 1)));
			ShowPlayerDialog(playerid, DIALOG_EDITCTMENU, DIALOG_STYLE_LIST, "Contact Menu", "Edit Name\nEdit Number\nCall Contact\nSMS Contact\nDelete Contact", "Select", "Cancel");
		}
	}
	if(dialogid == DIALOG_EDITCTMENU)
	{
		new dbid = GetPVarInt(playerid, "ClickedContact");
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					new query[512];
					mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM phonebook WHERE id='%d' ORDER BY id ASC LIMIT 30", dbid);
					mysql_query(g_SQL, query);
					new rows = cache_num_rows();

					if(rows)
					{
						new cname[40], string[1024];
						for(new i; i < rows; ++i)
					    {
							cache_get_value_name(i, "cname", cname);

							format(string, sizeof(string), "Contact Name: %s\ntulis nama baru yang ingin anda ubah untuk contact ini", cname);
						}
						ShowPlayerDialog(playerid, DIALOG_EDITNAMECT, DIALOG_STYLE_INPUT, "Edit Contact Name", string, "Yes", "No");
					}
				}
				case 1:
				{
					new query[512];
					mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM phonebook WHERE id='%d' ORDER BY id ASC LIMIT 30", dbid);
					mysql_query(g_SQL, query);
					new rows = cache_num_rows();

					if(rows)
					{
						new cnumber, string[1024];
						for(new i; i < rows; ++i)
					    {
							cache_get_value_name_int(i, "cnumber", cnumber);
							
							format(string, sizeof(string), "Contact Number: %d\ntulis nomor baru yang ingin anda ubah untuk contact ini", cnumber);
						}
						ShowPlayerDialog(playerid, DIALOG_EDITNUMBERCT, DIALOG_STYLE_INPUT, "Edit Contact Number", string, "Yes", "No");
					}
				}
				case 2:
				{
					new query[512];
					mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM phonebook WHERE id='%d' ORDER BY id ASC LIMIT 30", dbid);
					mysql_query(g_SQL, query);
					new rows = cache_num_rows();

					if(rows)
					{
						new cnumber;
						for(new i; i < rows; ++i)
					    {
							cache_get_value_name_int(i, "cnumber", cnumber);

							new ph = cnumber;
							if(ph == pData[playerid][pPhone]) return Error(playerid, "Nomor sedang sibuk!");
							foreach(new ii : Player)
							{
								if(pData[ii][pPhone] == ph)
								{
									if(pData[ii][IsLoggedIn] == false || !IsPlayerConnected(ii)) return Error(playerid, "This number is not actived!");
									if(pData[ii][pUsePhone] == 0) return Error(playerid, "Tidak dapat menelepon, Ponsel tersebut yang dituju sedang Offline");
									if(IsPlayerInRangeOfPoint(ii, 20, 2179.9531,-1009.7586,1021.6880))
										return Error(playerid, "Anda tidak dapat melakukan ini, orang yang dituju sedang berada di OOC Zone");

									if(pData[ii][pCall] == INVALID_PLAYER_ID)
									{
										pData[playerid][pCall] = ii;
										
										SendClientMessageEx(playerid, COLOR_YELLOW, "[CELLPHONE to %d] "WHITE_E"phone begins to ring, please wait for answer!", ph);
										SendClientMessageEx(ii, COLOR_YELLOW, "[CELLPHONE form %d] "WHITE_E"Your phonecell is ringing, type '/p' to answer it!", pData[playerid][pPhone]);
										PlayerPlaySound(playerid, 3600, 0,0,0);
										PlayerPlaySound(ii, 6003, 0,0,0);
										SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USECELLPHONE);
										SendNearbyMessage(playerid, 20.0, COLOR_PURPLE, "* %s takes out a cellphone and calling someone.", ReturnName(playerid));
										return 1;
									}
									else
									{
										Error(playerid, "Nomor ini sedang sibuk.");
										return 1;
									}
								}
							}
						}
					}
				}
				case 3:
				{
					new query[512];
					mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM phonebook WHERE id='%d' ORDER BY id ASC LIMIT 30", dbid);
					mysql_query(g_SQL, query);
					new rows = cache_num_rows();

					if(rows)
					{
						new cnumber, string[1024];
						for(new i; i < rows; ++i)
					    {
							cache_get_value_name_int(i, "cnumber", cnumber);
							format(string, sizeof(string), "SMS To: %d\n\nTulis pesan yang ingin kamu kirim ke nomor diatas", cnumber);
						}
						ShowPlayerDialog(playerid, DIALOG_SENDMSGCT, DIALOG_STYLE_INPUT, "SMS Contact", string, "Send", "Cancel");
					}
				}
				case 4:
				{
					new query[512];
					mysql_format(g_SQL, query, sizeof(query), "DELETE FROM phonebook WHERE id='%d'", dbid);
					mysql_query(g_SQL, query);

					Info(playerid, "Succes deleted contact in db: %d", dbid);
				}
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_SENDMSGCT)
	{
		new dbid = GetPVarInt(playerid, "ClickedContact");

		if(pData[playerid][pPhone] == 0) 
			return Error(playerid, "Anda tidak memiliki Ponsel!");

		if(pData[playerid][pPhoneCredit] <= 0) 
			return Error(playerid, "Anda tidak memiliki Ponsel credits!");

		if(pData[playerid][pInjured] != 0) 
			return Error(playerid, "You cant do at this time.");

		if(response)
		{
			if(isnull(inputtext))
			{
				new mstr[512];
				format(mstr,sizeof(mstr),"NOTE: Pesan sms tidak boleh kosong!");
				ShowPlayerDialog(playerid, DIALOG_SENDMSGCT, DIALOG_STYLE_INPUT,"SMS Contact", mstr, "Send","Cancel");
				return 1;
			}
			if(strlen(inputtext) < 1 || strlen(inputtext) > 50)
			{
				new mstr[512];
				format(mstr,sizeof(mstr),"NOTE: Pesan tidak boleh kurang dari 1 dan lebih dari 50 karakter!.");
				ShowPlayerDialog(playerid, DIALOG_SENDMSGCT, DIALOG_STYLE_INPUT,"SMS Contact", mstr, "Send","Cancel");
				return 1;
			}
			new query[512];
			mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM phonebook WHERE id='%d' ORDER BY id ASC LIMIT 30", dbid);
			mysql_query(g_SQL, query);
			new rows = cache_num_rows();

			if(rows)
			{
				new cnumber, ph;
				for(new i; i < rows; ++i)
			    {
					cache_get_value_name_int(i, "cnumber", cnumber);

					ph = cnumber;
					foreach(new ii : Player)
					{
						if(pData[ii][pPhone] == ph)
						{
							if(pData[ii][pUsePhone] == 0) 
								return Error(playerid, "Tidak dapat SMS, Ponsel tersebut yang dituju sedang Offline");

							if(IsPlayerInRangeOfPoint(ii, 20, 2179.9531,-1009.7586,1021.6880))
								return Error(playerid, "Anda tidak dapat melakukan ini, orang yang dituju sedang berada di OOC Zone");

							if(ii == INVALID_PLAYER_ID || !IsPlayerConnected(ii)) return Error(playerid, "This number is not actived!");
							SendClientMessageEx(playerid, COLOR_YELLOW, "[SMS to %d]"WHITE_E" %s", ph, ColouredText(inputtext));
							SendClientMessageEx(ii, COLOR_YELLOW, "[SMS from %d]"WHITE_E" %s", pData[playerid][pPhone], ColouredText(inputtext));
							Info(ii, "Gunakan "LB_E"'@<text>' "WHITE_E"untuk membalas SMS!");
							PlayerPlaySound(ii, 6003, 0,0,0);
							pData[ii][pSMS] = pData[playerid][pPhone];
							
							pData[playerid][pPhoneCredit] -= 1;
							return 1;
						}
					}
				}
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_EDITNAMECT)
	{
		new dbid = GetPVarInt(playerid, "ClickedContact");
		if(response)
		{
			if(isnull(inputtext))
			{
				new mstr[512];
				format(mstr,sizeof(mstr),"NOTE: Nama Contact tidak di perbolehkan kosong!");
				ShowPlayerDialog(playerid, DIALOG_EDITNAMECT, DIALOG_STYLE_INPUT,"Change Contact Name", mstr,"Change","Back");
				return 1;
			}
			if(strlen(inputtext) > 20 || strlen(inputtext) < 1)
			{
				new mstr[512];
				format(mstr,sizeof(mstr),"NOTE: Nama Contact hanya bisa 1 sampai 20 karakter.");
				ShowPlayerDialog(playerid, DIALOG_EDITNAMECT, DIALOG_STYLE_INPUT,"Change Contact Name", mstr,"Change","Back");
				return 1;
			}
			new query[512];
			mysql_format(g_SQL, query, sizeof(query), "UPDATE phonebook SET cname='%s' WHERE id='%d'", ColouredText(inputtext), dbid);
			mysql_query(g_SQL, query);

			Info(playerid, "Nama contact berhasil diubah menjadi: %s", ColouredText(inputtext));
		}
		return 1;
	}
	if(dialogid == DIALOG_EDITNUMBERCT)
	{
		new dbid = GetPVarInt(playerid, "ClickedContact"), number, mstr[512];
		if(response)
		{
			if(sscanf(inputtext, "d", number))
            {
				format(mstr,sizeof(mstr),"NOTE: Nomor Contact tidak di perbolehkan kosong!");
				ShowPlayerDialog(playerid, DIALOG_EDITNUMBERCT, DIALOG_STYLE_INPUT,"Change Contact Name", mstr,"Change","Back");
			}
			else if(number < 0 || number > 9999)
			{
				format(mstr,sizeof(mstr),"NOTE: Nomor Contact harus 1 sampai 4 karakter.");
				ShowPlayerDialog(playerid, DIALOG_EDITNUMBERCT, DIALOG_STYLE_INPUT,"Change Contact Name", mstr,"Change","Back");
			}
			else
			{
				new query[512];
				mysql_format(g_SQL, query, sizeof(query), "UPDATE phonebook SET cnumber='%d' WHERE id='%d'", strval(inputtext), dbid);
				mysql_query(g_SQL, query);

				Info(playerid, "Nomor contact berhasil diubah menjadi: %d", strval(inputtext));
			}
		}
	}
    return 1;
}

*/

stock Phonebook_Disconnect(playerid)
{
    foreach(new i:Player)
    {
        if(PhonebookAirdropFrom[i]==playerid)
        {
            PhonebookAirdropFrom[i]=INVALID_PLAYER_ID;
            PhonebookAirdropFromDB[i]=0;
            Info(i,"Permintaan Airdrop dibatalkan karena pengirim terputus.");
        }
    }
    PhonebookAirdropFrom[playerid]=INVALID_PLAYER_ID;
    PhonebookAirdropFromDB[playerid]=0;
    return 1;
}

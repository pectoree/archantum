// Native profile, identity-card and admin profile dialogs.
new ProfileCountryResults[MAX_PLAYERS][198], ProfileCountryCount[MAX_PLAYERS], ProfileCountryPage[MAX_PLAYERS], ProfileCountryShown[MAX_PLAYERS];
static const ProfileCountryNames[198][48] = {
    "Afghanistan",
    "Albania",
    "Algeria",
    "Andorra",
    "Angola",
    "Antigua and Barbuda",
    "Argentina",
    "Armenia",
    "Australia",
    "Austria",
    "Azerbaijan",
    "Bahamas",
    "Bahrain",
    "Bangladesh",
    "Barbados",
    "Belarus",
    "Belgium",
    "Belize",
    "Benin",
    "Bhutan",
    "Bolivia",
    "Bosnia and Herzegovina",
    "Botswana",
    "Brazil",
    "Brunei",
    "Bulgaria",
    "Burkina Faso",
    "Burundi",
    "Cabo Verde",
    "Cambodia",
    "Cameroon",
    "Canada",
    "Central African Republic",
    "Chad",
    "Chile",
    "China",
    "Colombia",
    "Comoros",
    "Congo",
    "Costa Rica",
    "Cote d'Ivoire",
    "Croatia",
    "Cuba",
    "Curacao",
    "Cyprus",
    "Czechia",
    "Democratic Republic of the Congo",
    "Denmark",
    "Djibouti",
    "Dominica",
    "Dominican Republic",
    "Ecuador",
    "Egypt",
    "El Salvador",
    "Equatorial Guinea",
    "Eritrea",
    "Estonia",
    "Eswatini",
    "Ethiopia",
    "Fiji",
    "Finland",
    "France",
    "Gabon",
    "Gambia",
    "Georgia",
    "Germany",
    "Ghana",
    "Greece",
    "Grenada",
    "Guatemala",
    "Guinea",
    "Guinea-Bissau",
    "Guyana",
    "Haiti",
    "Honduras",
    "Hungary",
    "Iceland",
    "India",
    "Indonesia",
    "Iran",
    "Iraq",
    "Ireland",
    "Israel",
    "Italy",
    "Jamaica",
    "Japan",
    "Jordan",
    "Kazakhstan",
    "Kenya",
    "Kiribati",
    "Kosovo",
    "Kuwait",
    "Kyrgyzstan",
    "Laos",
    "Latvia",
    "Lebanon",
    "Lesotho",
    "Liberia",
    "Libya",
    "Liechtenstein",
    "Lithuania",
    "Luxembourg",
    "Madagascar",
    "Malawi",
    "Malaysia",
    "Maldives",
    "Mali",
    "Malta",
    "Marshall Islands",
    "Mauritania",
    "Mauritius",
    "Mexico",
    "Micronesia",
    "Moldova",
    "Monaco",
    "Mongolia",
    "Montenegro",
    "Morocco",
    "Mozambique",
    "Myanmar",
    "Namibia",
    "Nauru",
    "Nepal",
    "Netherlands",
    "New Zealand",
    "Nicaragua",
    "Niger",
    "Nigeria",
    "North Korea",
    "North Macedonia",
    "Norway",
    "Oman",
    "Pakistan",
    "Palau",
    "Palestine",
    "Panama",
    "Papua New Guinea",
    "Paraguay",
    "Peru",
    "Philippines",
    "Poland",
    "Portugal",
    "Qatar",
    "Romania",
    "Russia",
    "Rwanda",
    "Saint Kitts and Nevis",
    "Saint Lucia",
    "Saint Vincent and the Grenadines",
    "Samoa",
    "San Marino",
    "Sao Tome and Principe",
    "Saudi Arabia",
    "Senegal",
    "Serbia",
    "Seychelles",
    "Sierra Leone",
    "Singapore",
    "Slovakia",
    "Slovenia",
    "Solomon Islands",
    "Somalia",
    "South Africa",
    "South Korea",
    "South Sudan",
    "Spain",
    "Sri Lanka",
    "Sudan",
    "Suriname",
    "Sweden",
    "Switzerland",
    "Syria",
    "Taiwan",
    "Tajikistan",
    "Tanzania",
    "Thailand",
    "Timor-Leste",
    "Togo",
    "Tonga",
    "Trinidad and Tobago",
    "Tunisia",
    "Turkey",
    "Turkmenistan",
    "Tuvalu",
    "Uganda",
    "Ukraine",
    "United Arab Emirates",
    "United Kingdom",
    "United States",
    "Uruguay",
    "Uzbekistan",
    "Vanuatu",
    "Vatican City",
    "Venezuela",
    "Vietnam",
    "Yemen",
    "Zambia",
    "Zimbabwe"
};
stock Profile_FormatDate(timestamp, output[], size)
{
    if(timestamp <= 0)
    {
        format(output, size, "N/A");
        return 1;
    }
    new year, month, day, hour, minute, second;
    TimestampToDate(timestamp, year, month, day, hour, minute, second, 7);
    format(output, size, "%02d/%02d/%04d", day, month, year);
    return 1;
}

stock Profile_GetAddress(playerid, output[], size)
{
    new houseid = pData[playerid][pInHouse];
    if(houseid >= 0 && houseid < MAX_HOUSES && Iter_Contains(Houses, houseid) && hData[houseid][hAddress][0] != EOS)
        format(output, size, "%s", hData[houseid][hAddress]);
    else
        format(output, size, "Arch Shelter");
    return 1;
}

stock Profile_EnsureCardNumber(playerid)
{
    if(pData[playerid][pArchIdNo][0] == EOS && pData[playerid][pID] > 0)
    {
        new serial = (pData[playerid][pID] % 90000) + 10000;
        format(pData[playerid][pArchIdNo], 8, "%05d", serial);
        new query[192];
        mysql_format(g_SQL, query, sizeof(query), "UPDATE players SET arch_id_no='%e' WHERE reg_id=%d LIMIT 1", pData[playerid][pArchIdNo], pData[playerid][pID]);
        mysql_tquery(g_SQL, query);
    }
    if(pData[playerid][pIDCardIssuedAt] <= 0 && pData[playerid][pIDCard] > 0)
    {
        pData[playerid][pIDCardIssuedAt] = gettime();
        new query[160];
        mysql_format(g_SQL, query, sizeof(query), "UPDATE players SET idcard_issued_at=%d WHERE reg_id=%d LIMIT 1", pData[playerid][pIDCardIssuedAt], pData[playerid][pID]);
        mysql_tquery(g_SQL, query);
    }
    return 1;
}

stock Profile_ShowCard(playerid, targetid, cardtype)
{
    if(!IsPlayerConnected(playerid) || !IsPlayerConnected(targetid)) return 0;
    if(playerid != targetid && !NearPlayer(playerid,targetid,4.0))
    {
        Error(playerid, "Pemain tujuan harus berada di dekat kamu.");
        return 0;
    }
    new body[1024], title[48], gender[16], address[128], issue[24], expiry[24];
    format(gender, sizeof(gender), "%s", pData[playerid][pGender] == 2 ? ("Female") : ("Male"));
    if(cardtype == 1)
    {
        if(pData[playerid][pIDCard] == 0 || (pData[playerid][pIDCardTime] > 0 && pData[playerid][pIDCardTime] <= gettime()))
        {
            Error(playerid, "Arch ID Card tidak aktif atau sudah kedaluwarsa.");
            return 0;
        }
        Profile_EnsureCardNumber(playerid);
        Profile_GetAddress(playerid, address, sizeof(address));
        Profile_FormatDate(pData[playerid][pIDCardIssuedAt], issue, sizeof(issue));
        Profile_FormatDate(pData[playerid][pIDCardTime], expiry, sizeof(expiry));
        if(pData[playerid][pIDCardTime] == 0) format(expiry, sizeof(expiry), "No Expiration");
        format(title, sizeof(title), "Archantum | Arch ID Card");
        format(body, sizeof(body),
            "ARCH ID CARD\nFull Name: %s\nDate of Birth: %s\nAddress: %s\nGender: %s\nHeight: %d cm | Weight: %d kg\nRegistration: arch-%s\nIssue: %s\nExpiry: %s",
            pData[playerid][pName], pData[playerid][pAge], address, gender,
            pData[playerid][pHeight], pData[playerid][pWeight], pData[playerid][pArchIdNo], issue, expiry);
    }
    else
    {
        if(pData[playerid][pBankRek] < 100000 || pData[playerid][pBankRek] > 999999 ||
            pData[playerid][pBankCardExpiry] <= gettime())
        {
            Error(playerid, "Arch Bank Card tidak aktif atau sudah kedaluwarsa.");
            return 0;
        }
        Profile_FormatDate(pData[playerid][pBankCardExpiry] - (30 * 86400), issue, sizeof(issue));
        Profile_FormatDate(pData[playerid][pBankCardExpiry], expiry, sizeof(expiry));
        format(title, sizeof(title), "Archantum | Arch Bank Card");
        format(body, sizeof(body),
            "ARCH BANK CARD\n\nAccount Number: arch%06d\nFull Name: %s\nExpiration Date: %s",
            pData[playerid][pBankRek], pData[playerid][pName], expiry);
    }
    ShowPlayerDialog(targetid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, title, body, "Close", "");
    return 1;
}

stock Profile_BeginCreate(playerid, const charname[])
{
    if(!IsValidRoleplayName(charname) || strlen(charname) > MAX_PLAYER_NAME)
        return Error(playerid, "Nama harus mengikuti format Full_Name.");
    format(ProfileCreateName[playerid], MAX_PLAYER_NAME, "%s", charname);
    pData[playerid][pAge][0] = EOS;
    pData[playerid][pOrigin][0] = EOS;
    pData[playerid][pEthnic][0] = EOS;
    pData[playerid][pHeight] = 0;
    pData[playerid][pWeight] = 0;
    pData[playerid][pGender] = 0;
    ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_DOB, DIALOG_STYLE_INPUT,
        "Create Character | Date of Birth", "Masukkan tanggal lahir dengan format DD/MM/YYYY:", "Next", "Cancel");
    return 1;
}

#define PROFILE_COUNTRY_PAGE 14

stock Profile_CountryRender(playerid)
{
    new list[1024], line[80], start=ProfileCountryPage[playerid]*PROFILE_COUNTRY_PAGE;
    new finish=start+PROFILE_COUNTRY_PAGE;
    if(finish>ProfileCountryCount[playerid]) finish=ProfileCountryCount[playerid];
    ProfileCountryShown[playerid]=finish-start;
    format(list,sizeof(list),"Country\tAction\n");
    for(new i=start;i<finish;i++)
    {
        new idx=ProfileCountryResults[playerid][i];
        format(line,sizeof(line),"%s\tSelect\n",ProfileCountryNames[idx]);
        strcat(list,line,sizeof(list));
    }
    strcat(list,"SEARCH\tFind country\n",sizeof(list));
    strcat(list,"PREVIOUS\tPrevious page\n",sizeof(list));
    strcat(list,"NEXT\tNext page\n",sizeof(list));
    return ShowPlayerDialog(playerid,DIALOG_PROFILE_CREATE_ORIGIN,DIALOG_STYLE_TABLIST_HEADERS,
        "Create Character | Origin",list,"Select","Back");
}

stock Profile_CountryFilter(playerid,const needle[])
{
    ProfileCountryCount[playerid]=0;
    for(new i;i<sizeof(ProfileCountryNames);i++)
    {
        if(isnull(needle)||strfind(ProfileCountryNames[i],needle,true)>=0)
            ProfileCountryResults[playerid][ProfileCountryCount[playerid]++]=i;
    }
    ProfileCountryPage[playerid]=0;
    if(!ProfileCountryCount[playerid])
        Info(playerid,"Negara tidak ditemukan. Coba kata kunci lain.");
    return Profile_CountryRender(playerid);
}

stock Profile_CountryOpen(playerid)
{
    return Profile_CountryFilter(playerid,"");
}

stock Profile_EditPlayerOpen(playerid, targetid)
{
    if(!IsPlayerConnected(targetid) || !pData[targetid][IsLoggedIn])
        return Error(playerid, "Target harus online dan sudah login.");
    SetPVarInt(playerid, "ProfileEditTarget", targetid);
    ShowPlayerDialog(playerid, DIALOG_PROFILE_EDIT_MENU, DIALOG_STYLE_LIST,
        "Edit Player Profile", "Full Name\nDate of Birth\nOrigin\nWeight\nHeight\nEthnic Race\nGender", "Select", "Close");
    return 1;
}

CMD:mycard(playerid, params[])
{
    #pragma unused params
    if(!pData[playerid][IsLoggedIn]) return Error(playerid, "Kamu harus login terlebih dahulu.");
    ShowPlayerDialog(playerid, DIALOG_PROFILE_CARD_MENU, DIALOG_STYLE_LIST,
        "Archantum Cards", "Arch ID Card\nArch Bank Card", "Select", "Close");
    return 1;
}

CMD:editplayer(playerid, params[])
{
    new targetid;
    if(pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if(sscanf(params, "u", targetid)) return Usage(playerid, "/editplayer [playerid/name]");
    return Profile_EditPlayerOpen(playerid, targetid);
}

Profile_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_PROFILE_CREATE_DOB)
    {
        if(!response) return MySQL_LoadUcpCharacter(playerid);
        new d, m, y, year, month, day;
        getdate(year, month, day);
        static const monthDays[] = {31,29,31,30,31,30,31,31,30,31,30,31};
        if(sscanf(inputtext, "p</>ddd", d, m, y) || m < 1 || m > 12 || d < 1 ||
            d > monthDays[m - 1] || y < 1900 || y > year)
        {
            ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_DOB, DIALOG_STYLE_INPUT,
                "Create Character | Date of Birth", "Tanggal tidak valid. Gunakan format DD/MM/YYYY:", "Next", "Cancel");
            return 1;
        }
        format(pData[playerid][pAge], 50, "%02d/%02d/%04d", d, m, y);
        Profile_CountryOpen(playerid);
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_CREATE_ORIGIN)
    {
        if(!response) return ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_DOB, DIALOG_STYLE_INPUT,
            "Create Character | Date of Birth", "Masukkan tanggal lahir dengan format DD/MM/YYYY:", "Next", "Cancel");
        new shown=ProfileCountryShown[playerid],start=ProfileCountryPage[playerid]*PROFILE_COUNTRY_PAGE;
        if(listitem>=0&&listitem<shown)
        {
            new countryIndex=ProfileCountryResults[playerid][start+listitem];
            format(pData[playerid][pOrigin],48,"%s",ProfileCountryNames[countryIndex]);
            ShowPlayerDialog(playerid,DIALOG_PROFILE_CREATE_WEIGHT,DIALOG_STYLE_INPUT,
                "Create Character | Weight","Masukkan berat karakter dalam kg (20-300):","Next","Back");
            return 1;
        }
        if(listitem==shown)
            return ShowPlayerDialog(playerid,DIALOG_PROFILE_COUNTRY_SEARCH,DIALOG_STYLE_INPUT,
                "Search Country","Masukkan nama atau sebagian nama negara:","Search","Back");
        if(listitem==shown+1)
        {
            if(ProfileCountryPage[playerid]>0) ProfileCountryPage[playerid]--;
            return Profile_CountryRender(playerid);
        }
        if(listitem==shown+2)
        {
            new pages=(ProfileCountryCount[playerid]+PROFILE_COUNTRY_PAGE-1)/PROFILE_COUNTRY_PAGE;
            if(ProfileCountryPage[playerid]+1<pages) ProfileCountryPage[playerid]++;
            return Profile_CountryRender(playerid);
        }
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_COUNTRY_SEARCH)
    {
        if(!response) return Profile_CountryRender(playerid);
        return Profile_CountryFilter(playerid,inputtext);
    }
    if(dialogid == DIALOG_PROFILE_CREATE_WEIGHT)
    {
        if(!response) return ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_ORIGIN, DIALOG_STYLE_INPUT,
            "Create Character | Origin", "Search / masukkan nama negara asal karakter:", "Next", "Back");
        new value = strval(inputtext);
        if(value < 20 || value > 300)
        {
            ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_WEIGHT, DIALOG_STYLE_INPUT,
                "Create Character | Weight", "Nilai tidak valid. Masukkan 20-300 kg:", "Next", "Back");
            return 1;
        }
        pData[playerid][pWeight] = value;
        ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_HEIGHT, DIALOG_STYLE_INPUT,
            "Create Character | Height", "Masukkan tinggi karakter dalam cm (100-250):", "Next", "Back");
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_CREATE_HEIGHT)
    {
        if(!response) return ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_WEIGHT, DIALOG_STYLE_INPUT,
            "Create Character | Weight", "Masukkan berat karakter dalam kg (20-300):", "Next", "Back");
        new value = strval(inputtext);
        if(value < 100 || value > 250)
        {
            ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_HEIGHT, DIALOG_STYLE_INPUT,
                "Create Character | Height", "Nilai tidak valid. Masukkan 100-250 cm:", "Next", "Back");
            return 1;
        }
        pData[playerid][pHeight] = value;
        ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_ETHNIC, DIALOG_STYLE_LIST,
            "Create Character | Ethnic Race", "White\nBlack\nNative American\nAsian", "Select", "Back");
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_CREATE_ETHNIC)
    {
        if(!response) return ShowPlayerDialog(playerid, DIALOG_PROFILE_CREATE_HEIGHT, DIALOG_STYLE_INPUT,
            "Create Character | Height", "Masukkan tinggi karakter dalam cm (100-250):", "Next", "Back");
        switch(listitem)
        {
            case 0: format(pData[playerid][pEthnic], 24, "White");
            case 1: format(pData[playerid][pEthnic], 24, "Black");
            case 2: format(pData[playerid][pEthnic], 24, "Native American");
            case 3: format(pData[playerid][pEthnic], 24, "Asian");
            default: return 1;
        }
        ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST,
            "Gender", "1. Male/Laki-Laki\n2. Female/Perempuan", "Pilih", "Batal");
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_CARD_MENU)
    {
        if(!response) return 1;
        SetPVarInt(playerid, "ProfileCardType", listitem + 1);
        ShowPlayerDialog(playerid, DIALOG_PROFILE_CARD_ACTION, DIALOG_STYLE_LIST,
            listitem == 0 ? ("Arch ID Card") : ("Arch Bank Card"),
            "Show\nShow To", "Select", "Back");
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_CARD_ACTION)
    {
        if(!response) return callcmd::mycard(playerid, "");
        new type = GetPVarInt(playerid, "ProfileCardType");
        if(listitem == 0) return Profile_ShowCard(playerid, playerid, type);
        ShowPlayerDialog(playerid, DIALOG_PROFILE_CARD_TARGET, DIALOG_STYLE_INPUT,
            "Show Card To", "Masukkan Player ID tujuan:", "Show", "Cancel");
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_CARD_TARGET)
    {
        if(!response) return 1;
        new targetid = strval(inputtext), type = GetPVarInt(playerid, "ProfileCardType");
        if(targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid))
            return Error(playerid, "Player tujuan tidak ditemukan.");
        if(!Profile_ShowCard(playerid, targetid, type)) return 1;
        Info(playerid, "Kamu memperlihatkan kartu kepada %s.", pData[targetid][pName]);
        Info(targetid, "%s memperlihatkan kartu identitas/rekening kepadamu.", pData[playerid][pName]);
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_EDIT_MENU)
    {
        if(!response) return 1;
        new targetid = GetPVarInt(playerid, "ProfileEditTarget");
        if(!IsPlayerConnected(targetid)) return Error(playerid, "Target sudah disconnect.");
        SetPVarInt(playerid, "ProfileEditField", listitem);
        if(listitem == 6)
        {
            ShowPlayerDialog(playerid, DIALOG_PROFILE_EDIT_GENDER, DIALOG_STYLE_LIST,
                "Edit Gender", "Male\nFemale", "Set", "Back");
            return 1;
        }
        if(listitem == 5)
        {
            ShowPlayerDialog(playerid, DIALOG_PROFILE_EDIT_ETHNIC, DIALOG_STYLE_LIST,
                "Edit Ethnic Race", "White\nBlack\nNative American\nAsian", "Set", "Back");
            return 1;
        }
        new prompt[192];
        switch(listitem)
        {
            case 0: format(prompt, sizeof(prompt), "Nama sekarang: %s\nMasukkan Full Name baru:", pData[targetid][pName]);
            case 1: format(prompt, sizeof(prompt), "Tanggal lahir sekarang: %s\nFormat DD/MM/YYYY:", pData[targetid][pAge]);
            case 2: format(prompt, sizeof(prompt), "Origin sekarang: %s\nMasukkan negara asal:", pData[targetid][pOrigin]);
            case 3: format(prompt, sizeof(prompt), "Weight sekarang: %d kg\nMasukkan 20-300:", pData[targetid][pWeight]);
            case 4: format(prompt, sizeof(prompt), "Height sekarang: %d cm\nMasukkan 100-250:", pData[targetid][pHeight]);
        }
        ShowPlayerDialog(playerid, DIALOG_PROFILE_EDIT_INPUT, DIALOG_STYLE_INPUT,
            "Edit Player Profile", prompt, "Save", "Back");
        return 1;
    }
    if(dialogid == DIALOG_PROFILE_EDIT_INPUT)
    {
        if(!response) return Profile_EditPlayerOpen(playerid, GetPVarInt(playerid, "ProfileEditTarget"));
        new targetid = GetPVarInt(playerid, "ProfileEditTarget");
        if(!IsPlayerConnected(targetid)) return Error(playerid, "Target sudah disconnect.");
        new field = GetPVarInt(playerid, "ProfileEditField"), value = strval(inputtext);
        switch(field)
        {
            case 0:
            {
                if(!IsValidRoleplayName(inputtext) || strlen(inputtext) > MAX_PLAYER_NAME)
                    return Error(playerid, "Full Name tidak valid. Gunakan format First_Last.");
                new args[64];
                format(args, sizeof(args), "%d %s", targetid, inputtext);
                callcmd::setname(playerid, args);
                return 1;
            }
            case 1:
            {
                new d,m,y,year,month,day;
                getdate(year,month,day);
                static const monthDays[] = {31,29,31,30,31,30,31,31,30,31,30,31};
                if(sscanf(inputtext, "p</>ddd", d,m,y) || m<1 || m>12 || d<1 || d>monthDays[m-1] || y<1900 || y>year)
                    return Error(playerid, "Tanggal lahir tidak valid. Format DD/MM/YYYY.");
                format(pData[targetid][pAge], 50, "%02d/%02d/%04d", d,m,y);
            }
            case 2:
            {
                if(isnull(inputtext) || strlen(inputtext) > 47) return Error(playerid, "Origin wajib diisi, maksimal 47 karakter.");
                format(pData[targetid][pOrigin], 48, "%s", inputtext);
            }
            case 3:
            {
                if(value < 20 || value > 300) return Error(playerid, "Weight harus 20 sampai 300 kg.");
                pData[targetid][pWeight] = value;
            }
            case 4:
            {
                if(value < 100 || value > 250) return Error(playerid, "Height harus 100 sampai 250 cm.");
                pData[targetid][pHeight] = value;
            }
        }
        UpdatePlayerData(targetid);
        Info(playerid, "Data karakter %s berhasil diperbarui.", pData[targetid][pName]);
        Info(targetid, "Admin memperbarui data profil karakter kamu.");
        return Profile_EditPlayerOpen(playerid, targetid);
    }
    if(dialogid == DIALOG_PROFILE_EDIT_GENDER)
    {
        if(!response) return Profile_EditPlayerOpen(playerid, GetPVarInt(playerid, "ProfileEditTarget"));
        new targetid = GetPVarInt(playerid, "ProfileEditTarget");
        if(!IsPlayerConnected(targetid)) return Error(playerid, "Target sudah disconnect.");
        pData[targetid][pGender] = listitem + 1;
        UpdatePlayerData(targetid);
        Info(playerid, "Gender %s berhasil diperbarui.", pData[targetid][pName]);
        return Profile_EditPlayerOpen(playerid, targetid);
    }
    if(dialogid == DIALOG_PROFILE_EDIT_ETHNIC)
    {
        if(!response) return Profile_EditPlayerOpen(playerid, GetPVarInt(playerid, "ProfileEditTarget"));
        new targetid = GetPVarInt(playerid, "ProfileEditTarget");
        if(!IsPlayerConnected(targetid)) return Error(playerid, "Target sudah disconnect.");
        switch(listitem)
        {
            case 0: format(pData[targetid][pEthnic], 24, "White");
            case 1: format(pData[targetid][pEthnic], 24, "Black");
            case 2: format(pData[targetid][pEthnic], 24, "Native American");
            case 3: format(pData[targetid][pEthnic], 24, "Asian");
        }
        UpdatePlayerData(targetid);
        Info(playerid, "Ethnic race %s berhasil diperbarui.", pData[targetid][pName]);
        return Profile_EditPlayerOpen(playerid, targetid);
    }
    return 0;
}

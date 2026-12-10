//----------[ GitHub Update Log / /updated ]----------
// Feed format: YYYY-MM-DD|Judul|Deskripsi
// Entries older than 7 calendar days are hidden using getdate(), not server uptime.

#define UPDATED_MAX_ENTRIES 12
#define UPDATED_DATE_LEN 11
#define UPDATED_TITLE_LEN 64
#define UPDATED_BODY_LEN 180

enum E_UPDATED_TD
{
    UPDATED_TD_BACKGROUND,
    UPDATED_TD_HEADER,
    UPDATED_TD_SUBHEADER,
    UPDATED_TD_DATE,
    UPDATED_TD_TITLE,
    UPDATED_TD_BODY,
    UPDATED_TD_PREVIOUS,
    UPDATED_TD_NEXT,
    UPDATED_TD_PAGE,
    UPDATED_TD_CLOSE,
    UPDATED_TD_COUNT
};

new PlayerText:gUpdatedTD[MAX_PLAYERS][UPDATED_TD_COUNT];
new bool:gUpdatedTDReady[MAX_PLAYERS];
new bool:gUpdatedVisible[MAX_PLAYERS];
new gUpdatedPage[MAX_PLAYERS];

new bool:gUpdatedRequesting;
new gUpdatedRequester = INVALID_PLAYER_ID;
new bool:gUpdatedCacheReady;
new gUpdatedLastFetch;
new gUpdatedCount;
new gUpdatedOrdinal[UPDATED_MAX_ENTRIES];
new gUpdatedDate[UPDATED_MAX_ENTRIES][UPDATED_DATE_LEN];
new gUpdatedTitle[UPDATED_MAX_ENTRIES][UPDATED_TITLE_LEN];
new gUpdatedBody[UPDATED_MAX_ENTRIES][UPDATED_BODY_LEN];

stock Updated_IsLeapYear(year)
{
    return ((year % 400 == 0) || (year % 4 == 0 && year % 100 != 0));
}

stock Updated_DateOrdinal(year, month, day)
{
    static monthDays[12] = {31,28,31,30,31,30,31,31,30,31,30,31};
    if (year < 1970 || month < 1 || month > 12 || day < 1)
        return -1;

    new maxDay = monthDays[month - 1];
    if (month == 2 && Updated_IsLeapYear(year))
        maxDay++;
    if (day > maxDay)
        return -1;

    new previousYear = year - 1;
    new total = previousYear * 365 + previousYear / 4 - previousYear / 100 + previousYear / 400;
    for (new m = 1; m < month; m++)
    {
        total += monthDays[m - 1];
        if (m == 2 && Updated_IsLeapYear(year))
            total++;
    }
    return total + day;
}

stock Updated_ParseDate(const date[], &year, &month, &day)
{
    if (strlen(date) != 10 || date[4] != '-' || date[7] != '-')
        return -1;

    new part[5];
    strmid(part, date, 0, 4, sizeof(part));
    year = strval(part);
    strmid(part, date, 5, 7, sizeof(part));
    month = strval(part);
    strmid(part, date, 8, 10, sizeof(part));
    day = strval(part);
    return Updated_DateOrdinal(year, month, day);
}

stock Updated_AddLine(const line[])
{
    if (gUpdatedCount >= UPDATED_MAX_ENTRIES)
        return 0;

    new first = -1, second = -1, len = strlen(line);
    for (new i = 0; i < len; i++)
    {
        if (line[i] == '|')
        {
            if (first == -1) first = i;
            else { second = i; break; }
        }
    }
    if (first != 10 || second <= first + 1 || second >= len - 1)
        return 0;

    new date[UPDATED_DATE_LEN], title[UPDATED_TITLE_LEN], body[UPDATED_BODY_LEN];
    strmid(date, line, 0, first, sizeof(date));
    strmid(title, line, first + 1, second, sizeof(title));
    strmid(body, line, second + 1, len, sizeof(body));

    new year, month, day;
    new ordinal = Updated_ParseDate(date, year, month, day);
    if (ordinal < 0)
        return 0;

    new currentYear, currentMonth, currentDay;
    getdate(currentYear, currentMonth, currentDay);
    new currentOrdinal = Updated_DateOrdinal(currentYear, currentMonth, currentDay);
    new age = currentOrdinal - ordinal;
    if (age < 0 || age > 7)
        return 0;

    new index = gUpdatedCount++;
    gUpdatedOrdinal[index] = ordinal;
    format(gUpdatedDate[index], UPDATED_DATE_LEN, "%s", date);
    format(gUpdatedTitle[index], UPDATED_TITLE_LEN, "%s", title);
    format(gUpdatedBody[index], UPDATED_BODY_LEN, "%s", body);
    return 1;
}

stock Updated_SortOldestFirst()
{
    for (new i = 1; i < gUpdatedCount; i++)
    {
        new j = i;
        while (j > 0 && gUpdatedOrdinal[j] < gUpdatedOrdinal[j - 1])
        {
            new tempOrdinal = gUpdatedOrdinal[j];
            gUpdatedOrdinal[j] = gUpdatedOrdinal[j - 1];
            gUpdatedOrdinal[j - 1] = tempOrdinal;

            new tempDate[UPDATED_DATE_LEN], tempTitle[UPDATED_TITLE_LEN], tempBody[UPDATED_BODY_LEN];
            format(tempDate, sizeof(tempDate), "%s", gUpdatedDate[j]);
            format(tempTitle, sizeof(tempTitle), "%s", gUpdatedTitle[j]);
            format(tempBody, sizeof(tempBody), "%s", gUpdatedBody[j]);

            format(gUpdatedDate[j], UPDATED_DATE_LEN, "%s", gUpdatedDate[j - 1]);
            format(gUpdatedTitle[j], UPDATED_TITLE_LEN, "%s", gUpdatedTitle[j - 1]);
            format(gUpdatedBody[j], UPDATED_BODY_LEN, "%s", gUpdatedBody[j - 1]);

            format(gUpdatedDate[j - 1], UPDATED_DATE_LEN, "%s", tempDate);
            format(gUpdatedTitle[j - 1], UPDATED_TITLE_LEN, "%s", tempTitle);
            format(gUpdatedBody[j - 1], UPDATED_BODY_LEN, "%s", tempBody);
            j--;
        }
    }
    return 1;
}

stock Updated_CreateTextDraws(playerid)
{
    if (gUpdatedTDReady[playerid])
        return 1;

    gUpdatedTD[playerid][UPDATED_TD_BACKGROUND] = CreatePlayerTextDraw(playerid, 160.0, 105.0, "_");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_BACKGROUND], 1);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_BACKGROUND], 0.0, 19.0);
    PlayerTextDrawTextSize(playerid, gUpdatedTD[playerid][UPDATED_TD_BACKGROUND], 480.0, 0.0);
    PlayerTextDrawUseBox(playerid, gUpdatedTD[playerid][UPDATED_TD_BACKGROUND], 1);
    PlayerTextDrawBoxColor(playerid, gUpdatedTD[playerid][UPDATED_TD_BACKGROUND], 0x101522EE);
    PlayerTextDrawSetOutline(playerid, gUpdatedTD[playerid][UPDATED_TD_BACKGROUND], 0);

    gUpdatedTD[playerid][UPDATED_TD_HEADER] = CreatePlayerTextDraw(playerid, 180.0, 112.0, "ARCHANTUM ~w~| ~p~SERVER UPDATE");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_HEADER], 2);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_HEADER], 0.25, 1.25);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_HEADER], 0xB58CFFFF);
    PlayerTextDrawSetOutline(playerid, gUpdatedTD[playerid][UPDATED_TD_HEADER], 1);

    gUpdatedTD[playerid][UPDATED_TD_SUBHEADER] = CreatePlayerTextDraw(playerid, 180.0, 134.0, "CATATAN PEMBARUAN SERVER");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_SUBHEADER], 1);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_SUBHEADER], 0.18, 0.9);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_SUBHEADER], 0xC8D0E0FF);

    gUpdatedTD[playerid][UPDATED_TD_DATE] = CreatePlayerTextDraw(playerid, 180.0, 165.0, "Tanggal: --");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_DATE], 1);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_DATE], 0.19, 1.0);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_DATE], 0x9BA8C4FF);

    gUpdatedTD[playerid][UPDATED_TD_TITLE] = CreatePlayerTextDraw(playerid, 180.0, 187.0, "Belum ada pembaruan");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_TITLE], 2);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_TITLE], 0.24, 1.2);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_TITLE], 0xFFFFFFFF);

    gUpdatedTD[playerid][UPDATED_TD_BODY] = CreatePlayerTextDraw(playerid, 180.0, 215.0, "Daftar pembaruan akan muncul di sini.");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_BODY], 1);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_BODY], 0.20, 1.1);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_BODY], 0xD7DCE8FF);
    PlayerTextDrawTextSize(playerid, gUpdatedTD[playerid][UPDATED_TD_BODY], 455.0, 0.0);

    gUpdatedTD[playerid][UPDATED_TD_PREVIOUS] = CreatePlayerTextDraw(playerid, 180.0, 340.0, "<  LEBIH LAMA");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_PREVIOUS], 2);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_PREVIOUS], 0.18, 1.0);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_PREVIOUS], 0xB58CFFFF);
    PlayerTextDrawSetSelectable(playerid, gUpdatedTD[playerid][UPDATED_TD_PREVIOUS], 1);

    gUpdatedTD[playerid][UPDATED_TD_NEXT] = CreatePlayerTextDraw(playerid, 360.0, 340.0, "LEBIH BARU  >");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_NEXT], 2);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_NEXT], 0.18, 1.0);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_NEXT], 0xB58CFFFF);
    PlayerTextDrawSetSelectable(playerid, gUpdatedTD[playerid][UPDATED_TD_NEXT], 1);

    gUpdatedTD[playerid][UPDATED_TD_PAGE] = CreatePlayerTextDraw(playerid, 260.0, 340.0, "0 / 0");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_PAGE], 1);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_PAGE], 0.17, 0.9);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_PAGE], 0xFFFFFFFF);

    gUpdatedTD[playerid][UPDATED_TD_CLOSE] = CreatePlayerTextDraw(playerid, 450.0, 112.0, "X");
    PlayerTextDrawFont(playerid, gUpdatedTD[playerid][UPDATED_TD_CLOSE], 2);
    PlayerTextDrawLetterSize(playerid, gUpdatedTD[playerid][UPDATED_TD_CLOSE], 0.22, 1.0);
    PlayerTextDrawColor(playerid, gUpdatedTD[playerid][UPDATED_TD_CLOSE], 0xFF7777FF);
    PlayerTextDrawSetSelectable(playerid, gUpdatedTD[playerid][UPDATED_TD_CLOSE], 1);

    gUpdatedTDReady[playerid] = true;
    return 1;
}

stock Updated_Render(playerid)
{
    new text[256], pageText[24];
    if (gUpdatedCount > 0)
    {
        new index = gUpdatedPage[playerid];
        format(text, sizeof(text), "Tanggal: %s", gUpdatedDate[index]);
        PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_DATE], text);
        PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_TITLE], gUpdatedTitle[index]);
        PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_BODY], gUpdatedBody[index]);
        format(pageText, sizeof(pageText), "%d / %d", index + 1, gUpdatedCount);
    }
    else
    {
        PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_DATE], "Tanggal: -");
        PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_TITLE], "Belum ada pembaruan aktif");
        PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_BODY], "Tidak ada catatan dalam rentang 7 hari terakhir.");
        format(pageText, sizeof(pageText), "0 / 0");
    }
    PlayerTextDrawSetString(playerid, gUpdatedTD[playerid][UPDATED_TD_PAGE], pageText);
    return 1;
}

stock Updated_Show(playerid)
{
    Updated_CreateTextDraws(playerid);
    gUpdatedPage[playerid] = 0;
    gUpdatedVisible[playerid] = true;

    for (new i = 0; i < UPDATED_TD_COUNT; i++)
        PlayerTextDrawShow(playerid, gUpdatedTD[playerid][i]);

    Updated_Render(playerid);
    SelectTextDraw(playerid, 0xB58CFFFF);
    return 1;
}

stock Updated_Hide(playerid)
{
    if (!gUpdatedTDReady[playerid])
        return 1;

    for (new i = 0; i < UPDATED_TD_COUNT; i++)
        PlayerTextDrawHide(playerid, gUpdatedTD[playerid][i]);

    gUpdatedVisible[playerid] = false;
    CancelSelectTextDraw(playerid);
    return 1;
}

stock Updated_Destroy(playerid)
{
    if (!gUpdatedTDReady[playerid])
        return 1;

    for (new i = 0; i < UPDATED_TD_COUNT; i++)
        PlayerTextDrawDestroy(playerid, gUpdatedTD[playerid][i]);

    gUpdatedTDReady[playerid] = false;
    gUpdatedVisible[playerid] = false;
    return 1;
}

stock Updated_HandleClick(playerid, PlayerText:clickedid)
{
    if (!gUpdatedVisible[playerid])
        return 0;

    if (clickedid == gUpdatedTD[playerid][UPDATED_TD_CLOSE])
    {
        Updated_Hide(playerid);
        return 1;
    }
    if (clickedid == gUpdatedTD[playerid][UPDATED_TD_PREVIOUS])
    {
        if (gUpdatedPage[playerid] > 0)
            gUpdatedPage[playerid]--;
        Updated_Render(playerid);
        return 1;
    }
    if (clickedid == gUpdatedTD[playerid][UPDATED_TD_NEXT])
    {
        if (gUpdatedPage[playerid] + 1 < gUpdatedCount)
            gUpdatedPage[playerid]++;
        Updated_Render(playerid);
        return 1;
    }
    return 0;
}

public Updated_OnHTTPResponse(index, response_code, data[])
{
    gUpdatedRequesting = false;
    gUpdatedLastFetch = gettime();

    new responseBytes = strlen(data);
    new responsePreview[161];
    strmid(responsePreview, data, 0, 160, sizeof(responsePreview));
    printf("[UPDATED][HTTP] index=%d response_code=%d bytes=%d", index, response_code, responseBytes);
    printf("[UPDATED][HTTP] body_preview=%s", responsePreview);

    if (response_code != 200)
    {
        if (gUpdatedRequester != INVALID_PLAYER_ID && IsPlayerConnected(gUpdatedRequester))
        {
            new errorMessage[96];
            format(errorMessage, sizeof(errorMessage), "GitHub HTTP gagal. Kode respons: %d. Periksa server log.", response_code);
            Error(gUpdatedRequester, errorMessage);
        }
        gUpdatedRequester = INVALID_PLAYER_ID;
        return 1;
    }

    gUpdatedCount = 0;
    new line[256], lineLength;
    for (new i = 0; data[i] != EOS; i++)
    {
        if (data[i] == '\n' || lineLength >= sizeof(line) - 1)
        {
            line[lineLength] = EOS;
            if (lineLength > 0 && line[0] != '#')
                Updated_AddLine(line);
            lineLength = 0;
            line[0] = EOS;
        }
        else if (data[i] != '\r')
        {
            line[lineLength++] = data[i];
        }
    }
    if (lineLength > 0)
    {
        line[lineLength] = EOS;
        if (line[0] != '#')
            Updated_AddLine(line);
    }

    Updated_SortOldestFirst();
    gUpdatedCacheReady = true;
    printf("[UPDATED][PARSE] entries=%d cache_ready=%d", gUpdatedCount, _:gUpdatedCacheReady);

    if (gUpdatedRequester != INVALID_PLAYER_ID && IsPlayerConnected(gUpdatedRequester))
        Updated_Show(gUpdatedRequester);
    gUpdatedRequester = INVALID_PLAYER_ID;
    return 1;
}

CMD:updated(playerid, params[])
{
    if (gUpdatedRequesting)
        return Error(playerid, "Update sedang diambil dari GitHub. Coba lagi beberapa saat.");

    if (gUpdatedCacheReady && gettime() - gUpdatedLastFetch < 300)
        return Updated_Show(playerid);

    gUpdatedRequesting = true;
    gUpdatedRequester = playerid;
    Info(playerid, "Mengambil catatan pembaruan dari GitHub...");
    HTTP(0, HTTP_GET, "https://raw.githubusercontent.com/pectoree/archantum/codex/source-audit-upload/gamemodes/database/updates.txt", "", "Updated_OnHTTPResponse");
    return 1;
}

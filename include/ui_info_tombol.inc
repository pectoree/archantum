/*

	INFO TOMBOL

*/

#include <YSI/y_hooks>

new PlayerText:INFO_TOMBOLTD[MAX_PLAYERS][5];

ShowInfoTombol(playerid)
{
	INFO_TOMBOLTD[playerid][0] = CreatePlayerTextDraw(playerid, 1.000000, 187.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, INFO_TOMBOLTD[playerid][0], 4);
	PlayerTextDrawLetterSize(playerid, INFO_TOMBOLTD[playerid][0], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, INFO_TOMBOLTD[playerid][0], 102.500000, 18.000000);
	PlayerTextDrawSetOutline(playerid, INFO_TOMBOLTD[playerid][0], 1);
	PlayerTextDrawSetShadow(playerid, INFO_TOMBOLTD[playerid][0], 0);
	PlayerTextDrawAlignment(playerid, INFO_TOMBOLTD[playerid][0], 1);
	PlayerTextDrawColor(playerid, INFO_TOMBOLTD[playerid][0], 123);
	PlayerTextDrawBackgroundColor(playerid, INFO_TOMBOLTD[playerid][0], 19);
	PlayerTextDrawBoxColor(playerid, INFO_TOMBOLTD[playerid][0], 50);
	PlayerTextDrawUseBox(playerid, INFO_TOMBOLTD[playerid][0], 1);
	PlayerTextDrawSetProportional(playerid, INFO_TOMBOLTD[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, INFO_TOMBOLTD[playerid][0], 0);

	INFO_TOMBOLTD[playerid][1] = CreatePlayerTextDraw(playerid, 12.000000, 188.000000, "Tekan");
	PlayerTextDrawFont(playerid, INFO_TOMBOLTD[playerid][1], 1);
	PlayerTextDrawLetterSize(playerid, INFO_TOMBOLTD[playerid][1], 0.208333, 1.450000);
	PlayerTextDrawTextSize(playerid, INFO_TOMBOLTD[playerid][1], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, INFO_TOMBOLTD[playerid][1], 0);
	PlayerTextDrawSetShadow(playerid, INFO_TOMBOLTD[playerid][1], 0);
	PlayerTextDrawAlignment(playerid, INFO_TOMBOLTD[playerid][1], 2);
	PlayerTextDrawColor(playerid, INFO_TOMBOLTD[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, INFO_TOMBOLTD[playerid][1], 255);
	PlayerTextDrawBoxColor(playerid, INFO_TOMBOLTD[playerid][1], 50);
	PlayerTextDrawUseBox(playerid, INFO_TOMBOLTD[playerid][1], 0);
	PlayerTextDrawSetProportional(playerid, INFO_TOMBOLTD[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, INFO_TOMBOLTD[playerid][1], 0);

	INFO_TOMBOLTD[playerid][2] = CreatePlayerTextDraw(playerid, 24.000000, 189.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, INFO_TOMBOLTD[playerid][2], 4);
	PlayerTextDrawLetterSize(playerid, INFO_TOMBOLTD[playerid][2], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, INFO_TOMBOLTD[playerid][2], 14.500000, 14.500000);
	PlayerTextDrawSetOutline(playerid, INFO_TOMBOLTD[playerid][2], 1);
	PlayerTextDrawSetShadow(playerid, INFO_TOMBOLTD[playerid][2], 0);
	PlayerTextDrawAlignment(playerid, INFO_TOMBOLTD[playerid][2], 1);
	PlayerTextDrawColor(playerid, INFO_TOMBOLTD[playerid][2], -1);
	PlayerTextDrawBackgroundColor(playerid, INFO_TOMBOLTD[playerid][2], 19);
	PlayerTextDrawBoxColor(playerid, INFO_TOMBOLTD[playerid][2], 50);
	PlayerTextDrawUseBox(playerid, INFO_TOMBOLTD[playerid][2], 1);
	PlayerTextDrawSetProportional(playerid, INFO_TOMBOLTD[playerid][2], 1);
	PlayerTextDrawSetSelectable(playerid, INFO_TOMBOLTD[playerid][2], 0);

	INFO_TOMBOLTD[playerid][3] = CreatePlayerTextDraw(playerid, 30.500000, 187.000000, "Y");
	PlayerTextDrawFont(playerid, INFO_TOMBOLTD[playerid][3], 1);
	PlayerTextDrawLetterSize(playerid, INFO_TOMBOLTD[playerid][3], 0.370833, 1.900000);
	PlayerTextDrawTextSize(playerid, INFO_TOMBOLTD[playerid][3], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, INFO_TOMBOLTD[playerid][3], 0);
	PlayerTextDrawSetShadow(playerid, INFO_TOMBOLTD[playerid][3], 0);
	PlayerTextDrawAlignment(playerid, INFO_TOMBOLTD[playerid][3], 2);
	PlayerTextDrawColor(playerid, INFO_TOMBOLTD[playerid][3], 255);
	PlayerTextDrawBackgroundColor(playerid, INFO_TOMBOLTD[playerid][3], 255);
	PlayerTextDrawBoxColor(playerid, INFO_TOMBOLTD[playerid][3], 50);
	PlayerTextDrawUseBox(playerid, INFO_TOMBOLTD[playerid][3], 0);
	PlayerTextDrawSetProportional(playerid, INFO_TOMBOLTD[playerid][3], 1);
	PlayerTextDrawSetSelectable(playerid, INFO_TOMBOLTD[playerid][3], 0);

	INFO_TOMBOLTD[playerid][4] = CreatePlayerTextDraw(playerid, 41.000000, 190.000000, "Untuk Akses Ini");
	PlayerTextDrawFont(playerid, INFO_TOMBOLTD[playerid][4], 1);
	PlayerTextDrawLetterSize(playerid, INFO_TOMBOLTD[playerid][4], 0.145833, 1.400000);
	PlayerTextDrawTextSize(playerid, INFO_TOMBOLTD[playerid][4], 101.000000, 97.000000);
	PlayerTextDrawSetOutline(playerid, INFO_TOMBOLTD[playerid][4], 0);
	PlayerTextDrawSetShadow(playerid, INFO_TOMBOLTD[playerid][4], 0);
	PlayerTextDrawAlignment(playerid, INFO_TOMBOLTD[playerid][4], 1);
	PlayerTextDrawColor(playerid, INFO_TOMBOLTD[playerid][4], -1);
	PlayerTextDrawBackgroundColor(playerid, INFO_TOMBOLTD[playerid][4], 255);
	PlayerTextDrawBoxColor(playerid, INFO_TOMBOLTD[playerid][4], 50);
	PlayerTextDrawUseBox(playerid, INFO_TOMBOLTD[playerid][4], 0);
	PlayerTextDrawSetProportional(playerid, INFO_TOMBOLTD[playerid][4], 1);
	PlayerTextDrawSetSelectable(playerid, INFO_TOMBOLTD[playerid][4], 0);

	return 1;
}

HideInfoTombol(playerid)
{
	PlayerTextDrawHide(playerid, INFO_TOMBOLTD[playerid][0]);
	PlayerTextDrawHide(playerid, INFO_TOMBOLTD[playerid][1]);
	PlayerTextDrawHide(playerid, INFO_TOMBOLTD[playerid][2]);
	PlayerTextDrawHide(playerid, INFO_TOMBOLTD[playerid][3]);
	PlayerTextDrawHide(playerid, INFO_TOMBOLTD[playerid][4]);

	return 1;
}

hook OnPlayerConnect(playerid)
{
	ShowInfoTombol(playerid);

	return 1;
}

hook OnPlayerDisconnect(playerid)
{
	HideInfoTombol(playerid);

	return 1;
}

showinfotombol(playerid, text[] = "")
{
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][0]);
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][1]);
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][2]);
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][3]);
    PlayerTextDrawSetString(playerid, INFO_TOMBOLTD[playerid][3], "Y");
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][4]);

	PlayerTextDrawSetString(playerid, INFO_TOMBOLTD[playerid][4], text);

	return 1;
}

showinfotombolH(playerid, text[] = "")
{
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][0]);
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][1]);
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][2]);
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][3]);
	PlayerTextDrawSetString(playerid, INFO_TOMBOLTD[playerid][3], "H");
	PlayerTextDrawShow(playerid, INFO_TOMBOLTD[playerid][4]);

	PlayerTextDrawSetString(playerid, INFO_TOMBOLTD[playerid][4], text);

	return 1;
}
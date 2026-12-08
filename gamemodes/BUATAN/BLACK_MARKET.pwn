/*

	BLACKMARKET

*/

#include <YSI_Coding/y_hooks>

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
	if(newkeys & KEY_YES && GetPlayerState(playerid) == PLAYER_STATE_ONFOOT)
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, -93.53, 1726.77, 20.68))
        {
        	return callcmd::crafting(playerid, "");
        }
	}
	return 1;
}

CMD:crafting(playerid, params[])
{
	if(!IsPlayerInRangeOfPoint(playerid, 3.5, -93.53, 1726.77, 20.68)) return ShowNotifError(playerid, "Kamu harus diblackmarket!", 10000);
	if(pData[playerid][pLevel] < 5) return ShowNotifError(playerid, "Kamu tidak memiliki skill creategun.", 10000);
	if(pData[playerid][pFamily] == -1) return ShowNotifError(playerid, "Kamu Bukan Family", 10000);
	if(pData[playerid][pLoading] == true) return ShowNotifError(playerid, "Anda masih crafting", 10000);
	
	new Dstring[512];
	format(Dstring, sizeof(Dstring), "Weapon\tMats\tComps\n\
	{ffffff}%sAK-47(ammo 200)\t350\t85\n");
	format(Dstring, sizeof(Dstring), "{ffffff}%sDesert Eagle(ammo 34)\t300\t65\n", Dstring);
	format(Dstring, sizeof(Dstring), "{ffffff}%sMicro SMG/Uzi(ammo 200)\t250\t55\n", Dstring);
	format(Dstring, sizeof(Dstring), "{ffffff}%sMP5(ammo 200)\t200\t70\n", Dstring);
	format(Dstring, sizeof(Dstring), "{ffffff}%sSilenced 9mm(ammo 200)\t100\t45\n", Dstring);
	format(Dstring, sizeof(Dstring), "{ffffff}%sPatched Bomb\t355\t90\n", Dstring);
	format(Dstring, sizeof(Dstring), "{ffffff}%sClip Pistol\t55\t20\n", Dstring);
	format(Dstring, sizeof(Dstring), "{ffffff}%sClip Rifle\t60\t25\n", Dstring);
	ShowPlayerDialog(playerid, DIALOG_BLACKMARKET, DIALOG_STYLE_TABLIST_HEADERS, "Craffting", Dstring, "Create", "Cancel");
	return 1;
}

function crafting(playerid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pCraftingtime])) return 0;
	if(pData[playerid][pActivityTime] >= 100)
	{
		TogglePlayerControllable(playerid, 1);
		ClearAnimations(playerid);
		pData[playerid][pLoading] = false;
	}
	else if(pData[playerid][pActivityTime] < 100)
	{
		pData[playerid][pActivityTime] += 5;
		ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
	}
	return 1;
}

function CreateGun(playerid, gunid, ammo)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pCraftingtime])) return 0;
	if(gunid == 0 || ammo == 0) return 0;
	{		
		GivePlayerWeaponEx(playerid, gunid, ammo);
		
		Info(playerid, "Anda telah berhasil membuat senjata ilegal.");
		InfoTD_MSG(playerid, 8000, "Weapon Created!");
		TogglePlayerControllable(playerid, 1);
		ClearAnimations(playerid);
		pData[playerid][pLoading] = false;
	}
	return 1;
}

function CreateBomb(playerid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pCraftingtime])) return 0;	
	{
		Info(playerid, "Anda telah berhasil membuat bomb.");
		TogglePlayerControllable(playerid, 1);
		InfoTD_MSG(playerid, 8000, "Bomb Created!");
		ClearAnimations(playerid);
		Inventory_Add(playerid, "Bomb", 363, 1);
		pData[playerid][pLoading] = false;
	}
	return 1;
}

function CreateClipPistol(playerid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pCraftingtime])) return 0;
	{
		Info(playerid, "Anda telah berhasil membuat clip pistol.");
		TogglePlayerControllable(playerid, 1);
		InfoTD_MSG(playerid, 8000, "Clip Pistol Created!");
		ClearAnimations(playerid);
		Inventory_Add(playerid, "Clip Pistol", 19995, 1);
		pData[playerid][pLoading] = false;
	}
	return 1;
}

function CreateClipRifle(playerid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pCraftingtime])) return 0;
	{
		Info(playerid, "Anda telah berhasil membuat clip Rifle.");
		TogglePlayerControllable(playerid, 1);
		InfoTD_MSG(playerid, 8000, "Clip Rifle Created!");
		ClearAnimations(playerid);
		Inventory_Add(playerid, "Clip Rifle", 19995, 1);
		pData[playerid][pLoading] = false;
	}
	return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
	if(dialogid == DIALOG_BLACKMARKET)
	{
		if(response)
		{
			switch(listitem)
			{
				//AK 47
				case 0:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 350) return Error(playerid, "Material tidak cukup!(Butuh: 350).");
					if(pData[playerid][pComponent] < 85) return Error(playerid, "Component tidak cukup!(Butuh: 85).");
					
					pData[playerid][pMaterial] -= 350;
					pData[playerid][pComponent] -= 85;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat senjata ilegal dengan 350 material dan 85 component!");
					Showbar(playerid, 10, "Crafting Gun", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateGun", 10000, false, "idd", playerid, WEAPON_AK47, 200);

					return 1;
				}
				case 1:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 300) return Error(playerid, "Material tidak cukup!(Butuh: 300).");
					if(pData[playerid][pComponent] < 65) return Error(playerid, "Component tidak cukup!(Butuh: 65).");
					
					pData[playerid][pMaterial] -= 300;
					pData[playerid][pComponent] -= 65;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat senjata ilegal dengan 300 material dan 65 component!");
					Showbar(playerid, 10, "Crafting Gun", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateGun", 10000, false, "idd", playerid, WEAPON_DEAGLE, 34);

					return 1;
				}
				case 2:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 250) return Error(playerid, "Material tidak cukup!(Butuh: 250).");
					if(pData[playerid][pComponent] < 55) return Error(playerid, "Component tidak cukup!(Butuh: 55).");
					
					pData[playerid][pMaterial] -= 250;
					pData[playerid][pComponent] -= 55;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat senjata ilegal dengan 250 material dan 55 component!");
					Showbar(playerid, 10, "Crafting Gun", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateGun", 10000, false, "idd", playerid, WEAPON_UZI, 200);

					return 1;
				}
				case 3:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 200) return Error(playerid, "Material tidak cukup!(Butuh: 200).");
					if(pData[playerid][pComponent] < 70) return Error(playerid, "Component tidak cukup!(Butuh: 70).");
					
					pData[playerid][pMaterial] -= 200;
					pData[playerid][pComponent] -= 70;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat senjata ilegal dengan 200 material dan 70 component!");
					Showbar(playerid, 10, "Crafting Gun", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateGun", 10000, false, "idd", playerid, WEAPON_MP5, 200);

					return 1;
				}
				case 4:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 100) return Error(playerid, "Material tidak cukup!(Butuh: 100).");
					if(pData[playerid][pComponent] < 45) return Error(playerid, "Component tidak cukup!(Butuh: 45).");
					
					pData[playerid][pMaterial] -= 100;
					pData[playerid][pComponent] -= 45;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat senjata ilegal dengan 100 material dan 45 component!");
					Showbar(playerid, 10, "Crafting Gun", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateGun", 10000, false, "idd", playerid, WEAPON_SILENCED, 200);

					return 1;
				}
				case 5:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 355) return Error(playerid, "Material tidak cukup!(Butuh: 355).");
					if(pData[playerid][pComponent] < 90) return Error(playerid, "Component tidak cukup!(Butuh: 90).");
					
					pData[playerid][pMaterial] -= 355;
					pData[playerid][pComponent] -= 90;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat senjata ilegal dengan 355 material dan 90 component");
					Showbar(playerid, 10, "Crafting Bomb", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateBomb", 10000, false, "i", playerid);

					return 1;
				}
				case 6:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 55) return Error(playerid, "Material tidak cukup!(Butuh: 55).");
					if(pData[playerid][pComponent] < 20) return Error(playerid, "Component tidak cukup!(Butuh: 20).");
					
					pData[playerid][pMaterial] -= 55;
					pData[playerid][pComponent] -= 20;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat clip pintol dengan 55 material dan 20 component");
					Showbar(playerid, 10, "Crafting Clip Pistol", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateClipPistol", 10000, false, "i", playerid);

					return 1;
				}
				case 7:
				{
					if(pData[playerid][pLoading] == true) return Error(playerid, "Anda masih crafting");
					if(pData[playerid][pMaterial] < 60) return Error(playerid, "Material tidak cukup!(Butuh: 60).");
					if(pData[playerid][pComponent] < 25) return Error(playerid, "Component tidak cukup!(Butuh: 25).");
					
					pData[playerid][pMaterial] -= 60;
					pData[playerid][pComponent] -= 25;
					pData[playerid][pLoading] = true;
					
					TogglePlayerControllable(playerid, 0);
					ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
					Info(playerid, "Anda membuat clip rifle dengan 60 material dan 25 component");
					Showbar(playerid, 10, "Crafting Clip Rifle", "crafting");
					pData[playerid][pCraftingtime] = SetTimerEx("CreateClipRifle", 10000, false, "i", playerid);

					return 1;
				}
			}
		}
	}
	return 1;
}
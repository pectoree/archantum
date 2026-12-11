//DISABLE WARNING UNTUK PAWN COMPILER 3.10.10



///


//===============================================================================================
#pragma warning disable 239, 214
#define AMX_OLD_CALL

#include <a_samp>

#include <strlib>
#undef MAX_PLAYERS
#define MAX_PLAYERS	500
#include <crashdetect.inc> 
#include <gvar.inc>
#include <a_mysql.inc>
#include <a_actor.inc>
#include <a_zones.inc>
#include <CTime.inc>
#include <progress2.inc>
#include <Pawn.CMD.inc>
#include <mSelection.inc>
#include <TimestampToDate.inc>
#define ENABLE_3D_TRYG_YSI_SUPPORT
#include <3DTryg.inc>
#include <streamer.inc>

// EVF2 callback declarations must precede its hook include so its
// conditional dispatch blocks can resolve these gamemode callbacks.
forward EVF_OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ);
forward EVF_OnPlayerEditDynamicObject(playerid, STREAMER_TAG_OBJECT:objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz);
forward EVF_OnPlayerUpdate(playerid);
forward EVF_OnPlayerStateChange(playerid, newstate, oldstate);
forward EVF_OnPlayerKeyStateChange(playerid, newkeys, oldkeys);
forward EVF_OnVehicleSpawn(vehicleid);
forward FactionVehicle_OnDeath(vehicleid, killerid);
forward FactionVeh_OnPlayerStateChange(playerid, newstate, oldstate);
forward FactionSupply_HandleKey(playerid, newkeys, oldkeys);
public EVF_OnGameModeInit()
{
    return CallLocalFunction("Archantum_OnGameModeInit", "");
}

public EVF_OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
    return 1;
}

public EVF_OnPlayerEditDynamicObject(playerid, STREAMER_TAG_OBJECT:objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    return 1;
}

public EVF_OnPlayerUpdate(playerid)
{
    return 1;
}

public EVF_OnPlayerStateChange(playerid, newstate, oldstate)
{
    FactionVeh_OnPlayerStateChange(playerid, newstate, oldstate);
    return 1;
}

public EVF_OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    FactionSupply_HandleKey(playerid, newkeys, oldkeys);
    return 1;
}

public EVF_OnVehicleSpawn(vehicleid)
{
    return 1;
}

public OnVehicleDeath(vehicleid, killerid)
{
    FactionVehicle_OnDeath(vehicleid, killerid);
    return 1;
}

#include <EVF2.inc>
#include <YSI/y_timers>
#include <sscanf2.inc>
#include <yom_buttons.inc>

#include <garageblock.inc>
#include <timerfix.inc>
#include <dini.inc>
#include <compat.inc>

// PreviewModelDialog disabled: no DIALOG_STYLE_PREVIEW_MODEL or Prev_ShowPlayerDialog usage.

//#include <nex-ac>

#include <discord-connector.inc> // Keep Discord bot presence; command processor is unused.

#include <ui_showbar>
#include <ui_info_tombol>
#include <ui_showbox.inc>

//-----[ Modular ]-----
#include "DEFINE.pwn"

// Define the variadic message helper before legacy modules call it.
stock SendClientMessageEx(playerid, color, const message[], {Float, _}:...)
{
    static
        args,
            str[144];

    if((args = numargs()) == 3)
    {
            SendClientMessage(playerid, color, message);
    }
    else
    {
        while (--args >= 3)
        {
            #emit LCTRL 5
            #emit LOAD.alt args
            #emit SHL.C.alt 2
            #emit ADD.C 12
            #emit ADD
            #emit LOAD.I
            #emit PUSH.pri
        }
        #emit PUSH.S message
        #emit PUSH.C 144
        #emit PUSH.C str
        #emit PUSH.S 8
        #emit SYSREQ.C format
        #emit LCTRL 5
        #emit SCTRL 4

        SendClientMessage(playerid, color, str);

        #emit RETN
    }
    return 1;
}


// Forward declarations for functions implemented in later modules.








ConvertToMinutes(time)
{
    // http://forum.sa-mp.com/showpost.php?p=3223897&postcount=11
    new string[15];//-2000000000:00 could happen, so make the string 15 chars to avoid any errors
    format(string, sizeof(string), "%02d:%02d", time / 60, time % 60);
    return string;
}



forward IsSAPDCar(carid);
forward IsSAMDCar(carid);
forward InfoTD_MSG(playerid, ms_time, text[]);
forward InfoTD_Hide(playerid);
forward SaveLunarSystem(playerid);
forward ResetVariableTazer(playerid);

//====== QUIZ
new quiz,
	answers[256],
	answermade,
	qprs;

//-----[ Discord Connector ]-----
new pemainic;

//----------[ New Variable ]-----
enum
{
	//---[ DIALOG PUBLIC ]---
	DIALOG_UNUSED,
	//UCP
    UCP_LOGIN,
    UCP_PIN,
    UCP_PASSWORD,
   	UCP_CHARACTER,
   	UCP_CHARACTER_CREATE,
   	DIALOG_PASSWORD,
    DIALOG_AGE,
	DIALOG_GENDER,
	DIALOG_FIRST_SPAWN,
	DIALOG_EMAIL,
	DIALOG_STATS,
	DIALOG_SETTINGS,
	DIALOG_ASETTINGS,
	DIALOG_HBEMODE,
	DIALOG_CHANGEAGE,
	DIALOG_DMV,
	//-----------------------
	DIALOG_GOLDSHOP,
	DIALOG_GOLDNAME,
	//---[ DIALOG BISNIS ]---
	DIALOG_SELL_BISNISS,
	DIALOG_SELL_BISNIS,
	DIALOG_MY_BISNIS,
	BISNIS_MENU,
	BISNIS_INFO,
	BISNIS_NAME,
	BISNIS_VAULT,
	BISNIS_WITHDRAW,
	BISNIS_DEPOSIT,
	BISNIS_BUYPROD,
	BISNIS_EDITPROD,
	BISNIS_PRICESET,
	BISNIS_SONG_URL,
	BISNIS_ACTOR,
	//---[ DIALOG HOUSE ]---
	DIALOG_SELL_HOUSES,
	DIALOG_SELL_HOUSE,
	DIALOG_MY_HOUSES,
	HOUSE_INFO,
	HOUSE_STORAGE,
	HOUSE_WEAPONS,
	
	HOUSE_MONEY,
	HOUSE_WITHDRAWMONEY,
	HOUSE_DEPOSITMONEY,

	HOUSE_COMPONENT,
	HOUSE_WITHDRAWCOMPONENT,
	HOUSE_DEPOSITCOMPONENT,

	HOUSE_MATERIAL,
	HOUSE_WITHDRAWMATERIAL,
	HOUSE_DEPOSITMATERIAL,

	HOUSE_MARIJUANA,
	HOUSE_WITHDRAWMARIJUANA,
	HOUSE_DEPOSITMARIJUANA,

	HOUSE_EPHEDRINE,
	HOUSE_WITHDRAWEPHEDRINE,
	HOUSE_DEPOSITEPHEDRINE,

	HOUSE_COCAINE,
	HOUSE_WITHDRAWCOCAINE,
	HOUSE_DEPOSITCOCAINE,

	HOUSE_METH,
	HOUSE_WITHDRAWMETH,
	HOUSE_DEPOSITMETH,
	//--[ VEHICLE STORAGE]--
	VEHICLE_STORAGE,

	VEHICLE_WEAPONS,

	VEHICLE_MONEY,
	VEHICLE_DEPOSITMONEY,
	VEHICLE_WITHDRAWMONEY,

	VEHICLE_COMPONENT,
	VEHICLE_DEPOSITCOMPONENT,
	VEHICLE_WITHDRAWCOMPONENT,

	VEHICLE_MATERIAL,
	VEHICLE_DEPOSITMATERIAL,
	VEHICLE_WITHDRAWMATERIAL,

	VEHICLE_SEED,
	VEHICLE_DEPOSITSEED,
	VEHICLE_WITHDRAWSEED,

	VEHICLE_MARIJUANA,
	VEHICLE_DEPOSITMARIJUANA,
	VEHICLE_WITHDRAWMARIJUANA,
	//---[ DIALOG PRIVATE VEHICLE ]---
	DIALOG_PVEHMENU,
	DIALOG_PVEHMENULIST,
	DIALOG_GOTOVEH,
	DIALOG_GETVEH,
	DIALOG_DELETEVEH,
	DIALOG_BUYPLATE,
	DIALOG_PVEHLOCKED,

	DIALOG_BUYPVCP_BIKES,
	DIALOG_BUYPVCP_CARS,
	DIALOG_BUYPVCP_UCARS,
	DIALOG_BUYPVCP_JOBCARS,
	DIALOG_BUYPVCP_VIPCARS,
	DIALOG_RENT_JOBCARS,

	DIALOG_BUYPVCP_CONFIRM,
	DIALOG_BUYPVCP_VIPCONFIRM,
	DIALOG_RENT_JOBCARSCONFIRM,
	//---[ DIALOG TOYS ]---
	DIALOG_TOY,
	DIALOG_TOYEDIT,
	DIALOG_TOYPOSISI,
	DIALOG_TOYPOSISIBUY,
	DIALOG_TOYBUY,
	DIALOG_TOYVIP,
	DIALOG_TOYPOSX,
	DIALOG_TOYPOSY,
	DIALOG_TOYPOSZ,
	DIALOG_TOYPOSRX,
	DIALOG_TOYPOSRY,
	DIALOG_TOYPOSRZ,
	//---[ DIALOG PLAYER ]---
	DIALOG_HELP,
	DIALOG_GPS,
	DIALOG_JOB,
	DIALOG_GPS_JOB,
	DIALOG_GPS_MORE,
	DIALOG_GPS_PERSONAL,
	DIALOG_GPS_NEAREST,
	GPS_NEAREST_GARKOT,
	GPS_NEAREST_BISNIS,
	GPS_NEAREST_DEALER,
	GPS_NEAREST_WORKSHOP,
	GPS_NEAREST_GSTATION,
	DIALOG_PAY,
	//---[ DIALOG WEAPONS ]---
	DIALOG_EDITBONE,
	//---[ DIALOG FAMILY ]---
	FAMILY_SAFE,
	FAMILY_STORAGE,
	FAMILY_WEAPONS,
	FAMILY_MARIJUANA,
	FAMILY_WITHDRAWMARIJUANA,
	FAMILY_DEPOSITMARIJUANA,
	FAMILY_COMPONENT,
	FAMILY_WITHDRAWCOMPONENT,
	FAMILY_DEPOSITCOMPONENT,
	FAMILY_MATERIAL,
	FAMILY_WITHDRAWMATERIAL,
	FAMILY_DEPOSITMATERIAL,
	FAMILY_MONEY,
	FAMILY_WITHDRAWMONEY,
	FAMILY_DEPOSITMONEY,
	FAMILY_INFO,
	DIALOG_FMENU,
	//---[ DIALOG FACTION ]---
	DIALOG_LOCKERSAPD,
	DIALOG_WEAPONSAPD,
	DIALOG_LOCKERSAGS,
	DIALOG_WEAPONSAGS,
	DIALOG_LOCKERSAMD,
	DIALOG_WEAPONSAMD,
	DIALOG_LOCKERSANEW,
	DIALOG_WEAPONSANEW,
	DIALOG_LOCKERSACF,
	DIALOG_WEAPONSACF,
	DIALOG_LOCKERVIP,
	//---[ DIALOG JOB ]---
	//MECH
	DIALOG_SERVICE,
	DIALOG_SERVICE_COLOR,
	DIALOG_SERVICE_COLOR2,
	DIALOG_SERVICE_PAINTJOB,
	DIALOG_SERVICE_WHEELS,
	DIALOG_SERVICE_SPOILER,
	DIALOG_SERVICE_HOODS,
	DIALOG_SERVICE_VENTS,
	DIALOG_SERVICE_LIGHTS,
	DIALOG_SERVICE_EXHAUSTS,
	DIALOG_SERVICE_FRONT_BUMPERS,
	DIALOG_SERVICE_REAR_BUMPERS,
	DIALOG_SERVICE_ROOFS,
	DIALOG_SERVICE_SIDE_SKIRTS,
	DIALOG_SERVICE_BULLBARS,
	DIALOG_SERVICE_NEON,
	//Trucker
	DIALOG_LOADBOX,
	DIALOG_RESTOCK,
	DIALOG_RESTOCK1,
	DIALOG_RESTOCK2,
	DIALOG_RESTOCK_FOOD,
	DIALOG_RESTOCK_MARKET,
	DIALOG_RESTOCK_CLOTHES,
	DIALOG_RESTOCK_EQUIPMENT,
	DIALOG_RESTOCK_GUNSHOP,
	DIALOG_RESTOCK_GYM,
	DIALOG_RESTOCK_VENDING,
	
	//Hauling
	HAULING_DELIVERY,
	DIALOG_RESTOCK_DEALER,
	
	//Farmer job
	DIALOG_PLANT,
	DIALOG_EDIT_PRICE,
	DIALOG_EDIT_PRICE1,
	DIALOG_EDIT_PRICE2,
	DIALOG_EDIT_PRICE3,
	DIALOG_EDIT_PRICE4,
	DIALOG_OFFER,
	//----[ Items ]-----
	DIALOG_MATERIAL,
	DIALOG_COMPONENT,
	DIALOG_DRUGS,
	DIALOG_FOOD,
	DIALOG_FOOD_BUY,
	DIALOG_SEED_BUY,
	DIALOG_PRODUCT,
	DIALOG_GASOIL,
	DIALOG_APOTEK,
	DIALOG_BUY_MEDICINE,
	DIALOG_BUY_MEDKIT,
	DIALOG_BUY_BANDAGE,
	//Bank
	DIALOG_BANK,
	DIALOG_BANKDEPOSIT,
	DIALOG_BANKWITHDRAW,
	DIALOG_BANKREKENING,
	DIALOG_BANKTRANSFER,
	DIALOG_BANKCONFIRM,
	DIALOG_BANKSUKSES,
	//ATM
	DIALOG_ATM,
	DIALOG_ATMWITHDRAW,
	DIALOG_ATMREKENING,
	DIALOG_ATMTRANSFER,
	DIALOG_ATMCONFIRM,
	DIALOG_ATMSUKSES,
	DIALOG_FIND_ATM,
	
	//reports
	DIALOG_REPORTS,
	//ask
	DIALOG_ASKS,
	DIALOG_SALARY,
	DIALOG_PAYCHECK,
	
	//Sidejob
	DIALOG_SWEEPER,
	DIALOG_BUS,
	DIALOG_FORKLIFT,
	DIALOG_LAWN_MOWER,
	DIALOG_TRASHMASTER,
	// HEALTH
	DIALOG_HEALTH,
	// PHONE
	DIALOG_PHONE,
	DIALOG_MBANK,
	DIALOG_APPSTORE,
	// STUCK
	DIALOG_STUCK,
	// WORKSHOP
	WORKSHOP_MENU,
	WORKSHOP_NAME,
	WORKSHOP_INFO,
	WORKSHOP_MONEY,
	WORKSHOP_WITHDRAWMONEY,
	WORKSHOP_DEPOSITMONEY,
	WORKSHOP_COMPONENT,
	WORKSHOP_WITHDRAWCOMPONENT,
	WORKSHOP_DEPOSITCOMPONENT,
	WORKSHOP_SERVICE,
	//RENTAL SYSTEM
	DIALOG_RENTBOAT,
	DIALOG_RENTBOAT_CONFIRM,
	DIALOG_RENTBIKES,
	DIALOG_RENTAL_CONFIRM,
	//DEALER SYSTEM
	DEALER_MENU,
	DEALER_NAME,
	DEALER_VAULT,
	DEALER_WITHDRAW,
	DEALER_DEPOSIT,
	DEALER_EDITPROD,
	DEALER_SETPRICE,
	DIALOG_MY_DEALER,
	DEALER_INFO,
	DIALOG_SELL_DEALER,
	DIALOG_SELL_DEALER2,
	//PRIVATE FARMER
	PFARM_MENU,
	PFARM_PLANT,
	PFARM_SEEDS,
	PFARM_DEPOSIT_SEEDS,
	PFARM_WITHDRAW_SEEDS,
	PFARM_POTATO,
	PFARM_DEPOSIT_POTATO,
	PFARM_WITHDRAW_POTATO,
	PFARM_ORANGE,
	PFARM_DEPOSIT_ORANGE,
	PFARM_WITHDRAW_ORANGE,
	PFARM_WHEAT,
	PFARM_DEPOSIT_WHEAT,
	PFARM_WITHDRAW_WHEAT,
	DIALOG_MY_PFARM,
	//VENDING SYSTEM
	VENDING_MENU,
	VENDING_DRINK_PRICE,
	VENDING_MONEY,
	VENDING_DEPOSITMONEY,
	VENDING_WITHDRAWMONEY,
	VENDING_DEPOSITSPRUNK,
	DIALOG_MY_VENDING,
	DIALOG_PAYTAX,
	DIALOG_PAYTAX_BISNIS,
	DIALOG_PAYTAX_HOUSE,
	DIALOG_PAYTAX_DEALER,
	DIALOG_PAYTAX_VENDING,
	//CONTACT
	DIALOG_ADDCTRESPONSE,
	DIALOG_ADDCT,
	DIALOG_EDITCTRESPONSE,
	DIALOG_EDITCTMENU,
	DIALOG_EDITNAMECT,
	DIALOG_EDITNUMBERCT,
	DIALOG_SENDMSGCT,
	GARKOT_PICKUP,
	//TILANG SAPD
	DIALOG_TICKET,
	DIALOG_CLEARTICKET,
	DIALOG_ADMIN_SIGNAL,
	//CLAIM INSURANCE
	VEHICLE_INSURANCE,
	DIALOG_BOOMBOX,
	DIALOG_BOOMBOX_URL,
	//MDC MENU
	PMDC_MENU,
	EMDC_MENU,
	MDC_VEHICLE,
	MDC_BISNIS,
	MDC_HOUSE,
	MDC_PHONE,
	MDC_VEHICLE_MENU,
	MDC_BISNIS_MENU,
	MDC_HOUSE_MENU,
	MDC_VEHICLE_TRACK,
	MDC_BISNIS_TRACK,
	MDC_HOUSE_TRACK,

	DIALOG_MDC_911,
	DIALOG_MDC_911_MENU,
	DIALOG_MDC_911_LIST,
	DIALOG_MDC_911_DETAILS,
	DIALOG_CALL_911,
	DIALOG_MDC_RETURN,

	DIALOG_INVOICE,
	DIALOG_INVOICE_RETURN,

	DIALOG_EMERGENCY_LIST,

	MYTAX_MENU,
	MYTAX_BISNIS,
	MYTAX_HOUSE,
	MYTAX_DEALER,
	TWITTER_MENU,
	TWITTER_NAME,
	TWITTER_POST,
	//NPC FAMILY
	NPCFAM_EDITPROD,
	NPCFAM_PRICESET,
	NPCFAM_BUYPROD,
	NPCFAM_MENU,
	NPCFAM_MONEY,
	NPCFAM_MONEY_WITHDRAW,
	NPCFAM_MONEY_DEPOSIT,
	NPCFAM_MATERIAL,
	NPCFAM_MATERIAL_WITHDRAW,
	NPCFAM_MATERIAL_DEPOSIT,
	NPCFAM_MARIJUANA,
	NPCFAM_MARIJUANA_WITHDRAW,
	NPCFAM_MARIJUANA_DEPOSIT,
	NPCFAM_COCAINE,
	NPCFAM_COCAINE_WITHDRAW,
	NPCFAM_COCAINE_DEPOSIT,
	NPCFAM_METH,
	NPCFAM_METH_WITHDRAW,
	NPCFAM_METH_DEPOSIT,
	//FACTION VEHICLE
	SVPOINT_SAPD,
    SVPOINT_SAGS,
    SVPOINT_SAMD,
    SVPOINT_SANEWS,
    SVPOINT_SACF,
    SVPOINT_SPAWNVEH,
    //Vehicle Toys
    DIALOG_VTOY,
    DIALOG_VTOYEDIT,
    DIALOG_VTOYPOSX,
    DIALOG_VTOYPOSY,
    DIALOG_VTOYPOSZ,
    DIALOG_VTOYPOSRX,
    DIALOG_VTOYPOSRY,
    DIALOG_VTOYPOSRZ,
    DIALOG_VTOYBUY,
    ADSLOG_LIST,
    //----[ INVENTORY ]--------
	DIALOG_INVENTORY,
	DIALOG_INVACTION,
	DIALOG_GIVEAMOUNT,
	DIALOG_GIVEITEM,
	//-----[ JOB CENTER ]------
	DIALOG_JOBCENTER,
	DIALOG_DAFTAR_JOB1,
	DIALOG_DAFTAR_JOB2,
	//----[ CENTER BALKOT ]----
	DIALOG_BALKOT,
	//---[ PLAYER MENU ]-----
	DIALOG_MENU_PLAYER,
	//---[ MENU VEHICLE ]---
	DIALOG_MYVEH,
	DIALOG_MYVEH_INFO,
	DIALOG_VMENU,
	//----[ JOB DAGING ]----
	DIALOG_DAGING,
	//---[ GUDANG SACF ]--
	GUDANG_SACF,
	PDG_GANDUM,
	PDG_GANDUM2,
	PDG_DAGING,
	PDG_DAGING2,
	PDG_SUSU,
	PDG_SUSU2,
	PDG_BIGBURGER,
	PDG_BIGBURGER2,
	PDG_ROTI,
	PDG_ROTI2,
	PDG_STEAK,
	PDG_STEAK2,
	PDG_MILK,
	PDG_MILK2,
	//-----[ BUY BAHAN FARMER ]--
	DIALOG_GANDUM_BUY,
	//---[ JOB PEMERAS SUSU ]--
	DIALOG_MILK_SELL,
	DIALOG_MILK_BUY,
	DIALOG_MILK,
	//--[ SITEM MASAK SACF]---
	DIALOG_COOKING_SACF,
	//--[ IKAN ]
	DIALOG_IKAN,
	DIALOG_IKAN_BUY,
	DIALOG_IKAN_SELL,
	//BILLING
	DIALOG_PAYBILL,
	//--[CREA GUN ]
	DIALOG_BLACKMARKET,
	//--------[ STREAMER OBJECT ]----
	DIALOG_STREAMER_CONFIG,
	//--[ STORAGE VEHICLE ]---
	DIALOG_VSTORAGE,
	DIALOG_VSDEPOSIT,
	DIALOG_VSTAKE,
	DIALOG_VSOPTIONS,
	DIALOG_VSTDURGS,
	DIALOG_VSTSEEDS,
	DIALOG_VSTFOODS,
	DIALOG_VSTITEMS,
	DIALOG_BAGASI,
	//---[ SHOWROOM KENDARAAN]
	DIALOG_BUY_VEHICLE,
	DIALOG_BUYPVCP,
	//--[ ROAD BLOCK ]--
	DIALOG_BARRICADE
}

//editing
enum    _:E_EDITING_TYPE {
    NOTHING = 0,
    ROADBLOCK
}

//area index
enum
{
    INVALID_AREA_INDEX = 0,
    BARRICADE_AREA_INDEX,
    FIRE_AREA_INDEX
};

// Countdown
new Count = -1;
new countTimer;
new showCD[MAX_PLAYERS];
new CountText[5][5] =
{
	"~r~1",
	"~g~2",
	"~y~3",
	"~g~4",
	"~b~5"
};

// WBR
new File[128];

// Server Uptime
new up_days,
	up_hours,
	up_minutes,
	up_seconds,
	WorldTime = 10,
	WorldWeather = 24;
new LastSyncedHour = -1;

//Model Selection 
new MaleSkins = mS_INVALID_LISTID,
	FemaleSkins = mS_INVALID_LISTID,
	VIPMaleSkins = mS_INVALID_LISTID,
	VIPFemaleSkins = mS_INVALID_LISTID,
	SAPDMale = mS_INVALID_LISTID,
	SAPDFemale = mS_INVALID_LISTID,
	SAPDWar = mS_INVALID_LISTID,
	SAGSMale = mS_INVALID_LISTID,
	SAGSFemale = mS_INVALID_LISTID,
	SAMDMale = mS_INVALID_LISTID,
	SAMDFemale = mS_INVALID_LISTID,
	SANEWMale = mS_INVALID_LISTID,
	SANEWFemale = mS_INVALID_LISTID,
	SACFMale = mS_INVALID_LISTID,
	SACFFemale = mS_INVALID_LISTID,
	toyslist = mS_INVALID_LISTID,
	viptoyslist = mS_INVALID_LISTID,
	vtoyslist = mS_INVALID_LISTID;

// Showroom Vehicles
//new SRV[35],
//	VSRV[20];
	
/*// Button and Doors
new SAGSLobbyBtn[2],
	SAGSLobbyDoor;
new gMyButtons[2],
	gMyDoor;*/
	
/*//Keypad Txd
new SAGSLobbyKey[2],
	SAGSLobbyDoor;
*/

// Duty Timer


// Yom Button
new SAGSLobbyBtn[2],
	SAGSLobbyDoor,
	SAPDLobbyBtn[4],
	SAPDLobbyDoor[4],
	LLFLobbyBtn[2],
	LLFLobbyDoor;

//ROB BANK
new RobBankObject[5],
	Text3D: RobBankText[5],
	RobBankStatus,
	RobBankProgress[MAX_PLAYERS],
	RobBankBar[MAX_PLAYERS];

//TOLL SYSTEM
new tolgate[10];

// MySQL connection handle
new MySQL: g_SQL;

new TogOOC = 1;

// Player data
enum E_PLAYERS
{
	pID,
	pName[MAX_PLAYER_NAME],
	pAdminname[MAX_PLAYER_NAME],
	pTwittername[MAX_PLAYER_NAME],
	pIP[16],
	pEmail[40],
	pAdmin,
	pHelper,
	pLevel,
	pLevelUp,
	pVip,
	pVipTime,
	pGold,
	pRegDate[50],
	pLastLogin[50],
	pMoney,
	Text3D:pMaskLabel,
	pBankMoney,
	pBankRek,
	pPhone,
	pPhoneCredit,
	pPhoneBook,
	pSMS,
	pCall,
	pCallTime,
	pWT,
	pHours,
	pMinutes,
	pSeconds,
	pPaycheck,
	pSkin,
	pFacSkin,
	pGender,
	pAge[50],
	pInDoor,
	pInHouse,
	pInBiz,
	Float: pPosX,
	Float: pPosY,
	Float: pPosZ,
	Float: pPosA,
	pInt,
	pWorld,
	Float:pHealth,
    Float:pArmour,
	pHunger,
	pBladder,
	pEnergy,
	Float:pStress,
    pStressCritical,
    pStressNotifyTime,
        pStressDamageTime,
        pStressDamageNotify,
	pHungerTime,
	pEnergyTime,
	pBladderTime,
	pSick,
	pSickTime,
	pHospital,
	pHospitalTime,
	pInjured,
	pOnDuty,
	pOnDutyTime,
	pFaction,
	pFactionRank,
	pTazer,
	pBroadcast,
	pNewsGuest,
	pFamily,
	pFamilyRank,
	pJail,
	pJailTime,
	pArrest,
	pArrestTime,
	pWarn,
	pJob,
	pJob2,
	pJobTime,
	pExitJob,
	pMedicine,
	pMedkit,
	pMask,
	pHelmet,
	pSnack,
	pSprunk,
	pGas,
	pBandage,
	pGPS,
	pGpsIns,
	pTwtIns,
	pAonaIns,
	pMaterial,
	pComponent,
	pFood,
	pSeed,
	pPotato,
	pWheat,
	pOrange,
	pPrice1,
	pPrice2,
	pPrice3,
	pPrice4,
	pMarijuana,
	pPlant,
	pPlantTime,
	pFishTool,
	pWorm,
	pFish,
	pInFish,
	pIDCard,
	pIDCardTime,
	pDriveLic,
	pDriveLicTime,
	pLumberLic,
	pLumberLicTime,
	pTruckLic,
	pTruckLicTime,
    pWeapLic,
    pWeapLicTime,
	pGuns[13],
    pAmmo[13],
	pWeapon,
	//Not Save
	Cache:Cache_ID,
	bool: IsLoggedIn,
	LoginAttempts,
	LoginTimer,
	pSpawned,
	pAdminDuty,
	pFreezeTimer,
	pFreeze,
	pMaskID,
	pMaskOn,
	pSPY,
	pTogPM,
	pTogLog,
	pTogAds,
	pTogWT,
	pTogVip,
	pTogReport,
	pTogAsk,
	pTogAdminchat,
	pTogSpeedcam,
	Text3D:pAdoTag,
	Text3D:pBTag,
	bool:pBActive,
	bool:pAdoActive,
	pFlare,
	bool:pFlareActive,
	pTrackCar,
	pBuyPvModel,
	pTrackHouse,
	pTrackBisnis,
	pFacInvite,
	pFacOffer,
	pFacOfferRegID,
	pFacInviteExpire,
	pFamInvite,
	pFamOffer,
	pCuffed,
	toySelected,
	bool:PurchasedToy,
	pEditingItem,
	pProductModify,
	pCurrSeconds,
	pCurrMinutes,
	pCurrHours,
	pSpec,
	playerSpectated,
	pFriskOffer,
	pDragged,
	pDraggedBy,
	pDragTimer,
	pHBEMode,
	pHelmetOn,
	pSeatBelt,
	pReportTime,
	pAskTime,
	//Player Progress Bar
	PlayerBar:fuelbar,
	PlayerBar:damagebar,
	PlayerBar:hungrybar,
	PlayerBar:energybar,
	PlayerBar:bladdybar,
	PlayerBar:spfuelbar,
	PlayerBar:spdamagebar,
	PlayerBar:sphungrybar,
	PlayerBar:spenergybar,
	PlayerBar:spbladdybar,
	PlayerBar:activitybar,
	pProducting,
	pCooking,
	pArmsDealer,
	pMechanic,
	pActivity,
	pActivityTime,
	//Jobs
	pSideJob,
	pSideJobTime,
	pGetJob,
	pGetJob2,
	pTaxiDuty,
	pTaxiTime,
	pFare,
	pFareTimer,
	pTotalFare,
	Float:pFareOldX,
	Float:pFareOldY,
	Float:pFareOldZ,
	Float:pFareNewX,
	Float:pFareNewY,
	Float:pFareNewZ,
	pMechDuty,
	pMechVeh,
	pMechColor1,
	pMechColor2,
	//ATM
	EditingATMID,
	//lumber job
	EditingTreeID,
	CuttingTreeID,
	bool:CarryingLumber,
	//production
	CarryProduct,
	//trucker
	pMissionBiz,
	pMissionVen,
	Float:pDistanceMission,
	pHauling,
	//Farmer
	pHarvest,
	pHarvestID,
	pOffer,
	//Bank
	pTransfer,
	pTransferRek,
	pTransferName[128],
	//Gas Station
	pFill,
	pFillTime,
	pFillPrice,
	//Gate
	gEditID,
	gEdit,
	// WBR
	pHead,
 	pPerut,
 	pLHand,
 	pRHand,
 	pLFoot,
 	pRFoot,
 	pLastStuck,
 	// Inspect Offer
 	pInsOffer,
 	// Suspect
 	pSuspectTimer,
 	pSuspect,
 	// Phone On Off
 	pUsePhone,
 	// Shareloc Offer
 	pLocOffer,
 	// DUTY SYSTEM
 	pDutyHour,
 	// CHECKPOINT
 	pCP,
 	// ROBBERY
 	pRobTime,
 	pRobOffer,
 	pRobLeader,
 	pRobMember,
 	pMemberRob,
 	// Roleplay Booster
 	pBooster,
 	pBoostTime,
 	pWorkshop,
	pWorkshopRank,
	pWsInvite,
	pWsOffer,
	//DEALER
	pGetRENID, //get rental id
	pGetDEID,
	pGetDEIDPRICE,
	//DRIVE SIM
	pGetSIM,
	//PIZZA LOAD
	pPizza,
	pPizzaLoad,
	pPizzaCP,
	pAccent,
	// JOB MEAT
	pMeatJob,
	pMeatProgres,
	// EDIT MAPPING ID
	EditingMAPOID, //object
	EditingMATEID, //material text
	//VENDING MACHINE
 	pGetVENID,
 	EditingVENID,
  	//SPEEDCAM
 	EditingSPEEDCAM,
 	TimerSpeedcam,
 	 //TRASH
 	EditingTRASHID,
    //REFLENISH
    pRefleBar,
    pRefleHaveBox,
    pRefleATMID,
    pRefleTotalWork,
 	pShakeOffer,
 	pShakeType,
 	//BOMB ROBBANK
 	pBomb,
 	pRepairkit,
 	pRepairTime,
 	//HAULING
 	pHaulingMission,
 	pGetDEIDHAULING,
 	//Private Farmer
 	pGetPFARM,
	pDiceOffer,
	pDiceBet,
	pDiceRigged,
	pLastBet,
	pGetPARKID,
	//CLIPPER AMMO
	pAmmoPistol,
	pAmmoSG,
	pAmmoSMG,
	//REHABILITATION
	pTdrug,
	pUseTdrug,
	pUseDrug,
	pRehab,
	pRehabTime,
	EditingSIGNAL,
	pNerfHP,
	//ROB ATM
	pRobAtmBar,
	pRobAtmProgres,
	//ROBBING TIME EXPIRED
	pRobbing,
	pRobbingTime,
	pBusRoute,
	pStarterPack,
	pRedScreen,
	pBoombox,
	pGetBOOMBOXID,
	pTargetMDC[128],
	pCharStory,
	//MINER JOB
	pMinerBar,
	pMinerStatus,
	//DRUG DEALER
	pDrugDealer,
	pMethBar,
	pEphedrine,
	pCocaine,
	pMeth,
	pMuriatic,
	pFightingStyle,
	//NPCFAM
	pGetNPCFAMID,
	//FACTION VEHICLE POINT
	pGetSVPOINTID,
    pSvModelid,
    pVtoySelect,
	pGetVTOYID,
	//Payphone
	pGetPAYPHONEID,
	//Vip Setnumber
	pVipNumber,
	//Weapon Dealer
	pSmuggleMats,
	pWeaponSkill,
	pWeaponOffer,
	pWeaponidOffer,
	pWeaponAmmoOffer,
	pWeaponMatsOffer,
	pWeaponPriceOffer,
	//weapon Dealer
	pGetDamageID,
	//Ucp Account
	pUcpID,
	pUcp[MAX_PLAYER_NAME],
	pPassword[65],
	pSalt[17],
	pUcpRegister,
	pUcpPin,
	pAttemps,
	pWeaponAC,
	//INVEN
	pStorageSelect,
	pListitem,
	pTarget,
	pMaxitem,
	pStorageItem,
	//GUDANG SACF AND SISTEM SACF
	pMasak,
	pdgMenuType,
	pGandum,
	pDaging,
	pInPdg,
	//KLICK MAP
	pClikmap,
	//JOB PEMERAS SUSU
	pMilkJob,
	bool:pJobmilkduty,
	pMilk,
	pSusu,
	pSusuolah,
	bool:pAmbilsusu,
	//JOB MINER
	pMinerProgres,
	//JOB DAGINGG
	bool:pJobdagingduty,
	bool:pLoading,
	//ON DUTY ALL FRAKSI
	bool:pOndutysacf, 
	//JOB BUS
	bool:pBuswaiting,
	pBustime,
	//JON SAMPAH
	pSampah,
	//PLAYER ID
	Text3D:pLabel,
	//BLACK MARKET TIME
	pCraftingtime,
	//time
	pTimebandage,
	//editing roadblock
	pEditingMode,
	pEditRoadblock,

};

new pData[MAX_PLAYERS][E_PLAYERS];
new g_MysqlRaceCheck[MAX_PLAYERS];


//----------[ Lumber Object Vehicle Job ]------------
#define MAX_LUMBERS 50
#define LUMBER_LIFETIME 100
#define LUMBER_LIMIT 10

enum    E_LUMBER
{
	// temp
	lumberDroppedBy[MAX_PLAYER_NAME],
	lumberSeconds,
	lumberObjID,
	lumberTimer,
	Text3D: lumberLabel
}
new LumberData[MAX_LUMBERS][E_LUMBER],
	Iterator:Lumbers<MAX_LUMBERS>;

new
	LumberObjects[MAX_VEHICLES][LUMBER_LIMIT];
	
new
	Float: LumberAttachOffsets[LUMBER_LIMIT][4] = {
	    {-0.223, -1.089, -0.230, -90.399},
		{-0.056, -1.091, -0.230, 90.399},
		{0.116, -1.092, -0.230, -90.399},
		{0.293, -1.088, -0.230, 90.399},
		{-0.123, -1.089, -0.099, -90.399},
		{0.043, -1.090, -0.099, 90.399},
		{0.216, -1.092, -0.099, -90.399},
		{-0.033, -1.090, 0.029, -90.399},
		{0.153, -1.089, 0.029, 90.399},
		{0.066, -1.091, 0.150, -90.399}
	};

//------[ Trucker ]--------
new VehProduct[MAX_VEHICLES];
new VehGasOil[MAX_VEHICLES];

//----------[ VEHICLE STORAGE]------
/*new VehMoney[MAX_VEHICLES];
new VehComponent[MAX_VEHICLES];
new VehSeed[MAX_VEHICLES];
new VehMaterial[MAX_VEHICLES];
new VehMarijuana[MAX_VEHICLES];*/
new VehRefleMoney[MAX_VEHICLES];
new TruckerVehObject[MAX_VEHICLES];

//--------[ENUM HAULING JOB]------
new VehHauling[MAX_PLAYERS];
new HaulingType[MAX_PLAYERS];

new LimitSpeed[MAX_PLAYERS];

// Faction Vehicle
#define VEHICLE_RESPAWN 7200

new adminVehicle[MAX_VEHICLES char];


//-----[ Modular ]-----
main() 
{
	SetTimer("TDUpdates", 8000, true);
}
#include "DATA/COLOR.pwn"
#include "DATA/ANIMS.pwn"
#include "DATA/TOYS.pwn"
#include "DATA/FAMILY.pwn"
#include "DATA/TEXTDRAW.pwn"
#include "BUATAN/WORKSHOP.pwn"
#include "DATA/NATIVE.pwn"
#include "DATA/LEGACY_HELPERS.pwn"
#include "DISCORD/DFUNCTIONS.pwn"
#include "BUATAN/AREA.pwn"

// Info textdraw timer for hiding the textdraw
public InfoTD_MSG(playerid, ms_time, text[])
{
	if(GetPVarInt(playerid, "InfoTDshown") != -1)
	{
	    PlayerTextDrawHide(playerid, InfoTD[playerid]);
	    KillTimer(GetPVarInt(playerid, "InfoTDshown"));
	}

    PlayerTextDrawSetString(playerid, InfoTD[playerid], text);
    PlayerTextDrawShow(playerid, InfoTD[playerid]);
	SetPVarInt(playerid, "InfoTDshown", SetTimerEx("InfoTD_Hide", ms_time, false, "i", playerid));
}

public InfoTD_Hide(playerid)
{
	SetPVarInt(playerid, "InfoTDshown", -1);
	PlayerTextDrawHide(playerid, InfoTD[playerid]);
}


#include "DATA/WEAPON_ATTH.pwn"
#include "DATA/HELMET.pwn"
#include "DATA/SERVER.pwn"
#include "DATA/JOBPRICE.pwn"
#include "DATA/DOOR.pwn"
#include "DATA/HOUSE.pwn"
#include "DATA/BISNIS.pwn"
#include "DATA/GAS_STATION.pwn"
#include "DATA/DYNAMIC_LOCKER.pwn"
public SaveLunarSystem(playerid)
{
	format(File, sizeof(File), "[AkunPlayer]/Stats/%s.ini", pData[playerid][pName]);
	if( dini_Exists( File ) )
	{
		// WBR
        dini_IntSet(File, "Kepala", pData[playerid][pHead]);
        dini_IntSet(File, "Perut", pData[playerid][pPerut]);
        dini_IntSet(File, "TanganKanan", pData[playerid][pRHand]);
        dini_IntSet(File, "TanganKiri", pData[playerid][pLHand]);
        dini_IntSet(File, "KakiKanan", pData[playerid][pRFoot]);
        dini_IntSet(File, "KakiKiri", pData[playerid][pLFoot]);
        // ASK
        dini_IntSet(File, "AskTime", pData[playerid][pAskTime]);
        // SUSPECT
        dini_IntSet(File, "Suspected", pData[playerid][pSuspect]);
        dini_IntSet(File, "GetLoc Timer", pData[playerid][pSuspectTimer]);
        // PHONE
        dini_IntSet(File, "Phone Status", pData[playerid][pUsePhone]);
        // KURIR
        dini_IntSet(File, "Patch Bomb", pData[playerid][pBomb]);
        // REPAIRKIT
        dini_IntSet(File, "Repairkit", pData[playerid][pRepairkit]);
        // DELAY ROB
        dini_IntSet(File, "Rob Delay", pData[playerid][pRobTime]);
        // Booster System
        dini_IntSet(File, "Boost", pData[playerid][pBooster]);
        dini_IntSet(File, "Boost Time", pData[playerid][pBoostTime]);
        dini_IntSet(File, "Accent ID", pData[playerid][pAccent]);
        dini_IntSet(File, "Clip Pistol", pData[playerid][pAmmoPistol]);
        dini_IntSet(File, "Clip SG", pData[playerid][pAmmoSG]);
        dini_IntSet(File, "Clip SMG", pData[playerid][pAmmoSMG]);
        dini_IntSet(File, "TDrug", pData[playerid][pTdrug]);
        dini_IntSet(File, "Use Drugs", pData[playerid][pUseDrug]);
        dini_IntSet(File, "StarterPack", pData[playerid][pStarterPack]);
        dini_IntSet(File, "Boombox", pData[playerid][pBoombox]);
        dini_IntSet(File, "CharacterStory", pData[playerid][pCharStory]);
        dini_IntSet(File, "Weapon Skill", pData[playerid][pWeaponSkill]);
	}
}


#include "BUATAN/FACTION_VEHICLE.pwn"
#include "DATA/FACTION_CORE.pwn"
#include "DATA/FACTION_POINT.pwn"
#include "JOB/JOB_SWEEPER.pwn"
#include "JOB/JOB_BUS.pwn"
#include "JOB/JOB_FORKLIFT.pwn"
#include "DATA/VOUCHER.pwn"
#include "DATA/SALARY.pwn"
#include "DATA/FACTION_PAYROLL.pwn"
#include "DATA/FACTION_SKIN.pwn"
#include "DATA/ATM.pwn"
#include "DATA/GATE.pwn"
#include "BUATAN/DEALER.pwn"
#include "BUATAN/RENTAL.pwn"
#include "DATA/PRIVATE_VEHICLE.pwn"
#include "DATA/ACTOR.pwn"
#include "BUATAN/VEHICLE_TOYS.pwn"
#include "DATA/TEXTDRAWCLICK.pwn"
#include "DATA/STREAMER.pwn"
#include "DATA/SAPD_BARRICADE.pwn"

//#include "AUDIO.pwn"
//#include "ROBBERY.pwn"

//EVENT
#include "DATA/EVENT.pwn"

//ini adalah buatan
#include "BUATAN/GUDANG_PEDAGANG.pwn"
#include "BUATAN/GET_SIM.pwn"
#include "BUATAN/ACCENT.pwn"
#include "BUATAN/MAPPING.pwn"
#include "BUATAN/VENDING_MACHINE.pwn"
#include "BUATAN/ROB_BANK.pwn"
#include "BUATAN/SPEEDCAM.pwn"
#include "BUATAN/PAJAK.pwn"
#include "BUATAN/BILLS.pwn"
#include "BUATAN/PHONEBOOK.pwn"
#include "BUATAN/GARKOT.pwn"
#include "BUATAN/SIGNAL.pwn"
#include "BUATAN/INVENTORY.pwn"
#include "DATA/FACTION_MANAGEMENT.pwn"
#include "BUATAN/PAYTOLL.pwn"
#include "BUATAN/BOOMBOX.pwn"
#include "BUATAN/MDC.pwn"
#include "BUATAN/NPC_FAMILY.pwn"
#include "BUATAN/911CALL.pwn"
#include "BUATAN/FACTION_CALL.pwn"
#include "BUATAN/PAYPHONE.pwn"
#include "BUATAN/DAMAGE_LOG.pwn"
#include "BUATAN/ADS_LOG.pwn"
#include "BUATAN/ANTI_CHEAT.pwn"
#include "BUATAN/UCP.pwn"
#include "BUATAN/BLACK_MARKET.pwn"
#include "BUATAN/STORAGE_VEHICLE.pwn"
#include "BUATAN/VEH_SHOWROOM.pwn"
#include "BUATAN/FIRE_SYSTEM.pwn"

//JOBS
#include "JOB/JOB_TAXI.pwn"
#include "JOB/JOB_MECH.pwn"
#include "JOB/JOB_LUMBER.pwn"
#include "JOB/JOB_MINER.pwn"
#include "JOB/JOB_PRODUCTION.pwn"
#include "JOB/JOB_TRUCKER.pwn"
#include "JOB/JOB_FISH.pwn"
#include "JOB/JOB_FARMER.pwn"
#include "JOB/JOB_PIZZA.pwn"
#include "JOB/JOB_LAWN_MOWER.pwn"
#include "JOB/JOB_HAULING.pwn"
#include "JOB/JOB_SMUGGLER.pwn"
#include "JOB/JOB_TRASHMASTER.pwn"
#include "JOB/JOB_REFLENISH.pwn"
#include "JOB/JOB_BUTCHER.pwn"
#include "JOB/JOB_WEAPON_DEALER.pwn"
#include "JOB/JOB_PEMERAS_SUSU.pwn"
#include "BUATAN/PRIVATE_FARM.pwn"

//#include "CMD/DISCORD.pwn"
#include "DISCORD/DCOMMANDS.pwn"
#include "CMD/ADMIN.pwn"
#include "CMD/FACTION.pwn"
#include "CMD/PLAYER.pwn"

#include "FACTION/SACF.pwn"

#include "DATA/REPORT.pwn"
#include "DATA/ASK.pwn"

#include "DATA/SAPD_TASER.pwn"
#include "DATA/SAPD_SPIKE.pwn"

#include "DATA/DIALOG.pwn"

#include "CMD/ALIAS/ALIAS_ADMIN.pwn"
#include "CMD/ALIAS/ALIAS_PLAYER.pwn"
#include "CMD/ALIAS/ALIAS_BISNIS.pwn"
#include "CMD/ALIAS/ALIAS_HOUSE.pwn"
#include "CMD/ALIAS/ALIAS_PRIVATE_VEHICLE.pwn"

#include "DATA/FUNCTION.pwn"

//-----[ Discord Status ]-----	
function BotStatus()
{
    new statuz[256];
    format(statuz, sizeof(statuz), "%d/%d Players [ #GPRP ] GLORYPEACE ROLEPLAY", Iter_Count(Player), GetMaxPlayers());
	DCC_SetBotActivity(statuz);
}


forward LoadLunarSystem(playerid);
public LoadLunarSystem(playerid)
{
	format( File, sizeof( File ), "[AkunPlayer]/Stats/%s.ini", pData[playerid][pName]);
    if(dini_Exists(File))//Buat load data user(dikarenakan sudah ada datanya)
    {  
    	// WBR
        pData[playerid][pHead] = dini_Int( File,"Kepala");
        pData[playerid][pPerut] = dini_Int( File,"Perut");
        pData[playerid][pRHand] = dini_Int( File,"TanganKanan");
        pData[playerid][pLHand] = dini_Int( File,"TanganKiri");
        pData[playerid][pRFoot] = dini_Int( File,"KakiKanan");
        pData[playerid][pLFoot] = dini_Int( File,"KakiKiri");
        // ASK
        pData[playerid][pAskTime] = dini_Int( File, "AskTime");
        // SUSPECT
        pData[playerid][pSuspect] = dini_Int( File, "Suspected");
        pData[playerid][pSuspectTimer] = dini_Int( File, "GetLoc Timer");
        // PHONE
        pData[playerid][pUsePhone] = dini_Int( File, "Phone Status");
        // BOMB ROB BANK
        pData[playerid][pBomb] = dini_Int( File, "Patch Bomb");
        // REPAIRKIT
        pData[playerid][pRepairkit] = dini_Int( File, "Repairkit");
        // DUTY
        pData[playerid][pDutyHour] = dini_Int(File, "Waktu Duty");
        // DELAY ROB
        pData[playerid][pRobTime] = dini_Int(File, "Rob Delay");
        // RP BOOST
        pData[playerid][pBooster] = dini_Int(File, "Boost");
        pData[playerid][pBoostTime] = dini_Int(File, "Boost Time");
        pData[playerid][pAccent] = dini_Int(File, "Accent ID");
        //CLIPPER AMMO
        pData[playerid][pAmmoPistol] = dini_Int(File, "Clip Pistol");
        pData[playerid][pAmmoSG] = dini_Int(File, "Clip SG");
        pData[playerid][pAmmoSMG] = dini_Int(File, "Clip SMG");
        //REHABILITATION
        pData[playerid][pTdrug] = dini_Int(File, "TDrug");
        pData[playerid][pUseDrug] = dini_Int(File, "Use Drugs");
        pData[playerid][pStarterPack] = dini_Int(File, "StarterPack");
        pData[playerid][pBoombox] = dini_Int(File, "Boombox");
        pData[playerid][pCharStory] = dini_Int(File, "CharacterStory");
        pData[playerid][pWeaponSkill] = dini_Int(File, "Weapon SKill");
    }
    else //Buat user baru(Bikin file buat pemain baru dafar)
    {
    	dini_Create( File );
    	// WBR
        dini_IntSet(File, "Kepala", 100);
        dini_IntSet(File, "Perut", 100);
        dini_IntSet(File, "TanganKanan", 100);
        dini_IntSet(File, "TanganKiri", 100);
        dini_IntSet(File, "KakiKanan", 100);
        dini_IntSet(File, "KakiKiri", 100);
        // ASK
        dini_IntSet(File, "AskTime", 0);
        // Suspect
        dini_IntSet(File, "Suspected", 0);
        dini_IntSet(File, "GetLoc Timer", 0);
        dini_IntSet(File, "Phone Status", 0);
        // BOMB ROB BANK
        dini_IntSet(File, "Patch Bomb", 0);
        // REPAIRKIT
        dini_IntSet(File, "Repairkit", 0);
        // DUTY
        dini_IntSet(File, "Waktu Duty", 0);
        // ROB
        dini_IntSet(File, "Rob Delay", 0);
        // Roleplay Boost
        dini_IntSet(File, "Booost", 0);
        dini_IntSet(File, "Boost Time", 0);
        dini_IntSet(File, "Accent ID", 0);
        // Clipper Ammo
        dini_IntSet(File, "Clip Pistol", 0);
        dini_IntSet(File, "Clip SG", 0);
        dini_IntSet(File, "Clip SMG", 0);
        dini_IntSet(File, "TDrug", 0);
        dini_IntSet(File, "Use Drugs", 0);
        dini_IntSet(File, "StarterPack", 0);
        dini_IntSet(File, "Boombox", 0);
        dini_IntSet(File, "CharacterStory", 0);
        dini_IntSet(File, "Weapon Skill", 0);
        pData[playerid][pHead] = dini_Int( File,"Kepala");
        pData[playerid][pPerut] = dini_Int( File,"Perut");
        pData[playerid][pRHand] = dini_Int( File,"TanganKanan");
        pData[playerid][pLHand] = dini_Int( File,"TanganKiri");
        pData[playerid][pRFoot] = dini_Int( File,"KakiKanan");
        pData[playerid][pLFoot] = dini_Int( File,"KakiKiri");
        pData[playerid][pAskTime] = dini_Int( File, "AskTime");
        pData[playerid][pSuspect] = dini_Int( File, "Suspected");
        pData[playerid][pSuspectTimer] = dini_Int( File, "GetLoc Timer");
        pData[playerid][pUsePhone] = dini_Int( File, "Phone Status");
        pData[playerid][pBomb] = dini_Int( File, "Patch Bomb");
        pData[playerid][pRepairkit] = dini_Int( File, "Repairkit");
        pData[playerid][pDutyHour] = dini_Int(File, "Waktu Duty");
        pData[playerid][pRobTime] = dini_Int(File, "Rob Delay");
        pData[playerid][pBooster] = dini_Int(File, "Boost");
        pData[playerid][pBoostTime] = dini_Int(File, "Boost Time");
        pData[playerid][pAccent] = dini_Int(File, "Accent ID");
        pData[playerid][pAmmoPistol] = dini_Int(File, "Clip Pistol");
        pData[playerid][pAmmoSG] = dini_Int(File, "Clip SG");
        pData[playerid][pAmmoSMG] = dini_Int(File, "Clip SMG");
        pData[playerid][pTdrug] = dini_Int(File, "TDrug");
        pData[playerid][pUseDrug] = dini_Int(File, "Use Drugs");
        pData[playerid][pStarterPack] = dini_Int(File, "StarterPack");
        pData[playerid][pBoombox] = dini_Int(File, "Boombox");
        pData[playerid][pCharStory] = dini_Int(File, "CharacterStory");
        pData[playerid][pWeaponSkill] = dini_Int(File, "Weapon Skill");
    }
    pData[playerid][pMemberRob] = -1;
    pData[playerid][pRobMember] = 0;
    pData[playerid][pRobLeader] = -1;
    return 1;
}

// OnDiscordCommandPerformed removed with the unused discord-cmd command processor.

// Optional EVF2 extension callbacks: keep EVF's built-in behavior and use
// neutral return values when the gamemode has no custom handler for them.


// GeoLite's callback layer is chained to the EVF2 gamemode callback.
public GEOLITE_OnGameModeInit()
{
    return CallLocalFunction("EVF_OnGameModeInit", "");
}

public Archantum_OnGameModeInit()
{
    SetTimer("onlineTimer", 1000, true);
	SetTimer("BotStatus", 1000, true);
	
	//mysql_log(ALL);
	new MySQLOpt: option_id = mysql_init_options();

	mysql_set_option(option_id, AUTO_RECONNECT, true);

	g_SQL = mysql_connect(MYSQL_HOST, MYSQL_USER, MYSQL_PASSWORD, MYSQL_DATABASE, option_id);
	if (g_SQL == MYSQL_INVALID_HANDLE || mysql_errno(g_SQL) != 0)
	{
		print("MySQL connection failed. Server is shutting down.");
		SendRconCommand("exit");
		return 1;
	}
	print("MySQL connection is successful.");
	FactionCore_Load();
	FactionVehicle_Load();
	FactionPayroll_Init();
	FactionManagement_Init();
	FactionSkin_Init();

	mysql_tquery(g_SQL, "SELECT * FROM `server`", "LoadServer");
	mysql_tquery(g_SQL, "SELECT * FROM `doors`", "LoadDoors");
	mysql_tquery(g_SQL, "SELECT * FROM `familys`", "LoadFamilys");
	mysql_tquery(g_SQL, "SELECT * FROM `houses`", "LoadHouses");
	mysql_tquery(g_SQL, "SELECT * FROM `bisnis`", "LoadBisnis");
	mysql_tquery(g_SQL, "SELECT * FROM `lockers`", "LoadLockers");
	mysql_tquery(g_SQL, "SELECT * FROM `gstations`", "LoadGStations");
	mysql_tquery(g_SQL, "SELECT * FROM `atms`", "LoadATM");
	mysql_tquery(g_SQL, "SELECT * FROM `gates`", "LoadGates");
	mysql_tquery(g_SQL, "SELECT * FROM `vouchers`", "LoadVouchers");
	mysql_tquery(g_SQL, "SELECT * FROM `trees`", "LoadTrees");
	mysql_tquery(g_SQL, "SELECT * FROM `plants`", "LoadPlants");
	mysql_tquery(g_SQL, "SELECT * FROM `workshop`", "LoadWorkshop");
	mysql_tquery(g_SQL, "SELECT * FROM `dealer`", "LoadDealer");
	mysql_tquery(g_SQL, "SELECT * FROM `mappingingame`", "LoadMAPO");
	mysql_tquery(g_SQL, "SELECT * FROM `matext`", "LoadMatext");
	mysql_tquery(g_SQL, "SELECT * FROM `vendingmachine`", "LoadVending");
	mysql_tquery(g_SQL, "SELECT * FROM `speedcam`", "LoadSpeedcam");
	mysql_tquery(g_SQL, "SELECT * FROM `trashmaster`", "LoadTrash");
	mysql_tquery(g_SQL, "SELECT * FROM `actors`", "LoadActor");
	mysql_tquery(g_SQL, "SELECT * FROM `privatefarm`", "LoadPfarm");
	mysql_tquery(g_SQL, "SELECT * FROM `rental`", "LoadRental");
	mysql_tquery(g_SQL, "SELECT * FROM `garkot`", "LoadGarkot");
	mysql_tquery(g_SQL, "SELECT * FROM `sigenal`", "LoadSignal");
	mysql_tquery(g_SQL, "SELECT * FROM `jobprice`", "LoadJobPrice");
	mysql_tquery(g_SQL, "SELECT * FROM `npcfamily`", "LoadNpcfam");
	mysql_tquery(g_SQL, "SELECT * FROM `faction_vehpoint`", "LoadSvpoint");
	mysql_tquery(g_SQL, "SELECT * FROM `payphone`", "LoadPayphone");
	mysql_tquery(g_SQL, "SELECT * FROM `pedagang`", "LoadPedagang");
	mysql_tquery(g_SQL, "SELECT * FROM `911calls`", "Emergency_Load", "");
	mysql_tquery(g_SQL, "SELECT * FROM `bill`", "LoadBill");
	mysql_tquery(g_SQL, "SELECT * FROM `carstorage`", "VehicleInventoryLoaded");
	mysql_tquery(g_SQL, "SELECT * FROM `fire`", "Fire_Load");
	
	CreateTextDraw();
	CreateGetPizza();
	CreateServerPoint();
	CreateGetSimPoint();
	CreateReflenishPickup();
	CreatePaytollAreaid();
	LoadDiscordDCC();

	//JOB
	CreateJoinProductionPoint();
	CreateJoinMiner();
	CreateJoinDrugDealer();
	CreateJoinWeaponDealer();

	LoadTazerSAPD();
	RefreshTopTen();
	//SetupPlayerTable();
	
	new gm[32];
	format(gm, sizeof(gm), "%s", TEXT_GAMEMODE);
	SetGameModeText(gm);
	format(gm, sizeof(gm), "weburl %s", TEXT_WEBURL);
	SendRconCommand(gm);
	format(gm, sizeof(gm), "language %s", TEXT_LANGUAGE);
	SendRconCommand(gm);
	SendRconCommand("mapname San Andreas");
	ManualVehicleEngineAndLights();
	EnableStuntBonusForAll(0);
	AllowInteriorWeapons(1);
	DisableInteriorEnterExits();
	LimitPlayerMarkerRadius(15.0);
	SetNameTagDrawDistance(20.0);
	ShowNameTags(1);
	//DisableNameTagLOS();
	ShowPlayerMarkers(PLAYER_MARKERS_MODE_OFF);
	SetWorldTime(WorldTime);
	SetWeather(WorldWeather);
	BlockGarages(.text="NO ENTER");
	//Audio_SetPack("default_pack");
	
	MaleSkins = LoadModelSelectionMenu("maleskin.txt");
	FemaleSkins = LoadModelSelectionMenu("femaleskin.txt");
	VIPMaleSkins = LoadModelSelectionMenu("maleskin.txt");
	VIPFemaleSkins = LoadModelSelectionMenu("femaleskin.txt");
	SAPDMale = LoadModelSelectionMenu("sapdmale.txt");
	SAPDFemale = LoadModelSelectionMenu("sapdfemale.txt");
	SAPDWar = LoadModelSelectionMenu("sapdwar.txt");
	SAGSMale = LoadModelSelectionMenu("sagsmale.txt");
	SAGSFemale = LoadModelSelectionMenu("sagsfemale.txt");
	SAMDMale = LoadModelSelectionMenu("samdmale.txt");
	SAMDFemale = LoadModelSelectionMenu("samdfemale.txt");
	SANEWMale = LoadModelSelectionMenu("sanewmale.txt");
	SANEWFemale = LoadModelSelectionMenu("sanewfemale.txt");
	SACFMale = LoadModelSelectionMenu("sacfmale.txt");
	SACFFemale = LoadModelSelectionMenu("sacffemale.txt");
	toyslist = LoadModelSelectionMenu("toys.txt");
	viptoyslist = LoadModelSelectionMenu("viptoys.txt");
	vtoyslist = LoadModelSelectionMenu("vehicletoys.txt");
	
	new strings[258];
	
	CreateDynamicPickup(1239, 23, 1508.22, -2163.84, 13.69, -1);
	format(strings, sizeof(strings), "[Veh Insurance]\n{FFFFFF}/sellpv - sell vehicle\n/buyinsu - buy insurance\n/claimpv - claim insurance\n/unrentpv - unrent you rent vehicle");
	CreateDynamic3DTextLabel(strings, COLOR_LBLUE, 1508.22, -2163.84, 13.69, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Veh insurance
	
	CreateDynamicPickup(1239, 23, 1579.78, -1632.09, 13.38, -1);
	format(strings, sizeof(strings), "[PLATE MAKER]\n{FFFFFF}/createplate - create new plate to vehicle");
	CreateDynamic3DTextLabel(strings, COLOR_YELLOW, 1579.78, -1632.09, 13.38, 10.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Plate
	
	CreateDynamicPickup(1247, 23, 1529.44, -1683.79, 5.89, -1);
	format(strings, sizeof(strings), "[ARREST POINT]\n{FFFFFF}/arrest - arrest wanted player");

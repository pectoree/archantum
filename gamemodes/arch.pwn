//DISABLE WARNING UNTUK PAWN COMPILER 3.10.10



///


//===============================================================================================
#pragma warning disable 239, 214

#define SAMP_COMPAT
#include <open.mp>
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
#if PAWNCMD_VERSION != 197632
    #error Pawn.CMD include must be version 3.4.0 (197632).
#endif
#include <mSelection.inc>
#include <TimestampToDate.inc>
#define ENABLE_3D_TRYG_YSI_SUPPORT
#include <3DTryg.inc>
#include <streamer.inc>

// Declare optional EVF callback handlers before EVF2 installs its hook wrappers.
forward EVF_OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ);
forward EVF_OnPlayerEditDynamicObject(playerid, STREAMER_TAG_OBJECT: objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz);
forward EVF_OnPlayerUpdate(playerid);
forward EVF_OnPlayerStateChange(playerid, newstate, oldstate);
forward EVF_OnPlayerKeyStateChange(playerid, newkeys, oldkeys);
forward EVF_OnVehicleSpawn(vehicleid);

#include <EVF2.inc>
#include <YSI\y_timers>
#include <sscanf2.inc>
#include <yom_buttons.inc>

#include <geoiplite.inc>
#include <garageblock.inc>
#include <dini.inc>
#include <compat.inc>

// PreviewModelDialog hook callbacks are implemented by the gamemode callbacks below.
forward PDialog_OnGameModeInit();
forward PDialog_OnGameModeExit();
forward PDialog_OnPlayerConnect(playerid);
forward PDialog_OnPlayerDisconnect(playerid, reason);
forward PDialog_OnPlayerClickTextDraw(playerid, Text:clickedid);
#include <PreviewModelDialog>

//#include <nex-ac>

#include <discord-connector.inc>
public OnDiscordCommandPerformed(DCC_User:user, DCC_Channel:channel, cmdtext[], success)
{
  	if(success)
  	{
  		new username[DCC_USERNAME_SIZE], channelid[DCC_ID_SIZE];
  		DCC_GetUserName(user, username, sizeof(username));
  		DCC_GetChannelId(channel, channelid, sizeof(channelid));
		printf("[DCMD]: %s success using command '%s' in channel '%s'", username, cmdtext, channelid);
    }
    else
    {
    	new username[DCC_USERNAME_SIZE], channelid[DCC_ID_SIZE];
  		DCC_GetUserName(user, username, sizeof(username));
  		DCC_GetChannelId(channel, channelid, sizeof(channelid));
		printf("[DCMD WARNING]: %s using failed command '%s' in channel '%s'", username, cmdtext, channelid);
    }
    return 1;
}
#include <discord-cmd.inc>

#include <ui_showbar>
#include <ui_info_tombol>
#include <ui_showbox.inc>

forward FactionResto_ShowPublicMenu(playerid,factionid,targetid);
forward News_Request(playerid,action,const text[],targetid);
forward FactionProperty_OpenSale(actorid,targetid,propertytype,bool:staffmode);
forward FactionProperty_HandleDialog(playerid,dialogid,response,listitem,inputtext[]);

//-----[ Modular ]-----
// Forward declarations for module callbacks/functions implemented later in this translation unit.

#include "DEFINE.pwn"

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
	DIALOG_HELPTYPE,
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
	DIALOG_HELP_DESC_CATEGORY,
	DIALOG_HELP_DESC_COMMAND,
	DIALOG_HELP_DESC_DETAIL,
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
	DIALOG_BUY_ANTIDEPRESSANT,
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
	DIALOG_BARRICADE,
	DIALOG_STORAGE_SLOTS,
	DIALOG_STORAGE_ACTION,
	DIALOG_STORAGE_INVENTORY,
	DIALOG_STORAGE_AMOUNT,
	DIALOG_BACKPACK_MAIN,
	DIALOG_BACKPACK_WEAPONS,
	DIALOG_BACKPACK_WEAPON_ACTION,
	DIALOG_BACKPACK_MONEY,
	DIALOG_BACKPACK_MONEY_DEPOSIT,
	DIALOG_BACKPACK_MONEY_WITHDRAW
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
	WorldWeather = 24,
	WorldLastSyncHour = -1,
	WorldWeatherChangesToday,
	WorldWeatherLastChangeHour = -10,
	WorldWeatherDay = -1,
	WorldWeatherMonth = -1,
	WorldWeatherYear = -1;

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

new DutyTimer;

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
new MySQL: g_FishSQL;
new bool:FishRadarEnabled[MAX_PLAYERS];
new bool:FishRadarVisible[MAX_PLAYERS];
new bool:FishRadarCreated[MAX_PLAYERS];
new PlayerText:FishRadarText[MAX_PLAYERS];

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
	pBankCardExpiry,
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
	pStress,
	pStressElapsed,
	pStressCriticalSeconds,
	pStressEffectSeconds,
	pStressTimer,
	bool:pStressDizzyActive,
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
	pFactionDutyMinutes,
	pFactionArmor,
	pFactionArmorIssued,
	pFaction,
	pFactionType[12],
	pFactionRank,
	pFactionLead,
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
	pRadarIns,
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
	pHelpType,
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
	pDrugTestValue,
	pDrugTestTime,
	pHealthCertTime,
	pCriminalCertTime,
	pRehab,
	pRehabTime,
	EditingSIGNAL,
	bool:pSickIconShown,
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

stock bool:Faction_IsType(playerid,const type[])
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||pData[playerid][pFaction]<1) return false;
    if(pData[playerid][pFactionType][0]) return !strcmp(pData[playerid][pFactionType],type,true);
    switch(pData[playerid][pFaction])
    {
        case 1: return !strcmp(type,"PD",true);
        case 2: return !strcmp(type,"GOV",true);
        case 3: return !strcmp(type,"MD",true);
        case 4: return !strcmp(type,"NEWS",true);
        case 5: return !strcmp(type,"RESTO",true);
    }
    return false;
}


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
	SetTimer("onlineTimer", 1000, true);
	SetTimer("TDUpdates", 8000, true);
}
#include "DATA\COLOR.pwn"
#include "DISCORD\DFUNCTIONS.pwn"
#include "BUATAN\AREA.pwn"
#include "DATA\TEXTDRAW.pwn"

//---------[ Textdraw ]----------

// Info textdraw timer for hiding the textdraw
function InfoTD_MSG(playerid, ms_time, text[])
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

function InfoTD_Hide(playerid)
{
	SetPVarInt(playerid, "InfoTDshown", -1);
	PlayerTextDrawHide(playerid, InfoTD[playerid]);
}
#include "DATA\ANIMS.pwn"
#include "DATA\WEAPON_ATTH.pwn"
#include "DATA\TOYS.pwn"
#include "DATA\HELMET.pwn"
#include "DATA\SERVER.pwn"
#include "DATA\JOBPRICE.pwn"
#include "DATA\DOOR.pwn"
#include "DATA\FAMILY.pwn"
#include "DATA\HOUSE.pwn"
#include "DATA\BISNIS.pwn"
#include "DATA\GAS_STATION.pwn"
#include "DATA\DYNAMIC_LOCKER.pwn"
#include "BUATAN\WORKSHOP.pwn"

// Load shared functions before modules that call them.
forward SaveLunarSystem(playerid);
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

#include "DATA\SAPD_TASER.pwn"
#include "DATA\NATIVE.pwn"
#include "JOB\JOB_SWEEPER.pwn"
#include "JOB\JOB_BUS.pwn"
#include "JOB\JOB_FORKLIFT.pwn"
#include "DATA\VOUCHER.pwn"
#include "DATA\SALARY.pwn"
#include "FACTION\PAYCHECK.pwn"
#include "DATA\ATM.pwn"
#include "DATA\GATE.pwn"
#include "BUATAN\DEALER.pwn"
#include "BUATAN\RENTAL.pwn"
#include "DATA\PRIVATE_VEHICLE.pwn"
#include "DATA\ACTOR.pwn"
#include "BUATAN\VEHICLE_TOYS.pwn"
#include "DATA\HELP_DESCRIPTION.pwn"
#include "DATA\TEXTDRAWCLICK.pwn"
#include "DATA\STREAMER.pwn"
#include "DATA\SAPD_BARRICADE.pwn"

//#include "AUDIO.pwn"
//#include "ROBBERY.pwn"

//EVENT
#include "DATA\EVENT.pwn"

//ini adalah buatan
#include "BUATAN\GUDANG_PEDAGANG.pwn"
#include "BUATAN\GET_SIM.pwn"
#include "FACTION\SERVICES.pwn"
#include "BUATAN\ACCENT.pwn"
#include "BUATAN\MAPPING.pwn"
#include "BUATAN\VENDING_MACHINE.pwn"
#include "BUATAN\ROB_BANK.pwn"
#include "BUATAN\SPEEDCAM.pwn"
#include "BUATAN\PAJAK.pwn"
#include "BUATAN\BILLS.pwn"
#include "BUATAN\PHONEBOOK.pwn"
#include "BUATAN\GARKOT.pwn"
#include "BUATAN\SIGNAL.pwn"
#include "BUATAN\INVENTORY.pwn"
#include "BUATAN\PAYTOLL.pwn"
#include "BUATAN\BOOMBOX.pwn"
#include "BUATAN\MDC.pwn"
#include "BUATAN\NPC_FAMILY.pwn"
#include "BUATAN\FACTION_VEHICLE.pwn"
#include "BUATAN\911CALL.pwn"
#include "BUATAN\FACTION_CALL.pwn"
#include "BUATAN\PAYPHONE.pwn"
#include "BUATAN\DAMAGE_LOG.pwn"
#include "BUATAN\ADS_LOG.pwn"
#include "BUATAN\ANTI_CHEAT.pwn"
#include "BUATAN\UCP.pwn"
#include "BUATAN\BLACK_MARKET.pwn"
#include "BUATAN\STORAGE_VEHICLE.pwn"
#include "BUATAN\VEH_SHOWROOM.pwn"
#include "BUATAN\FIRE_SYSTEM.pwn"

//JOBS
#include "JOB\JOB_TAXI.pwn"
#include "JOB\JOB_MECH.pwn"
#include "JOB\JOB_LUMBER.pwn"
#include "JOB\JOB_MINER.pwn"
#include "JOB\JOB_PRODUCTION.pwn"
#include "JOB\JOB_TRUCKER.pwn"
#include "JOB\\JOB_FISH.pwn"
#include "JOB\\JOB_FISH_CENTER.pwn"
#include "JOB\\JOB_BOX_ITEM.pwn"
#include "DATA\\ITEM_STORAGE.pwn"
#include "JOB\JOB_FARMER.pwn"
#include "JOB\JOB_PIZZA.pwn"
#include "JOB\JOB_LAWN_MOWER.pwn"
#include "JOB\JOB_HAULING.pwn"
#include "JOB\JOB_SMUGGLER.pwn"
#include "JOB\JOB_TRASHMASTER.pwn"
#include "JOB\JOB_REFLENISH.pwn"
#include "JOB\JOB_BUTCHER.pwn"
#include "JOB\JOB_WEAPON_DEALER.pwn"
#include "JOB\JOB_PEMERAS_SUSU.pwn"
#include "BUATAN\PRIVATE_FARM.pwn"
#include "DATA\BACKPACK.pwn"

//#include "CMD\DISCORD.pwn"
#include "DISCORD\DCOMMANDS.pwn"
#include "CMD\ADMIN.pwn"
#include "DATA\INTERIOR.pwn"
#include "FACTION\CORE.pwn"
#include "FACTION\TABLES.pwn"
#include "FACTION\MD.pwn"
#include "FACTION\GARAGE.pwn"
#include "FACTION\RESTO.pwn"
#include "FACTION\PROPERTY.pwn"
#include "CMD\FACTION.pwn"
#include "CMD\PLAYER.pwn"
#include "FACTION\SACF.pwn"

#include "DATA\REPORT.pwn"
#include "DATA\ASK.pwn"

#include "DATA\SAPD_SPIKE.pwn"

#include "DATA\DIALOG.pwn"

#include "CMD\ALIAS\ALIAS_ADMIN.pwn"
#include "CMD\ALIAS\ALIAS_PLAYER.pwn"
#include "CMD\ALIAS\ALIAS_BISNIS.pwn"
#include "CMD\ALIAS\ALIAS_HOUSE.pwn"
#include "CMD\ALIAS\ALIAS_PRIVATE_VEHICLE.pwn"

#include "DATA\FUNCTION.pwn"
#include "DATA\STRESS.pwn"

// Discord activity updates are disabled on this build.
// Discord Connector v0.3.6-pre has a known Linux crash in DCC_SetBotActivity.
// Keep other Discord features enabled while avoiding this native call.

stock FishStorage_HandleQueryError(errorid, const error[], const callback[], const query[])
{
    printf("[FISH STORAGE SQL ERROR] #%d: %s | owner=%d callback=%s | query=%s",
        errorid, error, FishStorageTransactionOwner, callback, query);

    switch(FishStorageTransactionOwner)
    {
        case FISH_TXN_ITEM:
        {
            if(!strcmp(callback, "ItemStorage_OnCommitted", true))
                return ItemStorage_VerifyCommit(ItemStorageTxnPlayer);
            if(!strcmp(callback, "ItemStorage_OnRollback", true))
            {
                print("[ITEM STORAGE] ROLLBACK query failed; owner lock retained for safety.");
                return 1;
            }
            if(ItemStorageTxnPlayer >= 0 && ItemStorageTxnPlayer < MAX_PLAYERS)
                ItemStorage_AbortTransaction(ItemStorageTxnPlayer,
                    "Database gagal memproses storage. Transaksi dibatalkan.");
            else
                print("[ITEM STORAGE] Invalid transaction player; owner lock retained.");
            return 1;
        }
        case FISH_TXN_BP_DROP:
        {
            if(!strcmp(callback, "Backpack_OnDropCommitted", true))
                return Backpack_VerifyDropCommit(BackpackDropTxnPlayer);
            if(!strcmp(callback, "Backpack_OnDropRollback", true))
            {
                print("[BACKPACK] Drop ROLLBACK query failed; owner lock retained.");
                return 1;
            }
            Backpack_AbortDropTransaction(BackpackDropTxnPlayer,
                "Database gagal memproses Backpack. Transaksi dibatalkan.");
            return 1;
        }
        case FISH_TXN_BP_CLEAN:
        {
            if(!strcmp(callback, "Backpack_OnCleanupCommitted", true))
                return Backpack_VerifyCleanupCommit();
            if(!strcmp(callback, "Backpack_OnCleanupRollback", true))
            {
                print("[BACKPACK] Cleanup ROLLBACK query failed; owner lock retained.");
                return 1;
            }
            Backpack_CleanupAbort("Database gagal saat cleanup Backpack.");
            return 1;
        }
        case FISH_TXN_BP_WEAPON:
        {
            if(!strcmp(callback, "Backpack_OnWeaponCommitted", true))
                return Backpack_VerifyWeaponCommit(BackpackWeaponTxnPlayer);
            if(!strcmp(callback, "Backpack_OnWeaponRollback", true))
            {
                print("[BACKPACK] Weapon ROLLBACK query failed; owner lock retained.");
                return 1;
            }
            Backpack_WeaponAbort(BackpackWeaponTxnPlayer,
                "Database gagal memproses Weapon Storage. Transaksi dibatalkan.");
            return 1;
        }
        case FISH_TXN_BOX_CLAIM:
        {
            if(!strcmp(callback, "BoxItem_OnClaimCommitted", true))
                return BoxItem_VerifyClaimCommit(BoxItemClaimPlayer);
            if(!strcmp(callback, "BoxItem_OnClaimRollback", true))
            {
                print("[BOX ITEM] Claim ROLLBACK query failed; owner lock retained.");
                return 1;
            }
            if(BoxItemClaimPlayer >= 0 && BoxItemClaimPlayer < MAX_PLAYERS)
                BoxItem_AbortClaim(BoxItemClaimPlayer,
                    "Database gagal memproses klaim Box Item. Transaksi dibatalkan.");
            else
                print("[BOX ITEM] Claim owner invalid; owner lock retained.");
            return 1;
        }
        case FISH_TXN_BOX_INSURE:
        {
            if(!strcmp(callback, "BoxItem_OnInsuranceCommitted", true))
            {
                for(new index = 0; index < MAX_PRIVATE_VEHICLE; index++)
                    if(BoxItemInsurancePending[index])
                        return BoxItem_VerifyInsCommit(index);
                print("[BOX ITEM] Insurance commit owner context missing; lock retained.");
                return 1;
            }
            if(!strcmp(callback, "BoxItem_OnInsuranceRollback", true))
            {
                print("[BOX ITEM] Insurance ROLLBACK query failed; owner lock retained.");
                return 1;
            }
            for(new index = 0; index < MAX_PRIVATE_VEHICLE; index++)
            {
                if(BoxItemInsurancePending[index])
                    return BoxItem_InsuranceAbort(index,
                        "Database gagal memproses klaim asuransi kendaraan.");
            }
            print("[BOX ITEM] Insurance owner context missing; owner lock retained.");
            return 1;
        }
        case FISH_TXN_BOX_RENT:
        {
            if(!strcmp(callback, "BoxItem_OnRentalCommitted", true))
            {
                for(new index = 0; index < MAX_PRIVATE_VEHICLE; index++)
                    if(BoxItemRentalPending[index])
                        return BoxItem_VerifyRentCommit(index);
                print("[BOX ITEM] Rental commit owner context missing; lock retained.");
                return 1;
            }
            if(!strcmp(callback, "BoxItem_OnRentalRollback", true))
            {
                print("[BOX ITEM] Rental ROLLBACK query failed; owner lock retained.");
                return 1;
            }
            for(new index = 0; index < MAX_PRIVATE_VEHICLE; index++)
            {
                if(BoxItemRentalPending[index])
                    return BoxItem_RentalAbort(index,
                        "Database gagal memproses transfer rental kendaraan.");
            }
            print("[BOX ITEM] Rental owner context missing; owner lock retained.");
            return 1;
        }
        case FISH_TXN_TRUNK:
        {
            if(!strcmp(callback, "VehicleStorage_OnCommitted", true))
                return VehicleStorage_VerifyCommit(VehicleStorageTxnPlayer);
            if(!strcmp(callback, "VehicleStorage_OnRollback", true))
            {
                print("[TRUNK] ROLLBACK query failed; transaction owner lock retained.");
                return 1;
            }
            if(VehicleStorageTxnPlayer >= 0 && VehicleStorageTxnPlayer < MAX_PLAYERS)
                VehicleStorage_Abort(VehicleStorageTxnPlayer,
                    "Database gagal memproses transaksi bagasi. Item belum dipindahkan.");
            else
                print("[TRUNK] Invalid transaction player; owner lock retained.");
            return 1;
        }
    }

    print("[STORAGE TXN] Unknown transaction owner; refusing cross-system rollback.");
    return 1;
}

public OnQueryError(errorid, const error[], const callback[], const query[], MySQL:handle)
{
	if(handle == g_SQL)
	{
		if(!strcmp(callback, "Fish_OnCatchSaved", true))
		{
			if(FishStockPendingWrites > 0) FishStockPendingWrites--;
			printf("[FISH] Failed to save catch to database: #%d %s | %s", errorid, error, query);
			return 1;
		}
        if(!strcmp(callback, "ItemStorage_OnCommitVerified", true))
        {
            ItemStorageCommitVerifyBusy = false;
            printf("[ITEM STORAGE] Primary DB verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "Backpack_OnDropCommitVerified", true))
        {
            BackpackDropVerifyBusy = false;
            printf("[BACKPACK] Drop verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "Backpack_OnCleanupCommitVerified", true))
        {
            BackpackCleanupVerifyBusy = false;
            printf("[BACKPACK] Cleanup verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "Backpack_OnWeaponCommitVerified", true))
        {
            BackpackWeaponVerifyBusy = false;
            printf("[BACKPACK] Weapon verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "BoxItem_OnClaimCommitVerified", true))
        {
            if(BoxItemClaimPlayer >= 0 && BoxItemClaimPlayer < MAX_PLAYERS)
                BoxItemClaimVerifyBusy[BoxItemClaimPlayer] = false;
            printf("[BOX ITEM] Claim verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "BoxItem_OnInsCommitVerified", true))
        {
            for(new index = 0; index < MAX_PRIVATE_VEHICLE; index++)
                if(BoxItemInsurancePending[index])
                    BoxItemInsuranceVerifyBusy[index] = false;
            printf("[BOX ITEM] Insurance verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "BoxItem_OnRentCommitVerified", true))
        {
            for(new index = 0; index < MAX_PRIVATE_VEHICLE; index++)
                if(BoxItemRentalPending[index])
                    BoxItemRentalVerifyBusy[index] = false;
            printf("[BOX ITEM] Rental verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "VehTxn_OnCommitVerified", true))
        {
            VehicleStorageTxnVerifyBusy = false;
            printf("[TRUNK] Primary DB verification failed: #%d %s. Owner lock retained.", errorid, error);
            return 1;
        }
        if(!strcmp(callback, "FishSell_OnPayoutUpdated", true) ||
           !strcmp(callback, "FishSell_OnPayoutMarkerChecked", true))
        {
            printf("[FISH SELL] Payout query failed on primary SQL connection: #%d %s. Pending ledger remains for recovery.",
                errorid, error);
            return 1;
        }
        if(!strcmp(callback, "FishCenter_OnInfo", true) ||
           !strcmp(callback, "FishCenter_OnInfoDeposits", true))
        {
            printf("[FISH CENTER] Information query failed: #%d %s | %s", errorid, error, query);
            return 1;
        }
		if(!strcmp(callback, "FishCenter_OnCreateIdScan", true) ||
		   !strcmp(callback, "FishCenter_OnCreated", true))
		{
			FishCenterCreateBusy = false;
			if(IsPlayerConnected(FishCenterCreatePlayer))
				Error(FishCenterCreatePlayer, "Database gagal memproses pembuatan Fish Center. Periksa log server.");
			FishCenterCreatePlayer = INVALID_PLAYER_ID;
		}
		if(!strcmp(callback, "FishCenter_OnEdited", true) ||
		   !strcmp(callback, "FishCenter_OnDeleted", true) ||
		   !strcmp(callback, "BoxItem_OnCreated", true) ||
		   !strcmp(callback, "BoxItem_OnEdited", true) ||
		   !strcmp(callback, "BoxItem_OnDeleted", true) ||
		   !strcmp(callback, "BoxItem_OnGPSLoaded", true) ||
		   !strcmp(callback, "BoxItem_OnGPSSelected", true) ||
		   !strcmp(callback, "BoxItem_OnPlayerItems", true))
		{
			printf("[PUBLIC STORAGE SQL ERROR] #%d: %s | callback=%s | query=%s", errorid, error, callback, query);
		}
		return 1;
	}
	if(handle != g_FishSQL) return 1;

	printf("[FISH STORAGE SQL ERROR] #%d: %s | callback=%s | query=%s", errorid, error, callback, query);
    if(!strcmp(callback, "FishCargo_OnCommitted", true) ||
       !strcmp(callback, "FishCargo_OnRollback", true))
    {
        printf("[FISH CARGO] %s query error; reconciling ledger through a separate locking read.",
            callback);
        if(FishCargoTransactionBusy)
            FishCargo_CheckCommitLedger(FishCargoPendingPlayer, FishCargoPendingPlayerDbId);
        return 1;
    }
    if(!strcmp(callback, "FishSell_OnCommitted", true))
    {
        print("[FISH SELL] COMMIT query error; checking transaction ledger through a separate locking read.");
        if(FishSellTransactionBusy)
            FishSell_CheckCommitLedger(FishSellTransactionPlayer, FishSellTransactionDbId);
        return 1;
    }
    if(!strcmp(callback, "FishSell_OnRollback", true))
    {
        print("[FISH SELL] ROLLBACK query error; reconciling ledger through a separate locking read.");
        if(FishSellTransactionBusy)
            FishSell_CheckCommitLedger(FishSellTransactionPlayer, FishSellTransactionDbId);
        return 1;
    }
    if(!strcmp(callback, "FishSell_OnLedgerPaid", true))
    {
        print("[FISH SELL] PAID ledger update failed after payout stage; do not ROLLBACK. Keep transaction locked for reconciliation.");
        return 1;
    }
	if(!strcmp(callback, "BoxItem_OnClaimRollback", true))
	{
		print("[BOX ITEM] ROLLBACK query failed; transaction lock remains held for safety.");
		return 1;
	}
    if(!strcmp(callback, "FishCenter_OnDepositCommitted", true) ||
       !strcmp(callback, "FishCenter_OnWithdrawCommitted", true) ||
       !strcmp(callback, "FishCenter_OnRollback", true))
    {
        printf("[FISH CENTER] %s query error; reconciling ledger through a separate locking read.",
            callback);
        if(FishCenterTransactionBusy)
            FishCenter_CheckCommitLedger(FishCenterTransactionPlayer, FishCenterTransactionDbId);
        return 1;
    }
    if(FishSellTransactionBusy)
    {
        if(!mysql_tquery(g_FishSQL, "ROLLBACK", "FishSell_OnRollback", "dd",
            FishSellTransactionPlayer, FishSellTransactionDbId))
            print("[FISH SELL] Failed to enqueue ROLLBACK; transaction lock remains held for safety.");
        return 1;
    }
	if(FishCargoTransactionBusy)
	{
		if(!mysql_tquery(g_FishSQL, "ROLLBACK", "FishCargo_OnRollback", "dd",
			FishCargoPendingPlayer, FishCargoPendingPlayerDbId))
			print("[FISH CARGO] Failed to enqueue ROLLBACK; transaction lock remains held for safety.");
		return 1;
	}
	if(FishStorageTransactionBusy)
        return FishStorage_HandleQueryError(errorid, error, callback, query);
	if(FishCenterTransactionBusy)
	{
		FishCenterTransactionError = FC_TX_ERROR_DATABASE;
		if(!mysql_tquery(g_FishSQL, "ROLLBACK", "FishCenter_OnRollback", "dd",
			FishCenterTransactionPlayer, FishCenterTransactionDbId))
			print("[FISH CENTER] Failed to enqueue ROLLBACK; transaction lock remains held for safety.");
	}
	return 1;
}

public PDialog_OnGameModeInit()
{
	
	//mysql_log(ALL);
	new MySQLOpt: option_id = mysql_init_options();

	mysql_set_option(option_id, AUTO_RECONNECT, true);
	mysql_set_option(option_id, MULTI_STATEMENTS, true);

	g_SQL = mysql_connect(MYSQL_HOST, MYSQL_USER, MYSQL_PASSWORD, MYSQL_DATABASE, option_id);
	if (g_SQL == MYSQL_INVALID_HANDLE || mysql_errno(g_SQL) != 0)
	{
		print("MySQL connection failed. Server is shutting down.");
		SendRconCommand("exit");
		return 1;
	}
	print("MySQL connection is successful.");

	Interior_LoadInstances();

	// Dedicated serialized connection for Fish Center transactions.
	// Temporarily allow a second handle to the same database, then restore the global default.
	mysql_global_options(DUPLICATE_CONNECTIONS, true);
	new MySQLOpt: fish_option_id = mysql_init_options();
	mysql_set_option(fish_option_id, AUTO_RECONNECT, true);
	mysql_set_option(fish_option_id, POOL_SIZE, 0);
	g_FishSQL = mysql_connect(MYSQL_HOST, MYSQL_USER, MYSQL_PASSWORD, MYSQL_DATABASE, fish_option_id);
	mysql_global_options(DUPLICATE_CONNECTIONS, false);
	if(g_FishSQL == MYSQL_INVALID_HANDLE || mysql_errno(g_FishSQL) != 0)
	{
		print("[FISH CENTER] Dedicated MySQL connection failed. Fish Center transactions are unavailable.");
		g_FishSQL = MYSQL_INVALID_HANDLE;
	}
	else print("[FISH CENTER] Dedicated transaction connection is ready.");

    // Reconcile committed-but-unpaid Fish Sell transactions before enabling any fish transaction.
    FishTransactionRecovery_Start();

	// Load persistent Fishing and Box Item data only after database handles are ready.
	FishCenter_LoadPoint();
	FishPoint_LoadPoint();
	FishCenter_CleanupExpired();
	BoxItem_LoadLocations();
	BoxItem_CleanupExpired();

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
	mysql_tquery(g_SQL, "UPDATE faction_vehicles SET is_spawned=0, broke=IF(vehicle_health<=350.0,1,0), broke_at=IF(vehicle_health<=350.0,COALESCE(broke_at,NOW()),NULL) WHERE is_spawned=1");
	SetTimer("FactionGarage_RefreshWarn", 7170000, false);
	mysql_tquery(g_SQL, "SELECT * FROM `payphone`", "LoadPayphone");
	mysql_tquery(g_SQL, "SELECT * FROM `pedagang`", "LoadPedagang");
	mysql_tquery(g_SQL, "SELECT * FROM `911calls`", "Emergency_Load", "");
	mysql_tquery(g_SQL, "SELECT * FROM `bill` WHERE status=0", "LoadBill");
	SetTimer("LegacyBill_AutoPayTick",60000,true);
	LegacyBill_AutoPayTick();
	SetTimer("FactionCore_AutoPayTick",60000,true);
	FactionCore_AutoPayTick();
	FactionCore_LoadPoints();
	FactionGarage_LoadPoints();
	mysql_tquery(g_SQL, "SELECT * FROM `carstorage`", "VehicleInventoryLoaded");
	mysql_tquery(g_SQL, "SELECT * FROM `fire`", "Fire_Load");
	
	CreateTextDraw();
	CreateGetPizza();
	CreateServerPoint();
	// Driving School office pickup replaced by faction Services.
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
	CreateDynamic3DTextLabel(strings, COLOR_BLUE, 1529.44, -1683.79, 5.89, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // arrest
	
	CreateDynamicPickup(1240, 23, 1176.40, -1308.37, 13.96, -1);
	format(strings, sizeof(strings), "[Hospital]\n{FFFFFF}/dropinjured");
	CreateDynamic3DTextLabel(strings, COLOR_PINK, 1176.40, -1308.37, 13.96, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // hospital
	
	CreateDynamicPickup(1239, 23, -982.49, 1448.46, 1340.62, -1);
	format(strings, sizeof(strings), "[BANK]\n{FFFFFF}/newrek - create new rekening");
	CreateDynamic3DTextLabel(strings, COLOR_LBLUE, -982.49, 1448.46, 1340.62, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // bank
	
	CreateDynamicPickup(1239, 23, -983.95, 1448.46, 1340.62, -1);
	format(strings, sizeof(strings), "[BANK]\n{FFFFFF}/bank - access rekening");
	CreateDynamic3DTextLabel(strings, COLOR_LBLUE, -983.95, 1448.46, 1340.62, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // bank
	
	CreateDynamicPickup(1239, 23, 2360.01, -284.87, 1303.75, -1);
	format(strings, sizeof(strings), "[IKLAN]\n{FFFFFF}/ads - public ads");
	CreateDynamic3DTextLabel(strings, COLOR_ORANGE2, 2360.01, -284.87, 1303.75, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // iklan

	CreateDynamicPickup(1239, 23, 250.3115,118.5369,1003.2188, -1);
	format(strings, sizeof(strings), "[Truck License]\n{FFFFFF}/newtrucklic - create new license");
	CreateDynamic3DTextLabel(strings, COLOR_BLUE, 250.3115,118.5369,1003.2188, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // truck Lic

	CreateDynamicPickup(1239, 23, 242.1874,118.5328,1003.2188, -1);
	format(strings, sizeof(strings), "[Lumber Jack License]\n{FFFFFF}/newlumberlic - create new license");
	CreateDynamic3DTextLabel(strings, COLOR_BLUE, 242.1874,118.5328,1003.2188, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Lumber Lic
	
	//MDC POLICE DEPARTEMENT
	CreateDynamicPickup(1239, 23, 234.44, 111.30, 1003.22, -1);
	format(strings, sizeof(strings), "[MDC]\n{FFFFFF}/pmdc - for check mdc information");
	CreateDynamic3DTextLabel(strings, COLOR_YELLOW, 234.44, 111.30, 1003.22, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Police MDC

	//MDC POLICE DEPARTEMENT
	CreateDynamicPickup(1239, 23, 1161.97, -1325.55, -35.40, -1, 4);
	format(strings, sizeof(strings), "[MDC]\n{FFFFFF}/emdc - for check mdc information");
	CreateDynamic3DTextLabel(strings, COLOR_YELLOW, 1161.97, -1325.55, -35.40, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Repairkit
	
	//MEKANIK CITY
	CreateDynamicPickup(1239, 23, -103.02, -1563.78, 2.69, -1);
	format(strings, sizeof(strings), "[REPAIRKIT MAKER]\n{FFFFFF}/createrkit - for create repairkit");
	CreateDynamic3DTextLabel(strings, COLOR_YELLOW, -103.02, -1563.78, 2.69, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Repairkit

	//Modshop
	CreateDynamicPickup(1274, 23, -98.76, -1567.80, 2.6931, -1);
	format(strings, sizeof(strings), "[MODSHOP POINT]\n{FFFFFF}/buyvtoys - to buy vehicle toys");
	CreateDynamic3DTextLabel(strings, COLOR_YELLOW, -98.76, -1567.80, 2.69, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Modshop

	CreateDynamicPickup(1239, 23, 2206.36, -63.64, 26.48, -1);
	format(strings, sizeof(strings), "[REHABILITATION POINT]\n{FFFFFF}/rehab - to provide a period of rehabilitation");
	CreateDynamic3DTextLabel(strings, COLOR_YELLOW, 2206.36, -63.64, 26.48, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Rehabilitation

	//THROW GARBAGE
	CreateDynamicPickup(1239, 23, 2436.29, -2113.88, 13.54, -1);
	format(strings, sizeof(strings), "[GARBAGE DUMP]\n{FFFFFF}/throwgarbage - to take out the trash");
	CreateDynamic3DTextLabel(strings, COLOR_GREEN, 2436.29, -2113.88, 13.54+0.2, 10.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // ID Card

	//Rob Bank Object
	RobBankObject[1] = CreateDynamicObject(2634, -990.080994, 1468.404053, 1332.555054, 0.000000, 0.000000, 90.000000);

	SAGSLobbyBtn[0] = CreateButton(1388.987670, -25.291969, 1001.358520, 180.000000);
	SAGSLobbyBtn[1] = CreateButton(1391.275756, -25.481920, 1001.358520, 0.000000);
	SAGSLobbyDoor = CreateDynamicObject(1569, 1389.375000, -25.387500, 999.978210, 0.000000, 0.000000, 0.000000, -1, -1, -1, 300.00, 300.00);
	
	SAPDLobbyBtn[0] = CreateButton(252.95264, 107.67332, 1004.00909, 264.79898);
	SAPDLobbyBtn[1] = CreateButton(253.43437, 110.62970, 1003.92737, 91.00000);
	SAPDLobbyDoor[0] = CreateDynamicObject(1569, 253.10965, 107.61060, 1002.21368,   0.00000, 0.00000, 91.00000);
	SAPDLobbyDoor[1] = CreateDynamicObject(1569, 253.12556, 110.49657, 1002.21460,   0.00000, 0.00000, -91.00000);

	SAPDLobbyBtn[2] = CreateButton(239.82739, 116.12640, 1004.00238, 91.00000);
	SAPDLobbyBtn[3] = CreateButton(238.75888, 116.12949, 1003.94086, 185.00000);
	SAPDLobbyDoor[2] = CreateDynamicObject(1569, 239.69435, 116.15908, 1002.21411,   0.00000, 0.00000, 91.00000);
	SAPDLobbyDoor[3] = CreateDynamicObject(1569, 239.64050, 119.08750, 1002.21332,   0.00000, 0.00000, 270.00000);
	
	//Family Button
	LLFLobbyBtn[0] = CreateButton(-2119.90039, 655.96808, 1062.39954, 184.67528);
	LLFLobbyBtn[1] = CreateButton(-2119.18481, 657.88519, 1062.39954, 90.00000);
	LLFLobbyDoor = CreateDynamicObject(1569, -2119.21509, 657.54187, 1060.73560,   0.00000, 0.00000, -90.00000);
	
	//TOL LV
	tolgate[0] = CreateDynamicObject(968, 1807.947021, 821.503417, 10.610667, 0.000000, 89.899971, 0.000000, -1, -1, -1, 200.00, 200.00); //TOLL LV1 23
	tolgate[1] = CreateDynamicObject(968, 1805.447753, 821.524658, 10.560406, 0.000000, -90.299957, -0.000000, -1, -1, -1, 200.00, 200.00); //TOL LV2 25
	tolgate[2] = CreateDynamicObject(968, 1788.649291, 803.113159, 10.900191, 0.000000, 90.299942, -0.099992, -1, -1, -1, 200.00, 200.00); //TOLL LV3 28
	tolgate[3] = CreateDynamicObject(968, 1787.745727, 803.114807, 10.881714, 0.000000, -90.299926, 0.000000, -1, -1, -1, 200.00, 200.00); //TOLL LV4 29

	//TOL FLINT
	tolgate[4] = CreateDynamicObject(968, 41.159236, -1526.555419, 5.092908, 0.000000, 89.999961, 80.200096, -1, -1, -1, 200.00, 200.00); //TOLL FLINT1 92
	tolgate[5] = CreateDynamicObject(968, 65.120658, -1536.429077, 4.809195, 0.000000, -90.199958, 82.400070, -1, -1, -1, 200.00, 200.00); //TOLL FLINT2 91

	//TOL RED BRIDGE
	tolgate[6] = CreateDynamicObject(968, -165.864074, 374.415924, 11.875398, 0.000000, -89.999954, 163.700042, -1, -1, -1, 200.00, 200.00); //TOLL RED BRIDGE1 112
	tolgate[7] = CreateDynamicObject(968, -172.951614, 349.509979, 11.878129, 0.000000, -89.999961, -15.499999, -1, -1, -1, 200.00, 200.00); //TOLL RED BRIDGE2 109

	//TOL GREY BRIDGE
	tolgate[8] = CreateDynamicObject(968, 509.552917, 488.096923, 18.707580, 0.000000, -89.800018, -144.800003, -1, -1, -1, 200.00, 200.00); //TOLL GREY BRIDGE 122
	tolgate[9] = CreateDynamicObject(968, 524.426269, 467.211395, 18.679878, 0.000000, -89.800010, 35.199996, -1, -1, -1, 200.00, 200.00); //TOLL GREY BRIDGE 121

	//Sidejob Vehicle
	AddSweeperVehicle();
	AddBusVehicle();
	AddForVehicle();
	AddTruckerVehicle();
	AddPizzaVehicle();
	AddTaxiVehicle();
	AddRumputVehicle();
	AddTrashVehicle();
	AddvehShowroom();

	/*new vehtext[128];
	SRV[0] = AddStaticVehicleEx(481, 1782.8107, -1789.0009, 13.4394, 270.4302, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[0]), FormatMoney(GetVehicleCost(481)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[0], 0);
	
	SRV[1] = AddStaticVehicleEx(509, 1783.0245, -1791.1428, 13.3071, 273.1105, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[1]), FormatMoney(GetVehicleCost(509)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[1], 0);
	
	SRV[2] = AddStaticVehicleEx(510, 1783.1400, -1793.4265, 13.4333, 270.4050, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[2]), FormatMoney(GetVehicleCost(510)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[2], 0);
	
	SRV[3] = AddStaticVehicleEx(463, 1771.0209, -1787.5016, 13.3307, 270.3632, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[3]), FormatMoney(GetVehicleCost(463)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[3], 0);
	
	SRV[4] = AddStaticVehicleEx(521, 1779.4094, -1797.8444, 13.3432, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[4]), FormatMoney(GetVehicleCost(521)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[4], 0);
	
	SRV[5] = AddStaticVehicleEx(461, 1776.8307, -1797.8292, 13.3249, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[5]), FormatMoney(GetVehicleCost(461)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[5], 0);
	
	SRV[6] = AddStaticVehicleEx(581, 1774.1938, -1797.7860, 13.3410, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[6]), FormatMoney(GetVehicleCost(581)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[6], 0);
	
	SRV[7] = AddStaticVehicleEx(468, 1770.8420, -1795.0306, 13.4695, 268.9327, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[7]), FormatMoney(GetVehicleCost(468)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[7], 0);
	
	SRV[8] = AddStaticVehicleEx(586, 1771.0509, -1791.2056, 13.3481, 271.8937, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[8]), FormatMoney(GetVehicleCost(586)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[8], 0);
	
	SRV[9] = AddStaticVehicleEx(462, 1783.1074, -1796.4341, 13.3418, 272.3698, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[9]), FormatMoney(GetVehicleCost(462)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[9], 0);
	
	SRV[10] = AddStaticVehicleEx(562, 1780.6313, -1746.7004, 13.4339, 272.3674, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[10]), FormatMoney(GetVehicleCost(562)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[10], 0);
	
	SRV[11] = AddStaticVehicleEx(559, 1780.5088, -1751.0884, 13.4335, 269.1176, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[11]), FormatMoney(GetVehicleCost(559)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[11], 0);
	
	SRV[12] = AddStaticVehicleEx(558, 1780.4934, -1755.6046, 13.3330, 270.1825, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[12]), FormatMoney(GetVehicleCost(558)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[12], 0);
	
	SRV[13] = AddStaticVehicleEx(560, 1780.3639, -1760.2197, 13.3498, 269.5254, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[13]), FormatMoney(GetVehicleCost(560)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[13], 0);
	
	SRV[14] = AddStaticVehicleEx(534, 1780.1563, -1765.0363, 13.5380, 269.2734, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[14]), FormatMoney(GetVehicleCost(534)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[14], 0);
	
	SRV[15] = AddStaticVehicleEx(535, 1780.0767, -1769.8610, 13.4390, 270.8372, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[15]), FormatMoney(GetVehicleCost(535)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[15], 0);
	
	SRV[16] = AddStaticVehicleEx(561, 1780.2644, -1775.0776, 13.5963, 270.4830, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[16]), FormatMoney(GetVehicleCost(561)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[16], 0);
	
	SRV[17] = AddStaticVehicleEx(565, 1780.2485, -1780.0298, 13.5388, 268.5630, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[17]), FormatMoney(GetVehicleCost(565)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[17], 0);
	
	SRV[18] = AddStaticVehicleEx(536, 1777.2966, -1792.3629, 13.4448, 266.4421, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[18]), FormatMoney(GetVehicleCost(536)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[18], 0);
	
	SRV[19] = AddStaticVehicleEx(567, 1777.0505, -1787.6537, 13.5397, 269.1854, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[19]), FormatMoney(GetVehicleCost(567)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[19], 0);
	
	SRV[20] = AddStaticVehicleEx(575, 1773.6133, -1746.8940, 13.4415, 267.7987, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[20]), FormatMoney(GetVehicleCost(575)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[20], 0);
	
	SRV[21] = AddStaticVehicleEx(576, 1773.8724, -1751.1239, 13.3463, 269.8656, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[21]), FormatMoney(GetVehicleCost(576)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[21], 0);
	
	SRV[22] = AddStaticVehicleEx(603, 1773.4714, -1755.6996, 13.5358, 269.4989, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[22]), FormatMoney(GetVehicleCost(603)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[22], 0);
	
	SRV[23] = AddStaticVehicleEx(421, 1773.2870, -1760.1803, 13.6587, 268.1767, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[23]), FormatMoney(GetVehicleCost(421)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[23], 0);
	
	SRV[24] = AddStaticVehicleEx(602, 1773.1527, -1765.1130, 13.5350, 269.3487, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[24]), FormatMoney(GetVehicleCost(602)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[24], 0);
	
	SRV[25] = AddStaticVehicleEx(424, 1763.0251, -1747.0309, 13.4563, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[25]), FormatMoney(GetVehicleCost(424)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[25], 0);
	
	SRV[26] = AddStaticVehicleEx(545, 1767.9030, -1747.1432, 13.6429, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[26]), FormatMoney(GetVehicleCost(545)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[26], 0);
	
	SRV[27] = AddStaticVehicleEx(470, 1763.0076, -1752.5802, 13.5407, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[27]), FormatMoney(GetVehicleCost(470)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[27], 0);
	
	SRV[28] = AddStaticVehicleEx(405, 1767.8601, -1752.9895, 13.6361, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[28]), FormatMoney(GetVehicleCost(405)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[28], 0);
	
	SRV[29] = AddStaticVehicleEx(445, 1762.8158, -1758.9573, 13.6367, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[29]), FormatMoney(GetVehicleCost(445)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[29], 0);
	
	SRV[30] = AddStaticVehicleEx(579, 1767.6091, -1759.2477, 13.6316, 0.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[30]), FormatMoney(GetVehicleCost(579)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[30], 0);
	
	SRV[31] = AddStaticVehicleEx(507, 1765.8990, -1765.1198, 13.6521, 270.5802, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"LG_E"%s", GetVehicleName(SRV[31]), FormatMoney(GetVehicleCost(507)));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, SRV[31], 0);

	VSRV[0] = AddStaticVehicleEx(522, 1764.1200, -1767.0721, 19.0150, 267.2831, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[0]), GetVipVehicleCost(522));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[0], 0);
	
	VSRV[1] = AddStaticVehicleEx(411, 1764.5015, -1763.0033, 19.1138, 269.4697, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[1]), GetVipVehicleCost(411));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[1], 0);
	
	VSRV[2] = AddStaticVehicleEx(451, 1764.4136, -1757.9407, 18.9155, 270.6092, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[2]), GetVipVehicleCost(451));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[2], 0);
	
	VSRV[3] = AddStaticVehicleEx(415, 1764.8381, -1752.6050, 19.2127, 269.6837, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[3]), GetVipVehicleCost(415));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[3], 0);
	
	VSRV[4] = AddStaticVehicleEx(402, 1765.0895, -1747.2574, 19.1356, 268.8522, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[4]), GetVipVehicleCost(402));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[4], 0);
	
	VSRV[5] = AddStaticVehicleEx(541, 1775.5743, -1763.1888, 18.9185, 269.6231, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[5]), GetVipVehicleCost(541));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[5], 0);
	
	VSRV[6] = AddStaticVehicleEx(429, 1775.4403, -1757.9485, 18.9151, 268.5131, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[6]), GetVipVehicleCost(429));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[6], 0);
	
	VSRV[7] = AddStaticVehicleEx(506, 1775.5327, -1752.8689, 19.1126, 269.4091, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[7]), GetVipVehicleCost(506));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[7], 0);
	
	VSRV[8] = AddStaticVehicleEx(494, 1773.2062, -1789.9043, 19.1187, -91.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[8]), GetVipVehicleCost(494));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[8], 0);
	
	VSRV[9] = AddStaticVehicleEx(502, 1773.0939, -1784.8964, 19.2225, 268.5928, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[9]), GetVipVehicleCost(502));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[9], 0);
	
	VSRV[10] = AddStaticVehicleEx(503, 1773.3008, -1780.1669, 19.1467, -91.0000, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[10]), GetVipVehicleCost(503));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[10], 0);
	
	VSRV[11] = AddStaticVehicleEx(409, 1774.4655, -1795.3044, 19.2847, 270.3382, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[11]), GetVipVehicleCost(409));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[11], 0);
	
	VSRV[12] = AddStaticVehicleEx(477, 1775.4735, -1747.1354, 19.1130, 269.5970, 0, 0, 100);
	format(vehtext, sizeof(vehtext), "%s\n"YELLOW_E"%d Coin", GetVehicleName(VSRV[12]), GetVipVehicleCost(477));
	CreateDynamic3DTextLabel(vehtext, COLOR_WHITE, 1782.8107, -1789.0009, 13.4394, 3.0, INVALID_PLAYER_ID, VSRV[12], 0);*/
	
	/*CreateDynamicObject(19305, 1388.987670, -25.291969, 1001.358520, 0.000000, 0.000000, 180.000000, -1, -1, -1, 300.00, 300.00); 
	CreateDynamicObject(19305, 1391.275756, -25.481920, 1001.358520, 0.000000, 0.000000, 0.000000, -1, -1, -1, 300.00, 300.00);
    SAGSLobbyKey[0] = CreateKeypadEx(1388.987670, -25.291969, 1001.358520, "1234");
    SAGSLobbyKey[1] = CreateKeypadEx(1391.275756, -25.481920, 1001.358520, "1234");
	SAGSLobbyDoor = CreateDynamicObject(1569, 1389.375000, -25.387500, 999.978210, 0.000000, 0.000000, 0.000000, -1, -1, -1, 300.00, 300.00);*/
	
	/*CreateButton(Float:x, Float:y, Float:z, text[],
	world = 0, interior = 0, Float:areasize = 1.0, label = 0,
	labeltext[] = "", labelcolour = 0xFFFF00FF, Float:streamdist = BTN_DEFAULT_STREAMDIST, testlos = true)
	
	
	SAGSLobbyBtn[0] = CreateButton(1388.987670, -25.291969, 1001.358520, "SAGS Lobby", 0, 0, 1.0, 0, "No", 0xFFFF00FF, BTN_DEFAULT_STREAMDIST, true);
    SAGSLobbyBtn[1] = CreateButton(1391.275756, -25.481920, 1001.358520, "SAGS Lobby", 0,  0, 1.0, 0, "No", 0xFFFF00FF, BTN_DEFAULT_STREAMDIST, true);

	SAGSLobbyDoor = CreateDoor(1569, SAGSLobbyBtn,
		1389.375000, -25.387500, 999.978210, 0.00000, 0.00000, 0.00000,
		1387.9232, -25.3887, 999.9782, 0.00000, 0.00000, 0.00000,
		.movespeed = 1.0, .closedelay = 3000, .maxbuttons = 2, .movesound = 1186, .stopsound = 1186, .worldid = 0, .interiorid = 0, .initstate = DR_STATE_CLOSED);
	*/

	new DCC_Embed:logss;
	new y, m, d, timestamp[200];
	getdate(y, m , d);
	format(timestamp, sizeof(timestamp), "%02i%02i%02i", y, m, d);
	logss = DCC_CreateEmbed("ARCHANTUM ROLEPLAY");
	DCC_SetEmbedTitle(logss, "ARCHANTUM ROLEPLAY");
	DCC_SetEmbedTimestamp(logss, timestamp);
	DCC_SetEmbedColor(logss, 0xff0000);
	DCC_SetEmbedImage(logss, "https://media.discordapp.net/attachments/1103652799159468042/1104419905887023176/20230505_074117.png");
	DCC_SetEmbedThumbnail(logss, "https://media.discordapp.net/attachments/1103652799159468042/1104419905887023176/20230505_074117.png");
	DCC_SetEmbedFooter(logss, "ARCHANTUM ROLEPLAY", "");
	new stroi[5000];
	format(stroi, sizeof(stroi), "SERVER MENGGUDARA\n@everyone");
	DCC_AddEmbedField(logss, "SERVER STATUS:", stroi, true);
	DCC_SendChannelEmbedMessage(g_Discord_Information, logss);
	
	printf("[Object] Number of Dynamic objects loaded: %d", CountDynamicObjects());

	return 1;
}

public PDialog_OnGameModeExit()
{
	new count = 0, count1 = 0;
	foreach(new gsid : GStation)
	{
		if(Iter_Contains(GStation, gsid))
		{
			count++;
			GStation_Save(gsid);
		}
	}
	printf("[Gas Station] Number of Saved: %d", count);
	
	foreach(new pid : Plants)
	{
		if(Iter_Contains(Plants, pid))
		{
			count1++;
			Plant_Save(pid);
		}
	}
	printf("[Farmer Plant] Number of Saved: %d", count1);
	for (new i = 0, j = GetPlayerPoolSize(); i <= j; i++) 
	{
		if (IsPlayerConnected(i))
		{
			OnPlayerDisconnect(i, 1);
		}
	}
	UnloadTazerSAPD();
	//Audio_DestroyTCPServer();
	if(g_FishSQL != MYSQL_INVALID_HANDLE) mysql_close(g_FishSQL);
	mysql_close(g_SQL);
	return 1;
}

function SAGSLobbyDoorClose()
{
	MoveDynamicObject(SAGSLobbyDoor, 1389.375000, -25.387500, 999.978210, 3);
	return 1;
}

function SAPDLobbyDoorClose()
{
	MoveDynamicObject(SAPDLobbyDoor[0], 253.10965, 107.61060, 1002.21368, 3);
	MoveDynamicObject(SAPDLobbyDoor[1], 253.12556, 110.49657, 1002.21460, 3);
	MoveDynamicObject(SAPDLobbyDoor[2], 239.69435, 116.15908, 1002.21411, 3);
	MoveDynamicObject(SAPDLobbyDoor[3], 239.64050, 119.08750, 1002.21332, 3);
	return 1;
}

function LLFLobbyDoorClose()
{
	MoveDynamicObject(LLFLobbyDoor, -2119.21509, 657.54187, 1060.73560, 3);
	return 1;
}

public OnPlayerPressButton(playerid, buttonid)
{
	if(buttonid == SAGSLobbyBtn[0] || buttonid == SAGSLobbyBtn[1])
	{
	    if(Faction_IsType(playerid,"GOV"))
	    {
	        MoveDynamicObject(SAGSLobbyDoor, 1387.9232, -25.3887, 999.9782, 3);
			SetTimer("SAGSLobbyDoorClose", 5000, 0);
	    }
		else
	    {
	        Error(playerid, "Akses ditolak.");
			return 1;
		}
	}
	if(buttonid == SAPDLobbyBtn[0] || buttonid == SAPDLobbyBtn[1])
	{
		if(Faction_IsType(playerid,"PD"))
		{
			MoveDynamicObject(SAPDLobbyDoor[0], 253.14204, 106.60210, 1002.21368, 3);
			MoveDynamicObject(SAPDLobbyDoor[1], 253.24377, 111.94370, 1002.21460, 3);
			SetTimer("SAPDLobbyDoorClose", 5000, 0);
		}
		else
	    {
	        Error(playerid, "Akses ditolak.");
			return 1;
		}
	}
	if(buttonid == SAPDLobbyBtn[2] || buttonid == SAPDLobbyBtn[3])
	{
		if(pData[playerid][pFaction] == 1)
		{
			MoveDynamicObject(SAPDLobbyDoor[2], 239.52385, 114.75534, 1002.21411, 3);
			MoveDynamicObject(SAPDLobbyDoor[3], 239.71977, 120.21591, 1002.21332, 3);
			SetTimer("SAPDLobbyDoorClose", 5000, 0);
		}
		else
	    {
	        Error(playerid, "Akses ditolak.");
			return 1;
		}
	}
	if(buttonid == LLFLobbyBtn[0] || buttonid == LLFLobbyBtn[1])
	{
		if(pData[playerid][pFamily] == 0)
		{
			MoveDynamicObject(LLFLobbyDoor, -2119.27148, 656.04028, 1060.73560, 3);
			SetTimer("LLFLobbyDoorClose", 5000, 0);
		}
		else
		{
			Error(playerid, "Akses ditolak.");
			return 1;
		}
	}
	return 1;
}

public OnPlayerEnterVehicle(playerid, vehicleid, ispassenger)
{
	if(!ispassenger)
	{
		if(IsSAPDCar(vehicleid))
        {
        	if(!Faction_IsType(playerid,"PD"))
        	{
	            RemovePlayerFromVehicle(playerid);
	            new Float:slx, Float:sly, Float:slz;
	            GetPlayerPos(playerid, slx, sly, slz);
	            SetPlayerPos(playerid, slx, sly, slz);
	            Error(playerid, "Kamu bukan anggota fraksi SAPD!");
	   		}
        }
		if(IsSAGSCar(vehicleid))
        {
        	if(!Faction_IsType(playerid,"GOV"))
        	{
	            RemovePlayerFromVehicle(playerid);
	            new Float:slx, Float:sly, Float:slz;
	            GetPlayerPos(playerid, slx, sly, slz);
	            SetPlayerPos(playerid, slx, sly, slz);
	            Error(playerid, "Kamu bukan anggota fraksi SAGS!");
	   		}
        }
		if(IsSAMDCar(vehicleid))
        {
        	if(!Faction_IsType(playerid,"MD"))
        	{
	            RemovePlayerFromVehicle(playerid);
	            new Float:slx, Float:sly, Float:slz;
	            GetPlayerPos(playerid, slx, sly, slz);
	            SetPlayerPos(playerid, slx, sly, slz);
	            Error(playerid, "Kamu bukan anggota fraksi SAMD!");
	   		}
        }
		if(IsSANACar(vehicleid))
        {
        	if(!Faction_IsType(playerid,"NEWS"))
        	{
	            RemovePlayerFromVehicle(playerid);
	            new Float:slx, Float:sly, Float:slz;
	            GetPlayerPos(playerid, slx, sly, slz);
	            SetPlayerPos(playerid, slx, sly, slz);
	            Error(playerid, "Kamu bukan anggota fraksi SANA!");
	   		}
        }
		if(IsDRIVESIMCar(vehicleid))
		{
		    if(pData[playerid][pGetSIM] != 1)
			{
			    RemovePlayerFromVehicle(playerid);
			    new Float:slx, Float:sly, Float:slz;
				GetPlayerPos(playerid, slx, sly, slz);
				SetPlayerPos(playerid, slx, sly, slz);
			    Error(playerid, "Kamu tidak memiliki izin!");
			}
		}
		if(IsShowroomCar(vehicleid))
		{
		    if(pData[playerid][pFaction] != 6)
			{
			    RemovePlayerFromVehicle(playerid);
			    new Float:slx, Float:sly, Float:slz;
				GetPlayerPos(playerid, slx, sly, slz);
				SetPlayerPos(playerid, slx, sly, slz);
			    Error(playerid, "Kamu tidak memiliki izin!");
			}
		}
		if(IsAPizzaVeh(vehicleid))
		{
		    if(pData[playerid][pJob] == 9 || pData[playerid][pJob2] == 9)
			{
				Info(playerid, "Mari memulai pekerjaan pizzamu");
			}
			else
			{
				RemovePlayerFromVehicle(playerid);
				new Float:slx, Float:sly, Float:slz;
				GetPlayerPos(playerid, slx, sly, slz);
				SetPlayerPos(playerid, slx, sly, slz);
				Error(playerid, "Kamu bukan pekerja pizza!");
			}
		}
		if(IsATruckerVeh(vehicleid))
		{
		    if(pData[playerid][pJob] == 4 || pData[playerid][pJob2] == 4)
			{
				//Info(playerid, "Mari memulai pekerjaan trucker");
			}
			else
			{
				RemovePlayerFromVehicle(playerid);
				new Float:slx, Float:sly, Float:slz;
				GetPlayerPos(playerid, slx, sly, slz);
				SetPlayerPos(playerid, slx, sly, slz);
				Error(playerid, "Kamu bukan pekerja trucker!");
			}
		}
		if(IsATaxiVeh(vehicleid))
		{
		    if(pData[playerid][pJob] == 1 || pData[playerid][pJob2] == 1)
			{
				//Info(playerid, "Mari memulai pekerjaan trucker");
			}
			else
			{
				RemovePlayerFromVehicle(playerid);
				new Float:slx, Float:sly, Float:slz;
				GetPlayerPos(playerid, slx, sly, slz);
				SetPlayerPos(playerid, slx, sly, slz);
				Error(playerid, "Kamu bukan pekerja Taxi!");
			}
		}
		if(GetVehicleModel(vehicleid) == 548 || GetVehicleModel(vehicleid) == 417 || GetVehicleModel(vehicleid) == 487 || GetVehicleModel(vehicleid) == 488 ||
		GetVehicleModel(vehicleid) == 497 || GetVehicleModel(vehicleid) == 563 || GetVehicleModel(vehicleid) == 469)
		{
			if(pData[playerid][pLevel] < 2)
			{
				RemovePlayerFromVehicle(playerid);
			    new Float:slx, Float:sly, Float:slz;
				GetPlayerPos(playerid, slx, sly, slz);
				SetPlayerPos(playerid, slx, sly, slz);
				Error(playerid, "Anda tidak memiliki izin!");
			}
		}
		/*foreach(new pv : PVehicles)
		{
			if(vehicleid == pvData[pv][cVeh])
			{
				if(IsABike(vehicleid) && pvData[pv][cLocked] == 1)
				{
					RemovePlayerFromVehicle(playerid);
					new Float:slx, Float:sly, Float:slz;
					GetPlayerPos(playerid, slx, sly, slz);
					SetPlayerPos(playerid, slx, sly, slz);
					Error(playerid, "This bike is locked by owner.");
				}
			}
		}*/
	}
	return 1;
}

stock SGetName(playerid)
{
    new name[ 64 ];
    GetPlayerName(playerid, name, sizeof( name ));
    return name;
}
/*public OnVehicleStreamIn(vehicleid, forplayerid)
{
	foreach(new pv : PVehicles)
	{
		if(vehicleid == pvData[pv][cVeh])
		{
			if(IsABike(vehicleid) || GetVehicleModel(vehicleid) == 424)
			{
				if(pvData[pv][cLocked] == 1)
				{
					SetVehicleParamsForPlayer(vehicleid, forplayerid, 0, 1);
				}
			}
		}
	}
	return 1;
}*/

/*
public OnPlayerEnterKeypadArea(playerid, keypadid)
{
    ShowPlayerKeypad(playerid, keypadid);
    return 1;
}

public OnKeypadResponse(playerid, keypadid, bool:response, bool:success, code[])
{
    if(keypadid == SAGSLobbyKey[0])
    {
        if(!response)
        {
            HidePlayerKeypad(playerid, keypadid);
            return 1;
        }
		if(response)
        {
            if(!success)
            {
                Error(playerid, "Wrong Code.");
            }
			if(success)
			{
				Info(playerid, "Welcome.");
				MoveDynamicObject(SAGSLobbyDoor, 1387.9232, -25.3887, 999.9782, 3);
				SetTimer("SAGSLobbyDoorClose", 5000, 0);
			}
		}
	}
    if(keypadid == SAGSLobbyKey[1])
    {
        if(!response)
        {
            HidePlayerKeypad(playerid, keypadid);
            return 1;
        }
        if(response)
        {
            if(!success)
            {
                Error(playerid, "Wrong Code.");
            }
            if(success)
            {
                Info(playerid, "Welcome.");
				MoveDynamicObject(SAGSLobbyDoor, 1387.9232, -25.3887, 999.9782, 3);
				SetTimer("SAGSLobbyDoorClose", 5000, 0);
            }
        }
    }
    return 1;
} */

/*public OnPlayerActivateDoor(playerid, doorid)
{
	if(doorid == SAGSLobbyDoor)
	{
		if(pData[playerid][pFaction] != 2)
		{
			Error(playerid, "You dont have access!");
			return 1; // Cancels the door from being opened
		}
	}
	if(doorid == gMyDoor)
	{
		new bool:gIsDoorLocked = false;
		if(gIsDoorLocked == true)
		{
			SendClientMessage(playerid, -1, "Door is locked, can't open!");
			return 1; // Cancels the door from being opened
		}
	}
	return 1;
}

public OnButtonPress(playerid, buttonid)
{
	if(buttonid == SAGSLobbyBtn[0])
	{
		Info(playerid, "Well done!");
	}
	if(buttonid == SAGSLobbyBtn[1])
	{
		Info(playerid, "Well done!");
	}
}*/

public OnPlayerText(playerid, text[])
{
	if(isnull(text)) return 0;
	printf("[CHAT] %s(%d) : %s", pData[playerid][pName], playerid, text);
	
	if(pData[playerid][pSpawned] == 0 && pData[playerid][IsLoggedIn] == false)
	{
	    Error(playerid, "You must be spawned or logged in to use chat.");
	    return 0;
	}	
	if(ServiceIndex[playerid] != 0)
	{
		ProcessServiceCall(playerid, text);
		return 0;
	}

	// AUTO RP
	if(!strcmp(text, "rpgun", true) || !strcmp(text, "gunrp", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s takes out gun from holster and ready to shoot.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpcrash", true) || !strcmp(text, "crashrp", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s terkejut setelah tabrakan lalu mencoba menenangkan diri sejenak.", ReturnName(playerid));
		return 0;
			}
    if(!strcmp(text, "rpshoot", true) || !strcmp(text, "shootrp", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s aim the gun and shooting the target.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpfish", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s memasang umpan ke kail lalu siap untuk memancing.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpfall", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s jatuh dan merasakan sakit.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpmad", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s merasa kesal dan ingin mengeluarkan amarah.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rprob", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s menggeledah tubuh korban yang ada didepan dan siap untuk merampok.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpcj", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s mencuri kendaraan seseorang lalu membawanya kabur", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpwar", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s berperang dengan sesorang.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpdie", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s pingsan dan tidak sadarkan diri.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpfixmeka", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s memperbaiki mesin kendaraan menggunakan alat yang sudah disiapkan", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpcheckmeka", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s memeriksa seluruh kondisi kendaraan dengan seksama", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpfight", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s ribut dan memukul seseorang.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpcry", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s sedang bersedih dan menangis.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rprun", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s berlari dan kabur.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpfear", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s merasa ketakutan.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpdropgun", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s meletakkan senjata yang dipegang ke bawah", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rptakegun", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s mengambil senjata yang ada dibawah", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpgivecar", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s memberikan surat surat kendaraan beserta kuncinya dengan tangan kanan.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpshy", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s merasa malu.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpnusuk", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s menusuk dan membunuh seseorang.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpharvest", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s memanen tanaman.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rplockhouse", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s sedang mengunci rumah.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rplockcar", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s sedang mengunci kendaraan.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpnodong", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s memulai menodong seseorang.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpeat", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s makan makanan yang ia beli.", ReturnName(playerid));
		return 0;
	}
	if(!strcmp(text, "rpdrink", true))
	{
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s meminum minuman yang ia beli.", ReturnName(playerid));
		return 0;
	}
	if(text[0] == '!')
	{
		new tmp[512];
		if(text[1] == ' ')
		{
			format(tmp, sizeof(tmp), "%s", text[2]);
		}
		else
		{
			format(tmp, sizeof(tmp), "%s", text[1]);
		}
		if(pData[playerid][pAdminDuty] == 1)
		{
			if(strlen(tmp) > 64)
			{
				SendNearbyMessage(playerid, 20.0, COLOR_RED, "%s:"WHITE_E" (( %.64s ..", ReturnName(playerid), tmp);
				SendNearbyMessage(playerid, 20.0, COLOR_WHITE, ".. %s ))", tmp[64]);
				return 0;
			}
			else
			{
				SendNearbyMessage(playerid, 20.0, COLOR_RED, "%s:"WHITE_E" (( %s ))", ReturnName(playerid), tmp);
				return 0;
			}
		}
		else
		{
			if(strlen(tmp) > 64)
			{
				SendNearbyMessage(playerid, 20.0, COLOR_WHITE, "%s: (( %.64s ..", ReturnName(playerid), tmp);
				SendNearbyMessage(playerid, 20.0, COLOR_WHITE, ".. %s ))", tmp[64]);
				return 0;
			}
			else
			{
				SendNearbyMessage(playerid, 20.0, COLOR_WHITE, "%s: (( %s ))", ReturnName(playerid), tmp);
				return 0;
			}
		}
	}
	if(text[0] == '@')
	{
		if(pData[playerid][pSMS] != 0)
		{
			if(pData[playerid][pPhoneCredit] < 1)
			{
				Error(playerid, "Anda tidak memiliki Credit!");
				return 0;
			}
			if(pData[playerid][pInjured] != 0)
			{
				Error(playerid, "Tidak dapat melakukan saat ini.");
				return 0;
			}
			new tmp[512];
			foreach(new ii : Player)
			{
				if(text[1] == ' ')
				{
			 		format(tmp, sizeof(tmp), "%s", text[2]);
				}
				else
				{
				    format(tmp, sizeof(tmp), "%s", text[1]);
				}
				if(pData[ii][pPhone] == pData[playerid][pSMS])
				{
					if(ii == INVALID_PLAYER_ID || !IsPlayerConnected(ii))
					{
						Error(playerid, "Nomor ini tidak aktif!");
						return 0;
					}
					SendClientMessageEx(playerid, COLOR_YELLOW, "[SMS to %d]"WHITE_E" %s", pData[playerid][pSMS], tmp);
					SendClientMessageEx(ii, COLOR_YELLOW, "[SMS from %d]"WHITE_E" %s", pData[playerid][pPhone], tmp);
					PlayerPlaySound(ii, 6003, 0,0,0);
					pData[ii][pSMS] = pData[playerid][pPhone];
					
					pData[playerid][pPhoneCredit] -= 1;
					return 0;
				}
			}
		}
	}
	if(pData[playerid][pCall] != INVALID_PLAYER_ID)
	{
		// Anti-Caps
		if(GetPVarType(playerid, "Caps"))
			UpperToLower(text);

		new lstr[1024], caller = pData[playerid][pCall];
		if(pData[playerid][pGetPAYPHONEID] != -1)
		{
			SendClientMessageEx(pData[playerid][pCall], COLOR_YELLOW, "[CELLPHONE] "WHITE_E"%s.", text);
			format(lstr, sizeof(lstr), "[PayPhone] %s says: %s", ReturnName(playerid), text);
		}
		else if(pData[caller][pGetPAYPHONEID] != -1)
		{
			SendClientMessageEx(caller, COLOR_YELLOW, "[PAYPHONE] "WHITE_E"%s.", text);
			format(lstr, sizeof(lstr), "[CellPhone] %s says: %s", ReturnName(playerid), text);
		}
		else
		{
			SendClientMessageEx(pData[playerid][pCall], COLOR_YELLOW, "[CELLPHONE] "WHITE_E"%s.", text);
			format(lstr, sizeof(lstr), "[CellPhone] %s says: %s", ReturnName(playerid), text);
		}
		ProxDetector(10, playerid, lstr, 0xE6E6E6E6, 0xC8C8C8C8, 0xAAAAAAAA, 0x8C8C8C8C, 0x6E6E6E6E);
		SetPlayerChatBubble(playerid, text, COLOR_WHITE, 10.0, 3000);
		return 0;
	}
	else
	{
		// Anti-Caps
		if(GetPVarType(playerid, "Caps"))
			UpperToLower(text);
		new lstr[1024];
		if(pData[playerid][pAdminDuty] == 0 && pData[playerid][pAccent] == 0)
		{
			format(lstr, sizeof(lstr), "%s says: %s", ReturnName(playerid), text);
			ProxDetector(25, playerid, lstr, 0xE6E6E6E6, 0xC8C8C8C8, 0xAAAAAAAA, 0x8C8C8C8C, 0x6E6E6E6E);
			SetPlayerChatBubble(playerid, text, COLOR_WHITE, 10.0, 3000);
		}
		else if(pData[playerid][pAdminDuty] == 1)
		{
			format(lstr, sizeof(lstr), ""RED_E"%s "WHITE_E": (( %s ))", pData[playerid][pAdminname], text);
			ProxDetector(40, playerid, lstr, 0xE6E6E6E6, 0xC8C8C8C8, 0xAAAAAAAA, 0x8C8C8C8C, 0x6E6E6E6E);
		}
		else if(pData[playerid][pAccent] > 0)
		{
			format(lstr, sizeof(lstr), "(%s accent) %s says: %s", GetAccentName(playerid), ReturnName(playerid), text);
			ProxDetector(25, playerid, lstr, 0xE6E6E6E6, 0xC8C8C8C8, 0xAAAAAAAA, 0x8C8C8C8C, 0x6E6E6E6E);
		}
		else if(IsPlayerInRangeOfPoint(playerid, 50, 2184.32, -1023.32, 1018.68))
		{
			if(pData[playerid][pAdmin] < 1)
			{
				format(lstr, sizeof(lstr), "[OOC ZONE] %s: (( %s ))", ReturnName(playerid), text);
				ProxDetector(40, playerid, lstr, 0xE6E6E6E6, 0xC8C8C8C8, 0xAAAAAAAA, 0x8C8C8C8C, 0x6E6E6E6E);
			}
			else if(pData[playerid][pAdmin] > 1 || pData[playerid][pHelper] > 1)
			{
				format(lstr, sizeof(lstr), "[OOC ZONE] %s: %s", pData[playerid][pAdminname], text);
				ProxDetector(40, playerid, lstr, 0xE6E6E6E6, 0xC8C8C8C8, 0xAAAAAAAA, 0x8C8C8C8C, 0x6E6E6E6E);
			}
		}
		return 0;
	}
}


public OnPlayerCommandPerformed(playerid, cmd[], params[], result, flags)
{
    if (result == -1)
    {
        //Error(playerid, "Unknown Command! Gunakan /help untuk info lanjut.");
        ShowNotifError(playerid, "Unknown Command! Gunakan /help untuk info lanjut.", 5000);
        return 0;
    }
	printf("[CMD]: %s(%d) menggunakan CMD '%s' (%s)", pData[playerid][pName], playerid, cmd, params);
    return 1;
}

public OnPlayerCommandReceived(playerid, cmd[], params[], flags)
{
	return 1;
}

public PDialog_OnPlayerConnect(playerid)
{
	pemainic++;

	new PlayerIP[16];
	g_MysqlRaceCheck[playerid]++;
	IsAtEvent[playerid] = 0;
	FishRadar_OnPlayerConnect(playerid);
	ResetVariables(playerid);
	CreatePlayerTextDraws(playerid);
	TextDrawShowForPlayer(playerid, TextDate);
	TextDrawShowForPlayer(playerid, TextTime);
	Hideproggresbar(playerid);

	RefreshMapJobDaging(playerid);
	RefreshMapSacf(playerid);
	LoadArea(playerid);

    pData[playerid][pMeatProgres] = 0;
	LimitSpeed[playerid] = 0; //Buat Disable Speedlimit setiap kali player login

	//ICON SAPD
	SetPlayerMapIcon(playerid, 12, 1554.80, -1675.65, 16.19, 30 , 0, MAPICON_LOCAL); 
	//ICON EMS
	SetPlayerMapIcon(playerid, 13, 1172.44, -1323.37, 15.40, 22 , 0, MAPICON_LOCAL); 
	//ICON BANDARA
	SetPlayerMapIcon(playerid, 14, 1954.64, -2309.93, 13.54, 5 , 0, MAPICON_LOCAL);
	//ICON TRUCKER
	SetPlayerMapIcon(playerid, 15, -68.72, -1130.11, 1.07, 51 , 0, MAPICON_LOCAL);
	//ICON BANK
	SetPlayerMapIcon(playerid, 16, 1465.12, -1011.05, 26.84, 52 , 0, MAPICON_LOCAL);
	//ICON DEALER
	SetPlayerMapIcon(playerid, 17, 1285.23, -1308.43, 13.54, 55 , 0, MAPICON_LOCAL); //1285.23, -1308.43, 13.54, 92.37

	GetPlayerName(playerid, pData[playerid][pName], MAX_PLAYER_NAME);

	GetPlayerIp(playerid, PlayerIP, sizeof(PlayerIP));
	pData[playerid][pIP] = PlayerIP;
	
	SetTimerEx("SafeLogin", 1000, 0, "i", playerid);

	SetPlayerPos(playerid, 1094.34, -2037.15, 82.75);
	InterpolateCameraPos(playerid, 1533.116943, -1367.901367, 332.058013, 628.761047, -1764.393554, 19.677539, 35000);
    InterpolateCameraLookAt(playerid, 1529.958251, -1371.210693, 330.040313, 629.909790, -1769.228637, 19.127872, 35000);
	
	for(new j; j < 96; j++ ) 
	{
		SendClientMessage(playerid, COLOR_WHITE, " ");
	}

	for(new txd; txd < 16; txd++)
	{
		PlayerTextDrawShow(playerid, R22TDON[playerid][txd]);
		SelectTextDraw(playerid, 0xFF0000FF);
	} 
	new tstr[68];
	PlayerTextDrawShow(playerid, R22TDON[playerid][5]);
	format(tstr, sizeof(tstr), "%s", pData[playerid][pName]);
	PlayerTextDrawSetString(playerid, R22TDON[playerid][5], tstr);
	PlayerTextDrawShow(playerid, R22TDON[playerid][7]);
	format(tstr, sizeof(tstr), "Memuat...");
	PlayerTextDrawSetString(playerid, R22TDON[playerid][7], tstr);
	PlayerTextDrawShow(playerid, R22TDON[playerid][9]);
	format(tstr, sizeof(tstr), "Memuat...");
	PlayerTextDrawSetString(playerid, R22TDON[playerid][9], tstr);
	MySQL_LoadUcpLoginDates(playerid);

	// Start UCP authentication; LoadUcpAccount displays the login or PIN dialog.
	new ucpQuery[192];
	mysql_format(g_SQL, ucpQuery, sizeof(ucpQuery),
		"SELECT * FROM `ucp` WHERE `ucp_name` = '%e' LIMIT 1",
		pData[playerid][pName]);
	mysql_tquery(g_SQL, ucpQuery, "LoadUcpAccount", "dd", playerid, g_MysqlRaceCheck[playerid]);
	SetPlayerColor(playerid, COLOR_WHITE);

	pData[playerid][activitybar] = CreatePlayerProgressBar(playerid, 273.500000, 157.333541, 88.000000, 8.000000, 5930683, 100, 0);

	//HBE textdraw Modern
	pData[playerid][damagebar] = CreatePlayerProgressBar(playerid, 459.000000, 415.749938, 61.000000, 9.000000, 16711935, 1000.0, 0);
	pData[playerid][fuelbar] = CreatePlayerProgressBar(playerid, 459.500000, 432.083221, 61.000000, 9.000000, 16711935, 1000.0, 0);
                
	pData[playerid][hungrybar] = CreatePlayerProgressBar(playerid, 565.500000, 405.833404, 68.000000, 8.000000, 16711935, 100.0, 0);
	pData[playerid][energybar] = CreatePlayerProgressBar(playerid, 565.500000, 420.416717, 68.000000, 8.000000, 16711935, 100.0, 0);
	pData[playerid][bladdybar] = CreatePlayerProgressBar(playerid, 565.500000, 435.000091, 68.000000, 8.000000, 16711935, 100.0, 0);
	
	//HBE textdraw Simple
	pData[playerid][spdamagebar] = CreatePlayerProgressBar(playerid, 565.500000, 383.666717, 51.000000, 7.000000, 16711935, 1000.0, 0);
	pData[playerid][spfuelbar] = CreatePlayerProgressBar(playerid, 566.000000, 398.250061, 51.000000, 7.000000, 16711935, 1000.0, 0);
                
	pData[playerid][sphungrybar] = CreatePlayerProgressBar(playerid, 467.500000, 433.833282, 41.000000, 8.000000, 16711935, 100.0, 0);
	pData[playerid][spenergybar] = CreatePlayerProgressBar(playerid, 531.500000, 433.249938, 41.000000, 8.000000, 16711935, 100.0, 0);
	pData[playerid][spbladdybar] = CreatePlayerProgressBar(playerid, 595.500000, 433.250061, 41.000000, 8.000000, 16711935, 100.0, 0);

    if(pData[playerid][pHead] < 0) return pData[playerid][pHead] = 20;

    if(pData[playerid][pPerut] < 0) return pData[playerid][pPerut] = 20;

    if(pData[playerid][pRFoot] < 0) return pData[playerid][pRFoot] = 20;

    if(pData[playerid][pLFoot] < 0) return pData[playerid][pLFoot] = 20;

    if(pData[playerid][pLHand] < 0) return pData[playerid][pLHand] = 20;
   
    if(pData[playerid][pRHand] < 0) return pData[playerid][pRHand] = 20;
	//PlayAudioStreamForPlayer(playerid, "http://www.soi-rp.com/music/songs/LP-A_Light.mp3");

	return 1;
}

public PDialog_OnPlayerDisconnect(playerid, reason)
{
	FactionServices_OnDisconnect(playerid);
	FactionCore_StopDuty(playerid,true);
	Stress_StopTimer(playerid);
	pemainic--;

    pData[playerid][pMeatProgres] = 0;
	if(IsPlayerInAnyVehicle(playerid))
	{
        RemovePlayerFromVehicle(playerid);
    }
	//UpdateWeapons(playerid);
	g_MysqlRaceCheck[playerid]++;
	
	if(pData[playerid][IsLoggedIn] == true)
	{
		if(IsAtEvent[playerid] == 0)
		{
			UpdatePlayerData(playerid);
		}
		else if(IsAtEvent[playerid] == 1)
        {
            SetPlayerPos(playerid, LastposX[playerid], LastposY[playerid], LastposZ[playerid]);
            SetPlayerVirtualWorld(playerid, LastVW[playerid]);
            SetPlayerInterior(playerid, LastInterior[playerid]);
            SetPlayerHealthEx(playerid, 100.0);

            pData[playerid][pInjured] = 0;
            pData[playerid][pHospital] = 0;
            IsAtEvent[playerid] = 0;

            pData[playerid][pPosX] = LastposX[playerid];
            pData[playerid][pPosY] = LastposY[playerid];
            pData[playerid][pPosZ] = LastposZ[playerid];
            pData[playerid][pInt] = LastInterior[playerid];
            pData[playerid][pWorld] = LastVW[playerid];

            SetPlayerTeam(playerid, 0);
            SetPlayerColor(playerid, COLOR_WHITE);
            ResetPlayerWeaponsEx(playerid);
            ClearAnimations(playerid);
        }
		RemovePlayerVehicle(playerid);
		Report_Clear(playerid);
		Ask_Clear(playerid);
		FactionCall_Clear(playerid);
		Player_ResetCutting(playerid);
		Player_RemoveLumber(playerid);
		Player_ResetHarvest(playerid);
		Player_ResetBoombox(playerid);
		Player_ResetPayphone(playerid);
		Player_ResetDamageLog(playerid);
		Player_ResetAdsLog(playerid);
		KillTazerTimer(playerid);
		SaveLunarSystem(playerid);
		KillTimer(loadingtimer[playerid]);
		Delete3DTextLabel(pData[playerid][pLabel]);
        pData[playerid][pLabel] = Text3D: -1;
		if(pData[playerid][pRobLeader] == 1)
		{
			foreach(new ii : Player) 
			{
				if(pData[ii][pMemberRob] == playerid)
				{
					Servers(ii, "* Pemimpin Perampokan anda telah keluar! [ MISI GAGAL ]");
					pData[ii][pMemberRob] = -1;
					pData[ii][pRobLeader] = -1;
				}
			}
		}
	}

	if(IsValidDynamic3DTextLabel(pData[playerid][pAdoTag]))
        DestroyDynamic3DTextLabel(pData[playerid][pAdoTag]);

    if(IsValidDynamic3DTextLabel(pData[playerid][pBTag]))
        DestroyDynamic3DTextLabel(pData[playerid][pBTag]);
			
	if(IsValidDynamicObject(pData[playerid][pFlare]))
        DestroyDynamicObject(pData[playerid][pFlare]);
    
    if(pData[playerid][pMaskOn] == 1)
        Delete3DTextLabel(pData[playerid][pMaskLabel]);
    
    pData[playerid][pAdoActive] = false;
	
	/*if(cache_is_valid(pData[playerid][Cache_ID]) && pData[playerid][IsLoggedIn] == false)
	{
		cache_delete(pData[playerid][Cache_ID]);
		pData[playerid][Cache_ID] = MYSQL_INVALID_CACHE;
	}*/

	forex(i, MAX_INVENTORY)
	{
		if(!InventoryData[playerid][i][invExists]) 
		{
			InventoryData[playerid][i][invExists] = false;
			InventoryData[playerid][i][invModel] = 0;
			InventoryData[playerid][i][invQuantity] = 0;
		}
	}

	if(VehHauling[playerid] != -1)
	{
		if(pData[playerid][pJob] == 8 || pData[playerid][pJob2] == 8)
		{
		    DestroyVehicle(VehHauling[playerid]);
		}
	}
	if(pData[playerid][LoginTimer])
	{
		KillTimer(pData[playerid][LoginTimer]);
		pData[playerid][LoginTimer] = 0;
	}

	pData[playerid][IsLoggedIn] = false;
	
	new Float:x, Float:y, Float:z;
	GetPlayerPos(playerid, x, y, z);
	foreach(new ii : Player)
	{
		if(IsPlayerInRangeOfPoint(ii, 40.0, x, y, z))
		{
			switch(reason)
			{
				case 0:
				{
					SendClientMessageEx(ii, COLOR_RED, "* %s "WHITE_E"Has left the server.{7fffd4}(FC/Crash/Timeout)", pData[playerid][pName]);
				}
				case 1:
				{
					SendClientMessageEx(ii, COLOR_RED, "* %s "WHITE_E"Has left the server.{7fffd4}(Disconnected)", pData[playerid][pName]);
				}
				case 2:
				{
					SendClientMessageEx(ii, COLOR_RED, "* %s "WHITE_E"Has left the server.{7fffd4}(Kick/Banned)", pData[playerid][pName]);
				}
			}
		}
	}
	return 1;
}

public OnPlayerSpawn(playerid)
{
    if(pData[playerid][pInjured] && GetPVarInt(playerid,"MD_INJURY_START")<=0)
        SetPVarInt(playerid,"MD_INJURY_START",gettime());
	//SetSpawnInfo(playerid, 0, pData[playerid][pSkin], pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ], pData[playerid][pPosA], 0, 0, 0, 0, 0, 0);
	//SpawnPlayer(playerid);
	StopAudioStreamForPlayer(playerid);
	TextDrawHideForPlayer(playerid, TopTenList);
	SetPlayerInterior(playerid, pData[playerid][pInt]);
	SetPlayerVirtualWorld(playerid, pData[playerid][pWorld]);
	SetPlayerPos(playerid, pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ]);
	SetPlayerFacingAngle(playerid, pData[playerid][pPosA]);
	SetCameraBehindPlayer(playerid);
	TogglePlayerControllable(playerid, 0);
	SetPlayerSpawn(playerid);
	LoadAnims(playerid);
	Hideproggresbar(playerid);
	
	SetPlayerSkillLevel(playerid, WEAPON_COLT45, 1);
	SetPlayerSkillLevel(playerid, WEAPON_SILENCED, 1);
	SetPlayerSkillLevel(playerid, WEAPON_DEAGLE, 1);
	SetPlayerSkillLevel(playerid, WEAPON_SHOTGUN, 1);
	SetPlayerSkillLevel(playerid, WEAPON_SAWEDOFF, 1);
	SetPlayerSkillLevel(playerid, WEAPON_SHOTGSPA, 1);
	SetPlayerSkillLevel(playerid, WEAPON_UZI, 1);
	SetPlayerSkillLevel(playerid, WEAPON_MP5, 1);
	SetPlayerSkillLevel(playerid, WEAPON_AK47, 1);
	SetPlayerSkillLevel(playerid, WEAPON_M4, 1);
	SetPlayerSkillLevel(playerid, WEAPON_TEC9, 1);
	SetPlayerSkillLevel(playerid, WEAPON_RIFLE, 1);
	SetPlayerSkillLevel(playerid, WEAPON_SNIPER, 1);
	return 1;
}

SetPlayerSpawn(playerid)
{
	if(IsPlayerConnected(playerid))
	{
		if(pData[playerid][pGender] == 0)
		{
			TogglePlayerControllable(playerid,0);
			SetPlayerHealthEx(playerid, 100.0);
			SetPlayerArmourEx(playerid, 0.0);
			SetPlayerPos(playerid, 1094.34, -2037.15, 82.75);
			SetPlayerCameraPos(playerid, 1093.79, -2037.99, 83.57);
			SetPlayerCameraLookAt(playerid, 1093.19, -2037.19, 83.51);
			SetPlayerVirtualWorld(playerid, 0);
			ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", ""WHITE_E"Masukan tanggal lahir\n(Tgl/Bulan/Tahun)\nMisal : "YELLOW_E"15/04/1998", "Enter", "Batal");
		}
		else
		{
			SetPlayerColor(playerid, COLOR_WHITE);
			if(pData[playerid][pHBEMode] == 1) //simple
			{
				PlayerTextDrawHide(playerid, MthirstBOX[playerid]);
				PlayerTextDrawHide(playerid, MhungerBOX[playerid]);
				PlayerTextDrawHide(playerid, MhungerSTR[playerid]);
				PlayerTextDrawHide(playerid, MthirstSTR[playerid]);
				PlayerTextDrawHide(playerid, MpidSTR[playerid]);
				PlayerTextDrawHide(playerid, MpmoneySTR[playerid]);
				PlayerTextDrawHide(playerid, MpgoldSTR[playerid]);
				PlayerTextDrawHide(playerid, MpnameSTR[playerid]);
				PlayerTextDrawHide(playerid, StressHudBox[playerid]);
				PlayerTextDrawHide(playerid, StressHudSTR[playerid]);
				PlayerTextDrawHide(playerid, StressHudLabel[playerid]);
				PlayerTextDrawHide(playerid, StressHudIcon[playerid]);
				for(new txd; txd < 14; txd++) TextDrawHideForPlayer(playerid, ModernHBE[txd]);
				for(new txd; txd < 11; txd++)
				{
					TextDrawShowForPlayer(playerid, FivemHBEV2[txd]);
				}
				PlayerTextDrawShow(playerid, FHHealthBar[playerid]);
				PlayerTextDrawShow(playerid, FHArmorBar[playerid]);
				PlayerTextDrawShow(playerid, FHHungerBar[playerid]);
				PlayerTextDrawShow(playerid, FHThirstBar[playerid]);
				PlayerTextDrawShow(playerid, FHBurgerIcon[playerid]);
				PlayerTextDrawShow(playerid, FHDrinkIcon[playerid]);
				PlayerTextDrawShow(playerid, FHHealthIcon[playerid]);
				PlayerTextDrawShow(playerid, FHArmorIcon[playerid]);
				PlayerTextDrawShow(playerid, FHStressBG[playerid]);
				PlayerTextDrawShow(playerid, FHStressBar[playerid]);
				PlayerTextDrawShow(playerid, FHStressIcon[playerid]);
			}
			if(pData[playerid][pHBEMode] == 2) //modern
			{
				for(new txd; txd < 11; txd++) TextDrawHideForPlayer(playerid, FivemHBEV2[txd]);
				PlayerTextDrawHide(playerid, FHStressBG[playerid]);
				PlayerTextDrawHide(playerid, FHStressBar[playerid]);
				PlayerTextDrawHide(playerid, FHStressIcon[playerid]);
				PlayerTextDrawShow(playerid, MthirstBOX[playerid]);
				PlayerTextDrawShow(playerid, MhungerBOX[playerid]);
				PlayerTextDrawShow(playerid, MhungerSTR[playerid]);
				PlayerTextDrawShow(playerid, MthirstSTR[playerid]);
				PlayerTextDrawShow(playerid, MpidSTR[playerid]);
				PlayerTextDrawShow(playerid, MpmoneySTR[playerid]);
				PlayerTextDrawShow(playerid, MpgoldSTR[playerid]);
				PlayerTextDrawShow(playerid, StressHudBox[playerid]);
				PlayerTextDrawShow(playerid, StressHudSTR[playerid]);
				// Stress percent is centered inside the bar, matching hunger and thirst.
				PlayerTextDrawShow(playerid, StressHudIcon[playerid]);
				PlayerTextDrawShow(playerid, MpnameSTR[playerid]);
				for(new txd; txd < 14; txd++)
				{
					TextDrawShowForPlayer(playerid, ModernHBE[txd]);
				}
			}
			else
			{
				
			}
			for(new txd; txd < 4; txd++)
			{
				TextDrawShowForPlayer(playerid, REALITYTD[txd]);
			}
			SetPlayerSkin(playerid, pData[playerid][pSkin]);
			if(pData[playerid][pOnDuty] >= 1)
			{
				SetPlayerSkin(playerid, pData[playerid][pFacSkin]);
				SetFactionColor(playerid);
			}
			if(pData[playerid][pAdminDuty] > 0)
			{
				SetPlayerColor(playerid, COLOR_RED);
			}
			SetTimerEx("SpawnTimer", 6000, false, "i", playerid);
		}
	}
}

function SpawnTimer(playerid)
{
	ResetPlayerMoney(playerid);
	GivePlayerMoney(playerid, pData[playerid][pMoney]);
	SetPlayerScore(playerid, pData[playerid][pLevel]);
	SetPlayerHealthEx(playerid, pData[playerid][pHealth]);
	SetPlayerArmourEx(playerid, pData[playerid][pArmour]);
	SetPlayerFightingStyle(playerid, pData[playerid][pFightingStyle]);
	pData[playerid][pSpawned] = 1;
	TogglePlayerControllable(playerid, 1);
	SetCameraBehindPlayer(playerid);
	AttachPlayerToys(playerid);
	SetWeapons(playerid);
	if(pData[playerid][pJail] > 0)
	{
		JailPlayer(playerid); 
	}
	if(pData[playerid][pRehab] > 0)
	{
		RehabPlayer(playerid);
	}
	if(pData[playerid][pArrestTime] > 0)
	{
		SetPlayerArrest(playerid, pData[playerid][pArrest]);
	}
	return 1;
}

public OnPlayerModelSelection(playerid, response, listid, modelid)
{
	//Locker Faction Skin
	if(listid == SAPDMale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SAPDFemale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SAPDWar)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SAGSMale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SAGSFemale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SAMDMale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SAMDFemale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SANEWMale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SANEWFemale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
    if(listid == SACFMale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	if(listid == SACFFemale)
    {
		if(response)
		{
			pData[playerid][pFacSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			Servers(playerid, "Anda telah mengganti faction skin menjadi ID %d", modelid);
		}
    }
	///Bisnis buy skin clothes
	if(listid == MaleSkins)
    {
		if(response)
		{
			new bizid = pData[playerid][pInBiz], price;
			price = bData[bizid][bP][0];
			pData[playerid][pSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			GivePlayerMoneyEx(playerid, -price);
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah membeli skin ID %d seharga %s.", ReturnName(playerid), modelid, 
            	(price));
            bData[bizid][bProd]--;
            bData[bizid][bMoney] += Server_Percent(price);
			Server_AddPercent(price);
            Bisnis_Save(bizid);
			Info(playerid, "Anda telah mengganti skin menjadi ID %d", modelid);
		}
		else return Servers(playerid, "Canceled buy skin");
    }
	if(listid == FemaleSkins)
    {
		if(response)
		{
			new bizid = pData[playerid][pInBiz], price;
			price = bData[bizid][bP][0];
			pData[playerid][pSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
			GivePlayerMoneyEx(playerid, -price);
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah membeli skin ID %d seharga %s.", ReturnName(playerid), modelid, FormatMoney(price));
            bData[bizid][bProd]--;
            bData[bizid][bMoney] += Server_Percent(price);
			Server_AddPercent(price);
            Bisnis_Save(bizid);
			Info(playerid, "Anda telah mengganti skin menjadi ID %d", modelid);
		}
		else return Servers(playerid, "Canceled buy skin");
    }
	if(listid == VIPMaleSkins)
    {
		if(response)
		{
			pData[playerid][pSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah mengganti skin ID %d.", ReturnName(playerid), modelid);
			Info(playerid, "Anda telah mengganti skin menjadi ID %d", modelid);
		}
		else return Servers(playerid, "Canceled buy skin");
    }
	if(listid == VIPFemaleSkins)
    {
		if(response)
		{
			pData[playerid][pSkin] = modelid;
			SetPlayerSkin(playerid, modelid);
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah membeli skin ID %d.", ReturnName(playerid), modelid);
			Info(playerid, "Anda telah mengganti skin menjadi ID %d", modelid);
		}
		else return Servers(playerid, "Canceled buy skin");
    }
	if(listid == toyslist)
	{
		if(response)
		{
			new bizid = pData[playerid][pInBiz], price;
			price = bData[bizid][bP][1];
			
			GivePlayerMoneyEx(playerid, -price);
			if(pData[playerid][PurchasedToy] == false) MySQL_CreatePlayerToy(playerid);
			pToys[playerid][pData[playerid][toySelected]][toy_model] = modelid;
			pToys[playerid][pData[playerid][toySelected]][toy_hide] = 0;
			
			new finstring[750];
			strcat(finstring, ""dot"Spine\n"dot"Head\n"dot"Left upper arm\n"dot"Right upper arm\n"dot"Left hand\n"dot"Right hand\n"dot"Left thigh\n"dot"Right tigh\n"dot"Left foot\n"dot"Right foot");
			strcat(finstring, "\n"dot"Right calf\n"dot"Left calf\n"dot"Left forearm\n"dot"Right forearm\n"dot"Left clavicle\n"dot"Right clavicle\n"dot"Neck\n"dot"Jaw");
			ShowPlayerDialog(playerid, DIALOG_TOYPOSISIBUY, DIALOG_STYLE_LIST, ""WHITE_E"Select Bone", finstring, "Select", "Cancel");
			
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah membeli object ID %d seharga %s.", ReturnName(playerid), modelid, FormatMoney(price));
            bData[bizid][bProd]--;
            bData[bizid][bMoney] += Server_Percent(price);
			Server_AddPercent(price);
            Bisnis_Save(bizid);
		}
		else return Servers(playerid, "Canceled buy toys");
	}
	if(listid == viptoyslist)
	{
		if(response)
		{
			if(pData[playerid][PurchasedToy] == false) MySQL_CreatePlayerToy(playerid);
			pToys[playerid][pData[playerid][toySelected]][toy_model] = modelid;
			pToys[playerid][pData[playerid][toySelected]][toy_hide] = 0;

			new finstring[750];
			strcat(finstring, ""dot"Spine\n"dot"Head\n"dot"Left upper arm\n"dot"Right upper arm\n"dot"Left hand\n"dot"Right hand\n"dot"Left thigh\n"dot"Right tigh\n"dot"Left foot\n"dot"Right foot");
			strcat(finstring, "\n"dot"Right calf\n"dot"Left calf\n"dot"Left forearm\n"dot"Right forearm\n"dot"Left clavicle\n"dot"Right clavicle\n"dot"Neck\n"dot"Jaw");
			ShowPlayerDialog(playerid, DIALOG_TOYPOSISIBUY, DIALOG_STYLE_LIST, ""WHITE_E"Select Bone", finstring, "Select", "Cancel");
			
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah mengambil object ID %d dilocker.", ReturnName(playerid), modelid);
		}
		else return Servers(playerid, "Canceled toys");
	}
	if(listid == vtoyslist)
	{
		if(response)
		{
			new vehicleid = GetPlayerVehicleID(playerid), slotid = pData[playerid][pVtoySelect];

			if(pData[playerid][pMoney] < 2500)
				return Error(playerid, "Uang kamu tidak cukup, kamu harus memegang $2.500");

			if(pvData[vehicleid][cToys] == false) MySQL_CreateVehicleToys(vehicleid);
				
			vToys[vehicleid][slotid][vtModelid] = modelid;
			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			MySQL_SaveVehicleToys(vehicleid);

			InfoTD_MSG(playerid, 5000, "~g~~h~Object Attached!~n~~w~Adjust the position than click on the save icon!");
            SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s telah membeli object ID %d seharga $2.500.", ReturnName(playerid), modelid);
            GivePlayerMoneyEx(playerid, -2500);
		}
		else return Servers(playerid, "Canceled buy vehicle toys");
	}
	return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
	SetPlayerCameraPos(playerid, 1093.79, -2037.99, 83.57);
	SetPlayerCameraLookAt(playerid, 1093.19, -2037.19, 83.51);
	return 1;
}

public OnPlayerRequestSpawn(playerid)
{
	if(pData[playerid][IsLoggedIn] == false)
	{
	    Error(playerid, "You must be spawned or logged in to use chat.");
	    return 0;
	}
	return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
	DeletePVar(playerid, "UsingSprunk");
	SetPVarInt(playerid, "GiveUptime", -1);
	pData[playerid][pSpawned] = 0;
	Player_ResetCutting(playerid);
	Player_RemoveLumber(playerid);
	Player_ResetHarvest(playerid);
	
	pData[playerid][CarryProduct] = 0;
	
	KillTimer(pData[playerid][pActivity]);
	KillTimer(pData[playerid][pMechanic]);
	KillTimer(pData[playerid][pProducting]);
	KillTimer(pData[playerid][pMasak]);
	KillTimer(pData[playerid][pMeatJob]);
	KillTimer(pData[playerid][pSampah]);
	KillTimer(pData[playerid][pCooking]);
	KillTimer(pData[playerid][pPizza]);
	HidePlayerProgressBar(playerid, pData[playerid][activitybar]);
	PlayerTextDrawHide(playerid, ActiveTD[playerid]);
	pData[playerid][pMechVeh] = INVALID_VEHICLE_ID;
	pData[playerid][pActivityTime] = 0;
	
	pData[playerid][pMechDuty] = 0;
	pData[playerid][pTaxiDuty] = 0;
	pData[playerid][pMissionBiz] = -1;
	pData[playerid][pMissionVen] = -1;
	
	pData[playerid][pSideJob] = 0;
	DisablePlayerCheckpoint(playerid);
	DisablePlayerRaceCheckpoint(playerid);
	SetPlayerColor(playerid, COLOR_WHITE);
	RemovePlayerAttachedObject(playerid, 9);
	GetPlayerPos(playerid, pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ]);
	foreach(new ii : Player)
    {
        if(pData[ii][pAdmin] > 0)
        {
            SendDeathMessageToPlayer(ii, killerid, playerid, reason);
        }
    }
    if(IsAtEvent[playerid] == 0)
    {
    	new asakit = RandomEx(0, 5);
    	new bsakit = RandomEx(0, 9);
    	new csakit = RandomEx(0, 7);
    	new dsakit = RandomEx(0, 6);
    	pData[playerid][pLFoot] -= dsakit;
    	pData[playerid][pLHand] -= bsakit;
    	pData[playerid][pRFoot] -= csakit;
    	pData[playerid][pRHand] -= dsakit;
    	pData[playerid][pHead] -= asakit;
    }
    if(IsAtEvent[playerid] >= 1)
    {
        LeaveEvent(playerid);
    }
	return 1;
}

public OnPlayerEditAttachedObject(playerid, response, index, modelid, boneid, Float:fOffsetX, Float:fOffsetY, Float:fOffsetZ, Float:fRotX, Float:fRotY, Float:fRotZ,Float:fScaleX, Float:fScaleY, Float:fScaleZ)
{
	new weaponid = EditingWeapon[playerid];
    if(weaponid)
    {
        if(response == 1)
        {
            new enum_index = weaponid - 22, weaponname[18], string[340];
 
            GetWeaponName(weaponid, weaponname, sizeof(weaponname));
           
            WeaponSettings[playerid][enum_index][Position][0] = fOffsetX;
            WeaponSettings[playerid][enum_index][Position][1] = fOffsetY;
            WeaponSettings[playerid][enum_index][Position][2] = fOffsetZ;
            WeaponSettings[playerid][enum_index][Position][3] = fRotX;
            WeaponSettings[playerid][enum_index][Position][4] = fRotY;
            WeaponSettings[playerid][enum_index][Position][5] = fRotZ;
 
            RemovePlayerAttachedObject(playerid, GetWeaponObjectSlot(weaponid));
            SetPlayerAttachedObject(playerid, GetWeaponObjectSlot(weaponid), GetWeaponModel(weaponid), WeaponSettings[playerid][enum_index][Bone], fOffsetX, fOffsetY, fOffsetZ, fRotX, fRotY, fRotZ, 1.0, 1.0, 1.0);
 
            Servers(playerid, "You have successfully adjusted the position of your %s.", weaponname);
           
            mysql_format(g_SQL, string, sizeof(string), "INSERT INTO weaponsettings (Owner, WeaponID, PosX, PosY, PosZ, RotX, RotY, RotZ) VALUES ('%d', %d, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f) ON DUPLICATE KEY UPDATE PosX = VALUES(PosX), PosY = VALUES(PosY), PosZ = VALUES(PosZ), RotX = VALUES(RotX), RotY = VALUES(RotY), RotZ = VALUES(RotZ)", pData[playerid][pID], weaponid, fOffsetX, fOffsetY, fOffsetZ, fRotX, fRotY, fRotZ);
            mysql_tquery(g_SQL, string);
        }
		else if(response == 0)
		{
			new enum_index = weaponid - 22;
			SetPlayerAttachedObject(playerid, GetWeaponObjectSlot(weaponid), GetWeaponModel(weaponid), WeaponSettings[playerid][enum_index][Bone], fOffsetX, fOffsetY, fOffsetZ, fRotX, fRotY, fRotZ, 1.0, 1.0, 1.0);
		}
        EditingWeapon[playerid] = 0;
		return 1;
    }
	else
	{
		if(response == 1)
		{
			GameTextForPlayer(playerid, "~g~~h~Toy Position Updated~y~!", 4000, 5);

			pToys[playerid][index][toy_x] = fOffsetX;
			pToys[playerid][index][toy_y] = fOffsetY;
			pToys[playerid][index][toy_z] = fOffsetZ;
			pToys[playerid][index][toy_rx] = fRotX;
			pToys[playerid][index][toy_ry] = fRotY;
			pToys[playerid][index][toy_rz] = fRotZ;
			pToys[playerid][index][toy_sx] = fScaleX;
			pToys[playerid][index][toy_sy] = fScaleY;
			pToys[playerid][index][toy_sz] = fScaleZ;
			
			MySQL_SavePlayerToys(playerid);
		}
		else if(response == 0)
		{
			GameTextForPlayer(playerid, "~r~~h~Selection Cancelled~y~!", 4000, 5);

			SetPlayerAttachedObject(playerid,
				index,
				modelid,
				boneid,
				pToys[playerid][index][toy_x],
				pToys[playerid][index][toy_y],
				pToys[playerid][index][toy_z],
				pToys[playerid][index][toy_rx],
				pToys[playerid][index][toy_ry],
				pToys[playerid][index][toy_rz],
				pToys[playerid][index][toy_sx],
				pToys[playerid][index][toy_sy],
				pToys[playerid][index][toy_sz]);
		}
		SetPVarInt(playerid, "UpdatedToy", 1);
		TogglePlayerControllable(playerid, true);
	}
	return 1;
}

public PDialog_OnPlayerClickTextDraw(playerid, Text:clickedid)
{
	if(pData[playerid][pVtoySelect] != -1 && pData[playerid][pGetVTOYID] != -1)
	{
		new vehicleid = pData[playerid][pGetVTOYID], slotid = pData[playerid][pVtoySelect];
		if(clickedid == ModTD[0])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtX]+0.1;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);
			
			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				posisi, 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtX] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[1])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtX]-0.1;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				posisi, 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtX] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[2])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtY]+0.1;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				posisi, 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtY] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[3])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtY]-0.1;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				posisi, 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtY] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[4])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtZ]+0.1;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				posisi, 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtZ] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[5])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtZ]-0.1;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				posisi, 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtZ] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}

		else if(clickedid == ModTD[6])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtRX]+22.5;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				posisi, 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtRX] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[7])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtRX]-22.5;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				posisi, 
				vToys[vehicleid][slotid][vtRY], 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtRX] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[8])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtRY]+22.5;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				posisi, 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtRY] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[9])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtRY]-22.5;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				posisi, 
				vToys[vehicleid][slotid][vtRZ]);

			vToys[vehicleid][slotid][vtRY] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[10])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtRZ]+22.5;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				posisi);

			vToys[vehicleid][slotid][vtRZ] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[11])
		{
			new Float:posisi = vToys[vehicleid][slotid][vtRZ]-22.5;

			if(IsValidObject(vToys[vehicleid][slotid][vtObj]))
				DestroyObject(vToys[vehicleid][slotid][vtObj]);

			vToys[vehicleid][slotid][vtObj] = CreateObject(vToys[vehicleid][slotid][vtModelid], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0);

			AttachObjectToVehicle(vToys[vehicleid][slotid][vtObj], 
				vehicleid,
				vToys[vehicleid][slotid][vtX], 
				vToys[vehicleid][slotid][vtY], 
				vToys[vehicleid][slotid][vtZ], 
				vToys[vehicleid][slotid][vtRX], 
				vToys[vehicleid][slotid][vtRY], 
				posisi);

			vToys[vehicleid][slotid][vtRZ] = posisi;

			SetPVarInt(vehicleid, "UpdatedVtoy", 1);
		}
		else if(clickedid == ModTD[18])
		{
			for(new i = 0; i <= 18; i++)
			{
				TextDrawHideForPlayer(playerid, ModTD[i]);
			}

			//Clear Edit Progress
			CancelSelectTextDraw(playerid);
			TogglePlayerControllable(playerid, 1);
			MySQL_SaveVehicleToys(vehicleid);
			
			PlayerPlaySound(playerid, 1145, 0.0, 0.0, 0.0);

			pData[playerid][pGetVTOYID] = -1;
			pData[playerid][pVtoySelect] = -1;

			GameTextForPlayer(playerid, "~g~~h~Vehicle Toy Position Updated~y~!", 4000, 5);
		}
	}
	return 1;
}

public EVF_OnPlayerEditDynamicObject(playerid, STREAMER_TAG_OBJECT: objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
	if(pData[playerid][EditingTreeID] != -1 && Iter_Contains(Trees, pData[playerid][EditingTreeID]))
	{
	    if(response == EDIT_RESPONSE_FINAL)
	    {
	        new etid = pData[playerid][EditingTreeID];
	        TreeData[etid][treeX] = x;
	        TreeData[etid][treeY] = y;
	        TreeData[etid][treeZ] = z;
	        TreeData[etid][treeRX] = rx;
	        TreeData[etid][treeRY] = ry;
	        TreeData[etid][treeRZ] = rz;

	        SetDynamicObjectPos(objectid, TreeData[etid][treeX], TreeData[etid][treeY], TreeData[etid][treeZ]);
	        SetDynamicObjectRot(objectid, TreeData[etid][treeRX], TreeData[etid][treeRY], TreeData[etid][treeRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, TreeData[etid][treeLabel], E_STREAMER_X, TreeData[etid][treeX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, TreeData[etid][treeLabel], E_STREAMER_Y, TreeData[etid][treeY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, TreeData[etid][treeLabel], E_STREAMER_Z, TreeData[etid][treeZ] + 1.5);

		    Tree_Save(etid);
	        pData[playerid][EditingTreeID] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new etid = pData[playerid][EditingTreeID];
	        SetDynamicObjectPos(objectid, TreeData[etid][treeX], TreeData[etid][treeY], TreeData[etid][treeZ]);
	        SetDynamicObjectRot(objectid, TreeData[etid][treeRX], TreeData[etid][treeRY], TreeData[etid][treeRZ]);
	        pData[playerid][EditingTreeID] = -1;
	    }
	}
	if(pData[playerid][EditingATMID] != -1 && Iter_Contains(ATMS, pData[playerid][EditingATMID]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new etid = pData[playerid][EditingATMID];
	        AtmData[etid][atmX] = x;
	        AtmData[etid][atmY] = y;
	        AtmData[etid][atmZ] = z;
	        AtmData[etid][atmRX] = rx;
	        AtmData[etid][atmRY] = ry;
	        AtmData[etid][atmRZ] = rz;

	        SetDynamicObjectPos(objectid, AtmData[etid][atmX], AtmData[etid][atmY], AtmData[etid][atmZ]);
	        SetDynamicObjectRot(objectid, AtmData[etid][atmRX], AtmData[etid][atmRY], AtmData[etid][atmRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, AtmData[etid][atmLabel], E_STREAMER_X, AtmData[etid][atmX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, AtmData[etid][atmLabel], E_STREAMER_Y, AtmData[etid][atmY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, AtmData[etid][atmLabel], E_STREAMER_Z, AtmData[etid][atmZ] + 0.3);

		    Atm_Save(etid);
	        pData[playerid][EditingATMID] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new etid = pData[playerid][EditingATMID];
	        SetDynamicObjectPos(objectid, AtmData[etid][atmX], AtmData[etid][atmY], AtmData[etid][atmZ]);
	        SetDynamicObjectRot(objectid, AtmData[etid][atmRX], AtmData[etid][atmRY], AtmData[etid][atmRZ]);
	        pData[playerid][EditingATMID] = -1;
	    }
	}
	if(pData[playerid][EditingMAPOID] != -1 && Iter_Contains(MAPO, pData[playerid][EditingMAPOID]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new mapoid = pData[playerid][EditingMAPOID];
	        MapoData[mapoid][mapoX] = x;
	        MapoData[mapoid][mapoY] = y;
	        MapoData[mapoid][mapoZ] = z;
	        MapoData[mapoid][mapoRX] = rx;
	        MapoData[mapoid][mapoRY] = ry;
	        MapoData[mapoid][mapoRZ] = rz;

	        SetDynamicObjectPos(objectid, MapoData[mapoid][mapoX], MapoData[mapoid][mapoY], MapoData[mapoid][mapoZ]);
	        SetDynamicObjectRot(objectid, MapoData[mapoid][mapoRX], MapoData[mapoid][mapoRY], MapoData[mapoid][mapoRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, MapoData[mapoid][mapoLabel], E_STREAMER_X, MapoData[mapoid][mapoX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, MapoData[mapoid][mapoLabel], E_STREAMER_Y, MapoData[mapoid][mapoY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, MapoData[mapoid][mapoLabel], E_STREAMER_Z, MapoData[mapoid][mapoZ] + 0.3);

		    Mapo_Save(mapoid);
	        pData[playerid][EditingMAPOID] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new mapoid = pData[playerid][EditingMAPOID];
	        SetDynamicObjectPos(objectid, MapoData[mapoid][mapoX], MapoData[mapoid][mapoY], MapoData[mapoid][mapoZ]);
	        SetDynamicObjectRot(objectid, MapoData[mapoid][mapoRX], MapoData[mapoid][mapoRY], MapoData[mapoid][mapoRZ]);
	        pData[playerid][EditingMAPOID] = -1;
	    }
	}
	if(pData[playerid][EditingMATEID] != -1 && Iter_Contains(Matext, pData[playerid][EditingMATEID]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new mtid = pData[playerid][EditingMATEID];
	        mtData[mtid][mtX] = x;
	        mtData[mtid][mtY] = y;
	        mtData[mtid][mtZ] = z;
	        mtData[mtid][mtRX] = rx;
	        mtData[mtid][mtRY] = ry;
	        mtData[mtid][mtRZ] = rz;

	        SetDynamicObjectPos(objectid, mtData[mtid][mtX], mtData[mtid][mtY], mtData[mtid][mtZ]);
	        SetDynamicObjectRot(objectid, mtData[mtid][mtRX], mtData[mtid][mtRY], mtData[mtid][mtRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, mtData[mtid][mtLabel], E_STREAMER_X, mtData[mtid][mtX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, mtData[mtid][mtLabel], E_STREAMER_Y, mtData[mtid][mtY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, mtData[mtid][mtLabel], E_STREAMER_Z, mtData[mtid][mtZ] + 1.5);

		    Matext_Save(mtid);
	        pData[playerid][EditingMATEID] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new mtid = pData[playerid][EditingMATEID];
	        SetDynamicObjectPos(objectid, mtData[mtid][mtX], mtData[mtid][mtY], mtData[mtid][mtZ]);
	        SetDynamicObjectRot(objectid, mtData[mtid][mtRX], mtData[mtid][mtRY], mtData[mtid][mtRZ]);
	        pData[playerid][EditingMATEID] = -1;
	    }
	}
	if(pData[playerid][EditingVENID] != -1 && Iter_Contains(Vending, pData[playerid][EditingVENID]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new venid = pData[playerid][EditingVENID];
	        vmData[venid][venX] = x;
	        vmData[venid][venY] = y;
	        vmData[venid][venZ] = z;
	        vmData[venid][venRX] = rx;
	        vmData[venid][venRY] = ry;
	        vmData[venid][venRZ] = rz;

	        SetDynamicObjectPos(objectid, vmData[venid][venX], vmData[venid][venY], vmData[venid][venZ]);
	        SetDynamicObjectRot(objectid, vmData[venid][venRX], vmData[venid][venRY], vmData[venid][venRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, vmData[venid][venLabel], E_STREAMER_X, vmData[venid][venX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, vmData[venid][venLabel], E_STREAMER_Y, vmData[venid][venY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, vmData[venid][venLabel], E_STREAMER_Z, vmData[venid][venZ] + 1.5);

		    Vending_Save(venid);
	        pData[playerid][EditingVENID] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new venid = pData[playerid][EditingVENID];
	        SetDynamicObjectPos(objectid, vmData[venid][venX], vmData[venid][venY], vmData[venid][venZ]);
	        SetDynamicObjectRot(objectid, vmData[venid][venRX], vmData[venid][venRY], vmData[venid][venRZ]);
	        pData[playerid][EditingVENID] = -1;
	    }
	}
	if(pData[playerid][EditingSPEEDCAM] != -1 && Iter_Contains(Speedcam, pData[playerid][EditingSPEEDCAM]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new camid = pData[playerid][EditingSPEEDCAM];
	        camData[camid][camX] = x;
	        camData[camid][camY] = y;
	        camData[camid][camZ] = z;
	        camData[camid][camRX] = rx;
	        camData[camid][camRY] = ry;
	        camData[camid][camRZ] = rz;

	        SetDynamicObjectPos(objectid, camData[camid][camX], camData[camid][camY], camData[camid][camZ]);
	        SetDynamicObjectRot(objectid, camData[camid][camRX], camData[camid][camRY], camData[camid][camRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, camData[camid][camLabel], E_STREAMER_X, camData[camid][camX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, camData[camid][camLabel], E_STREAMER_Y, camData[camid][camY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, camData[camid][camLabel], E_STREAMER_Z, camData[camid][camZ] + 3.5);

		    Speedcam_Save(camid);
	        pData[playerid][EditingSPEEDCAM] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new camid = pData[playerid][EditingSPEEDCAM];
	        SetDynamicObjectPos(objectid, camData[camid][camX], camData[camid][camY], camData[camid][camZ]);
	        SetDynamicObjectRot(objectid, camData[camid][camRX], camData[camid][camRY], camData[camid][camRZ]);
	        pData[playerid][EditingSPEEDCAM] = -1;
	    }
	}
	if(pData[playerid][EditingTRASHID] != -1 && Iter_Contains(Trash, pData[playerid][EditingTRASHID]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new trashid = pData[playerid][EditingTRASHID];
	        tmData[trashid][tmX] = x;
	        tmData[trashid][tmY] = y;
	        tmData[trashid][tmZ] = z;
	        tmData[trashid][tmRX] = rx;
	        tmData[trashid][tmRY] = ry;
	        tmData[trashid][tmRZ] = rz;

	        SetDynamicObjectPos(objectid, tmData[trashid][tmX], tmData[trashid][tmY], tmData[trashid][tmZ]);
	        SetDynamicObjectRot(objectid, tmData[trashid][tmRX], tmData[trashid][tmRY], tmData[trashid][tmRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, tmData[trashid][tmLabel], E_STREAMER_X, tmData[trashid][tmX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, tmData[trashid][tmLabel], E_STREAMER_Y, tmData[trashid][tmY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, tmData[trashid][tmLabel], E_STREAMER_Z, tmData[trashid][tmZ] + 0.5);

		    Trash_Save(trashid);
	        pData[playerid][EditingTRASHID] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new trashid = pData[playerid][EditingTRASHID];
	        SetDynamicObjectPos(objectid, tmData[trashid][tmX], tmData[trashid][tmY], tmData[trashid][tmZ]);
	        SetDynamicObjectRot(objectid, tmData[trashid][tmRX], tmData[trashid][tmRY], tmData[trashid][tmRZ]);
	        pData[playerid][EditingTRASHID] = -1;
	    }
	}
	if(pData[playerid][EditingSIGNAL] != -1 && Iter_Contains(Signal, pData[playerid][EditingSIGNAL]))
	{
		if(response == EDIT_RESPONSE_FINAL)
	    {
	        new sgid = pData[playerid][EditingSIGNAL];
	        sgData[sgid][sgX] = x;
	        sgData[sgid][sgY] = y;
	        sgData[sgid][sgZ] = z;
	        sgData[sgid][sgRX] = rx;
	        sgData[sgid][sgRY] = ry;
	        sgData[sgid][sgRZ] = rz;

	        SetDynamicObjectPos(objectid, sgData[sgid][sgX], sgData[sgid][sgY], sgData[sgid][sgZ]);
	        SetDynamicObjectRot(objectid, sgData[sgid][sgRX], sgData[sgid][sgRY], sgData[sgid][sgRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, sgData[sgid][sgLabel], E_STREAMER_X, sgData[sgid][sgX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, sgData[sgid][sgLabel], E_STREAMER_Y, sgData[sgid][sgY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, sgData[sgid][sgLabel], E_STREAMER_Z, sgData[sgid][sgZ] + 3.5);

		    Signal_Save(sgid);
	        pData[playerid][EditingSIGNAL] = -1;
	    }

	    else if(response == EDIT_RESPONSE_CANCEL)
	    {
	        new sgid = pData[playerid][EditingSIGNAL];
	        SetDynamicObjectPos(objectid, sgData[sgid][sgX], sgData[sgid][sgY], sgData[sgid][sgZ]);
	        SetDynamicObjectRot(objectid, sgData[sgid][sgRX], sgData[sgid][sgRY], sgData[sgid][sgRZ]);
	        pData[playerid][EditingSIGNAL] = -1;
	    }
	}
	if(pData[playerid][pGetPAYPHONEID] != -1 && Iter_Contains(Payphone, pData[playerid][pGetPAYPHONEID]))
	{
		if(response == EDIT_RESPONSE_FINAL)
		{
			new ppid = pData[playerid][pGetPAYPHONEID];

	        ppData[ppid][ppX] = x;
	        ppData[ppid][ppY] = y;
	        ppData[ppid][ppZ] = z;

	        ppData[ppid][ppRX] = rx;
	        ppData[ppid][ppRY] = ry;
	        ppData[ppid][ppRZ] = rz;

	        SetDynamicObjectPos(objectid, ppData[ppid][ppX], ppData[ppid][ppY], ppData[ppid][ppZ]);
	        SetDynamicObjectRot(objectid, ppData[ppid][ppRX], ppData[ppid][ppRY], ppData[ppid][ppRZ]);

			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, ppData[ppid][ppLabel], E_STREAMER_X, ppData[ppid][ppX]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, ppData[ppid][ppLabel], E_STREAMER_Y, ppData[ppid][ppY]);
			Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, ppData[ppid][ppLabel], E_STREAMER_Z, ppData[ppid][ppZ] + 1.0);

		    Payphone_Save(ppid);
	        pData[playerid][pGetPAYPHONEID] = -1;
		}
		else if(response == EDIT_RESPONSE_CANCEL)
		{
			new ppid = pData[playerid][pGetPAYPHONEID];

	        SetDynamicObjectPos(objectid, ppData[ppid][ppX], ppData[ppid][ppY], ppData[ppid][ppZ]);
	        SetDynamicObjectRot(objectid, ppData[ppid][ppRX], ppData[ppid][ppRY], ppData[ppid][ppRZ]);

	        pData[playerid][pGetPAYPHONEID] = -1;
		}
	}
	if(pData[playerid][gEditID] != -1 && Iter_Contains(Gates, pData[playerid][gEditID]))
	{
		new id = pData[playerid][gEditID];
		if(response == EDIT_RESPONSE_UPDATE)
		{
			SetDynamicObjectPos(objectid, x, y, z);
			SetDynamicObjectRot(objectid, rx, ry, rz);
		}
		else if(response == EDIT_RESPONSE_CANCEL)
		{
			SetDynamicObjectPos(objectid, gPosX[playerid], gPosY[playerid], gPosZ[playerid]);
			SetDynamicObjectRot(objectid, gRotX[playerid], gRotY[playerid], gRotZ[playerid]);
			gPosX[playerid] = 0; gPosY[playerid] = 0; gPosZ[playerid] = 0;
			gRotX[playerid] = 0; gRotY[playerid] = 0; gRotZ[playerid] = 0;
			Servers(playerid, " You have canceled editing gate ID %d.", id);
			Gate_Save(id);
		}
		else if(response == EDIT_RESPONSE_FINAL)
		{
			SetDynamicObjectPos(objectid, x, y, z);
			SetDynamicObjectRot(objectid, rx, ry, rz);
			if(pData[playerid][gEdit] == 1)
			{
				gData[id][gCX] = x;
				gData[id][gCY] = y;
				gData[id][gCZ] = z;
				gData[id][gCRX] = rx;
				gData[id][gCRY] = ry;
				gData[id][gCRZ] = rz;
				if(IsValidDynamic3DTextLabel(gData[id][gText])) DestroyDynamic3DTextLabel(gData[id][gText]);
				new str[64];
				format(str, sizeof(str), "Gate ID: %d", id);
				gData[id][gText] = CreateDynamic3DTextLabel(str, COLOR_WHITE, gData[id][gCX], gData[id][gCY], gData[id][gCZ], 10.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 10.0);
				
				pData[playerid][gEditID] = -1;
				pData[playerid][gEdit] = 0;
				Servers(playerid, " You have finished editing gate ID %d's closing position.", id);
				gData[id][gStatus] = 0;
				Gate_Save(id);
			}
			else if(pData[playerid][gEdit] == 2)
			{
				gData[id][gOX] = x;
				gData[id][gOY] = y;
				gData[id][gOZ] = z;
				gData[id][gORX] = rx;
				gData[id][gORY] = ry;
				gData[id][gORZ] = rz;
				
				pData[playerid][gEditID] = -1;
				pData[playerid][gEdit] = 0;
				Servers(playerid, " You have finished editing gate ID %d's opening position.", id);

				gData[id][gStatus] = 1;
				Gate_Save(id);
			}
		}
	}
	if(response == EDIT_RESPONSE_CANCEL)
    {
        ResetEditing(playerid);
    }
	return 1;
}

public OnPlayerEnterDynamicArea(playerid, areaid)
{
	if(IsPlayerConnected(playerid))
	{
		foreach(new bbid : Boombox)
		{
			if(Iter_Contains(Boombox, bbid))
			{
				if(areaid == bbData[bbid][bbAreaid])
				{
					Info(playerid, "Kamu telah memasuki area boombox (ID: %d)", bbid);
					PlayAudioStreamForPlayer(playerid, bbData[bbid][bbUrl], bbData[bbid][bbPosX], bbData[bbid][bbPosY], bbData[bbid][bbPosZ], 30.0, 1);
				}
			}
		}
		foreach(new bid : Bisnis)
		{
			if(Iter_Contains(Bisnis, bid))
			{
				if(areaid == bData[bid][bAreaid])
				{
					if(strcmp(bData[bid][bUrl], "-"))
					{
						PlayAudioStreamForPlayer(playerid, bData[bid][bUrl], bData[bid][bIntposX], bData[bid][bIntposY], bData[bid][bIntposZ], 30.0, 1);
					}
					else
					{
						StopAudioStreamForPlayer(playerid);
					}
				}
			}
		}
		for(new ptid = 0; ptid < 10; ptid++)
		{
			if(areaid == PaytollAreaid[ptid])
			{
				GameTextForPlayer(playerid, "~w~~h~PAYTOLL AREA~n~~r~~h~ /PAYTOLL ~n~~w~~h~TO OPEN TOLL GATE", 3000, 4);
			}
		}
	}
	return 1;
}

public OnPlayerLeaveDynamicArea(playerid, areaid)
{
	if(IsPlayerConnected(playerid))
	{
		foreach(new bbid : Boombox)
		{
			if(Iter_Contains(Boombox, bbid))
			{
				if(areaid == bbData[bbid][bbAreaid])
				{
					StopAudioStreamForPlayer(playerid);
				}
			}
		}
		foreach(new bid : Bisnis)
		{
			if(Iter_Contains(Bisnis, bid))
			{
				if(areaid == bData[bid][bAreaid])
				{
					StopAudioStreamForPlayer(playerid);
				}
			}
		}
		foreach(new ppid : Payphone)
		{
			if(Iter_Contains(Payphone, ppid))
			{
				if(areaid == ppData[ppid][ppAreaid])
				{
					if(pData[playerid][pGetPAYPHONEID] != -1)
					{
						new caller = pData[playerid][pCall];
						if(IsPlayerConnected(caller) && caller != INVALID_PLAYER_ID)
						{
							pData[caller][pCall] = INVALID_PLAYER_ID;
							SetPlayerSpecialAction(caller, SPECIAL_ACTION_STOPUSECELLPHONE);
							SendNearbyMessage(caller, 20.0, COLOR_PURPLE, "* %s puts away their cellphone.", ReturnName(caller));
							
							pData[playerid][pCall] = INVALID_PLAYER_ID;
							SendNearbyMessage(playerid, 20.0, COLOR_PURPLE, "* %s puts away their payphone.", ReturnName(playerid));
							SetPlayerSpecialAction(playerid, SPECIAL_ACTION_STOPUSECELLPHONE);
							
							Info(playerid, "Kamu terlalu jauh dari jarak payphone, dan panggilan dimatikan");
							
							pData[playerid][pGetPAYPHONEID] = -1;
							ppData[ppid][ppStatus] = 0;

							Payphone_Refresh(ppid);
							Payphone_Save(ppid);
						}
					}
				}
			}
		}
	}
	return 1;
}

/*
public OnPlayerEnterDynamicCP(playerid, checkpointid)
{
	return 1;
}
*/

public OnPlayerEnterRaceCheckpoint(playerid)
{
	if(pData[playerid][pTrackCar] == 1)
	{
		Info(playerid, "Anda telah berhasil menemukan kendaraan anda!");
		pData[playerid][pTrackCar] = 0;
		DisablePlayerRaceCheckpoint(playerid);
	}
	if(pData[playerid][pTrackHouse] == 1)
	{
		Info(playerid, "Anda telah berhasil menemukan rumah anda!");
		pData[playerid][pTrackHouse] = 0;
		DisablePlayerRaceCheckpoint(playerid);
	}
	if(pData[playerid][pTrackBisnis] == 1)
	{
		Info(playerid, "Anda telah berhasil menemukan bisnis anda!");
		pData[playerid][pTrackBisnis] = 0;
		DisablePlayerRaceCheckpoint(playerid);
	}
	if(pData[playerid][pMissionBiz] > -1 || pData[playerid][pMissionVen] > -1)
	{
		DisablePlayerRaceCheckpoint(playerid);
		Info(playerid, "Anda telah berhasil sampai di tempat tujuan (/unloadbox).");
	}
	if(pData[playerid][pPizzaCP] > -1)
	{
		DisablePlayerRaceCheckpoint(playerid);
		Info(playerid, "Kamu telah sampai ditujuan, gunakan /droppizza untuk menaruh pizza.");
	}
	DisablePlayerRaceCheckpoint(playerid);
	return 1;
}

public OnPlayerExitVehicle(playerid, vehicleid)
{
	FactionServices_OnVehicleExit(playerid,vehicleid);
	pData[playerid][pClikmap] = 0;

	return 1;
}

public OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ)
{
	if(pData[playerid][pAdmin] != 0 && pData[playerid][pAdminDuty] != 0)
	{
		new Float:a;
        if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
        {
            new vehicleid = GetPlayerVehicleID(playerid);
            GetVehicleZAngle(vehicleid, a);
            SetVehiclePos(vehicleid, fX, fY, fZ + 0.5);
            SetVehicleZAngle(vehicleid, a);
            SetVehicleVirtualWorld(vehicleid, 0);
            LinkVehicleToInterior(vehicleid, 0);
            SetPlayerInterior(playerid, 0);
            SetPlayerVirtualWorld(playerid, 0);
        }
        else
        {
            GetPlayerFacingAngle(playerid, a);
            SetPlayerPosition(playerid, fX, fY, fZ, a, 0);
            SetPlayerVirtualWorld(playerid, 0);
        }
		Info(playerid, "Kamu telah diteleport menuju tempat yang telah ditandai");
	}
	foreach (new i : Player)
	{
		if(pData[i][pClikmap] == pData[playerid][pClikmap] && pData[playerid][pClikmap] != 0 && pData[i][pClikmap] != 0)
		{
			SetPlayerCheckpoint(i, fX, fY, fZ, 3.0);
			Info(i, "Waypoint Sharing, Lihat pada map.");
		}
    }
	return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    if(FS_HandleTruckCP(playerid)) return 1;
    new playerState = GetPlayerState(playerid);
    if(RobBankProgress[playerid] == 1)
    {
    	if(playerState == PLAYER_STATE_ONFOOT || playerState == PLAYER_STATE_DRIVER)
    	{
    		if(IsPlayerInRangeOfPoint(playerid, 3.5, 1458.35, -1024.54, 23.82))
    		{
    			RobBankStatus = 1;
    			RobBankText[1] = CreateDynamic3DTextLabel(""YELLOW_E"[ROBBANK]\n"WHITE_E"/placebomb", COLOR_YELLOW, -990.61, 1468.34, 1332.02, 3.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1); // Placed Bomb
    			DisablePlayerCheckpoint(playerid);
    			Info(playerid, "Kamu sudah sampai didepan Bank of Los Santos, lanjutkan dengan pergi kedalam inside bank");
    		}
    	}
    }
    if(pData[playerid][pJob] == 5 || pData[playerid][pJob2] == 5)
	{
		if(pData[playerid][pMinerStatus] > 0)
		{
			if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT)
			{
				if(IsPlayerInRangeOfPoint(playerid, 4.5, 606.96, 866.46, -40.37))
				{
					DisablePlayerCheckpoint(playerid);
					ApplyAnimation(playerid,"BOMBER","BOM_Plant",4.0, 0, 0, 0, 0, 0, 1);
					SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
					RemovePlayerAttachedObject(playerid, 9);
					AddPlayerSalary(playerid, "Job (Miner)", jobminerprice);
					Info(playerid, "Job (Miner) "GREEN_E"%s"WHITE_E" telah ditambakan ke salary anda!", FormatMoney(jobminerprice));
					
					pData[playerid][pMinerStatus] = 0;
					pData[playerid][pMinerProgres] = 0;

					pData[playerid][pJobTime] = 78;
					pData[playerid][pHunger] -= 3;
					pData[playerid][pEnergy] -= 6;
					
					Component += 25;
					Server_Save();
				}
			}
		}
	}
    if(pData[playerid][pJob] == 8 || pData[playerid][pJob2] == 8) //TAKE GAS
    {
    	if(playerState == PLAYER_STATE_DRIVER)
    	{
    		if(HaulingType[playerid] == 1)
    		{
			    if(IsPlayerInRangeOfPoint(playerid, 15.0,  2781.00, -2493.73, 13.75))
			    {
			    	new randgas = Iter_Random(GStation);
			    	AttachTrailerToVehicle(VehHauling[playerid], GetPlayerVehicleID(playerid));
			    	DisablePlayerCheckpoint(playerid);
			    	SetPVarInt(playerid, "RandGAS", randgas);
			    	SetPlayerCheckpoint(playerid, gsData[randgas][gsPosX], gsData[randgas][gsPosY], gsData[randgas][gsPosZ], 4.5);
			    	Info(playerid, "Sukses terpasang! kamu harus membawa trailer sampai tempat tujuan");
			    }
		    }
	    }
	}
    if(pData[playerid][pJob] == 8 || pData[playerid][pJob2] == 8) //TAKE DEALER
    {
    	if(playerState == PLAYER_STATE_DRIVER)
    	{
    		if(HaulingType[playerid] == 2)
    		{
    			if(IsAHaulingVeh(GetPlayerVehicleID(playerid)))
    			{
				    if(IsPlayerInRangeOfPoint(playerid, 15.0, 2781.44, -2455.97, 13.73))
				    {
						new deid = pData[playerid][pGetDEIDHAULING];
						AttachTrailerToVehicle(VehHauling[playerid], GetPlayerVehicleID(playerid));
				    	DisablePlayerCheckpoint(playerid);
				    	SetPlayerCheckpoint(playerid, drData[deid][dVehX], drData[deid][dVehY], drData[deid][dVehZ], 4.5);
						Info(playerid, "Kamu akan mengantar menuju dealer yang berlokasi di %s yang berjarak %0.0fm", GetLocation(drData[deid][dVehX], drData[deid][dVehY], drData[deid][dVehZ]), GetPlayerDistanceFromPoint(playerid, drData[deid][dVehX], drData[deid][dVehY], drData[deid][dVehZ]));
				    }
				}
		    }
	    }
	}
	if(pData[playerid][pJob] == 8 || pData[playerid][pJob2] == 8) //SAMPAI SELESAI ANTAR GAS
	{
		if(playerState == PLAYER_STATE_DRIVER)
		{
			if(HaulingType[playerid] == 1)
			{
				new gsrand = GetPVarInt(playerid, "RandGAS");
				if(IsPlayerInRangeOfPoint(playerid, 4.5, gsData[gsrand][gsPosX], gsData[gsrand][gsPosY], gsData[gsrand][gsPosZ]))
				{
					DetachTrailerFromVehicle(GetPlayerVehicleID(playerid));

					DestroyVehicle(VehHauling[playerid]);

					DisablePlayerCheckpoint(playerid);
					GivePlayerMoneyEx(playerid, haulingprice1);
					Info(playerid, "Kamu berhasil mengantar trailer sampai tempat tujuan, dan mendapatkan uang sejumlah {00FF00}%s", FormatMoney(haulingprice1));

					VehHauling[playerid] = -1;
					HaulingType[playerid] = 0;
					pData[playerid][pJobTime] = 60;
					pData[playerid][pHunger] -= 10;
					pData[playerid][pEnergy] -= 15;
					gsData[gsrand][gsStock] += 5;

					GStation_Save(gsrand);
					GStation_Refresh(gsrand);
				}
			}
		}
	}
	if(pData[playerid][pJob] == 8 || pData[playerid][pJob2] == 8) //SAMPAI SELESAI ANTAR DEALER
	{
		if(playerState == PLAYER_STATE_DRIVER)
		{
			if(HaulingType[playerid] == 2)
			{
				new deid = pData[playerid][pGetDEIDHAULING];
				if(IsPlayerInRangeOfPoint(playerid, 4.5, drData[deid][dVehX], drData[deid][dVehY], drData[deid][dVehZ]))
				{
					DetachTrailerFromVehicle(GetPlayerVehicleID(playerid));

					DestroyVehicle(VehHauling[playerid]);

					DisablePlayerCheckpoint(playerid);
					GivePlayerMoneyEx(playerid, haulingprice2);

					VehHauling[playerid] = -1;
					HaulingType[playerid] = 0;

					pData[playerid][pGetDEIDHAULING] = -1;

					drData[deid][dStock] += 5;
					drData[deid][dMoney] -= 20000;

					pData[playerid][pJobTime] = 60;
					pData[playerid][pHunger] -= 10;
					pData[playerid][pEnergy] -= 15;
					
					Dealer_Save(deid);
					Dealer_Refresh(deid);
					Info(playerid, "Kamu berhasil mengisi "RED_E"5"WHITE_E" stock dealer ini, dan mendapatkan bayar sejumlah {00FF00}%s", FormatMoney(haulingprice2));
				}
			}
		}
	}
	if(pData[playerid][pJob] == 12 || pData[playerid][pJob2] == 12)
	{
		if(pData[playerid][pDrugDealer] == 1)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.5, 2167.21, -1672.69, 15.07))
			{
				pData[playerid][pDrugDealer] = 0;
				pData[playerid][pJobTime] = 30;
				pData[playerid][pHunger] -= 10;
				pData[playerid][pEnergy] -= 15;
				
				DisablePlayerCheckpoint(playerid);
				GivePlayerMoneyEx(playerid, drugdealerprice1);
				pData[playerid][pDrugDealer] = 0;
				
				Marijuana += 20;
				Server_AddIllegalMoney(500);
				Info(playerid, "Kamu telah mengantar paket Marijuana sampai tujuan, dan mendapatkan bayaran "GREEN_E"%s"WHITE_E"", FormatMoney(drugdealerprice1));
			}
		}
		if(pData[playerid][pDrugDealer] == 2)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.5, 2167.21, -1672.69, 15.07))
			{
				pData[playerid][pDrugDealer] = 0;
				pData[playerid][pHunger] -= 10;
				pData[playerid][pEnergy] -= 15;

				DisablePlayerCheckpoint(playerid);
				GivePlayerMoneyEx(playerid, drugdealerprice2);
				pData[playerid][pDrugDealer] = 0;
				
				Ephedrine += 20;
				Server_AddIllegalMoney(500);
				Info(playerid, "Kamu telah mengantar paket Raw Ephedrine sampai tujuan, dan mendapatkan bayaran "GREEN_E"%s"WHITE_E"", FormatMoney(drugdealerprice2));
			}
		}
		else if(pData[playerid][pDrugDealer] == 3)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.5, 2351.82, -1168.90, 27.98))
			{
				pData[playerid][pDrugDealer] = 0;

				pData[playerid][pJobTime] = 60;
				pData[playerid][pHunger] -= 10;
				pData[playerid][pEnergy] -= 15;

				DisablePlayerCheckpoint(playerid);
				GivePlayerMoneyEx(playerid, drugdealerprice3);

				Cocaine += 20;
				Server_AddIllegalMoney(500);
				Info(playerid, "Kamu telah mengantar paket Cocaine sampai tujuan, dan mendapatkan bayaran "GREEN_E"%s"WHITE_E"", FormatMoney(drugdealerprice3));
			}
		}
	}
	if(pData[playerid][pJob] == 13 || pData[playerid][pJob2] == 13)
	{
		if(pData[playerid][pSmuggleMats] == 1)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.5, 2288.09, -1105.65, 37.97))
			{
				DisablePlayerCheckpoint(playerid);

				pData[playerid][pSmuggleMats] = 0;
				pData[playerid][pMaterial] += 15;

				Info(playerid, "Kamu telah mengantar mats kegudang, dan mendapatkan "YELLOW_E"15"WHITE_E" material");
			}
		}
	}
	if(pData[playerid][pJob] == 13 || pData[playerid][pJob2] == 13)
	{
		if(pData[playerid][pSmuggleMats] == 2)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.5, 2173.21, -2264.15, 13.34))
			{
				DisablePlayerCheckpoint(playerid);

				pData[playerid][pSmuggleMats] = 0;
				pData[playerid][pMaterial] += 15;

				Info(playerid, "Kamu telah mengantar mats kegudang, dan mendapatkan "YELLOW_E"15"WHITE_E" material");
			}
		}
	}
	if(pData[playerid][pGetSIM] == 1)
    {
        new vehicleid = GetPlayerVehicleID(playerid);
        if(FS_IsDriverExamCar(playerid,vehicleid))
        {
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint1))
            {
                SetPlayerCheckpoint(playerid, getsimpoint2, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint2))
            {
                SetPlayerCheckpoint(playerid, getsimpoint3, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint3))
            {
                SetPlayerCheckpoint(playerid, getsimpoint4, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint4))
            {
                SetPlayerCheckpoint(playerid, getsimpoint5, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint5))
            {
                SetPlayerCheckpoint(playerid, getsimpoint6, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint6))
            {
                SetPlayerCheckpoint(playerid, getsimpoint7, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint7))
            {
                SetPlayerCheckpoint(playerid, getsimpoint8, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint8))
            {
                SetPlayerCheckpoint(playerid, getsimpoint9, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint9))
            {
                SetPlayerCheckpoint(playerid, getsimpoint10, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint10))
            {
                SetPlayerCheckpoint(playerid, getsimpoint11, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint11))
            {
                SetPlayerCheckpoint(playerid, getsimpoint12, 3.0);
            }
            if (IsPlayerInRangeOfPoint(playerid, 3.0,getsimpoint12))
            {
                new sext[40], mstr[128];
                if(pData[playerid][pGender] == 1) { sext = "Laki-Laki"; } else { sext = "Perempuan"; }
                format(mstr, sizeof(mstr), "{FFFFFF}Nama: %s\nNegara: San Andreas\nTgl Lahir: %s\nJenis Kelamin: %s\nBerlaku hingga 14 hari!", pData[playerid][pName], pData[playerid][pAge], sext);
                ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Driving License", mstr, "Tutup", "");
                Info(playerid,"Selamat! kamu berhasil menyelesaikan sekolah tes mengemudi.");
                pData[playerid][pDriveLic] = 1;
                pData[playerid][pDriveLicTime] = gettime() + (15 * 86400);
                UpdatePlayerData(playerid);
                FS_FinishDriverExam(playerid,vehicleid);
            }
        }
    }
	if(pData[playerid][pSideJob] == 1)
	{
		new vehicleid = GetPlayerVehicleID(playerid);
		if(GetVehicleModel(vehicleid) == 574)
		{
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint1))
			{
				SetPlayerCheckpoint(playerid, sweperpoint2, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint2))
			{
				SetPlayerCheckpoint(playerid, sweperpoint3, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint3))
			{
				SetPlayerCheckpoint(playerid, sweperpoint4, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint4))
			{
				SetPlayerCheckpoint(playerid, sweperpoint5, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint5))
			{
				SetPlayerCheckpoint(playerid, sweperpoint6, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint6))
			{
				SetPlayerCheckpoint(playerid, sweperpoint7, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint7))
			{
				SetPlayerCheckpoint(playerid, sweperpoint8, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint8))
			{
				SetPlayerCheckpoint(playerid, sweperpoint9, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint9))
			{
				SetPlayerCheckpoint(playerid, sweperpoint10, 3.0);
				//GameTextForPlayer(playerid, "~g~Bersih!", 1000, 3);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,sweperpoint10))
			{
				pData[playerid][pSideJob] = 0;
				pData[playerid][pSideJobTime] = 180;
				DisablePlayerCheckpoint(playerid);
				AddPlayerSalary(playerid, "Sidejob(Sweeper)", sjsweeper);
				Info(playerid, "Sidejob(Sweeper) telah masuk ke pending salary anda!");
				RemovePlayerFromVehicle(playerid);
				SetTimerEx("RespawnPV", 3000, false, "d", vehicleid);
			}
		}
	}
	if(pData[playerid][pSideJob] == 2)
	{
		new vehicleid = GetPlayerVehicleID(playerid);
		if(GetVehicleModel(vehicleid) == 431)
		{
			if(pData[playerid][pBusRoute] == 1)
			{
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket1))
				{
					SetPlayerCheckpoint(playerid, buspointmarket2, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket2))
				{
					SetPlayerCheckpoint(playerid, buspointmarket3, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket3))
				{
					SetPlayerCheckpoint(playerid, buspointmarket4, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket4))
				{
					SetPlayerCheckpoint(playerid, buspointmarket5, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket5))
				{
					SetPlayerCheckpoint(playerid, buspointmarket6, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket6))
				{
					SetPlayerCheckpoint(playerid, buspointmarket7, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket7))
				{
					SetPlayerCheckpoint(playerid, buspointmarket8, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket8))
				{
					SetPlayerCheckpoint(playerid, buspointmarket9, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket9))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointmarket10, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket10))
				{
					SetPlayerCheckpoint(playerid, buspointmarket11, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket11))
				{
					SetPlayerCheckpoint(playerid, buspointmarket12, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket12))
				{
					SetPlayerCheckpoint(playerid, buspointmarket13, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket13))
				{
					SetPlayerCheckpoint(playerid, buspointmarket14, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket14))
				{
					SetPlayerCheckpoint(playerid, buspointmarket15, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket15))
				{
					SetPlayerCheckpoint(playerid, buspointmarket16, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket16))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointmarket17, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket17))
				{
					SetPlayerCheckpoint(playerid, buspointmarket18, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket18))
				{
					SetPlayerCheckpoint(playerid, buspointmarket19, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket19))
				{
					SetPlayerCheckpoint(playerid, buspointmarket20, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket20))
				{
					SetPlayerCheckpoint(playerid, buspointmarket21, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket21))
				{
					SetPlayerCheckpoint(playerid, buspointmarket22, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket22))
				{
					SetPlayerCheckpoint(playerid, buspointmarket23, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket23))
				{
					SetPlayerCheckpoint(playerid, buspointmarket24, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket24))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointmarket25, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket25))
				{
					SetPlayerCheckpoint(playerid, buspointmarket26, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket26))
				{
					SetPlayerCheckpoint(playerid, buspointmarket27, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket27))
				{
					SetPlayerCheckpoint(playerid, buspointmarket28, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket28))
				{
					SetPlayerCheckpoint(playerid, buspointmarket29, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket29))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointmarket30, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket30))
				{
					SetPlayerCheckpoint(playerid, buspointmarket31, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket31))
				{
					SetPlayerCheckpoint(playerid, buspointmarket32, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket32))
				{
					SetPlayerCheckpoint(playerid, buspointmarket33, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket33))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointmarket34, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket34))
				{
					SetPlayerCheckpoint(playerid, buspointmarket35, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket35))
				{
					SetPlayerCheckpoint(playerid, buspointmarket36, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket36))
				{
					SetPlayerCheckpoint(playerid, buspointmarket37, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket37))
				{
					SetPlayerCheckpoint(playerid, buspointmarket38, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket38))
				{
					pData[playerid][pSideJob] = 0;
					pData[playerid][pSideJobTime] = 300;
					pData[playerid][pBusRoute] = 0;
					DisablePlayerCheckpoint(playerid);
					AddPlayerSalary(playerid, "Sidejob(Bus)", sjbus);
					Info(playerid, "Sidejob(Bus) telah masuk ke pending salary anda!");
					RemovePlayerFromVehicle(playerid);
					SetTimerEx("RespawnPV", 3000, false, "d", vehicleid);
				}
			}
			else if(pData[playerid][pBusRoute] == 2)
			{
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor1))
				{
					SetPlayerCheckpoint(playerid, buspointelcor2, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor2))
				{
					SetPlayerCheckpoint(playerid, buspointelcor3, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor3))
				{
					SetPlayerCheckpoint(playerid, buspointelcor4, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor4))
				{
					SetPlayerCheckpoint(playerid, buspointelcor5, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor5))
				{
					SetPlayerCheckpoint(playerid, buspointelcor6, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor6))
				{
					SetPlayerCheckpoint(playerid, buspointelcor7, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor7))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointelcor8, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor8))
				{
					SetPlayerCheckpoint(playerid, buspointelcor9, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor9))
				{
					SetPlayerCheckpoint(playerid, buspointelcor10, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor10))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointelcor11, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor11))
				{
					SetPlayerCheckpoint(playerid, buspointelcor12, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor12))
				{
					SetPlayerCheckpoint(playerid, buspointelcor13, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor13))
				{
					SetPlayerCheckpoint(playerid, buspointelcor14, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor14))
				{
					SetPlayerCheckpoint(playerid, buspointelcor15, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor15))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointelcor16, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor16))
				{
					SetPlayerCheckpoint(playerid, buspointelcor17, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor17))
				{
					SetPlayerCheckpoint(playerid, buspointelcor18, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor18))
				{
					SetPlayerCheckpoint(playerid, buspointelcor19, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor19))
				{
					SetPlayerCheckpoint(playerid, buspointelcor20, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor20))
				{
					SetPlayerCheckpoint(playerid, buspointelcor21, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor21))
				{
					pData[playerid][pBuswaiting] = true;
					pData[playerid][pBustime] = 10;
					ShowNotifInfo(playerid, "Mohon Tunggu Selama 10 Detik Untuk Melakukan Perjalanan", 10000);
					PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);
					//SetPlayerCheckpoint(playerid, buspointelcor22, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor22))
				{
					SetPlayerCheckpoint(playerid, buspointelcor23, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor23))
				{
					SetPlayerCheckpoint(playerid, buspointelcor24, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor24))
				{
					SetPlayerCheckpoint(playerid, buspointelcor25, 7.0);
				}
				if (IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor25))
				{
					pData[playerid][pSideJob] = 0;
					pData[playerid][pSideJobTime] = 300;
					pData[playerid][pBusRoute] = 0;
					DisablePlayerCheckpoint(playerid);
					AddPlayerSalary(playerid, "Sidejob(Bus)", sjbus);
					Info(playerid, "Sidejob(Bus) telah masuk ke pending salary anda!");
					RemovePlayerFromVehicle(playerid);
					SetTimerEx("RespawnPV", 3000, false, "d", vehicleid);
				}
			}
		}
	}
	if(pData[playerid][pSideJob] == 3)
	{
		new vehicleid = GetPlayerVehicleID(playerid);
		if(GetVehicleModel(vehicleid) == 530)
		{
			if (IsPlayerInRangeOfPoint(playerid, 4.0, forpoint1))
			{
				SetPlayerCheckpoint(playerid, 2400.02, -2565.49, 13.21, 4.0);
				TogglePlayerControllable(playerid, 0);
				GameTextForPlayer(playerid, "~w~MEMUAT ~g~BARANG...", 5000, 3);
				SetTimerEx("JobForklift", 3000, false, "i", playerid);
				return 1;
			}
			if (IsPlayerInRangeOfPoint(playerid, 4.0, forpoint2))
			{
				SetPlayerCheckpoint(playerid, 2752.89, -2392.60, 13.64, 4.0);
				TogglePlayerControllable(playerid, 0);
				GameTextForPlayer(playerid, "~w~MELETAKKAN ~g~BARANG...", 5000, 3);
				SetTimerEx("JobForklift", 3000, false, "i", playerid);
				return 1;
			}
			if(IsPlayerInRangeOfPoint(playerid, 4.0, forpoint3))
			{
				pData[playerid][pSideJob] = 0;
				pData[playerid][pSideJobTime] = 180;
				DisablePlayerCheckpoint(playerid);
				AddPlayerSalary(playerid, "Sidejob(Forklift)", sjforklift);
				Info(playerid, "Sidejob(Forklift) telah masuk ke pending salary anda!");
				RemovePlayerFromVehicle(playerid);
				SetTimerEx("RespawnPV", 3000, false, "d", vehicleid);
				return 1;
			}
		}
	}
	if(pData[playerid][pSideJob] == 4)
	{
		new vehicleid = GetPlayerVehicleID(playerid);
		if(GetVehicleModel(vehicleid) == 572)
		{
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint1))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint2, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint2))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint3, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint3))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint4, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint4))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint5, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint5))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint6, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint6))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint7, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint7))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint8, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint8))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint9, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint9))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint10, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint10))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint11, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint11))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint12, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint12))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint13, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint13))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint14, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint14))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint15, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint15))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint16, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint16))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint17, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint17))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint18, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint18))
			{
				InfoTD_MSG(playerid, 3000, "Rumput terpotong");
				SetPlayerCheckpoint(playerid, rumputpoint19, 3.0);
			}
			if (IsPlayerInRangeOfPoint(playerid, 3.0,rumputpoint19))
			{
				pData[playerid][pSideJob] = 0;
				pData[playerid][pSideJobTime] = 180;
				DisablePlayerCheckpoint(playerid);
				AddPlayerSalary(playerid, "Sidejob(Lawn Mower)", sjmower);
				Info(playerid, "Sidejob(Lawn Mower) telah masuk ke pending salary anda!");
				RemovePlayerFromVehicle(playerid);
				SetTimerEx("RespawnPV", 3000, false, "d", vehicleid);
			}
		}
	}
	//DisablePlayerCheckpoint(playerid);
	return 1;
}

public OnPlayerLeaveCheckpoint(playerid)
{
	if(pData[playerid][pBusRoute] && IsABusVeh(GetPlayerVehicleID(playerid)))
	{
		pData[playerid][pBuswaiting] = false;
		HideNotifBoxinfo(playerid);
	}
	return 1;
}

forward JobForklift(playerid);
public JobForklift(playerid)
{
	TogglePlayerControllable(playerid, 1);
	GameTextForPlayer(playerid, "~w~SELESAI!", 5000, 3);
}

forward Sick_HideRedScreen(playerid);
public Sick_HideRedScreen(playerid)
{
	if(IsPlayerConnected(playerid))
		PlayerTextDrawHide(playerid, StressRedScreen[playerid]);
	return 1;
}

public EVF_OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    FactionGarage_HandleKey(playerid, newkeys);
    if((newkeys & KEY_SECONDARY_ATTACK) && pData[playerid][pInjured] == 0)
    {
        if(Backpack_TryInteractDropped(playerid))
            return 1;
    }
    // Inventory world drops require crouch + the normal interaction key.
    if((newkeys & KEY_CROUCH) && (newkeys & KEY_SECONDARY_ATTACK) &&
        pData[playerid][pInjured] == 0)
    {
        if(Inventory_TryPickupNearbyDrop(playerid))
            return 1;
    }
	if(pData[playerid][pSick] == 1 && GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && (newkeys & KEY_SPRINT))
	{
		ApplyAnimation(playerid, "PED", "FALL_front", 4.1, 0, 1, 1, 0, 900, 1);
	}
	if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && (newkeys & KEY_NO))
	{
	    if(pData[playerid][CarryingLumber])
		{
			Player_DropLumber(playerid);
		}
	}
	if((newkeys & KEY_SECONDARY_ATTACK))
    {
		foreach(new did : Doors)
		{
			if(IsPlayerInRangeOfPoint(playerid, 2.8, dData[did][dExtposX], dData[did][dExtposY], dData[did][dExtposZ]))
			{
				if(dData[did][dIntposX] == 0.0 && dData[did][dIntposY] == 0.0 && dData[did][dIntposZ] == 0.0)
					return Error(playerid, "Interior entrance masih kosong, atau tidak memiliki interior.");

				if(dData[did][dLocked])
					return Error(playerid, "This entrance is locked at the moment.");
					
				if(dData[did][dFaction] > 0)
				{
					if(dData[did][dFaction] != pData[playerid][pFaction])
						return Error(playerid, "This door only for faction.");
				}
				if(dData[did][dFamily] > 0)
				{
					if(dData[did][dFamily] != pData[playerid][pFamily])
						return Error(playerid, "This door only for family.");
				}
				
				if(dData[did][dVip] > pData[playerid][pVip])
					return Error(playerid, "Your VIP level not enough to enter this door.");
				
				if(dData[did][dAdmin] > pData[playerid][pAdmin])
					return Error(playerid, "Your admin level not enough to enter this door.");
					
				if(strlen(dData[did][dPass]))
				{
					new params[256];
					if(sscanf(params, "s[256]", params)) return Usage(playerid, "/enter [password]");
					if(strcmp(params, dData[did][dPass])) return Error(playerid, "Invalid door password.");
					
					if(dData[did][dCustom])
					{
						SetPlayerPositionEx(playerid, dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
					}
					else
					{
						SetPlayerPosition(playerid, dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
					}
					pData[playerid][pInDoor] = did;
					SetPlayerInterior(playerid, dData[did][dIntint]);
					SetPlayerVirtualWorld(playerid, dData[did][dIntvw]);
					SetCameraBehindPlayer(playerid);
					SetPlayerWeather(playerid, 0);
					TogglePlayerControllable(playerid, 0);
					SetTimerEx("TimerUntogglePlayer", 5000, 0, "d", playerid);
					InfoTD_MSG(playerid, 3000, "Loading Object...");
				}
				else
				{
					if(dData[did][dCustom])
					{
						SetPlayerPositionEx(playerid, dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
					}
					else
					{
						SetPlayerPosition(playerid, dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
					}
					pData[playerid][pInDoor] = did;
					SetPlayerInterior(playerid, dData[did][dIntint]);
					SetPlayerVirtualWorld(playerid, dData[did][dIntvw]);
					SetCameraBehindPlayer(playerid);
					SetPlayerWeather(playerid, 0);
					TogglePlayerControllable(playerid, 0);
					SetTimerEx("TimerUntogglePlayer", 5000, 0, "d", playerid);
					InfoTD_MSG(playerid, 3000, "Loading Object...");
				}
			}
			if(IsPlayerInRangeOfPoint(playerid, 2.8, dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ]))
			{
				if(dData[did][dFaction] > 0)
				{
					if(dData[did][dFaction] != pData[playerid][pFaction])
						return Error(playerid, "This door only for faction.");
				}
				
				if(dData[did][dCustom])
				{
					SetPlayerPositionEx(playerid, dData[did][dExtposX], dData[did][dExtposY], dData[did][dExtposZ], dData[did][dExtposA]);
				}
				else
				{
					SetPlayerPositionEx(playerid, dData[did][dExtposX], dData[did][dExtposY], dData[did][dExtposZ], dData[did][dExtposA]);
				}
				pData[playerid][pInDoor] = -1;
				SetPlayerInterior(playerid, dData[did][dExtint]);
				SetPlayerVirtualWorld(playerid, dData[did][dExtvw]);
				SetCameraBehindPlayer(playerid);
				SetPlayerWeather(playerid, WorldWeather);
			}
        }
		//Bisnis
		foreach(new bid : Bisnis)
		{
			if(IsPlayerInRangeOfPoint(playerid, 2.8, bData[bid][bExtposX], bData[bid][bExtposY], bData[bid][bExtposZ]))
			{
				if(bData[bid][bIntposX] == 0.0 && bData[bid][bIntposY] == 0.0 && bData[bid][bIntposZ] == 0.0)
					return Error(playerid, "Interior bisnis masih kosong, atau tidak memiliki interior.");

				if(bData[bid][bLocked] >= 2)
					return Error(playerid, "Bisnis ini sedang disegel oleh pemerintah");
				
				if(bData[bid][bLocked])
					return Error(playerid, "This bisnis is locked!");
					
				pData[playerid][pInBiz] = bid;
				SetPlayerPositionEx(playerid, bData[bid][bIntposX], bData[bid][bIntposY], bData[bid][bIntposZ], bData[bid][bIntposA]);
				
				SetPlayerInterior(playerid, bData[bid][bInt]);
				SetPlayerVirtualWorld(playerid, bid);
				SetCameraBehindPlayer(playerid);
				SetPlayerWeather(playerid, 0);
				SetTimerEx("TimerUntogglePlayer", 3000, 0, "d", playerid);
				InfoTD_MSG(playerid, 3000, "Loading Object...");
			}
        }
		new inbisnisid = pData[playerid][pInBiz];
		if(pData[playerid][pInBiz] != -1 && IsPlayerInRangeOfPoint(playerid, 2.8, bData[inbisnisid][bIntposX], bData[inbisnisid][bIntposY], bData[inbisnisid][bIntposZ]))
		{
			pData[playerid][pInBiz] = -1;
			SetPlayerPositionEx(playerid, bData[inbisnisid][bExtposX], bData[inbisnisid][bExtposY], bData[inbisnisid][bExtposZ], bData[inbisnisid][bExtposA]);
			
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetCameraBehindPlayer(playerid);
			SetPlayerWeather(playerid, WorldWeather);
		}
		//Houses
		foreach(new hid : Houses)
		{
			if(IsPlayerInRangeOfPoint(playerid, 2.5, hData[hid][hExtposX], hData[hid][hExtposY], hData[hid][hExtposZ]))
			{
				if(hData[hid][hIntposX] == 0.0 && hData[hid][hIntposY] == 0.0 && hData[hid][hIntposZ] == 0.0)
					return Error(playerid, "Interior house masih kosong, atau tidak memiliki interior.");

				if(hData[hid][hLocked] >= 2)
					return Error(playerid, "Rumah ini sedang disegel oleh pemerintah");

				if(hData[hid][hLocked])
					return Error(playerid, "This house is locked!");
				
				pData[playerid][pInHouse] = hid;
				SetPlayerPositionEx(playerid, hData[hid][hIntposX], hData[hid][hIntposY], hData[hid][hIntposZ], hData[hid][hIntposA]);

				SetPlayerInterior(playerid, hData[hid][hInt]);
				SetPlayerVirtualWorld(playerid, hid);
				SetCameraBehindPlayer(playerid);
				SetPlayerWeather(playerid, 0);
				SetTimerEx("TimerUntogglePlayer", 3000, 0, "d", playerid);
				InfoTD_MSG(playerid, 3000, "Loading Object...");
			}
        }
		new inhouseid = pData[playerid][pInHouse];
		if(pData[playerid][pInHouse] != -1 && IsPlayerInRangeOfPoint(playerid, 2.8, hData[inhouseid][hIntposX], hData[inhouseid][hIntposY], hData[inhouseid][hIntposZ]))
		{
			pData[playerid][pInHouse] = -1;
			SetPlayerPositionEx(playerid, hData[inhouseid][hExtposX], hData[inhouseid][hExtposY], hData[inhouseid][hExtposZ], hData[inhouseid][hExtposA]);
			
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetCameraBehindPlayer(playerid);
			SetPlayerWeather(playerid, WorldWeather);
		}
		//Family
		foreach(new fid : FAMILYS)
		{
			if(IsPlayerInRangeOfPoint(playerid, 2.8, fData[fid][fExtposX], fData[fid][fExtposY], fData[fid][fExtposZ]))
			{
				if(fData[fid][fIntposX] == 0.0 && fData[fid][fIntposY] == 0.0 && fData[fid][fIntposZ] == 0.0)
					return Error(playerid, "Interior masih kosong, atau tidak memiliki interior.");

				if(pData[playerid][pFaction] == 0)
					if(pData[playerid][pFamily] == -1)
						return Error(playerid, "You dont have registered for this door!");
					
				SetPlayerPositionEx(playerid, fData[fid][fIntposX], fData[fid][fIntposY], fData[fid][fIntposZ], fData[fid][fIntposA]);

				SetPlayerInterior(playerid, fData[fid][fInt]);
				SetPlayerVirtualWorld(playerid, fid);
				SetCameraBehindPlayer(playerid);
				SetPlayerWeather(playerid, 0);
				SetTimerEx("TimerUntogglePlayer", 3000, 0, "d", playerid);
				InfoTD_MSG(playerid, 3000, "Loading Object...");
			}
			if(IsPlayerInRangeOfPoint(playerid, 2.8, fData[fid][fIntposX], fData[fid][fIntposY], fData[fid][fIntposZ]))
			{
				SetPlayerPositionEx(playerid, fData[fid][fExtposX], fData[fid][fExtposY], fData[fid][fExtposZ], fData[fid][fExtposA]);

				SetPlayerInterior(playerid, 0);
				SetPlayerVirtualWorld(playerid, 0);
				SetCameraBehindPlayer(playerid);
				SetPlayerWeather(playerid, WorldWeather);
				//pData[playerid][pInBiz] = -1;
			}
        }
	}
	//SAPD Taser/Tazer
	if(newkeys & KEY_FIRE && TaserData[playerid][TaserEnabled] && GetPlayerWeapon(playerid) == 0 && !IsPlayerInAnyVehicle(playerid) && TaserData[playerid][TaserCharged])
	{
  		TaserData[playerid][TaserCharged] = false;

	    new Float: x, Float: y, Float: z, Float: health;
     	GetPlayerPos(playerid, x, y, z);
	    PlayerPlaySound(playerid, 6003, 0.0, 0.0, 0.0);
	    ApplyAnimation(playerid, "KNIFE", "KNIFE_3", 4.1, 0, 1, 1, 0, 0, 1);
		pData[playerid][pActivityTime] = 0;
	    TaserData[playerid][ChargeTimer] = SetTimerEx("ChargeUp", 1000, true, "i", playerid);
		PlayerTextDrawSetString(playerid, ActiveTD[playerid], "Recharge...");
		PlayerTextDrawShow(playerid, ActiveTD[playerid]);
		ShowPlayerProgressBar(playerid, pData[playerid][activitybar]);

	    for(new i, maxp = GetPlayerPoolSize(); i <= maxp; ++i)
		{
	        if(!IsPlayerConnected(i)) continue;
          	if(playerid == i) continue;
          	if(TaserData[i][TaserCountdown] != 0) continue;
          	if(IsPlayerInAnyVehicle(i)) continue;
			if(GetPlayerDistanceFromPoint(i, x, y, z) > 2.0) continue;
			ClearAnimations(i, 1);
			TogglePlayerControllable(i, false);
   			ApplyAnimation(i, "CRACK", "crckdeth2", 4.1, 0, 0, 0, 1, 0, 1);
			PlayerPlaySound(i, 6003, 0.0, 0.0, 0.0);

			GetPlayerHealth(i, health);
			TaserData[i][TaserCountdown] = TASER_BASETIME + floatround((100 - health) / 12);
   			Info(i, "You got tased for %d secounds!", TaserData[i][TaserCountdown]);
			TaserData[i][GetupTimer] = SetTimerEx("TaserGetUp", 1000, true, "i", i);
			break;
	    }
	}
	//Vehicle
	if((newkeys & KEY_YES ))
	{
		if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
			return callcmd::v(playerid, "engine");
		}
	}
	if((newkeys & KEY_NO ))
	{
		if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
			return callcmd::v(playerid, "lights");
		}
	}
	if(GetPVarInt(playerid, "UsingSprunk"))
	{
		if(pData[playerid][pEnergy] >= 100 )
		{
  			Info(playerid, " Kamu terlalu banyak minum.");
	   	}
	   	else
	   	{
		    pData[playerid][pEnergy] += 5;
		}
	}
	// STREAMER MASK SYSTEM
	if(PRESSED( KEY_WALK ))
	{
		if(pData[playerid][pMaskOn] == 1)
		{
			for(new i; i<MAX_PLAYERS; i++)
			{
				ShowPlayerNameTagForPlayer(i, playerid, 0);
			}
		}
		else if(pData[playerid][pMaskOn] == 0)
		{
			for(new i; i<MAX_PLAYERS; i++)
			{
				ShowPlayerNameTagForPlayer(i, playerid, 1);
			}
		}
		if(IsPlayerInAnyVehicle(playerid))
		{
			new vehicleid = GetPlayerVehicleID(playerid);
			if(GetEngineStatus(vehicleid))
			{
				if(GetVehicleSpeed(vehicleid) <= 40)
				{
					new playerState = GetPlayerState(playerid);
					if(playerState == PLAYER_STATE_DRIVER)
					{
						SendClientMessageToAllEx(COLOR_RED, "Anti-Bug User: "GREY2_E"%s have been auto kicked for vehicle engine hack!", pData[playerid][pName]);
						KickEx(playerid);
					}
				}
			}
		}
	}
	if(PRESSED( KEY_FIRE ))
	{
		if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER && IsPlayerInAnyVehicle(playerid))
		{
			foreach(new did : Doors)
			{
				if(IsPlayerInRangeOfPoint(playerid, 2.8, dData[did][dExtposX], dData[did][dExtposY], dData[did][dExtposZ]))
				{
					if(dData[did][dGarage] == 1)
					{
						if(dData[did][dIntposX] == 0.0 && dData[did][dIntposY] == 0.0 && dData[did][dIntposZ] == 0.0)
							return Error(playerid, "Interior entrance masih kosong, atau tidak memiliki interior.");

						if(dData[did][dLocked])
							return Error(playerid, "This entrance is locked at the moment.");
							
						if(dData[did][dFaction] > 0)
						{
							if(dData[did][dFaction] != pData[playerid][pFaction])
								return Error(playerid, "This door only for faction.");
						}
						if(dData[did][dFamily] > 0)
						{
							if(dData[did][dFamily] != pData[playerid][pFamily])
								return Error(playerid, "This door only for family.");
						}
						
						if(dData[did][dVip] > pData[playerid][pVip])
							return Error(playerid, "Your VIP level not enough to enter this door.");
						
						if(dData[did][dAdmin] > pData[playerid][pAdmin])
							return Error(playerid, "Your admin level not enough to enter this door.");
							
						if(strlen(dData[did][dPass]))
						{
							new params[256];
							if(sscanf(params, "s[256]", params)) return Usage(playerid, "/enter [password]");
							if(strcmp(params, dData[did][dPass])) return Error(playerid, "Invalid door password.");
							
							if(dData[did][dCustom])
							{
								SetVehiclePositionEx(playerid, GetPlayerVehicleID(playerid), dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
							}
							else
							{
								SetVehiclePosition(playerid, GetPlayerVehicleID(playerid), dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
							}
							pData[playerid][pInDoor] = did;
							SetPlayerInterior(playerid, dData[did][dIntint]);
							SetPlayerVirtualWorld(playerid, dData[did][dIntvw]);
							SetCameraBehindPlayer(playerid);
							SetPlayerWeather(playerid, 0);
							TogglePlayerControllable(playerid, 0);
							SetTimerEx("TimerUntogglePlayer", 10000, 0, "d", playerid);
						}
						else
						{
							if(dData[did][dCustom])
							{
								SetVehiclePositionEx(playerid, GetPlayerVehicleID(playerid), dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
							}
							else
							{
								SetVehiclePosition(playerid, GetPlayerVehicleID(playerid), dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ], dData[did][dIntposA]);
							}
							pData[playerid][pInDoor] = did;
							SetPlayerInterior(playerid, dData[did][dIntint]);
							SetPlayerVirtualWorld(playerid, dData[did][dIntvw]);
							SetCameraBehindPlayer(playerid);
							SetPlayerWeather(playerid, 0);
							TogglePlayerControllable(playerid, 0);
							SetTimerEx("TimerUntogglePlayer", 10000, 0, "d", playerid);
						}
					}
				}
				if(IsPlayerInRangeOfPoint(playerid, 2.8, dData[did][dIntposX], dData[did][dIntposY], dData[did][dIntposZ]))
				{
					if(dData[did][dGarage] == 1)
					{
						if(dData[did][dFaction] > 0)
						{
							if(dData[did][dFaction] != pData[playerid][pFaction])
								return Error(playerid, "This door only for faction.");
						}
					
						if(dData[did][dCustom])
						{
							SetVehiclePositionEx(playerid, GetPlayerVehicleID(playerid), dData[did][dExtposX], dData[did][dExtposY], dData[did][dExtposZ], dData[did][dExtposA]);
						}
						else
						{
							SetVehiclePosition(playerid, GetPlayerVehicleID(playerid), dData[did][dExtposX], dData[did][dExtposY], dData[did][dExtposZ], dData[did][dExtposA]);
						}
						pData[playerid][pInDoor] = -1;
						SetPlayerInterior(playerid, dData[did][dExtint]);
						SetPlayerVirtualWorld(playerid, dData[did][dExtvw]);
						SetCameraBehindPlayer(playerid);
						SetPlayerWeather(playerid, WorldWeather);
					}
				}
			}
		}
	}
	//if(IsKeyJustDown(KEY_CTRL_BACK,newkeys,oldkeys))
	if(PRESSED( KEY_CTRL_BACK ))
	{
		if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && pData[playerid][pCuffed] == 0)
		{
			ClearAnimations(playerid);
			StopLoopingAnim(playerid);
			SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
		}
    }
	if(IsKeyJustDown(KEY_SECONDARY_ATTACK, newkeys, oldkeys))
	{
		if(GetPVarInt(playerid, "UsingSprunk"))
		{
			DeletePVar(playerid, "UsingSprunk");
			SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
		}
	}
	if(PRESSED( KEY_CROUCH ))
    {
    	if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
    	{
    		new Float:x, Float:y, Float:z;
    		GetPlayerPos(playerid, x, y, z);
    		for(new ptid; ptid < 10; ptid++)
    		{
    			if(IsPointInDynamicArea(PaytollAreaid[ptid], x, y, z))
    			{
    				OpenPaytoll(playerid);
    			}
    		}
    	}
    }
    if(PRESSED(KEY_YES) && GetPlayerState(playerid) == PLAYER_STATE_ONFOOT)
	{
        FactionCore_CheckPublicBank(playerid,0);
        if(IsPlayerInRangeOfPoint(playerid, 2.0, 906.96, 256.46, 1289.98))
        {
        	return callcmd::jobcenter(playerid, "");
        }
        else if(IsPlayerInRangeOfPoint(playerid, 2.0, 912.45, 256.46, 1289.98))
        {
        	return callcmd::balkotcenter(playerid, "");
        }
        else if(IsPlayerInRangeOfPoint(playerid, 3.5, -382.97, -1426.43, 26.31))
        {
        	return callcmd::menufarmer(playerid, "");
        }
        else if(IsPlayerInRangeOfPoint(playerid, 2.5, 313.61, 1147.21, 8.58))
        {
        	return callcmd::menumilk(playerid, "");
        }
        else if(IsPlayerInRangeOfPoint(playerid, 3.0, 907.71, -1735.62, -55.57))
        {
        	return callcmd::buyveh(playerid, "");
        }
	}
	return 1;
}

public EVF_OnPlayerStateChange(playerid, newstate, oldstate)
{
	if(newstate == PLAYER_STATE_WASTED && pData[playerid][pJail] < 1)
    {	
		if(pData[playerid][pInjured] == 0)
        {
            // Preserve the bag's owner and contents when the character goes down.
            if(Inventory_GetItemID(playerid, "Backpack") != -1 ||
                Inventory_GetItemID(playerid, "Tas") != -1)
                Backpack_RequestAutoDrop(playerid);
            pData[playerid][pInjured] = 1;
            pData[playerid][pHospital] = 0;
            pData[playerid][pHospitalTime] = 0;
            SetPVarInt(playerid,"MD_INJURY_START",gettime());
            DeletePVar(playerid,"MD_SALVE_ARRIVED");
            SetPlayerHealthEx(playerid, 100);

            pData[playerid][pInt] = GetPlayerInterior(playerid);
            pData[playerid][pWorld] = GetPlayerVirtualWorld(playerid);

            GetPlayerPos(playerid, pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ]);
            GetPlayerFacingAngle(playerid, pData[playerid][pPosA]);
        }
        else
        {
            // Stay injured. Hospital transport must be requested with /callambulance.
            pData[playerid][pHospital] = 0;
        }
	}
	//Spec Player
	new vehicleid = GetPlayerVehicleID(playerid);
	if(newstate == PLAYER_STATE_ONFOOT)
	{
		if(pData[playerid][playerSpectated] != 0)
		{
			foreach(new ii : Player)
			{
				if(pData[ii][pSpec] == playerid)
				{
					PlayerSpectatePlayer(ii, playerid);
					Servers(ii, ,"%s(%i) is now on foot.", pData[playerid][pName], playerid);
				}
			}
		}
	}
	if(newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER)
    {
    	pData[playerid][pClikmap] = vehicleid;
		if(pData[playerid][pInjured] == 1)
        {
            //RemoveFromVehicle(playerid);
			RemovePlayerFromVehicle(playerid);
            SetPlayerHealthEx(playerid, 100);
        }
		foreach (new ii : Player) if(pData[ii][pSpec] == playerid) 
		{
            PlayerSpectateVehicle(ii, GetPlayerVehicleID(playerid));
        }
	}
	if(oldstate == PLAYER_STATE_PASSENGER)
	{
		TextDrawHideForPlayer(playerid, TDEditor_TD[11]);
		TextDrawHideForPlayer(playerid, DPvehfare[playerid]);
	}
	if(oldstate == PLAYER_STATE_DRIVER)
    {	
		if(GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_CARRY || GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_CUFFED)
            return RemovePlayerFromVehicle(playerid);/*RemoveFromVehicle(playerid);*/

		//HBE SIMPLE
		PlayerTextDrawHide(playerid, FVLocationStr[playerid]);
		PlayerTextDrawHide(playerid, FVFuelStr[playerid]);
		PlayerTextDrawHide(playerid, FVSpeedStr[playerid]);
		for(new txd; txd < 3; txd++)
		{
			TextDrawHideForPlayer(playerid, FivemVehicle[txd]);
		}
		TextDrawHideForPlayer(playerid, FVTimeStr);

		//HBE MODERN
		PlayerTextDrawHide(playerid, MVhealthTD[playerid]);
		PlayerTextDrawHide(playerid, MVfuelTD[playerid]);
		PlayerTextDrawHide(playerid, MVfuelStr[playerid]);
		PlayerTextDrawHide(playerid, MVhealthStr[playerid]);
		PlayerTextDrawHide(playerid, MVhealthStr[playerid]);
		PlayerTextDrawHide(playerid, MVEngineOnTD[playerid]);
		PlayerTextDrawHide(playerid, MVEngineOffTD[playerid]);
		PlayerTextDrawHide(playerid, MVkompasTD[playerid]);
		PlayerTextDrawHide(playerid, MVlockTD[playerid]);
		PlayerTextDrawHide(playerid, MVnameTD[playerid]);
		PlayerTextDrawHide(playerid, MVspeedTD[playerid]);
		for(new txd; txd < 15; txd++)
		{
			TextDrawHideForPlayer(playerid, MVehicleSpd[txd]);
		}
		
		if(pData[playerid][pTaxiDuty] == 1)
		{
			pData[playerid][pTaxiDuty] = 0;
			SetPlayerColor(playerid, COLOR_WHITE);
			Servers(playerid, "You are no longer on taxi duty!");
		}
		if(pData[playerid][pFare] == 1)
		{
			KillTimer(pData[playerid][pFareTimer]);
			Info(playerid, "Anda telah menonaktifkan taxi fare pada total: {00FF00}%s", FormatMoney(pData[playerid][pTotalFare]));
			pData[playerid][pFare] = 0;
			pData[playerid][pTotalFare] = 0;
		}
        
		HidePlayerProgressBar(playerid, pData[playerid][spfuelbar]);
        HidePlayerProgressBar(playerid, pData[playerid][spdamagebar]);
		
        HidePlayerProgressBar(playerid, pData[playerid][fuelbar]);
        HidePlayerProgressBar(playerid, pData[playerid][damagebar]);
	}
	else if(newstate == PLAYER_STATE_DRIVER)
    {
		/*if(IsSRV(vehicleid))
		{
			new tstr[128], price = GetVehicleCost(GetVehicleModel(vehicleid));
			format(tstr, sizeof(tstr), ""WHITE_E"Anda akan membeli kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s", GetVehicleName(vehicleid), FormatMoney(price));
			ShowPlayerDialog(playerid, DIALOG_BUYPV, DIALOG_STYLE_MSGBOX, "Private Vehicles", tstr, "Buy", "Batal");
		}
		else if(IsVSRV(vehicleid))
		{
			new tstr[128], price = GetVipVehicleCost(GetVehicleModel(vehicleid));
			if(pData[playerid][pVip] == 0)
			{
				Error(playerid, "Kendaraan Khusus VIP Player.");
				RemovePlayerFromVehicle(playerid);
				//SetVehicleToRespawn(GetPlayerVehicleID(playerid));
				SetTimerEx("RespawnPV", 3000, false, "d", vehicleid);
			}
			else
			{
				format(tstr, sizeof(tstr), ""WHITE_E"Anda akan membeli kendaraan "PINK_E"%s "WHITE_E"dengan harga "YELLOW_E"%d Coin", GetVehicleName(vehicleid), price);
				ShowPlayerDialog(playerid, DIALOG_BUYVIPPV, DIALOG_STYLE_MSGBOX, "Private Vehicles", tstr, "Buy", "Batal");
			}
		}*/
		
		foreach(new pv : PVehicles)
		{
			if(vehicleid == pvData[pv][cVeh])
			{
				if(IsABike(vehicleid) || GetVehicleModel(vehicleid) == 424)
				{
					if(pvData[pv][cLocked] == 1)
					{
						RemovePlayerFromVehicle(playerid);
						//new Float:slx, Float:sly, Float:slz;
						//GetPlayerPos(playerid, slx, sly, slz);
						//SetPlayerPos(playerid, slx, sly, slz);
						Error(playerid, "This bike is locked by owner.");
						return 1;
					}
				}
			}
		}
		
		if(IsASweeperVeh(vehicleid))
		{
			ShowPlayerDialog(playerid, DIALOG_SWEEPER, DIALOG_STYLE_MSGBOX, "Side Job - Sweeper", "Anda akan bekerja sebagai pembersih jalan?", "Start Job", "Close");
		}
		if(IsABusVeh(vehicleid))
		{
			ShowPlayerDialog(playerid, DIALOG_BUS, DIALOG_STYLE_LIST, "Side Job - Bus", "Route Market St\nRoute El Corona St", "Start Job", "Close");
		}
		if(IsAForVeh(vehicleid))
		{
			ShowPlayerDialog(playerid, DIALOG_FORKLIFT, DIALOG_STYLE_MSGBOX, "Side Job - Forklift", "Anda akan bekerja sebagai pemuat barang dengan Forklift?", "Start Job", "Close");
		}
		if(IsARumputVeh(vehicleid))
		{
			ShowPlayerDialog(playerid, DIALOG_LAWN_MOWER, DIALOG_STYLE_MSGBOX, "Side Job - Lawn Mower", "Anda akan bekerja sebagai Lawn Mower?", "Start Job", "Close");
		}
		if(IsATrashVeh(vehicleid))
		{
			if(pData[playerid][pSideJob] != 5)
			{
				ShowPlayerDialog(playerid, DIALOG_TRASHMASTER, DIALOG_STYLE_MSGBOX, "Side Job - Trash Master", "Anda akan bekerja sebagai Trash Master?", "Start Job", "Close");
			}
		}
		if(IsDRIVESIMCar(vehicleid))
        {
            SetPlayerCheckpoint(playerid, getsimpoint1, 3.0);
            Info(playerid, "Ikuti checkpoint yang sudah ditandai.");
        }
		
		if(!IsEngineVehicle(vehicleid))
        {
            SwitchVehicleEngine(vehicleid, true);
        }
		if(IsEngineVehicle(vehicleid) && pData[playerid][pDriveLic] <= 0)
        {
            Info(playerid, "Anda tidak memiliki surat izin mengemudi, berhati-hatilah.");
        }
		if(pData[playerid][pHBEMode] == 1)
		{
			PlayerTextDrawShow(playerid, FVLocationStr[playerid]);
			PlayerTextDrawShow(playerid, FVFuelStr[playerid]);
			PlayerTextDrawShow(playerid, FVSpeedStr[playerid]);
			for(new txd; txd < 3; txd++)
			{
				TextDrawShowForPlayer(playerid, FivemVehicle[txd]);
			}
			TextDrawShowForPlayer(playerid, FVTimeStr);
		}
		else if(pData[playerid][pHBEMode] == 2)
		{
			PlayerTextDrawShow(playerid, MVhealthTD[playerid]);
			PlayerTextDrawShow(playerid, MVfuelTD[playerid]);
			PlayerTextDrawShow(playerid, MVfuelStr[playerid]);
			PlayerTextDrawShow(playerid, MVhealthStr[playerid]);
			PlayerTextDrawShow(playerid, MVkompasTD[playerid]);
			PlayerTextDrawShow(playerid, MVlockTD[playerid]);
			PlayerTextDrawShow(playerid, MVnameTD[playerid]);
			PlayerTextDrawShow(playerid, MVspeedTD[playerid]);
			for(new txd; txd < 15; txd++)
			{
				TextDrawShowForPlayer(playerid, MVehicleSpd[txd]);
			}
		}
		else
		{
		
		}
		new Float:health;
        GetVehicleHealth(GetPlayerVehicleID(playerid), health);
        VehicleHealthSecurityData[GetPlayerVehicleID(playerid)] = health;
        VehicleHealthSecurity[GetPlayerVehicleID(playerid)] = true;
		
		if(pData[playerid][playerSpectated] != 0)
  		{
			foreach(new ii : Player)
			{
    			if(pData[ii][pSpec] == playerid)
			    {
        			PlayerSpectateVehicle(ii, vehicleid);
				    Servers(ii, "%s(%i) is now driving a %s(%d).", pData[playerid][pName], playerid, GetVehicleModelName(GetVehicleModel(vehicleid)), vehicleid);
				}
			}
		}
		SetPVarInt(playerid, "LastVehicleID", vehicleid);
	}
	return 1;
}

public EVF_OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
	switch(weaponid){ case 0..18, 39..54: return 1;} //invalid weapons
	if(1 <= weaponid <= 46 && pData[playerid][pGuns][g_aWeaponSlots[weaponid]] == weaponid)
	{
		pData[playerid][pAmmo][g_aWeaponSlots[weaponid]]--;
		if(hittype == 1 && pData[hitid][pGetDamageID] == INVALID_PLAYER_ID)
		{
			pData[hitid][pGetDamageID] = playerid;
		}
		if(pData[playerid][pGuns][g_aWeaponSlots[weaponid]] != 0 && !pData[playerid][pAmmo][g_aWeaponSlots[weaponid]])
		{
			pData[playerid][pGuns][g_aWeaponSlots[weaponid]] = 0;
		}
	}
	return 1;
}

stock GivePlayerHealth(playerid,Float:Health)
{
	new Float:health; GetPlayerHealth(playerid,health);
	SetPlayerHealthEx(playerid,health+Health);
}

public OnVehicleDamageStatusUpdate(vehicleid, playerid)
{
	new Float: vehicleHealth, Float:health, playerVehicleId;
    playerVehicleId = GetPlayerVehicleID(playerid);
    GetPlayerHealth(playerid, health);
    GetVehicleHealth(playerVehicleId, vehicleHealth);
    new panels, doors, lights, tires;
    GetVehicleDamageStatus(vehicleid, panels, doors, lights, tires);
    UpdateVehicleDamageStatus(vehicleid, panels, doors, lights, tires);
    if(pData[playerid][pSeatBelt] == 0 || pData[playerid][pHelmetOn] == 0)
    {
    	if(GetVehicleSpeed(vehicleid) <= 20)
    	{
    		new asakit = RandomEx(0, 1);
    		new bsakit = RandomEx(0, 1);
    		new csakit = RandomEx(0, 1);
    		pData[playerid][pLFoot] -= csakit;
    		pData[playerid][pLHand] -= bsakit;
    		pData[playerid][pRFoot] -= csakit;
    		pData[playerid][pRHand] -= bsakit;
    		pData[playerid][pHead] -= asakit;
    		GivePlayerHealth(playerid, -1);
    		return 1;
    	}
    	if(GetVehicleSpeed(vehicleid) <= 50)
    	{
    		new asakit = RandomEx(0, 2);
    		new bsakit = RandomEx(0, 2);
    		new csakit = RandomEx(0, 2);
    		new dsakit = RandomEx(0, 2);
    		pData[playerid][pLFoot] -= dsakit;
    		pData[playerid][pLHand] -= bsakit;
    		pData[playerid][pRFoot] -= csakit;
    		pData[playerid][pRHand] -= dsakit;
    		pData[playerid][pHead] -= asakit;
    		GivePlayerHealth(playerid, -2);
    		return 1;
    	}
    	if(GetVehicleSpeed(vehicleid) <= 90)
    	{
    		new asakit = RandomEx(0, 3);
    		new bsakit = RandomEx(0, 3);
    		new csakit = RandomEx(0, 3);
    		new dsakit = RandomEx(0, 3);
    		pData[playerid][pLFoot] -= csakit;
    		pData[playerid][pLHand] -= csakit;
    		pData[playerid][pRFoot] -= dsakit;
    		pData[playerid][pRHand] -= bsakit;
    		pData[playerid][pHead] -= asakit;
    		GivePlayerHealth(playerid, -5);
    		return 1;
    	}
    	return 1;
    }
    if(pData[playerid][pSeatBelt] == 1 || pData[playerid][pHelmetOn] == 1)
    {
    	if(GetVehicleSpeed(vehicleid) <= 20)
    	{
    		new asakit = RandomEx(0, 1);
    		new bsakit = RandomEx(0, 1);
    		new csakit = RandomEx(0, 1);
    		pData[playerid][pLFoot] -= csakit;
    		pData[playerid][pLHand] -= bsakit;
    		pData[playerid][pRFoot] -= csakit;
    		pData[playerid][pRHand] -= bsakit;
    		pData[playerid][pHead] -= asakit;
    		GivePlayerHealth(playerid, -1);
    		return 1;
    	}
    	if(GetVehicleSpeed(vehicleid) <= 50)
    	{
    		new asakit = RandomEx(0, 1);
    		new bsakit = RandomEx(0, 1);
    		new csakit = RandomEx(0, 1);
    		new dsakit = RandomEx(0, 1);
    		pData[playerid][pLFoot] -= dsakit;
    		pData[playerid][pLHand] -= bsakit;
    		pData[playerid][pRFoot] -= csakit;
    		pData[playerid][pRHand] -= dsakit;
    		pData[playerid][pHead] -= asakit;
    		GivePlayerHealth(playerid, -1);
    		return 1;
    	}
    	if(GetVehicleSpeed(vehicleid) <= 90)
    	{
    		new asakit = RandomEx(0, 1);
    		new bsakit = RandomEx(0, 1);
    		new csakit = RandomEx(0, 1);
    		new dsakit = RandomEx(0, 1);
    		pData[playerid][pLFoot] -= csakit;
    		pData[playerid][pLHand] -= csakit;
    		pData[playerid][pRFoot] -= dsakit;
    		pData[playerid][pRHand] -= bsakit;
    		pData[playerid][pHead] -= asakit;
    		GivePlayerHealth(playerid, -3);
    		return 1;
    	}
    }
    return 1;
}

public OnPlayerTakeDamage(playerid, issuerid, Float:amount, weaponid, bodypart)
{
	if(IsAtEvent[playerid] == 0)
	{
		new sakit = RandomEx(1, 4);
		new asakit = RandomEx(1, 5);
		new bsakit = RandomEx(1, 7);
		new csakit = RandomEx(1, 4);
		if(issuerid != INVALID_PLAYER_ID && GetPlayerWeapon(issuerid) && bodypart == 9)
		{
			pData[playerid][pHead] -= 20;
		}
		if(issuerid != INVALID_PLAYER_ID && GetPlayerWeapon(issuerid) && bodypart == 3)
		{
			pData[playerid][pPerut] -= sakit;
		}
		if(issuerid != INVALID_PLAYER_ID && GetPlayerWeapon(issuerid) && bodypart == 6)
		{
			pData[playerid][pRHand] -= bsakit;
		}
		if(issuerid != INVALID_PLAYER_ID && GetPlayerWeapon(issuerid) && bodypart == 5)
		{
			pData[playerid][pLHand] -= asakit;
		}
		if(issuerid != INVALID_PLAYER_ID && GetPlayerWeapon(issuerid) && bodypart == 8)
		{
			pData[playerid][pRFoot] -= csakit;
		}
		if(issuerid != INVALID_PLAYER_ID && GetPlayerWeapon(issuerid) && bodypart == 7)
		{
			pData[playerid][pLFoot] -= bsakit;
		}

		CreateDamageLog(playerid, Float:amount, weaponid, bodypart);
	}
    return 1;
}

public EVF_OnPlayerUpdate(playerid)
{
	Stress_EnsureTimer(playerid);
	//SAPD Tazer/Taser
	UpdateTazer(playerid);
	
	//SAPD Road Spike
	CheckPlayerInSpike(playerid);
	//SPEEDLIMIT
	GetSpeedCam(playerid);
	//speedlimit speed limit
	if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER && LimitSpeed[playerid])
	{
	    new a, b, c;
		GetPlayerKeys(playerid, a, b ,c);
	    if(a == 8 && GetVehicleSpeedLimit(GetPlayerVehicleID(playerid), 0) > LimitSpeed[playerid])
	    {
	        new newspeed = GetVehicleSpeedLimit(GetPlayerVehicleID(playerid), 0) - LimitSpeed[playerid];
	    	ModifyVehicleSpeed(GetPlayerVehicleID(playerid), -newspeed);
	    }
	}
	if(pData[playerid][pLevel] < 3)
	{
		if(GetPlayerWeapon(playerid) > 18 && GetPlayerWeapon(playerid) < 39)
		{
			ResetWeapon(playerid, 22);
			ResetWeapon(playerid, 23);
			ResetWeapon(playerid, 24);
			ResetWeapon(playerid, 25);
			ResetWeapon(playerid, 26);
			ResetWeapon(playerid, 27);
			ResetWeapon(playerid, 28);
			ResetWeapon(playerid, 30);
			ResetWeapon(playerid, 31);
			ResetWeapon(playerid, 32);
			ResetWeapon(playerid, 33);
			ResetWeapon(playerid, 34);
			ResetWeapon(playerid, 35);
			ResetWeapon(playerid, 36);
			ResetWeapon(playerid, 37);
			ResetWeapon(playerid, 38);
		}
		return 1;
	}
	if(pData[playerid][pCharStory] < 1)
	{
		if(GetPlayerWeapon(playerid) > 18 && GetPlayerWeapon(playerid) < 39)
		{
			ResetWeapon(playerid, 22);
			ResetWeapon(playerid, 23);
			ResetWeapon(playerid, 24);
			ResetWeapon(playerid, 25);
			ResetWeapon(playerid, 26);
			ResetWeapon(playerid, 27);
			ResetWeapon(playerid, 28);
			ResetWeapon(playerid, 30);
			ResetWeapon(playerid, 31);
			ResetWeapon(playerid, 32);
			ResetWeapon(playerid, 33);
			ResetWeapon(playerid, 34);
			ResetWeapon(playerid, 35);
			ResetWeapon(playerid, 36);
			ResetWeapon(playerid, 37);
			ResetWeapon(playerid, 38);
		}
	}
	return 1;
}

task VehicleUpdate[40000]()
{
	for (new i = 1; i != MAX_VEHICLES; i ++) if(IsEngineVehicle(i) && GetEngineStatus(i))
    {
        if(GetVehicleFuel(i) > 0)
        {
			new fuel = GetVehicleFuel(i);
            SetVehicleFuel(i, fuel - 1);

            if(GetVehicleFuel(i) >= 1 && GetVehicleFuel(i) <= 10)
            {
               Info(GetVehicleDriver(i), "Kendaraan ingin habis bensin, Harap pergi ke SPBU ( Gas Station )");
            }
        }
        if(GetVehicleFuel(i) <= 0)
        {
            SetVehicleFuel(i, 0);
            SwitchVehicleEngine(i, false);
        }
    }
	foreach(new ii : PVehicles)
	{
		if(IsValidVehicle(pvData[ii][cVeh]))
		{
			if(pvData[ii][cPlateTime] != 0 && pvData[ii][cPlateTime] <= gettime())
			{
				format(pvData[ii][cPlate], 32, "None");
				SetVehicleNumberPlate(pvData[ii][cVeh], pvData[ii][cPlate]);
				pvData[ii][cPlateTime] = 0;
			}
			if(pvData[ii][cRent] > 0 && pvData[ii][cRent] <= gettime())
			{
                // Legacy timestamp-based rentals (for existing starter-pack vehicles).
                BoxItem_TransferRental(ii);
            }
		}
        if(pvData[ii][cRent] == -1 && !BoxItemRentalPending[ii])
        {
            new now = gettime();
            if(!PV_IsOwnerOnline(pvData[ii][cOwner]))
            {
                // Offline time is paused; move the tick anchor forward without charging time.
                pvData[ii][cRentLastTick] = now;
            }
            else
            {
                new elapsed = now - pvData[ii][cRentLastTick];
                if(elapsed > 0)
                {
                    pvData[ii][cRentRemaining] -= elapsed;
                    pvData[ii][cRentLastTick] = now;
                }
                if(pvData[ii][cRentRemaining] <= 0)
                {
                    pvData[ii][cRentRemaining] = 0;
                    BoxItem_TransferRental(ii);
                }
                else if((now % 30) == 0)
                {
                    // Persist periodically; disconnect saves the exact remaining time.
                    new rentQuery[128];
                    mysql_format(g_SQL, rentQuery, sizeof(rentQuery),
                        "UPDATE vehicle SET rental_remaining=%d WHERE id=%d AND rental=-1",
                        pvData[ii][cRentRemaining], pvData[ii][cID]);
                    mysql_tquery(g_SQL, rentQuery);
                }
            }
        }
		if(pvData[ii][cClaimTime] != 0 && pvData[ii][cClaimTime] <= gettime())
		{
			pvData[ii][cClaimTime] = 0;
		}
	}
}

public EVF_OnVehicleSpawn(vehicleid)
{
	if(adminVehicle{vehicleid})
	{
		if(IsValidVehicle(vehicleid))
			DestroyVehicle(vehicleid);

		adminVehicle{vehicleid} = false;
	}
	if(IsATruckerVeh(vehicleid))
	{
		if(IsValidDynamicObject(TruckerVehObject[vehicleid]))
			DestroyDynamicObject(TruckerVehObject[vehicleid]);

		TruckerVehObject[vehicleid] = 0;
	}
	foreach(new fvid : FactionVeh)
	{
		if(Iter_Contains(FactionVeh, fvid))
		{
			if(vehicleid == fvData[fvid][fvVeh])
			{
                Delete3DTextLabel(fvData[fvid][fvLabel]);
               	fvData[fvid][fvLabel] = Text3D: -1;
               	
				if(IsValidVehicle(fvData[fvid][fvVeh]))
					DestroyVehicle(fvData[fvid][fvVeh]);
				
				fvData[fvid][fvVeh] = 0;
				fvData[fvid][fvFaction] = 0;

				Iter_Remove(FactionVeh, fvid);
			}
		}
	}
	foreach(new ii : PVehicles)
	{
		if(vehicleid == pvData[ii][cVeh])
		{
			/*if(pvData[ii][cClaim] != 0)
			{
				foreach(new pid : Player) if (pvData[ii][cOwner] == pData[pid][pID])
				{
					Info(pid, "Anda masih memiliki claim kendaraan, silahkan ambil di city hall!");
				}
				if(IsValidVehicle(pvData[ii][cVeh]))
					DestroyVehicle(pvData[ii][cVeh]);
					
				return 1;
			}*/
			if(pvData[ii][cInsu] > 0)
    		{
				pvData[ii][cInsu]--;
				pvData[ii][cClaim] = 1;
				pvData[ii][cClaimTime] = gettime() + (1 * 7200);
				foreach(new pid : Player) 
				{
					if(pvData[ii][cOwner] == pData[pid][pID])
	        		{
	            		Info(pid, "Kendaraan anda hancur dan anda masih memiliki insuransi, silahkan ambil di kantor asuransi setelah 2 jam.");
					}
					RemoveVehicleToys(pvData[ii][cVeh]);
					if(IsValidVehicle(pvData[ii][cVeh]))
						DestroyVehicle(pvData[ii][cVeh]);
					
					pvData[ii][cVeh] = 0;
				}
			}
			else
			{
				foreach(new pid : Player)
				{
					if(pvData[ii][cOwner] == pData[pid][pID])
	        		{
						new query[128];
						mysql_format(g_SQL, query, sizeof(query), "DELETE FROM vehicle WHERE id = '%d'", pvData[pid][cID]);
						mysql_tquery(g_SQL, query);
						
						MySQL_ResetVehicleToys(ii);
						if(IsValidVehicle(pvData[ii][cVeh]))
							DestroyVehicle(pvData[ii][cVeh]);

						pvData[ii][cVeh] = 0;
						
	            		Info(pid, "Kendaraan anda hancur dan tidak memiliki insuransi.");
						Iter_SafeRemove(PVehicles, ii, ii);
					}
				}
			}
		}
	}
	return 1;
}

ptask PlayerVehicleUpdate[200](playerid)
{
	new vehicleid = GetPlayerVehicleID(playerid);
	if(IsValidVehicle(vehicleid))
	{
		if(!GetEngineStatus(vehicleid) && IsEngineVehicle(vehicleid))
		{	
			SwitchVehicleEngine(vehicleid, false);
		}
		if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
			new Float:fHealth;
			GetVehicleHealth(vehicleid, fHealth);
			if(IsValidVehicle(vehicleid) && fHealth <= 350.0)
			{
				SetValidVehicleHealth(vehicleid, 300.0);
				SwitchVehicleEngine(vehicleid, false);
				GameTextForPlayer(playerid, "~r~Totalled!", 2500, 3);
			}
		}
		if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
			if(pData[playerid][pHBEMode] == 1)
			{
				new Float:fDamage, fFuel, color1, color2, tstr[1200];
				//new Float:rz, p_PreviousDirection[8], p_TextDirection[8][MAX_PLAYERS], zone[MAX_ZONE_NAME];
				
				GetVehicleColor(vehicleid, color1, color2);

				GetVehicleHealth(vehicleid, fDamage);

				if(fDamage <= 350.0) fDamage = 0.0;
				else if(fDamage > 1000.0) fDamage = 1000.0;
				
				fFuel = GetVehicleFuel(vehicleid);
				
				if(fFuel < 0) fFuel = 0;
				else if(fFuel > 100) fFuel = 100;
				
				format(tstr, sizeof(tstr), "%.0f", GetVehicleSpeed(vehicleid));
				PlayerTextDrawSetString(playerid, FVSpeedStr[playerid], tstr);

				format(tstr, sizeof(tstr), "%d", fFuel);
				PlayerTextDrawSetString(playerid, FVFuelStr[playerid], tstr);

				/*strcat((p_PreviousDirection[0] = EOS, p_PreviousDirection), p_TextDirection[playerid]);

				if(IsPlayerInAnyVehicle(playerid)) {
					GetVehicleZAngle(GetPlayerVehicleID(playerid), rz);
				}
				else {
					GetPlayerFacingAngle(playerid, rz);
				}

				if(rz >= 348.75 || rz < 11.25) p_TextDirection[playerid] = "N";
				else if(rz >= 326.25 && rz < 348.75) p_TextDirection[playerid] = "NNE";
				else if(rz >= 303.75 && rz < 326.25) p_TextDirection[playerid] = "NE";
				else if(rz >= 281.25 && rz < 303.75) p_TextDirection[playerid] = "ENE";
				else if(rz >= 258.75 && rz < 281.25) p_TextDirection[playerid] = "E";
				else if(rz >= 236.25 && rz < 258.75) p_TextDirection[playerid] = "ESE";
				else if(rz >= 213.75 && rz < 236.25) p_TextDirection[playerid] = "SE";
				else if(rz >= 191.25 && rz < 213.75) p_TextDirection[playerid] = "SSE";
				else if(rz >= 168.75 && rz < 191.25) p_TextDirection[playerid] = "S";
				else if(rz >= 146.25 && rz < 168.75) p_TextDirection[playerid] = "SSW";
				else if(rz >= 123.25 && rz < 146.25) p_TextDirection[playerid] = "SW";
				else if(rz >= 101.25 && rz < 123.25) p_TextDirection[playerid] = "WSW";
				else if(rz >= 78.75 && rz < 101.25) p_TextDirection[playerid] = "W";
				else if(rz >= 56.25 && rz < 78.75) p_TextDirection[playerid] = "WNW";
				else if(rz >= 33.75 && rz < 56.25) p_TextDirection[playerid] = "NW";
				else if(rz >= 11.5 && rz < 33.75) p_TextDirection[playerid] = "NNW";
				// Credits to Pottus for the above.

				if(strcmp(p_PreviousDirection, p_TextDirection[playerid]))
					return 1;

				GetPlayer3DZone(playerid, zone, sizeof(zone));

				format(tstr, sizeof(tstr), "%s I %s", p_TextDirection[playerid], zone);
				PlayerTextDrawSetString(playerid, FVLocationStr[playerid], tstr);*/
			}
			else if(pData[playerid][pHBEMode] == 2)
			{
				new Float:fDamage, fFuel, color1, color2, tstr[1200];
				//new Float:rz, p_PreviousDirection[8], p_TextDirection[8][MAX_PLAYERS], zone[MAX_ZONE_NAME];
				
				GetVehicleColor(vehicleid, color1, color2);

				GetVehicleHealth(vehicleid, fDamage);

				if(fDamage <= 350.0) fDamage = 0.0;
				else if(fDamage > 1000.0) fDamage = 1000.0;
				
				fFuel = GetVehicleFuel(vehicleid);
				
				if(fFuel < 0) fFuel = 0;
				else if(fFuel > 100) fFuel = 100;

				new Float:Vhealth, Float:Vfuel;

				Vhealth = fDamage * 87.0/1000;
				PlayerTextDrawTextSize(playerid, MVhealthTD[playerid], Vhealth, 14.0);
				PlayerTextDrawShow(playerid, MVhealthTD[playerid]);

				Vfuel = fFuel * 87.0/100;
				PlayerTextDrawTextSize(playerid, MVfuelTD[playerid], Vfuel, 14.0);
				PlayerTextDrawShow(playerid, MVfuelTD[playerid]);
				
				format(tstr, sizeof(tstr), "%dL", fFuel);
				PlayerTextDrawSetString(playerid, MVfuelStr[playerid], tstr);

				format(tstr, sizeof(tstr), "%.0f%", fDamage);
				PlayerTextDrawSetString(playerid, MVhealthStr[playerid], tstr);

				if(!GetEngineStatus(vehicleid))
				{
					PlayerTextDrawShow(playerid, MVEngineOffTD[playerid]);
					PlayerTextDrawHide(playerid, MVEngineOnTD[playerid]);
				}
				else
				{
					PlayerTextDrawShow(playerid, MVEngineOnTD[playerid]);
					PlayerTextDrawHide(playerid, MVEngineOffTD[playerid]);
				}

				format(tstr, sizeof(tstr), "%s", GetVehicleName(vehicleid));
				PlayerTextDrawSetString(playerid, MVnameTD[playerid], tstr);

				format(tstr, sizeof(tstr), "%.0f", GetVehicleSpeed(vehicleid));
				PlayerTextDrawSetString(playerid, MVspeedTD[playerid], tstr);


     			if(!GetDoorStatus(vehicleid))
				{
					PlayerTextDrawSetString(playerid, MVlockTD[playerid], "~g~UNLOCKED");
				}
    			else
				{
					PlayerTextDrawSetString(playerid, MVlockTD[playerid], "~r~LOCKED");
				}
				
                /*strcat((p_PreviousDirection[0] = EOS, p_PreviousDirection), p_TextDirection[playerid]);

				if(IsPlayerInAnyVehicle(playerid)) {
					GetVehicleZAngle(GetPlayerVehicleID(playerid), rz);
				}
				else {
					GetPlayerFacingAngle(playerid, rz);
				}

				if(rz >= 348.75 || rz < 11.25) p_TextDirection[playerid] = "N";
				else if(rz >= 326.25 && rz < 348.75) p_TextDirection[playerid] = "NNE";
				else if(rz >= 303.75 && rz < 326.25) p_TextDirection[playerid] = "NE";
				else if(rz >= 281.25 && rz < 303.75) p_TextDirection[playerid] = "ENE";
				else if(rz >= 258.75 && rz < 281.25) p_TextDirection[playerid] = "E";
				else if(rz >= 236.25 && rz < 258.75) p_TextDirection[playerid] = "ESE";
				else if(rz >= 213.75 && rz < 236.25) p_TextDirection[playerid] = "SE";
				else if(rz >= 191.25 && rz < 213.75) p_TextDirection[playerid] = "SSE";
				else if(rz >= 168.75 && rz < 191.25) p_TextDirection[playerid] = "S";
				else if(rz >= 146.25 && rz < 168.75) p_TextDirection[playerid] = "SSW";
				else if(rz >= 123.25 && rz < 146.25) p_TextDirection[playerid] = "SW";
				else if(rz >= 101.25 && rz < 123.25) p_TextDirection[playerid] = "WSW";
				else if(rz >= 78.75 && rz < 101.25) p_TextDirection[playerid] = "W";
				else if(rz >= 56.25 && rz < 78.75) p_TextDirection[playerid] = "WNW";
				else if(rz >= 33.75 && rz < 56.25) p_TextDirection[playerid] = "NW";
				else if(rz >= 11.5 && rz < 33.75) p_TextDirection[playerid] = "NNW";
				// Credits to Pottus for the above.

				if(strcmp(p_PreviousDirection, p_TextDirection[playerid]))
					return 1;
				
				format(tstr, sizeof(tstr), "%s", p_TextDirection[playerid]);
				PlayerTextDrawSetString(playerid, MVkompasTD[playerid], tstr);*/
			}
			else
			{
			
			}
		}
	}
	return 1;
}

stock GetKecepatanPlayer(playerid)
{
    new Float: x, Float: y, Float: z;
    if(IsPlayerInAnyVehicle(playerid))
    {
        new kendaraansetan = GetPlayerVehicleID(playerid);
        GetVehicleVelocity(kendaraansetan, x, y, z);
    }
    else GetPlayerVelocity(playerid, x, y, z);

    return floatround(floatsqroot(x*x+y*y+z*z)*100);
}

stock GetVehicleSpeedLimit(vehicleid, get3d)//speedlimit speed limit
{
	new Float:x, Float:y, Float:z;
	GetVehicleVelocity(vehicleid, x, y, z);
	return SpeedCheck(x, y, z, 100.0, get3d);
}

stock ModifyVehicleSpeed(vehicleid,mph) //Miles Per Hour
{
	new Float:Vx,Float:Vy,Float:Vz,Float:Speed,Float:multiple;
	GetVehicleVelocity(vehicleid,Vx,Vy,Vz);
	Speed = floatsqroot(Vx*Vx + Vy*Vy + Vz*Vz);
	if(Speed > 0)
	{
		multiple = ((mph + Speed * 100) / (Speed * 100));
		return SetVehicleVelocity(vehicleid,Vx*multiple,Vy*multiple,Vz*multiple);
	}
	return 0;
}

ptask PlayerUpdate[999](playerid)
{
	//Anti-Cheat Vehicle health hack
	for(new v, j = GetVehiclePoolSize(); v <= j; v++) if(GetVehicleModel(v))
    {
        new Float:health;
        GetVehicleHealth(v, health);
        if( (health > VehicleHealthSecurityData[v]) && VehicleHealthSecurity[v] == false)
        {
			if(GetPlayerVehicleID(playerid) == v)
			{
				new playerState = GetPlayerState(playerid);
				if(playerState == PLAYER_STATE_DRIVER)
				{
					SetValidVehicleHealth(v, VehicleHealthSecurityData[v]);
					SendClientMessageToAllEx(COLOR_RED, "BOT SERVER: %s have been auto kicked for vehicle health hack!", pData[playerid][pName]);
					KickEx(playerid);
				}
			}
        }
        if(VehicleHealthSecurity[v] == true)
        {
            VehicleHealthSecurity[v] = false;
        }
        VehicleHealthSecurityData[v] = health;
    }
	/*//Anti-Money Hack
	if(GetPlayerMoney(playerid) > pData[playerid][pMoney])
	{
		SendAdminMessage(COLOR_RED, "Possible visual money hacks detected on %s(%i). Check on this player. "LG_E"($%d).", pData[playerid][pName], playerid, GetPlayerMoney(playerid));
		ResetPlayerMoney(playerid);
		GivePlayerMoney(playerid, pData[playerid][pMoney]);
	}*/
    //Speed Hack unyu unyu
    new jembutveh = GetPlayerVehicleID(playerid);
    if(GetVehicleSpeed(jembutveh) > 220 || GetKecepatanPlayer(playerid) > 220)
    {
        SendClientMessageToAllEx(COLOR_RED, "BOT SERVER: %s(%d) has been auto kicked for speed hacks!", pData[playerid][pName], playerid);
        KickEx(playerid);
    }
	//Anti Armour Hacks
	new Float:A;
	GetPlayerArmour(playerid, A);
	if(A > 98)
	{
		SetPlayerArmourEx(playerid, 0);
		SendClientMessageToAllEx(COLOR_RED, "BOT SERVER: %s(%d) has been auto kicked for armour hacks!", pData[playerid][pName], playerid);
		KickEx(playerid);
	}
	//Weapon AC
	if(pData[playerid][pSpawned] == 1)
    {
        if(GetPlayerWeapon(playerid) != pData[playerid][pWeapon])
        {
            pData[playerid][pWeapon] = GetPlayerWeapon(playerid);

            if(pData[playerid][pWeapon] >= 1 && pData[playerid][pWeapon] <= 45 && pData[playerid][pWeapon] != 40 && pData[playerid][pWeapon] != 22 && pData[playerid][pWeapon] != 2 && pData[playerid][pGuns][g_aWeaponSlots[pData[playerid][pWeapon]]] != GetPlayerWeapon(playerid))
            {
            	pData[playerid][pWeaponAC]++;
                SendAdminMessage(COLOR_RED, "%s(%d) has possibly used weapon hacks (%s), Please to check /spec this player first!", pData[playerid][pName], playerid, ReturnWeaponName(pData[playerid][pWeapon]));
                //SendClientMessageToAllEx(COLOR_RED, "BotCmd: %s was kicked by BOT. Reason: used weapon hacks (%s).", pData[playerid][pName], ReturnWeaponName(pData[playerid][pWeapon]));
                SetWeapons(playerid); //Reload old weapons

                if(pData[playerid][pWeaponAC] >= 5)
                {
                	pData[playerid][pWeaponAC] = 0;
                	SendClientMessageToAllEx(COLOR_RED, "BOT SERVER: %s(%d) has been auto kicked for weapon hacks %s!", pData[playerid][pName], playerid, ReturnWeaponName(pData[playerid][pWeapon]));
					
					SetWeapons(playerid);
					KickEx(playerid);
                }
				//KickEx(playerid);
                //Log_Write("logs/cheat_log.txt", "[%s] %s has possibly used weapon hacks (%s).", ReturnDate(), pData[playerid][pName], ReturnWeaponName(pData[playerid][pWeapon]));
                //return 1;
            }
        }
    }
	//Weapon Atth
	if(NetStats_GetConnectedTime(playerid) - WeaponTick[playerid] >= 250)
	{
		static weaponid, ammo, objectslot, count, index;
 
		for (new i = 2; i <= 7; i++) //Loop only through the slots that may contain the wearable weapons
		{
			GetPlayerWeaponData(playerid, i, weaponid, ammo);
			index = weaponid - 22;
		   
			if (weaponid && ammo && !WeaponSettings[playerid][index][Hidden] && IsWeaponWearable(weaponid) && EditingWeapon[playerid] != weaponid)
			{
				objectslot = GetWeaponObjectSlot(weaponid);
 
				if (GetPlayerWeapon(playerid) != weaponid)
					SetPlayerAttachedObject(playerid, objectslot, GetWeaponModel(weaponid), WeaponSettings[playerid][index][Bone], WeaponSettings[playerid][index][Position][0], WeaponSettings[playerid][index][Position][1], WeaponSettings[playerid][index][Position][2], WeaponSettings[playerid][index][Position][3], WeaponSettings[playerid][index][Position][4], WeaponSettings[playerid][index][Position][5], 1.0, 1.0, 1.0);
 
				else if (IsPlayerAttachedObjectSlotUsed(playerid, objectslot)) RemovePlayerAttachedObject(playerid, objectslot);
			}
		}
		for (new i = 4; i <= 8; i++) if (IsPlayerAttachedObjectSlotUsed(playerid, i))
		{
			count = 0;
 
			for (new j = 22; j <= 38; j++) if (PlayerHasWeapon(playerid, j) && GetWeaponObjectSlot(j) == i)
				count++;
 
			if(!count) RemovePlayerAttachedObject(playerid, i);
		}
		WeaponTick[playerid] = NetStats_GetConnectedTime(playerid);
	}
	
	//Player Update Online Data
	//GetPlayerHealth(playerid, pData[playerid][pHealth]);
    //GetPlayerArmour(playerid, pData[playerid][pArmour]);

	if(pData[playerid][pJail] <= 0)
	{
		if(pData[playerid][pHunger] > 100)
		{
			pData[playerid][pHunger] = 100;
		}
		if(pData[playerid][pHunger] < 0)
		{
			pData[playerid][pHunger] = 0;
		}
		if(pData[playerid][pEnergy] > 100)
		{
			pData[playerid][pEnergy] = 100;
		}
		if(pData[playerid][pEnergy] < 0)
		{
			pData[playerid][pEnergy] = 0;
		}
	}
	
	if(pData[playerid][pHBEMode] == 2 && pData[playerid][IsLoggedIn] == true && pData[playerid][pSick] == 1)
	{
		if(!pData[playerid][pSickIconShown])
		{
			PlayerTextDrawShow(playerid, HospitalSickIcon[playerid]);
			pData[playerid][pSickIconShown] = true;
		}
	}
	else if(pData[playerid][pSickIconShown])
	{
		PlayerTextDrawHide(playerid, HospitalSickIcon[playerid]);
		pData[playerid][pSickIconShown] = false;
	}
	if(pData[playerid][pSickIconShown])
	{
		if(gettime() % 2 == 0)
			PlayerTextDrawShow(playerid, HospitalSickIcon[playerid]);
		else
			PlayerTextDrawHide(playerid, HospitalSickIcon[playerid]);
	}

	if(pData[playerid][pHBEMode] == 1 && pData[playerid][IsLoggedIn] == true)
	{
		new Float:hunger, Float:thirst, Float:health, Float:armor, Float:stressbar;

		health = pData[playerid][pHealth] * 42.0/100;
		PlayerTextDrawTextSize(playerid, FHHealthBar[playerid], health, -13.5);
		PlayerTextDrawShow(playerid, FHHealthBar[playerid]);

		armor = pData[playerid][pArmour] * 42.0/100;
		PlayerTextDrawTextSize(playerid, FHArmorBar[playerid], armor, -13.5);
		PlayerTextDrawShow(playerid, FHArmorBar[playerid]);

		hunger = pData[playerid][pHunger] * -13.5/100;
		PlayerTextDrawTextSize(playerid, FHHungerBar[playerid], 14.0, hunger);
		PlayerTextDrawShow(playerid, FHHungerBar[playerid]);

		thirst = pData[playerid][pEnergy] * -13.5/100;
		PlayerTextDrawTextSize(playerid, FHThirstBar[playerid], 14.0, thirst);
		PlayerTextDrawShow(playerid, FHThirstBar[playerid]);
		stressbar = pData[playerid][pStress] * -13.5 / 100.0;
		PlayerTextDrawTextSize(playerid, FHStressBar[playerid], 14.0, stressbar);
		PlayerTextDrawShow(playerid, FHStressBar[playerid]);

	    if(pData[playerid][pInjured] == 1)
	    {
	    	PlayerTextDrawHide(playerid, FHHealthBar[playerid]);
	    }
	    else
	    {
	    	PlayerTextDrawShow(playerid, FHHealthBar[playerid]);
	    }
	}
	else if(pData[playerid][pHBEMode] == 2 && pData[playerid][IsLoggedIn] == true)
	{
		new Float:thirstbox, Float:hungerbox, Float:stressbox, string[200];
		new money = pData[playerid][pMoney];

		thirstbox = pData[playerid][pEnergy] * 87.0/100;
	    PlayerTextDrawTextSize(playerid, MthirstBOX[playerid], thirstbox, 14.0);
	    PlayerTextDrawShow(playerid, MthirstBOX[playerid]);

	    hungerbox = pData[playerid][pHunger] * 87.0/100;
	    PlayerTextDrawTextSize(playerid, MhungerBOX[playerid], hungerbox, 14.0);
	    PlayerTextDrawShow(playerid, MhungerBOX[playerid]);
	    stressbox = pData[playerid][pStress] * 87.0 / 100.0;
	    PlayerTextDrawTextSize(playerid, StressHudBox[playerid], stressbox, 14.0);
	    PlayerTextDrawShow(playerid, StressHudBox[playerid]);
	    format(string, sizeof(string), "%d%%", pData[playerid][pStress]);
	    PlayerTextDrawSetString(playerid, StressHudSTR[playerid], string);

	    format(string, sizeof(string), "%s", FormatMoney(money));
		PlayerTextDrawSetString(playerid, MpmoneySTR[playerid], string);

		format(string, sizeof(string), "%d%", pData[playerid][pEnergy]);
		PlayerTextDrawSetString(playerid, MthirstSTR[playerid], string);

		format(string, sizeof(string), "%d%", pData[playerid][pHunger]);
		PlayerTextDrawSetString(playerid, MhungerSTR[playerid], string);

		format(string, sizeof(string), "%i", playerid);
		PlayerTextDrawSetString(playerid, MpidSTR[playerid], string);

		format(string, sizeof(string), "G%d", pData[playerid][pGold]);
		PlayerTextDrawSetString(playerid, MpgoldSTR[playerid], string);

		format(string, sizeof(string), "%s", ReturnName(playerid));
		PlayerTextDrawSetString(playerid, MpnameSTR[playerid], string);
	}
	else
	{
	
	}
	
	if(pData[playerid][pHospital] == 1)
    {
		SetPlayerPosition(playerid, 1175.2279, -1344.4092, -34.6073, 264.8697, 4);
		
		SetPlayerInterior(playerid, 4);
		SetPlayerVirtualWorld(playerid, playerid + 100);

		TogglePlayerControllable(playerid, 0);
		pData[playerid][pInjured] = 0;
		pData[playerid][pHospitalTime]++;
		new mstr[64];
		format(mstr, sizeof(mstr), "~n~~n~~n~~w~Recovering... %d", 15 - pData[playerid][pHospitalTime]);
		InfoTD_MSG(playerid, 1000, mstr);

		ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.0, 1, 0, 0, 0, 0);
		ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.0, 1, 0, 0, 0, 0);
        if(pData[playerid][pHospitalTime] >= 15)
        {
            pData[playerid][pHospitalTime] = 0;
            pData[playerid][pHospital] = 0;
			pData[playerid][pHunger] = 50;
			pData[playerid][pEnergy] = 50;
			SetPlayerHealthEx(playerid, 50);
			GivePlayerMoneyEx(playerid, -50);
			SetPlayerHealthEx(playerid, 70);

            for (new i; i < 20; i++)
            {
                SendClientMessage(playerid, -1, "");
            }

			SendClientMessage(playerid, COLOR_GREY, "--------------------------------------------------------------------------------------------------------");
            SendClientMessage(playerid, COLOR_WHITE, "Kamu telah keluar dari rumah sakit, kamu membayar $50 kerumah sakit.");
            SendClientMessage(playerid, COLOR_GREY, "--------------------------------------------------------------------------------------------------------");
			
			SetPlayerPosition(playerid, 1154.8140, -1327.3549, -35.4052, 268.0934, 4);

            TogglePlayerControllable(playerid, 1);
            SetCameraBehindPlayer(playerid);

            SetPlayerVirtualWorld(playerid, 0);
            SetPlayerInterior(playerid, 4);
			ClearAnimations(playerid);
			pData[playerid][pSpawned] = 1;
			SetPVarInt(playerid, "GiveUptime", -1);
		}
    }
	if(pData[playerid][pInjured] == 1 && pData[playerid][pHospital] != 1)
    {
		new mstr[64];
        format(mstr, sizeof(mstr), "/callambulance to request Public Salve transport");
		InfoTD_MSG(playerid, 1000, mstr);
		
		if(GetPVarInt(playerid, "GiveUptime") == -1)
		{
			SetPVarInt(playerid, "GiveUptime", gettime());
		}
		
		if(GetPVarInt(playerid,"GiveUptime"))
        {
            if((gettime()-GetPVarInt(playerid, "GiveUptime")) > 100)
            {
                Info(playerid, "You can now use '/callambulance' to request Public Salve transport.");
                SetPVarInt(playerid, "GiveUptime", 0);
            }
        }
		
        ApplyAnimation(playerid, "SWEET", "Sweet_injuredloop", 4.1, 1, 0, 0, 0, 0, 1);
        SetPlayerHealthEx(playerid, 100);
    }
	if(pData[playerid][pInjured] == 0) //Pengurangan Data - independent of character gender
	{
		new currentTime = gettime();

		if(pData[playerid][pHungerTime] <= 0)
			pData[playerid][pHungerTime] = currentTime;
		else if(currentTime - pData[playerid][pHungerTime] >= 150)
		{
			if(pData[playerid][pHunger] > 0)
				pData[playerid][pHunger]--;
			pData[playerid][pHungerTime] = currentTime;
		}

		if(pData[playerid][pEnergyTime] <= 0)
			pData[playerid][pEnergyTime] = currentTime;
		else if(currentTime - pData[playerid][pEnergyTime] >= 120)
		{
			if(pData[playerid][pEnergy] > 0)
				pData[playerid][pEnergy]--;
			pData[playerid][pEnergyTime] = currentTime;
		}

		// Hunger or thirst reaching zero immediately activates the sick state.
		if(pData[playerid][IsLoggedIn] && pData[playerid][pID] > 0 &&
			(pData[playerid][pHunger] <= 0 || pData[playerid][pEnergy] <= 0) && pData[playerid][pSick] == 0)
		{
			pData[playerid][pSick] = 1;
			pData[playerid][pSickTime] = currentTime;
			Sick_SaveState(playerid);
			SetPlayerDrunkLevel(playerid, 8000);
			Info(playerid, "Kamu jatuh sakit karena lapar atau haus. Gunakan Medicine untuk sembuh.");
		}

		if(pData[playerid][IsLoggedIn] && pData[playerid][pSick] == 1)
		{
			if(pData[playerid][pSickTime] <= 0)
				pData[playerid][pSickTime] = currentTime;
			else if(currentTime - pData[playerid][pSickTime] >= 200)
			{
				new Float:hp;
				GetPlayerHealth(playerid, hp);
				SetPlayerHealthEx(playerid, hp - 3);
				SetPlayerDrunkLevel(playerid, 8000);
				PlayerTextDrawShow(playerid, StressRedScreen[playerid]);
				SetTimerEx("Sick_HideRedScreen", 350, false, "d", playerid);
				ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.1, 0, 1, 1, 1, 1, 1);
				Info(playerid, "Kondisi sakit mengurangi 3 HP. Gunakan Medicine untuk sembuh.");
				pData[playerid][pSickTime] = currentTime;
			}
		}
	}

	//Jail Player
	if(pData[playerid][pJail] > 0)
	{
		if(pData[playerid][pJailTime] > 0)
		{
			pData[playerid][pJailTime]--;
			new mstr[128];
			format(mstr, sizeof(mstr), "~b~~h~You will be unjail in ~w~%d ~b~~h~seconds.", pData[playerid][pJailTime]);
			InfoTD_MSG(playerid, 1000, mstr);
		}
		else
		{
			pData[playerid][pJail] = 0;
			pData[playerid][pJailTime] = 0;
			//SpawnPlayer(playerid);
			SetPlayerPositionEx(playerid, 1543.26, -1669.16, 13.55, 89.69, 2000);
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
			SendClientMessageToAllEx(COLOR_RED, "Server: "GREY2_E" %s(%d) have been un-jailed by the server. (times up)", pData[playerid][pName], playerid);
		}
	}
	//Rehab Player
	if(pData[playerid][pRehab] > 0)
	{
		if(pData[playerid][pRehabTime] > 0)
		{
			pData[playerid][pRehabTime]--;
			new mstr[128];
			format(mstr, sizeof(mstr), "~b~~h~You will be released from rehabitation in ~w~%d ~b~~h~seconds.", pData[playerid][pRehabTime]);
			InfoTD_MSG(playerid, 1000, mstr);
		}
		else
		{
			pData[playerid][pUseDrug] = 0;
			pData[playerid][pRehab] = 0;
			pData[playerid][pRehabTime] = 0;
			//SpawnPlayer(playerid);
			SetPlayerPositionEx(playerid, 2209.39, -63.47, 26.48, 270.25, 2000);
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
			Info(playerid, "You have been released from the rehabilitation period");
		}
	}
	//Arreset Player
	if(pData[playerid][pArrest] > 0)
	{
		if(pData[playerid][pArrestTime] > 0)
		{
			pData[playerid][pArrestTime]--;
			new mstr[128];
			format(mstr, sizeof(mstr), "~b~~h~Kamu akan dikeluarkan dalam  ~w~%d ~b~~h~seconds.", pData[playerid][pArrestTime]);
			InfoTD_MSG(playerid, 1000, mstr);
		}
		else
		{
			pData[playerid][pArrest] = 0;
			pData[playerid][pArrestTime] = 0;
			//SpawnPlayer(playerid);
			SetPlayerPositionEx(playerid, 1543.26, -1669.16, 13.55, 89.69, 2000);
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
			Info(playerid, "Kamu telah dikeluarkan dari penjara! (times up)");
		}
	}
	//JOB BUS
	if(pData[playerid][pBusRoute] && IsABusVeh(GetPlayerVehicleID(playerid)) && pData[playerid][pBuswaiting])
	{
		if(pData[playerid][pBustime] > 0)
		{
			pData[playerid][pBustime]--;
			ShowNotifInfo(playerid, sprintf("Mohon Tunggu Selama %d Detik Untuk Melakukan Perjalanan", pData[playerid][pBustime]), 10000);
			PlayerPlaySound(playerid, 43000, 0.0, 0.0, 0.0);		
		}
		else
		{
			if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket9))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointmarket10, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket16))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointmarket17, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket24))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointmarket25, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket29))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointmarket30, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointmarket33))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointmarket34, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor7))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointelcor8, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor10))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointelcor11, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor15))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointelcor16, 7.0);
			}
			else if(IsPlayerInRangeOfPoint(playerid, 7.0,buspointelcor21))
			{
				pData[playerid][pBuswaiting] = false;
				pData[playerid][pBustime] = 0;
				DisablePlayerCheckpoint(playerid);
				SetPlayerCheckpoint(playerid, buspointelcor22, 7.0);
			}
		}
	}
	return 1;
}

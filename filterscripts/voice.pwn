#pragma warning disable 239, 214
#include <open.mp>
#include <sampvoice>
#include <sscanf2>
#include <Pawn.CMD>
new SV_LSTREAM:lstream[MAX_PLAYERS] = { SV_NULL, ... };
new SV_GSTREAM:phoneStream[MAX_PLAYERS] = { SV_NULL, ... };
stock Voice_CreateLocalStream(playerid)
{
    if(lstream[playerid]) { SvDeleteStream(lstream[playerid]); lstream[playerid]=SV_NULL; }
    if((lstream[playerid]=SvCreateDLStreamAtPlayer(40.0,SV_INFINITY,playerid,0xff0000ff,"Local")))
    {
        SvAddKey(playerid,0x42);
        SendClientMessage(playerid,-1,"Voice: tekan B untuk berbicara. Saat telepon aktif, suara hanya diteruskan ke lawan bicara.");
    }
    return 1;
}
stock SV_GSTREAM:Voice_GetPhoneStream(playerid,targetid)
{
    new SV_GSTREAM:stream=phoneStream[playerid];
    if(!stream) stream=phoneStream[targetid];
    if(!stream)
    {
        stream=SvCreateGStream(0x66ccffff,"Phone Call");
        if(!stream) return SV_NULL;
        phoneStream[playerid]=stream; phoneStream[targetid]=stream;
        SvAttachListenerToStream(stream,playerid); SvAttachListenerToStream(stream,targetid);
    }
    else
    {
        phoneStream[playerid]=stream; phoneStream[targetid]=stream;
        if(!SvHasListenerInStream(stream,playerid)) SvAttachListenerToStream(stream,playerid);
        if(!SvHasListenerInStream(stream,targetid)) SvAttachListenerToStream(stream,targetid);
    }
    return stream;
}
stock Voice_ClearPhoneStream(playerid)
{
    new SV_GSTREAM:stream=phoneStream[playerid];
    if(!stream) return 1;
    SvDetachAllSpeakersFromStream(stream); SvDetachAllListenersFromStream(stream); SvDeleteStream(stream);
    for(new i;i<MAX_PLAYERS;i++) if(phoneStream[i]==stream) phoneStream[i]=SV_NULL;
    return 1;
}
public SV_VOID:OnPlayerActivationKeyPress(SV_UINT:playerid,SV_UINT:keyid)
{
    if(keyid!=0x42) return;
    new targetid=GetPVarInt(playerid,"phone_call");
    if(targetid>=0&&targetid<MAX_PLAYERS&&IsPlayerConnected(targetid)&&GetPVarInt(targetid,"phone_call")==playerid)
    {
        new SV_GSTREAM:stream=Voice_GetPhoneStream(playerid,targetid);
        if(stream) SvAttachSpeakerToStream(stream,playerid);
        return;
    }
    if(lstream[playerid]) SvAttachSpeakerToStream(lstream[playerid],playerid);
}
public SV_VOID:OnPlayerActivationKeyRelease(SV_UINT:playerid,SV_UINT:keyid)
{
    if(keyid!=0x42) return;
    if(phoneStream[playerid]) { SvDetachSpeakerFromStream(phoneStream[playerid],playerid); return; }
    if(lstream[playerid]) SvDetachSpeakerFromStream(lstream[playerid],playerid);
}
public OnPlayerConnect(playerid)
{
    SetPVarInt(playerid,"phone_call",INVALID_PLAYER_ID);
    if(SvGetVersion(playerid)==SV_NULL) SendClientMessage(playerid,-1,"Could not find plugin sampvoice.");
    else if(SvHasMicro(playerid)==SV_FALSE) SendClientMessage(playerid,-1,"The microphone could not be found.");
    else Voice_CreateLocalStream(playerid);
    phoneStream[playerid]=SV_NULL;
}
public OnPlayerSpawn(playerid)
{
    if(SvGetVersion(playerid)==SV_NULL) SendClientMessage(playerid,-1,"Could not find plugin sampvoice.");
    else if(SvHasMicro(playerid)==SV_FALSE) SendClientMessage(playerid,-1,"The microphone could not be found.");
    else if(!lstream[playerid]) Voice_CreateLocalStream(playerid);
}
public OnPlayerUpdate(playerid)
{
    if(phoneStream[playerid])
    {
        new targetid=GetPVarInt(playerid,"phone_call");
        if(targetid<0||targetid>=MAX_PLAYERS||!IsPlayerConnected(targetid)||GetPVarInt(targetid,"phone_call")!=playerid)
            Voice_ClearPhoneStream(playerid);
    }
    return 1;
}
public OnPlayerDisconnect(playerid,reason)
{
    #pragma unused reason
    Voice_ClearPhoneStream(playerid);
    new targetid=GetPVarInt(playerid,"phone_call");
    if(targetid>=0&&targetid<MAX_PLAYERS&&IsPlayerConnected(targetid)) SetPVarInt(targetid,"phone_call",INVALID_PLAYER_ID);
    if(lstream[playerid]) { SvDeleteStream(lstream[playerid]); lstream[playerid]=SV_NULL; }
    return 1;
}

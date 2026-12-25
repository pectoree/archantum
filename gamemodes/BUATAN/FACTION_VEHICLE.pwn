// Legacy faction spawn-point garage retired. Vehicle ownership and access now use FACTION/GARAGE.pwn.
forward FactionGarage_IsFactionVehicle(vehicleid,factionid);

#define MAX_FACTIONVEH 500

enum E_FACTIONVEH
{
    fvVeh,
    fvFaction,
    Float:fvPosX,
    Float:fvPosY,
    Float:fvPosZ,
    Float:fvPosA,
    fvColor1,
    fvColor2,
    Text3D:fvLabel
}

new fvData[MAX_FACTIONVEH][E_FACTIONVEH],
Iterator:FactionVeh<MAX_FACTIONVEH>;

IsSAPDCar(carid)
{
    if(FactionGarage_IsFactionVehicle(carid,1)) return 1;
    for(new i = 0; i < MAX_FACTIONVEH; i++)
    {
        if(Iter_Contains(FactionVeh, i))
        {
            if(carid == fvData[i][fvVeh])
            {
                if(fvData[i][fvFaction] == 1)
                {
                    return 1;
                }
            }
        }
    }
    return 0;
}

IsSAGSCar(carid)
{
    if(FactionGarage_IsFactionVehicle(carid,2)) return 1;
    for(new i = 0; i < MAX_FACTIONVEH; i++)
    {
        if(Iter_Contains(FactionVeh, i))
        {
            if(carid == fvData[i][fvVeh])
            {
                if(fvData[i][fvFaction] == 2)
                {
                    return 1;
                }
            }
        }
    }
    return 0;
}

IsSAMDCar(carid)
{
    if(FactionGarage_IsFactionVehicle(carid,3)) return 1;
    for(new i = 0; i < MAX_FACTIONVEH; i++)
    {
        if(Iter_Contains(FactionVeh, i))
        {
            if(carid == fvData[i][fvVeh])
            {
                if(fvData[i][fvFaction] == 3)
                {
                    return 1;
                }
            }
        }
    }
    return 0;
}

IsSANACar(carid)
{
    if(FactionGarage_IsFactionVehicle(carid,4)) return 1;
    for(new i = 0; i < MAX_FACTIONVEH; i++)
    {
        if(Iter_Contains(FactionVeh, i))
        {
            if(carid == fvData[i][fvVeh])
            {
                if(fvData[i][fvFaction] == 4)
                {
                    return 1;
                }
            }
        }
    }
    return 0;
}


// Compatibility helper not provided by DATA/NATIVE.pwn.
// Keep this module before gameplay modules that call GetEngineStatus.

stock GetEngineStatus(vehicleid)
{
    if (!IsValidVehicle(vehicleid))
        return 0;

    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    return (engine == VEHICLE_PARAMS_ON);
}

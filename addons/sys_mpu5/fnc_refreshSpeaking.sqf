#include "script_component.hpp"
/*
 * Author: UKSF
 * On the next frame, starts reception of every remote radio transmission that is in progress, is not yet heard, and a radio of the player can now receive. ACRE checks eligibility only when a transmission starts, so a talk group, gateway or mesh link that changes during the transmission needs this check. A radio that can no longer receive stops through the normal speaking update.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call acre_sys_mpu5_fnc_refreshSpeaking
 *
 * Public: No
 */

if (!hasInterface || {GVAR(refreshQueued)}) exitWith {};
GVAR(refreshQueued) = true;

[{
    GVAR(refreshQueued) = false;
    private _radios = ([] call EFUNC(sys_data,getPlayerRadioList)) + EGVAR(sys_core,nearRadios);
    {
        (HASH_GET(EGVAR(sys_core,keyedRadioIds),_x)) params ["_netId", "_speakingId"];
        private _unit = objectFromNetId _netId;
        if (!isNull _unit && {!(_unit in EGVAR(sys_core,keyedMicRadios))}) then {
            private _okRadios = ((([[_x], _radios, false] call EFUNC(sys_modes,checkAvailability)) select 0) select 1) - [ACRE_BROADCASTING_RADIOID];
            if (_okRadios isNotEqualTo []) then {
                [str _speakingId, _unit getVariable [QEGVAR(core,languageId), 0], _netId, "1", _x] call EFUNC(sys_core,remoteStartSpeaking);
            };
        };
    } forEach HASH_KEYS(EGVAR(sys_core,keyedRadioIds));
}] call CBA_fnc_execNextFrame;

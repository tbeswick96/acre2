#include "script_component.hpp"
/*
 * Author: UKSF
 * Returns the squelch level of an ordinary radio: the radio's squelch for a PRC-77, else the squelch of its current channel, with the same rule that the radio's own receive handling uses. A radio type without squelch returns -999.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Squelch level in dBm <NUMBER>
 *
 * Example:
 * ["acre_prc152_id_1"] call acre_sys_mpu5_fnc_squelchLevel
 *
 * Public: No
 */

params ["_radioId"];

private _id = toLower _radioId;
if (_id find "acre_prc343" == 0) exitWith {-100};
if (_id find "acre_prc77" == 0) exitWith {-116 + ([_radioId, "getState", "squelch"] call EFUNC(sys_data,dataEvent))};

private _base = switch (true) do {
    case (_id find "acre_prc152" == 0): {-116};
    case (_id find "acre_prc117f" == 0): {-118};
    case (_id find "acre_prc148" == 0);
    case (_id find "acre_bf888s" == 0): {-123};
    default {nil};
};
if (isNil "_base") exitWith {-999};

private _channels = [_radioId, "getState", "channels"] call EFUNC(sys_data,dataEvent);
if (isNil "_channels") exitWith {_base};
private _channel = _channels param [[_radioId, "getCurrentChannel"] call EFUNC(sys_data,dataEvent), locationNull];
if (isNull _channel) exitWith {_base};
_base + (_channel getVariable ["squelch", 0])

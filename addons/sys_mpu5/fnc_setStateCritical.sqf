#include "script_component.hpp"
/*
 * Author: UKSF
 * Sets an MPU-5 state at high network priority. A changed talk group, monitor, TX slot, gateway or bridge can make a transmission that is already in progress hearable, so the receiving client checks the current speakers again on the next frame.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event <STRING>
 * 2: State name and value <ARRAY>
 * 3: Radio data <HASH>
 * 4: Remote <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_mpu5_id_1", "setStateCritical", ["mpu5TxTalkgroup", 3], _radioData, true] call acre_sys_mpu5_fnc_setStateCritical
 *
 * Public: No
 */

_this call EFUNC(sys_bf888s,setState);
[] call FUNC(refreshSpeaking);

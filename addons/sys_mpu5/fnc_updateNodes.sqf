#include "script_component.hpp"
/*
 * Author: UKSF
 * Rebuilds the list of powered MPU-5 mesh nodes, drops the links of nodes that left the mesh, and rebuilds the list of radio over IP links whose ordinary radio is powered and carried by the same unit or container as its MPU-5. When a link was added or the radio over IP links changed, it checks the transmissions in progress again.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call acre_sys_mpu5_fnc_updateNodes
 *
 * Public: No
 */

private _nodes = createHashMap;
{
    if (_x find MPU5_ID_PREFIX == 0 && {[_x] call EFUNC(sys_data,isRadioInitialized)} && {([_x, "getOnOffState"] call EFUNC(sys_data,dataEvent)) isEqualTo 1}) then {
        private _object = (HASH_GET(EGVAR(sys_server,objectIdRelationTable),_x)) select 0;
        if (!isNull _object) then {
            _nodes set [_x, _object];
        };
    };
} forEach HASH_KEYS(EGVAR(sys_server,objectIdRelationTable));

private _links = createHashMap;
{
    _links set [_x, (GVAR(links) getOrDefault [_x, []]) select {_x in _nodes}];
} forEach _nodes;

GVAR(nodes) = _nodes;
GVAR(nodeIds) = keys _nodes;
GVAR(links) = _links;

private _gateways = [];
{
    ([_x] call FUNC(getGateway)) params [["_legacyId", ""], ["_talkgroup", 0]];
    if (_legacyId != "" && {[_legacyId] call EFUNC(sys_data,isRadioInitialized)} && {([_legacyId, "getOnOffState"] call EFUNC(sys_data,dataEvent)) isEqualTo 1}) then {
        private _legacyObject = (EGVAR(sys_server,objectIdRelationTable) getVariable [_legacyId, []]) param [0, objNull];
        if (!isNull _legacyObject && {_legacyObject isEqualTo _y}) then {
            _gateways pushBack [_x, _legacyId, _talkgroup];
        };
    };
} forEach _nodes;
if (GVAR(linksAdded) || {_gateways isNotEqualTo GVAR(gateways)}) then {
    GVAR(linksAdded) = false;
    [] call FUNC(refreshSpeaking);
};
GVAR(gateways) = _gateways;

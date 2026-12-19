#!/usr/bin/env bash
# Prüft, dass die entkoppelte Variable ihre ID behält (ApplyChanges, Neustart),
# nur bei Typwechsel der Quelle neu angelegt wird, und dass Referenzen beim Quellwechsel stimmen.
# Aufruf: tests/test-variablen-id.sh  (Instanz muss laufen: symcon-test up Decoupler)
set -uo pipefail
MOD='{3618FEA5-0016-41D5-A366-DFE95D22767B}'
r() { symcon-test rpc "$@" | jq -c 'if has("result") then .result else .error end'; }
fail=0
ok()   { echo "OK   $1"; }
bad()  { echo "FAIL $1"; fail=1; }
expect() { if [ "$2" = "$3" ]; then ok "$1 ($2)"; else bad "$1 (ist $2, erwartet $3)"; fi; }

F1=$(r IPS_CreateVariable '[2]'); r IPS_SetName "[$F1,\"Quelle Float 1\"]" >/dev/null
F2=$(r IPS_CreateVariable '[2]'); r IPS_SetName "[$F2,\"Quelle Float 2\"]" >/dev/null
B1=$(r IPS_CreateVariable '[0]'); r IPS_SetName "[$B1,\"Quelle Bool\"]" >/dev/null
S1=$(r IPS_CreateVariable '[3]'); r IPS_SetName "[$S1,\"Quelle String\"]" >/dev/null
INST=$(r IPS_CreateInstance "[\"$MOD\"]"); r IPS_SetName "[$INST,\"Decoupler ID-Test\"]" >/dev/null
valId()  { r IPS_GetObjectIDByIdent "[\"Value\",$INST]"; }
refs()   { r IPS_GetInstance "[$INST]" >/dev/null; symcon-test rpc IPS_GetReferenceList "[$INST]" 2>/dev/null | jq -c 'if has("result") then .result else .error end'; }
status() { symcon-test rpc IPS_GetInstance "[$INST]" | jq '.result.InstanceStatus'; }
setSrc() { r IPS_SetProperty "[$INST,\"Source\",$1]" >/dev/null; r IPS_ApplyChanges "[$INST]" >/dev/null; }

setSrc "$F1"; r SetValue "[$F1,12.5]" >/dev/null; sleep 0.5
ID0=$(valId); echo "Value-ID nach Einrichtung: $ID0"

r IPS_ApplyChanges "[$INST]" >/dev/null
expect "ID nach erneutem ApplyChanges" "$(valId)" "$ID0"
expect "Wert nach erneutem ApplyChanges" "$(r GetValue "[$(valId)]")" "12.5"

setSrc "$F2"
expect "ID nach Wechsel auf Quelle gleichen Typs" "$(valId)" "$ID0"
expect "Referenzen nach Quellwechsel" "$(refs)" "[$F2]"

setSrc "$B1"
NEW=$(valId); if [ "$NEW" != "$ID0" ]; then ok "neue ID bei Typwechsel Float->Bool ($NEW)"; else bad "ID bei Typwechsel unverändert"; fi
expect "Typ nach Typwechsel" "$(symcon-test rpc IPS_GetVariable "[$NEW]" | jq '.result.VariableType')" "0"

setSrc "$S1"
expect "Status bei String-Quelle" "$(status)" "201"
expect "Variable bei String-Quelle bleibt erhalten" "$(valId)" "$NEW"

setSrc "$F1"; ID1=$(valId)
echo "Neustart von Symcon ..."; symcon-test restart >/dev/null 2>&1
for i in $(seq 1 60); do [ "$(symcon-test rpc IPS_GetKernelRunlevel 2>/dev/null | jq '.result')" = "10103" ] && break; sleep 2; done
expect "ID nach Neustart" "$(valId)" "$ID1"
echo "Instanz=$INST"
exit $fail

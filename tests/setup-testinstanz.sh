#!/usr/bin/env bash
# Legt in der Wegwerf-Testinstanz eine Float-Quellvariable und eine Decoupler-Instanz an
# und prüft die Filter. Aufruf: tests/setup-testinstanz.sh  (Instanz muss laufen: symcon-test up Decoupler)
set -euo pipefail
MOD='{3618FEA5-0016-41D5-A366-DFE95D22767B}'
r() { symcon-test rpc "$@" | jq -c '.result // .error'; }

SRC=$(r IPS_CreateVariable '[2]'); r IPS_SetName "[$SRC,\"Quelle\"]" >/dev/null
INST=$(r IPS_CreateInstance "[\"$MOD\"]"); r IPS_SetName "[$INST,\"Decoupler Test\"]" >/dev/null
r IPS_SetProperty "[$INST,\"Source\",$SRC]" >/dev/null
r IPS_SetProperty "[$INST,\"IsLowFilterActive\",true]" >/dev/null
r IPS_SetProperty "[$INST,\"LowFilterValue\",0]" >/dev/null
r IPS_SetProperty "[$INST,\"IsHighFilterActive\",true]" >/dev/null
r IPS_SetProperty "[$INST,\"HighFilterValue\",100]" >/dev/null
r IPS_SetProperty "[$INST,\"ListOfIgnoreValues\",\"[{\\\"Value\\\":42}]\"]" >/dev/null
r IPS_ApplyChanges "[$INST]" >/dev/null
echo "Quelle=$SRC Instanz=$INST Status=$(symcon-test rpc IPS_GetInstance "[$INST]" | jq '.result.InstanceStatus')"
VAL=$(r IPS_GetObjectIDByIdent "[\"Value\",$INST]")

fail=0
check() { # $1 Eingabe, $2 erwarteter Ausgabewert
  r SetValue "[$SRC,$1]" >/dev/null; sleep 0.5
  got=$(r GetValue "[$VAL]")
  if [ "$(jq -n "$got == $2")" = true ]; then echo "OK   in=$1 -> $got"; else echo "FAIL in=$1 -> $got (erwartet $2)"; fail=1; fi
}
check 10 10      # durchgereicht
check 50 50      # durchgereicht
check -5 50      # unter Low-Filter -> verworfen
check 150 50     # über High-Filter -> verworfen
check 42 50      # Ignore-Liste -> verworfen
check 60.5 60.5  # durchgereicht
exit $fail

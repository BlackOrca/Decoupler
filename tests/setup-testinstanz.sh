#!/usr/bin/env bash
# Legt in der Wegwerf-Testinstanz eine Float-Quellvariable und eine Decoupler-Instanz an
# und prüft die Filter. Aufruf: tests/setup-testinstanz.sh  (Instanz muss laufen: symcon-test up Decoupler)
set -euo pipefail
MOD='{3618FEA5-0016-41D5-A366-DFE95D22767B}'
r() { symcon-test rpc "$@" | jq -c 'if has("result") then .result else .error end'; }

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

# Maximale Änderung: Sprünge > 20 werden verworfen
r IPS_SetProperty "[$INST,\"IsMaxValueChangeActive\",true]" >/dev/null
r IPS_SetProperty "[$INST,\"MaxValueChange\",20]" >/dev/null
r IPS_ApplyChanges "[$INST]" >/dev/null
check 70 70      # Sprung 9.5 -> durchgereicht
check 95 70      # Sprung 25 -> verworfen
check 85 85      # Sprung 15 -> durchgereicht

# Invertieren bei aktiver maximaler Änderung einschalten (Ausgabe steht bei 85):
# Der aktuelle Quellwert 85 muss sofort invertiert übernommen werden.
r IPS_SetProperty "[$INST,\"UseValueInverting\",true]" >/dev/null
r IPS_ApplyChanges "[$INST]" >/dev/null; sleep 0.5
got=$(r GetValue "[$VAL]")
if [ "$(jq -n "$got == -85")" = true ]; then echo "OK   Invertieren eingeschaltet -> $got"; else echo "FAIL Invertieren eingeschaltet -> $got (erwartet -85)"; fail=1; fi
check 95 -95     # Sprung 10 -> invertiert durchgereicht
check 150 -95    # über Obergrenze -> verworfen
check 60 -95     # Sprung 35 -> verworfen
check 80 -80     # Sprung 15 zum letzten übernommenen Wert 95 -> durchgereicht

# Invertieren wieder ausschalten: aktueller Quellwert 80 wird sofort normal übernommen
r IPS_SetProperty "[$INST,\"UseValueInverting\",false]" >/dev/null
r IPS_ApplyChanges "[$INST]" >/dev/null; sleep 0.5
got=$(r GetValue "[$VAL]")
if [ "$(jq -n "$got == 80")" = true ]; then echo "OK   Invertieren ausgeschaltet -> $got"; else echo "FAIL Invertieren ausgeschaltet -> $got (erwartet 80)"; fail=1; fi

# Neue Instanz mit aktiver maximaler Änderung: der erste Wert weit weg von 0 wird übernommen
MSRC=$(r IPS_CreateVariable '[2]'); r IPS_SetName "[$MSRC,\"Quelle Max\"]" >/dev/null
r SetValue "[$MSRC,500]" >/dev/null
MINST=$(r IPS_CreateInstance "[\"$MOD\"]"); r IPS_SetName "[$MINST,\"Decoupler Max\"]" >/dev/null
r IPS_SetProperty "[$MINST,\"Source\",$MSRC]" >/dev/null
r IPS_SetProperty "[$MINST,\"IsMaxValueChangeActive\",true]" >/dev/null
r IPS_SetProperty "[$MINST,\"MaxValueChange\",10]" >/dev/null
r IPS_ApplyChanges "[$MINST]" >/dev/null; sleep 0.5
MVAL=$(r IPS_GetObjectIDByIdent "[\"Value\",$MINST]")
got=$(r GetValue "[$MVAL]")
if [ "$(jq -n "$got == 500")" = true ]; then echo "OK   neue Instanz übernimmt ersten Wert -> $got"; else echo "FAIL neue Instanz übernimmt ersten Wert -> $got (erwartet 500)"; fail=1; fi
SRC=$MSRC VAL=$MVAL
check 505 505    # Sprung 5 -> durchgereicht
check 600 505    # Sprung 95 -> verworfen

# Nach einem Neustart ist der Puffer leer: Vergleichswert kommt aus der entkoppelten Variable (505)
echo "Neustart von Symcon ..."; symcon-test restart >/dev/null 2>&1
for i in $(seq 1 60); do [ "$(symcon-test rpc IPS_GetKernelRunlevel 2>/dev/null | jq '.result')" = "10103" ] && break; sleep 2; done
check 700 505    # Sprung 195 -> verworfen
check 512 512    # Sprung 7 -> durchgereicht

# Boolean-Quelle mit Invertieren
BSRC=$(r IPS_CreateVariable '[0]'); r IPS_SetName "[$BSRC,\"Quelle Bool\"]" >/dev/null
BINST=$(r IPS_CreateInstance "[\"$MOD\"]"); r IPS_SetName "[$BINST,\"Decoupler Bool\"]" >/dev/null
r IPS_SetProperty "[$BINST,\"Source\",$BSRC]" >/dev/null
r IPS_SetProperty "[$BINST,\"UseValueInverting\",true]" >/dev/null
r IPS_ApplyChanges "[$BINST]" >/dev/null
BVAL=$(r IPS_GetObjectIDByIdent "[\"Value\",$BINST]")
for pair in "true false" "false true"; do
  set -- $pair; r SetValue "[$BSRC,$1]" >/dev/null; sleep 0.5
  got=$(r GetValue "[$BVAL]")
  if [ "$got" = "$2" ]; then echo "OK   bool in=$1 -> $got"; else echo "FAIL bool in=$1 -> $got (erwartet $2)"; fail=1; fi
done
exit $fail

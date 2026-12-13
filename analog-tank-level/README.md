# Analog Tank Level Control

Fill and stop on analog levels, a high-level alarm, a valve output and a fill-cycle counter.

- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install
- 🤖 Section 7 and 8.7 of the [AI Program Guide](https://accautomation.ca/simulator/acc-ai-guide.md) walk through this program line by line.

## Files

- [`acc-example-analog-tank-level.json`](acc-example-analog-tank-level.json): Ladder logic
- [`acc-example-analog-tank-level.st`](acc-example-analog-tank-level.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
3. Press **RUN** and test it.

## Ladder logic: Analog Tank Level Control

> Generic example (not tied to one scene). AX1 = tank level 0-4095 (0-100%). Fill starts below 20% (819) and stops above 85% (3481). AY1 = inlet valve position. Y3 = high-level alarm above 95% (3890). CT1 counts fill cycles; Y4 = service due after 5 fills; X3 resets the count.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: FILL REQUEST ON — level below 20% (819) and Stop OK
    IF   AX1 < 819 AND X2
    THEN OTL C101  (latch ON)

Rung 2: FILL REQUEST OFF — level above 85% (3481) OR Stop pressed (compare inside a branch)
    IF   (AX1 > 3481 OR NOT X2)
    THEN OTU C101  (unlatch)

Rung 3: Y1 INLET VALVE — open while filling
    IF   C101
    THEN OTE Y1

Rung 4: AY1 VALVE FULL OPEN — MOV constant 4095 while filling
    IF   C101
    THEN MOV 4095 -> AY1

Rung 5: AY1 VALVE CLOSED — MOV constant 0 when not filling (MOV holds its last value, so both states need a rung)
    IF   NOT C101
    THEN MOV 0 -> AY1

Rung 6: Y3 HIGH LEVEL ALARM — level at or above 95% (3890)
    IF   AX1 >= 3890
    THEN OTE Y3

Rung 7: FILL CYCLE COUNTER — counts each OFF-to-ON of the fill request
    IF   C101
    THEN CTU CT1  preset 5

Rung 8: Y4 SERVICE DUE — counter done (5 fills)
    IF   CT1
    THEN OTE Y4

Rung 9: COUNTER RESET — Service Reset PB clears CT1
    IF   X3
    THEN RES CT1
```


**Address comments**

| Address | Description |
|---|---|
| `X2` | Stop PB N.C. |
| `X3` | Service Reset PB |
| `AX1` | Tank Level 0-4095 |
| `AY1` | Inlet Valve Position |
| `Y1` | Inlet Valve Open |
| `Y3` | High Level Alarm |
| `Y4` | Service Due |
| `C101` | Fill Request |
| `CT1` | Fill Cycle Count |

## Structured Text: `acc-example-analog-tank-level.st`

```iecst
(* ANALOG TANK LEVEL CONTROL - Structured Text *)
(* AX1 Tank level 0-4095  X2 Stop PB (N.C.)  X3 Service reset *)
(* Y1 Inlet valve  Y3 High alarm  Y4 Service due  AY1 Valve position *)

VAR
    FillCount : CTU;
END_VAR

(* Fill request with 20 % / 85 % dead band; Stop closes the valve *)
IF AX1 < 819 AND X2 THEN
    C101 := TRUE;
END_IF;
IF AX1 > 3481 OR NOT X2 THEN
    C101 := FALSE;
END_IF;

(* Outputs *)
Y1 := C101;
IF C101 THEN
    AY1 := 4095;
ELSE
    AY1 := 0;
END_IF;
Y3 := AX1 >= 3890;

(* Count fill cycles; service due after 5 *)
FillCount(CU := C101, R := X3, PV := 5);
Y4 := FillCount.Q;
```


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

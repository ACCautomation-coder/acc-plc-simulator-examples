# Pump Dead Band (Hysteresis): Why a Pump Short Cycles

The first program makes the pump chatter on purpose with a single setpoint. The second fixes it with a dead band.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-pump-dead-band-hysteresis/
- ▶️ **Video:** https://youtu.be/ayPj69bhgyo
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-tank-pump-chatter.json`](acc-example-tank-pump-chatter.json): Ladder logic
- [`acc-example-tank-pump-deadband.json`](acc-example-tank-pump-deadband.json): Ladder logic
- [`acc-example-tank-pump-deadband.st`](acc-example-tank-pump-deadband.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Tank Fill scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Tank Pump Chatter (No Dead Band)

> Tank Fill scene, linked as the only scene at offset 0. Simulator v1.133+: the tank's 4-20 mA level transmitter is wired to AX1 (default 4-20 mA card: 0-4095 counts). The scene holds X4 Stop (N.C.), X5 E-Stop (N.C.) and X6 Auto ON. Press Start X3 to run. THIS PROGRAM HAS THE BUG ON PURPOSE. The drain pump Y2 is the pump being controlled. While running, the inlet Y1 opens on the 1 s clock SB6 (half a second in every second) to stand in for product arriving from an upstream machine; a real plant would not have this rung. SCL scales AX1 to percent in D1 (REAL). D10 = setpoint 50.0 % (REAL, loaded with the program). Rung 0003 runs the pump whenever the level is at or above D10, with no dead band, so once the level reaches 50 % the pump turns on and off about once a second. D20 counts pump starts (INT); Start X3 clears it. Y3 = high level alarm at 90 % or the overflow float X10. The fix is in acc-example-tank-pump-deadband.json.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: LEVEL % — SCL scales AX1 counts 0–4095 to 0.0–100.0 % in D1 (REAL)
    IF   SB1
    THEN SCL D1 := scale AX1 from 0..4095 to 0..100  [REAL]

Rung 2: AUTO RUN — (Start X3 OR seal-in C1) · Stop X4 N.C. · E-Stop X5 N.C. · Auto X6
    IF   (X3 OR C1) AND X4 AND X5 AND X6
    THEN OTE C1

Rung 3: INFLOW (test load) — stands in for an upstream machine: inlet Y1 open half a second in every second (SB6) while running. Not part of a real pump program
    IF   C1 AND SB6 AND NOT X10
    THEN OTE Y1

Rung 4: Y2 PUMP — running and level at or above the setpoint D10 (50.0 %). One setpoint, no dead band: the bug
    IF   C1 AND D1 >= D10 [REAL]
    THEN OTE Y2

Rung 5: PUMP STARTS — one count on each rising edge of Y2 (D20, INT)
    IF   RISING(Y2)
    THEN INC D20  [INT]

Rung 6: CLEAR STARTS — each press of Start X3 sets the start count back to 0
    IF   RISING(X3)
    THEN MOV 0 -> D20 [INT]

Rung 7: Y3 HIGH LEVEL ALARM — level at or above 90.0 % OR overflow float X10
    IF   (D1 >= 90 [REAL] OR X10)
    THEN OTE Y3
```


**Address comments**

| Address | Description |
|---|---|
| `SB1` | Always ON |
| `SB6` | 1 s Clock |
| `AX1` | Level counts |
| `D1` | Level % |
| `D10` | Setpoint % |
| `D20` | Pump Starts |
| `X3` | Start PB |
| `X4` | Stop N.C. |
| `X5` | E-Stop N.C. |
| `X6` | Auto Mode |
| `X10` | Overflow Float |
| `C1` | Auto Running |
| `Y1` | Inflow (Test) |
| `Y2` | Pump |
| `Y3` | High Alarm |


Starting values saved with the program: `D11` = 16968.

## Ladder logic: Tank Pump Dead Band (Hysteresis)

> Tank Fill scene, linked as the only scene at offset 0. Simulator v1.133+: the tank's 4-20 mA level transmitter is wired to AX1 (default 4-20 mA card: 0-4095 counts). The scene holds X4 Stop (N.C.), X5 E-Stop (N.C.) and X6 Auto ON. Press Start X3 to run. The drain pump Y2 is the pump being controlled. While running, the inlet Y1 opens on the 1 s clock SB6 (half a second in every second) to stand in for product arriving from an upstream machine; a real plant would not have this rung. SCL scales AX1 to percent in D1 (REAL). D10 = setpoint 50.0 % and D12 = dead band 40.0 % (REAL, loaded with the program; change them on the D tab with the PLC in STOP). CPT works out the pump ON level D14 = D10 + D12 / 2 (70.0 %) and the pump OFF level D16 = D10 - D12 / 2 (30.0 %). The pump latch C2 turns on at or above D14 and off at or below D16 (hysteresis), so the pump runs about 20 s and rests about 20 s instead of switching every second. D20 counts pump starts (INT); Start X3 clears it. Y3 = high level alarm at 90 % or the overflow float X10. Compare with acc-example-tank-pump-chatter.json, the same program with a single setpoint and no dead band.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: LEVEL % — SCL scales AX1 counts 0–4095 to 0.0–100.0 % in D1 (REAL)
    IF   SB1
    THEN SCL D1 := scale AX1 from 0..4095 to 0..100  [REAL]

Rung 2: AUTO RUN — (Start X3 OR seal-in C1) · Stop X4 N.C. · E-Stop X5 N.C. · Auto X6
    IF   (X3 OR C1) AND X4 AND X5 AND X6
    THEN OTE C1

Rung 3: INFLOW (test load) — stands in for an upstream machine: inlet Y1 open half a second in every second (SB6) while running. Not part of a real pump program
    IF   C1 AND SB6 AND NOT X10
    THEN OTE Y1

Rung 4: ON AND OFF LEVELS — from setpoint D10 and dead band D12 (REAL): ON D14 = D10 + D12/2, OFF D16 = D10 − D12/2
    IF   SB1
    THEN CPT D14 := D10 + D12 / 2.0  [REAL] ; CPT D16 := D10 - D12 / 2.0  [REAL]

Rung 5: PUMP ON — running and level at or above the ON level D14 (latch C2)
    IF   C1 AND D1 >= D14 [REAL]
    THEN OTL C2  (latch ON)

Rung 6: PUMP OFF — level at or below the OFF level D16 OR not running (unlatch C2). Between D16 and D14 the pump keeps doing what it was doing: that is the dead band
    IF   (D1 <= D16 [REAL] OR NOT C1)
    THEN OTU C2  (unlatch)

Rung 7: Y2 PUMP — follows the pump latch C2
    IF   C2
    THEN OTE Y2

Rung 8: PUMP STARTS — one count on each rising edge of Y2 (D20, INT)
    IF   RISING(Y2)
    THEN INC D20  [INT]

Rung 9: CLEAR STARTS — each press of Start X3 sets the start count back to 0
    IF   RISING(X3)
    THEN MOV 0 -> D20 [INT]

Rung 10: Y3 HIGH LEVEL ALARM — level at or above 90.0 % OR overflow float X10
    IF   (D1 >= 90 [REAL] OR X10)
    THEN OTE Y3
```


**Address comments**

| Address | Description |
|---|---|
| `SB1` | Always ON |
| `SB6` | 1 s Clock |
| `AX1` | Level counts |
| `D1` | Level % |
| `D10` | Setpoint % |
| `D12` | Dead Band % |
| `D14` | Pump ON % |
| `D16` | Pump OFF % |
| `D20` | Pump Starts |
| `X3` | Start PB |
| `X4` | Stop N.C. |
| `X5` | E-Stop N.C. |
| `X6` | Auto Mode |
| `X10` | Overflow Float |
| `C1` | Auto Running |
| `C2` | Pump Called |
| `Y1` | Inflow (Test) |
| `Y2` | Pump |
| `Y3` | High Alarm |


Starting values saved with the program: `D11` = 16968, `D13` = 16928.

## Structured Text: `acc-example-tank-pump-deadband.st`

```iecst
(* TANK PUMP DEAD BAND (HYSTERESIS) - Structured Text                       *)
(* Tank Fill scene, linked as the only scene at offset 0. Simulator v1.133+. *)
(* AX1 = tank level 0-4095 counts (4-20 mA transmitter on a 4-20 mA card).    *)
(* X3 Start PB  X4 Stop PB (N.C.)  X5 E-Stop (N.C.)  X6 Auto  X10 Overflow    *)
(* Y1 Inlet (test inflow)  Y2 Pump  Y3 High level alarm                       *)
(* The scene holds X4, X5 and X6 ON. Press Start X3 to run.                   *)

VAR
    LevelPct   : REAL;            (* 0.0 - 100.0 %                   *)
    Setpoint   : REAL := 50.0;    (* middle of the band, %           *)
    DeadBand   : REAL := 40.0;    (* width of the band, %            *)
    OnLevel    : REAL;            (* pump starts at or above this    *)
    OffLevel   : REAL;            (* pump stops at or below this     *)
    Running    : BOOL;
    PumpCalled : BOOL;
    PumpEdge   : R_TRIG;
    StartEdge  : R_TRIG;
    Starts     : INT := 0;        (* pump starts since the last Start *)
END_VAR

(* Level in percent, the same formula SCL uses *)
LevelPct := INT_TO_REAL(AX1) * 100.0 / 4095.0;

(* Auto run: Start seals in; Stop, E-Stop and Manual drop it *)
Running := (X3 OR Running) AND X4 AND X5 AND X6;

(* Test load: product arrives half a second in every second (SB6).        *)
(* It stands in for an upstream machine. A real pump program has no such line. *)
Y1 := Running AND SB6 AND NOT X10;

(* The bug would be one line:  Y2 := Running AND LevelPct >= Setpoint;    *)
(* The fix: two switching points with a dead band between them.           *)
OnLevel  := Setpoint + DeadBand / 2.0;     (* 70.0 % *)
OffLevel := Setpoint - DeadBand / 2.0;     (* 30.0 % *)

IF Running AND LevelPct >= OnLevel THEN
    PumpCalled := TRUE;
END_IF;
IF LevelPct <= OffLevel OR NOT Running THEN
    PumpCalled := FALSE;
END_IF;
(* Between OffLevel and OnLevel neither IF is true, so PumpCalled keeps its last value. *)

Y2 := PumpCalled;

(* Count pump starts; each press of Start clears the count *)
PumpEdge(CLK := Y2);
StartEdge(CLK := X3);
IF StartEdge.Q THEN
    Starts := 0;
END_IF;
IF PumpEdge.Q THEN
    Starts := Starts + 1;
END_IF;
D[20] := Starts;

(* High level alarm *)
Y3 := LevelPct >= 90.0 OR X10;
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-pump-dead-band-hysteresis/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

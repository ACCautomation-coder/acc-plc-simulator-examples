# Analog Scaling with SCL: 0-4095 to Engineering Units

SCL turns the raw 0-4095 level signal into percent and engineering units.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-analog-scaling-scl/
- ▶️ **Video:** https://youtu.be/WD8T9xsDfE4
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-tank-scl.json`](acc-example-tank-scl.json): Ladder logic
- [`acc-example-tank-scl.st`](acc-example-tank-scl.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Tank Fill scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Analog Tank Level with SCL

> Tank Fill scene, linked as the only scene at offset 0. Simulator v1.133+: the tank's 4-20 mA level transmitter is wired to AX1 through a simulated 4-20 mA analog input card (4 mA = 0 counts, 20 mA = 4095). SCL scales AX1 to percent (D1, REAL) and litres for a 2000 L tank (D3, INT). Auto cycle on analog setpoints: fill until 75.0 %, then drain back to 25.0 % (drain latch = dead band), repeat. Mixer only above 30.0 % (blades covered). High-level alarm at 90.0 % or the overflow float. Start needs Stop X4 and E-Stop X5 released and the selector X6 in AUTO.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: LEVEL % — SCL scales AX1 counts 0–4095 to 0.0–100.0 % in D1 (REAL)
    IF   SB1
    THEN SCL D1 := scale AX1 from 0..4095 to 0..100  [REAL]

Rung 2: LEVEL LITRES — same counts scaled to a 2000 L tank in D3 (INT, rounded)
    IF   SB1
    THEN SCL D3 := scale AX1 from 0..4095 to 0..2000  [INT]

Rung 3: AUTO RUN — (Start X3 OR seal-in C1) · Stop X4 N.C. · E-Stop X5 N.C. · Auto X6
    IF   (X3 OR C1) AND X4 AND X5 AND X6
    THEN OTE C1

Rung 4: C2 FILLING — running, not draining, level below 75.0 %
    IF   C1 AND NOT C3 AND D1 < 75 [REAL]
    THEN OTE C2

Rung 5: START DRAIN — running and level at or above 75.0 % (latch C3)
    IF   C1 AND D1 >= 75 [REAL]
    THEN OTL C3  (latch ON)

Rung 6: END DRAIN — level at or below 25.0 % OR not running (unlatch C3)
    IF   (D1 <= 25 [REAL] OR NOT C1)
    THEN OTU C3  (unlatch)

Rung 7: Y1 INLET VALVE — filling, blocked by the overflow float X10
    IF   C2 AND NOT X10
    THEN OTE Y1

Rung 8: Y2 DRAIN PUMP — draining
    IF   C3
    THEN OTE Y2

Rung 9: Y4 MIXER — running and level above 30.0 % (blades covered)
    IF   C1 AND D1 > 30 [REAL]
    THEN OTE Y4

Rung 10: Y3 HIGH LEVEL ALARM — level at or above 90.0 % OR overflow float X10
    IF   (D1 >= 90 [REAL] OR X10)
    THEN OTE Y3
```


**Address comments**

| Address | Description |
|---|---|
| `SB1` | Always ON |
| `AX1` | Level counts |
| `D1` | Level % |
| `D3` | Level litres |
| `X3` | Start PB |
| `X4` | Stop N.C. |
| `X5` | E-Stop N.C. |
| `X6` | Auto Mode |
| `X10` | Overflow Float |
| `C1` | Auto Running |
| `C2` | Filling |
| `C3` | Draining |
| `Y1` | Inlet Valve |
| `Y2` | Drain Pump |
| `Y3` | High Alarm |
| `Y4` | Mixer |

## Structured Text: `acc-example-tank-scl.st`

```iecst
(* TANK FILL ANALOG SCALING WITH SCL - Structured Text *)
(* Tank Fill scene, simulator v1.133+. AX1 = tank level in counts 0-4095 *)
(* (Analog Map: IR 30001 raw 0-1000 -> 0-4095 counts).                    *)
(* X3 Start PB  X4 Stop PB (N.C.)  X5 E-Stop (N.C.)  X6 Auto/Manual       *)
(* X10 Overflow float  Y1 Inlet valve  Y2 Drain pump  Y3 High alarm  Y4 Mixer *)

VAR
    LevelPct    : REAL;   (* 0.0 - 100.0 % *)
    LevelLitres : INT;    (* 0 - 2000 L    *)
    Running     : BOOL;
    Filling     : BOOL;
    Draining    : BOOL;
END_VAR

(* Same formula the SCL instruction uses:                                 *)
(* Out = OutMin + (In - InMin) * (OutMax - OutMin) / (InMax - InMin)       *)
LevelPct    := 0.0 + (INT_TO_REAL(AX1) - 0.0) * (100.0 - 0.0) / (4095.0 - 0.0);
LevelLitres := REAL_TO_INT(INT_TO_REAL(AX1) * 2000.0 / 4095.0);

(* Auto run: Start seals in; Stop, E-Stop and Manual drop it *)
Running := (X3 OR Running) AND X4 AND X5 AND X6;

(* Drain is latched between 75 % and 25 % - the dead band *)
IF Running AND LevelPct >= 75.0 THEN
    Draining := TRUE;
END_IF;
IF LevelPct <= 25.0 OR NOT Running THEN
    Draining := FALSE;
END_IF;
Filling := Running AND NOT Draining AND LevelPct < 75.0;

(* Outputs *)
Y1 := Filling AND NOT X10;                 (* inlet, blocked by overflow float *)
Y2 := Draining;                            (* drain pump *)
Y4 := Running AND LevelPct > 30.0;         (* mixer only when the blades are covered *)
Y3 := LevelPct >= 90.0 OR X10;             (* high level alarm *)
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-analog-scaling-scl/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

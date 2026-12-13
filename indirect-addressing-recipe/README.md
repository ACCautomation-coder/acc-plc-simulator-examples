# Indirect Addressing: Recipe Select with Pointers

Three recipes in a table. A pointer picks the active setpoint, so one rung serves any number of recipes.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-indirect-addressing-recipe-pointers/
- ▶️ **Video:** https://youtu.be/sdn_hbPxxes
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-recipe-select.json`](acc-example-recipe-select.json): Ladder logic
- [`acc-example-recipe-select.st`](acc-example-recipe-select.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Tank Fill scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Tank Recipe Select with Pointers

> Tank Fill scene, linked as the only scene at offset 0. Simulator v1.133+: the tank's 4-20 mA level transmitter is wired to AX1 (0-4095 counts). SCL scales AX1 to whole percent in D20 (INT). Three recipes, each a fill setpoint and a drain-to setpoint. Fill table D100-D102 (50/65/80 %) is loaded on the first scan; drain table D110-D112 (40/30/25 %) starts from dregs. D1 = recipe number 0-2. Pick the recipe with the selector X6 in MANUAL: Inlet PB X7 = recipe A, Drain PB X8 = recipe B, Mixer PB X9 = recipe C. Pointers D2 = 100 + D1 and D3 = 110 + D1; MOV D[D2] and MOV D[D3] fetch the working setpoints D10 (fill to) and D11 (drain to). Switch X6 to AUTO and press Start X3: fill to D10, drain to D11, repeat. Mixer above 30 %. C4 (LIM 0-2 on D1) lets the fetch run only for a valid recipe: try D1 = 3 or 5000 in the D tab (PLC in STOP) and the cycle stops with the alarm Y3 on; pick a recipe in MANUAL to clear it. A pointer outside D1-D4000 would also set SB11/SB12 (stops the cycle, Y3 on); Stop X4 clears the fault flags and SW17.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: LOAD FILL TABLE — first scan only: recipe A, B, C fill setpoints (%) into D100-D102
    IF   SB3
    THEN MOV 50 -> D100 [INT] ; MOV 65 -> D101 [INT] ; MOV 80 -> D102 [INT]

Rung 2: SELECT RECIPE A — MANUAL (X6 off), one press of X7 sets recipe number 0
    IF   NOT X6 AND RISING(X7)
    THEN MOV 0 -> D1 [INT]

Rung 3: SELECT RECIPE B — MANUAL (X6 off), one press of X8 sets recipe number 1
    IF   NOT X6 AND RISING(X8)
    THEN MOV 1 -> D1 [INT]

Rung 4: SELECT RECIPE C — MANUAL (X6 off), one press of X9 sets recipe number 2
    IF   NOT X6 AND RISING(X9)
    THEN MOV 2 -> D1 [INT]

Rung 5: C4 RECIPE OK — LIM: the recipe number is 0, 1 or 2, so the pointers can only land inside the tables
    IF   0 <= D1 <= 2
    THEN OTE C4

Rung 6: FETCH RECIPE — only with a valid recipe: pointers D2 = 100 + recipe and D3 = 110 + recipe, then MOV through them into the working setpoints
    IF   C4
    THEN ADD D2 := 100 + D1  [INT] ; ADD D3 := 110 + D1  [INT] ; MOV D[D2] [INT] -> D10 [INT] ; MOV D[D3] [INT] -> D11 [INT]

Rung 7: LEVEL % — SCL scales AX1 counts 0-4095 to 0-100 % in D20 (INT, rounded)
    IF   SB1
    THEN SCL D20 := scale AX1 from 0..4095 to 0..100  [INT]

Rung 8: AUTO RUN — (Start X3 OR seal-in C1) · Stop X4 N.C. · E-Stop X5 N.C. · Auto X6 · recipe OK C4 · no math fault
    IF   (X3 OR C1) AND X4 AND X5 AND X6 AND C4 AND NOT SB12
    THEN OTE C1

Rung 9: C2 FILLING — running, not draining, level below the recipe's fill setpoint D10
    IF   C1 AND NOT C3 AND D20 < D10
    THEN OTE C2

Rung 10: START DRAIN — running and level at or above the fill setpoint D10 (latch C3)
    IF   C1 AND D20 >= D10
    THEN OTL C3  (latch ON)

Rung 11: END DRAIN — level at or below the recipe's drain-to setpoint D11 OR not running (unlatch C3)
    IF   (D20 <= D11 OR NOT C1)
    THEN OTU C3  (unlatch)

Rung 12: Y1 INLET VALVE — filling, blocked by the overflow float X10
    IF   C2 AND NOT X10
    THEN OTE Y1

Rung 13: Y2 DRAIN PUMP — draining
    IF   C3
    THEN OTE Y2

Rung 14: Y4 MIXER — running and level above 30 % (blades covered)
    IF   C1 AND D20 > 30
    THEN OTE Y4

Rung 15: Y3 ALARM — overflow float X10 OR bad recipe number (C4 off) OR math fault SB12 (a pointer outside D1-D4000 sets SB11)
    IF   (X10 OR NOT C4 OR SB12)
    THEN OTE Y3

Rung 16: FAULT RESET — while Stop X4 is pressed, clear the sticky flags and the error code
    IF   NOT X4
    THEN OTU SB9  (unlatch) ; OTU SB10  (unlatch) ; OTU SB11  (unlatch) ; MOV 0 -> SW17
```


**Address comments**

| Address | Description |
|---|---|
| `SB1` | Always ON |
| `SB3` | First Scan |
| `SB12` | Math Error |
| `AX1` | Level counts |
| `X3` | Start PB |
| `X4` | Stop N.C. |
| `X5` | E-Stop N.C. |
| `X6` | Auto Mode |
| `X7` | Recipe A (Inlet PB) |
| `X8` | Recipe B (Drain PB) |
| `X9` | Recipe C (Mixer PB) |
| `X10` | Overflow Float |
| `C1` | Auto Running |
| `C2` | Filling |
| `C3` | Draining |
| `Y1` | Inlet Valve |
| `Y2` | Drain Pump |
| `Y3` | Alarm |
| `Y4` | Mixer |
| `D1` | Recipe Number 0-2 |
| `D2` | Fill Pointer |
| `D3` | Drain Pointer |
| `D10` | Working Fill % |
| `D11` | Working Drain % |
| `D20` | Level % |
| `D100` | Fill % Recipe A |
| `D101` | Fill % Recipe B |
| `D102` | Fill % Recipe C |
| `D110` | Drain % Recipe A |
| `D111` | Drain % Recipe B |
| `D112` | Drain % Recipe C |
| `C4` | Recipe OK |


Starting values saved with the program: `D110` = 40, `D111` = 30, `D112` = 25.

## Structured Text: `acc-example-recipe-select.st`

```iecst
(* TANK RECIPE SELECT WITH POINTERS - Structured Text                        *)
(* Tank Fill scene, simulator v1.133+, linked as the only scene at offset 0. *)
(* AX1 = tank level in counts 0-4095 (4-20 mA transmitter on a 4-20 mA card) *)
(* X3 Start PB  X4 Stop PB (N.C.)  X5 E-Stop (N.C.)  X6 Auto/Manual (ON=Auto) *)
(* MANUAL: X7 = recipe A, X8 = recipe B, X9 = recipe C                       *)
(* X10 Overflow float  Y1 Inlet valve  Y2 Drain pump  Y3 Alarm  Y4 Mixer     *)
(* Same registers as the ladder example: D1 recipe number 0-2,              *)
(* D2/D3 pointers, D10/D11 working setpoints, D20 level %,                   *)
(* D100-D102 fill % table, D110-D112 drain-to % table.                       *)

VAR
    RecipeOK : BOOL;   (* recipe number is inside the tables *)
    Running  : BOOL;
    Filling  : BOOL;
    Draining : BOOL;
END_VAR

(* Load both recipe tables on the first scan *)
IF SB3 THEN
    D[100] := 50;  D[101] := 65;  D[102] := 80;   (* fill to, %   *)
    D[110] := 40;  D[111] := 30;  D[112] := 25;   (* drain to, %  *)
END_IF;

(* Recipe select - only in MANUAL, so a recipe never changes mid-cycle *)
IF NOT X6 THEN
    IF X7 THEN D[1] := 0; END_IF;
    IF X8 THEN D[1] := 1; END_IF;
    IF X9 THEN D[1] := 2; END_IF;
END_IF;

(* Fetch through pointers. In ST an index outside D[1]-D[4000] stops the   *)
(* PLC, so check the recipe number before using it as an index.            *)
RecipeOK := (D[1] >= 0) AND (D[1] <= 2);
IF RecipeOK THEN
    D[2]  := 100 + D[1];       (* fill pointer  *)
    D[3]  := 110 + D[1];       (* drain pointer *)
    D[10] := D[D[2]];          (* ladder: MOV D[D2] -> D10 *)
    D[11] := D[D[3]];          (* ladder: MOV D[D3] -> D11 *)
END_IF;

(* Level in whole percent - the SCL formula written out *)
D[20] := REAL_TO_INT(INT_TO_REAL(AX1) * 100.0 / 4095.0);

(* Auto run: Start seals in; Stop, E-Stop, Manual or a bad recipe drop it *)
Running := (X3 OR Running) AND X4 AND X5 AND X6 AND RecipeOK;

(* Fill to D10, drain to D11 - the recipe's dead band *)
IF Running AND D[20] >= D[10] THEN
    Draining := TRUE;
END_IF;
IF D[20] <= D[11] OR NOT Running THEN
    Draining := FALSE;
END_IF;
Filling := Running AND NOT Draining AND D[20] < D[10];

(* Outputs *)
Y1 := Filling AND NOT X10;           (* inlet, blocked by overflow float *)
Y2 := Draining;                      (* drain pump *)
Y4 := Running AND D[20] > 30;        (* mixer only when the blades are covered *)
Y3 := X10 OR NOT RecipeOK;           (* overflow or bad recipe number *)
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-indirect-addressing-recipe-pointers/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

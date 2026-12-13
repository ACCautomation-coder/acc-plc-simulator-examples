# PLC Counters: CTU, CTD and CTUD

Count-up, count-down and up/down counters on a conveyor, with reset logic.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-counters-ctu-ctd-ctud/
- ▶️ **Video:** https://youtu.be/OYDyXmTduXU
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-conveyor-counters.json`](acc-example-conveyor-counters.json): Ladder logic
- [`acc-example-conveyor-counters.st`](acc-example-conveyor-counters.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Conveyor scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Conveyor Counters: CTU, CTD and CTUD Parts Buffer

> Conveyor scene example. The belt shuttles the box between the load end (X3, left) and the drop-off end (X4, right); every arrival at X4 delivers one part to a buffer. X5 = Part Removed and X6 = Reset Counts are clicked in the simulator I/O panel (the scene does not use them). CT1 CTU counts parts delivered (batch of 10). CT2 builds the buffer count the two-instruction way: CTU on X4 plus CTD on X5, same address. CT3 builds the same count with one CTUD (CD = X5). The conveyor holds at the load end when the batch is done (CT1) or the buffer is full (CT3, 3 parts). Counters keep their counts through STOP and RUN; only RES (X6) clears them.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: CONVEYOR RUN SEAL-IN — Start latches C1. Stop (X2) is N.C., so it is ON until pressed
    IF   (X1 OR C1) AND X2
    THEN OTE C1

Rung 2: REVERSE AT DROP-OFF — box reaches the right sensor (X4): latch reverse
    IF   C1 AND X4
    THEN OTL C2  (latch ON)

Rung 3: FORWARD AT LOAD — box back at the left sensor (X3): unlatch reverse
    IF   C1 AND X3
    THEN OTU C2  (unlatch)

Rung 4: CTU PARTS DELIVERED — +1 on every arrival at the drop-off (rising edge of X4). DN at 10 = batch done
    IF   X4
    THEN CTU CT1  preset 10

Rung 5: BUFFER, TWO INSTRUCTIONS (1 of 2) — CTU adds a part on every arrival at the drop-off
    IF   X4
    THEN CTU CT2  preset 3

Rung 6: BUFFER, TWO INSTRUCTIONS (2 of 2) — CTD on the SAME address takes one off when a part is removed (X5)
    IF   X5
    THEN CTD CT2  preset 3

Rung 7: BUFFER, ONE INSTRUCTION — CTUD counts up on X4 and down on X5. DN = 3 or more = buffer full
    IF   X4
    THEN CTUD CT3  preset 3  (count up on rung, down on X5)

Rung 8: HOLD AT LOAD — box at the load end AND (batch done OR buffer full): do not send another part
    IF   X3 AND (CT1 OR CT3)
    THEN OTE C3

Rung 9: MOTOR RUN — runs while sealed in and not holding at the load end
    IF   C1 AND NOT C3
    THEN OTE Y1

Rung 10: DIRECTION — Y2 ON = reverse (towards the load end)
    IF   C2
    THEN OTE Y2

Rung 11: RESET COUNTS (1 of 3) — counters keep their count through STOP and RUN. Only RES clears them
    IF   X6
    THEN RES CT1

Rung 12: RESET COUNTS (2 of 3)
    IF   X6
    THEN RES CT2

Rung 13: RESET COUNTS (3 of 3)
    IF   X6
    THEN RES CT3
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB (N.C.) |
| `X3` | Left Sensor (Load) |
| `X4` | Right Sensor (Drop-off) |
| `X5` | Part Removed |
| `X6` | Reset Counts |
| `C1` | Conveyor Run |
| `C2` | Reverse Latch |
| `C3` | Hold at Load |
| `CT1` | Parts Delivered |
| `CT1/ACC` | Parts Delivered |
| `CT2` | Buffer (CTU+CTD) |
| `CT2/ACC` | Buffer (CTU+CTD) |
| `CT3` | Buffer (CTUD) |
| `CT3/ACC` | Buffer (CTUD) |
| `Y1` | Motor Run |
| `Y2` | Direction (ON = Rev) |

## Structured Text: `acc-example-conveyor-counters.st`

```iecst
(* Conveyor Counters: CTU, CTD and CTUD Parts Buffer — Conveyor scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   X3 = Left sensor (load end)   X4 = Right sensor (drop-off end)
   X5 = Part Removed   X6 = Reset Counts  (click these two in the I/O panel)
   Y1 = Motor run   Y2 = Direction (TRUE = reverse, towards the load end)
   Every arrival at the drop-off delivers one part to a buffer. The conveyor
   holds at the load end when the batch of 10 is done or the buffer is full (3). *)
VAR
  ConveyorRun : BOOL;    // sealed-in run request
  Reverse     : BOOL;    // direction latch
  HoldAtLoad  : BOOL;    // do not send another part
  Delivered   : CTU;     // parts delivered, batch of 10
  Remaining   : CTD;     // parts left in the batch, counts down from 10
  Buffer      : CTUD;    // parts waiting in the buffer
END_VAR

(* Seal-in — X2 is N.C., so it is TRUE until Stop is pressed *)
ConveyorRun := (X1 OR ConveyorRun) AND X2;

(* Direction — reverse at the drop-off, forward again at the load end *)
IF ConveyorRun AND X4 THEN
  Reverse := TRUE;
END_IF;
IF ConveyorRun AND X3 THEN
  Reverse := FALSE;
END_IF;

(* CTU — counts every rising edge of X4. Q turns on at PV *)
Delivered(CU := X4, R := X6, PV := 10);

(* CTD — the IEC CTD has a load input: LD copies PV into CV, then each
   rising edge of CD counts down. Q turns on when CV reaches 0.
   Press Reset Counts (X6) once to load it. *)
Remaining(CD := X4, LD := X6, PV := 10);

(* CTUD — up on X4, down on X5, never below 0. QU = full, QD = empty *)
Buffer(CU := X4, CD := X5, R := X6, PV := 3);

(* Hold at the load end when the batch is done or the buffer is full *)
HoldAtLoad := X3 AND (Delivered.Q OR Buffer.QU);

Y1 := ConveyorRun AND NOT HoldAtLoad;
Y2 := Reverse;
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-counters-ctu-ctd-ctud/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

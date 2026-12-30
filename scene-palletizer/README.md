# Palletizer Pick and Place Scene Program

A step-by-step pick-and-place sequence that stacks boxes, counts them and ejects the full pallet.

- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-palletizer-program.json`](acc-palletizer-program.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Palletizer scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Palletizer — Pick & Place Sequence

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: BUSY — C11 ON whenever any step bit (C1–C9) is active
    IF   (C1 OR C2 OR C3 OR C4 OR C5 OR C6 OR C7 OR C8 OR C9)
    THEN OTE C11

Rung 2: START CYCLE — skid present (X10), pallet not full (!CT1/DN), no step active (!C11)
    IF   X10 AND NOT CT1/DN AND NOT C11
    THEN OTL C1  (latch ON)

Rung 3: C1→C2 — box arrived at pick position (X1 ON)
    IF   C1 AND X1
    THEN OTU C1  (unlatch) ; OTL C2  (latch ON)

Rung 4: C2→C3 — arm at pick X (X5 ON), lower gripper
    IF   C2 AND X5
    THEN OTU C2  (unlatch) ; OTL C3  (latch ON)

Rung 5: C3→C4 — contact pressure at pick (X9 ON): latch grip, hold arm down until grip is confirmed
    IF   C3 AND X9
    THEN OTL C10  (latch ON) ; OTU C3  (unlatch) ; OTL C4  (latch ON)

Rung 6: C4→C5 — grip confirmed (X4 ON): Y2 drops, arm rises, move to place column
    IF   C4 AND X4
    THEN OTU C4  (unlatch) ; OTL C5  (latch ON)

Rung 7: C5→C6 — arm fully up (X3) AND at correct place column (X6 or X7): lower to stack
    IF   C5 AND X3 AND (X6 OR X7)
    THEN OTU C5  (unlatch) ; OTL C6  (latch ON)

Rung 8: C6→C7 — contact at place (X9): count box, release grip, begin rise
    IF   C6 AND X9
    THEN CTU CT1  preset 6 ; OTU C10  (unlatch) ; OTU C6  (unlatch) ; OTL C7  (latch ON)

Rung 9: C7→C8 — arm fully up after release (X3 ON): return to home X
    IF   C7 AND X3
    THEN OTU C7  (unlatch) ; OTL C8  (latch ON)

Rung 10: C8→C1 — arm at home X (X2), pallet not full: feed next box
    IF   C8 AND X2 AND NOT CT1/DN
    THEN OTU C8  (unlatch) ; OTL C1  (latch ON)

Rung 11: C8→C9 — arm at home X (X2), pallet FULL (CT1/DN): start eject
    IF   C8 AND X2 AND CT1/DN
    THEN OTU C8  (unlatch) ; OTL C9  (latch ON)

Rung 12: EJECT TIMER — T1 runs for 4 s while eject step (C9) is active
    IF   C9
    THEN TON T1  preset 4 s

Rung 13: EJECT COMPLETE — T1 done: clear eject step, reset counter; new cycle starts when X10 returns
    IF   C9 AND T1/DN
    THEN OTU C9  (unlatch) ; RES CT1

Rung 14: Y1 — ARM MOVE X: extend during all steps from pick through rise-after-place (C2–C7)
    IF   (C2 OR C3 OR C4 OR C5 OR C6 OR C7)
    THEN OTE Y1

Rung 15: Y2 — ARM MOVE Y (Lower): ON during Lower-to-Pick (C3), Grip (C4, until X4 confirms) and Lower-to-Place (C6)
    IF   (C3 OR C4 OR C6)
    THEN OTE Y2

Rung 16: Y3 — GRIP (Vacuum): driven by latch bit C10 — set at pick contact, cleared at place contact
    IF   C10
    THEN OTE Y3

Rung 17: Y4 — FEED CONVEYOR: ON during Feed step (C1) only
    IF   C1
    THEN OTE Y4

Rung 18: Y5 — PALLET EJECT: ON during Eject step (C9); scene animates pallet out and empty pallet in
    IF   C9
    THEN OTE Y5
```


**Address comments**

| Address | Description |
|---|---|
| `C1` | Feed Step |
| `C2` | Extend to Pick |
| `C3` | Lower to Pick |
| `C4` | Grip — Wait for Confirm |
| `C5` | Move to Place |
| `C6` | Lower to Place |
| `C7` | Rise after Place |
| `C8` | Return Home |
| `C9` | Pallet Eject Step |
| `C11` | Busy Flag |
| `X10` | Skid Present |
| `CT1/DN` | Pallet Full |
| `X1` | Box Present |
| `X5` | At Pick X |
| `X9` | Contact Pressure |
| `C10` | Grip Latch |
| `X4` | Grip Confirm |
| `X3` | Arm Home Y (Up) |
| `X6` | At Place X1 (Col 1) |
| `X7` | At Place X2 (Col 2) |
| `CT1` | Box Counter |
| `X2` | Arm Home X |
| `T1` | Eject Hold 4 s |
| `T1/DN` | Eject Timer Done |
| `Y1` | Arm Move X |
| `Y2` | Arm Move Y — Lower |
| `Y3` | Grip Close — Vacuum |
| `Y4` | Feed Conveyor Enable |
| `Y5` | Pallet Eject Conveyor |


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

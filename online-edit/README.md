# Online Edit on a Running PLC

The traffic drum program after three edits made while the PLC was running: a longer green, a pedestrian call and a reset fix.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-online-edit-running-plc/
- ▶️ **Video:** https://youtu.be/UE3B8dvj8os
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-traffic-online-edit.json`](acc-example-traffic-online-edit.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Traffic Light Intersection scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Traffic Light Drum - After Online Edits

> v1.127+ example for the Traffic Light Intersection scene, tutorial 'How to Do an Online Edit on a Running PLC'. This is acc-example-traffic-drum.json after three online edits made in RUN: (1) drum step 1 (NS green) 5000 -> 8000 ms; (2) X2 (scene Ped PB E/W) latches the call C2, step 1 needs 8 s AND C2, EQU D1 = 4 (EW green) unlatches C2; (3) X4 reset also unlatches C2. X3 = Run enable (X tab, maintained). X4 = Reset (X tab). D1 = drum step, D2 = completed cycles, C1 = drum done bit. Use it to check your own result.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: TRAFFIC SEQUENCE — while X3 is ON the drum steps through six patterns on Y1-Y6; step 1 (NS green) needs 8 s AND the call C2; X4 resets to step 1; C1 pulses once per cycle
    IF   X3
    THEN DRUM step register D1  outputs Y1 x6  reset X4  done C1  (6 steps, table below)

Rung 2: EW CALL (online edit 2) — a pedestrian at the E/W button (X2) wants to cross the N/S road; latch the call
    IF   X2
    THEN OTL C2  (latch ON)

Rung 3: CALL SERVED (online edit 2) — once the drum is at step 4 (EW green) clear the call
    IF   D1 = 4
    THEN OTU C2  (unlatch)

Rung 4: CYCLE COUNT — once per completed cycle (P on the done bit C1) add 1 to D2
    IF   RISING(C1)
    THEN INC D2  [INT]

Rung 5: RESET (online edit 3) — X4 clears the cycle count and any waiting call
    IF   X4
    THEN MOV 0 -> D2 [INT] ; OTU C2  (unlatch)
```

**Drum steps (rung 1, step register D1)**

| Step | Y1 | Y2 | Y3 | Y4 | Y5 | Y6 | Time | Event |
|---|---|---|---|---|---|---|---|---|
| 1 | ON |  |  |  |  | ON | 8 s | C2 |
| 2 |  | ON |  |  |  | ON | 2 s | - |
| 3 |  |  | ON |  |  | ON | 1 s | - |
| 4 |  |  | ON | ON |  |  | 5 s | - |
| 5 |  |  | ON |  | ON |  | 2 s | - |
| 6 |  |  | ON |  |  | ON | 1 s | - |


**Address comments**

| Address | Description |
|---|---|
| `X2` | Ped PB E/W |
| `X3` | Run Enable Switch |
| `X4` | Reset PB |
| `Y1` | NS Green |
| `Y2` | NS Yellow |
| `Y3` | NS Red |
| `Y4` | EW Green |
| `Y5` | EW Yellow |
| `Y6` | EW Red |
| `C1` | Drum Cycle Done |
| `C2` | EW Call |
| `D1` | Drum Step |
| `D2` | Cycle Count |

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-online-edit-running-plc/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

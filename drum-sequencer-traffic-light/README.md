# PLC Drum Sequencer: Traffic Light

One DRUM instruction runs all six lights of an intersection. The second program adds a pedestrian call.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-drum-sequencer-traffic-light/
- ▶️ **Video:** https://youtu.be/LTq9LSfb6W4
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-traffic-drum.json`](acc-example-traffic-drum.json): Ladder logic
- [`acc-example-traffic-drum.st`](acc-example-traffic-drum.st): Structured Text (IEC 61131-3)
- [`acc-example-traffic-drum-ped.json`](acc-example-traffic-drum-ped.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Traffic Light Intersection scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Traffic Light Drum Sequencer

> v1.126 example for the Traffic Light Intersection scene (Y1-Y6 as that scene uses them). X3 = Run enable switch (maintained, ON = run). X4 = Reset PB (N.O.). One DRUM drives all six lights: D1 = step register (1-6), Y1 NS green, Y2 NS yellow, Y3 NS red, Y4 EW green, Y5 EW yellow, Y6 EW red. Steps: 1 NS green 5 s, 2 NS yellow 2 s, 3 all red 1 s, 4 EW green 5 s, 5 EW yellow 2 s, 6 all red 1 s (16 s cycle). With X3 OFF the drum pauses and the lights hold. X4 returns the drum to step 1 and clears the cycle count. C1 = done bit, ON for one scan each time step 6 ends; D2 = completed cycles (INT).

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: TRAFFIC SEQUENCE — while X3 is ON the drum steps through six timed patterns on Y1-Y6; X4 resets it to step 1; C1 pulses once per cycle
    IF   X3
    THEN DRUM step register D1  outputs Y1 x6  reset X4  done C1  (6 steps, table below)

Rung 2: CYCLE COUNT — once per completed cycle (P on the done bit C1) add 1 to D2
    IF   RISING(C1)
    THEN INC D2  [INT]

Rung 3: RESET COUNT — X4 clears the cycle count
    IF   X4
    THEN MOV 0 -> D2 [INT]
```

**Drum steps (rung 1, step register D1)**

| Step | Y1 | Y2 | Y3 | Y4 | Y5 | Y6 | Time | Event |
|---|---|---|---|---|---|---|---|---|
| 1 | ON |  |  |  |  | ON | 5 s | - |
| 2 |  | ON |  |  |  | ON | 2 s | - |
| 3 |  |  | ON |  |  | ON | 1 s | - |
| 4 |  |  | ON | ON |  |  | 5 s | - |
| 5 |  |  | ON |  | ON |  | 2 s | - |
| 6 |  |  | ON |  |  | ON | 1 s | - |


**Address comments**

| Address | Description |
|---|---|
| `X3` | Run Enable Switch |
| `X4` | Reset PB |
| `Y1` | NS Green |
| `Y2` | NS Yellow |
| `Y3` | NS Red |
| `Y4` | EW Green |
| `Y5` | EW Yellow |
| `Y6` | EW Red |
| `C1` | Drum Cycle Done |
| `D1` | Drum Step |
| `D2` | Cycle Count |

## Structured Text: `acc-example-traffic-drum.st`

```iecst
(* ============================================================
   ACC PLC Simulator - Traffic Light Drum Sequencer in Structured Text
   Scene: Traffic Light Intersection (acc-traffic-scene.html)
   Blog:  https://accautomation.ca/plc-drum-sequencer-traffic-light/

   Structured Text has no DRUM instruction. This is the same six-step
   sequence as acc-example-traffic-drum.json, written the usual way:
   a step number, a CASE for the step time, and one TON.

   X3  Run enable switch (X tab, maintained, ON = run)
   X4  Reset pushbutton  (X tab)
   Y1  NS green   Y2  NS yellow   Y3  NS red
   Y4  EW green   Y5  EW yellow   Y6  EW red
   D1  Step (1-6), the same register the ladder drum uses
   D2  Completed cycles

   Step  Lights                Time
   1     NS green,  EW red     5 s
   2     NS yellow, EW red     2 s
   3     all red               1 s
   4     EW green,  NS red     5 s
   5     EW yellow, NS red     2 s
   6     all red               1 s     (16 s per cycle)

   One difference from the drum: a TON cannot pause. With X3 OFF the
   step and the lights hold, but the step time starts again from zero
   when X3 comes back ON. The ladder DRUM keeps its time in step.
   ============================================================ *)

VAR
  StepTimer : TON;      // times the current step
  StepTime  : TIME;     // preset for the current step
  Advance   : BOOL;     // step time reached on the last call
END_VAR

// Reset: back to step 1 and clear the cycle count
IF X4 THEN
  D[1] := 1;
  D[2] := 0;
END_IF;

// A step number outside 1-6 (0 in a new program) means step 1
IF (D[1] < 1) OR (D[1] > 6) THEN
  D[1] := 1;
END_IF;

// Step time - one case per step, like the drum's step table
CASE D[1] OF
  1, 4: StepTime := T#5s;   // greens
  2, 5: StepTime := T#2s;   // yellows
ELSE
  StepTime := T#1s;         // all red clearance (steps 3 and 6)
END_CASE;

// The timer runs while Run is ON and Reset is OFF.
// NOT Advance drops IN for one scan after each step, which restarts it.
StepTimer(IN := X3 AND NOT X4 AND NOT Advance, PT := StepTime);
Advance := StepTimer.Q;

IF Advance THEN
  D[1] := D[1] + 1;          // next step
  IF D[1] > 6 THEN
    D[1] := 1;               // back to the start
    D[2] := D[2] + 1;        // one more completed cycle
  END_IF;
END_IF;

// Lights - written straight from the step number
Y1 := D[1] = 1;                       // NS green
Y2 := D[1] = 2;                       // NS yellow
Y3 := D[1] >= 3;                      // NS red: steps 3 to 6
Y4 := D[1] = 4;                       // EW green
Y5 := D[1] = 5;                       // EW yellow
Y6 := (D[1] <= 3) OR (D[1] = 6);      // EW red: steps 1 to 3 and 6
```

## Ladder logic: Traffic Light Drum Sequencer - Pedestrian Call

> v1.126+ example for the Traffic Light Intersection scene. Builds on acc-example-traffic-drum.json: the N/S road is the main road and rests on green until a pedestrian asks to cross it. X2 (scene Ped PB E/W, cross N/S road) latches the call C2. Step 1 (NS green) has a 5 s minimum time AND the event C2, so the drum waits there until both are true. When the drum reaches step 4 (EW green) the call has been served and C2 is unlatched. A press during EW yellow or all red is remembered for the next cycle. X3 = Run enable (X tab, maintained). X4 = Reset (X tab): step 1, clears the call and the cycle count. D1 = drum step, D2 = completed cycles, C1 = drum done bit. X1 is not used here (see the challenge in the blog post).

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: EW CALL — a pedestrian at the E/W button (X2) wants to cross the N/S road; latch the call
    IF   X2
    THEN OTL C2  (latch ON)

Rung 2: TRAFFIC SEQUENCE — step 1 (NS green) needs 5 s AND the call C2 before it moves on; every other step is timed only
    IF   X3
    THEN DRUM step register D1  outputs Y1 x6  reset X4  done C1  (6 steps, table below)

Rung 3: CALL SERVED — once the drum is at step 4 (EW green) clear the call
    IF   D1 = 4
    THEN OTU C2  (unlatch)

Rung 4: CYCLE COUNT — once per completed cycle (P on the done bit C1) add 1 to D2
    IF   RISING(C1)
    THEN INC D2  [INT]

Rung 5: RESET — X4 clears the cycle count and any waiting call (the drum's own reset input returns it to step 1)
    IF   X4
    THEN MOV 0 -> D2 [INT] ; OTU C2  (unlatch)
```

**Drum steps (rung 2, step register D1)**

| Step | Y1 | Y2 | Y3 | Y4 | Y5 | Y6 | Time | Event |
|---|---|---|---|---|---|---|---|---|
| 1 | ON |  |  |  |  | ON | 5 s | C2 |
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

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-drum-sequencer-traffic-light/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

# Rising Edge One-Shot (P and N Contacts)

Why a count jumps by dozens on one press, and how rising-edge (P) and falling-edge (N) contacts fix it. Includes a push-on/push-off toggle.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/rising-edge-one-shot-ladder-logic-p-n-contacts/
- ▶️ **Video:** https://youtu.be/E5_GltWCxrw
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-one-shot.json`](acc-example-one-shot.json): Ladder logic
- [`acc-example-one-shot.st`](acc-example-one-shot.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
3. Press **RUN** and test it.

## Ladder logic: Rising Edge / One-Shot: P and N Contacts (Control Panel)

> Control Panel scene example for the rising edge / one-shot tutorial. X1 = Start (N.O.), X2 = Stop (N.C., ON when not pressed), X3 = Jog (N.O.), used here as the Count button. X4 = Reset Counts, clicked on the I/O tab (not part of the scene). D1 = presses counted with a plain XIC contact (wrong: INC runs every 100 ms scan, so a 4 s hold adds 40). D2 = presses counted with a P contact (one per press). D3 = releases counted with an N contact. CT1 = the same button on a CTU (counters already count edges). C1 = Start one-shot. Y1 = motor run light, push-on / push-off from the Start button. D4 = Stop presses: X2 is N.C., so a press is an ON to OFF change and is caught with an N contact. Rungs 7 and 8: Reset Counts (X4) fills D1 to D4 with 0 and resets CT1.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: THE BUG — XIC on the Count button (X3) feeds INC. INC adds 1 on EVERY scan the rung is true: hold the button 4 s and D1 jumps by 40
    IF   X3
    THEN INC D1  [INT]

Rung 2: THE FIX — a P (rising edge) contact passes power for ONE scan when X3 goes OFF to ON. One press, one count in D2
    IF   RISING(X3)
    THEN INC D2  [INT]

Rung 3: N (falling edge) — one scan when X3 goes ON to OFF. D3 counts releases, not presses
    IF   FALLING(X3)
    THEN INC D3  [INT]

Rung 4: COUNTERS ALREADY COUNT EDGES — the same button on a CTU needs no P contact. CT1 matches D2
    IF   X3
    THEN CTU CT1  preset 100

Rung 5: START ONE-SHOT — C1 is ON for exactly one scan each time Start (X1) is pressed
    IF   RISING(X1)
    THEN OTE C1

Rung 6: PUSH ON / PUSH OFF — each Start pulse flips Y1 (pulse AND off, or no pulse AND on). Stop (X2, N.C.) always drops it
    IF   ((C1 AND NOT Y1) OR (NOT C1 AND Y1)) AND X2
    THEN OTE Y1

Rung 7: STOP PRESSES — X2 is N.C., so pressing Stop turns X2 OFF. The press is a FALLING edge: use N, not P
    IF   FALLING(X2)
    THEN INC D4  [INT]

Rung 8: RESET COUNTS — X4 (click it on the I/O tab) fills D1 to D4 with 0
    IF   X4
    THEN FLL D1  fill 4 elements with 0  [INT]

Rung 9: RESET COUNTS — X4 also clears CT1. A counter only goes back to zero with a RES
    IF   X4
    THEN RES CT1
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB (N.C.) |
| `X3` | Count PB (Jog) |
| `X4` | Reset Counts |
| `C1` | Start One-Shot |
| `Y1` | Motor Run |
| `D1` | Count: XIC (bug) |
| `D2` | Count: P (fix) |
| `D3` | Count: N (release) |
| `D4` | Stop Presses |
| `CT1` | Count: CTU |

## Structured Text: `acc-example-one-shot.st`

```iecst
(* Rising Edge / One-Shot: P and N contacts — Control Panel scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   X3 = Jog button, used here as the Count button
   X4 = Reset Counts (click it on the I/O tab)   Y1 = Motor run light
   IEC 61131-3 has no P or N contact in ST. The R_TRIG and F_TRIG
   function blocks do the same job: Q is TRUE for one scan on the edge. *)
VAR
  CountRise    : R_TRIG;   // rising edge of the Count button
  CountFall    : F_TRIG;   // falling edge of the Count button
  StartRise    : R_TRIG;   // rising edge of Start
  StopPress    : F_TRIG;   // Stop is N.C., so a press is a FALLING edge
  LevelCount   : INT;      // the bug: adds 1 every scan X3 is held
  PressCount   : INT;      // the fix: one count per press
  ReleaseCount : INT;      // one count per release
  StopCount    : INT;      // Stop presses
  MotorOn      : BOOL;     // push on / push off state
END_VAR

(* THE BUG — a plain IF runs every scan the button is held.
   Hold it for 4 s at a 100 ms scan and LevelCount jumps by 40 *)
IF X3 THEN
  LevelCount := LevelCount + 1;
END_IF;

(* THE FIX — R_TRIG.Q is TRUE for one scan when X3 goes FALSE to TRUE *)
CountRise(CLK := X3);
IF CountRise.Q THEN
  PressCount := PressCount + 1;
END_IF;

(* F_TRIG.Q is TRUE for one scan when X3 goes TRUE to FALSE *)
CountFall(CLK := X3);
IF CountFall.Q THEN
  ReleaseCount := ReleaseCount + 1;
END_IF;

(* PUSH ON / PUSH OFF — each Start press flips the motor.
   Stop (N.C.) always turns it off *)
StartRise(CLK := X1);
IF StartRise.Q THEN
  MotorOn := NOT MotorOn;
END_IF;
IF NOT X2 THEN
  MotorOn := FALSE;
END_IF;
Y1 := MotorOn;

(* STOP PRESSES — pressing an N.C. Stop turns X2 OFF: a falling edge *)
StopPress(CLK := X2);
IF StopPress.Q THEN
  StopCount := StopCount + 1;
END_IF;

(* RESET COUNTS *)
IF X4 THEN
  LevelCount := 0;
  PressCount := 0;
  ReleaseCount := 0;
  StopCount := 0;
END_IF;
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/rising-edge-one-shot-ladder-logic-p-n-contacts/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

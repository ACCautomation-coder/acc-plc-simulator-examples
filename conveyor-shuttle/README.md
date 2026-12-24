# Conveyor Shuttle Control (State Machine)

Start travels the box right, reverses it back to the left sensor, then stops. A simple state machine with stop priority.

- 📖 **Full tutorial:** [Ladder Logic vs Structured Text: Why Your Code Might Fail](https://accautomation.ca/structured-text-vs-ladder-logic/)
- ▶️ **Video:** https://youtu.be/ikFIiUbz25Q
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install
- 🤖 Section 6 and 8.6 of the [AI Program Guide](https://accautomation.ca/simulator/acc-ai-guide.md) walk through this program line by line.

## Files

- [`acc-example-conveyor-shuttle.json`](acc-example-conveyor-shuttle.json): Ladder logic
- [`acc-example-conveyor-shuttle.st`](acc-example-conveyor-shuttle.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Conveyor scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Conveyor Shuttle Control

> Conveyor scene. Press Start to travel right to X4, reverse back to X3, then stop. Stop (N.C.) drops everything. Idle = C1 and C2 both OFF.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: START ONE-SHOT — C3 ON for one scan when X1 goes true (X1 AND NOT C4)
    IF   X1 AND NOT C4
    THEN OTE C3

Rung 2: START MEMORY — C4 follows X1; must be after Rung 0 so the one-shot works
    IF   X1
    THEN OTE C4

Rung 3: START REQUEST — Stop OK, Start pulse, and Idle (not Forward, not Reverse)
    IF   X2 AND C3 AND NOT C1 AND NOT C2
    THEN OTE C5

Rung 4: REVERSE STATE — enter at right limit X4 from Forward or Start request; hold until left limit X3; Stop drops it
    IF   X2 AND ((C1 AND X4) OR (C5 AND X4) OR (C2 AND NOT X3))
    THEN OTE C2

Rung 5: FORWARD STATE — Start request or seal-in; drops at right limit X4, when Reverse is on, or on Stop
    IF   X2 AND (C1 OR C5) AND NOT X4 AND NOT C2
    THEN OTE C1

Rung 6: Y1 CONVEYOR RUN — Forward OR Reverse
    IF   (C1 OR C2)
    THEN OTE Y1

Rung 7: Y2 REVERSE — ON only in Reverse state
    IF   C2
    THEN OTE Y2
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB N.C. |
| `X3` | Left Sensor |
| `X4` | Right Sensor |
| `Y1` | Conveyor Run |
| `Y2` | Reverse |
| `C1` | Forward State |
| `C2` | Reverse State |
| `C3` | Start Pulse |
| `C4` | Start Last Scan |
| `C5` | Start Request |

## Structured Text: `acc-example-conveyor-shuttle.st`

```iecst
(* CONVEYOR SHUTTLE CONTROL - Structured Text *)
(* ACC PLC Simulator - Conveyor Scene *)
(* X1 Start PB (N.O.)  X2 Stop PB (N.C.)  X3 Left sensor  X4 Right sensor *)
(* Y1 Conveyor run     Y2 Reverse                                         *)

VAR
    State      : INT  := 0;      (* 0 = Idle, 1 = Forward, 2 = Reverse *)
    StartLast  : BOOL := FALSE;  (* Start button state, previous scan  *)
    StartPulse : BOOL := FALSE;  (* One-shot on the Start press        *)
END_VAR

(* One-shot the Start button *)
StartPulse := X1 AND NOT StartLast;
StartLast  := X1;

(* Stop has priority over everything *)
IF NOT X2 THEN
    State := 0;
ELSIF StartPulse AND State = 0 THEN
    State := 1;
END_IF;

(* State transitions *)
CASE State OF
    1:  (* Forward - travelling right *)
        IF X4 THEN
            State := 2;
        END_IF;
    2:  (* Reverse - travelling left *)
        IF X3 THEN
            State := 0;
        END_IF;
    ELSE
        State := 0;
END_CASE;

(* Outputs driven from state *)
Y1 := (State = 1) OR (State = 2);
Y2 := (State = 2);
```


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

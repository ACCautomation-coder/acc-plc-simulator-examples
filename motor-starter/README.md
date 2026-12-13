# Motor Starter: Seal-In, N.C. Stop and Warning Horn

A start/stop seal-in with a normally closed stop, an overload contact and a 2-second warning horn before the motor starts.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/motor-starter-ladder-logic-seal-in-warning-horn/
- ▶️ **Video:** https://youtu.be/ND6TyWtoe64
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-motor-starter.json`](acc-example-motor-starter.json): Ladder logic
- [`acc-example-motor-starter.st`](acc-example-motor-starter.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Motor Starter scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Motor Starter: Seal-In, N.C. Stop and Warning Horn

> Motor Starter scene example. X1 = Start (N.O.). X2 = Stop (N.C., ON when not pressed). X3 = motor overload auxiliary contact (N.C., ON while healthy, maintained). C1 = start request (seal-in). T1 TON = 2 s warning period. Y3 = warning horn during the warning period only. Y1 = motor contactor after the warning. Y2 = green run light follows Y1. Stop or an overload trip drops C1, which resets T1, so a stop during the warning aborts the start and nothing restarts on its own.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: START REQUEST SEAL-IN — Start latches C1. Stop (X2) or an overload trip (X3) breaks it. Both are N.C., so they are ON when healthy
    IF   (X1 OR C1) AND X2 AND X3
    THEN OTE C1

Rung 2: WARNING TIMER — T1 times 2 s from the sealed-in request, not from X1. Losing C1 resets it
    IF   C1
    THEN TON T1  preset 2 s

Rung 3: WARNING HORN — Y3 sounds while the request is ON and T1 is not yet done
    IF   C1 AND NOT T1
    THEN OTE Y3

Rung 4: MOTOR CONTACTOR — Y1 pulls in when the 2 s warning is over
    IF   T1
    THEN OTE Y1

Rung 5: RUN LIGHT — green Y2 follows the contactor
    IF   Y1
    THEN OTE Y2
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB (N.C.) |
| `X3` | Overload (N.C.) |
| `C1` | Start Request |
| `T1` | Warning Timer |
| `Y1` | Motor Contactor |
| `Y2` | Run Light |
| `Y3` | Warning Horn |

## Structured Text: `acc-example-motor-starter.st`

```iecst
(* Motor Starter: Seal-In, N.C. Stop and Warning Horn — Motor Starter scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   X3 = Motor overload aux contact (N.C., TRUE while healthy, maintained)
   Y1 = Motor contactor   Y2 = Green run light   Y3 = Warning horn
   Start sounds the horn for 2 s, then the contactor pulls in. Stop or an
   overload trip drops everything at once, and nothing restarts on its own. *)
VAR
  StartRequest : BOOL;   // sealed-in start request
  WarnTimer    : TON;    // 2 s warning before the contactor pulls in
END_VAR

(* Seal-in — Start latches the request; Stop or an overload trip breaks it.
   X2 and X3 are N.C., so they are TRUE when the machine is healthy. *)
StartRequest := (X1 OR StartRequest) AND X2 AND X3;

(* Warning timer — timed from the sealed-in request, not from X1.
   Losing the request resets it, so a stop during the warning aborts the start. *)
WarnTimer(IN := StartRequest, PT := T#2s);

(* Horn during the warning only, contactor after it, run light follows *)
Y3 := StartRequest AND NOT WarnTimer.Q;
Y1 := WarnTimer.Q;
Y2 := Y1;
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/motor-starter-ladder-logic-seal-in-warning-horn/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

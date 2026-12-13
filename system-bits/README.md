# PLC System Bits: First Scan and Clock Pulses

The first-scan bit for start-up initialisation and the built-in clock pulses for flashers and timing.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-system-bits-first-scan-clock-pulses/
- ▶️ **Video:** https://youtu.be/ptSYjU6r3PQ
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-system-bits.json`](acc-example-system-bits.json): Ladder logic
- [`acc-example-system-bits.st`](acc-example-system-bits.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
3. Press **RUN** and test it.

## Ladder logic: PLC System Bits: First Scan and Clock Pulses (Control Panel)

> Control Panel scene example for the system bits tutorial. X1 = Start (N.O.), X2 = Stop (N.C., ON when not pressed), X3 = Jog (N.O.), used here as Acknowledge. Y1 = motor run pilot light. C1 = motor run (seal-in), C2 = power-up flag, C3 = run time done. D1 = run seconds, D2 = run time preset. SB3 (first scan) latches C2 and loads D1 and D2 on every STOP to RUN. SB5 (0.5 s clock) flashes the light fast while C2 is on; SB6 (1 s clock) flashes it slowly when the run time is done. A P contact on SB6 gives one pulse per second for the run-seconds count. No timers are used.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: FIRST SCAN — SB3 is ON for one scan after STOP to RUN. Latch the power-up flag: the light flashes fast until someone acknowledges
    IF   SB3
    THEN OTL C2  (latch ON)

Rung 2: FIRST SCAN — load the default run time (10 s). D registers survive STOP, so the first scan puts them back to known values
    IF   SB3
    THEN MOV 10 -> D2 [INT]

Rung 3: FIRST SCAN — clear the run-seconds register so a new RUN starts from zero
    IF   SB3
    THEN MOV 0 -> D1 [INT]

Rung 4: ACKNOWLEDGE — Jog (X3) clears the power-up flag. Start is blocked until it is cleared
    IF   X3
    THEN OTU C2  (unlatch)

Rung 5: NEW RUN — each Start press zeroes the run seconds
    IF   RISING(X1) AND NOT C2
    THEN MOV 0 -> D1 [INT]

Rung 6: RUN TIME DONE — C3 is ON once the run seconds reach the preset
    IF   D1 >= D2
    THEN OTE C3

Rung 7: MOTOR RUN — seal-in on C1. Stop (X2, N.C.), the power-up flag and run time done all drop it
    IF   (X1 OR C1) AND X2 AND NOT C2 AND NOT C3
    THEN OTE C1

Rung 8: RUN SECONDS — the RISING EDGE of the 1 s clock (SB6) is one pulse per second. A plain SB6 contact would add 5 per second
    IF   RISING(SB6) AND C1
    THEN INC D1  [INT]

Rung 9: PILOT LIGHT — steady = running · fast flash (0.5 s clock) = acknowledge needed · slow flash (1 s clock) = run time done
    IF   (C1 OR (C2 AND SB5) OR (C3 AND SB6))
    THEN OTE Y1
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB (N.C.) |
| `X3` | Acknowledge (Jog) |
| `Y1` | Motor Run Light |
| `C1` | Motor Run |
| `C2` | Power-Up Flag |
| `C3` | Run Time Done |
| `D1` | Run Seconds |
| `D2` | Run Time Preset |

## Structured Text: `acc-example-system-bits.st`

```iecst
(* PLC System Bits: First Scan and Clock Pulses — Control Panel scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   X3 = Jog, used here as Acknowledge   Y1 = Motor run light
   SB3 = first scan   SB5 = 0.5 s clock   SB6 = 1 s clock
   No timers: the clocks do the timing. *)
VAR
  StartRise   : R_TRIG;   // rising edge of Start
  SecondPulse : R_TRIG;   // rising edge of the 1 s clock
  MotorRun    : BOOL;     // seal-in
  PowerUp     : BOOL;     // power-up flag, needs acknowledge
  TimeDone    : BOOL;     // run time reached
  RunSeconds  : INT;      // seconds the motor has run
  RunPreset   : INT;      // run time preset
END_VAR

(* FIRST SCAN — TRUE for one scan after STOP to RUN *)
IF SB3 THEN
  PowerUp := TRUE;
  RunPreset := 10;
  RunSeconds := 0;
END_IF;

(* ACKNOWLEDGE — Jog clears the power-up flag *)
IF X3 THEN
  PowerUp := FALSE;
END_IF;

(* NEW RUN — each Start press zeroes the run seconds *)
StartRise(CLK := X1);
IF StartRise.Q AND NOT PowerUp THEN
  RunSeconds := 0;
END_IF;

TimeDone := RunSeconds >= RunPreset;

(* MOTOR RUN — seal-in; Stop, power-up flag and run time done drop it *)
MotorRun := (X1 OR MotorRun) AND X2 AND NOT PowerUp AND NOT TimeDone;

(* RUN SECONDS — one count per rising edge of the 1 s clock *)
SecondPulse(CLK := SB6);
IF SecondPulse.Q AND MotorRun THEN
  RunSeconds := RunSeconds + 1;
END_IF;

(* PILOT LIGHT — steady = running, fast flash = acknowledge, slow flash = done *)
Y1 := MotorRun OR (PowerUp AND SB5) OR (TimeDone AND SB6);
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-system-bits-first-scan-clock-pulses/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

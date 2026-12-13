# PLC Timers: TON vs TOF vs RTO

All three timer types in one program: a start delay (TON), a run-on after stop (TOF) and a retentive run-time total (RTO) with a service interlock.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-timers-explained-ton-tof-rto/
- ▶️ **Video:** https://youtu.be/TL4jVWr_xL4
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-timers-ton-tof-rto.json`](acc-example-timers-ton-tof-rto.json): Ladder logic
- [`acc-example-timers-ton-tof-rto.st`](acc-example-timers-ton-tof-rto.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Control Panel scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Timers: TON vs TOF vs RTO (Control Panel)

> Control Panel scene example for the TON / TOF / RTO tutorial. X1 = Start (N.O.), X2 = Stop (N.C., ON when not pressed), X3 = Jog button used here as the Service Reset. C1 = run request (seal-in). T1 TON = 2 s start delay. T2 TOF = 5 s run-on after the run request drops. Y1 = motor run light. T3 RTO totals motor run time across stops; at 20 s (stand-in for a service interval) it breaks the run request and blocks restarts until X3 is pressed.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: RUN REQUEST — Start seals in C1. Stop (X2 is N.C., ON when not pressed) or Service Due (T3 done) drops it
    IF   (X1 OR C1) AND X2 AND NOT T3
    THEN OTE C1

Rung 2: TON START DELAY — T1 must time 2 s with the run request ON before the motor is allowed to start
    IF   C1
    THEN TON T1  preset 2 s

Rung 3: TOF RUN-ON — T2 done bit turns ON with T1 and stays ON for 5 s after T1 drops
    IF   T1
    THEN TOF T2  preset 5 s

Rung 4: MOTOR RUN — Y1 follows the TOF done bit: on after the start delay, off 5 s after stop
    IF   T2
    THEN OTE Y1

Rung 5: RTO RUN-TIME TOTAL — T3 adds up motor running time and keeps it through every stop. 20 s stands in for a service interval
    IF   Y1
    THEN RTO T3  preset 20 s

Rung 6: SERVICE RESET — X3 (the Jog button) clears T3. An RTO only goes back to zero with a RES
    IF   X3
    THEN RES T3
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB (N.C.) |
| `X3` | Service Reset |
| `C1` | Run Request |
| `T1` | Start Delay |
| `T2` | Run-On |
| `T3` | Run-Time Total |
| `Y1` | Motor Run |

## Structured Text: `acc-example-timers-ton-tof-rto.st`

```iecst
(* Timers: TON vs TOF vs RTO — Control Panel scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   X3 = Jog button, used here as Service Reset   Y1 = Motor run
   IEC 61131-3 has TON and TOF but no retentive timer, so the run-time
   total is built from a TON that times each run plus a banked total. *)
VAR
  RunRequest : BOOL;
  StartDelay : TON;     // 2 s on-delay before the motor starts
  RunOn      : TOF;     // 5 s run-on after the run request drops
  RunTimer   : TON;     // times the current run only
  Banked     : TIME;    // run time from every earlier run
  RunTotal   : TIME;    // retentive total = banked + current run
  ServiceDue : BOOL;
END_VAR

(* Run request — Start seals in; Stop or Service Due drops it *)
RunRequest := (X1 OR RunRequest) AND X2 AND NOT ServiceDue;

(* TON — the run request must be ON for 2 s before the motor starts *)
StartDelay(IN := RunRequest, PT := T#2s);

(* TOF — Q turns ON with the start delay and holds for 5 s after it drops *)
RunOn(IN := StartDelay.Q, PT := T#5s);
Y1 := RunOn.Q;

(* Retentive total — while running, add this run to the bank;
   when stopped, the total is kept in Banked *)
RunTimer(IN := Y1 AND NOT X3, PT := T#24h);
IF Y1 THEN
  RunTotal := Banked + RunTimer.ET;
ELSE
  Banked := RunTotal;
END_IF;

(* Service reset — X3 clears the total, like a RES on an RTO *)
IF X3 THEN
  Banked := T#0s;
  RunTotal := T#0s;
END_IF;

ServiceDue := RunTotal >= T#20s;
```

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-timers-explained-ton-tof-rto/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

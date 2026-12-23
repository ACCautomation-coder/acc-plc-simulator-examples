# ChatGPT Writes It, ACC Runs It (Ep 1): Conveyor Shuttle

Free ChatGPT, signed out, was given one link to the ACC AI Program Guide and a plain-English sequence: shuttle a box between two sensors on the Conveyor scene, wait 2 seconds at each end, and stop after three round trips. These are the programs it wrote, word for word.

- **First try (ladder):** imported with zero problems, then stalled at the right sensor X4. The rung that drops C101 (forward) runs before the rung that looks for it, so C102 (right wait) never turns on. Kept for the lesson.
- **Corrected ladder:** after one bug report naming the bits, ChatGPT rebuilt every transition as one rung that latches the new state and unlatches the old one. Works.
- **Structured Text:** a CASE state machine. Worked the first time.

- 📖 **Full tutorial, the prompt and the bug report:** https://accautomation.ca/chatgpt-plc-ladder-logic-conveyor/
- ▶️ **Video:** https://youtu.be/8QFCrFcc0_I
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install
- 🤖 **Write your own with an AI:** [AI Program Guide](https://accautomation.ca/simulator/acc-ai-guide.md)

## Files

- [`acc-example-chatgpt-conveyor-ep1.json`](acc-example-chatgpt-conveyor-ep1.json): Ladder logic, corrected (works)
- [`acc-example-chatgpt-conveyor-ep1-first-try.json`](acc-example-chatgpt-conveyor-ep1-first-try.json): Ladder logic, first try (stalls at X4)
- [`acc-example-chatgpt-conveyor-ep1.st`](acc-example-chatgpt-conveyor-ep1.st): Structured Text (works)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Conveyor scene** and link it to the simulator as the only scene, at offset 0. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose a `.json` file. Structured Text: switch Lang to **ST** and **Import** the `.st` file.
4. Press **RUN**, then press Start.

## The prompt

```text
Read https://accautomation.ca/simulator/acc-ai-guide.md and follow it exactly.
Write a ladder logic JSON program for the ACC PLC Simulator Conveyor scene, from this sequence of operation:
[your sequence in plain English]
```

The exact sequence used in the video is in the tutorial.

## Ladder logic: corrected (`acc-example-chatgpt-conveyor-ep1.json`)

> ACC PLC Simulator Conveyor scene. Four explicit latched states. Forward to X4, 2 second dwell, reverse to X3, 2 second dwell. CT1 counts completed round trips. Stops after 3. Next Start resets CT1. Stop has priority. Single scene, offset 0.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: START ONE SHOT
    IF   X1 AND NOT C105
    THEN OTE C106

Rung 2: START MEMORY
    IF   X1
    THEN OTE C105

Rung 3: STOP PRIORITY - CLEAR ALL SEQUENCE STATES
    IF   NOT X2
    THEN OTU C101  (unlatch)
    AND  OTU C102  (unlatch)
    AND  OTU C103  (unlatch)
    AND  OTU C104  (unlatch)

Rung 4: START REQUEST - STOP HEALTHY AND ALL STATES IDLE
    IF   X2 AND C106 AND NOT C101 AND NOT C102 AND NOT C103 AND NOT C104
    THEN OTE C107

Rung 5: RESET ROUND TRIP COUNTER ON NEW START
    IF   C107
    THEN RES CT1  (reset)

Rung 6: START FORWARD STATE
    IF   C107
    THEN OTL C101  (latch ON)

Rung 7: RIGHT SENSOR - TRANSFER FORWARD TO RIGHT DWELL
    IF   X2 AND C101 AND X4
    THEN OTL C102  (latch ON)
    AND  OTU C101  (unlatch)

Rung 8: RIGHT END DWELL TIMER - 2 SECONDS
    IF   C102
    THEN TON T1  preset 2 s

Rung 9: RIGHT DWELL COMPLETE - TRANSFER TO REVERSE
    IF   X2 AND C102 AND T1
    THEN OTL C103  (latch ON)
    AND  OTU C102  (unlatch)

Rung 10: LEFT SENSOR - TRANSFER REVERSE TO LEFT DWELL
    IF   X2 AND C103 AND X3
    THEN OTL C104  (latch ON)
    AND  OTU C103  (unlatch)

Rung 11: LEFT END DWELL TIMER - 2 SECONDS
    IF   C104
    THEN TON T2  preset 2 s

Rung 12: COUNT COMPLETED ROUND TRIP - ONCE PER T2 DONE EDGE
    IF   X2 AND C104 AND RISING(T2)
    THEN CTU CT1  preset 3

Rung 13: LEFT DWELL COMPLETE - START NEXT FORWARD TRIP IF COUNT BELOW 3
    IF   X2 AND C104 AND T2 AND NOT CT1
    THEN OTL C101  (latch ON)
    AND  OTU C104  (unlatch)

Rung 14: THREE ROUND TRIPS COMPLETE - RETURN TO IDLE
    IF   X2 AND C104 AND T2 AND CT1
    THEN OTU C104  (unlatch)

Rung 15: CONVEYOR MOTOR RUN - FORWARD OR REVERSE
    IF   X2 AND (C101 OR C103)
    THEN OTE Y1

Rung 16: CONVEYOR DIRECTION - REVERSE ONLY
    IF   X2 AND C103
    THEN OTE Y2
```

## Ladder logic: first try (`acc-example-chatgpt-conveyor-ep1-first-try.json`)

> ACC PLC Simulator Conveyor scene. Forward to right sensor, wait 2 seconds, reverse to left sensor, wait 2 seconds. Repeat for 3 complete round trips. Stop has priority. Next Start resets the counter.

```text
Rung 1: START ONE SHOT
    IF   X1 AND NOT C105
    THEN OTE C106

Rung 2: START MEMORY
    IF   X1
    THEN OTE C105

Rung 3: START REQUEST - Stop must be healthy
    IF   X2 AND C106
    THEN OTE C107

Rung 4: RESET COMPLETED ROUND TRIP COUNTER ON START
    IF   C107
    THEN RES CT1  (reset)

Rung 5: FORWARD STATE - Start or completed left wait; stop at right sensor
    IF   X2 AND (C107 OR (C101 AND NOT X4) OR (RISING(T2) AND NOT CT1))
    THEN OTE C101

Rung 6: RIGHT WAIT STATE - Enter at right sensor, hold until timer done
    IF   X2 AND ((C101 AND X4) OR (C102 AND NOT T1))
    THEN OTE C102

Rung 7: RIGHT END DWELL TIMER - 2 seconds
    IF   C102
    THEN TON T1  preset 2 s

Rung 8: REVERSE STATE - Start reverse after right dwell, stop at left sensor
    IF   X2 AND ((C102 AND T1) OR (C103 AND NOT X3))
    THEN OTE C103

Rung 9: LEFT WAIT STATE - Enter at left sensor, hold until timer done
    IF   X2 AND ((C103 AND X3) OR (C104 AND NOT T2))
    THEN OTE C104

Rung 10: LEFT END DWELL TIMER - 2 seconds
    IF   C104
    THEN TON T2  preset 2 s

Rung 11: ROUND TRIP COUNTER - Count once when left dwell finishes
    IF   X2 AND RISING(T2)
    THEN CTU CT1  preset 3

Rung 12: CONVEYOR MOTOR RUN - Forward or reverse
    IF   (C101 OR C103)
    THEN OTE Y1

Rung 13: CONVEYOR DIRECTION - Reverse only
    IF   C103
    THEN OTE Y2
```

**Why it stalls:** a PLC solves rungs from the top down. When the box reaches X4, Rung 5 (0004 in the simulator) turns C101 (forward) off. Rung 6 (0005), below it, needs C101 *and* X4 to turn on C102 (right wait), but C101 is already off in the same scan, so C102 never turns on and the machine sits in no state at all.

**Address comments**

| Address | Description |
|---|---|
| `X1` | Start Pushbutton NO |
| `X2` | Stop Pushbutton NC - ON when healthy |
| `X3` | Left Sensor |
| `X4` | Right Sensor |
| `Y1` | Conveyor Motor Run |
| `Y2` | Conveyor Reverse Direction - ON means reverse |
| `C101` | Forward State |
| `C102` | Right End Wait State |
| `C103` | Reverse State |
| `C104` | Left End Wait State |
| `C105` | Start Memory |
| `C106` | Start One Shot |
| `C107` | Start Request |
| `CT1` | Completed Round Trip Counter - Preset 3 |
| `T1` | Right End 2 Second Timer |
| `T2` | Left End 2 Second Timer |

## Structured Text: `acc-example-chatgpt-conveyor-ep1.st`

```iecst
(* CONVEYOR SHUTTLE - 3 COMPLETE ROUND TRIPS *)
(* ACC PLC Simulator - Conveyor Scene *)
(* X1 = Start Pushbutton (N.O.) *)
(* X2 = Stop Pushbutton (N.C. - ON when released) *)
(* X3 = Left Sensor *)
(* X4 = Right Sensor *)
(* Y1 = Conveyor Motor Run *)
(* Y2 = Conveyor Direction (ON = Reverse) *)

VAR
    State       : INT := 0;
    (* 0 = Idle
       1 = Forward
       2 = Right End Wait
       3 = Reverse
       4 = Left End Wait
       5 = Complete - 3 Trips *)

    TripCount   : INT := 0;
    (* Completed round trips *)

    StartEdge   : R_TRIG;
    RightTimer  : TON;
    LeftTimer   : TON;
END_VAR

(* ------------------------------------------------ *)
(* 1. START BUTTON - RISING EDGE DETECTION           *)
(* ------------------------------------------------ *)

StartEdge(CLK := X1);

(* ------------------------------------------------ *)
(* 2. TIMERS - BOTH CALLED EVERY SCAN                *)
(* ------------------------------------------------ *)

RightTimer(IN := (State = 2), PT := T#2s);
LeftTimer(IN := (State = 4), PT := T#2s);

(* ------------------------------------------------ *)
(* 3. STOP HAS PRIORITY                              *)
(* ------------------------------------------------ *)

IF NOT X2 THEN
    State := 0;
    TripCount := 0;

ELSIF StartEdge.Q AND (State = 0 OR State = 5) THEN
    (* Start or restart after completion *)
    TripCount := 0;
    State := 1;

ELSE

    (* --------------------------------------------- *)
    (* 4. SEQUENCE CONTROL                            *)
    (* --------------------------------------------- *)

    CASE State OF

        0:
            (* IDLE - Wait for Start *)
            State := 0;

        1:
            (* FORWARD - Travel to right sensor *)
            IF X4 THEN
                State := 2;
            END_IF;

        2:
            (* RIGHT END - Wait 2 seconds *)
            IF RightTimer.Q THEN
                State := 3;
            END_IF;

        3:
            (* REVERSE - Travel to left sensor *)
            IF X3 THEN
                State := 4;
            END_IF;

        4:
            (* LEFT END - Wait 2 seconds *)
            IF LeftTimer.Q THEN

                (* Count one completed round trip *)
                TripCount := TripCount + 1;

                IF TripCount >= 3 THEN
                    (* Three trips completed *)
                    State := 5;
                ELSE
                    (* Start next forward trip *)
                    State := 1;
                END_IF;

            END_IF;

        5:
            (* COMPLETE - Conveyor stopped *)
            State := 5;

        ELSE
            (* Invalid state - return to idle *)
            State := 0;

    END_CASE;

END_IF;

(* ------------------------------------------------ *)
(* 5. OUTPUT CONTROL                                 *)
(* ------------------------------------------------ *)

(* Conveyor runs during forward and reverse travel *)
Y1 := (State = 1) OR (State = 3);

(* Direction ON only during reverse travel *)
Y2 := (State = 3);
```

## Test it

1. Load the corrected ladder or the ST file and press **RUN**.
2. Press Start: the box travels to X4, waits 2 s, returns to X3, waits 2 s. CT1 (ladder) or TripCount (ST) counts each round trip.
3. After three round trips the belt stops at the left sensor. Press Start again for a new cycle.
4. Press Stop in the middle of a trip: the belt stops at once. In the ST version Stop also clears the trip count; the ladder keeps CT1 until the next Start.
5. Load the first-try file and press Start: it stops at X4 and never reverses.

---

Every prompt, answer and file from the test, and what the scan-order bug teaches, are in the tutorial: **https://accautomation.ca/chatgpt-plc-ladder-logic-conveyor/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

# Traffic Light Intersection Scene Program

A full intersection built from phase bits and timers, with pedestrian requests that extend the green. Compare it with the drum version.

- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`traffic-light-program.json`](traffic-light-program.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Traffic Light Intersection scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Traffic Light Intersection

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: ─── PHASE STATE  ─  C1=NS Green  C2=NS Yellow  C3=All Red 1  C4=EW Green  C5=EW Yellow  C6=All Red 2 ───
    IF   NOT C2 AND NOT C3 AND NOT C4 AND NOT C5 AND NOT C6
    THEN OTE C1

Rung 2: NS Green base timer — 20 s
    IF   C1
    THEN TON T1  preset 20 s

Rung 3: NS ped extension timer — runs 5 s after T1 times out if ped request is latched (C10)
    IF   C1 AND T1/DN AND C10
    THEN TON T7  preset 5 s

Rung 4: Advance NS Green → NS Yellow  (immediately if no ped req, or after 5 s extension)
    IF   ((C1 AND T1/DN AND NOT C10) OR (C1 AND T7/DN))
    THEN OTL C2  (latch ON)

Rung 5: NS Yellow timer — 3 s
    IF   C2
    THEN TON T2  preset 3 s

Rung 6: Advance NS Yellow → All Red 1
    IF   C2 AND T2/DN
    THEN OTL C3  (latch ON)

Rung 7: Clear NS Yellow phase bit
    IF   C2 AND T2/DN
    THEN OTU C2  (unlatch)

Rung 8: All Red 1 clearance timer — 1.5 s
    IF   C3
    THEN TON T3  preset 1.5 s

Rung 9: Advance All Red 1 → EW Green
    IF   C3 AND T3/DN
    THEN OTL C4  (latch ON)

Rung 10: Clear All Red 1 phase bit
    IF   C3 AND T3/DN
    THEN OTU C3  (unlatch)

Rung 11: EW Green base timer — 20 s
    IF   C4
    THEN TON T4  preset 20 s

Rung 12: EW ped extension timer — runs 5 s after T4 times out if ped request is latched (C11)
    IF   C4 AND T4/DN AND C11
    THEN TON T8  preset 5 s

Rung 13: Advance EW Green → EW Yellow  (immediately if no ped req, or after 5 s extension)
    IF   ((C4 AND T4/DN AND NOT C11) OR (C4 AND T8/DN))
    THEN OTL C5  (latch ON)

Rung 14: Clear EW Green phase bit
    IF   ((C4 AND T4/DN AND NOT C11) OR (C4 AND T8/DN))
    THEN OTU C4  (unlatch)

Rung 15: EW Yellow timer — 3 s
    IF   C5
    THEN TON T5  preset 3 s

Rung 16: Advance EW Yellow → All Red 2
    IF   C5 AND T5/DN
    THEN OTL C6  (latch ON)

Rung 17: Clear EW Yellow phase bit
    IF   C5 AND T5/DN
    THEN OTU C5  (unlatch)

Rung 18: All Red 2 clearance timer — 1.5 s
    IF   C6
    THEN TON T6  preset 1.5 s

Rung 19: Clear All Red 2 — cycle returns to NS Green (C1 resumes via OTE rung 0)
    IF   C6 AND T6/DN
    THEN OTU C6  (unlatch)

Rung 20: ─── PEDESTRIAN REQUESTS  ─  C10 = NS ped req  C11 = EW ped req ───
    IF   X1
    THEN OTL C10  (latch ON)

Rung 21: Clear NS ped request once the 5 s extension has run
    IF   T7/DN
    THEN OTU C10  (unlatch)

Rung 22: Latch EW pedestrian request
    IF   X2
    THEN OTL C11  (latch ON)

Rung 23: Clear EW ped request once the 5 s extension has run
    IF   T8/DN
    THEN OTU C11  (unlatch)

Rung 24: ─── OUTPUTS ───
    IF   C1
    THEN OTE Y1

Rung 25
    IF   C2
    THEN OTE Y2

Rung 26: NS Red — on whenever not NS Green and not NS Yellow
    IF   NOT C1 AND NOT C2
    THEN OTE Y3

Rung 27
    IF   C4
    THEN OTE Y4

Rung 28
    IF   C5
    THEN OTE Y5

Rung 29: EW Red — on whenever not EW Green and not EW Yellow
    IF   NOT C4 AND NOT C5
    THEN OTE Y6
```


**Address comments**

| Address | Description |
|---|---|
| `C2` | NS Yellow Phase |
| `C3` | All Red 1 Phase |
| `C4` | EW Green Phase |
| `C5` | EW Yellow Phase |
| `C6` | All Red 2 Phase |
| `C1` | NS Green Phase |
| `T1` | NS Green 20 s |
| `C10` | Ped NS Request |
| `T7` | NS ped ext 5 s |
| `T7/DN` | Ped ext done |
| `T2` | NS Yellow 3 s |
| `T3` | All Red 1  1.5 s |
| `T4` | EW Green 20 s |
| `C11` | Ped EW Request |
| `T8` | EW ped ext 5 s |
| `T8/DN` | Ped ext done |
| `T5` | EW Yellow 3 s |
| `T6` | All Red 2  1.5 s |
| `X1` | N/S Ped Button |
| `X2` | E/W Ped Button |
| `Y1` | NS Green light |
| `Y2` | NS Yellow light |
| `Y3` | NS Red light |
| `Y4` | EW Green light |
| `Y5` | EW Yellow light |
| `Y6` | EW Red light |


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

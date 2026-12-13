# PLC Math and Data Types: INT vs DINT vs REAL

A batch totaliser that shows why an INT total goes negative, and how DINT and REAL fix it.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-math-data-types-int-dint-real/
- ▶️ **Video:** https://youtu.be/RxdJ3VoL0dc
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-batch-math.json`](acc-example-batch-math.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
3. Press **RUN** and test it.

## Ladder logic: Batch Tank Totaliser

> Generic v1.124 example (not tied to one scene). Test it with NO scene linked (a linked scene drives X1 and X2): LOAD, RUN, drag AX1 on the AN tab, click X1 or X2 ON then OFF on the X tab for one press, and watch D1-D27 on the D tab and SB9-SB12, SW17 and SW18 on the SYS tab. No input needs to be held ON. AX1 = tank level transmitter 0-4095 = 0-2000 L. X1 = Batch Complete PB (N.O.), X2 = Fault Reset PB (N.O.). D1 = level in litres (INT), D10 = level in % (REAL, D10-D11), D12 = refill valve demand (INT) copied to AY1. Each press of X1 logs one batch: D26 = batch count (DINT, D26-D27), D22 = total litres (DINT, D22-D23), D24 = average litres per batch (DINT, D24-D25). Y1 = low level below 200 L. Y3 = math fault lamp (SB12); X2 clears the fault flags and SW17.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: LEVEL IN LITRES — SCL scales AX1 0-4095 to D1 = 0-2000 L (INT, rounded)
    IF   SB1
    THEN SCL D1 := scale AX1 from 0..4095 to 0..2000  [INT]

Rung 2: LEVEL IN PERCENT — CPT as REAL keeps the decimals (D10-D11). Reads AX1, not D1: a REAL CPT would read D1 as a REAL
    IF   SB1
    THEN CPT D10 := AX1 * 100.0 / 4095  [REAL]

Rung 3: Y1 LOW LEVEL — typed compare on a D register: D1 below 200 L
    IF   D1 < 200
    THEN OTE Y1

Rung 4: REFILL VALVE — CPT works out the demand from the empty space (0-4095), then MOV copies it to AY1
    IF   SB1
    THEN CPT D12 := LIMIT(0, (2000 - D1) * 4095 / 2000, 4095)  [INT] ; MOV D12 [INT] -> AY1

Rung 5: BATCH LOG — once per press of X1 (P contact): count the batch, convert the level to DINT, add it to the total
    IF   RISING(X1)
    THEN INC D26  [DINT] ; MOV D1 [INT] -> D20 [DINT] ; ADD D22 := D22 + D20  [DINT]

Rung 6: AVERAGE PER BATCH — only when at least one batch is logged, so DIV never divides by zero
    IF   D26 > 0 [DINT]
    THEN DIV D24 := D22 / D26  [DINT]

Rung 7: Y3 MATH FAULT — SB12 is on while any error flag (SB9 overflow, SB10 divide/invalid, SB11 range) is set
    IF   SB12
    THEN OTE Y3

Rung 8: FAULT RESET — one press of X2 clears the sticky flags and the error code
    IF   RISING(X2)
    THEN OTU SB9  (unlatch) ; OTU SB10  (unlatch) ; OTU SB11  (unlatch) ; MOV 0 -> SW17
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Batch Complete PB |
| `X2` | Fault Reset PB |
| `AX1` | Tank Level 0-4095 |
| `AY1` | Refill Valve Demand |
| `Y1` | Low Level |
| `Y3` | Math Fault |
| `D1` | Level L |
| `D10` | Level % (REAL) |
| `D12` | Valve Demand |
| `D20` | Batch Litres (DINT) |
| `D22` | Total Litres (DINT) |
| `D24` | Average L/Batch (DINT) |
| `D26` | Batch Count (DINT) |

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-math-data-types-int-dint-real/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

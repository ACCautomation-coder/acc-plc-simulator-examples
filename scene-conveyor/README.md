# Conveyor Scene Program

Bi-directional belt with a seal-in and a direction latch.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/plc-programming-tutorial-build-a-conveyor-system-acc-simulator/
- ▶️ **Video:** https://youtu.be/himbbHHZ6HM
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-conveyor-program.json`](acc-conveyor-program.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Conveyor scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Conveyor Scene — Bi-directional Belt with Direction Latch

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: Motor Run — Seal-In Circuit
    IF   (X1 OR C1) AND X2
    THEN OTE C1

Rung 2: Direction Latch — Set Reverse (Right Sensor)
    IF   C1 AND X4
    THEN OTL C2  (latch ON)

Rung 3: Direction Latch — Reset to Forward (Left Sensor)
    IF   C1 AND X3
    THEN OTU C2  (unlatch)

Rung 4: Motor Run Output
    IF   C1
    THEN OTE Y1

Rung 5: Direction Output (ON = Reverse)
    IF   C2
    THEN OTE Y2
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `C1` | Motor Run Relay |
| `X2` | Stop PB (N.C.) |
| `X4` | Right End Sensor |
| `C2` | Direction Latch |
| `X3` | Left End Sensor |
| `Y1` | Motor Run |
| `Y2` | Direction (ON = Reverse) |

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/plc-programming-tutorial-build-a-conveyor-system-acc-simulator/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

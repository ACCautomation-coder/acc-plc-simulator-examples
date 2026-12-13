# Bottle Reject Tracking with a Bit Shift Register (BSL)

A BSL carries a reject bit from the inspection sensor down the conveyor to the reject station.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/free-plc-simulator-update-online-editing-drum-sequencer/
- ▶️ **Video:** https://youtu.be/_PJaUYQenfE
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-bottle-tracking.json`](acc-example-bottle-tracking.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
3. Press **RUN** and test it.

## Ladder logic: Bottle Reject Tracking with BSL

> Generic v1.126 example (not tied to one scene). A conveyor carries bottles from an inspection sensor through eight tracked positions; the reject station is at position 6. X1 = infeed photo-eye, ON once per bottle (the shift pulse). X2 = inspection reject sensor, ON = bad bottle. X3 = Reset PB (N.O.). X4 = reject confirm photo-eye at the reject station. C1-C8 = BSL tracking register, one bit per bottle position (C1 = the bottle just inspected). C9 = unload bit: the bit leaving position 8. Y1 = reject solenoid (on while a bad-bottle bit is at position 6). Y2 = missed-reject alarm (latched when a bad-bottle bit leaves the tracked zone).

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: TRACKING SHIFT — once per bottle (P X1) the register moves one position: the inspection result X2 enters C1, every bit moves up, the bit leaving C8 goes to C9
    IF   RISING(X1)
    THEN BSL C1  length 8  data X2  unload C9

Rung 2: REJECT — a bad-bottle bit at position 6 (C6) fires the reject solenoid Y1
    IF   C6
    THEN OTE Y1

Rung 3: REJECT CONFIRMED — the confirm eye X4 sees the bad bottle leave the line: clear its tracking bit
    IF   C6 AND X4
    THEN OTU C6  (unlatch)

Rung 4: MISSED REJECT — a bad-bottle bit shifted out of the register (C9) was never rejected: latch alarm Y2
    IF   C9
    THEN OTL Y2  (latch ON)

Rung 5: RESET — X3 clears every tracking bit, the unload bit and the alarm
    IF   X3
    THEN OTU C1  (unlatch) ; OTU C2  (unlatch) ; OTU C3  (unlatch) ; OTU C4  (unlatch) ; OTU C5  (unlatch) ; OTU C6  (unlatch) ; OTU C7  (unlatch) ; OTU C8  (unlatch) ; OTU C9  (unlatch) ; OTU Y2  (unlatch)
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Infeed Photo-eye (shift) |
| `X2` | Inspection Reject Sensor |
| `X3` | Reset PB |
| `X4` | Reject Confirm Eye |
| `Y1` | Reject Solenoid |
| `Y2` | Missed Reject Alarm |
| `C1` | Track Pos 1 (inspected) |
| `C2` | Track Pos 2 |
| `C3` | Track Pos 3 |
| `C4` | Track Pos 4 |
| `C5` | Track Pos 5 |
| `C6` | Track Pos 6 (reject station) |
| `C7` | Track Pos 7 |
| `C8` | Track Pos 8 |
| `C9` | Bit Leaving Tracking |

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/free-plc-simulator-update-online-editing-drum-sequencer/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

# Parts Buffer and Run-Time Service

An up/down counter tracks parts in a buffer, and a retentive timer totals run time to a service alarm.

- 📖 **Full step-by-step tutorial:** https://accautomation.ca/free-plc-simulator-update-online-editing-drum-sequencer/
- ▶️ **Video:** https://youtu.be/_PJaUYQenfE
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-buffer-runtime.json`](acc-example-buffer-runtime.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
3. Press **RUN** and test it.

## Ladder logic: Parts Buffer and Run-Time Service

> Generic v1.123 example (not tied to one scene). X1 = part in, X2 = part out, X3 = conveyor running feedback, X4 = service reset PB. CT1 counts parts in the buffer (CTUD). Y1 = buffer full (10), Y2 = buffer has parts but is not full. T1 (RTO) totals conveyor running time; Y3 flashes at 1 Hz once 10 s of running has accumulated, until X4 is pressed.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: FIRST SCAN — empty the buffer count every time the PLC enters RUN
    IF   SB3
    THEN RES CT1

Rung 2: BUFFER COUNT — part in (X1) counts up, part out (X2) counts down, never below 0
    IF   X1
    THEN CTUD CT1  preset 10  (count up on rung, down on X2)

Rung 3: Y1 BUFFER FULL — count at or above 10
    IF   CT1
    THEN OTE Y1

Rung 4: Y2 PARTS WAITING — count between 1 and 9
    IF   1 <= CT1/ACC <= 9
    THEN OTE Y2

Rung 5: RUN-TIME TOTAL — RTO keeps adding up conveyor running time across every stop
    IF   X3
    THEN RTO T1  preset 10 s

Rung 6: Y3 SERVICE DUE — flashes at 1 Hz (SB6) once 10 s of running is reached
    IF   T1 AND SB6
    THEN OTE Y3

Rung 7: SERVICE RESET — one press (rising edge of X4) clears the run-time total
    IF   RISING(X4)
    THEN RES T1
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Part In |
| `X2` | Part Out |
| `X3` | Conveyor Running |
| `X4` | Service Reset PB |
| `Y1` | Buffer Full |
| `Y2` | Parts Waiting |
| `Y3` | Service Due |
| `CT1` | Buffer Count |
| `CT1/ACC` | Buffer Count |
| `T1` | Run-Time Total |

---

The full explanation and the testing walkthrough are in the tutorial: **https://accautomation.ca/free-plc-simulator-update-online-editing-drum-sequencer/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

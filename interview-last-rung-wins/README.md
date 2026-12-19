# PLC Interview Question: Last Rung Wins (Same Output in Two Rungs)

A deliberate mistake from the PLC interview questions: output Y1 is written by two OTE rungs. Press Start and the light stays off, because the second rung overwrites Y1 before the outputs are written. The light follows only the last rung that writes it.

- 📖 **Full tutorial, all 11 interview questions and the practical test:** https://accautomation.ca/plc-interview-questions/
- ▶️ **Video:** https://youtu.be/RDnCuNtONwg
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-interview-last-rung-wins.json`](acc-example-interview-last-rung-wins.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Control Panel scene** and link it to the simulator as the only scene, at offset 0. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Press **LOAD** and choose the `.json` file.
4. Press **RUN** and test it.

## Ladder logic: The Same Output in Two Rungs

> Control Panel scene example for the PLC interview questions post. X1 = Start (N.O.). X3 = Jog (N.O.). Y1 = Motor Run light. Press Start: rung 1 turns Y1 on in memory, then rung 2 (X3 false) turns it off again before the outputs are written, so the light stays off. Press Jog and the light comes on, because rung 2 has the last word.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: MISTAKE (1 of 2) — Start writes Y1. This rung is solved first, so whatever it does is overwritten by rung 2
    IF   X1
    THEN OTE Y1

Rung 2: MISTAKE (2 of 2) — Jog writes the SAME Y1. The last rung wins: the light follows Jog only
    IF   X3
    THEN OTE Y1
```

**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X3` | Jog PB |
| `Y1` | Motor Run Light |

## The fix

Write each output once. Put both conditions in one rung:

```text
Rung 1: Start OR Jog turns on the run light
    IF   X1 OR X3
    THEN OTE Y1
```

## Test it

1. Load the program and press **RUN**.
2. Press Start: the run light stays off. Step through one scan in **STEP** mode to watch rung 2 overwrite Y1.
3. Press Jog: the light comes on.
4. Change the program to the fix above. Now Start and Jog both turn on the light.

---

The full explanation and the other interview questions, each with a simulator demo, are in the tutorial: **https://accautomation.ca/plc-interview-questions/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

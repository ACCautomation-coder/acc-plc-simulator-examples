# Start Here: Your First PLC Program (Start/Stop Seal-In)

The first program on the beginner path: a Start button, a Stop button and a run light, with a seal-in so the light stays on after you let go of Start.

- 📖 **Full step-by-step tutorial and the beginner path:** https://accautomation.ca/learn-plc-programming-free/
- ▶️ **Video:** https://youtu.be/jLOkZ3WAEFw
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-start-here.json`](acc-example-start-here.json): Ladder logic
- [`acc-example-start-here.st`](acc-example-start-here.st): Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Control Panel scene** and link it to the simulator as the only scene, at offset 0. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Start Here: Your First PLC Program

> Control Panel scene example for the beginner path. X1 = Start (N.O.). X2 = Stop (N.C., ON while not pressed, so it is examined with XIC). Y1 = Motor Run light. Press Start and Y1 turns on and seals itself in through its own contact; press Stop and it turns off.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: START / STOP SEAL-IN — Start turns on Y1, the Y1 contact holds it on, Stop (N.C., examined with XIC) breaks the circuit
    IF   (X1 OR Y1) AND X2
    THEN OTE Y1
```


**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB (N.C.) |
| `Y1` | Motor Run Light |

## Structured Text: `acc-example-start-here.st`

```iecst
(* Start Here: Your First PLC Program — Control Panel scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   Y1 = Motor Run light
   Start turns Y1 on, Y1 holds itself on (seal-in), Stop turns it off. *)

(* Seal-in — Start OR the light itself, AND Stop not pressed *)
Y1 := (X1 OR Y1) AND X2;
```

## Test it

1. Press Start: the run light comes on and stays on when you let go.
2. Press Stop: the light goes off.
3. Hold Stop and press Start: the light must stay off. Stop always wins.

---

The full explanation, the Five Steps and the complete beginner path are in the tutorial: **https://accautomation.ca/learn-plc-programming-free/**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

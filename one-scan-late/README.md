# PLC Scan Cycle: Why Logic Works One Scan Late

A light that comes on one scan late, the same two rungs in the right order, and an eleven-rung chain that shows the delays adding up. The only difference between the late and fixed programs is the rung order.

- 📖 **Full step-by-step tutorial:** coming Feb 15, 2027
- ▶️ **Video:** coming Feb 15, 2027
- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`acc-example-one-scan-late.json`](acc-example-one-scan-late.json): Two rungs, wrong order. The light is one scan late.
- [`acc-example-one-scan-late-fixed.json`](acc-example-one-scan-late-fixed.json): The same two rungs, right order. No delay.
- [`acc-example-one-scan-late-chain.json`](acc-example-one-scan-late-chain.json): Eleven rungs, backwards. The light is ten scans late.
- [`acc-example-one-scan-late-chain-fixed.json`](acc-example-one-scan-late-chain-fixed.json): The same eleven rungs, in order. No delay.
- [`acc-example-one-scan-late.st`](acc-example-one-scan-late.st): The fixed version in Structured Text (IEC 61131-3)

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. To run at full speed, open the **Control Panel scene** and link it to the simulator as the only scene, at offset 0. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how. To use **STEP**, leave the scene unlinked: STEP works only with the PLC stopped and no scene linked.
3. Ladder: press **LOAD** and choose a `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN**, or press **STEP** to solve one scan at a time.

## Ladder logic: the late version

> A PLC solves its rungs from top to bottom. Rung 0000 reads C1 before rung 0001 writes it, so the light always uses the value from the last scan.

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 0000: LATE — reads C1 before rung 0001 has written it, so Y1 uses C1 from the LAST scan
    IF   C1
    THEN OTE Y1

Rung 0001: RUN COMMAND — Start seals in through C1, Stop (N.C.) drops it. Written BELOW the rung that uses it
    IF   X2 AND (X1 OR C1)
    THEN OTE C1
```

## Ladder logic: the fixed version

Write the bit first, then read it. Same contacts, same coils, same addresses.

```text
Rung 0000: RUN COMMAND — Start seals in through C1, Stop (N.C.) drops it. Written FIRST
    IF   X2 AND (X1 OR C1)
    THEN OTE C1

Rung 0001: SAME SCAN — reads C1 after rung 0000 has written it
    IF   C1
    THEN OTE Y1
```

**Address comments**

| Address | Description |
|---|---|
| `X1` | Start PB |
| `X2` | Stop PB N.C. |
| `Y1` | Motor Run Light |
| `C1` | Run Command |

## The chain: eleven rungs, ten scans late

Jog (`X3`) turns on `C10`, `C10` turns on `C9`, and so on to `C1` and the light. In the backwards file each rung reads a bit that is written one rung below it, so every link adds one scan.

```text
Rung 0000: LAST LINK — the light. Reads C1, which is written on the rung BELOW
    IF   C1
    THEN OTE Y1

Rung 0001: BACKWARDS — C1 reads C2, written one rung BELOW: one more scan late
    IF   C2
    THEN OTE C1

Rung 0002: BACKWARDS — C2 reads C3, written one rung BELOW: one more scan late
    IF   C3
    THEN OTE C2

Rung 0003: BACKWARDS — C3 reads C4, written one rung BELOW: one more scan late
    IF   C4
    THEN OTE C3

Rung 0004: BACKWARDS — C4 reads C5, written one rung BELOW: one more scan late
    IF   C5
    THEN OTE C4

Rung 0005: BACKWARDS — C5 reads C6, written one rung BELOW: one more scan late
    IF   C6
    THEN OTE C5

Rung 0006: BACKWARDS — C6 reads C7, written one rung BELOW: one more scan late
    IF   C7
    THEN OTE C6

Rung 0007: BACKWARDS — C7 reads C8, written one rung BELOW: one more scan late
    IF   C8
    THEN OTE C7

Rung 0008: BACKWARDS — C8 reads C9, written one rung BELOW: one more scan late
    IF   C9
    THEN OTE C8

Rung 0009: BACKWARDS — C9 reads C10, written one rung BELOW: one more scan late
    IF   C10
    THEN OTE C9

Rung 0010: FIRST LINK — Jog starts the chain, on the LAST rung
    IF   X3
    THEN OTE C10
```

`acc-example-one-scan-late-chain-fixed.json` has the same eleven rungs from top to bottom in the order the signal flows. All ten bits and the light change in one scan.

## Structured Text: `acc-example-one-scan-late.st`

```iecst
(* One Scan Late - Structured Text version (fixed order)
   Control Panel scene: X1 = Start (N.O.), X2 = Stop (N.C., ON when not pressed),
   Y1 = Motor Run light.
   ST is solved top to bottom, the same as ladder. RunCmd is written first,
   then read, so Y1 follows it in the same scan.
   Try it: move the Y1 line above the RunCmd line. Y1 is now one scan late. *)

VAR
    RunCmd : BOOL := FALSE;   (* Run command, seals in *)
END_VAR

(* Write first: Start seals in, Stop drops it *)
RunCmd := X2 AND (X1 OR RunCmd);

(* Then read: the light follows in the same scan *)
Y1 := RunCmd;
```

## Test it

**Late and fixed versions, with STEP.** In the I/O panel, turn X2 ON (N.C. Stop, so ON means not pressed), then X1 ON.

| Action | Late version | Fixed version |
|---|---|---|
| STEP 1 | C1 ON, Y1 OFF | C1 ON, Y1 ON |
| STEP 2 | C1 ON, Y1 ON | No change |
| X1 and X2 OFF, STEP 1 | C1 OFF, Y1 ON | C1 OFF, Y1 OFF |
| STEP 2 | C1 OFF, Y1 OFF | No change |

**Chain, at full speed.** Link the Control Panel scene, press **RUN** and hold **Jog**. The backwards version lights about one second after C10 (ten scans at 100 ms). The version in order lights in the same scan.

---

The full explanation and the testing walkthrough are in the tutorial: **coming Feb 15, 2027**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

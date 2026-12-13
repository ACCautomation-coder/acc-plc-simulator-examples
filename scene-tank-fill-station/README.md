# Tank Fill Station Scene Program

A repeating fill, mix and drain cycle with auto/manual control, level floats, an overflow alarm and E-stop.

- 🖥️ **Run it free in your browser:** [ACC PLC Simulator](https://accautomation.ca/simulator/), no install

## Files

- [`tank-fill-station_program.json`](tank-fill-station_program.json): Ladder logic

## How to load it

1. Open the [ACC PLC Simulator](https://accautomation.ca/simulator/).
2. Open the **Tank Fill scene** and link it to the simulator. The [scene guide](https://accautomation.ca/simulator/acc-scene-help.html) shows how.
3. Ladder: press **LOAD** and choose the `.json` file. Structured Text: switch the **Lang** toggle to **ST**, then **Import** the `.st` file.
4. Press **RUN** and test it.

## Ladder logic: Tank Fill Station

```text
MODBUS ADDRESS MAP — Tank Fill Station

DISCRETE INPUTS (scene → master, read-only)
  10001  X1   Low Float (20%)            ON = level at or below 20%
  10002  X2   High Float (85%)           ON = level at or above 85%
  10003  X3   Start PB (N.O.)            ON while button pressed
  10004  X4   Stop PB (N.C.)             OFF while button pressed
  10005  X5   E-Stop (N.C. latching)     OFF = E-Stop engaged
  10006  X6   Auto/Manual Selector       ON = Auto mode
  10007  X7   Inlet Valve PB (Manual)    ON while button pressed
  10008  X8   Drain Pump PB (Manual)     ON while button pressed
  10009  X9   Mixer PB (Manual)          ON while button pressed
  10010  X10  Overflow Float (95%)       ON = level at or above 95%

COILS (master → scene, read/write)
  00001  Y1   Inlet Valve                ON = valve open
  00002  Y2   Drain Pump                 ON = pump running
  00003  Y3   Overflow Alarm             ON = strobe active
  00004  Y4   Mixer Motor                ON = agitator running

INPUT REGISTERS (scene → master, read-only)
  30001  Tank Level × 10                Integer 0–1000 = 0.0–100.0%
         Divide by 10 in your PLC to get the display value.
         Example: register value 437 = 43.7% full.
         Updates continuously during fill and drain cycles.
         Useful for analog display on HMI or SCADA trend.
```

The rungs below are written out as text so you can read the logic here. Load the `.json` file into the simulator to see the actual ladder.

```text
Rung 1: AUTO RUN LATCH — (Start X3 OR Seal-in C1) · Stop X4 N.C. · E-Stop X5 N.C. · Auto Mode X6
    IF   (X3 OR C1) AND X4 AND X5 AND X6
    THEN OTE C1

Rung 2: CLEAR FILL PHASE — reset when system not running (Stop / E-Stop / Manual)
    IF   NOT C1
    THEN OTU C2  (unlatch)

Rung 3: CLEAR MIX PHASE — reset when system not running
    IF   NOT C1
    THEN OTU C3  (unlatch)

Rung 4: CLEAR DRAIN PHASE — reset when system not running
    IF   NOT C1
    THEN OTU C4  (unlatch)

Rung 5: START FILL — C1 running and no phase currently active
    IF   C1 AND NOT C2 AND NOT C3 AND NOT C4
    THEN OTL C2  (latch ON)

Rung 6: END FILL — high float X2 reached (85%) — transition to Mix
    IF   C2 AND X2
    THEN OTU C2  (unlatch)

Rung 7: START MIX — running and no phase active (Fill just ended)
    IF   C1 AND NOT C2 AND NOT C3 AND NOT C4
    THEN OTL C3  (latch ON)

Rung 8: MIX TIMER — 15 seconds preset (15000 ms) — timer resets automatically when C3 drops
    IF   C3
    THEN TON T1  preset 15 s

Rung 9: END MIX — timer T1 done — transition to Drain
    IF   C3 AND T1
    THEN OTU C3  (unlatch)

Rung 10: START DRAIN — running and no phase active (Mix just ended)
    IF   C1 AND NOT C2 AND NOT C3 AND NOT C4
    THEN OTL C4  (latch ON)

Rung 11: END DRAIN — low float X1 ON (level at 20%) — cycle repeats from Fill
    IF   C4 AND X1
    THEN OTU C4  (unlatch)

Rung 12: Y1 INLET VALVE — Auto: Fill phase + no overflow | Manual: X7 | Blocked by Stop+E-Stop
    IF   ((C2 AND NOT X10) OR (X7 AND NOT X6)) AND X4 AND X5
    THEN OTE Y1

Rung 13: Y2 DRAIN PUMP — Auto: Drain phase | Manual: X8 | Blocked by Stop+E-Stop
    IF   (C4 OR (X8 AND NOT X6)) AND X4 AND X5
    THEN OTE Y2

Rung 14: Y3 OVERFLOW ALARM — X10 overflow float (95%) fires alarm regardless of mode
    IF   X10
    THEN OTE Y3

Rung 15: Y4 MIXER MOTOR — Auto: Mix phase | Manual: X9 | Blocked by Stop+E-Stop
    IF   (C3 OR (X9 AND NOT X6)) AND X4 AND X5
    THEN OTE Y4

Rung 16: MODBUS ADDRESS MAP ── Discrete Inputs (scene→master): X1=DI10001 Low Float 20% | X2=DI10002 High Float 85% | X3=DI10003 Start PB | X4=DI10004 Stop N.C. | X5=DI10005 E-Stop N.C. | X6=DI10006 Auto/Manual | X7=DI10007 Inlet PB | X8=DI10008 Drain PB | X9=DI10009 Mixer PB | X10=DI10010 Overflow Float 95% ── Coils (master→scene): Y1=Coil00001 Inlet Valve | Y2=Coil00002 Drain Pump | Y3=Coil00003 Overflow Alarm | Y4=Coil00004 Mixer Motor ── Input Register (scene→master): IR30001=Tank Level ×10 (0–1000 = 0.0–100.0%) — divide by 10 in PLC for display value
    IF   always
    THEN
```


**Address comments**

| Address | Description |
|---|---|
| `X3` | Start PB |
| `C1` | Auto Running |
| `X4` | Stop N.C. |
| `X5` | E-Stop N.C. |
| `X6` | Auto Mode |
| `C2` | Fill Phase |
| `C3` | Mix Phase |
| `C4` | Drain Phase |
| `X2` | High Float 85% |
| `T1` | Mix 15s |
| `X1` | Low Float 20% |
| `X10` | Overflow Float 95% |
| `X7` | Inlet PB Manual |
| `Y1` | Inlet Valve |
| `X8` | Drain PB Manual |
| `Y2` | Drain Pump |
| `Y3` | Overflow Alarm |
| `X9` | Mixer PB Manual |
| `Y4` | Mixer Motor |


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

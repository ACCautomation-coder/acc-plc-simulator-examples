# ACC PLC Simulator Examples

Free ladder logic and Structured Text (IEC 61131-3) example programs for the [ACC PLC Simulator](https://accautomation.ca/simulator/), a free PLC simulator that runs in your browser with 3D machine scenes. No install, no licence.

Each folder has the program files and a README that writes the ladder out as readable rungs, shows the Structured Text version, and links to the full tutorial and video on [accautomation.ca](https://accautomation.ca/).

## Getting started

1. Open the simulator: https://accautomation.ca/simulator/
2. Download a `.json` (ladder) or `.st` (Structured Text) file from a folder below.
3. Ladder: press **LOAD**. Structured Text: switch **Lang** to **ST** and **Import**.
4. Link the 3D scene named in the example, press **RUN**, and test.

Help: [simulator help](https://accautomation.ca/simulator/acc-plc-simulator-help.html) · [3D scene guide](https://accautomation.ca/simulator/acc-scene-help.html) · [AI Program Guide](https://accautomation.ca/simulator/acc-ai-guide.md) (write your own programs with ChatGPT, Claude or Gemini)

## Basics

| Example | Files | Tutorial | Video |
|---|---|---|---|
| [Start Here: Your First PLC Program (Start/Stop Seal-In)](start-here/) | Ladder + ST | Coming Jan 4 | Coming Jan 4 |
| [Motor Starter: Seal-In, N.C. Stop and Warning Horn](motor-starter/) | Ladder + ST | [Read](https://accautomation.ca/motor-starter-ladder-logic-seal-in-warning-horn/) | [Watch](https://youtu.be/ND6TyWtoe64) |
| [PLC Timers: TON vs TOF vs RTO](timers-ton-tof-rto/) | Ladder + ST | [Read](https://accautomation.ca/plc-timers-explained-ton-tof-rto/) | [Watch](https://youtu.be/TL4jVWr_xL4) |
| [PLC Counters: CTU, CTD and CTUD](counters-ctu-ctd-ctud/) | Ladder + ST | [Read](https://accautomation.ca/plc-counters-ctu-ctd-ctud/) | [Watch](https://youtu.be/OYDyXmTduXU) |
| [Rising Edge One-Shot (P and N Contacts)](rising-edge-one-shot/) | Ladder + ST | [Read](https://accautomation.ca/rising-edge-one-shot-ladder-logic-p-n-contacts/) | [Watch](https://youtu.be/E5_GltWCxrw) |
| [PLC System Bits: First Scan and Clock Pulses](system-bits/) | Ladder + ST | [Read](https://accautomation.ca/plc-system-bits-first-scan-clock-pulses/) | [Watch](https://youtu.be/ptSYjU6r3PQ) |
| [PLC Scan Cycle: Why Logic Works One Scan Late](one-scan-late/) | Ladder + ST | Coming Feb 15 | Coming Feb 15 |
| [PLC Interview Question: Last Rung Wins (Same Output in Two Rungs)](interview-last-rung-wins/) | Ladder | Coming Jan 25 | Coming Jan 25 |

## Sequencing

| Example | Files | Tutorial | Video |
|---|---|---|---|
| [PLC Drum Sequencer: Traffic Light](drum-sequencer-traffic-light/) | Ladder + ST | [Read](https://accautomation.ca/plc-drum-sequencer-traffic-light/) | [Watch](https://youtu.be/LTq9LSfb6W4) |
| [Online Edit on a Running PLC](online-edit/) | Ladder | [Read](https://accautomation.ca/plc-online-edit-running-plc/) | [Watch](https://youtu.be/UE3B8dvj8os) |
| [Bottle Reject Tracking with a Bit Shift Register (BSL)](bottle-tracking-bsl/) | Ladder | [Read](https://accautomation.ca/free-plc-simulator-update-online-editing-drum-sequencer/) | [Watch](https://youtu.be/_PJaUYQenfE) |
| [Can ChatGPT Write PLC Ladder Logic? I Tested It on a 3D Conveyor (Ep 1)](chatgpt-conveyor-ep1/) | Ladder + ST | Coming Feb 1 | Coming Feb 1 |
| [Conveyor Shuttle Control (State Machine)](conveyor-shuttle/) | Ladder + ST | Coming Feb 8 | Coming Feb 8 |

## Analog and data

| Example | Files | Tutorial | Video |
|---|---|---|---|
| [Analog Scaling with SCL: 0-4095 to Engineering Units](analog-scaling-scl/) | Ladder + ST | [Read](https://accautomation.ca/plc-analog-scaling-scl/) | [Watch](https://youtu.be/WD8T9xsDfE4) |
| [Pump Dead Band (Hysteresis): Why a Pump Short Cycles](pump-dead-band/) | Ladder + ST | Coming Jan 18 | Coming Jan 18 |
| [Analog Tank Level Control](analog-tank-level/) | Ladder + ST | - | - |
| [PLC Math and Data Types: INT vs DINT vs REAL](math-data-types/) | Ladder | Coming Jan 11 | Coming Jan 11 |
| [Indirect Addressing: Recipe Select with Pointers](indirect-addressing-recipe/) | Ladder + ST | [Read](https://accautomation.ca/plc-indirect-addressing-recipe-pointers/) | [Watch](https://youtu.be/sdn_hbPxxes) |
| [Parts Buffer and Run-Time Service](parts-buffer-runtime/) | Ladder | [Read](https://accautomation.ca/free-plc-simulator-update-online-editing-drum-sequencer/) | [Watch](https://youtu.be/_PJaUYQenfE) |

## Scene programs

| Example | Files | Tutorial | Video |
|---|---|---|---|
| [Conveyor Scene Program](scene-conveyor/) | Ladder | [Read](https://accautomation.ca/plc-programming-tutorial-build-a-conveyor-system-acc-simulator/) | [Watch](https://youtu.be/himbbHHZ6HM) |
| [Tank Fill Station Scene Program](scene-tank-fill-station/) | Ladder | - | - |
| [Traffic Light Intersection Scene Program](scene-traffic-light/) | Ladder | - | - |
| [Palletizer Pick and Place Scene Program](scene-palletizer/) | Ladder | - | - |

## Wiring diagrams

Example files for the free [PLC Wiring Diagram Maker](https://accautomation.ca/wiring-diagram/), which turns an I/O list into draft wiring drawings in your browser.

| Example | Files | Tutorial | Video |
|---|---|---|---|
| [Sorting Conveyor: I/O List to Wiring Drawings](wiring-sorting-conveyor/) | CSV + JSON + PDF | Coming Jan 20 | Coming Jan 20 |

## Connect a real PLC

The [ACC Modbus Bridge](https://github.com/ACCautomation-coder/acc-modbus-bridge) links the simulator's 3D scenes to a real or soft PLC (Click, BRX/Do-more, Productivity and others) over Modbus TCP or RTU.

## More from ACC Automation

- Website and tutorials: https://accautomation.ca/
- PLC Beginners Guide: https://accautomation.ca/programming/plc-beginners-guide/
- YouTube: https://www.youtube.com/@ACCautomation
- Free eBooks: subscribe at https://accautomation.ca/

## Licence

The example programs are free to use, change and share under the MIT licence (see [LICENSE](LICENSE)). They are teaching examples: test any program fully before you use its ideas on real equipment, and keep safety functions such as E-stops in hardware.

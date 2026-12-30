# Wiring Diagram Maker: Sorting Conveyor I/O List to Wiring Drawings

A plain I/O list of 10 inputs and 5 outputs that the free [PLC Wiring Diagram Maker](https://accautomation.ca/wiring-diagram/) turns into six draft wiring sheets. One contact comes out wrong, because of a description in the list. Find it, fix it, and see why it matters.

- 📖 **Full step-by-step tutorial:** coming Jan 20, 2027
- ▶️ **Video:** coming Jan 20, 2027
- 🖥️ **Run it free in your browser:** [PLC Wiring Diagram Maker](https://accautomation.ca/wiring-diagram/), no install and no account

> ⚠️ **These drawings are drafts.** They do not design the emergency stop or safety circuit, and they have not been checked against real hardware. A qualified person must check every sheet against the module manuals and your local electrical code before anything is wired.

## Files

- [`sorting-conveyor-io-list.csv`](sorting-conveyor-io-list.csv): the I/O list. Start here. The mistake is left in on purpose.
- [`sorting-conveyor-wiring-project.json`](sorting-conveyor-wiring-project.json): the finished project, with the mistake fixed (spoiler)
- [`sorting-conveyor-wiring-diagrams.pdf`](sorting-conveyor-wiring-diagrams.pdf): the six finished draft sheets (spoiler)

To download a file, open it and press **Download raw file**.

## How to use the I/O list

The example uses an AutomationDirect CLICK. The steps are the same for the other PLCs in the tool, but the addresses are not.

1. Open the [PLC Wiring Diagram Maker](https://accautomation.ca/wiring-diagram/).
2. Choose **AutomationDirect CLICK**, then model **C0-00DD2-D** (8 DC inputs, 6 sourcing outputs).
3. Press **Upload project** and drop the `.csv` file on the box. It reads 10 inputs and 5 outputs.
4. For the card in position 1, choose **C0-08ND3**. X101 and X102 now show the card's real terminals.
5. Look at the first input sheet. **Which contact is drawn wrong?**

To see the finished version instead, press **Load project** and choose the `.json` file.

## The I/O list

| Address | Tag | Description |
|---|---|---|
| `X001` | Start_PB | Start pushbutton |
| `X002` | Stop_PB | Stop pushbutton N.C. |
| `X003` | Jog_PB | Jog pushbutton |
| `X004` | Motor_OL | Motor OL |
| `X005` | Entry_PE | Entry photo sensor |
| `X006` | Exit_PX | Exit proximity sensor |
| `X007` | Guard_Closed | Guard door switch |
| `X008` | Air_OK | Air pressure switch |
| `X101` | Bin_Full | Reject bin full photo sensor |
| `X102` | Diverter_Home | Diverter home proximity sensor |
| `Y001` | Conveyor_Run | Conveyor motor contactor |
| `Y002` | Diverter_Out | Diverter solenoid valve |
| `Y003` | Run_Light | Green running light |
| `Y004` | Fault_Light | Red fault light |
| `Y005` | Horn | Warning horn |

## The fix

<details>
<summary>Show the answer</summary>

X004, the motor overload, is drawn as a normally **open** contact. The page picks each symbol from the description, and "Motor OL" tells it nothing.

1. In the I/O table, change the description to **Motor overload contact**. The symbol changes to normally closed.
2. Set the field device to **Contact, normally closed**. The amber question mark goes away, because it is no longer a guess.

An overload's fault contact is normally wired closed, so the input is ON while the motor is healthy:

| | Healthy | Overload trips | Wire breaks |
|---|---|---|---|
| **Normally closed** | ON | OFF | OFF: the program sees it |
| **Normally open** | OFF | ON | OFF: looks healthy |

</details>

---

The full explanation, with every sheet read step by step, is in the tutorial: **coming Jan 20, 2027**


*From [ACC Automation](https://accautomation.ca/). Questions? Ask in the comments on the tutorial or the video.*

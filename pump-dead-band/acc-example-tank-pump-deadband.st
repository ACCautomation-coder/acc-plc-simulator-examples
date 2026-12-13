(* TANK PUMP DEAD BAND (HYSTERESIS) - Structured Text                       *)
(* Tank Fill scene, linked as the only scene at offset 0. Simulator v1.133+. *)
(* AX1 = tank level 0-4095 counts (4-20 mA transmitter on a 4-20 mA card).    *)
(* X3 Start PB  X4 Stop PB (N.C.)  X5 E-Stop (N.C.)  X6 Auto  X10 Overflow    *)
(* Y1 Inlet (test inflow)  Y2 Pump  Y3 High level alarm                       *)
(* The scene holds X4, X5 and X6 ON. Press Start X3 to run.                   *)

VAR
    LevelPct   : REAL;            (* 0.0 - 100.0 %                   *)
    Setpoint   : REAL := 50.0;    (* middle of the band, %           *)
    DeadBand   : REAL := 40.0;    (* width of the band, %            *)
    OnLevel    : REAL;            (* pump starts at or above this    *)
    OffLevel   : REAL;            (* pump stops at or below this     *)
    Running    : BOOL;
    PumpCalled : BOOL;
    PumpEdge   : R_TRIG;
    StartEdge  : R_TRIG;
    Starts     : INT := 0;        (* pump starts since the last Start *)
END_VAR

(* Level in percent, the same formula SCL uses *)
LevelPct := INT_TO_REAL(AX1) * 100.0 / 4095.0;

(* Auto run: Start seals in; Stop, E-Stop and Manual drop it *)
Running := (X3 OR Running) AND X4 AND X5 AND X6;

(* Test load: product arrives half a second in every second (SB6).        *)
(* It stands in for an upstream machine. A real pump program has no such line. *)
Y1 := Running AND SB6 AND NOT X10;

(* The bug would be one line:  Y2 := Running AND LevelPct >= Setpoint;    *)
(* The fix: two switching points with a dead band between them.           *)
OnLevel  := Setpoint + DeadBand / 2.0;     (* 70.0 % *)
OffLevel := Setpoint - DeadBand / 2.0;     (* 30.0 % *)

IF Running AND LevelPct >= OnLevel THEN
    PumpCalled := TRUE;
END_IF;
IF LevelPct <= OffLevel OR NOT Running THEN
    PumpCalled := FALSE;
END_IF;
(* Between OffLevel and OnLevel neither IF is true, so PumpCalled keeps its last value. *)

Y2 := PumpCalled;

(* Count pump starts; each press of Start clears the count *)
PumpEdge(CLK := Y2);
StartEdge(CLK := X3);
IF StartEdge.Q THEN
    Starts := 0;
END_IF;
IF PumpEdge.Q THEN
    Starts := Starts + 1;
END_IF;
D[20] := Starts;

(* High level alarm *)
Y3 := LevelPct >= 90.0 OR X10;

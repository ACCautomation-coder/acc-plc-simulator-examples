(* TANK FILL ANALOG SCALING WITH SCL - Structured Text *)
(* Tank Fill scene, simulator v1.133+. AX1 = tank level in counts 0-4095 *)
(* (Analog Map: IR 30001 raw 0-1000 -> 0-4095 counts).                    *)
(* X3 Start PB  X4 Stop PB (N.C.)  X5 E-Stop (N.C.)  X6 Auto/Manual       *)
(* X10 Overflow float  Y1 Inlet valve  Y2 Drain pump  Y3 High alarm  Y4 Mixer *)

VAR
    LevelPct    : REAL;   (* 0.0 - 100.0 % *)
    LevelLitres : INT;    (* 0 - 2000 L    *)
    Running     : BOOL;
    Filling     : BOOL;
    Draining    : BOOL;
END_VAR

(* Same formula the SCL instruction uses:                                 *)
(* Out = OutMin + (In - InMin) * (OutMax - OutMin) / (InMax - InMin)       *)
LevelPct    := 0.0 + (INT_TO_REAL(AX1) - 0.0) * (100.0 - 0.0) / (4095.0 - 0.0);
LevelLitres := REAL_TO_INT(INT_TO_REAL(AX1) * 2000.0 / 4095.0);

(* Auto run: Start seals in; Stop, E-Stop and Manual drop it *)
Running := (X3 OR Running) AND X4 AND X5 AND X6;

(* Drain is latched between 75 % and 25 % - the dead band *)
IF Running AND LevelPct >= 75.0 THEN
    Draining := TRUE;
END_IF;
IF LevelPct <= 25.0 OR NOT Running THEN
    Draining := FALSE;
END_IF;
Filling := Running AND NOT Draining AND LevelPct < 75.0;

(* Outputs *)
Y1 := Filling AND NOT X10;                 (* inlet, blocked by overflow float *)
Y2 := Draining;                            (* drain pump *)
Y4 := Running AND LevelPct > 30.0;         (* mixer only when the blades are covered *)
Y3 := LevelPct >= 90.0 OR X10;             (* high level alarm *)

(* ANALOG TANK LEVEL CONTROL - Structured Text *)
(* AX1 Tank level 0-4095  X2 Stop PB (N.C.)  X3 Service reset *)
(* Y1 Inlet valve  Y3 High alarm  Y4 Service due  AY1 Valve position *)

VAR
    FillCount : CTU;
END_VAR

(* Fill request with 20 % / 85 % dead band; Stop closes the valve *)
IF AX1 < 819 AND X2 THEN
    C101 := TRUE;
END_IF;
IF AX1 > 3481 OR NOT X2 THEN
    C101 := FALSE;
END_IF;

(* Outputs *)
Y1 := C101;
IF C101 THEN
    AY1 := 4095;
ELSE
    AY1 := 0;
END_IF;
Y3 := AX1 >= 3890;

(* Count fill cycles; service due after 5 *)
FillCount(CU := C101, R := X3, PV := 5);
Y4 := FillCount.Q;

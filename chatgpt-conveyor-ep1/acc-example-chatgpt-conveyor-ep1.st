(* CONVEYOR SHUTTLE - 3 COMPLETE ROUND TRIPS *)
(* ACC PLC Simulator - Conveyor Scene *)
(* X1 = Start Pushbutton (N.O.) *)
(* X2 = Stop Pushbutton (N.C. - ON when released) *)
(* X3 = Left Sensor *)
(* X4 = Right Sensor *)
(* Y1 = Conveyor Motor Run *)
(* Y2 = Conveyor Direction (ON = Reverse) *)

VAR
    State       : INT := 0;
    (* 0 = Idle
       1 = Forward
       2 = Right End Wait
       3 = Reverse
       4 = Left End Wait
       5 = Complete - 3 Trips *)

    TripCount   : INT := 0;
    (* Completed round trips *)

    StartEdge   : R_TRIG;
    RightTimer  : TON;
    LeftTimer   : TON;
END_VAR

(* ------------------------------------------------ *)
(* 1. START BUTTON - RISING EDGE DETECTION           *)
(* ------------------------------------------------ *)

StartEdge(CLK := X1);

(* ------------------------------------------------ *)
(* 2. TIMERS - BOTH CALLED EVERY SCAN                *)
(* ------------------------------------------------ *)

RightTimer(IN := (State = 2), PT := T#2s);
LeftTimer(IN := (State = 4), PT := T#2s);

(* ------------------------------------------------ *)
(* 3. STOP HAS PRIORITY                              *)
(* ------------------------------------------------ *)

IF NOT X2 THEN
    State := 0;
    TripCount := 0;

ELSIF StartEdge.Q AND (State = 0 OR State = 5) THEN
    (* Start or restart after completion *)
    TripCount := 0;
    State := 1;

ELSE

    (* --------------------------------------------- *)
    (* 4. SEQUENCE CONTROL                            *)
    (* --------------------------------------------- *)

    CASE State OF

        0:
            (* IDLE - Wait for Start *)
            State := 0;

        1:
            (* FORWARD - Travel to right sensor *)
            IF X4 THEN
                State := 2;
            END_IF;

        2:
            (* RIGHT END - Wait 2 seconds *)
            IF RightTimer.Q THEN
                State := 3;
            END_IF;

        3:
            (* REVERSE - Travel to left sensor *)
            IF X3 THEN
                State := 4;
            END_IF;

        4:
            (* LEFT END - Wait 2 seconds *)
            IF LeftTimer.Q THEN

                (* Count one completed round trip *)
                TripCount := TripCount + 1;

                IF TripCount >= 3 THEN
                    (* Three trips completed *)
                    State := 5;
                ELSE
                    (* Start next forward trip *)
                    State := 1;
                END_IF;

            END_IF;

        5:
            (* COMPLETE - Conveyor stopped *)
            State := 5;

        ELSE
            (* Invalid state - return to idle *)
            State := 0;

    END_CASE;

END_IF;

(* ------------------------------------------------ *)
(* 5. OUTPUT CONTROL                                 *)
(* ------------------------------------------------ *)

(* Conveyor runs during forward and reverse travel *)
Y1 := (State = 1) OR (State = 3);

(* Direction ON only during reverse travel *)
Y2 := (State = 3);

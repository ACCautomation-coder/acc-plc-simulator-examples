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

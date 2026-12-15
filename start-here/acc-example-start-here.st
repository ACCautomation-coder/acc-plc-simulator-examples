(* Start Here: Your First PLC Program — Control Panel scene
   X1 = Start (N.O.)   X2 = Stop (N.C., TRUE when not pressed)
   Y1 = Motor Run light
   Start turns Y1 on, Y1 holds itself on (seal-in), Stop turns it off. *)

(* Seal-in — Start OR the light itself, AND Stop not pressed *)
Y1 := (X1 OR Y1) AND X2;

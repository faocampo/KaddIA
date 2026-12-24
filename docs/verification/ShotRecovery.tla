---- MODULE ShotRecovery ----
EXTENDS Naturals
VARIABLES pending, origin, saved, distance, visible
vars == <<pending, origin, saved, distance, visible>>
Init == /\ pending = FALSE /\ origin = FALSE /\ saved = 0
        /\ distance = "none" /\ visible = "ready"
Begin == /\ visible = "ready" /\ ~pending /\ saved = 0
         /\ pending' = TRUE /\ visible' = "waiting"
         /\ UNCHANGED <<origin, saved, distance>>
Origin == /\ pending /\ ~origin /\ visible = "waiting"
          /\ origin' = TRUE /\ UNCHANGED <<pending, saved, distance, visible>>
Complete(gps) == /\ pending /\ visible = "waiting"
                 /\ distance' = IF origin /\ gps THEN "measured" ELSE "none"
                 /\ saved' = saved + 1 /\ pending' = FALSE /\ origin' = FALSE
                 /\ UNCHANGED visible
Recover == /\ visible' = IF pending THEN "waiting" ELSE IF saved > 0 THEN "saved" ELSE "ready"
           /\ UNCHANGED <<pending, origin, saved, distance>>
RetryCompleted == /\ saved = 1 /\ visible = "waiting"
                  /\ visible' = "saved" /\ UNCHANGED <<pending, origin, saved, distance>>
Next == Begin \/ Origin \/ Complete(TRUE) \/ Complete(FALSE) \/ Recover \/ RetryCompleted
ExactlyOnce == saved <= 1 /\ (saved = 1 => ~pending)
MissingNotZero == distance \in {"none", "measured"} /\ (distance = "measured" => saved = 1)
NoLostPending == visible = "ready" => ~pending
====

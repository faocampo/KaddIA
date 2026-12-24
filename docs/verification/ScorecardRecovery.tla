---- MODULE ScorecardRecovery ----
EXTENDS Naturals
CONSTANT LastHole
VARIABLES current, closed, putts, pending, done
holes == 1..LastHole
vars == <<current, closed, putts, pending, done>>
Init == /\ current = 1 /\ closed = {}
        /\ putts = [h \in holes |-> 0]
        /\ pending = FALSE /\ done = FALSE
SetPutts(h,n) == /\ h <= current
                 /\ putts' = [putts EXCEPT ![h] = n]
                 /\ UNCHANGED <<current, closed, pending, done>>
Start == /\ ~done /\ ~pending /\ pending' = TRUE
         /\ UNCHANGED <<current, closed, putts, done>>
Save == /\ pending /\ pending' = FALSE
        /\ UNCHANGED <<current, closed, putts, done>>
Close(h) == /\ h = current /\ ~done /\ ~pending
            /\ closed' = closed \cup {h}
            /\ done' = (h = LastHole)
            /\ current' = IF done' THEN h ELSE h+1
            /\ UNCHANGED <<putts, pending>>
RetryClose(h) == /\ h \in closed /\ UNCHANGED vars
Recover == UNCHANGED vars
Next == \/ \E h \in holes: Close(h) \/ RetryClose(h) \/ (\E n \in 0..2: SetPutts(h,n))
        \/ Start \/ Save \/ Recover
NoSkippedHoles == closed = (IF done THEN holes ELSE 1..(current-1))
NoPuttsForFutureHoles == \A h \in holes: h > current => putts[h] = 0
NoPendingOnFinalCard == done => (~pending /\ current = LastHole)
====

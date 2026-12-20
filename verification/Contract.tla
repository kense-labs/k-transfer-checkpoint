---- MODULE Contract ----
\* sync: 697eb03a2dccc3dfb7e63e4813767cf8d367bddc
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@697eb03
\* anchor accepted: verification/model.k:5@697eb03
\* anchor post: verification/model.k:5@697eb03
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,5,7}
Observed == {1,5,7}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@697eb03
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====

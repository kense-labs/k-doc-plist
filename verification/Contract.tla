---- MODULE Contract ----
\* sync: dc711dcc1170d9fa2f77802cd536418eab567ba9
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@dc711dc
\* anchor accepted: verification/model.k:5@dc711dc
\* anchor post: verification/model.k:5@dc711dc
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,12,20,25}
Observed == {4,12,20,25}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@dc711dc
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

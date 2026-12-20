---- MODULE Contract ----
\* sync: 97f471ce2f99328aa7ab8c311fafec86f5907b25
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@97f471c
\* anchor accepted: verification/model.k:5@97f471c
\* anchor post: verification/model.k:5@97f471c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,4,11}
Observed == {1,2,4,11}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@97f471c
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

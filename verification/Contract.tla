---- MODULE Contract ----
\* sync: ca5aaea8c149f35f0cd7f1d74f8ce554e81c7f32
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ca5aaea
\* anchor accepted: verification/model.k:5@ca5aaea
\* anchor post: verification/model.k:5@ca5aaea
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {10}
Observed == {10}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ca5aaea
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

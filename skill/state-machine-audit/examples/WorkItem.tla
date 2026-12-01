---------------------------- MODULE WorkItem ----------------------------
(* One unit of work in an agent pipeline: built in a local checkout,      *)
(* pushed, reviewed, then merged or cut; a sweeper deletes cut checkouts. *)
(*                                                                         *)
(* Two real bug classes are switchable, so TLC can show each one:         *)
(*   FIX_SWEEP = FALSE  the sweeper checks "is it pushed?" and deletes     *)
(*                      later, so a commit landing in between is lost.     *)
(*   FIX_RETRY = FALSE  a reviewer that crashes leaves the review stuck:   *)
(*                      nothing ever retries it.                           *)
EXTENDS Naturals

CONSTANTS FIX_SWEEP, FIX_RETRY, MaxCommits

VARIABLES state,       \* where the work stands
          localTip,    \* commits made in the local checkout
          remoteTip,   \* commits safely pushed
          localExists, \* the checkout is still on disk
          checked,     \* the sweeper has judged the checkout safe to delete
          reviewer     \* "none", "alive" or "dead"

vars == <<state, localTip, remoteTip, localExists, checked, reviewer>>

TypeOK ==
    /\ state \in {"building", "review", "merged", "cut"}
    /\ localTip \in 0..MaxCommits /\ remoteTip \in 0..MaxCommits
    /\ localExists \in BOOLEAN /\ checked \in BOOLEAN
    /\ reviewer \in {"none", "alive", "dead"}

Init ==
    /\ state = "building" /\ localTip = 0 /\ remoteTip = 0
    /\ localExists = TRUE /\ checked = FALSE /\ reviewer = "none"

(* A builder commits. After a cut, a builder nobody stopped may still write. *)
Commit ==
    /\ localExists /\ state \in {"building", "cut"} /\ localTip < MaxCommits
    /\ localTip' = localTip + 1
    /\ UNCHANGED <<state, remoteTip, localExists, checked, reviewer>>

Push ==
    /\ localExists /\ remoteTip < localTip
    /\ remoteTip' = localTip
    /\ UNCHANGED <<state, localTip, localExists, checked, reviewer>>

Submit ==
    /\ state = "building" /\ localTip > 0 /\ remoteTip = localTip
    /\ state' = "review" /\ reviewer' = "alive"
    /\ UNCHANGED <<localTip, remoteTip, localExists, checked>>

Approve ==
    /\ state = "review" /\ reviewer = "alive"
    /\ state' = "merged" /\ reviewer' = "none"
    /\ UNCHANGED <<localTip, remoteTip, localExists, checked>>

ReviewerCrashes ==
    /\ state = "review" /\ reviewer = "alive"
    /\ reviewer' = "dead"
    /\ UNCHANGED <<state, localTip, remoteTip, localExists, checked>>

RetryReview ==
    /\ FIX_RETRY /\ state = "review" /\ reviewer = "dead"
    /\ reviewer' = "alive"
    /\ UNCHANGED <<state, localTip, remoteTip, localExists, checked>>

Cut ==
    /\ state \in {"building", "review"}
    /\ state' = "cut" /\ reviewer' = "none"
    /\ UNCHANGED <<localTip, remoteTip, localExists, checked>>

SweepCheck ==
    /\ state = "cut" /\ localExists /\ ~checked /\ remoteTip = localTip
    /\ checked' = TRUE
    /\ UNCHANGED <<state, localTip, remoteTip, localExists, reviewer>>

(* The fix: look again at the moment of deleting, not only before. *)
SweepDelete ==
    /\ checked /\ localExists
    /\ (FIX_SWEEP => remoteTip = localTip)
    /\ localExists' = FALSE
    /\ UNCHANGED <<state, localTip, remoteTip, checked, reviewer>>

Next == Commit \/ Push \/ Submit \/ Approve \/ ReviewerCrashes
        \/ RetryReview \/ Cut \/ SweepCheck \/ SweepDelete

(* The system keeps trying: a retry that stays possible happens, and a     *)
(* review that keeps coming alive eventually gets its approval.            *)
Spec == Init /\ [][Next]_vars /\ WF_vars(RetryReview) /\ SF_vars(Approve)

-----------------------------------------------------------------------------
(* The rules that must always hold *)

NoLostWork == localExists \/ remoteTip = localTip       \* never delete the only copy
CutIsFinal == [][state = "cut" => state' = "cut"]_state  \* a cut item never restarts
ReviewEnds == (state = "review") ~> (state \in {"merged", "cut"})  \* every review ends
=============================================================================

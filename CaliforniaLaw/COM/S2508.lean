/-!
# Commercial Code § 2508

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Where any tender or delivery by the seller is rejected because nonconforming and the time for performance has not yet expired, the seller may seasonably notify the buyer of his intention to cure and may then within the contract time make a conforming delivery.

**P02** (2) Where the buyer rejects a nonconforming tender which the seller had reasonable grounds to believe would be acceptable with or without money allowance the seller may if he seasonally notifies the buyer have a further reasonable time to substitute a conforming tender.
-/

/-!
## Choices made where the text is open

- P02 reads "seasonally notifies"; I took it as the typo for "seasonably" in P01 and used the same notice field.
- "Seasonably" and "reasonable grounds" are questions of fact for a court; the header supplies them as yes/no.
- P02 is applied whether or not the contract time has expired; the text puts no time limit on it.
- Whether the buyer's rejection must itself be rightful is not stated; any rejection for nonconformity counts.
- Whether subsection (2) further reasonable time applies when the contract time has not yet expired (words of (2) do not mention expiry).
-/

/-!
## Points a checker marked as unclear or missing

- P01 — the requirement that the cure delivery be made 'within the contract time' is not checked; the function only answers whether the cure right exists (as documented).
- P02 — the further reasonable time is granted whether or not the contract time has expired. The text sets no such condition, so this is faithful.
-/

namespace CaliforniaLaw.COM.S2508

/-- Facts about a seller's right to cure a rejected tender (COM 2508). -/
structure Case where
  /-- P01, P02: the buyer rejected a tender or delivery because it was nonconforming. -/
  rejectedAsNonconforming : Bool := false
  /-- P01: the time for performance under the contract has already expired. -/
  timeForPerformanceExpired : Bool := false
  /-- P01, P02: the seller seasonably notified the buyer of intention to cure. -/
  sellerSeasonablyNotified : Bool := false
  /-- P02: the seller had reasonable grounds to believe the tender would be acceptable, with or without money allowance. -/
  reasonableGroundsToExpectAcceptance : Bool := false
  deriving DecidableEq, Repr

/-- True if the seller may make a conforming delivery within the contract time (P01). Does not cover whether the cure is in fact conforming. -/
-- "(1) Where any tender or delivery by the seller is rejected because nonconforming and the time for
-- performance has not yet expired, the seller may seasonably notify the buyer of his intention to cure
-- and may then within the contract time make a conforming delivery."
def mayCureWithinContractTime (c : Case) : Bool :=
  c.rejectedAsNonconforming && !c.timeForPerformanceExpired && c.sellerSeasonablyNotified

/-- True if the seller gets a further reasonable time to substitute a conforming tender (P02). Does not say how long that time is. -/
-- "(2) Where the buyer rejects a nonconforming tender which the seller had reasonable grounds to
-- believe would be acceptable with or without money allowance the seller may if he seasonally [sic]
-- notifies the buyer have a further reasonable time to substitute a conforming tender."
def hasFurtherReasonableTime (c : Case) : Bool :=
  c.rejectedAsNonconforming && c.reasonableGroundsToExpectAcceptance && c.sellerSeasonablyNotified

#guard mayCureWithinContractTime { rejectedAsNonconforming := true, sellerSeasonablyNotified := true } = true
#guard mayCureWithinContractTime { rejectedAsNonconforming := true, sellerSeasonablyNotified := true, timeForPerformanceExpired := true } = false
#guard mayCureWithinContractTime { rejectedAsNonconforming := true } = false
#guard mayCureWithinContractTime { sellerSeasonablyNotified := true } = false
#guard mayCureWithinContractTime {} = false
#guard hasFurtherReasonableTime { rejectedAsNonconforming := true, reasonableGroundsToExpectAcceptance := true, sellerSeasonablyNotified := true } = true
#guard hasFurtherReasonableTime { rejectedAsNonconforming := true, reasonableGroundsToExpectAcceptance := true, sellerSeasonablyNotified := true, timeForPerformanceExpired := true } = true
#guard hasFurtherReasonableTime { rejectedAsNonconforming := true, reasonableGroundsToExpectAcceptance := false, sellerSeasonablyNotified := true } = false
#guard hasFurtherReasonableTime { rejectedAsNonconforming := true, reasonableGroundsToExpectAcceptance := true } = false
#guard hasFurtherReasonableTime { reasonableGroundsToExpectAcceptance := true, sellerSeasonablyNotified := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cure within time (P01): all conditions of (1)
#guard (mayCureWithinContractTime {rejectedAsNonconforming := true, timeForPerformanceExpired := false, sellerSeasonablyNotified := true} == true)

-- time expired (P01): time has expired
#guard (mayCureWithinContractTime {rejectedAsNonconforming := true, timeForPerformanceExpired := true, sellerSeasonablyNotified := true} == false)

-- no notice (P01): may then cure only after notice
#guard (mayCureWithinContractTime {rejectedAsNonconforming := true, timeForPerformanceExpired := false, sellerSeasonablyNotified := false} == false)

-- not rejected (P01): requires rejection as nonconforming
#guard (mayCureWithinContractTime {rejectedAsNonconforming := false, timeForPerformanceExpired := false, sellerSeasonablyNotified := true} == false)

-- cure within time with reasonable grounds (P01): grounds irrelevant to (1)
#guard (mayCureWithinContractTime {rejectedAsNonconforming := true, sellerSeasonablyNotified := true, reasonableGroundsToExpectAcceptance := true} == true)

-- further time after expiry (P02): (2) conditions met
#guard (hasFurtherReasonableTime {rejectedAsNonconforming := true, timeForPerformanceExpired := true, sellerSeasonablyNotified := true, reasonableGroundsToExpectAcceptance := true} == true)

-- no reasonable grounds (P02): requires reasonable grounds
#guard (hasFurtherReasonableTime {rejectedAsNonconforming := true, timeForPerformanceExpired := true, sellerSeasonablyNotified := true, reasonableGroundsToExpectAcceptance := false} == false)

-- no notice for further time (P02): if he seasonably notifies
#guard (hasFurtherReasonableTime {rejectedAsNonconforming := true, timeForPerformanceExpired := true, sellerSeasonablyNotified := false, reasonableGroundsToExpectAcceptance := true} == false)

-- no rejection (P02): requires rejection
#guard (hasFurtherReasonableTime {rejectedAsNonconforming := false, timeForPerformanceExpired := true, sellerSeasonablyNotified := true, reasonableGroundsToExpectAcceptance := true} == false)

-- expired with grounds: no (1) cure (P01 P02): (1) needs time not expired
#guard (mayCureWithinContractTime {rejectedAsNonconforming := true, timeForPerformanceExpired := true, sellerSeasonablyNotified := true, reasonableGroundsToExpectAcceptance := true} == false)

-- nothing happened (P01): no rejection
#guard (mayCureWithinContractTime {} == false)

-- nothing happened (2) (P02): no rejection
#guard (hasFurtherReasonableTime {} == false)

end CaliforniaLaw.COM.S2508

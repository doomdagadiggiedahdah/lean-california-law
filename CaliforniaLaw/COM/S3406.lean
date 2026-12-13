/-!
# Commercial Code § 3406

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A person whose failure to exercise ordinary care contributes to an alteration of an instrument or to the making of a forged signature on an instrument is precluded from asserting the alteration or the forgery against a person who, in good faith, pays the instrument or takes it for value or for collection.

**P02** (b) Under subdivision (a), if the person asserting the preclusion fails to exercise ordinary care in paying or taking the instrument and that failure contributes to loss, the
loss is allocated between the person precluded and the person asserting the preclusion according to the extent to which the failure of each to exercise ordinary care contributed to the loss.

**P03** (c) Under subdivision (a), the burden of proving failure to exercise ordinary care is on the person asserting the preclusion.

**P04** Under subdivision (b), the burden of proving failure to exercise ordinary care is on the person precluded.
-/

/-!
## Choices made where the text is open

- Does "in good faith" in P01 apply to paying, to taking for value, and to taking for collection alike? I apply it to all of them.
- If the burden of proof is not met by the asserting party, I treat the person as not precluded. Please confirm that the burden affects the outcome this way.
- If the asserting party's failure is not proved by the person precluded, I treat the person as bearing the whole loss. Please confirm.
- How to split the loss when both contribution weights are zero: the section is silent, and the answer given follows only the header's stated fallback.
- Whether a precluded person whose own failure contributed nothing to the loss (personContribution 0) bears nothing, given that preclusion still applies.
-/

/-!
## Points a checker marked as unclear or missing

- when both contribution weights are 0 the precluded person bears the whole loss; the words give no rule for that degenerate case.
- proportional split rounds the precluded person's share down to whole cents.
-/

namespace CaliforniaLaw.COM.S3406

/-- A dispute over an altered or forged instrument between a person whose lack of care may preclude them (the "person") and a person who paid or took the instrument (the "asserting party"). -/
structure Case where
  /-- The person failed to exercise ordinary care (P01). -/
  personFailedOrdinaryCare : Bool := false
  /-- The person's failure contributed to an alteration of the instrument or to the making of a forged signature on it (P01). -/
  failureContributedToAlterationOrForgery : Bool := false
  /-- The asserting party paid the instrument or took it for value or for collection (P01). -/
  assertingPartyPaidOrTook : Bool := false
  /-- The asserting party paid or took the instrument in good faith (P01). -/
  assertingPartyGoodFaith : Bool := false
  /-- The asserting party proved the person's failure to exercise ordinary care; the burden is on the asserting party for preclusion (P03). -/
  personFailureProvedByAssertingParty : Bool := false
  /-- The asserting party failed to exercise ordinary care in paying or taking the instrument (P02). -/
  assertingPartyFailedOrdinaryCare : Bool := false
  /-- The asserting party's failure contributed to the loss (P02). -/
  assertingFailureContributedToLoss : Bool := false
  /-- The person precluded proved the asserting party's failure to exercise ordinary care; the burden is on the person precluded for allocation (P04). -/
  assertingFailureProvedByPerson : Bool := false
  /-- Total loss in cents (P02). -/
  lossCents : Nat := 0
  /-- Extent to which the person's failure of care contributed to the loss, as a relative weight on a scale shared with assertingPartyContribution (for example percent) (P02). -/
  personContribution : Nat := 0
  /-- Extent to which the asserting party's failure of care contributed to the loss, same scale as personContribution (P02). -/
  assertingPartyContribution : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if the person is precluded from asserting the alteration or forgery against the asserting party (P01, P03); else 0. Does NOT cover loss allocation. -/
-- P01: "A person whose failure to exercise ordinary care contributes to an alteration ... or to the
-- making of a forged signature ... is precluded from asserting the alteration or the forgery
-- against a person who, in good faith, pays the instrument or takes it for value or for collection."
-- P03: "the burden of proving failure to exercise ordinary care is on the person asserting the
-- preclusion."
def personPrecluded (c : Case) : Nat :=
  if c.personFailedOrdinaryCare && c.failureContributedToAlterationOrForgery
     && c.assertingPartyPaidOrTook && c.assertingPartyGoodFaith
     && c.personFailureProvedByAssertingParty then 1 else 0

/-- Cents of the loss borne by the precluded person (P02). If the person is not precluded, 0. If precluded and the asserting party's failure is proved and contributed to loss, the loss is split in proportion to the two contributions (rounded down to whole cents; if both contributions are 0 the person bears the whole loss). If precluded otherwise, the person bears the whole loss. Does NOT cover costs or interest. -/
-- P02: "if the person asserting the preclusion fails to exercise ordinary care in paying or taking
-- the instrument and that failure contributes to loss, the loss is allocated ... according to the
-- extent to which the failure of each to exercise ordinary care contributed to the loss."
-- P04: "the burden of proving failure to exercise ordinary care is on the person precluded."
def personLossShareCents (c : Case) : Nat :=
  if personPrecluded c = 0 then 0
  else if c.assertingPartyFailedOrdinaryCare && c.assertingFailureContributedToLoss
          && c.assertingFailureProvedByPerson then
    (if c.personContribution + c.assertingPartyContribution = 0 then c.lossCents
     else c.lossCents * c.personContribution
            / (c.personContribution + c.assertingPartyContribution))
  else c.lossCents

def pre : Case :=
  { personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true,
    assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true,
    personFailureProvedByAssertingParty := true, lossCents := 10000 }

def alloc : Case :=
  { pre with
    assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true,
    assertingFailureProvedByPerson := true, personContribution := 60, assertingPartyContribution := 40 }

#guard personPrecluded pre = 1
#guard personPrecluded { pre with personFailedOrdinaryCare := false } = 0
#guard personPrecluded { pre with failureContributedToAlterationOrForgery := false } = 0
#guard personPrecluded { pre with assertingPartyPaidOrTook := false } = 0
#guard personPrecluded { pre with assertingPartyGoodFaith := false } = 0
#guard personPrecluded { pre with personFailureProvedByAssertingParty := false } = 0
#guard personLossShareCents pre = 10000
#guard personLossShareCents { pre with personFailedOrdinaryCare := false } = 0
#guard personLossShareCents alloc = 6000
#guard personLossShareCents { alloc with assertingFailureProvedByPerson := false } = 10000
#guard personLossShareCents { alloc with assertingFailureContributedToLoss := false } = 10000
#guard personLossShareCents { alloc with personContribution := 0, assertingPartyContribution := 0 } = 10000
#guard personLossShareCents { alloc with lossCents := 100, personContribution := 1, assertingPartyContribution := 2 } = 33
#guard personLossShareCents { alloc with personContribution := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- precluded, all conditions (P01 P03): (a) with burden met
#guard (personPrecluded {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true} == 1)

-- failure not proved (P03): burden on person asserting preclusion
#guard (personPrecluded {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := false} == 0)

-- no good faith (P01): only against good-faith payer/taker
#guard (personPrecluded {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := false, personFailureProvedByAssertingParty := true} == 0)

-- not paid or taken (P01): must pay or take for value or collection
#guard (personPrecluded {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := false, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true} == 0)

-- failure did not contribute (P01): failure must contribute to alteration or forgery
#guard (personPrecluded {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := false, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true} == 0)

-- no failure of care (P01): no failure to exercise ordinary care
#guard (personPrecluded {personFailedOrdinaryCare := false, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true} == 0)

-- precluded, asserting party careful: whole loss (P01 P02): no allocation without asserting party's failure
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, lossCents := 10000, personContribution := 60, assertingPartyContribution := 40} == 10000)

-- allocation 60/40 (P02 P04): 10000*60/100 = 6000
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true, assertingFailureProvedByPerson := true, lossCents := 10000, personContribution := 60, assertingPartyContribution := 40} == 6000)

-- allocation 1/2 rounds down (P02 P04): 1000/3 = 333.33, floor 333
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true, assertingFailureProvedByPerson := true, lossCents := 1000, personContribution := 1, assertingPartyContribution := 2} == 333)

-- allocation 50/50 odd loss (P02 P04): 5000.5 floors to 5000
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true, assertingFailureProvedByPerson := true, lossCents := 10001, personContribution := 50, assertingPartyContribution := 50} == 5000)

-- asserting failure not proved by person (P02 P04): burden on person precluded not met
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true, assertingFailureProvedByPerson := false, lossCents := 10000, personContribution := 60, assertingPartyContribution := 40} == 10000)

-- asserting failure did not contribute (P02): failure must contribute to loss
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := false, assertingFailureProvedByPerson := true, lossCents := 10000, personContribution := 60, assertingPartyContribution := 40} == 10000)

-- not precluded: no share (P02 P03): person not precluded
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := false, lossCents := 10000} == 0)

-- both contributions zero (P02): stated fallback: whole loss
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true, assertingFailureProvedByPerson := true, lossCents := 1000, personContribution := 0, assertingPartyContribution := 0} == 1000)

-- person contribution zero (P02): 1000*0/50 = 0
#guard (personLossShareCents {personFailedOrdinaryCare := true, failureContributedToAlterationOrForgery := true, assertingPartyPaidOrTook := true, assertingPartyGoodFaith := true, personFailureProvedByAssertingParty := true, assertingPartyFailedOrdinaryCare := true, assertingFailureContributedToLoss := true, assertingFailureProvedByPerson := true, lossCents := 1000, personContribution := 0, assertingPartyContribution := 50} == 0)

end CaliforniaLaw.COM.S3406

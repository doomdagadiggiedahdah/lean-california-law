/-!
# Commercial Code § 3605

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) In this section, the term “indorser” includes a drawer having the obligation described in subdivision (d) of Section 3414.

**P02** (b) Discharge, under Section 3604, of the obligation of a party to pay an instrument does not discharge the obligation of an indorser or accommodation party having a right of recourse against the discharged party.

**P03** (c) If a person entitled to enforce an instrument agrees, with or without
consideration, to an extension of the due date of the obligation of a party to pay the instrument, the extension discharges an indorser or accommodation party having a right of recourse against the party whose obligation is extended to the extent the indorser or accommodation party proves that the extension caused loss to the indorser or accommodation party with respect to the right of recourse.

**P04** (d) If a person entitled to enforce an instrument agrees, with or without consideration, to a material modification of the obligation of a party other than an extension of the due date, the modification discharges the obligation of an indorser or accommodation party having a right of recourse against the person whose obligation is modified to the extent the modification causes loss to the indorser or accommodation party with respect to the right of recourse.

**P05** The loss suffered by the indorser or accommodation party as a result of the modification is
equal to the amount of the right of recourse unless the person enforcing the instrument proves that no loss was caused by the modification or that the loss caused by the modification was an amount less than the amount of the right of recourse.

**P06** (e) If the obligation of a party to pay an instrument is secured by an interest in collateral and a person entitled to enforce the instrument impairs the value of the interest in collateral, the obligation of an indorser or accommodation party having a right of recourse against the obligor is discharged to the extent of the impairment.

**P07** The value of an interest in collateral is impaired to the extent (1) the value of the interest is reduced to an amount less than the amount of the right of recourse of the party asserting discharge, or (2) the reduction in value of the interest causes an increase in the amount by which the amount of the right of recourse exceeds the value of the interest.

**P08** The burden of
proving impairment is on the party asserting discharge.

**P09** (f) If the obligation of a party is secured by an interest in collateral not provided by an accommodation party and a person entitled to enforce the instrument impairs the value of the interest in collateral, the obligation of any party who is jointly and severally liable with respect to the secured obligation is discharged to the extent the impairment causes the party asserting discharge to pay more than that party would have been obliged to pay, taking into account rights of contribution, if impairment had not occurred.

**P10** If the party asserting discharge is an accommodation party not entitled to discharge under subdivision (e), the party is deemed to have a right to contribution based on joint and several liability rather than a right to reimbursement.

**P11** The burden of proving impairment is on the party asserting discharge.

**P12** (g) Under subdivision (e) or (f), impairing value of an interest in collateral includes (1) failure to obtain or maintain perfection or recordation of the interest in collateral, (2) release of collateral without substitution of collateral of equal value, (3) failure to perform a duty to preserve the value of collateral owed, under Division 9 (commencing with Section 9101) or other law, to a debtor or surety or other person secondarily liable, or (4) failure to comply with applicable law in disposing of collateral.

**P13** (h) An accommodation party is not discharged under subdivision (c), (d), or (e) unless the person entitled to enforce the instrument knows of the accommodation or has notice under subdivision (c) of Section 3419 that the instrument was signed for accommodation.

**P14** (i) A party is not discharged under this section if (1) the party asserting discharge consents to
the event or conduct that is the basis of the discharge, or (2) the instrument or a separate agreement of the party provides for waiver of discharge under this section either specifically or by general language indicating that parties waive defenses based on suretyship or impairment of collateral.
-/

/-!
## Choices made where the text is open

- Subd. (c) discharges "to the extent ... loss"; I cap the discharged amount at the right of recourse (loss beyond recourse is not counted). Is that right?
- Subd. (h) lists only (c), (d), (e); I did not apply the accommodation-party knowledge condition to (f) or (b). Confirm.
- Under (d)/P05, if the enforcer proves a lesser loss I use the lesser of that figure and the recourse amount; "some 0" means proved no loss.
- Subd. (e) impairment: I read limbs (1) and (2) as one figure, namely (recourse minus value after) minus (recourse minus value before), floored at 0.
- For (f), I take extraPaymentCents as already computed (including the P10 deeming of a contribution right); the section's text does not give a formula.
- Header gap: no field for whether a party is an indorser, a drawer under 3414(d), or a mere accommodation party; the Case assumes the claimant is a party who qualifies.
- Header gap: no field for whether the extension/modification was agreed by the person entitled to enforce, or for whether it is "material"; the event kind is assumed to carry this.
- Extension (c): whether the proved loss is capped at the amount of the right of recourse when the proved loss exceeds it.
- Modification (d)/(P05): what happens if the enforcer "proves" a loss equal to or larger than the right of recourse.
- Collateral (e): whether the amount discharged is limited further when the claimant's discharge is also capped by some other amount not given in the section.
-/

/-!
## Points a checker marked as unclear or missing

- P07 limb (1) could be read as recourse minus value-after even when value-before was already below recourse; the code uses the increase in shortfall for both limbs, which is a fair reading.
- P03 caps the proved extension loss at the recourse amount; the words say loss 'with respect to the right of recourse', which supports the cap.
- P04 requires a 'material' modification; Case has no materiality fact, so an immaterial modification coded as materialModification would wrongly discharge.
- P09 applies only to collateral 'not provided by an accommodation party'; there is no field for who provided the collateral, so jointCollateralImpairment discharges even when an accommodation party provided it.
- P09 limits (f) to parties 'jointly and severally liable with respect to the secured obligation'; this is not a field.
- P02-P06 require a 'right of recourse against' the affected party; there is no Bool for its existence, and only recourseCents = 0 stands in for it.
-/

namespace CaliforniaLaw.COM.S3605

/-- The kind of event or conduct by the person entitled to enforce the instrument (P02-P06, P09). -/
inductive Event where
  /-- Another party's obligation was discharged under Section 3604 (P02, subd. (b)). -/
  | obligorDischarged
  /-- Agreed extension of the due date of a party's obligation (P03, subd. (c)). -/
  | extension
  /-- Agreed material modification other than an extension of due date (P04-P05, subd. (d)). -/
  | materialModification
  /-- Impairment of collateral securing the obligation (P06-P07, P12, subd. (e) and (g)). -/
  | collateralImpairment
  /-- Impairment of collateral not provided by an accommodation party, asserted by a jointly and severally liable party (P09-P11, subd. (f)). -/
  | jointCollateralImpairment
  /-- No event relevant to this section. -/
  | noEvent
  deriving DecidableEq, Repr

/-- Facts about one claim of discharge by one indorser or accommodation party (or, for subd. (f), a jointly and severally liable party). -/
structure Case where
  /-- Which event is the basis of the claimed discharge (P02-P09). -/
  event : Event := .noEvent
  /-- True if the party asserting discharge is an accommodation party (P13). -/
  isAccommodationParty : Bool := false
  /-- Amount of the party's right of recourse against the affected party, in cents (P05, P07). -/
  recourseCents : Nat := 0
  /-- For extension: loss to the claimant caused by the extension that the claimant proved, in cents (P03). Claimant bears the burden. -/
  provedExtensionLossCents : Nat := 0
  /-- For material modification: the loss that the person enforcing the instrument proved was actually caused, in cents, if it proved a loss less than the recourse amount; none if it proved nothing (P05). -/
  enforcerProvedLossCents : Option Nat := none
  /-- For collateral impairment under (e): the value of the interest in collateral after the impairment, in cents (P07). -/
  collateralValueAfterCents : Nat := 0
  /-- For collateral impairment under (e): the value of the collateral before the impairment, in cents (P07). -/
  collateralValueBeforeCents : Nat := 0
  /-- True if the claimant proved the impairment of collateral (burden on claimant) (P08, P11). -/
  impairmentProved : Bool := false
  /-- For subd. (f): extra amount in cents the claimant must pay because of the impairment, compared to what it would have owed had no impairment occurred, taking contribution rights into account (P09). -/
  extraPaymentCents : Nat := 0
  /-- True if the person entitled to enforce the instrument knows of the accommodation or has notice under Section 3419(c) (P13). Matters only for accommodation parties under (c), (d), (e). -/
  enforcerKnowsOfAccommodation : Bool := false
  /-- True if the party asserting discharge consented to the event or conduct (P14(1)). -/
  partyConsented : Bool := false
  /-- True if the instrument or a separate agreement of the party waives discharge, specifically or by general suretyship/collateral-impairment language (P14(2)). -/
  waiverOfDischarge : Bool := false
  deriving DecidableEq, Repr

-- Helper for subdivision (h): "An accommodation party is not discharged under
-- subdivision (c), (d), or (e) unless the person entitled to enforce the
-- instrument knows of the accommodation or has notice ..."
-- Only the extension, material modification and (e) collateral events are listed.
def noticeConditionApplies (e : Event) : Bool :=
  match e with
  | Event.extension => true
  | Event.materialModification => true
  | Event.collateralImpairment => true
  | _ => false

-- Helper for subdivision (e) second paragraph (P07): "The value of an interest in
-- collateral is impaired to the extent (1) the value of the interest is reduced to
-- an amount less than the amount of the right of recourse ..., or (2) the reduction
-- in value of the interest causes an increase in the amount by which the amount of
-- the right of recourse exceeds the value of the interest."
-- Both limbs are the same number: shortfall after minus shortfall before
-- (natural-number subtraction, so a rise in value gives 0).
def impairmentAmount (c : Case) : Nat :=
  (c.recourseCents - c.collateralValueAfterCents) - (c.recourseCents - c.collateralValueBeforeCents)

/-- Amount, in cents, by which the claimant's obligation is discharged by the event under this section. 0 if no discharge (including consent, waiver, unmet accommodation-knowledge condition, or unproved impairment). Does not cover any other defense or the remaining balance owed. -/
-- (b) "does not discharge the obligation of an indorser or accommodation party" -> 0.
-- (c) "the extension discharges an indorser ... to the extent the indorser ... proves that
--     the extension caused loss" -> proved loss, capped at the recourse amount (reading chosen).
-- (d)/P05 "The loss ... is equal to the amount of the right of recourse unless the person
--     enforcing the instrument proves that no loss was caused ... or that the loss ... was an
--     amount less than the amount of the right of recourse." -> recourse, or the proved lesser loss.
-- (e) "the obligation ... is discharged to the extent of the impairment"; burden on claimant (P08).
-- (f) "discharged to the extent the impairment causes the party asserting discharge to pay more
--     than that party would have been obliged to pay" -> extraPaymentCents; burden (P11).
-- (h) accommodation-party knowledge condition applies to (c), (d), (e) only, not (f).
-- (i) "A party is not discharged under this section if (1) ... consents ... or (2) ... waiver".
def dischargedCents (c : Case) : Nat :=
  if c.partyConsented || c.waiverOfDischarge then 0
  else if c.isAccommodationParty && !c.enforcerKnowsOfAccommodation && noticeConditionApplies c.event then 0
  else
    match c.event with
    | Event.obligorDischarged => 0
    | Event.extension => Nat.min c.provedExtensionLossCents c.recourseCents
    | Event.materialModification =>
        (match c.enforcerProvedLossCents with
         | none => c.recourseCents
         | some x => Nat.min x c.recourseCents)
    | Event.collateralImpairment =>
        if c.impairmentProved then impairmentAmount c else 0
    | Event.jointCollateralImpairment =>
        if c.impairmentProved then c.extraPaymentCents else 0
    | Event.noEvent => 0

#guard dischargedCents { event := Event.extension, recourseCents := 100, provedExtensionLossCents := 40 } == 40
#guard dischargedCents { event := Event.extension, recourseCents := 100, provedExtensionLossCents := 100 } == 100
#guard dischargedCents { event := Event.extension, recourseCents := 100, provedExtensionLossCents := 101 } == 100
#guard dischargedCents { event := Event.extension, recourseCents := 100, provedExtensionLossCents := 0 } == 0
#guard dischargedCents { event := Event.materialModification, recourseCents := 100 } == 100
#guard dischargedCents { event := Event.materialModification, recourseCents := 100, enforcerProvedLossCents := some 30 } == 30
#guard dischargedCents { event := Event.materialModification, recourseCents := 100, enforcerProvedLossCents := some 0 } == 0
#guard dischargedCents { event := Event.materialModification, recourseCents := 100, partyConsented := true } == 0
#guard dischargedCents { event := Event.materialModification, recourseCents := 100, waiverOfDischarge := true } == 0
#guard dischargedCents { event := Event.obligorDischarged, recourseCents := 100 } == 0
#guard dischargedCents { event := Event.extension, isAccommodationParty := true, recourseCents := 100, provedExtensionLossCents := 40 } == 0
#guard dischargedCents { event := Event.extension, isAccommodationParty := true, enforcerKnowsOfAccommodation := true, recourseCents := 100, provedExtensionLossCents := 40 } == 40
#guard dischargedCents { event := Event.collateralImpairment, recourseCents := 80, collateralValueBeforeCents := 100, collateralValueAfterCents := 60, impairmentProved := true } == 20
#guard dischargedCents { event := Event.collateralImpairment, recourseCents := 80, collateralValueBeforeCents := 100, collateralValueAfterCents := 80, impairmentProved := true } == 0
#guard dischargedCents { event := Event.collateralImpairment, recourseCents := 80, collateralValueBeforeCents := 100, collateralValueAfterCents := 79, impairmentProved := true } == 1
#guard dischargedCents { event := Event.collateralImpairment, recourseCents := 80, collateralValueBeforeCents := 50, collateralValueAfterCents := 30, impairmentProved := true } == 20
#guard dischargedCents { event := Event.collateralImpairment, recourseCents := 80, collateralValueBeforeCents := 100, collateralValueAfterCents := 60 } == 0
#guard dischargedCents { event := Event.jointCollateralImpairment, extraPaymentCents := 25, impairmentProved := true } == 25
#guard dischargedCents { event := Event.jointCollateralImpairment, extraPaymentCents := 25, isAccommodationParty := true, impairmentProved := true } == 25
#guard dischargedCents { event := Event.jointCollateralImpairment, extraPaymentCents := 25 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- obligor discharged under 3604 does not discharge indorser (P02): (b): discharge of the other party does not discharge the indorser
#guard (dischargedCents {event := Event.obligorDischarged, recourseCents := 100000} == 0)

-- no event (P02 P03 P04 P06 P09): no event under this section
#guard (dischargedCents {event := Event.noEvent, recourseCents := 100000, impairmentProved := true, extraPaymentCents := 500} == 0)

-- extension, indorser proves 300 loss (P03): discharged to the extent proved loss
#guard (dischargedCents {event := Event.extension, recourseCents := 1000, provedExtensionLossCents := 300} == 300)

-- extension, no loss proved (P03): claimant bears burden; nothing proved
#guard (dischargedCents {event := Event.extension, recourseCents := 1000, provedExtensionLossCents := 0} == 0)

-- extension, accommodation party, enforcer unaware (P03 P13): (h) accommodation party not discharged under (c) without knowledge/notice
#guard (dischargedCents {event := Event.extension, isAccommodationParty := true, recourseCents := 1000, provedExtensionLossCents := 300, enforcerKnowsOfAccommodation := false} == 0)

-- extension, accommodation party, enforcer knows (P03 P13): knowledge condition met
#guard (dischargedCents {event := Event.extension, isAccommodationParty := true, recourseCents := 1000, provedExtensionLossCents := 300, enforcerKnowsOfAccommodation := true} == 300)

-- modification, enforcer proves nothing (P04 P05): loss presumed equal to the right of recourse
#guard (dischargedCents {event := Event.materialModification, recourseCents := 1000, enforcerProvedLossCents := (none : Option Nat)} == 1000)

-- modification, enforcer proves loss 400 (P04 P05): enforcer proved lesser loss
#guard (dischargedCents {event := Event.materialModification, recourseCents := 1000, enforcerProvedLossCents := some 400} == 400)

-- modification, enforcer proves no loss (P04 P05): enforcer proved no loss caused
#guard (dischargedCents {event := Event.materialModification, recourseCents := 1000, enforcerProvedLossCents := some 0} == 0)

-- modification, party consented (P04 P14): (i)(1) consent bars discharge
#guard (dischargedCents {event := Event.materialModification, recourseCents := 1000, partyConsented := true} == 0)

-- modification, waiver (P04 P14): (i)(2) waiver bars discharge
#guard (dischargedCents {event := Event.materialModification, recourseCents := 1000, waiverOfDischarge := true} == 0)

-- modification, accommodation party, enforcer unaware (P04 P13): (h)
#guard (dischargedCents {event := Event.materialModification, isAccommodationParty := true, recourseCents := 1000} == 0)

-- collateral reduced below recourse (P06 P07): value reduced to 400, 400 less than recourse 800
#guard (dischargedCents {event := Event.collateralImpairment, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 400, impairmentProved := true} == 400)

-- collateral already below recourse, gap grows (P06 P07): excess grows from 300 to 600
#guard (dischargedCents {event := Event.collateralImpairment, recourseCents := 800, collateralValueBeforeCents := 500, collateralValueAfterCents := 200, impairmentProved := true} == 300)

-- collateral reduced exactly to recourse (P06 P07): not less than recourse
#guard (dischargedCents {event := Event.collateralImpairment, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 800, impairmentProved := true} == 0)

-- collateral reduced one cent below recourse (P06 P07): 1 cent below recourse
#guard (dischargedCents {event := Event.collateralImpairment, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 799, impairmentProved := true} == 1)

-- collateral reduced to one cent above recourse (P06 P07): still above recourse
#guard (dischargedCents {event := Event.collateralImpairment, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 801, impairmentProved := true} == 0)

-- collateral impairment not proved (P06 P08): burden on party asserting discharge
#guard (dischargedCents {event := Event.collateralImpairment, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 400, impairmentProved := false} == 0)

-- collateral, accommodation party, enforcer unaware (P06 P13): (h)
#guard (dischargedCents {event := Event.collateralImpairment, isAccommodationParty := true, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 400, impairmentProved := true} == 0)

-- collateral, accommodation party, enforcer knows (P06 P07 P13): knowledge condition met
#guard (dischargedCents {event := Event.collateralImpairment, isAccommodationParty := true, enforcerKnowsOfAccommodation := true, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 400, impairmentProved := true} == 400)

-- collateral, consented (P06 P14): (i)(1)
#guard (dischargedCents {event := Event.collateralImpairment, partyConsented := true, recourseCents := 800, collateralValueBeforeCents := 1000, collateralValueAfterCents := 400, impairmentProved := true} == 0)

-- joint impairment, accommodation party without enforcer knowledge (P09 P10 P13): (h) does not cover (f); discharged to extent of extra payment
#guard (dischargedCents {event := Event.jointCollateralImpairment, isAccommodationParty := true, impairmentProved := true, extraPaymentCents := 250} == 250)

-- joint impairment not proved (P09 P11): burden on party asserting discharge
#guard (dischargedCents {event := Event.jointCollateralImpairment, impairmentProved := false, extraPaymentCents := 250} == 0)

-- joint impairment, waiver (P09 P14): (i)(2)
#guard (dischargedCents {event := Event.jointCollateralImpairment, impairmentProved := true, extraPaymentCents := 250, waiverOfDischarge := true} == 0)

end CaliforniaLaw.COM.S3605

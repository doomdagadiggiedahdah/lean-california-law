/-!
# Code of Civil Procedure § 488.395

Status: **passed**

## The law

Stats. 1996, Ch. 1159, Sec. 10 (AB 3471, 1995-96 session). In force from 1997-01-01.

**P01** Except as specified in subdivision (e) and as provided by Sections 488.325 and 488.405:

**P02** (a) To attach farm products or inventory of a going business in the possession or under the control of the defendant, the levying officer shall place a keeper in charge of the property for the period prescribed by subdivisions (b) and (c).

**P03** During the keeper period, the business may continue to operate in the ordinary course of business provided that all sales are final and are for cash or its equivalent.

**P04** For the purpose of this subdivision, a check is the equivalent of cash.

**P05** The levying officer is not liable for accepting payment in the form of a cash equivalent.

**P06** The keeper shall take custody of the proceeds from all sales unless otherwise directed by the plaintiff.

**P07** (b) Subject to subdivision (c), the period during which the business may continue to operate under the keeper is:

**P08** (1) Ten days, if the defendant is a natural person and the writ of attachment has been issued ex parte pursuant to Article 3 (commencing with Section 484.510) of Chapter 4 or pursuant to Chapter 5 (commencing with Section 485.010).

**P09** (2) Two days, in cases not described in paragraph (1).

**P10** (c) Unless some other disposition is agreed upon by the plaintiff and the defendant, the
levying officer shall take the farm products or inventory into exclusive custody at the earlier of the following times:

**P11** (1) At any time the defendant objects to placement of a keeper in charge of the business.

**P12** (2) At the conclusion of the applicable period prescribed by subdivision (b).

**P13** (d) A defendant described in paragraph (1) of subdivision (b) may claim an exemption pursuant to subdivision (b) of Section 487.020 by following the procedure set forth in subdivision (c) of Section 482.100 except that the requirement of showing changed circumstances under subdivision (a) of Section 482.100 does not apply.

**P14** Upon a showing that the property is exempt pursuant to subdivision (b) of Section 487.020, the court shall order the release of the exempt property and may make such further order as the court deems appropriate to
protect against frustration of the collection of the plaintiff’s claim.

**P15** The order may permit the plaintiff to attach farm products or inventory of the going business and proceeds or after-acquired property, or both, by filing pursuant to Section 488.405 and may provide reasonable restrictions on the disposition of the property previously attached.

**P16** (e) This section does not apply to the placement of a keeper in a business for the purpose of attaching tangible personal property consisting solely of money or equivalent proceeds of sales, which shall be conducted in the same manner as provided in Section 700.070.
-/

/-!
## Choices made where the text is open

- "At the conclusion of the applicable period" is read as daysSinceKeeperPlaced >= period (2 or 10 days). Is a period of 2 days over once 2 whole days have passed, or only after the day ends?
- Subdivision (c) says "the earlier of" objection or period end; I model it as either one triggering custody, since the earlier one happens first.
- The (b)(1) condition "natural person and ... ex parte" is read as requiring both facts.
- The "except ... as provided by Sections 488.325 and 488.405" is taken as the single header fact that one of them governs.
- Section 488.395(c) custody is modelled only for farm products or inventory, per its text.
-/

/-!
## Points a checker marked as unclear or missing

- 'Conclusion of the period' read as whole days elapsed >= period. That is a fair reading.
- Several rules are not modelled: the sales-final-and-for-cash condition (P03-P05), keeper custody of proceeds (P06), and the (d) exemption claim and court orders (P13-P15).
-/

namespace CaliforniaLaw.CCP.S488_395

/-- What is being attached (P02, P16). -/
inductive PropertyKind where
  /-- Farm products or inventory of a going business in the defendant's possession or control (P02). -/
  | farmProductsOrInventory
  /-- Tangible personal property consisting solely of money or equivalent proceeds of sales (P16). -/
  | moneyOrSaleProceedsOnly
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- An attachment of a going business's property with a keeper (P01-P16). -/
structure Case where
  /-- What is being attached (P02, P16). -/
  property : PropertyKind := PropertyKind.other
  /-- True if the defendant is a natural person (P08). -/
  defendantNaturalPerson : Bool := false
  /-- True if the writ was issued ex parte under Article 3 (Section 484.510 ff.) of Chapter 4 or under Chapter 5 (Section 485.010 ff.) (P08). -/
  writIssuedExParte : Bool := false
  /-- True if the defendant objects to a keeper being placed in charge (P11). -/
  defendantObjects : Bool := false
  /-- True if plaintiff and defendant agreed some other disposition (P10). -/
  otherDispositionAgreed : Bool := false
  /-- True if Section 488.325 or 488.405 governs instead (P01). -/
  section488_325Or488_405Governs : Bool := false
  /-- Whole days elapsed since the keeper was placed (P07-P12). -/
  daysSinceKeeperPlaced : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: this section applies (P01, P02, P16). -/
def sectionApplies (c : Case) : Bool :=
  c.property == PropertyKind.farmProductsOrInventory && !c.section488_325Or488_405Governs

/-- Number of days the business may keep operating under the keeper: 10 if defendantNaturalPerson and writIssuedExParte, else 2 (P08-P09). 0 if this section does not apply (property is not farmProductsOrInventory, or section488_325Or488_405Governs). Does not cover early end by objection. -/
/- "(1) Ten days, if the defendant is a natural person and the writ of attachment has been issued ex parte ... (2) Two days, in cases not described in paragraph (1)." -/
def keeperPeriodDays (c : Case) : Nat :=
  if sectionApplies c then
    (if c.defendantNaturalPerson && c.writIssuedExParte then 10 else 2)
  else 0

/-- 1 if the levying officer must now take the property into exclusive custody (P10-P12): this section applies, no other disposition was agreed, and either the defendant objects or daysSinceKeeperPlaced has reached the keeper period; else 0. -/
/- "Unless some other disposition is agreed upon ..., the levying officer shall take the farm products or inventory into exclusive custody at the earlier of the following times: (1) At any time the defendant objects ... (2) At the conclusion of the applicable period prescribed by subdivision (b)."
   "Conclusion of the period" is read as days elapsed >= period. -/
def mustTakeExclusiveCustody (c : Case) : Nat :=
  if sectionApplies c && !c.otherDispositionAgreed &&
     (c.defendantObjects || decide (keeperPeriodDays c ≤ c.daysSinceKeeperPlaced)) then 1 else 0

#guard keeperPeriodDays { property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true } == 10
#guard keeperPeriodDays { property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true } == 2
#guard keeperPeriodDays { property := PropertyKind.farmProductsOrInventory, writIssuedExParte := true } == 2
#guard keeperPeriodDays { property := PropertyKind.farmProductsOrInventory } == 2
#guard keeperPeriodDays { } == 0
#guard keeperPeriodDays { property := PropertyKind.moneyOrSaleProceedsOnly } == 0
#guard keeperPeriodDays { property := PropertyKind.farmProductsOrInventory, section488_325Or488_405Governs := true } == 0
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 1 } == 0
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 2 } == 1
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 3 } == 1
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, defendantObjects := true } == 1
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, defendantObjects := true, otherDispositionAgreed := true } == 0
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, daysSinceKeeperPlaced := 9 } == 0
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, daysSinceKeeperPlaced := 10 } == 1
#guard mustTakeExclusiveCustody { property := PropertyKind.moneyOrSaleProceedsOnly, defendantObjects := true, daysSinceKeeperPlaced := 5 } == 0
#guard mustTakeExclusiveCustody { property := PropertyKind.farmProductsOrInventory, defendantObjects := true, section488_325Or488_405Governs := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- natural person ex parte: 10 days (P08): P08
#guard (keeperPeriodDays {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true} == 10)

-- natural person not ex parte: 2 days (P09): P09
#guard (keeperPeriodDays {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true} == 2)

-- entity ex parte: 2 days (P09): not a natural person
#guard (keeperPeriodDays {property := PropertyKind.farmProductsOrInventory, writIssuedExParte := true} == 2)

-- entity not ex parte: 2 days (P09): P09
#guard (keeperPeriodDays {property := PropertyKind.farmProductsOrInventory} == 2)

-- money only: section n/a (P16): subdivision (e) excludes
#guard (keeperPeriodDays {property := PropertyKind.moneyOrSaleProceedsOnly, defendantNaturalPerson := true, writIssuedExParte := true} == 0)

-- other property: n/a (P02): only farm products or inventory
#guard (keeperPeriodDays {property := PropertyKind.other} == 0)

-- 488.325/488.405 governs: n/a (P01): P01 exception
#guard (keeperPeriodDays {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, section488_325Or488_405Governs := true} == 0)

-- 2-day period, day 1 (P10 P12): period not over
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 1} == 0)

-- 2-day period, day 2 (P10 P12): period concluded
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 2} == 1)

-- 2-day period, day 3 (P10 P12): past period
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 3} == 1)

-- 10-day period, day 9 (P08 P12): period not over
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, daysSinceKeeperPlaced := 9} == 0)

-- 10-day period, day 10 (P08 P12): period concluded
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, daysSinceKeeperPlaced := 10} == 1)

-- 10-day period, day 11 (P08 P12): past period
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, daysSinceKeeperPlaced := 11} == 1)

-- objection on day 0 (P11): objection at any time
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, defendantObjects := true} == 1)

-- objection within 10-day period (P08 P11): earlier of the times
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, defendantNaturalPerson := true, writIssuedExParte := true, defendantObjects := true, daysSinceKeeperPlaced := 3} == 1)

-- objection but other disposition agreed (P10 P11): agreement displaces
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, defendantObjects := true, otherDispositionAgreed := true} == 0)

-- period over but other disposition agreed (P10 P12): agreement displaces
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, daysSinceKeeperPlaced := 5, otherDispositionAgreed := true} == 0)

-- day 0, no objection (P10): neither time reached
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory} == 0)

-- money only, objection (P16): section does not apply
#guard (mustTakeExclusiveCustody {property := PropertyKind.moneyOrSaleProceedsOnly, defendantObjects := true, daysSinceKeeperPlaced := 5} == 0)

-- 488.325 governs, objection (P01): section does not apply
#guard (mustTakeExclusiveCustody {property := PropertyKind.farmProductsOrInventory, section488_325Or488_405Governs := true, defendantObjects := true, daysSinceKeeperPlaced := 5} == 0)

-- other property, period passed (P02): section does not apply
#guard (mustTakeExclusiveCustody {property := PropertyKind.other, daysSinceKeeperPlaced := 30} == 0)

end CaliforniaLaw.CCP.S488_395

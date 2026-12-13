/-!
# Labor Code § 2800.1

Status: **passed with doubts**

## The law

Stats. 1973, Ch. 497. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** An employer shall in all cases take reasonable and necessary precautions to safeguard musical instruments and equipment, belonging to an employed musician, located on premises under the employer’s control.

**P02** In the event such equipment is damaged or stolen as a result of the employer’s failure or refusal to take such reasonable and necessary precautions, the employer shall be liable to the owner for repair or replacement thereof if the employed musician has taken reasonable and necessary precautions to safeguard the musical instruments and equipment.

**P03** For the purposes of this section: (a) “employer” includes a purchaser of services and the owner of premises upon which an employed musician is working; and (b) “employee” is any employed musician working on premises which are under an employer’s control.
-/

/-!
## Doubts

- The musician's own precautions are recorded once for the whole case (Case.musicianTookPrecautions), but P02 conditions recovery on the musician having safeguarded 'the musical instruments and equipment', meaning the equipment being claimed. The precautions can differ from item to item, so this fact should be per item. The file's own rule says facts that can differ between items are recorded per item. With one Bool, careful readers will fill it differently and the per-item answer is lost. For example: At a club gig the guitarist locks the guitar in the club's storeroom, as the club instructs, but leaves a pedalboard loose in an open corridor. The club never locks the building and both items are stolen. The section supports recovery for the guitar and arguably not for the pedalboard. With 'true' the club owes both; with 'false' it owes neither. Neither setting gives the right answer.
-/

/-!
## Choices made where the text is open

- Start date: the section took effect on an unknown day in 1973–1974. Years 1973 and 1974 are treated as in force (provisional). Please confirm the real date.
- "Repair or replacement" (P02): the text does not say who chooses or how the amount is measured. I used the lesser of repair and replacement cost if repairable, else replacement cost.
- "Employed musician" is undefined; I followed the header convention (engaged and paid to perform).
- P03(b) defines "employee" but the section never uses that word. I did not model it separately; control of premises is checked per item (P01) and the premises owner's role through "musician working on premises".
- "Includes" in P03(a) is open-ended; other roles are covered only through the `isOtherEmployer` flag. A court could add more.
- P02 says the employer is liable "to the owner". I assumed the owner is the musician (only items belonging to the musician count), so the amount is not split with any other owner.
- Does the musician's own precautions condition apply item by item (as in the header) or to the equipment as a whole? I followed the header (per item).
- Header facts: there is no field for whether the party had notice of the musician's gear, or for who controls the premises when both an owner and a tenant do. Control is a single yes/no per item. I did not change the header.
- Incidents in 1973 or 1974: the section took effect on an unknown day between 1973-01-01 and 1975-01-01, so the words don't settle whether it was in force. The header treats these years as in force, but only as a provisional convention.
- A repairable item where repair and replacement cost different amounts: P02 says "repair or replacement" without saying who chooses or how the amount is measured. "Lesser of the two" is the header's convention, not something the section says.
- P02 makes the employer liable "to the owner", but P01 covers only equipment "belonging to an employed musician". It isn't clear whether the musician must own the item outright, or whether partly owned or financed gear counts.
- Whether "employed musician" covers a single paid engagement or unpaid players: the section doesn't define it. Only the header's convention covers this.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'repair or replacement' does not say who chooses or how the amount is set. The code uses the lesser of repair and replacement when the item is repairable, otherwise replacement. That is a fair reading, but the owner might be entitled to the choice.
- P02 'the employed musician has taken reasonable and necessary precautions to safeguard the musical instruments and equipment' could be one overall judgment rather than one per item. The code judges each item (musicianTookPrecautions).
- The section took effect on an unknown day between 1973-01-01 and 1975-01-01. The code treats all of 1973 and 1974 as in force, so results for incidents in those years depend on the real start date.
- The section does not define 'employed musician'. The code's convention (engaged and paid by a party that counts as an employer under P03(a)) is reasonable.
- A stolen item that is recovered undamaged cannot be expressed. With damagedOrStolen=true and repairable=false, the code awards full replacement cost, although there may be nothing left to repair or replace.
- Item fields hold amounts in whole cents only. The fact pattern cannot express a dispute over how cost is measured, such as market value versus new replacement.
-/

namespace CaliforniaLaw.LAB.S2800_1

/-- One item of musical instrument or equipment involved in the incident. Facts that can differ
between items are recorded per item. -/
structure Item where
  /-- True if this item belonged to the employed musician (P01). False for rented or borrowed
  gear or anything owned by someone else. -/
  belongsToMusician : Bool := true
  /-- True if this item was located on premises that the asked party actually controlled when lost
  (P01). Owning the premises is NOT by itself control: a building owner who has leased the hall
  to someone else does not control it. False if the item was elsewhere, for example in the
  musician's own car. -/
  onPremisesUnderControl : Bool := true
  /-- True if this item was damaged or stolen (P02). False means it was not lost. -/
  damagedOrStolen : Bool := false
  /-- True if this item's loss happened as a result of the asked party's failure or refusal to take
  reasonable and necessary precautions to safeguard it. False if the party took such precautions or
  the loss had another cause (for example the musician dropped it). One yes/no judgment covering
  precautions and causation; "reasonable and necessary" is left to the fact-finder (P01, P02). -/
  lossResultedFromEmployerFailure : Bool := false
  /-- True if the musician took reasonable and necessary precautions to safeguard THIS item.
  A yes/no judgment per item (P02). -/
  musicianTookPrecautions : Bool := false
  /-- True if this item can now be repaired, including a stolen item that was recovered damaged.
  False if it is gone or beyond repair (P02). -/
  repairable : Bool := false
  /-- Cost in cents to repair this item. Ignored unless `repairable` (P02). -/
  repairCostCents : Nat := 0
  /-- Cost in cents to replace this item. Always give it, even if repairable (P02). -/
  replacementCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- The facts of one incident. All "employer" fields refer to the ONE party being asked about,
not to any other party that might also be an employer. The roles below are separate yes/no
fields because one party can hold several roles at once (P03(a) says "includes", so the list
is not exhaustive). -/
structure Case where
  /-- True if the party directly employs the musician (P03(a)). -/
  isDirectEmployer : Bool := true
  /-- True if the party is a purchaser of the musician's services (P03(a)). -/
  isPurchaserOfServices : Bool := false
  /-- True if the party owns the premises (P03(a)). Counts as an employer only if
  `musicianWorkingOnPremises` is true. -/
  isPremisesOwner : Bool := false
  /-- True if the party is an employer in the ordinary sense by some other role, such as an agency
  or event company that engages the musician (P03(a), "includes"). -/
  isOtherEmployer : Bool := false
  /-- Year of the incident. The section took effect on an unknown day between 1973-01-01 and
  1975-01-01. Before 1973 it was not in force. 1973 and 1974 are treated as in force, so results
  for those years are provisional, since the real start day is not known. 1975 on is in force. -/
  incidentYear : Nat := 1980
  /-- True if the musician is an employed musician. The section does not define the term. Convention
  for this file: true if the musician was engaged and paid to perform by a party that counts as an
  employer under P03(a), including a purchaser of services for a single engagement; false for an
  unpaid or non-engaged player (P01, P03(a), P03(b)). -/
  isEmployedMusician : Bool := true
  /-- True if the musician was working on the premises where the loss occurred (P03(b)). Needed
  ONLY for the premises-owner role: a premises owner is an employer when the musician is working
  there (P03(a)). Ignored if the party holds any other employer role. -/
  musicianWorkingOnPremises : Bool := true
  /-- Every item of equipment involved in the incident, one entry per item. -/
  items : List Item := []
  deriving DecidableEq, Repr

-- P03(a): "'employer' includes a purchaser of services and the owner of premises upon which an
-- employed musician is working"
-- Plainest reading: any listed role makes the party an employer; the premises owner only
-- while the musician is working on the premises. Taking "includes" as non-exhaustive is
-- covered by `isOtherEmployer`.
def isEmployer (c : Case) : Bool :=
  c.isDirectEmployer || c.isPurchaserOfServices || c.isOtherEmployer ||
    (c.isPremisesOwner && c.musicianWorkingOnPremises)

-- P01: "musical instruments and equipment, belonging to an employed musician, located on
-- premises under the employer's control"
-- P02: "In the event such equipment is damaged or stolen as a result of the employer's failure
-- or refusal to take such reasonable and necessary precautions, the employer shall be liable
-- ... if the employed musician has taken reasonable and necessary precautions"
-- Reading: all five item conditions must hold ("and" between them).
def itemLiable (i : Item) : Bool :=
  i.belongsToMusician && i.onPremisesUnderControl && i.damagedOrStolen &&
    i.lossResultedFromEmployerFailure && i.musicianTookPrecautions

-- P02: "liable to the owner for repair or replacement thereof"
-- Stated convention (the text does not say who chooses): if repairable, the lesser of repair
-- and replacement cost; otherwise replacement cost.
def itemCents (i : Item) : Nat :=
  if i.repairable then Nat.min i.repairCostCents i.replacementCostCents
  else i.replacementCostCents

/-- Whether the asked party is liable under P02 for at least one item. True only if the incident
is in force, the party is an employer (any role in P03(a); premises owner only if the musician is
working there), the musician is an employed musician, and at least one item belongs to the
musician, was on premises under the party's control, was damaged or stolen because of the party's
failure to take precautions, and had the musician's own precautions. Does NOT cover the amount,
other damages, or other law. -/
-- Section in force: 1973 and 1974 treated as in force (provisional); before 1973 not in force.
def employerLiable (c : Case) : Bool :=
  decide (1973 ≤ c.incidentYear) && isEmployer c && c.isEmployedMusician &&
    c.items.any itemLiable

/-- Total cents owed under P02, summed over the items that meet every condition above. For each such
item: if repairable, the lesser of repair cost and replacement cost; otherwise the replacement cost.
0 if the party is not liable. The section does not say who chooses repair or replacement or how the
amount is measured; this rule is a stated convention. Does NOT cover consequential losses (lost
income), interest, costs or fees. -/
def liabilityCents (c : Case) : Nat :=
  if employerLiable c then
    (c.items.filter itemLiable).foldl (fun acc i => acc + itemCents i) 0
  else 0

-- Tests
def goodItem : Item :=
  { damagedOrStolen := true, lossResultedFromEmployerFailure := true,
    musicianTookPrecautions := true, replacementCostCents := 10000 }

#guard employerLiable { items := [goodItem] } == true
#guard employerLiable { items := [] } == false
#guard employerLiable { items := [{ goodItem with musicianTookPrecautions := false }] } == false
#guard employerLiable { items := [{ goodItem with onPremisesUnderControl := false }] } == false
#guard employerLiable { incidentYear := 1972, items := [goodItem] } == false
#guard employerLiable { incidentYear := 1973, items := [goodItem] } == true
#guard employerLiable { isDirectEmployer := false, isPremisesOwner := true, musicianWorkingOnPremises := false, items := [goodItem] } == false
#guard employerLiable { isDirectEmployer := false, isPremisesOwner := true, musicianWorkingOnPremises := true, items := [goodItem] } == true
#guard liabilityCents { items := [{ goodItem with repairable := true, repairCostCents := 4000 }] } == 4000
#guard liabilityCents { items := [{ goodItem with repairable := true, repairCostCents := 10000 }] } == 10000
#guard liabilityCents { items := [{ goodItem with repairable := true, repairCostCents := 12000 }] } == 10000
#guard liabilityCents { items := [goodItem, { goodItem with replacementCostCents := 500 }] } == 10500
#guard liabilityCents { isEmployedMusician := false, items := [goodItem] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- direct employer, all conditions met (P01 P02): musician's item on employer-controlled premises, stolen through employer's failure, musician took precautions
#guard (employerLiable ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == true)

-- unrepairable item pays replacement (P02): item cannot be repaired, so liability is replacement
#guard (liabilityCents ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, repairable := false, replacementCostCents := 50000 }] } : Case) == 50000)

-- repair equals replacement (P02): repair or replacement; both cost the same, so the amount is the same either way
#guard (liabilityCents ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, repairable := true, repairCostCents := 30000, replacementCostCents := 30000 }] } : Case) == 30000)

-- musician took no precautions (P02): liable only if the employed musician has taken reasonable and necessary precautions
#guard (employerLiable ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := false, replacementCostCents := 50000 }] } : Case) == false)

-- loss not caused by employer failure (P02): damage must be a result of the employer's failure or refusal
#guard (employerLiable ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := false, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == false)

-- item not damaged or stolen (P02): no damage or theft, nothing to repair or replace
#guard (liabilityCents ({ items := [{ damagedOrStolen := false, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == 0)

-- item not belonging to musician (P01 P02): duty covers equipment belonging to an employed musician only
#guard (employerLiable ({ items := [{ belongsToMusician := false, damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == false)

-- item off controlled premises (P01 P02): duty covers equipment located on premises under the employer's control
#guard (employerLiable ({ items := [{ onPremisesUnderControl := false, damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == false)

-- not an employed musician (P01 P02): section protects employed musicians
#guard (employerLiable ({ isEmployedMusician := false, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == false)

-- purchaser of services only (P03): employer includes a purchaser of services
#guard (employerLiable ({ isDirectEmployer := false, isPurchaserOfServices := true, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == true)

-- premises owner, musician working there (P03): employer includes owner of premises upon which an employed musician is working
#guard (employerLiable ({ isDirectEmployer := false, isPremisesOwner := true, musicianWorkingOnPremises := true, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == true)

-- premises owner, musician not working there (P03): premises owner counts only where the musician is working on the premises
#guard (employerLiable ({ isDirectEmployer := false, isPremisesOwner := true, musicianWorkingOnPremises := false, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == false)

-- premises owner not working there but also purchaser (P03): purchaser role alone makes the party an employer
#guard (employerLiable ({ isDirectEmployer := false, isPremisesOwner := true, isPurchaserOfServices := true, musicianWorkingOnPremises := false, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == true)

-- other employer role (P03): "includes" is not exhaustive; an ordinary employer is an employer
#guard (employerLiable ({ isDirectEmployer := false, isOtherEmployer := true, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == true)

-- no employer role at all (P03): duty and liability fall on an employer only
#guard (liabilityCents ({ isDirectEmployer := false, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == 0)

-- year 1972, before section (P02): not in force before 1973
#guard (employerLiable ({ incidentYear := 1972, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == false)

-- year 1975, in force (P02): in force by 1975-01-01
#guard (employerLiable ({ incidentYear := 1975, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == true)

-- year 1976, in force (P02): in force; replacement of unrepairable item
#guard (liabilityCents ({ incidentYear := 1976, items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }] } : Case) == 50000)

-- no items (P02): no equipment, nothing damaged or stolen
#guard (employerLiable ({ items := [] } : Case) == false && liabilityCents ({ items := [] } : Case) == 0)

-- two qualifying items summed (P02): liable for replacement of each item: 50000 + 20000 = 70000
#guard (liabilityCents ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }, { damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 20000 }] } : Case) == 70000)

-- one item qualifies, one borrowed (P01 P02): only the musician's own item is covered
#guard (liabilityCents ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 50000 }, { belongsToMusician := false, damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 20000 }] } : Case) == 50000)

-- precautions on one item only (P02): liable only for the item the musician safeguarded
#guard (employerLiable ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := false, replacementCostCents := 50000 }, { damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 20000 }] } : Case) == true && liabilityCents ({ items := [{ damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := false, replacementCostCents := 50000 }, { damagedOrStolen := true, lossResultedFromEmployerFailure := true, musicianTookPrecautions := true, replacementCostCents := 20000 }] } : Case) == 20000)

end CaliforniaLaw.LAB.S2800_1

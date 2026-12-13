/-!
# Code of Civil Procedure § 336

Status: **passed**

## The law

Stats. 1998, Ch. 14, Sec. 3 (AB 707, 1997-98 session). In force from 1999-01-01.

**P01** Within five years:
(a) An action for mesne profits of real property.

**P02** (b) An action for violation of a restriction, as defined in Section 784 of the Civil Code.

**P03** The period prescribed in this subdivision runs from the time the person seeking to enforce the restriction discovered or, through the exercise of reasonable diligence, should have discovered the violation.

**P04** A failure to commence an action for violation of a restriction within the
period prescribed in this subdivision does not waive the right to commence an action for any other violation of the restriction and does not, in itself, create an implication that the restriction is abandoned, obsolete, or otherwise unenforceable.

**P05** This subdivision shall not bar commencement of an action for violation of a restriction before January 1, 2001, and until January 1, 2001, any other applicable statutory or common law limitation shall continue to apply to that action.
-/

/-!
## Choices made where the text is open

- When does a mesne profits claim accrue? The section does not say; the model uses the accrual date from the case.
- "Discovered or should have discovered" is read as the earlier of the two dates. A person should confirm it is not "actual discovery, or if later shown, constructive discovery".
- "Within five years" is read as on or before the same month and day five years later. A start of February 29 has no matching day five years on; the model then allows up to February 28 only. A person should decide.
- For restriction actions begun before January 1, 2001, the model returns true (not barred by this section); "any other applicable statutory or common law limitation shall continue to apply" is not modelled, so the true result does not mean the action is timely under those other rules.
- Whether a restriction action commenced exactly on January 1, 2001 is covered by the new limit is read as yes ("before January 1, 2001" is exclusive).
- Whether the mesne profits action in (a) is also subject to a discovery rule is not stated; the model says no.
- Whether "commenced" means filing date is not stated; the header supplies a single commencement date.
- A start date of February 29: what "the same month and day five years later" is when that year has no February 29.
-/

/-!
## Points a checker marked as unclear or missing

- A start date of Feb 29 gives a deadline of Feb 28 five years later, not Mar 1. The section is silent on this.
- The accrual date for mesne profits (P01) is supplied as an input because the section does not state one. The 'other applicable limitation' that still applies before 2001 (P05), and the non-waiver and non-abandonment rules (P04), are not modeled.
-/

namespace CaliforniaLaw.CCP.S336

/-- A calendar date. -/
structure Date where
  /-- Year (e.g. 2001). -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of action (P01, P02). -/
inductive ActionKind where
  /-- Action for mesne profits of real property (P01). -/
  | mesneProfits
  /-- Action for violation of a restriction as defined in Civil Code 784 (P02). -/
  | restrictionViolation
  /-- Any other action (not covered by this section). -/
  | other
  deriving DecidableEq, Repr

/-- Facts for the five-year limit in CCP 336. -/
structure Case where
  /-- Kind of action (P01, P02). -/
  kind : ActionKind := ActionKind.other
  /-- Date the action was commenced (P01, P05). -/
  commencedOn : Date := {}
  /-- Mesne profits: date the claim accrued (the section does not say when it accrues; supplied by the case) (P01). -/
  accruedOn : Date := {}
  /-- Restriction violation: date the person seeking to enforce actually discovered the violation (P03). -/
  discoveredOn : Date := {}
  /-- Restriction violation: date the person should have discovered the violation through reasonable diligence (P03). -/
  shouldHaveDiscoveredOn : Date := {}
  deriving DecidableEq, Repr

/-- a is on or before b (year, then month, then day). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (decide (a.year = b.year)
      && (decide (a.month < b.month)
          || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- The earlier of two dates. -/
def earlierDate (a b : Date) : Date :=
  if dateLe a b then a else b

/-- True if `commenced` is on or before the same month and day five years after `start`. -/
-- "Within five years" read as: on or before the same month and day five years later.
-- (A start of Feb 29 gives Feb 29 five years on, which may not exist; the comparison then
-- allows up to Feb 28 only. See the open points above.)
def withinFiveYears (start commenced : Date) : Bool :=
  dateLe commenced { year := start.year + 5, month := start.month, day := start.day }

/-- True if the action is commenced within five years under this section: for mesne profits from accrual; for restriction violations from the earlier of actual and constructive discovery (P03); an action for a restriction violation commenced before January 1, 2001 is not barred by this section (P05). "Within five years" means commenced on or before the same month and day five years later. False if the action is out of time. Other kinds of action: true (this section does not limit them). Does NOT cover other limitation statutes that still apply before 2001. -/
-- "Within five years: (a) An action for mesne profits of real property. (b) An action for
-- violation of a restriction ... The period prescribed in this subdivision runs from the time
-- the person seeking to enforce the restriction discovered or, through the exercise of
-- reasonable diligence, should have discovered the violation." and "This subdivision shall not
-- bar commencement of an action for violation of a restriction before January 1, 2001".
-- "discovered or should have discovered" is read as whichever came first.
def timelyUnderSection (c : Case) : Bool :=
  match c.kind with
  | ActionKind.other => true
  | ActionKind.mesneProfits => withinFiveYears c.accruedOn c.commencedOn
  | ActionKind.restrictionViolation =>
    decide (c.commencedOn.year < 2001)
    || withinFiveYears (earlierDate c.discoveredOn c.shouldHaveDiscoveredOn) c.commencedOn

#guard timelyUnderSection ({ kind := ActionKind.mesneProfits, accruedOn := ⟨2010, 3, 15⟩, commencedOn := ⟨2015, 3, 15⟩ } : Case)
#guard !timelyUnderSection ({ kind := ActionKind.mesneProfits, accruedOn := ⟨2010, 3, 15⟩, commencedOn := ⟨2015, 3, 16⟩ } : Case)
#guard timelyUnderSection ({ kind := ActionKind.mesneProfits, accruedOn := ⟨2010, 3, 15⟩, commencedOn := ⟨2015, 3, 14⟩ } : Case)
#guard !timelyUnderSection ({ kind := ActionKind.mesneProfits, accruedOn := ⟨2010, 3, 15⟩, commencedOn := ⟨2015, 4, 1⟩ } : Case)
#guard !timelyUnderSection ({ kind := ActionKind.mesneProfits, accruedOn := ⟨2010, 3, 15⟩, commencedOn := ⟨2016, 1, 1⟩ } : Case)
#guard timelyUnderSection ({ kind := ActionKind.mesneProfits, accruedOn := ⟨2010, 3, 15⟩, commencedOn := ⟨2014, 12, 31⟩ } : Case)
#guard timelyUnderSection ({ kind := ActionKind.restrictionViolation, discoveredOn := ⟨2005, 6, 1⟩, shouldHaveDiscoveredOn := ⟨2003, 6, 1⟩, commencedOn := ⟨2008, 6, 1⟩ } : Case)
#guard !timelyUnderSection ({ kind := ActionKind.restrictionViolation, discoveredOn := ⟨2005, 6, 1⟩, shouldHaveDiscoveredOn := ⟨2003, 6, 1⟩, commencedOn := ⟨2008, 6, 2⟩ } : Case)
#guard timelyUnderSection ({ kind := ActionKind.restrictionViolation, discoveredOn := ⟨2003, 6, 1⟩, shouldHaveDiscoveredOn := ⟨2005, 6, 1⟩, commencedOn := ⟨2008, 6, 1⟩ } : Case)
#guard !timelyUnderSection ({ kind := ActionKind.restrictionViolation, discoveredOn := ⟨2003, 6, 1⟩, shouldHaveDiscoveredOn := ⟨2005, 6, 1⟩, commencedOn := ⟨2008, 6, 2⟩ } : Case)
#guard timelyUnderSection ({ kind := ActionKind.restrictionViolation, discoveredOn := ⟨1990, 1, 1⟩, shouldHaveDiscoveredOn := ⟨1990, 1, 1⟩, commencedOn := ⟨2000, 12, 31⟩ } : Case)
#guard !timelyUnderSection ({ kind := ActionKind.restrictionViolation, discoveredOn := ⟨1990, 1, 1⟩, shouldHaveDiscoveredOn := ⟨1990, 1, 1⟩, commencedOn := ⟨2001, 1, 1⟩ } : Case)
#guard timelyUnderSection ({ kind := ActionKind.other, accruedOn := ⟨1990, 1, 1⟩, commencedOn := ⟨2020, 1, 1⟩ } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mesne profits exactly five years (P01): on the same month and day five years later
#guard (timelyUnderSection {kind := ActionKind.mesneProfits, accruedOn := {year := 2010, month := 3, day := 15}, commencedOn := {year := 2015, month := 3, day := 15}} == true)

-- mesne profits one day late (P01): past five years
#guard (timelyUnderSection {kind := ActionKind.mesneProfits, accruedOn := {year := 2010, month := 3, day := 15}, commencedOn := {year := 2015, month := 3, day := 16}} == false)

-- mesne profits one day early (P01): within five years
#guard (timelyUnderSection {kind := ActionKind.mesneProfits, accruedOn := {year := 2010, month := 3, day := 15}, commencedOn := {year := 2015, month := 3, day := 14}} == true)

-- mesne profits year end (P01): exactly five years
#guard (timelyUnderSection {kind := ActionKind.mesneProfits, accruedOn := {year := 2010, month := 12, day := 31}, commencedOn := {year := 2015, month := 12, day := 31}} == true)

-- mesne profits next year (P01): one day over
#guard (timelyUnderSection {kind := ActionKind.mesneProfits, accruedOn := {year := 2010, month := 12, day := 31}, commencedOn := {year := 2016, month := 1, day := 1}} == false)

-- mesne profits before 2001 not saved (P01 P05): pre-2001 saving applies only to restriction actions
#guard (timelyUnderSection {kind := ActionKind.mesneProfits, accruedOn := {year := 1990, month := 1, day := 1}, commencedOn := {year := 2000, month := 12, day := 31}} == false)

-- restriction exactly five years (P02 P03): five years from discovery
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 2010, month := 6, day := 1}, shouldHaveDiscoveredOn := {year := 2010, month := 6, day := 1}, commencedOn := {year := 2015, month := 6, day := 1}} == true)

-- restriction one day late (P02 P03): over five years
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 2010, month := 6, day := 1}, shouldHaveDiscoveredOn := {year := 2010, month := 6, day := 1}, commencedOn := {year := 2015, month := 6, day := 2}} == false)

-- should have discovered earlier, late (P03): runs from 2010-01-10 when it should have been discovered
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 2012, month := 1, day := 10}, shouldHaveDiscoveredOn := {year := 2010, month := 1, day := 10}, commencedOn := {year := 2015, month := 1, day := 11}} == false)

-- should have discovered earlier, on time (P03): exactly five years from 2010-01-10
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 2012, month := 1, day := 10}, shouldHaveDiscoveredOn := {year := 2010, month := 1, day := 10}, commencedOn := {year := 2015, month := 1, day := 10}} == true)

-- actually discovered earlier (P03): runs from actual discovery 2009-05-05
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 2009, month := 5, day := 5}, shouldHaveDiscoveredOn := {year := 2011, month := 5, day := 5}, commencedOn := {year := 2014, month := 5, day := 6}} == false)

-- actually discovered earlier, on time (P03): exactly five years
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 2009, month := 5, day := 5}, shouldHaveDiscoveredOn := {year := 2011, month := 5, day := 5}, commencedOn := {year := 2014, month := 5, day := 5}} == true)

-- restriction commenced 2000-12-31 (P05): not barred if commenced before January 1, 2001
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 1990, month := 1, day := 1}, shouldHaveDiscoveredOn := {year := 1990, month := 1, day := 1}, commencedOn := {year := 2000, month := 12, day := 31}} == true)

-- restriction commenced 2001-01-01 (P05): saving ends; more than five years since 1990
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 1990, month := 1, day := 1}, shouldHaveDiscoveredOn := {year := 1990, month := 1, day := 1}, commencedOn := {year := 2001, month := 1, day := 1}} == false)

-- restriction 2001 within five years (P03 P05): exactly five years from discovery
#guard (timelyUnderSection {kind := ActionKind.restrictionViolation, discoveredOn := {year := 1996, month := 2, day := 1}, shouldHaveDiscoveredOn := {year := 1996, month := 2, day := 1}, commencedOn := {year := 2001, month := 2, day := 1}} == true)

-- other action (P01 P02): section does not limit other actions
#guard (timelyUnderSection {kind := ActionKind.other, accruedOn := {year := 1950, month := 1, day := 1}, commencedOn := {year := 2020, month := 1, day := 1}} == true)

end CaliforniaLaw.CCP.S336

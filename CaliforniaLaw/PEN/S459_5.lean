/-!
# Penal Code § 459.5

Status: **passed**

## The law

Added November 4, 2014, by initiative Proposition 47, Sec. 5.. In force from between 2014-11-04 and 2014-12-24 (exact day not in files).

**P01** (a) Notwithstanding Section 459, shoplifting is defined as entering a commercial establishment with intent to commit larceny while that establishment is open during regular business hours, where the value of the property that is taken or intended to be taken does not exceed nine hundred fifty dollars ($950).

**P02** Any other entry into a commercial establishment with intent to commit larceny is burglary.

**P03** Shoplifting shall be punished as a misdemeanor, except that a person with one or more prior convictions for an offense specified in clause (iv) of subparagraph (C) of paragraph (2) of subdivision (e) of Section 667 or for an offense requiring registration pursuant to subdivision (c) of Section 290 may be punished pursuant to subdivision (h) of Section 1170.

**P04** (b) Any act of shoplifting as defined in subdivision (a) shall be charged as shoplifting.

**P05** No person who is charged with shoplifting may also be charged with burglary or theft of the same property.
-/

/-!
## Choices made where the text is open

- P01 "taken or intended to be taken": I read it as the greater of the two values, so both must be at most $950. A court could read it differently.
- P03 "may be punished pursuant to 1170(h)": the choice is left to the court, so the result is `misdemeanorOr1170h`, not a fixed outcome.
- Entries on 2014-11-04 to 2014-12-23: the in-force day is unknown, so I treated every date from 2014-11-04 on as covered, as the list of facts allows.
- P02 burglary: I read it as any entry with larceny intent into a commercial establishment that is not shoplifting. Entries with no commercial establishment or no larceny intent are `neither`.
- The list of facts has no field for a burglary entry that is not "any other entry" under other burglary rules (for example, entry with intent to commit a felony other than larceny). It is outside this section, so I added nothing.
- Entries dated 2014-11-04 through 2014-12-23: the exact in-force day is not in the files, so no situation uses those dates.
- Entry with larceny intent where both the value taken and the value intended are 0: whether intent to steal nothing of value counts as "intent to commit larceny" is not settled by the words. Left out.
- Charging on entries before the section was in force: the header's "True otherwise" covers this, but the section says nothing about pre-section entries. Left out.
- P05 "also be charged" could be read as only barring burglary/theft *in addition to* shoplifting, not *instead of*. The header settles it (P04 makes the shoplifting charge mandatory, so the other charge is barred either way), so the tests follow the header.
- "Value taken or intended to be taken" when the value taken is more than $950 but the value intended is not (or the other way round): the header settles this as "both must be at most $950", so the tests follow the header.
-/

/-!
## Points a checker marked as unclear or missing

- the in-force day between 2014-11-04 and 2014-12-24 is unknown. The code treats all dates from 2014-11-04 as covered, and Case says those dates are not to be asked.
- otherChargeConcernsSameProperty is a single Bool. An other charge that concerns partly the same property and partly different property cannot be expressed, and P05 would bar only the overlapping part.
- Date is not validated (e.g. month 13 or day 0 are accepted). This does not change any answer for sensible dates.
-/

namespace CaliforniaLaw.PEN.S459_5

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2014. -/
  year : Nat
  /-- Month, 1 to 12. -/
  month : Nat
  /-- Day of month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- How the entry is classified under P01 and P02 (Penal Code 459.5). -/
inductive Classification where
  /-- Shoplifting as defined in P01. -/
  | shoplifting
  /-- Burglary under P02: an entry into a commercial establishment with intent to commit larceny that is not shoplifting. -/
  | burglary
  /-- Neither: the section does not classify the entry as either (for example, no commercial establishment, no larceny intent, or the entry is before the section was in force). -/
  | neither
  deriving DecidableEq, Repr

/-- Punishment for shoplifting under P03. -/
inductive Punishment where
  /-- Must be punished as a misdemeanor only. -/
  | misdemeanorOnly
  /-- May be punished as a misdemeanor, or alternatively under Penal Code 1170(h) (P03 exception for the listed prior convictions). -/
  | misdemeanorOr1170h
  /-- The conduct is not shoplifting (or the section is not in force), so P03 gives no punishment. -/
  | notShoplifting
  deriving DecidableEq, Repr

/-- The facts of one entry into a commercial establishment by one person. -/
structure Case where
  /-- Date of the entry. The section was added in November 2014 and its exact in-force day between 2014-11-04 and 2014-12-24 is unknown. Entries before 2014-11-04 are outside the section (answer: not covered). Entries on or after 2014-12-24 are covered. Dates in between are not to be asked. -/
  entryDate : Date := { year := 2015, month := 1, day := 1 }
  /-- P01, P02: the person entered a commercial establishment. -/
  enteredCommercialEstablishment : Bool := false
  /-- P01, P02: at the time of entry the person intended to commit larceny. -/
  intendedLarceny : Bool := false
  /-- P01: the establishment was open during regular business hours at the time of entry. -/
  openDuringRegularBusinessHours : Bool := false
  /-- P01: value in cents of the property actually taken ($950 = 95000 cents). 0 if nothing was taken. -/
  valueTakenCents : Nat := 0
  /-- P01: value in cents of the property the person intended to take ($950 = 95000 cents). If something was taken and nothing more was intended, equals the value taken. -/
  valueIntendedCents : Nat := 0
  /-- P03: the person has one or more prior convictions for an offense specified in Penal Code 667(e)(2)(C)(iv). -/
  priorConviction667e2C4 : Bool := false
  /-- P03: the person has one or more prior convictions for an offense requiring registration under Penal Code 290(c). -/
  priorConviction290c : Bool := false
  /-- P05: the other charge being considered (burglary or theft) concerns the same property as the shoplifting act. False if it concerns different property. -/
  otherChargeConcernsSameProperty : Bool := true
  deriving DecidableEq, Repr

/-- True if the entry date is before 2014-11-04, i.e. before the section could be in force.
    Plainest reading: dates from 2014-11-04 on are covered (the unknown in-force day is not asked). -/
def beforeInForce (d : Date) : Bool :=
  d.year < 2014 || (d.year == 2014 && (d.month < 11 || (d.month == 11 && d.day < 4)))

/-- P01: "entering a commercial establishment with intent to commit larceny while that
    establishment is open during regular business hours, where the value of the property that
    is taken or intended to be taken does not exceed nine hundred fifty dollars ($950)."
    "Taken or intended to be taken" is read as the greater of the two: both must be at most 95000 cents. -/
def isShoplifting (c : Case) : Bool :=
  !beforeInForce c.entryDate &&
  c.enteredCommercialEstablishment &&
  c.intendedLarceny &&
  c.openDuringRegularBusinessHours &&
  c.valueTakenCents ≤ 95000 &&
  c.valueIntendedCents ≤ 95000

/-- P01: "shoplifting is defined as entering a commercial establishment with intent to commit larceny ..."
    P02: "Any other entry into a commercial establishment with intent to commit larceny is burglary." -/
def classify (c : Case) : Classification :=
  if beforeInForce c.entryDate then Classification.neither
  else if isShoplifting c then Classification.shoplifting
  else if c.enteredCommercialEstablishment && c.intendedLarceny then Classification.burglary
  else Classification.neither

/-- P03: "Shoplifting shall be punished as a misdemeanor, except that a person with one or more prior
    convictions for an offense specified in clause (iv) of subparagraph (C) of paragraph (2) of
    subdivision (e) of Section 667 or for an offense requiring registration pursuant to subdivision (c)
    of Section 290 may be punished pursuant to subdivision (h) of Section 1170."
    The "or" is read as either prior conviction being enough. -/
def punishment (c : Case) : Punishment :=
  if isShoplifting c then
    if c.priorConviction667e2C4 || c.priorConviction290c then Punishment.misdemeanorOr1170h
    else Punishment.misdemeanorOnly
  else Punishment.notShoplifting

/-- P04: "Any act of shoplifting as defined in subdivision (a) shall be charged as shoplifting."
    P05: "No person who is charged with shoplifting may also be charged with burglary or theft of the same property."
    So a burglary or theft charge is barred only for shoplifting and the same property. -/
def mayChargeBurglaryOrTheft (c : Case) : Bool :=
  !(isShoplifting c && c.otherChargeConcernsSameProperty)

-- Tests
private def base : Case :=
  { enteredCommercialEstablishment := true, intendedLarceny := true,
    openDuringRegularBusinessHours := true, valueTakenCents := 95000, valueIntendedCents := 95000 }

-- exactly $950: shoplifting
#guard classify base == Classification.shoplifting
-- one cent over taken: burglary
#guard classify { base with valueTakenCents := 95001 } == Classification.burglary
-- one cent over intended: burglary
#guard classify { base with valueIntendedCents := 95001 } == Classification.burglary
-- one cent under: shoplifting
#guard classify { base with valueTakenCents := 94999, valueIntendedCents := 94999 } == Classification.shoplifting
-- closed: burglary
#guard classify { base with openDuringRegularBusinessHours := false } == Classification.burglary
-- no larceny intent: neither
#guard classify { base with intendedLarceny := false } == Classification.neither
-- before in force (2014-11-03): neither; 2014-11-04: covered
#guard classify { base with entryDate := { year := 2014, month := 11, day := 3 } } == Classification.neither
#guard classify { base with entryDate := { year := 2014, month := 11, day := 4 } } == Classification.shoplifting
-- punishment
#guard punishment base == Punishment.misdemeanorOnly
#guard punishment { base with priorConviction290c := true } == Punishment.misdemeanorOr1170h
#guard punishment { base with priorConviction667e2C4 := true } == Punishment.misdemeanorOr1170h
#guard punishment { base with valueTakenCents := 95001, priorConviction290c := true } == Punishment.notShoplifting
-- charging
#guard mayChargeBurglaryOrTheft base == false
#guard mayChargeBurglaryOrTheft { base with otherChargeConcernsSameProperty := false } == true
#guard mayChargeBurglaryOrTheft { base with valueTakenCents := 95001 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $950 taken and intended, open (P01): does not exceed $950
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95000, valueIntendedCents := 95000} : Case) == Classification.shoplifting)

-- $950.01 taken and intended (P01 P02): exceeds $950, so other entry with larceny intent is burglary
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95001, valueIntendedCents := 95001} : Case) == Classification.burglary)

-- $949.99 taken and intended (P01): under $950
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 94999, valueIntendedCents := 94999} : Case) == Classification.shoplifting)

-- $500 taken but $950.01 intended (P01 P02): value intended to be taken exceeds $950
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 50000, valueIntendedCents := 95001} : Case) == Classification.burglary)

-- $950.01 taken but $500 intended (P01 P02): value taken exceeds $950 (both must be at most $950)
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95001, valueIntendedCents := 50000} : Case) == Classification.burglary)

-- nothing taken, $950 intended (P01): entry with intent suffices; intended value does not exceed $950
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 0, valueIntendedCents := 95000} : Case) == Classification.shoplifting)

-- closed establishment, $10 (P01 P02): not open during regular business hours, so other entry is burglary
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := false, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Classification.burglary)

-- no larceny intent (P01 P02): both P01 and P02 need intent to commit larceny
#guard (classify ({enteredCommercialEstablishment := true, intendedLarceny := false, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Classification.neither)

-- not a commercial establishment (P01 P02): both P01 and P02 need entry into a commercial establishment
#guard (classify ({enteredCommercialEstablishment := false, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Classification.neither)

-- entry on 2014-12-24 (P01): section in force by 2014-12-24
#guard (classify ({entryDate := {year := 2014, month := 12, day := 24}, enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Classification.shoplifting)

-- entry on 2014-11-03 (P01): before the section was added
#guard (classify ({entryDate := {year := 2014, month := 11, day := 3}, enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Classification.neither)

-- punishment: shoplifting, no priors (P01 P03): shoplifting punished as misdemeanor
#guard (punishment ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95000, valueIntendedCents := 95000} : Case) == Punishment.misdemeanorOnly)

-- punishment: shoplifting, 667(e)(2)(C)(iv) prior (P01 P03): exception for 667(e)(2)(C)(iv) prior
#guard (punishment ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000, priorConviction667e2C4 := true} : Case) == Punishment.misdemeanorOr1170h)

-- punishment: shoplifting, 290(c) prior (P01 P03): exception for 290(c) registrable prior
#guard (punishment ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000, priorConviction290c := true} : Case) == Punishment.misdemeanorOr1170h)

-- punishment: shoplifting, both priors (P01 P03): either prior triggers the exception
#guard (punishment ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000, priorConviction667e2C4 := true, priorConviction290c := true} : Case) == Punishment.misdemeanorOr1170h)

-- punishment: $950.01 with prior (P01 P02 P03): over $950 is not shoplifting, so P03 does not apply
#guard (punishment ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95001, valueIntendedCents := 95001, priorConviction667e2C4 := true} : Case) == Punishment.notShoplifting)

-- punishment: closed store, no priors (P01 P02 P03): burglary, not shoplifting
#guard (punishment ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := false, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Punishment.notShoplifting)

-- punishment: entry 2014-11-03 (P01 P03): section not in force
#guard (punishment ({entryDate := {year := 2014, month := 11, day := 3}, enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == Punishment.notShoplifting)

-- charge: shoplifting, same property (P01 P04 P05): must be charged as shoplifting; no burglary or theft of same property
#guard (mayChargeBurglaryOrTheft ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000, otherChargeConcernsSameProperty := true} : Case) == false)

-- charge: exactly $950, same property (P01 P04 P05): $950 is shoplifting; same property is the default
#guard (mayChargeBurglaryOrTheft ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95000, valueIntendedCents := 95000} : Case) == false)

-- charge: shoplifting, different property (P01 P04 P05): P05 bars only charges for the same property
#guard (mayChargeBurglaryOrTheft ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000, otherChargeConcernsSameProperty := false} : Case) == true)

-- charge: $950.01, same property (P01 P02 P05): not shoplifting, so P04/P05 do not bar the charge
#guard (mayChargeBurglaryOrTheft ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 95001, valueIntendedCents := 95001, otherChargeConcernsSameProperty := true} : Case) == true)

-- charge: shoplifting with priors, same property (P01 P03 P04 P05): priors change punishment only, not the charging bar
#guard (mayChargeBurglaryOrTheft ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := true, valueTakenCents := 1000, valueIntendedCents := 1000, priorConviction667e2C4 := true, priorConviction290c := true} : Case) == false)

-- charge: closed store, same property (P01 P02 P05): burglary, not shoplifting, so no bar
#guard (mayChargeBurglaryOrTheft ({enteredCommercialEstablishment := true, intendedLarceny := true, openDuringRegularBusinessHours := false, valueTakenCents := 1000, valueIntendedCents := 1000} : Case) == true)

end CaliforniaLaw.PEN.S459_5

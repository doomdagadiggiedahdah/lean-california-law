/-!
# Civil Code § 1745.5

Status: **passed**

## The law

Stats. 1988, Ch. 819, Sec. 5. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) Any person performing or proposing to perform an act in violation of this title within this state may be enjoined in any court of competent jurisdiction.

**P02** (b) Actions for injunction pursuant to this title may be prosecuted by the following persons:

**P03** (1) The Attorney General.

**P04** (2) Any district attorney.

**P05** (3) Any city attorney.
(4) With the consent of the district attorney, a city prosecutor in any city or city and county having a full-time city prosecutor in the name of the people of the State of California upon their own complaint, or upon the complaint of any board, officer, person, corporation, or association.

**P06** (5) Any person acting in his or her own interests, or in the interests of the members of a corporation or association, or in the interests of the general public.

**P07** (c) Any person who violates any provision of this title may also be liable for a civil penalty not to exceed one thousand dollars ($1,000) for each violation, which may be assessed and recovered in a civil action brought in the name of the people of the State of California by the Attorney General or by any district attorney or any city attorney, and, with the consent of the
district attorney, by a city prosecutor in any city or city and county having a full-time city prosecutor in any court of competent jurisdiction.

**P08** If the action is brought by the Attorney General, one-half of the penalty collected shall be paid to the treasurer of the county in which the judgment was entered, and one-half to the General Fund.

**P09** If brought by a district attorney, the penalty collected shall be paid to the treasurer of the county in which the judgment was entered.

**P10** If brought by a city attorney or city prosecutor, one-half of the penalty collected shall be paid to the treasurer of the city in which the judgment was entered, and one-half to the treasurer of the county in which the judgment was entered.

**P11** (d) Any person who violates any provision of this title may also be liable for a civil penalty surcharge not to exceed one thousand dollars ($1,000) for each violation which shall be assessed
and recovered in the manner provided in subdivision (c).

**P12** Any penalty surcharge collected shall be applied to the costs of enforcing this title by the prosecuting officer.
-/

/-!
## Choices made where the text is open

- Odd cents when splitting the collected penalty in half: the header says the county share rounds down, so the odd cent goes to the other recipient. Confirm.
- Surcharge (d) is treated as recoverable by exactly the same plaintiffs as the penalty (c), because it is "recovered in the manner provided in subdivision (c)". Confirm.
- Whether a city attorney also needs a full-time city prosecutor or DA consent: read as no, because those conditions are worded only for the city prosecutor.
- If a city prosecutor lacking consent or a full-time post somehow collected money, the county share is modelled as 0. Confirm.
- Injunction provisions (P01-P06) and the use of surcharge money (P12) are not modelled.
- County share when a penalty was collected by a plaintiff who could not bring the action (private person, or a prosecutor without consent): the section does not say.
- Halving an odd number of cents: the section does not say how to round.
-/

/-!
## Points a checker marked as unclear or missing

- P08/P10 split an odd-cent collected penalty in half; the code rounds the county's half down. The section says nothing about rounding.
- P01-P06 (who may seek an injunction, including private persons under P06), P12 (surcharge goes to the prosecuting officer's enforcement costs), and the city/General Fund shares are not computed. Only the penalty/surcharge caps and the county share are modeled.
-/

namespace CaliforniaLaw.CIV.S1745_5

/-- Who brings a civil penalty action (P05, P07). -/
inductive Plaintiff where
  /-- The Attorney General. -/
  | attorneyGeneral
  /-- A district attorney. -/
  | districtAttorney
  /-- A city attorney. -/
  | cityAttorney
  /-- A city prosecutor (P07). -/
  | cityProsecutor
  /-- Anyone else (private person etc.). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a civil penalty action under this title (all money in cents). -/
structure Case where
  /-- Number of violations of the title proved (P07, P11). -/
  violations : Nat := 0
  /-- Who brought the action (P07). -/
  plaintiff : Plaintiff := Plaintiff.attorneyGeneral
  /-- True if the city prosecutor acts with the consent of the district attorney (P07). -/
  prosecutorHasDAConsent : Bool := false
  /-- True if the city or city and county has a full-time city prosecutor (P07). -/
  cityHasFullTimeProsecutor : Bool := false
  /-- Total civil penalty collected (not surcharge), in cents (P08-P10). -/
  collectedPenaltyCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total civil penalty in cents under subdivision (c) ($1,000 per violation); 0 if the plaintiff is not allowed to recover
the penalty (a city prosecutor needs DA consent and a full-time city prosecutor; other plaintiffs may not). Excludes the surcharge. -/
-- (c) "may also be liable for a civil penalty not to exceed one thousand dollars ($1,000) for each violation, which may be
-- assessed and recovered in a civil action brought in the name of the people of the State of California by the Attorney General
-- or by any district attorney or any city attorney, and, with the consent of the district attorney, by a city prosecutor in any
-- city or city and county having a full-time city prosecutor"
-- Reading: the consent and full-time conditions attach only to the city prosecutor.
def maxCivilPenaltyCents (c : Case) : Nat :=
  let allowed : Bool :=
    match c.plaintiff with
    | Plaintiff.attorneyGeneral => true
    | Plaintiff.districtAttorney => true
    | Plaintiff.cityAttorney => true
    | Plaintiff.cityProsecutor => c.prosecutorHasDAConsent && c.cityHasFullTimeProsecutor
    | Plaintiff.other => false
  if allowed then c.violations * 100000 else 0

/-- Maximum civil penalty surcharge in cents under subdivision (d) ($1,000 per violation), recoverable in the same manner as (c); 0 if not recoverable. -/
-- (d) "a civil penalty surcharge not to exceed one thousand dollars ($1,000) for each violation which shall be assessed
-- and recovered in the manner provided in subdivision (c)."
def maxSurchargeCents (c : Case) : Nat :=
  let allowed : Bool :=
    match c.plaintiff with
    | Plaintiff.attorneyGeneral => true
    | Plaintiff.districtAttorney => true
    | Plaintiff.cityAttorney => true
    | Plaintiff.cityProsecutor => c.prosecutorHasDAConsent && c.cityHasFullTimeProsecutor
    | Plaintiff.other => false
  if allowed then c.violations * 100000 else 0

/-- Cents of `collectedPenaltyCents` payable to the county treasurer (AG: half; DA: all; city attorney/prosecutor: half). Excludes the surcharge; rounds down. -/
-- "If the action is brought by the Attorney General, one-half of the penalty collected shall be paid to the treasurer of the
-- county ..., and one-half to the General Fund. If brought by a district attorney, the penalty collected shall be paid to the
-- treasurer of the county ... If brought by a city attorney or city prosecutor, one-half ... to the treasurer of the city ...,
-- and one-half to the treasurer of the county"
-- A city prosecutor who may not bring the action yields 0. Odd cent rounds down for the county (header).
def countyShareCents (c : Case) : Nat :=
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => c.collectedPenaltyCents / 2
  | Plaintiff.districtAttorney => c.collectedPenaltyCents
  | Plaintiff.cityAttorney => c.collectedPenaltyCents / 2
  | Plaintiff.cityProsecutor =>
      if c.prosecutorHasDAConsent && c.cityHasFullTimeProsecutor then c.collectedPenaltyCents / 2 else 0
  | Plaintiff.other => 0

#guard maxCivilPenaltyCents { violations := 3 } == 300000
#guard maxCivilPenaltyCents { violations := 0 } == 0
#guard maxCivilPenaltyCents { violations := 1, plaintiff := Plaintiff.cityProsecutor } == 0
#guard maxCivilPenaltyCents { violations := 1, plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := true } == 0
#guard maxCivilPenaltyCents { violations := 1, plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := true, cityHasFullTimeProsecutor := true } == 100000
#guard maxCivilPenaltyCents { violations := 2, plaintiff := Plaintiff.other } == 0
#guard maxCivilPenaltyCents { violations := 2, plaintiff := Plaintiff.cityAttorney } == 200000
#guard maxSurchargeCents { violations := 2, plaintiff := Plaintiff.districtAttorney } == 200000
#guard maxSurchargeCents { violations := 2, plaintiff := Plaintiff.other } == 0
#guard countyShareCents { plaintiff := Plaintiff.attorneyGeneral, collectedPenaltyCents := 1001 } == 500
#guard countyShareCents { plaintiff := Plaintiff.districtAttorney, collectedPenaltyCents := 1001 } == 1001
#guard countyShareCents { plaintiff := Plaintiff.cityAttorney, collectedPenaltyCents := 1001 } == 500
#guard countyShareCents { plaintiff := Plaintiff.cityProsecutor, collectedPenaltyCents := 1000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- AG three violations (P07): $1,000 each
#guard (maxCivilPenaltyCents { violations := 3, plaintiff := Plaintiff.attorneyGeneral } == 300000)

-- DA one violation (P07): $1,000
#guard (maxCivilPenaltyCents { violations := 1, plaintiff := Plaintiff.districtAttorney } == 100000)

-- city attorney two violations (P07): $2,000
#guard (maxCivilPenaltyCents { violations := 2, plaintiff := Plaintiff.cityAttorney } == 200000)

-- city prosecutor with consent and full-time (P07): $5,000
#guard (maxCivilPenaltyCents { violations := 5, plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := true, cityHasFullTimeProsecutor := true } == 500000)

-- city prosecutor, no full-time prosecutor (P07): requires full-time city prosecutor
#guard (maxCivilPenaltyCents { violations := 5, plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := true, cityHasFullTimeProsecutor := false } == 0)

-- city prosecutor, no consent (P07): requires DA consent
#guard (maxCivilPenaltyCents { violations := 5, plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := false, cityHasFullTimeProsecutor := true } == 0)

-- private person (P06 P07): private persons may only seek injunctions
#guard (maxCivilPenaltyCents { violations := 4, plaintiff := Plaintiff.other } == 0)

-- AG zero violations (P07): no violations
#guard (maxCivilPenaltyCents { violations := 0, plaintiff := Plaintiff.attorneyGeneral } == 0)

-- surcharge AG two (P11): $1,000 each
#guard (maxSurchargeCents { violations := 2, plaintiff := Plaintiff.attorneyGeneral } == 200000)

-- surcharge DA seven (P11): $7,000
#guard (maxSurchargeCents { violations := 7, plaintiff := Plaintiff.districtAttorney } == 700000)

-- surcharge prosecutor with consent and full-time (P07 P11): same manner as (c)
#guard (maxSurchargeCents { violations := 3, plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := true, cityHasFullTimeProsecutor := true } == 300000)

-- surcharge prosecutor no consent (P07 P11): same manner as (c)
#guard (maxSurchargeCents { violations := 3, plaintiff := Plaintiff.cityProsecutor, cityHasFullTimeProsecutor := true } == 0)

-- surcharge private person (P11): same manner as (c)
#guard (maxSurchargeCents { violations := 3, plaintiff := Plaintiff.other } == 0)

-- AG county half (P08): half to county
#guard (countyShareCents { plaintiff := Plaintiff.attorneyGeneral, collectedPenaltyCents := 100000 } == 50000)

-- DA county all (P09): all to county
#guard (countyShareCents { plaintiff := Plaintiff.districtAttorney, collectedPenaltyCents := 250000 } == 250000)

-- city attorney county half (P10): half to county
#guard (countyShareCents { plaintiff := Plaintiff.cityAttorney, collectedPenaltyCents := 300000 } == 150000)

-- city prosecutor county half (P10): half to county
#guard (countyShareCents { plaintiff := Plaintiff.cityProsecutor, prosecutorHasDAConsent := true, cityHasFullTimeProsecutor := true, collectedPenaltyCents := 80000 } == 40000)

-- AG nothing collected (P08): half of zero
#guard (countyShareCents { plaintiff := Plaintiff.attorneyGeneral, collectedPenaltyCents := 0 } == 0)

end CaliforniaLaw.CIV.S1745_5

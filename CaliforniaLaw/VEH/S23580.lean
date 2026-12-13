/-!
# Vehicle Code § 23580

Status: **passed**

## The law

Stats. 2002, Ch. 664, Sec. 223 (AB 3034, 2001-02 session). In force from 2003-01-01.

**P01** (a) If any person is convicted of a violation of Section 23152 or 23153 and the offense was a second or subsequent offense punishable under Section 23540, 23546, 23550, 23550.5, 23560, or 23566, the court shall require that any term of imprisonment that is imposed include at least one period of not less than 48 consecutive hours of imprisonment or, in the alternative and notwithstanding Section 4024.2 of the Penal Code, that the person serve not less than 10 days of community service.

**P02** (b) Notwithstanding any other provision of law, except Section 2900.5 of the Penal Code, unless the court expressly finds in the circumstances that the punishment inflicted would be cruel or unusual punishment prohibited by Section 17 of Article I of the California Constitution, no court or person to whom a person is remanded for execution of sentence shall release, or permit the release of, a person from the requirements of subdivision (a), including, but not limited to, any work-release program, weekend service of sentence program, diversion or treatment program, or otherwise.

**P03** (c) For the purposes of this section, “imprisonment” means confinement in a jail, in a minimum security facility, or in an inpatient rehabilitation facility, as provided in Part 1309 (commencing with Section 1309.1) of Title 23 of the Code of Federal Regulations.
-/

/-!
## Choices made where the text is open

- If no term of imprisonment is imposed, does the 10-day community service alternative still apply on its own? The rule gives 0 for both, since the requirement is about "any term of imprisonment that is imposed".
- Does the bar on release in (b) reach release from the community service alternative as well as from the 48-hour period? Read as yes (any release from subdivision (a)).
- Do the Penal Code 2900.5 exception and the cruel-or-unusual finding each lift the bar alone? Read as yes (either one).
- The header field name crueOrUnusualFinding is misspelled; kept unchanged.
- Second offense where no term of imprisonment is imposed (termImposed false): whether the 48-hour minimum is 0 or still 48, and whether community service still applies at 10 days.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - one could read 'any term of imprisonment that is imposed' as making the requirement vacuous when no term is imposed, but that would leave the 'in the alternative ... community service' limb without work to do.
- audit 1 case 0: One reading treats the 10-day community service clause as a stand-alone alternative minimum for every second-or-subsequent offender, so it applies (10) even when no jail term is imposed. The other reading ties the whole mandate to 'any term of imprisonment that is imposed': with no term, the first branch is vacuously met and nothing requires community service (0). Both readings fit the words.
- audit 1 case 1: If subdivision (a) still requires 48 hours or 10 days of community service from a repeat offender with no imposed term, its requirements apply and release is barred (false). If (a) bites only on 'any term of imprisonment that is imposed', its requirements do not apply when no term is imposed, so release is allowed (true). The text supports either reading.
- P03 - the Case cannot express whether the 48 hours were actually served consecutively in a qualifying facility; countsAsImprisonment is separate from the requirement.
-/

namespace CaliforniaLaw.VEH.S23580

/-- Where a person is confined (P03). -/
inductive Facility where
  /-- A jail. -/
  | jail
  /-- A minimum security facility. -/
  | minimumSecurity
  /-- An inpatient rehabilitation facility as provided in Part 1309 of Title 23 CFR. -/
  | inpatientRehab
  /-- Any other place, e.g. home confinement. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a conviction and sentence. -/
structure Case where
  /-- P01: convicted of a violation of Section 23152 or 23153. -/
  convicted : Bool := true
  /-- P01: the offense was a second or subsequent offense punishable under 23540, 23546, 23550, 23550.5, 23560 or 23566. -/
  secondOrSubsequent : Bool := false
  /-- P01: the court imposes a term of imprisonment. -/
  termImposed : Bool := true
  /-- P02: the court expressly found that the punishment would be cruel or unusual punishment under Section 17, Article I of the California Constitution. -/
  crueOrUnusualFinding : Bool := false
  /-- P02: the release or credit in question is given under Penal Code Section 2900.5 (credit for time in custody), the one statutory exception to the bar on release. -/
  releaseUnderPenalCode2900_5 : Bool := false
  /-- P03: the place of confinement. -/
  facility : Facility := .jail
  deriving DecidableEq, Repr

/-- Helper: the subdivision (a) requirement applies. -/
/- (a) "If any person is convicted of a violation of Section 23152 or 23153 and the offense was a second or
   subsequent offense punishable under Section 23540, ... the court shall require that any term of imprisonment
   that is imposed include at least one period of not less than 48 consecutive hours of imprisonment or, in the
   alternative ..., that the person serve not less than 10 days of community service."
   Reading: it applies only when a term is imposed (it governs "any term of imprisonment that is imposed"). -/
def requirementApplies (c : Case) : Bool :=
  c.convicted && c.secondOrSubsequent && c.termImposed

/-- Minimum hours in one consecutive period of imprisonment that the term must include (P01), in hours; 0 if no such requirement.
This is the alternative to community service; it does not say which one applies. -/
/- "at least one period of not less than 48 consecutive hours of imprisonment" -/
def minConsecutiveHours (c : Case) : Nat :=
  if requirementApplies c then 48 else 0

/-- Minimum days of community service that may be served instead of the 48-hour period (P01), in days; 0 if no such requirement. -/
/- "or, in the alternative and notwithstanding Section 4024.2 of the Penal Code, that the person serve not less
   than 10 days of community service." -/
def minCommunityServiceDays (c : Case) : Nat :=
  if requirementApplies c then 10 else 0

/-- Whether anyone may release the person from the requirements of subdivision (a) (work release, diversion etc.) under (b):
only if the court expressly found cruel or unusual punishment, or the release is under Penal Code 2900.5. True if the requirements do not apply. -/
/- (b) "Notwithstanding any other provision of law, except Section 2900.5 of the Penal Code, unless the court
   expressly finds in the circumstances that the punishment inflicted would be cruel or unusual punishment ...,
   no court or person ... shall release, or permit the release of, a person from the requirements of
   subdivision (a)". Both the exception and the finding lift the bar; either alone is enough. -/
def releaseAllowed (c : Case) : Bool :=
  !requirementApplies c || c.crueOrUnusualFinding || c.releaseUnderPenalCode2900_5

/-- Whether confinement in the facility counts as "imprisonment" under (c). -/
/- (c) "'imprisonment' means confinement in a jail, in a minimum security facility, or in an inpatient
   rehabilitation facility" -/
def countsAsImprisonment (c : Case) : Bool :=
  match c.facility with
  | Facility.jail => true
  | Facility.minimumSecurity => true
  | Facility.inpatientRehab => true
  | Facility.other => false

def repeatCase : Case := { secondOrSubsequent := true }

#guard minConsecutiveHours repeatCase = 48
#guard minCommunityServiceDays repeatCase = 10
#guard minConsecutiveHours {} = 0
#guard minCommunityServiceDays {} = 0
#guard minConsecutiveHours { repeatCase with convicted := false } = 0
#guard minConsecutiveHours { repeatCase with termImposed := false } = 0
#guard minCommunityServiceDays { repeatCase with termImposed := false } = 0
#guard releaseAllowed repeatCase = false
#guard releaseAllowed { repeatCase with crueOrUnusualFinding := true } = true
#guard releaseAllowed { repeatCase with releaseUnderPenalCode2900_5 := true } = true
#guard releaseAllowed {} = true
#guard countsAsImprisonment { facility := .jail } = true
#guard countsAsImprisonment { facility := .minimumSecurity } = true
#guard countsAsImprisonment { facility := .inpatientRehab } = true
#guard countsAsImprisonment { facility := .other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first offense: no 48-hour minimum (P01): applies only to second or subsequent offense
#guard (minConsecutiveHours {secondOrSubsequent := false} == 0)

-- first offense: no community service minimum (P01): applies only to second or subsequent offense
#guard (minCommunityServiceDays {secondOrSubsequent := false} == 0)

-- second offense: 48 hours (P01): at least one period not less than 48 consecutive hours
#guard (minConsecutiveHours {secondOrSubsequent := true} == 48)

-- second offense: 10 days service (P01): not less than 10 days community service
#guard (minCommunityServiceDays {secondOrSubsequent := true} == 10)

-- not convicted: no hours (P01): requires conviction under 23152/23153
#guard (minConsecutiveHours {convicted := false, secondOrSubsequent := true} == 0)

-- not convicted: no service (P01): requires conviction
#guard (minCommunityServiceDays {convicted := false, secondOrSubsequent := true} == 0)

-- second offense, no exception: no release (P02): no release from (a)
#guard (releaseAllowed {secondOrSubsequent := true} == false)

-- second offense, cruel or unusual finding (P02): express finding exception
#guard (releaseAllowed {secondOrSubsequent := true, crueOrUnusualFinding := true} == true)

-- second offense, Penal Code 2900.5 credit (P02): 2900.5 exception
#guard (releaseAllowed {secondOrSubsequent := true, releaseUnderPenalCode2900_5 := true} == true)

-- second offense, both exceptions (P02): either exception suffices
#guard (releaseAllowed {secondOrSubsequent := true, crueOrUnusualFinding := true, releaseUnderPenalCode2900_5 := true} == true)

-- first offense: release not barred (P01 P02): requirements of (a) do not apply
#guard (releaseAllowed {secondOrSubsequent := false} == true)

-- not convicted: release not barred (P01 P02): requirements of (a) do not apply
#guard (releaseAllowed {convicted := false, secondOrSubsequent := true} == true)

-- jail counts (P03): confinement in a jail
#guard (countsAsImprisonment {facility := Facility.jail} == true)

-- minimum security counts (P03): minimum security facility
#guard (countsAsImprisonment {facility := Facility.minimumSecurity} == true)

-- inpatient rehab counts (P03): inpatient rehabilitation facility
#guard (countsAsImprisonment {facility := Facility.inpatientRehab} == true)

-- other place does not count (P03): not listed
#guard (countsAsImprisonment {facility := Facility.other} == false)

end CaliforniaLaw.VEH.S23580

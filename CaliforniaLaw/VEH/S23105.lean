/-!
# Vehicle Code § 23105

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 610 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) A person convicted of reckless driving in violation of Section 23103 that proximately causes one or more of the injuries specified in subdivision (b) to a person other than the driver, shall be punished by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code, or by imprisonment in a county jail for not less than 30 days nor more than six months, or by a fine of not less than two hundred twenty dollars ($220) nor more than one thousand dollars ($1,000), or by both that fine and imprisonment.

**P02** (b) This section applies to all of the following injuries:

**P03** (1) A loss of consciousness.

**P04** (2) A concussion.
(3) A bone fracture.

**P05** (4) A protracted loss or impairment of function of a bodily member or organ.

**P06** (5) A wound requiring extensive suturing.

**P07** (6) A serious disfigurement.

**P08** (7) Brain injury.
(8) Paralysis.

**P09** (c) This section does not preclude or prohibit prosecution under any other provision of law.
-/

/-!
## Choices made where the text is open

- Penal Code 1170(h) imprisonment (first alternative in P01) is not modelled; its terms are not in this section.
- The fine and jail bounds are bounds of each alternative ("or ... or ... or both"); a sentence need not include both. Is the minimum jail term required only if jail is chosen? Assumed yes.
- "protracted", "extensive" and "serious" (P05-P07) are left to the court; the asker must classify the injury.
- "Six months" is counted as 180 days (as the header says).
- Header only holds one injury level per case; if several listed injuries occur, the asker picks any one.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'six months' is counted as 180 days in maxJailDays; a calendar-month count could give 181-184 days.
- P01 imprisonment under Penal Code 1170(h) has no range in this section and is not modeled; the jail and fine functions cover only the county-jail and fine options.
- Case.injury holds a single injury; since any one listed injury (P03-P08) triggers the section, this does not change any answer.
-/

namespace CaliforniaLaw.VEH.S23105

/-- Injuries listed in subdivision (b) (P02-P08). `none` means no listed injury. -/
inductive ListedInjury where
  | none
  | lossOfConsciousness
  | concussion
  | boneFracture
  | protractedLossOfFunction
  | woundExtensiveSuturing
  | seriousDisfigurement
  | brainInjury
  | paralysis
  deriving DecidableEq, Repr

/-- The facts of one conviction under Section 23105. -/
structure Case where
  /-- Person was convicted of reckless driving under Section 23103 (P01). -/
  convictedRecklessDriving : Bool := false
  /-- Most serious listed injury proximately caused by the reckless driving (P01, P02-P08). -/
  injury : ListedInjury := ListedInjury.none
  /-- The injured person was someone other than the driver (P01). -/
  injuredIsNotDriver : Bool := true
  deriving DecidableEq, Repr

/- (b) "This section applies to all of the following injuries: (1) A loss of consciousness.
(2) A concussion. (3) A bone fracture. (4) A protracted loss or impairment of function of a
bodily member or organ. (5) A wound requiring extensive suturing. (6) A serious disfigurement.
(7) Brain injury. (8) Paralysis." -/
def hasListedInjury (i : ListedInjury) : Bool :=
  match i with
  | ListedInjury.none => false
  | _ => true

/- (a) "A person convicted of reckless driving in violation of Section 23103 that proximately
causes one or more of the injuries specified in subdivision (b) to a person other than the
driver, shall be punished ..." -/
def applies (c : Case) : Bool :=
  c.convictedRecklessDriving && hasListedInjury c.injury && c.injuredIsNotDriver

/-- Minimum fine in cents for the fine alternative of the sentence (P01: $220 minimum).
Returns 0 if this section does not apply. Does NOT cover other prosecutions (P09) or the
Penal Code 1170(h) imprisonment option. -/
/- "a fine of not less than two hundred twenty dollars ($220)" -/
def minFineCents (c : Case) : Nat :=
  if applies c then 22000 else 0

/-- Maximum fine in cents (P01: $1,000). Returns 0 if this section does not apply.
Does NOT cover other prosecutions (P09). -/
/- "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat :=
  if applies c then 100000 else 0

/-- Minimum county jail term in days if jail is imposed (P01: 30 days). Returns 0 if this
section does not apply. Does NOT cover Penal Code 1170(h) imprisonment. -/
/- "imprisonment in a county jail for not less than 30 days" -/
def minJailDays (c : Case) : Nat :=
  if applies c then 30 else 0

/-- Maximum county jail term in days (P01: six months, counted as 180 days). Returns 0 if
this section does not apply. Does NOT cover Penal Code 1170(h) imprisonment. -/
/- "nor more than six months" (counted as 180 days) -/
def maxJailDays (c : Case) : Nat :=
  if applies c then 180 else 0

#guard minFineCents { convictedRecklessDriving := true, injury := ListedInjury.concussion } == 22000
#guard maxFineCents { convictedRecklessDriving := true, injury := ListedInjury.concussion } == 100000
#guard minJailDays { convictedRecklessDriving := true, injury := ListedInjury.boneFracture } == 30
#guard maxJailDays { convictedRecklessDriving := true, injury := ListedInjury.paralysis } == 180
#guard minJailDays { convictedRecklessDriving := true, injury := ListedInjury.none } == 0
#guard maxFineCents { convictedRecklessDriving := false, injury := ListedInjury.brainInjury } == 0
#guard minFineCents { convictedRecklessDriving := true, injury := ListedInjury.brainInjury, injuredIsNotDriver := false } == 0
#guard maxJailDays { convictedRecklessDriving := true, injury := ListedInjury.lossOfConsciousness } == 180
#guard minJailDays { convictedRecklessDriving := true, injury := ListedInjury.seriousDisfigurement } == 30
#guard maxFineCents { convictedRecklessDriving := true, injury := ListedInjury.woundExtensiveSuturing } == 100000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- concussion min fine (P01 P04): fine not less than $220
#guard (minFineCents {convictedRecklessDriving := true, injury := ListedInjury.concussion} == 22000)

-- paralysis max fine (P01 P08): fine not more than $1,000
#guard (maxFineCents {convictedRecklessDriving := true, injury := ListedInjury.paralysis} == 100000)

-- bone fracture min jail (P01 P04): county jail not less than 30 days
#guard (minJailDays {convictedRecklessDriving := true, injury := ListedInjury.boneFracture} == 30)

-- brain injury max jail (P01 P08): not more than six months = 180 days
#guard (maxJailDays {convictedRecklessDriving := true, injury := ListedInjury.brainInjury} == 180)

-- loss of consciousness max jail (P01 P03): listed injury (1)
#guard (maxJailDays {convictedRecklessDriving := true, injury := ListedInjury.lossOfConsciousness} == 180)

-- protracted loss of function min fine (P01 P05): listed injury (4)
#guard (minFineCents {convictedRecklessDriving := true, injury := ListedInjury.protractedLossOfFunction} == 22000)

-- extensive suturing max fine (P01 P06): listed injury (5)
#guard (maxFineCents {convictedRecklessDriving := true, injury := ListedInjury.woundExtensiveSuturing} == 100000)

-- serious disfigurement min jail (P01 P07): listed injury (6)
#guard (minJailDays {convictedRecklessDriving := true, injury := ListedInjury.seriousDisfigurement} == 30)

-- not convicted (P01): section applies only to a person convicted under 23103
#guard (minFineCents {convictedRecklessDriving := false, injury := ListedInjury.concussion} == 0)

-- not convicted max jail (P01): no conviction, section does not apply
#guard (maxJailDays {convictedRecklessDriving := false, injury := ListedInjury.paralysis} == 0)

-- no listed injury (P01 P02): requires one of the injuries in (b)
#guard (maxFineCents {convictedRecklessDriving := true, injury := ListedInjury.none} == 0)

-- only the driver injured (P01): injury must be to a person other than the driver
#guard (minJailDays {convictedRecklessDriving := true, injury := ListedInjury.boneFracture, injuredIsNotDriver := false} == 0)

-- driver injured, no listed injury (P01): neither condition met
#guard (maxJailDays {convictedRecklessDriving := true, injury := ListedInjury.none, injuredIsNotDriver := false} == 0)

-- driver only injured max fine (P01): injury must be to another person
#guard (maxFineCents {convictedRecklessDriving := true, injury := ListedInjury.paralysis, injuredIsNotDriver := false} == 0)

end CaliforniaLaw.VEH.S23105

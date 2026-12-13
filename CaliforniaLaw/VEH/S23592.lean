/-!
# Vehicle Code § 23592

Status: **passed**

## The law

Stats. 2007, Ch. 747, Sec. 35 (AB 678, 2007-08 session). In force from 2008-01-01.

**P01** (a) (1) Whenever a person is convicted of any of the following offenses committed while driving a motor vehicle of which he or she is the owner, the court, at the time sentence is imposed on the person, may order the motor vehicle impounded for a period of not more than six months for a first conviction, and not more than 12 months for a second or subsequent conviction:

**P02** (A) Driving with a suspended or revoked driver’s license.

**P03** (B) A violation of Section 2800.2 resulting in an accident or Section 2800.3, if either violation occurred within seven years of one or more separate convictions for a violation of any of the following:

**P04** (i) Section 23103, if the vehicle involved in the violation was driven at a speed of 100 or more miles per hour.

**P05** (ii) Section 23152.
(iii) Section 23153.

**P06** (iv) Subdivisions (a) and (b) of Section 191.5 of the Penal Code.

**P07** (v) Subdivision (c) of Section 192 of the Penal Code.

**P08** (vi) Subdivision (a) of Section 192.5 of the Penal Code.

**P09** (2) The cost of keeping the vehicle is a lien on the vehicle pursuant to Chapter 6.5 (commencing with Section 3067) of Title 14 of Part 4 of Division 3 of the Civil Code.

**P10** (b) Notwithstanding subdivision (a), a motor vehicle impounded pursuant to this section that is subject to a chattel mortgage, conditional sale contract, or lease contract shall be released by the court to the legal owner upon the filing of an affidavit by the legal owner that the chattel mortgage, conditional sale contract, or lease contract is in default and shall be delivered to the legal owner upon payment of the accrued cost of keeping the vehicle.
-/

/-!
## Choices made where the text is open

- P03 "within seven years of" a prior conviction: I read it as the violation occurring on or after the prior conviction date and no later than the same calendar date seven years after it (exactly seven years counts as within). Should a conviction dated after the violation count, or should exactly seven years be excluded?
- P03 "if either violation occurred within seven years..." I applied the prior-conviction condition only to the 2800.2-with-accident and 2800.3 offenses, not to suspended-license driving (P02).
- P01 "second or subsequent conviction": I used priorConvictionsSameOffense from the header (0 means first). Is "second" counted against earlier convictions of the same offense only, or any listed offense?
- P10 release to the legal owner: header has no fact saying the vehicle was actually impounded under this section. I used only the two flags (security/lease contract and default affidavit). Header may be missing an "impounded" fact.
- P01 "may order": the court has discretion; the rules give only the maximum period, not whether impoundment is ordered.
- P09 lien for cost of keeping the vehicle is not modelled (no header function covers it).
- A listed prior conviction exactly seven years before the 2800.2/2800.3 offense date (e.g. 2013-06-01 vs 2020-06-01): whether "within seven years" includes the anniversary day.
- A listed prior conviction dated after the current offense: whether "within seven years of" looks only backward.
- mustReleaseToLegalOwner when the vehicle could not have been impounded under this section (e.g. offense other, or not owner): P10 speaks of a vehicle "impounded pursuant to this section", and the Case has no field saying it was impounded.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'first conviction' / 'second or subsequent conviction' — the code counts only earlier convictions of the same current offense (priorConvictionsSameOffense). The words could also be read as any earlier conviction of an offense in the P01 list. A person with a prior suspended-license conviction, now convicted of 2800.3, could be a 'second' conviction under the broader reading (12 months, not 6).
- P03 'occurred within seven years of one or more separate convictions' — the code requires the prior conviction date to be on or before the 2800.2/2800.3 violation date. A conviction entered after the violation, but within 7 years, could arguably also count. The code's reading (look-back) is fair.
- mustReleaseToLegalOwner (P10) does not check that the vehicle was actually impounded under this section; the function's description presumes an impounded vehicle. The duty to deliver also needs payment of accrued costs, which is not modelled (documented).
- Under that broader reading, the facts cannot record an earlier conviction of a different listed offense (e.g. suspended license or 2800.3). priorConvictions only holds the P04-P08 kinds, so the 6-vs-12 cap could change with no way to express it.
-/

namespace CaliforniaLaw.VEH.S23592

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of offense in the current conviction. -/
inductive Offense where
  /-- P02: driving with a suspended or revoked driver's license. -/
  | suspendedLicense
  /-- P03: a violation of Section 2800.2 resulting in an accident. -/
  | section2800_2WithAccident
  /-- P03: a violation of Section 2800.3. -/
  | section2800_3
  /-- Any other offense (not covered). -/
  | other
  deriving DecidableEq, Repr

/-- Kind of an earlier conviction listed in P04-P08. -/
inductive PriorKind where
  /-- P04: Section 23103 (counts only if the vehicle was driven at 100 mph or more). -/
  | vc23103
  /-- P05: Section 23152. -/
  | vc23152
  /-- P05: Section 23153. -/
  | vc23153
  /-- P06: Penal Code 191.5(a) or (b). -/
  | pc191_5
  /-- P07: Penal Code 192(c). -/
  | pc192c
  /-- P08: Penal Code 192.5(a). -/
  | pc192_5a
  /-- Some other earlier conviction. -/
  | other
  deriving DecidableEq, Repr

/-- An earlier conviction. -/
structure Prior where
  /-- Kind of conviction. -/
  kind : PriorKind := PriorKind.other
  /-- P04: for a 23103 conviction, the vehicle was driven 100 or more miles per hour. -/
  speed100OrMore : Bool := false
  /-- Date of that conviction. -/
  convictionDate : Date := {}
  deriving DecidableEq, Repr

/-- Facts about a convicted driver and vehicle. -/
structure Case where
  /-- P01: the person is convicted of the current offense. -/
  convicted : Bool := true
  /-- P01: the current offense. -/
  offense : Offense := Offense.other
  /-- P01: the person owned the vehicle driven during the offense. -/
  ownerOfVehicle : Bool := false
  /-- P03: date the 2800.2/2800.3 violation occurred. -/
  offenseDate : Date := {}
  /-- P03: earlier convictions of the person (each counted if separate). -/
  priorConvictions : List Prior := []
  /-- P01: number of earlier convictions of the person for the same current offense (0 means first conviction). -/
  priorConvictionsSameOffense : Nat := 0
  /-- P10: the vehicle is subject to a chattel mortgage, conditional sale contract or lease contract. -/
  subjectToSecurityOrLease : Bool := false
  /-- P10: the legal owner filed an affidavit that the contract is in default. -/
  legalOwnerFiledDefaultAffidavit : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a is on or before b (year, then month, then day). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) ||
        (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- "occurred within seven years of one or more separate convictions".
Reading (see the open points above): the prior conviction is on or before the violation date,
and the violation is no later than the same calendar date seven years after the conviction. -/
def withinSevenYears (offense conv : Date) : Bool :=
  dateLe conv offense &&
    dateLe offense { year := conv.year + 7, month := conv.month, day := conv.day }

/-- "(i) Section 23103, if the vehicle ... was driven at a speed of 100 or more miles per hour.
(ii) Section 23152. (iii) Section 23153. (iv) Subdivisions (a) and (b) of Section 191.5 of the Penal Code.
(v) Subdivision (c) of Section 192 ... (vi) Subdivision (a) of Section 192.5" -/
def priorQualifies (p : Prior) : Bool :=
  match p.kind with
  | PriorKind.vc23103 => p.speed100OrMore
  | PriorKind.other => false
  | _ => true

/-- "if either violation occurred within seven years of one or more separate convictions for a violation of any of the following" -/
def hasQualifyingPrior (c : Case) : Bool :=
  c.priorConvictions.any (fun p => priorQualifies p && withinSevenYears c.offenseDate p.convictionDate)

/-- "(A) Driving with a suspended or revoked driver's license. (B) A violation of Section 2800.2
resulting in an accident or Section 2800.3, if either violation occurred within seven years of ..." -/
def offenseCovered (c : Case) : Bool :=
  match c.offense with
  | Offense.suspendedLicense => true
  | Offense.section2800_2WithAccident => hasQualifyingPrior c
  | Offense.section2800_3 => hasQualifyingPrior c
  | Offense.other => false

/-- Maximum months of impoundment the court may order at sentencing (P01): 6 for a first conviction, 12 for a second or later; 0 if the court has no power to impound. Does NOT cover release to legal owner or lien. -/
/- "Whenever a person is convicted of any of the following offenses committed while driving a motor
vehicle of which he or she is the owner, the court ... may order the motor vehicle impounded for a
period of not more than six months for a first conviction, and not more than 12 months for a second
or subsequent conviction" -/
def maxImpoundMonths (c : Case) : Nat :=
  if c.convicted && c.ownerOfVehicle && offenseCovered c then
    (if c.priorConvictionsSameOffense = 0 then 6 else 12)
  else 0

/-- True if an impounded vehicle must be released to the legal owner under P10 (subject to payment of accrued cost of keeping). -/
/- "a motor vehicle impounded pursuant to this section that is subject to a chattel mortgage,
conditional sale contract, or lease contract shall be released by the court to the legal owner upon
the filing of an affidavit by the legal owner that the chattel mortgage, conditional sale contract,
or lease contract is in default" -/
def mustReleaseToLegalOwner (c : Case) : Bool :=
  c.subjectToSecurityOrLease && c.legalOwnerFiledDefaultAffidavit

-- Tests
#guard maxImpoundMonths { offense := Offense.suspendedLicense, ownerOfVehicle := true } = 6
#guard maxImpoundMonths { offense := Offense.suspendedLicense, ownerOfVehicle := true, priorConvictionsSameOffense := 1 } = 12
#guard maxImpoundMonths { offense := Offense.suspendedLicense, ownerOfVehicle := false } = 0
#guard maxImpoundMonths { convicted := false, offense := Offense.suspendedLicense, ownerOfVehicle := true } = 0
#guard maxImpoundMonths { offense := Offense.other, ownerOfVehicle := true } = 0
-- exactly seven years: covered
#guard maxImpoundMonths { offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2025, month := 6, day := 15 }, priorConvictions := [{ kind := PriorKind.vc23152, convictionDate := { year := 2018, month := 6, day := 15 } }] } = 6
-- one day over seven years: not covered
#guard maxImpoundMonths { offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2025, month := 6, day := 16 }, priorConvictions := [{ kind := PriorKind.vc23152, convictionDate := { year := 2018, month := 6, day := 15 } }] } = 0
-- one day under seven years: covered
#guard maxImpoundMonths { offense := Offense.section2800_2WithAccident, ownerOfVehicle := true, offenseDate := { year := 2025, month := 6, day := 14 }, priorConvictions := [{ kind := PriorKind.pc192c, convictionDate := { year := 2018, month := 6, day := 15 } }] } = 6
-- 23103 prior counts only at 100 mph or more
#guard maxImpoundMonths { offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020 }, priorConvictions := [{ kind := PriorKind.vc23103, speed100OrMore := false, convictionDate := { year := 2019 } }] } = 0
#guard maxImpoundMonths { offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020 }, priorConvictions := [{ kind := PriorKind.vc23103, speed100OrMore := true, convictionDate := { year := 2019 } }] } = 6
-- no prior at all
#guard maxImpoundMonths { offense := Offense.section2800_3, ownerOfVehicle := true } = 0
#guard mustReleaseToLegalOwner { subjectToSecurityOrLease := true, legalOwnerFiledDefaultAffidavit := true } = true
#guard mustReleaseToLegalOwner { subjectToSecurityOrLease := true, legalOwnerFiledDefaultAffidavit := false } = false
#guard mustReleaseToLegalOwner { subjectToSecurityOrLease := false, legalOwnerFiledDefaultAffidavit := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- suspended license owner, first (P01 P02): first conviction, up to six months
#guard (maxImpoundMonths { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := true } == 6)

-- suspended license owner, second (P01 P02): second conviction, up to 12 months
#guard (maxImpoundMonths { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := true, priorConvictionsSameOffense := 1 } == 12)

-- suspended license owner, third (P01 P02): subsequent conviction
#guard (maxImpoundMonths { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := true, priorConvictionsSameOffense := 3 } == 12)

-- suspended license, not owner (P01): must be owner
#guard (maxImpoundMonths { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := false } == 0)

-- not convicted (P01): requires conviction
#guard (maxImpoundMonths { convicted := false, offense := Offense.suspendedLicense, ownerOfVehicle := true } == 0)

-- other offense (P01): not a listed offense
#guard (maxImpoundMonths { convicted := true, offense := Offense.other, ownerOfVehicle := true } == 0)

-- 2800.2 with 23152 prior 5 years before (P03 P05): within seven years of a 23152 conviction
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_2WithAccident, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.vc23152, convictionDate := { year := 2015, month := 6, day := 1 } }] } == 6)

-- 2800.3 with 23153 prior, second offense (P01 P03 P05): qualifying; second conviction
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.vc23153, convictionDate := { year := 2017, month := 1, day := 1 } }], priorConvictionsSameOffense := 1 } == 12)

-- 2800.3 with prior 8+ years before (P03): not within seven years
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.vc23152, convictionDate := { year := 2012, month := 1, day := 1 } }] } == 0)

-- 2800.3 with no priors (P03): needs a listed prior
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 } } == 0)

-- 2800.2 with 23103 prior at 100+ mph (P03 P04): 23103 at 100 mph or more counts
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_2WithAccident, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.vc23103, speed100OrMore := true, convictionDate := { year := 2018, month := 3, day := 1 } }] } == 6)

-- 2800.2 with 23103 prior below 100 mph (P03 P04): 23103 counts only at 100+ mph
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_2WithAccident, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.vc23103, speed100OrMore := false, convictionDate := { year := 2018, month := 3, day := 1 } }] } == 0)

-- 2800.3 with PC 191.5 prior (P03 P06): listed prior
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.pc191_5, convictionDate := { year := 2016, month := 6, day := 1 } }] } == 6)

-- 2800.3 with PC 192(c) prior (P03 P07): listed prior
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.pc192c, convictionDate := { year := 2016, month := 6, day := 1 } }] } == 6)

-- 2800.3 with PC 192.5(a) prior (P03 P08): listed prior
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.pc192_5a, convictionDate := { year := 2016, month := 6, day := 1 } }] } == 6)

-- 2800.3 with other prior (P03): not a listed prior
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_3, ownerOfVehicle := true, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.other, convictionDate := { year := 2016, month := 6, day := 1 } }] } == 0)

-- 2800.2 qualifying but not owner (P01 P03): must be owner
#guard (maxImpoundMonths { convicted := true, offense := Offense.section2800_2WithAccident, ownerOfVehicle := false, offenseDate := { year := 2020, month := 6, day := 1 }, priorConvictions := [{ kind := PriorKind.vc23152, convictionDate := { year := 2015, month := 6, day := 1 } }] } == 0)

-- release: security and affidavit (P10): released upon affidavit of default
#guard (mustReleaseToLegalOwner { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := true, subjectToSecurityOrLease := true, legalOwnerFiledDefaultAffidavit := true } == true)

-- release: security, no affidavit (P10): affidavit required
#guard (mustReleaseToLegalOwner { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := true, subjectToSecurityOrLease := true, legalOwnerFiledDefaultAffidavit := false } == false)

-- release: no security interest (P10): must be subject to mortgage/sale/lease contract
#guard (mustReleaseToLegalOwner { convicted := true, offense := Offense.suspendedLicense, ownerOfVehicle := true, subjectToSecurityOrLease := false, legalOwnerFiledDefaultAffidavit := true } == false)

end CaliforniaLaw.VEH.S23592

/-!
# Vehicle Code § 22511.59

Status: **passed**

## The law

Stats. 2017, Ch. 485, Sec. 20 (SB 611, 2017-18 session). In force from 2018-01-01.

**P01** (a) Upon the receipt of the applications and documents required by subdivision (b), (c), or (d), the department shall issue a temporary distinguishing placard bearing the International Symbol of Access adopted pursuant to Section 3 of Public Law 100-641, commonly known as the “wheelchair symbol.” During the period for which it is valid, the temporary distinguishing placard may be used for the parking purposes described in Section 22511.5 in the same manner as a distinguishing placard issued pursuant to Section 22511.55.

**P02** (b) (1) A person who is temporarily disabled for a period of not more than six months may apply to the department for the issuance of the temporary distinguishing placard described in
subdivision (a).

**P03** (2) Prior to issuing a placard pursuant to this subdivision, the department shall require the submission of a certificate signed by a physician and surgeon, or to the extent that it does not cause a reduction in the receipt of federal aid highway funds, by a nurse practitioner, certified nurse midwife, physician assistant, chiropractor, podiatrist, or optometrist, as described in subdivision (b) of Section 22511.55, substantiating the temporary disability and stating the date upon which the disability is expected to terminate.

**P04** (3) The physician and surgeon, nurse practitioner, certified nurse midwife, physician assistant, chiropractor, podiatrist, or optometrist who signs a certificate submitted under this subdivision shall maintain information sufficient to substantiate that certificate and, upon request of the department, shall make that information available
for inspection by the Medical Board of California or the appropriate regulatory board.

**P05** (4) A placard issued pursuant to this subdivision shall expire not later than 180 days from the date of issuance or upon the expected termination date of the disability, as stated on the certificate required by paragraph (2), whichever is less.

**P06** (5) The fee for a temporary placard issued pursuant to this subdivision shall be six dollars ($6).

**P07** (6) A placard issued pursuant to this subdivision shall be renewed a maximum of six times consecutively.

**P08** (c) (1) A permanently disabled person or disabled veteran who is not a resident of this state and plans to travel within the state may apply to the department for the issuance of the temporary
distinguishing placard described in subdivision (a).

**P09** (2) Prior to issuing a placard pursuant to this subdivision, the department shall require certification of the disability, as described in subdivision (b) of Section 22511.55.

**P10** (3) The physician and surgeon, nurse practitioner, certified nurse midwife, physician assistant, chiropractor, podiatrist, or optometrist who signs a certificate submitted under this subdivision shall maintain information sufficient to substantiate that certificate and, upon request of the department, shall make that information available for inspection by the Medical Board of California or the appropriate regulatory board.

**P11** (4) A placard issued pursuant to this subdivision shall expire not later than 90 days from the date of issuance.

**P12** (5) The department shall not charge a fee for issuance of a placard under this subdivision.

**P13** (6) A placard issued pursuant to this subdivision shall be renewed a maximum of six times consecutively.

**P14** (d) (1) A permanently disabled person or disabled veteran who has been issued either a distinguishing placard pursuant to Section 22511.55 or special license plates pursuant to Section 5007, but not both, may apply to the department for the issuance of the temporary distinguishing placard described in subdivision (a) for the purpose of travel.

**P15** (2) Prior to issuing a placard pursuant to this subdivision, the department shall require the applicant to submit either the number identifying the distinguishing placard issued pursuant to Section 22511.55 or the number on the special license
plates.

**P16** (3) A placard issued pursuant to this subdivision shall expire not later than 30 days from the date of issuance.

**P17** (4) The department shall not charge a fee for issuance of a placard under this subdivision.

**P18** (5) A placard issued pursuant to this subdivision shall be renewed a maximum of six times consecutively.

**P19** (e) The department shall print on a temporary distinguishing placard, the maximum penalty that may be imposed for a violation of Section 4461.

**P20** For the purposes of this subdivision, the “maximum penalty” is the amount derived from adding all of the following:

**P21** (1) The maximum fine that may be imposed under Section 4461.

**P22** (2) The penalty required to be imposed under Section 70372 of the Government Code.

**P23** (3) The penalty required to be levied under Section 76000 of the Government Code.

**P24** (4) The penalty required to be levied under Section 1464 of the Penal Code.

**P25** (5) The surcharge required to be levied under Section 1465.7 of the Penal Code.

**P26** (6) The penalty authorized to be imposed under Section 4461.3.

**P27** (f) The department shall require a person who applies for a temporary placard pursuant to this section to provide proof of his or her true full name and date of birth that shall be established by submitting one of the following to the department:

**P28** (1) A copy or facsimile of the applicant’s state issued driver’s license or identification card.

**P29** (2) A copy or facsimile of the document required for an applicant for a driver’s license or identification card to establish the applicant’s true full name.

**P30** (3) An applicant unable to establish legal presence in the United States may fulfill the true full name and date of birth requirement by providing the department a copy or facsimile of the documents used to establish identity pursuant to Section 12801.9.
-/

/-!
## Choices made where the text is open

- "Renewed a maximum of six times consecutively" is read as: up to six renewals, so a seventh is barred (fewer than six prior renewals allows one more).
- The six-month disability limit is read as disabilityMonths at most 6, while the placard expiry is the lesser of 180 days and the certified termination; these can differ and the text does not reconcile them.
- Whether the (b)(6) renewal limit counts renewals across kinds, or each subdivision separately, is unclear; read as per placard.
- Whether the (f)(3) alternative proof (for those unable to establish legal presence) needs a separate field: identityProofSubmitted is taken to cover all of (f)(1)-(3).
- Header gap: no field says whether the applicant is a California resident for (c); the kind nonresidentTraveler is taken to carry that fact.
- Header gap: no field for whether the certifier is a permitted provider type under 22511.55(b); providerCertificateSubmitted is taken to mean a valid one.
- A temporarily disabled applicant whose disability is expected to last 0 months (or less than a month): whether that is a "temporary disability for a period of not more than six months".
- Whether a subdivision (b) applicant whose certificate states a termination date more than 180 days out (but disability months ≤ 6 by rounding) is eligible.
-/

/-!
## Points a checker marked as unclear or missing

- disability length is in whole months, so a disability slightly over six months (e.g. six months and ten days) cannot be expressed.
- the nonresident and travel conditions of P08/P14 are folded into the 'kind' input, and the P03 condition on non-physician signers (no loss of federal highway funds) is folded into one 'providerCertificateSubmitted' flag.
-/

namespace CaliforniaLaw.VEH.S22511_59

/-- Which subdivision the applicant applies under. -/
inductive Kind where
  /-- Temporarily disabled person, subdivision (b) (P02). -/
  | temporarilyDisabled
  /-- Permanently disabled person or disabled veteran who is not a California resident and plans to travel in the state, subdivision (c) (P08). -/
  | nonresidentTraveler
  /-- Permanently disabled person or disabled veteran holding a placard (Section 22511.55) or special plates (Section 5007), subdivision (d) (P14). -/
  | holderTravel
  deriving DecidableEq, Repr

/-- An application for a temporary distinguishing placard. -/
structure Case where
  /-- Which subdivision applies (P02, P08, P14). -/
  kind : Kind := .temporarilyDisabled
  /-- For temporarilyDisabled: expected length of the disability in months (P02). -/
  disabilityMonths : Nat := 0
  /-- True if the applicant is a permanently disabled person or disabled veteran (P08, P14). -/
  permanentlyDisabledOrDisabledVeteran : Bool := false
  /-- True if a certificate signed by a physician and surgeon (or other permitted provider listed in 22511.55(b)) was submitted (P03, P09). -/
  providerCertificateSubmitted : Bool := false
  /-- For temporarilyDisabled: days from issuance until the termination date of the disability stated on the certificate (P05). -/
  daysUntilCertifiedTermination : Nat := 0
  /-- True if the applicant has been issued a distinguishing placard under Section 22511.55 (P14). -/
  holdsPlacard : Bool := false
  /-- True if the applicant has been issued special license plates under Section 5007 (P14). -/
  holdsSpecialPlates : Bool := false
  /-- True if the applicant submitted the placard number or special plate number (P15). -/
  placardOrPlateNumberSubmitted : Bool := false
  /-- True if proof of true full name and date of birth was submitted as required by subdivision (f) (P27-P30). -/
  identityProofSubmitted : Bool := false
  /-- Number of consecutive renewals of the placard already made (P07, P13, P18). -/
  priorConsecutiveRenewals : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the department must issue a temporary placard on this application: applicant is within the kind's eligibility (temporary disability of at most six months; permanently disabled/veteran for the others; for holderTravel exactly one of placard or plates), required certificate or number submitted, and identity proof submitted.
Does NOT cover renewals. -/
/- P02: "A person who is temporarily disabled for a period of not more than six months may apply"; P03: certificate required before issuing.
   P08/P09: nonresident permanently disabled person or disabled veteran; certification required.
   P14: "who has been issued either a distinguishing placard ... or special license plates ..., but not both"; P15: number required.
   P27: "shall require a person who applies ... to provide proof of his or her true full name and date of birth". -/
def mayIssue (c : Case) : Bool :=
  c.identityProofSubmitted &&
  (match c.kind with
   | Kind.temporarilyDisabled =>
       decide (c.disabilityMonths ≤ 6) && c.providerCertificateSubmitted
   | Kind.nonresidentTraveler =>
       c.permanentlyDisabledOrDisabledVeteran && c.providerCertificateSubmitted
   | Kind.holderTravel =>
       c.permanentlyDisabledOrDisabledVeteran && (c.holdsPlacard != c.holdsSpecialPlates)
         && c.placardOrPlateNumberSubmitted)

/-- Fee in cents for issuing the placard: 600 for temporarilyDisabled, 0 for the other kinds. -/
/- P06: "The fee for a temporary placard issued pursuant to this subdivision shall be six dollars ($6)."
   P12, P17: "The department shall not charge a fee". -/
def feeCents (c : Case) : Nat :=
  match c.kind with
  | Kind.temporarilyDisabled => 600
  | _ => 0

/-- Maximum number of days from issuance until expiration: temporary disability = lesser of 180 and days until certified termination; nonresidentTraveler 90; holderTravel 30. Not about eligibility. -/
/- P05: "shall expire not later than 180 days from the date of issuance or upon the expected termination date ..., whichever is less."
   P11: "not later than 90 days"; P16: "not later than 30 days". -/
def maxValidityDays (c : Case) : Nat :=
  match c.kind with
  | Kind.temporarilyDisabled => min 180 c.daysUntilCertifiedTermination
  | Kind.nonresidentTraveler => 90
  | Kind.holderTravel => 30

/-- Whether the placard may be renewed once more: true if the kind is renewable and fewer than six consecutive renewals have been made (P07, P13, P18). Does not cover whether renewal application requirements are met. -/
/- P07, P13, P18: "A placard issued pursuant to this subdivision shall be renewed a maximum of six times consecutively."
   Reading: all three kinds renewable; a seventh consecutive renewal is not allowed. -/
def mayRenew (c : Case) : Bool :=
  decide (c.priorConsecutiveRenewals < 6)

#guard mayIssue { disabilityMonths := 6, providerCertificateSubmitted := true, identityProofSubmitted := true } = true
#guard mayIssue { disabilityMonths := 7, providerCertificateSubmitted := true, identityProofSubmitted := true } = false
#guard mayIssue { disabilityMonths := 6, providerCertificateSubmitted := false, identityProofSubmitted := true } = false
#guard mayIssue { disabilityMonths := 6, providerCertificateSubmitted := true, identityProofSubmitted := false } = false
#guard mayIssue { kind := .nonresidentTraveler, permanentlyDisabledOrDisabledVeteran := true, providerCertificateSubmitted := true, identityProofSubmitted := true } = true
#guard mayIssue { kind := .nonresidentTraveler, permanentlyDisabledOrDisabledVeteran := false, providerCertificateSubmitted := true, identityProofSubmitted := true } = false
#guard mayIssue { kind := .holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := true, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true } = true
#guard mayIssue { kind := .holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := true, holdsSpecialPlates := true, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true } = false
#guard mayIssue { kind := .holderTravel, permanentlyDisabledOrDisabledVeteran := true, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true } = false
#guard feeCents {} = 600
#guard feeCents { kind := .nonresidentTraveler } = 0
#guard feeCents { kind := .holderTravel } = 0
#guard maxValidityDays { daysUntilCertifiedTermination := 180 } = 180
#guard maxValidityDays { daysUntilCertifiedTermination := 181 } = 180
#guard maxValidityDays { daysUntilCertifiedTermination := 179 } = 179
#guard maxValidityDays { kind := .nonresidentTraveler } = 90
#guard maxValidityDays { kind := .holderTravel } = 30
#guard mayRenew { priorConsecutiveRenewals := 5 } = true
#guard mayRenew { priorConsecutiveRenewals := 6 } = false
#guard mayRenew { kind := .holderTravel, priorConsecutiveRenewals := 0 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- temp: 6 months, cert, id (P02 P03 P27): not more than six months
#guard (mayIssue {kind := Kind.temporarilyDisabled, disabilityMonths := 6, providerCertificateSubmitted := true, identityProofSubmitted := true, daysUntilCertifiedTermination := 180} == true)

-- temp: 7 months (P02): more than six months
#guard (mayIssue {kind := Kind.temporarilyDisabled, disabilityMonths := 7, providerCertificateSubmitted := true, identityProofSubmitted := true, daysUntilCertifiedTermination := 180} == false)

-- temp: 5 months (P02): under six months
#guard (mayIssue {kind := Kind.temporarilyDisabled, disabilityMonths := 5, providerCertificateSubmitted := true, identityProofSubmitted := true, daysUntilCertifiedTermination := 150} == true)

-- temp: no certificate (P03): certificate required
#guard (mayIssue {kind := Kind.temporarilyDisabled, disabilityMonths := 3, providerCertificateSubmitted := false, identityProofSubmitted := true, daysUntilCertifiedTermination := 90} == false)

-- temp: no identity proof (P27): proof of name and birth date required
#guard (mayIssue {kind := Kind.temporarilyDisabled, disabilityMonths := 3, providerCertificateSubmitted := true, identityProofSubmitted := false, daysUntilCertifiedTermination := 90} == false)

-- nonresident: all met (P08 P09 P27): permanently disabled nonresident with certification
#guard (mayIssue {kind := Kind.nonresidentTraveler, permanentlyDisabledOrDisabledVeteran := true, providerCertificateSubmitted := true, identityProofSubmitted := true} == true)

-- nonresident: not permanently disabled (P08): must be permanently disabled or disabled veteran
#guard (mayIssue {kind := Kind.nonresidentTraveler, permanentlyDisabledOrDisabledVeteran := false, providerCertificateSubmitted := true, identityProofSubmitted := true} == false)

-- nonresident: no certification (P09): certification of disability required
#guard (mayIssue {kind := Kind.nonresidentTraveler, permanentlyDisabledOrDisabledVeteran := true, providerCertificateSubmitted := false, identityProofSubmitted := true} == false)

-- holder: placard only (P14 P15 P27): placard but not plates, number submitted; no certificate needed
#guard (mayIssue {kind := Kind.holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := true, holdsSpecialPlates := false, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true} == true)

-- holder: plates only (P14 P15): plates but not placard
#guard (mayIssue {kind := Kind.holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := false, holdsSpecialPlates := true, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true} == true)

-- holder: both (P14): either, but not both
#guard (mayIssue {kind := Kind.holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := true, holdsSpecialPlates := true, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true} == false)

-- holder: neither (P14): must hold one
#guard (mayIssue {kind := Kind.holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := false, holdsSpecialPlates := false, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true} == false)

-- holder: no number (P15): number must be submitted
#guard (mayIssue {kind := Kind.holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := true, holdsSpecialPlates := false, placardOrPlateNumberSubmitted := false, identityProofSubmitted := true} == false)

-- fees by kind (P06 P12 P17): $6 for (b); no fee for (c) or (d)
#guard (feeCents {kind := Kind.temporarilyDisabled, disabilityMonths := 3, providerCertificateSubmitted := true, identityProofSubmitted := true, daysUntilCertifiedTermination := 90} == 600 && feeCents {kind := Kind.nonresidentTraveler, permanentlyDisabledOrDisabledVeteran := true, providerCertificateSubmitted := true, identityProofSubmitted := true} == 0 && feeCents {kind := Kind.holderTravel, permanentlyDisabledOrDisabledVeteran := true, holdsPlacard := true, placardOrPlateNumberSubmitted := true, identityProofSubmitted := true} == 0)

-- validity: certified 200 days (P05): lesser of 180 and 200
#guard (maxValidityDays {kind := Kind.temporarilyDisabled, daysUntilCertifiedTermination := 200} == 180)

-- validity: certified 180 days (P05): equal
#guard (maxValidityDays {kind := Kind.temporarilyDisabled, daysUntilCertifiedTermination := 180} == 180)

-- validity: certified 181 days (P05): lesser is 180
#guard (maxValidityDays {kind := Kind.temporarilyDisabled, daysUntilCertifiedTermination := 181} == 180)

-- validity: certified 179 days (P05): lesser is 179
#guard (maxValidityDays {kind := Kind.temporarilyDisabled, daysUntilCertifiedTermination := 179} == 179)

-- validity: nonresident (P11): 90 days for (c)
#guard (maxValidityDays {kind := Kind.nonresidentTraveler, daysUntilCertifiedTermination := 10} == 90)

-- validity: holder travel (P16): 30 days for (d)
#guard (maxValidityDays {kind := Kind.holderTravel, daysUntilCertifiedTermination := 10} == 30)

-- renew after 5 renewals (P07 P13 P18): sixth renewal within maximum of six
#guard (mayRenew {kind := Kind.temporarilyDisabled, priorConsecutiveRenewals := 5} == true && mayRenew {kind := Kind.nonresidentTraveler, priorConsecutiveRenewals := 5} == true && mayRenew {kind := Kind.holderTravel, priorConsecutiveRenewals := 5} == true)

-- renew after 6 renewals (P07 P13 P18): maximum of six reached
#guard (mayRenew {kind := Kind.temporarilyDisabled, priorConsecutiveRenewals := 6} == false && mayRenew {kind := Kind.nonresidentTraveler, priorConsecutiveRenewals := 6} == false && mayRenew {kind := Kind.holderTravel, priorConsecutiveRenewals := 6} == false)

-- renew after 7 renewals (P07): over maximum
#guard (mayRenew {kind := Kind.temporarilyDisabled, priorConsecutiveRenewals := 7} == false)

-- renew with none prior (P07 P13 P18): under maximum
#guard (mayRenew {kind := Kind.holderTravel, priorConsecutiveRenewals := 0} == true)

end CaliforniaLaw.VEH.S22511_59

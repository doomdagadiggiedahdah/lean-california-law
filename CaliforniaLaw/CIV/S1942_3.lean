/-!
# Civil Code § 1942.3

Status: **passed**

## The law

Stats. 2005, Ch. 595, Sec. 2 (SB 253, 2005-06 session). In force from 2006-01-01.

**P01** (a) In any unlawful detainer action by the landlord to recover possession from a tenant, a rebuttable presumption affecting the burden of producing evidence that the landlord has breached the habitability requirements in Section 1941 is created if all of the following conditions exist:

**P02** (1) The dwelling substantially lacks any of the affirmative standard characteristics listed in Section 1941.1, is deemed and declared substandard pursuant to Section 17920.3 of the Health
and Safety Code, or contains lead hazards as defined in Section 17920.10 of the Health and Safety Code.

**P03** (2) A public officer or employee who is responsible for the enforcement of any housing law has notified the landlord, or an agent of the landlord, in a written notice issued after inspection of the premises which informs the landlord of his or her obligation to abate the nuisance or repair the substandard or unsafe conditions identified under the authority described in paragraph (1).

**P04** (3) The conditions have existed and have not been abated 60 days beyond the date of issuance of the notice specified in paragraph (2) and the delay is without good cause.

**P05** (4) The conditions were not caused by an act or omission of the tenant or lessee in violation of Section 1929 or 1941.2.

**P06** (b) The presumption specified in subdivision (a) does not arise unless all of the conditions set forth therein are proven, but failure to so establish the presumption shall not otherwise affect the right of the tenant to raise and pursue any defense based on the landlord’s breach of the implied warranty of habitability.

**P07** (c) The presumption provided in this section shall apply only to rental agreements or leases entered into or renewed on or after January 1, 1986.
-/

/-!
## Choices made where the text is open

- "Not abated 60 days beyond the date of issuance" was read as 60 or more days after the notice date (60 exactly counts). It could mean more than 60. Confirm.
- "Substantially lacks" (P02) and "without good cause" (P04) are left to a court; the header supplies them as facts.
- The notice requirement (written, after inspection, informs of the duty) was read as all three needed. The "unsafe conditions identified under (1)" link is not modelled.
- Agreement date: only the year is compared (1986 or later); a renewal date is assumed to be given in agreementDate.
- The header has no fact for who gave notice beyond writtenNoticeGiven (public officer, or landlord's agent as recipient); assumed to be folded into that field. A fact for "proven in court" (P06) is also absent.
- Exactly 60 days since the notice: "have not been abated 60 days beyond the date of issuance" could mean at day 60 (met) or only after day 60 (not met).
-/

/-!
## Points a checker marked as unclear or missing

- P04 '60 days beyond the date of issuance' — code treats exactly 60 days as enough (daysSinceNotice >= 60); a stricter reading would need 61. Both are fair readings.
- P07 cutoff is checked by year only (year >= 1986); since the cutoff is January 1, 1986 this is the same as a full date comparison.
-/

namespace CaliforniaLaw.CIV.S1942_3

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1986. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one unlawful detainer action (CIV 1942.3). -/
structure Case where
  /-- P01: the action is an unlawful detainer action by the landlord to recover possession from a tenant. -/
  isLandlordUnlawfulDetainer : Bool := false
  /-- P07 (c): the date the rental agreement or lease was entered into or, if renewed, last renewed. -/
  agreementDate : Date := {}
  /-- P02 (1): the dwelling substantially lacks any affirmative standard characteristic listed in Civil Code 1941.1. -/
  lacksStandardCharacteristics : Bool := false
  /-- P02 (1): the dwelling is deemed and declared substandard under Health and Safety Code 17920.3. -/
  declaredSubstandard : Bool := false
  /-- P02 (1): the dwelling contains lead hazards as defined in Health and Safety Code 17920.10. -/
  hasLeadHazards : Bool := false
  /-- P03 (2): a public officer or employee responsible for enforcing a housing law gave the landlord or the landlord's agent a written notice. -/
  writtenNoticeGiven : Bool := false
  /-- P03 (2): the written notice was issued after an inspection of the premises. -/
  noticeAfterInspection : Bool := false
  /-- P03 (2): the notice informs the landlord of the obligation to abate the nuisance or repair the substandard or unsafe conditions. -/
  noticeInformsOfDuty : Bool := false
  /-- P04 (3): whole days from the date the notice was issued until the relevant date (the date the conditions are judged). -/
  daysSinceNotice : Nat := 0
  /-- P04 (3): the conditions have been abated by that date. -/
  conditionsAbated : Bool := false
  /-- P04 (3): the delay in abating is without good cause. -/
  delayWithoutGoodCause : Bool := false
  /-- P05 (4): the conditions were caused by an act or omission of the tenant in violation of Civil Code 1929 or 1941.2. -/
  causedByTenantViolation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the rebuttable presumption (affecting the burden of producing evidence) that the landlord breached the habitability requirements of Section 1941 arises, per P01-P07.
    True means all conditions are met and the presumption arises. False means it does not arise; this does NOT mean the tenant loses any habitability defense (P06). -/
/- P01: "...a rebuttable presumption ... is created if all of the following conditions exist:"
   P02 (1): "substantially lacks any of the affirmative standard characteristics ..., is deemed and declared substandard ..., or contains lead hazards" (any one of the three).
   P03 (2): written notice "issued after inspection of the premises which informs the landlord of his or her obligation to abate ..." (all three).
   P04 (3): "The conditions have existed and have not been abated 60 days beyond the date of issuance of the notice ... and the delay is without good cause."
   P05 (4): "The conditions were not caused by an act or omission of the tenant ..."
   P06: "The presumption ... does not arise unless all of the conditions set forth therein are proven" (all conditions are required).
   P07 (c): "...apply only to rental agreements or leases entered into or renewed on or after January 1, 1986."
   Reading: "60 days beyond" means 60 or more days after the notice date. -/
def presumptionArises (c : Case) : Bool :=
  c.isLandlordUnlawfulDetainer
    && (c.lacksStandardCharacteristics || c.declaredSubstandard || c.hasLeadHazards)
    && c.writtenNoticeGiven && c.noticeAfterInspection && c.noticeInformsOfDuty
    && decide (c.daysSinceNotice ≥ 60) && !c.conditionsAbated && c.delayWithoutGoodCause
    && !c.causedByTenantViolation
    && decide (c.agreementDate.year ≥ 1986)

/-- A case where every condition holds (helper for tests). -/
def allMet : Case :=
  { isLandlordUnlawfulDetainer := true, agreementDate := { year := 1986, month := 1, day := 1 },
    lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true,
    noticeInformsOfDuty := true, daysSinceNotice := 60, conditionsAbated := false,
    delayWithoutGoodCause := true, causedByTenantViolation := false }

#guard presumptionArises allMet = true
#guard presumptionArises { allMet with daysSinceNotice := 59 } = false
#guard presumptionArises { allMet with daysSinceNotice := 61 } = true
#guard presumptionArises { allMet with agreementDate := { year := 1985, month := 12, day := 31 } } = false
#guard presumptionArises { allMet with agreementDate := { year := 1986, month := 1, day := 1 } } = true
#guard presumptionArises { allMet with lacksStandardCharacteristics := false } = false
#guard presumptionArises { allMet with lacksStandardCharacteristics := false, hasLeadHazards := true } = true
#guard presumptionArises { allMet with lacksStandardCharacteristics := false, declaredSubstandard := true } = true
#guard presumptionArises { allMet with causedByTenantViolation := true } = false
#guard presumptionArises { allMet with delayWithoutGoodCause := false } = false
#guard presumptionArises { allMet with conditionsAbated := true } = false
#guard presumptionArises { allMet with noticeAfterInspection := false } = false
#guard presumptionArises { allMet with isLandlordUnlawfulDetainer := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02 P03 P04 P05 P07): every condition exists
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == true)

-- not unlawful detainer (P01): only in landlord unlawful detainer actions
#guard (presumptionArises {isLandlordUnlawfulDetainer := false, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == false)

-- no defective condition (P02 P06): paragraph (1) not met
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == false)

-- declared substandard only (P02): any one of the three alternatives suffices
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, declaredSubstandard := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == true)

-- lead hazards only (P02): any one of the three alternatives suffices
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, hasLeadHazards := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == true)

-- no written notice (P03 P06): written notice required
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := false, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == false)

-- notice not after inspection (P03): notice must be issued after inspection
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := false, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == false)

-- notice does not inform of duty (P03): notice must inform landlord of obligation
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := false, daysSinceNotice := 90, delayWithoutGoodCause := true} == false)

-- 59 days since notice (P04): not yet 60 days beyond issuance
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 59, delayWithoutGoodCause := true} == false)

-- 61 days since notice (P04): more than 60 days beyond issuance
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 61, delayWithoutGoodCause := true} == true)

-- conditions abated (P04): conditions must not have been abated
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, conditionsAbated := true, delayWithoutGoodCause := true} == false)

-- delay with good cause (P04): delay must be without good cause
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := false} == false)

-- caused by tenant (P05): conditions caused by tenant violation
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true, causedByTenantViolation := true} == false)

-- lease on 1986-01-01 (P07): on or after January 1, 1986
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1986, month := 1, day := 1}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == true)

-- lease on 1986-01-02 (P07): after January 1, 1986
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1986, month := 1, day := 2}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == true)

-- lease on 1985-12-31 (P07): before January 1, 1986
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1985, month := 12, day := 31}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true} == false)

-- 61 days but abated (P04): abated conditions defeat the presumption
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1990, month := 6, day := 15}, declaredSubstandard := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 61, conditionsAbated := true, delayWithoutGoodCause := true} == false)

-- old lease and tenant caused (P05 P07): two conditions fail
#guard (presumptionArises {isLandlordUnlawfulDetainer := true, agreementDate := {year := 1980, month := 3, day := 1}, lacksStandardCharacteristics := true, writtenNoticeGiven := true, noticeAfterInspection := true, noticeInformsOfDuty := true, daysSinceNotice := 90, delayWithoutGoodCause := true, causedByTenantViolation := true} == false)

end CaliforniaLaw.CIV.S1942_3

/-!
# Civil Code § 1954

Status: **passed**

## The law

Stats. 2018, Ch. 445, Sec. 1 (SB 721, 2017-18 session). In force from 2019-01-01.

**P01** (a) A landlord may enter the dwelling unit only in the following cases:

**P02** (1) In case of emergency.

**P03** (2) To make necessary or agreed repairs, decorations, alterations or improvements, supply necessary or agreed services, or exhibit the dwelling unit to prospective or actual purchasers,
mortgagees, tenants, workers, or contractors or to make an inspection pursuant to subdivision (f) of Section 1950.5.

**P04** (3) When the tenant has abandoned or surrendered the premises.

**P05** (4) Pursuant to court order.

**P06** (5) For the purposes set forth in Chapter 2.5 (commencing with Section 1954.201).

**P07** (6) To comply with the provisions of Article 2.2 (commencing with Section 17973) of Chapter 5 of Part 1.5 of Division 13 of the Health and Safety Code.

**P08** (b) Except in cases of emergency or when the tenant has abandoned or surrendered the premises, entry may not be made during other than normal business hours unless the tenant consents to an entry during other than normal business hours at the time of
entry.

**P09** (c) The landlord may not abuse the right of access or use it to harass the tenant.

**P10** (d) (1) Except as provided in subdivision (e), or as provided in paragraph (2) or (3), the landlord shall give the tenant reasonable notice in writing of his or her intent to enter and enter only during normal business hours.

**P11** The notice shall include the date, approximate time, and purpose of the entry.

**P12** The notice may be personally delivered to the tenant, left with someone of a suitable age and discretion at the premises, or, left on, near, or under the usual entry door of the premises in a manner in which a reasonable person would discover the notice.

**P13** Twenty-four hours shall be presumed to be reasonable notice in absence of evidence to the contrary.

**P14** The notice may be mailed to the tenant.

**P15** Mailing of the notice at least six days prior to an intended entry is presumed
reasonable notice in the absence of evidence to the contrary.

**P16** (2) If the purpose of the entry is to exhibit the dwelling unit to prospective or actual purchasers, the notice may be given orally, in person or by telephone, if the landlord or his or her agent has notified the tenant in writing within 120 days of the oral notice that the property is for sale and that the landlord or agent may contact the tenant orally for the purpose described above.

**P17** Twenty-four hours is presumed reasonable notice in the absence of evidence to the contrary.

**P18** The notice shall include the date, approximate time, and purpose of the entry.

**P19** At the time of entry, the landlord or agent shall leave written evidence of the entry inside the unit.

**P20** (3) The tenant and the landlord may agree orally to an entry to make agreed repairs or supply agreed services.

**P21** The agreement shall include the date and approximate
time of the entry, which shall be within one week of the agreement.

**P22** In this case, the landlord is not required to provide the tenant a written notice.

**P23** (e) No notice of entry is required under this section:

**P24** (1) To respond to an emergency.

**P25** (2) If the tenant is present and consents to the entry at the time of entry.

**P26** (3) After the tenant has abandoned or surrendered the unit.
-/

/-!
## Choices made where the text is open

- The header's `Purpose` has no separate case for showing the unit to purchasers. I allowed oral notice (P16) only when the purpose is `repairsServicesShowingInspection`. This looks like a missing fact.
- Is a "twenty-four hours" presumption met at exactly 24 hours? I read it as at least 24 hours, and mailing as at least 144 hours.
- The presumptions are rebuttable ("in absence of evidence to the contrary"). The header has no field for contrary evidence, so I did not model it.
- Is entry with the tenant's present consent (P25) lawful when it is for none of the listed purposes? P01 says "only in the following cases", and consent is not listed, so I treated purpose `other` as unlawful.
- Subdivision (b) lets the tenant consent to off-hours entry, but (d)(1) says to "enter only during normal business hours". I let the consent override.
- I did not apply the exemption from notice in (d)(3) (oral agreement) to `noticeRequired`, which follows (e). I applied it inside `entryLawful`.
- Does a written notice without date, time and purpose count as no valid notice? I treated it as invalid.
- Oral repair agreement with entry exactly 7 days later: whether that is "within one week".
- Mailed notice of less than six days but at least 24 hours: whether the 24-hour presumption (P13) applies to mailed notice.
- Entry outside normal hours with tenant consent at time of entry but notice given: P08 allows it, P10 says "enter only during normal business hours".
- Written notice with at least 24 hours but `noticeFoundReasonable` false: whether that is "evidence to the contrary".
- Whether the presumption depends on the notice containing date, time and purpose, or on the for-sale written notice for oral notice.
- Whether notice is required for court-order or other non-listed purposes.
-/

/-!
## Points a checker marked as unclear or missing

- P10 says that, outside (e), (d)(2) and (d)(3), the landlord must 'enter only during normal business hours'. P08, on the other hand, allows entry outside those hours if the tenant consents at the time of entry. The code lets P08's consent override P10. That is a fair way to reconcile the two.
- the code presumes mailed notice reasonable only at 6 days or more (P15). It does not apply the 24-hour presumption of P13 to mailed notice. That is a fair reading of P13 versus P15.
- the code treats leaving written evidence inside the unit (P19) as a condition of lawful entry. It is an obligation at the time of entry, so this is a fair reading.
- Purpose.repairsServicesShowingInspection lumps together showing the unit to purchasers and showing it to mortgagees, tenants, workers or contractors. It also lumps agreed repairs or services with necessary ones and with inspections. P16 allows oral notice only for showing to prospective or actual purchasers, so the code wrongly accepts oral notice for showing the unit to a prospective tenant, and the facts can't express the difference. P20 allows an oral agreement only for agreed repairs or services; the oralAgreementForRepairs flag partly captures that, but the purpose check is coarse.
- the presumptions in P13, P15 and P17 apply only 'in the absence of evidence to the contrary'. No fact records contrary evidence, so a notice that was rebutted is still treated as reasonable.
-/

namespace CaliforniaLaw.CIV.S1954

/-- Purpose of the entry (CIV 1954 P01-P07). -/
inductive Purpose where
  /-- Emergency (P02). -/
  | emergency
  /-- Necessary or agreed repairs, decorations, alterations or improvements, necessary or agreed services, showing the unit to purchasers, mortgagees, tenants, workers or contractors, or a Section 1950.5(f) inspection (P03). -/
  | repairsServicesShowingInspection
  /-- Tenant has abandoned or surrendered the premises (P04). -/
  | abandonedOrSurrendered
  /-- Court order (P05). -/
  | courtOrder
  /-- Purposes of Chapter 2.5 commencing with Section 1954.201 (P06). -/
  | chapter2_5
  /-- Compliance with Health and Safety Code Article 2.2 (Section 17973 et seq.) (P07). -/
  | healthAndSafety17973
  /-- Any other purpose. -/
  | other
  deriving DecidableEq, Repr

/-- How notice was given (P12-P16). -/
inductive NoticeMethod where
  /-- No notice. -/
  | none
  /-- Written notice personally delivered, left with a person of suitable age and discretion, or left on, near or under the usual entry door where a reasonable person would find it (P12). -/
  | writtenDelivered
  /-- Written notice mailed (P14-P15). -/
  | writtenMailed
  /-- Oral notice in person or by phone for showing to purchasers (P16). -/
  | oralForPurchaserShowing
  deriving DecidableEq, Repr

/-- Facts about one landlord entry into a dwelling unit. -/
structure Case where
  /-- Purpose of the entry (P01). -/
  purpose : Purpose := Purpose.other
  /-- The entry is during normal business hours (P08, P10). -/
  duringNormalHours : Bool := true
  /-- The tenant consents to entry outside normal hours at the time of entry (P08). -/
  tenantConsentsOffHours : Bool := false
  /-- The landlord abuses the right of access or uses it to harass the tenant (P09). -/
  abusiveOrHarassing : Bool := false
  /-- The tenant is present and consents to the entry at the time of entry (P25). -/
  tenantPresentAndConsents : Bool := false
  /-- How notice was given (P10-P16). -/
  noticeMethod : NoticeMethod := NoticeMethod.none
  /-- The written notice states the date, approximate time and purpose of entry (P11, P18). -/
  noticeHasDateTimePurpose : Bool := false
  /-- Hours between giving notice (or mailing it) and the entry (P13, P15, P17). Six days is 144 hours. -/
  noticeHoursBeforeEntry : Nat := 0
  /-- Apart from the presumptions, notice was found reasonable on the evidence (P10). -/
  noticeFoundReasonable : Bool := false
  /-- For oral purchaser-showing notice: the landlord or agent had told the tenant in writing within 120 days before the oral notice that the property is for sale and that oral contact may occur (P16). -/
  forSaleWrittenNoticeWithin120Days : Bool := false
  /-- For oral purchaser-showing notice: written evidence of the entry was left inside the unit at entry (P19). -/
  leftWrittenEvidence : Bool := false
  /-- Tenant and landlord orally agreed to an entry to make agreed repairs or supply agreed services (P20). -/
  oralAgreementForRepairs : Bool := false
  /-- That oral agreement stated the date and approximate time of entry (P21). -/
  agreementStatedDateTime : Bool := false
  /-- Days from the oral agreement to the entry (P21). -/
  daysFromAgreementToEntry : Nat := 0
  deriving DecidableEq, Repr

/-- Whether any notice of entry is required (false in an emergency, if tenant is present and consents at entry, or after abandonment or surrender; P23-P26). -/
-- (e) "No notice of entry is required under this section: (1) To respond to an emergency. (2) If the
--  tenant is present and consents to the entry at the time of entry. (3) After the tenant has
--  abandoned or surrendered the unit."
-- The oral agreement of (d)(3) is handled separately in noticeOk, not here.
def noticeRequired (c : Case) : Bool :=
  !(c.tenantPresentAndConsents
    || (match c.purpose with
        | Purpose.emergency => true
        | Purpose.abandonedOrSurrendered => true
        | _ => false))

/-- Whether the notice given is presumed reasonable (24 hours for written or purchaser-showing notice, mailing at least six days before; P13, P15, P17). false if no presumption applies; does not decide reasonableness otherwise. -/
-- (d)(1) "Twenty-four hours shall be presumed to be reasonable notice in absence of evidence to the
--  contrary." "Mailing of the notice at least six days prior to an intended entry is presumed
--  reasonable notice in the absence of evidence to the contrary."
-- (d)(2) "Twenty-four hours is presumed reasonable notice in the absence of evidence to the contrary."
-- Reading: "twenty-four hours" means at least 24 hours. The oral presumption also needs the written
-- for-sale notice within 120 days, and a purchaser-showing purpose (see questions).
-- Rebutting evidence is not modelled.
def noticePresumedReasonable (c : Case) : Bool :=
  match c.noticeMethod with
  | NoticeMethod.none => false
  | NoticeMethod.writtenDelivered => decide (c.noticeHoursBeforeEntry ≥ 24)
  | NoticeMethod.writtenMailed => decide (c.noticeHoursBeforeEntry ≥ 144)
  | NoticeMethod.oralForPurchaserShowing =>
      decide (c.noticeHoursBeforeEntry ≥ 24) && c.forSaleWrittenNoticeWithin120Days

-- (d)(1) "reasonable notice": reasonable if presumed so, or found reasonable on the evidence.
def noticeReasonable (c : Case) : Bool :=
  noticePresumedReasonable c || c.noticeFoundReasonable

-- (d)(3) "The tenant and the landlord may agree orally to an entry to make agreed repairs or supply
--  agreed services. The agreement shall include the date and approximate time of the entry, which
--  shall be within one week of the agreement. In this case, the landlord is not required to provide
--  the tenant a written notice."
def oralAgreementOk (c : Case) : Bool :=
  c.oralAgreementForRepairs && c.agreementStatedDateTime
    && decide (c.daysFromAgreementToEntry ≤ 7)
    && (match c.purpose with
        | Purpose.repairsServicesShowingInspection => true
        | _ => false)

-- (d)(1) "The notice shall include the date, approximate time, and purpose of the entry."
-- (d)(2) oral notice: only for showing to purchasers, after written for-sale notice, and "the landlord
--  or agent shall leave written evidence of the entry inside the unit."
def noticeOk (c : Case) : Bool :=
  oralAgreementOk c ||
  (match c.noticeMethod with
   | NoticeMethod.none => false
   | NoticeMethod.writtenDelivered => c.noticeHasDateTimePurpose && noticeReasonable c
   | NoticeMethod.writtenMailed => c.noticeHasDateTimePurpose && noticeReasonable c
   | NoticeMethod.oralForPurchaserShowing =>
       c.noticeHasDateTimePurpose && c.forSaleWrittenNoticeWithin120Days
         && c.leftWrittenEvidence && noticeReasonable c
         && (match c.purpose with
             | Purpose.repairsServicesShowingInspection => true
             | _ => false))

-- (b) "Except in cases of emergency or when the tenant has abandoned or surrendered the premises,
--  entry may not be made during other than normal business hours unless the tenant consents to an
--  entry during other than normal business hours at the time of entry."
def hoursOk (c : Case) : Bool :=
  c.duringNormalHours || c.tenantConsentsOffHours
    || (match c.purpose with
        | Purpose.emergency => true
        | Purpose.abandonedOrSurrendered => true
        | _ => false)

/-- Whether the landlord's entry is lawful under this section: permitted purpose, hours rule, no abuse, and notice rules satisfied or not required. Does NOT cover remedies. -/
-- (a) "A landlord may enter the dwelling unit only in the following cases:" the six purposes.
-- (c) "The landlord may not abuse the right of access or use it to harass the tenant."
-- Reading: every listed purpose is permitted; "other" is not, even with tenant consent. Where (b)
-- allows off-hours entry by consent, I let it override "enter only during normal business hours" in (d)(1).
def entryLawful (c : Case) : Bool :=
  (match c.purpose with
   | Purpose.other => false
   | _ => true)
  && hoursOk c
  && !c.abusiveOrHarassing
  && (!noticeRequired c || noticeOk c)

def tcase : Case :=
  { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenDelivered,
    noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 24 }

#guard entryLawful tcase == true
#guard entryLawful { tcase with noticeHoursBeforeEntry := 23 } == false
#guard entryLawful { tcase with noticeHoursBeforeEntry := 23, noticeFoundReasonable := true } == true
#guard entryLawful { tcase with noticeHasDateTimePurpose := false } == false
#guard noticePresumedReasonable { tcase with noticeMethod := NoticeMethod.writtenMailed, noticeHoursBeforeEntry := 144 } == true
#guard noticePresumedReasonable { tcase with noticeMethod := NoticeMethod.writtenMailed, noticeHoursBeforeEntry := 143 } == false
#guard noticePresumedReasonable { tcase with noticeHoursBeforeEntry := 24 } == true
#guard noticePresumedReasonable { tcase with noticeHoursBeforeEntry := 23 } == false
#guard noticePresumedReasonable {} == false
#guard entryLawful { purpose := Purpose.emergency, duringNormalHours := false } == true
#guard entryLawful { purpose := Purpose.courtOrder, duringNormalHours := false, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 48 } == false
#guard entryLawful { tcase with duringNormalHours := false, tenantConsentsOffHours := true } == true
#guard entryLawful { tcase with abusiveOrHarassing := true } == false
#guard entryLawful { purpose := Purpose.other, tenantPresentAndConsents := true } == false
#guard noticeRequired { purpose := Purpose.abandonedOrSurrendered } == false
#guard noticeRequired { purpose := Purpose.courtOrder, tenantPresentAndConsents := true } == false
#guard noticeRequired { purpose := Purpose.courtOrder } == true
#guard entryLawful { purpose := Purpose.repairsServicesShowingInspection, oralAgreementForRepairs := true, agreementStatedDateTime := true, daysFromAgreementToEntry := 7 } == true
#guard entryLawful { purpose := Purpose.repairsServicesShowingInspection, oralAgreementForRepairs := true, agreementStatedDateTime := true, daysFromAgreementToEntry := 8 } == false
#guard entryLawful { tcase with noticeMethod := NoticeMethod.oralForPurchaserShowing, forSaleWrittenNoticeWithin120Days := true, leftWrittenEvidence := true } == true
#guard entryLawful { tcase with noticeMethod := NoticeMethod.oralForPurchaserShowing, forSaleWrittenNoticeWithin120Days := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- emergency no notice required (P24): emergency
#guard (noticeRequired { purpose := Purpose.emergency } == false)

-- tenant present and consents (P25): present and consents
#guard (noticeRequired { purpose := Purpose.repairsServicesShowingInspection, tenantPresentAndConsents := true } == false)

-- repairs requires notice (P10): no exception
#guard (noticeRequired { purpose := Purpose.repairsServicesShowingInspection } == true)

-- written delivered 24h presumed (P13): 24 hours presumed reasonable
#guard (noticePresumedReasonable { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 24 } == true)

-- written delivered 23h (P13): under 24 hours
#guard (noticePresumedReasonable { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 23 } == false)

-- mailed 144h (P15): at least six days
#guard (noticePresumedReasonable { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenMailed, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 144 } == true)

-- mailed 23h (P13 P15): under six days and under 24 hours
#guard (noticePresumedReasonable { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenMailed, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 23 } == false)

-- oral showing 24h (P16 P17): 24 hours presumed
#guard (noticePresumedReasonable { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.oralForPurchaserShowing, noticeHasDateTimePurpose := true, forSaleWrittenNoticeWithin120Days := true, noticeHoursBeforeEntry := 24 } == true)

-- oral showing 23h (P17): under 24 hours
#guard (noticePresumedReasonable { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.oralForPurchaserShowing, noticeHasDateTimePurpose := true, forSaleWrittenNoticeWithin120Days := true, noticeHoursBeforeEntry := 23 } == false)

-- emergency off hours lawful (P02 P08 P24): emergency excepted from hours and notice
#guard (entryLawful { purpose := Purpose.emergency, duringNormalHours := false } == true)

-- abandoned off hours lawful (P04 P08 P26): abandonment excepted
#guard (entryLawful { purpose := Purpose.abandonedOrSurrendered, duringNormalHours := false } == true)

-- repairs with proper notice (P03 P10 P11 P13): all rules met
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 24 } == true)

-- abusive entry (P09): may not abuse access
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, abusiveOrHarassing := true, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 48 } == false)

-- off hours without consent (P08 P10): outside normal hours
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, duringNormalHours := false, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 48 } == false)

-- other purpose (P01): not a permitted purpose
#guard (entryLawful { purpose := Purpose.other, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 48 } == false)

-- no notice, tenant absent (P10): notice required
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection } == false)

-- no notice, tenant present consents (P25): notice excused
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, tenantPresentAndConsents := true } == true)

-- notice missing contents (P11): notice must include date, time, purpose
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := false, noticeHoursBeforeEntry := 48, noticeFoundReasonable := true } == false)

-- short notice not found reasonable (P10 P13): no presumption, not shown reasonable
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.writtenDelivered, noticeHasDateTimePurpose := true, noticeHoursBeforeEntry := 12, noticeFoundReasonable := false } == false)

-- oral showing lawful (P16 P17 P18 P19): all oral-notice conditions met
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.oralForPurchaserShowing, noticeHasDateTimePurpose := true, forSaleWrittenNoticeWithin120Days := true, leftWrittenEvidence := true, noticeHoursBeforeEntry := 24 } == true)

-- oral showing without for-sale notice (P16): oral notice needs prior written for-sale notice
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.oralForPurchaserShowing, noticeHasDateTimePurpose := true, forSaleWrittenNoticeWithin120Days := false, leftWrittenEvidence := true, noticeHoursBeforeEntry := 24 } == false)

-- oral showing no written evidence left (P19): must leave written evidence
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, noticeMethod := NoticeMethod.oralForPurchaserShowing, noticeHasDateTimePurpose := true, forSaleWrittenNoticeWithin120Days := true, leftWrittenEvidence := false, noticeHoursBeforeEntry := 24 } == false)

-- oral repair agreement 6 days (P20 P21 P22): within one week, no written notice needed
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, oralAgreementForRepairs := true, agreementStatedDateTime := true, daysFromAgreementToEntry := 6 } == true)

-- oral repair agreement 8 days (P21): beyond one week
#guard (entryLawful { purpose := Purpose.repairsServicesShowingInspection, oralAgreementForRepairs := true, agreementStatedDateTime := true, daysFromAgreementToEntry := 8 } == false)

end CaliforniaLaw.CIV.S1954

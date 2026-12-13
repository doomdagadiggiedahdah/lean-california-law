/-!
# Civil Code § 1788.15

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 9 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** (a) No debt collector shall collect or attempt to collect a covered debt by means of judicial proceedings when the debt collector knows that service of process, where essential to jurisdiction over the debtor or their property, has not been legally effected.

**P02** (b) No debt collector shall collect or attempt to collect a covered debt, other than one reduced to judgment, by means of judicial proceedings in a county other than the county in which the debtor has incurred the covered debt or the county in which the debtor resides at the time those proceedings are instituted, or resided at the time the debt was incurred.

**P03** (c) Notwithstanding subdivision (b), when the obligation of the debtor arises from a guaranty by the debtor of a covered commercial debt, a debt collector may collect or attempt to collect covered commercial debt by means of a judicial proceeding in the county in which the nonnatural person for whose purpose the commercial debt was incurred is located.

**P04** (d) This section shall apply to all delinquent covered commercial debt sold or assigned on or after July 1, 2025.
-/

/-!
## Choices made where the text is open

- Subdivision (d) scope: I read it as limiting the whole section (a)-(c) for delinquent covered commercial debt to debt sold or assigned on or after 2025-07-01. It could instead limit only subdivision (c). Please confirm.
- Commercial debt marked delinquent with no recorded sale or assignment date is treated as not covered by the section; please confirm.
- If service is legally effected but the collector "knows" otherwise, I treat the service as effected, so (a) is not violated.
- The header has one isCoveredDebt flag; it has no separate flag for "covered commercial debt", so (c) and (d) rely on guarantyOfCommercialDebt and delinquentCommercialDebt only.
- Under (c), a guaranty-of-commercial-debt case in the nonnatural person's county is treated as permitted even if (b) would otherwise be violated; (c) does not displace (a).
- Delinquent covered commercial debt sold or assigned before July 1, 2025 (e.g. June 30, 2025): P04 says the section applies to debt sold on or after that date, but does not expressly say it does not apply to earlier-sold debt (e.g. as a covered debt generally).
- Delinquent commercial debt with no sale or assignment date at all: unclear whether P04 takes it out of the section.
- Whether the P03 guaranty exception is available for a guaranty when the commercial debt was not sold/assigned on or after July 1, 2025.
-/

/-!
## Points a checker marked as unclear or missing

- P04 is read as a limit. Delinquent covered commercial debt that was never sold or assigned, or that was sold or assigned before 2025-07-01, is treated as outside the section. The text says only that the section 'shall apply to all' such debt sold on or after that date. Reading it as only an extension is also possible, but the code's limiting reading is fair.
-/

namespace CaliforniaLaw.CIV.S1788_15

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a debt collector's judicial collection action. -/
structure Case where
  /-- P01: the debt is a covered debt. -/
  isCoveredDebt : Bool := true
  /-- P01: collection is by means of judicial proceedings. -/
  byJudicialProceeding : Bool := true
  /-- P01: service of process is essential to jurisdiction over the debtor or their property. -/
  serviceEssentialToJurisdiction : Bool := false
  /-- P01: service of process has been legally effected. -/
  serviceLegallyEffected : Bool := false
  /-- P01: the debt collector knows service has not been legally effected. -/
  collectorKnowsServiceNotEffected : Bool := false
  /-- P02: the debt has been reduced to judgment. -/
  reducedToJudgment : Bool := false
  /-- P02: proceeding is in the county where the debtor incurred the debt. -/
  inCountyDebtIncurred : Bool := false
  /-- P02: proceeding is in the county where the debtor resides when proceedings were instituted. -/
  inCountyResidesAtInstitution : Bool := false
  /-- P02: proceeding is in the county where the debtor resided when the debt was incurred. -/
  inCountyResidedAtIncurrence : Bool := false
  /-- P03: the debtor's obligation arises from a guaranty by the debtor of a covered commercial debt. -/
  guarantyOfCommercialDebt : Bool := false
  /-- P03: proceeding is in the county where the nonnatural person for whose purpose the commercial debt was incurred is located. -/
  inCountyOfNonnaturalPerson : Bool := false
  /-- P04: the debt is delinquent covered commercial debt. -/
  delinquentCommercialDebt : Bool := false
  /-- P04: date the commercial debt was sold or assigned, if it was. -/
  saleOrAssignmentDate : Option Date := none
  deriving DecidableEq, Repr

/- Helper: a date as a comparable number. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- (d) "This section shall apply to all delinquent covered commercial debt sold or
   assigned on or after July 1, 2025."
   Plainest reading (see the open points above): for delinquent commercial debt the whole
   section applies only if the debt was sold or assigned on or after 2025-07-01.
   Commercial debt with no sale date, or an earlier one, is not covered.
   Debt that is not commercial is not affected by (d). -/
def sectionApplies (c : Case) : Bool :=
  if c.delinquentCommercialDebt then
    match c.saleOrAssignmentDate with
    | none => false
    | some d => decide (20250701 ≤ dateKey d)
  else true

/- (a) "No debt collector shall collect or attempt to collect a covered debt by means of
   judicial proceedings when the debt collector knows that service of process, where
   essential to jurisdiction over the debtor or their property, has not been legally effected."
   (b) "No debt collector shall collect or attempt to collect a covered debt, other than one
   reduced to judgment, by means of judicial proceedings in a county other than the county
   in which the debtor has incurred the covered debt or the county in which the debtor
   resides at the time those proceedings are instituted, or resided at the time the debt
   was incurred."
   (c) "Notwithstanding subdivision (b), when the obligation of the debtor arises from a
   guaranty by the debtor of a covered commercial debt, a debt collector may collect or
   attempt to collect covered commercial debt by means of a judicial proceeding in the
   county in which the nonnatural person for whose purpose the commercial debt was
   incurred is located." -/
/-- 1 if this section prohibits the collector's judicial collection attempt (P01 or P02 violated, counting the P03 guaranty exception and the P04 applicability date for commercial debt); 0 if not prohibited. Does not cover remedies or other sections. -/
def isProhibited (c : Case) : Nat :=
  let p01 := c.serviceEssentialToJurisdiction && c.collectorKnowsServiceNotEffected
    && !c.serviceLegallyEffected
  let allowedCounty := c.inCountyDebtIncurred || c.inCountyResidesAtInstitution
    || c.inCountyResidedAtIncurrence
  let guarantyOk := c.guarantyOfCommercialDebt && c.inCountyOfNonnaturalPerson
  let p02 := !c.reducedToJudgment && !allowedCounty && !guarantyOk
  if sectionApplies c && c.isCoveredDebt && c.byJudicialProceeding && (p01 || p02) then 1 else 0

#guard isProhibited {} == 1
#guard isProhibited { inCountyDebtIncurred := true } == 0
#guard isProhibited { inCountyResidesAtInstitution := true } == 0
#guard isProhibited { reducedToJudgment := true } == 0
#guard isProhibited { inCountyDebtIncurred := true, serviceEssentialToJurisdiction := true, collectorKnowsServiceNotEffected := true } == 1
#guard isProhibited { inCountyDebtIncurred := true, serviceEssentialToJurisdiction := true, collectorKnowsServiceNotEffected := true, serviceLegallyEffected := true } == 0
#guard isProhibited { guarantyOfCommercialDebt := true, inCountyOfNonnaturalPerson := true } == 0
#guard isProhibited { guarantyOfCommercialDebt := true } == 1
#guard isProhibited { delinquentCommercialDebt := true, saleOrAssignmentDate := some (Date.mk 2025 7 1) } == 1
#guard isProhibited { delinquentCommercialDebt := true, saleOrAssignmentDate := some (Date.mk 2025 6 30) } == 0
#guard isProhibited { delinquentCommercialDebt := true } == 0
#guard isProhibited { isCoveredDebt := false } == 0
#guard isProhibited { byJudicialProceeding := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default: covered debt sued in unrelated county (P02): covered debt not reduced to judgment, suit in none of the three permitted counties
#guard (isProhibited {} == 1)

-- county where debt incurred (P02): county where the debtor incurred the debt is permitted
#guard (isProhibited {inCountyDebtIncurred := true} == 0)

-- county of residence at institution (P02): county where debtor resides when proceedings instituted is permitted
#guard (isProhibited {inCountyResidesAtInstitution := true} == 0)

-- county of residence at incurrence (P02): county where debtor resided when debt incurred is permitted
#guard (isProhibited {inCountyResidedAtIncurrence := true} == 0)

-- judgment debt in other county (P02): (b) excludes debts reduced to judgment; no P01 facts
#guard (isProhibited {reducedToJudgment := true} == 0)

-- not a covered debt (P01 P02): section reaches only covered debt
#guard (isProhibited {isCoveredDebt := false} == 0)

-- not by judicial proceeding (P01 P02): both prohibitions are about judicial proceedings
#guard (isProhibited {byJudicialProceeding := false} == 0)

-- known lack of essential service (P01): collector knows essential service not effected
#guard (isProhibited {inCountyDebtIncurred := true, serviceEssentialToJurisdiction := true, collectorKnowsServiceNotEffected := true} == 1)

-- service not effected but collector unaware (P01): P01 requires the collector to know; county is proper
#guard (isProhibited {inCountyDebtIncurred := true, serviceEssentialToJurisdiction := true} == 0)

-- knows no service but service not essential (P01): P01 applies only where service is essential to jurisdiction
#guard (isProhibited {inCountyDebtIncurred := true, collectorKnowsServiceNotEffected := true} == 0)

-- judgment debt plus known lack of service (P01 P02): the judgment exclusion is only in (b); (a) still applies
#guard (isProhibited {reducedToJudgment := true, serviceEssentialToJurisdiction := true, collectorKnowsServiceNotEffected := true} == 1)

-- guaranty sued where nonnatural person located (P03 P04): (c) permits the county where the nonnatural person is located, notwithstanding (b)
#guard (isProhibited {guarantyOfCommercialDebt := true, inCountyOfNonnaturalPerson := true, delinquentCommercialDebt := true, saleOrAssignmentDate := some ({year := 2025, month := 8, day := 1} : Date)} == 0)

-- guaranty sued in no permitted county (P02 P03 P04): (c) adds only the nonnatural person's county; none of the counties fits
#guard (isProhibited {guarantyOfCommercialDebt := true, delinquentCommercialDebt := true, saleOrAssignmentDate := some ({year := 2025, month := 8, day := 1} : Date)} == 1)

-- guaranty in proper county but known lack of service (P01 P03 P04): (c) overrides only (b), not (a)
#guard (isProhibited {guarantyOfCommercialDebt := true, inCountyOfNonnaturalPerson := true, serviceEssentialToJurisdiction := true, collectorKnowsServiceNotEffected := true, delinquentCommercialDebt := true, saleOrAssignmentDate := some ({year := 2025, month := 8, day := 1} : Date)} == 1)

-- commercial debt sold exactly July 1 2025, wrong county (P02 P04): on or after July 1, 2025: section applies
#guard (isProhibited {delinquentCommercialDebt := true, saleOrAssignmentDate := some ({year := 2025, month := 7, day := 1} : Date)} == 1)

-- commercial debt sold July 2 2025, wrong county (P02 P04): after July 1, 2025: section applies
#guard (isProhibited {delinquentCommercialDebt := true, saleOrAssignmentDate := some ({year := 2025, month := 7, day := 2} : Date)} == 1)

-- commercial debt sold 2026, proper county (P02 P04): section applies but the county is permitted
#guard (isProhibited {delinquentCommercialDebt := true, inCountyDebtIncurred := true, saleOrAssignmentDate := some ({year := 2026, month := 1, day := 1} : Date)} == 0)

end CaliforniaLaw.CIV.S1788_15

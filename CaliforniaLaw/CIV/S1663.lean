/-!
# Civil Code § 1663

Status: **passed**

## The law

Stats. 1998, Ch. 62, Sec. 1 (AB 185, 1997-98 session). In force from 1998-06-05.

**P01** (a) As used in this section, the following terms shall have the following meanings:

**P02** (1) “Euro” means the currency of participating member states of the European Union that adopt a single currency in accordance with the Treaty on European Union signed February 7, 1992, as amended from time to time.

**P03** (2) “Introduction of the euro” includes, but is not limited to, the implementation from time to time of economic and
monetary union in member states of the European Union in accordance with the Treaty on European Union signed February 7, 1992, as amended from time to time.

**P04** (3) “ECU” or “European Currency Unit” means the currency basket that is from time to time used as the unit of account of the European community, as defined in European Council Regulation No. 3320/94.

**P05** (b) If a subject or medium of payment of a contract, security, or instrument is the ECU or a currency that has been substituted or replaced by the euro, the euro shall be a commercially reasonable substitute and substantial equivalent that may be either tendered or used in determining the value of the ECU or currency, in each case at the conversion rate specified in, and otherwise calculated in accordance with, the regulations adopted by the Council of the European Union.

**P06** (c) The introduction of the euro, the tendering of euros in connection with any obligation in compliance with subdivision (b), the determining of the value of any obligation in compliance with subdivision (b), or the calculating or determining of the subject or medium of payment of a contract, security, or instrument with reference to an interest rate or other basis that has been substituted or replaced due to the introduction of the euro and that is a commercially reasonable substitute and substantial equivalent, shall neither have the effect of discharging or excusing performance under any contract, security, or instrument, nor give a party the right unilaterally to alter or terminate any contract, security, or instrument.

**P07** (d) This section shall be subject to any agreements between parties with specific reference to, or agreement regarding, the introduction of the euro.

**P08** (e) Notwithstanding the Commercial Code or any other law of this state, this section shall apply to all contracts, securities, and instruments, including contracts with respect to commercial transactions, and shall not be deemed to be displaced by any other law of this state.

**P09** (f) In the event of other currency changes, the provisions of this section with respect to the euro shall not be interpreted as creating any negative inference or negative presumption regarding the validity or enforceability of contracts, securities, or instruments denominated in whole or part in those other currencies.
-/

/-!
## Choices made where the text is open

- P06: "that is a commercially reasonable substitute and substantial equivalent" is read as attaching only to the replaced-basis event, not to tender or valuation. Tender and valuation depend on compliance with (b) instead.
- P06: "in compliance with subdivision (b)" is read as euroSubstitutionAllowed = 1 (ECU or replaced currency, Council rate, and no agreement excluding substitution).
- P07: "subject to any agreements ... with specific reference to ... the introduction of the euro" is read narrowly. An agreement only changes the result if it excludes substitution (affects P05) or allows excuse or alteration (affects P06). An agreement that says neither changes nothing.
- P06: if an agreement excludes substitution but does not allow excuse, then tender or valuation is not in compliance with (b), so there is no protection (0) for those events. The introduction of the euro itself is still protected.
- Tender or valuation otherwise in compliance with (b) where a euro agreement excludes euro substitution: whether the tender is still "in compliance with subdivision (b)" for P06 is not stated.
- agreementExcludesEuroSubstitution set without hasEuroAgreement: inconsistent facts, not addressed.
- A euro agreement that allows excuse but does not mention substitution: whether it affects (b) substitution is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P07 says the section is 'subject to' euro-specific agreements without saying how; the code splits this into two flags (agreement excludes substitution under (b); agreement allows excuse/alteration under (c)). That is a fair reading.
- euroSubstitutionAllowed requires the tender/valuation to be at the Council conversion rate (euroAtCouncilRate). P05 says the substitution is 'in each case at the conversion rate', so reading the rate as a condition of compliance is fair.
- P08 (applies notwithstanding Commercial Code / not displaced by other state law) and P09 (no negative inference for other currency changes) are not modeled; no function answers questions they govern.
- the definitions in P02-P04 (what counts as the euro, introduction of the euro, the ECU) are folded into the Bool subjectIsEcuOrReplacedCurrency; the model cannot test whether a given currency qualifies.
-/

namespace CaliforniaLaw.CIV.S1663

/-- Which euro-related event a party relies on (P06). -/
inductive EuroEvent where
  /-- The introduction of the euro itself. -/
  | introduction
  /-- Tendering euros in connection with an obligation. -/
  | tenderOfEuros
  /-- Determining the value of an obligation in euros. -/
  | valuationInEuros
  /-- Calculating the subject or medium of payment by reference to an interest rate or basis replaced due to the euro. -/
  | replacedBasis
deriving DecidableEq, Repr

/-- A contract, security or instrument affected by the euro (CIV 1663). -/
structure Case where
  /-- A subject or medium of payment is the ECU or a currency substituted or replaced by the euro (P05). -/
  subjectIsEcuOrReplacedCurrency : Bool := false
  /-- Euros are tendered or used in valuing, at the conversion rate specified in and calculated per the Council of the European Union regulations (P05). -/
  euroAtCouncilRate : Bool := false
  /-- The event the party relies on (P06). -/
  event : EuroEvent := .introduction
  /-- For the replaced-basis event: the replacement basis is a commercially reasonable substitute and substantial equivalent (P06). -/
  replacedBasisIsCommerciallyReasonableEquivalent : Bool := false
  /-- The parties have an agreement with specific reference to, or regarding, the introduction of the euro (P07). -/
  hasEuroAgreement : Bool := false
  /-- That agreement provides that euro substitution under (b) does not apply or is changed (for example, euros shall not be tendered) (P07). -/
  agreementExcludesEuroSubstitution : Bool := false
  /-- That agreement allows discharge or excuse of performance, or a right to alter or terminate, on the event (P07). -/
  agreementAllowsExcuseOrAlteration : Bool := false
deriving DecidableEq, Repr

/-- 1 if the euro may be tendered or used to value the ECU or replaced currency under (b): the subject is the ECU or a replaced currency, at the Council rate, and no euro agreement excludes substitution; else 0. -/
-- "If a subject or medium of payment of a contract, security, or instrument is the ECU or a
-- currency that has been substituted or replaced by the euro, the euro shall be a commercially
-- reasonable substitute and substantial equivalent that may be either tendered or used in
-- determining the value of the ECU or currency, in each case at the conversion rate specified in
-- ... the regulations adopted by the Council of the European Union."
-- "This section shall be subject to any agreements between parties with specific reference to, or
-- agreement regarding, the introduction of the euro."
def euroSubstitutionAllowed (c : Case) : Nat :=
  if c.subjectIsEcuOrReplacedCurrency && c.euroAtCouncilRate
      && !(c.hasEuroAgreement && c.agreementExcludesEuroSubstitution) then 1 else 0

/-- 1 if the section says the relied-on event does not discharge or excuse performance and gives no right unilaterally to alter or terminate (introduction: always, unless the agreement says otherwise; tender or valuation: only if in compliance with (b); replaced basis: only if commercially reasonable and substantially equivalent); 0 if the section gives no such protection, including when a euro agreement allows excuse or alteration. 0 does NOT mean excuse is granted. -/
-- "The introduction of the euro, the tendering of euros ... in compliance with subdivision (b), the
-- determining of the value of any obligation in compliance with subdivision (b), or the calculating
-- or determining of the subject or medium of payment ... with reference to an interest rate or
-- other basis that has been substituted or replaced due to the introduction of the euro and that is
-- a commercially reasonable substitute and substantial equivalent, shall neither have the effect of
-- discharging or excusing performance ..., nor give a party the right unilaterally to alter or
-- terminate any contract, security, or instrument."
def eventCannotExcuseOrAlter (c : Case) : Nat :=
  if c.hasEuroAgreement && c.agreementAllowsExcuseOrAlteration then 0
  else
    match c.event with
    | EuroEvent.introduction => 1
    | EuroEvent.tenderOfEuros => euroSubstitutionAllowed c
    | EuroEvent.valuationInEuros => euroSubstitutionAllowed c
    | EuroEvent.replacedBasis => if c.replacedBasisIsCommerciallyReasonableEquivalent then 1 else 0

-- Tests
def testEuro : Case := { subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := true }

#guard euroSubstitutionAllowed testEuro == 1
#guard euroSubstitutionAllowed { testEuro with euroAtCouncilRate := false } == 0
#guard euroSubstitutionAllowed { testEuro with subjectIsEcuOrReplacedCurrency := false } == 0
#guard euroSubstitutionAllowed { testEuro with hasEuroAgreement := true, agreementExcludesEuroSubstitution := true } == 0
#guard euroSubstitutionAllowed { testEuro with agreementExcludesEuroSubstitution := true } == 1
#guard eventCannotExcuseOrAlter {} == 1
#guard eventCannotExcuseOrAlter { testEuro with event := EuroEvent.tenderOfEuros } == 1
#guard eventCannotExcuseOrAlter { event := EuroEvent.tenderOfEuros } == 0
#guard eventCannotExcuseOrAlter { testEuro with event := EuroEvent.valuationInEuros } == 1
#guard eventCannotExcuseOrAlter { event := EuroEvent.valuationInEuros } == 0
#guard eventCannotExcuseOrAlter { event := EuroEvent.replacedBasis } == 0
#guard eventCannotExcuseOrAlter { event := EuroEvent.replacedBasis, replacedBasisIsCommerciallyReasonableEquivalent := true } == 1
#guard eventCannotExcuseOrAlter { hasEuroAgreement := true, agreementAllowsExcuseOrAlteration := true } == 0
#guard eventCannotExcuseOrAlter { agreementAllowsExcuseOrAlteration := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ECU subject at Council rate (P05): subject is ECU/replaced currency and euro used at the Council rate
#guard (euroSubstitutionAllowed {subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := true} == 1)

-- subject not ECU or replaced currency (P05): (b) applies only if subject or medium is ECU or a replaced currency
#guard (euroSubstitutionAllowed {subjectIsEcuOrReplacedCurrency := false, euroAtCouncilRate := true} == 0)

-- not at Council rate (P05): in each case at the conversion rate specified in the Council regulations
#guard (euroSubstitutionAllowed {subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := false} == 0)

-- nothing set (P05): no ECU or replaced currency
#guard (euroSubstitutionAllowed {} == 0)

-- agreement excludes substitution (P05 P07): section is subject to agreements regarding introduction of the euro
#guard (euroSubstitutionAllowed {subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := true, hasEuroAgreement := true, agreementExcludesEuroSubstitution := true} == 0)

-- euro agreement that does not exclude substitution (P05 P07): agreement does not change (b)
#guard (euroSubstitutionAllowed {subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := true, hasEuroAgreement := true} == 1)

-- introduction, no agreement (P06): introduction of the euro shall not discharge or excuse performance
#guard (eventCannotExcuseOrAlter {event := .introduction} == 1)

-- introduction, agreement allows excuse (P06 P07): section subject to the parties' euro agreement
#guard (eventCannotExcuseOrAlter {event := .introduction, hasEuroAgreement := true, agreementAllowsExcuseOrAlteration := true} == 0)

-- introduction, agreement does not allow excuse (P06 P07): agreement does not override P06
#guard (eventCannotExcuseOrAlter {event := .introduction, hasEuroAgreement := true} == 1)

-- tender in compliance with (b) (P05 P06): tendering euros in compliance with (b)
#guard (eventCannotExcuseOrAlter {event := .tenderOfEuros, subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := true} == 1)

-- tender, subject not ECU (P05 P06): not in compliance with (b)
#guard (eventCannotExcuseOrAlter {event := .tenderOfEuros, euroAtCouncilRate := true} == 0)

-- tender, not at Council rate (P05 P06): not at the conversion rate so not in compliance with (b)
#guard (eventCannotExcuseOrAlter {event := .tenderOfEuros, subjectIsEcuOrReplacedCurrency := true} == 0)

-- valuation in compliance with (b) (P05 P06): determining value in compliance with (b)
#guard (eventCannotExcuseOrAlter {event := .valuationInEuros, subjectIsEcuOrReplacedCurrency := true, euroAtCouncilRate := true} == 1)

-- valuation not in compliance (P05 P06): not in compliance with (b)
#guard (eventCannotExcuseOrAlter {event := .valuationInEuros} == 0)

-- replaced basis reasonable equivalent (P06): basis replaced due to euro and commercially reasonable substitute and substantial equivalent
#guard (eventCannotExcuseOrAlter {event := .replacedBasis, replacedBasisIsCommerciallyReasonableEquivalent := true} == 1)

-- replaced basis not equivalent (P06): P06 protection requires commercially reasonable equivalent
#guard (eventCannotExcuseOrAlter {event := .replacedBasis, replacedBasisIsCommerciallyReasonableEquivalent := false} == 0)

-- replaced basis reasonable but agreement allows excuse (P06 P07): section subject to euro agreement
#guard (eventCannotExcuseOrAlter {event := .replacedBasis, replacedBasisIsCommerciallyReasonableEquivalent := true, hasEuroAgreement := true, agreementAllowsExcuseOrAlteration := true} == 0)

end CaliforniaLaw.CIV.S1663

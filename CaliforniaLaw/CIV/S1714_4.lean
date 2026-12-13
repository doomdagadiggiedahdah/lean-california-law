/-!
# Civil Code § 1714.4

Status: **passed**

## The law

Stats. 2006, Ch. 820, Sec. 2 (AB 2440, 2005-06 session). In force from 2007-01-01.

**P01** (a) Any person or business entity that knowingly assists a child support obligor who has an unpaid child support obligation to escape, evade, or avoid paying court-ordered or court-approved child support shall be liable for three times the value of the assistance provided, such as the fair market value of the obligor’s assets transferred or hidden.

**P02** The maximum liability imposed by this section shall not exceed the entire child support obligation due.

**P03** Any funds or assets collected pursuant to this section shall be paid to the child support
obligee, and shall not reduce the amount of the unpaid child support obligation.

**P04** Upon the satisfaction of the unpaid child support obligation, this section shall not apply.

**P05** (b) For purposes of this section, actions taken to knowingly assist a child support obligor to escape, evade, or avoid paying court-ordered or court-approved child support include, with actual knowledge of the child support obligation, helping to hide or transfer assets of the child support obligor.

**P06** (c) This section shall not apply to a financial institution unless the financial institution has actual knowledge of the child support obligation and, with that knowledge, knowingly assists the obligor to escape, evade, or avoid paying the child support obligation.

**P07** However, a financial institution with knowledge of an asset transfer has no duty to inquire into the rightfulness of the transaction, nor shall it be
deemed to have knowingly assisted an obligor to escape, evade, or avoid paying the child support obligation if that assistance is provided by an employee or agent of the financial institution acting outside the terms and conditions of employment or agency without the actual knowledge of the financial institution.
-/

/-!
## Choices made where the text is open

- The rogue employee or agent rule (P07) says the institution is not deemed to have knowingly assisted if the assistance was given outside employment "without the actual knowledge of the financial institution". Knowledge of what is unclear: the assistance, or the obligation. I followed the header and let the rogue flag remove liability whenever it is true.
- The cap is "the entire child support obligation due". I used obligationDueCents as given. Should amounts already paid or accrued later affect it?
- Does the P04 cutoff ("upon the satisfaction ... this section shall not apply") also remove liability for assistance given before the obligation was satisfied? I assumed it does.
- A non-financial-institution defendant where the assistance was given by a rogue employee or agent acting outside their employment: P07's safe harbor is written only for financial institutions, and the section doesn't say whether other businesses are liable for such assistance.
- "Entire child support obligation due" (P02) could mean the whole obligation or only the unpaid part. The cap uses the obligationDueCents field as given.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (funds go to the obligee and do not reduce the obligation) is not modeled.
-/

namespace CaliforniaLaw.CIV.S1714_4

/-- Facts about a person or entity accused of assisting a child support obligor (P01-P07). -/
structure Case where
  /-- The obligor has an unpaid court-ordered or court-approved child support obligation (P01). -/
  obligorHasUnpaidObligation : Bool := false
  /-- The unpaid child support obligation has been satisfied (P04). -/
  obligationSatisfied : Bool := false
  /-- Entire child support obligation due, in cents (P02). -/
  obligationDueCents : Nat := 0
  /-- The defendant knowingly assisted the obligor to escape, evade or avoid paying, e.g. by hiding or transferring assets, with actual knowledge of the obligation (P01, P05). -/
  knowinglyAssisted : Bool := false
  /-- Value of the assistance provided, in cents, e.g. fair market value of assets transferred or hidden (P01). -/
  assistanceValueCents : Nat := 0
  /-- The defendant is a financial institution (P06). -/
  isFinancialInstitution : Bool := false
  /-- The financial institution had actual knowledge of the child support obligation (P06). -/
  institutionHadActualKnowledge : Bool := false
  /-- The assistance was given by an employee or agent acting outside the terms of employment or agency, without the institution's actual knowledge (P07). -/
  assistanceByRogueEmployeeOrAgent : Bool := false
  deriving DecidableEq, Repr

/-- Helper: whether the section applies to this defendant at all. -/
/- (a): "Any person or business entity that knowingly assists a child support obligor who has an
   unpaid child support obligation ..." (P04) "Upon the satisfaction of the unpaid child support
   obligation, this section shall not apply."
   (c): "This section shall not apply to a financial institution unless the financial institution
   has actual knowledge of the child support obligation and, with that knowledge, knowingly
   assists the obligor ..." plus: not deemed to have knowingly assisted if the assistance is
   provided by an employee or agent acting outside employment/agency without the institution's
   actual knowledge. -/
def sectionApplies (c : Case) : Bool :=
  c.obligorHasUnpaidObligation && !c.obligationSatisfied && c.knowinglyAssisted &&
  (!c.isFinancialInstitution ||
    (c.institutionHadActualKnowledge && !c.assistanceByRogueEmployeeOrAgent))

/-- Liability in cents of the defendant under this section: three times the assistance value,
capped at the entire obligation due; 0 if the section does not apply. Does NOT cover
who receives the money or other liability. -/
/- "shall be liable for three times the value of the assistance provided ... The maximum
   liability imposed by this section shall not exceed the entire child support obligation due." -/
def liabilityCents (c : Case) : Nat :=
  if sectionApplies c then min (3 * c.assistanceValueCents) c.obligationDueCents else 0

def base : Case :=
  { obligorHasUnpaidObligation := true, knowinglyAssisted := true,
    assistanceValueCents := 1000, obligationDueCents := 100000 }

#guard liabilityCents base == 3000
#guard liabilityCents { base with obligationDueCents := 3000 } == 3000
#guard liabilityCents { base with obligationDueCents := 2999 } == 2999
#guard liabilityCents { base with obligationDueCents := 3001 } == 3000
#guard liabilityCents { base with obligationSatisfied := true } == 0
#guard liabilityCents { base with knowinglyAssisted := false } == 0
#guard liabilityCents { base with obligorHasUnpaidObligation := false } == 0
#guard liabilityCents { base with isFinancialInstitution := true } == 0
#guard liabilityCents { base with isFinancialInstitution := true, institutionHadActualKnowledge := true } == 3000
def fiRogue : Case :=
  { base with isFinancialInstitution := true, institutionHadActualKnowledge := true, assistanceByRogueEmployeeOrAgent := true }

#guard liabilityCents fiRogue == 0
#guard liabilityCents { base with assistanceValueCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- triple under cap (P01 P02): 3 x $1,000 = $3,000, below $10,000 obligation
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000} == 300000)

-- triple equals obligation (P01 P02): 3 x 100000 = 300000, equal to cap
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 300000, knowinglyAssisted := true, assistanceValueCents := 100000} == 300000)

-- obligation one cent below triple (P02): capped at entire obligation due
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 299999, knowinglyAssisted := true, assistanceValueCents := 100000} == 299999)

-- obligation one cent above triple (P01 P02): triple is below cap
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 300001, knowinglyAssisted := true, assistanceValueCents := 100000} == 300000)

-- large assistance capped (P02): 3,000,000 capped at 500,000
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 500000, knowinglyAssisted := true, assistanceValueCents := 1000000} == 500000)

-- obligation satisfied (P04): section does not apply after satisfaction
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationSatisfied := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000} == 0)

-- not knowingly (P01): requires knowing assistance
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := false, assistanceValueCents := 100000} == 0)

-- no unpaid obligation (P01): requires unpaid obligation
#guard (liabilityCents {obligorHasUnpaidObligation := false, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000} == 0)

-- bank without actual knowledge (P06): financial institution needs actual knowledge
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000, isFinancialInstitution := true, institutionHadActualKnowledge := false} == 0)

-- bank with actual knowledge (P01 P06): knowledge plus knowing assistance: triple
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000, isFinancialInstitution := true, institutionHadActualKnowledge := true} == 300000)

-- bank with knowledge, capped (P02 P06): 300000 capped at 200000
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 200000, knowinglyAssisted := true, assistanceValueCents := 100000, isFinancialInstitution := true, institutionHadActualKnowledge := true} == 200000)

-- bank rogue employee (P07): not deemed to have knowingly assisted
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000, isFinancialInstitution := true, institutionHadActualKnowledge := true, assistanceByRogueEmployeeOrAgent := true} == 0)

-- bank knowledge but no knowing assistance (P06): must also knowingly assist
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := false, assistanceValueCents := 100000, isFinancialInstitution := true, institutionHadActualKnowledge := true} == 0)

-- zero assistance value (P01): three times zero
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 0} == 0)

-- one cent assistance (P01): three times one cent
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 1} == 3)

-- satisfied, bank with knowledge (P04 P06): satisfied obligation: section does not apply
#guard (liabilityCents {obligorHasUnpaidObligation := true, obligationSatisfied := true, obligationDueCents := 1000000, knowinglyAssisted := true, assistanceValueCents := 100000, isFinancialInstitution := true, institutionHadActualKnowledge := true} == 0)

end CaliforniaLaw.CIV.S1714_4

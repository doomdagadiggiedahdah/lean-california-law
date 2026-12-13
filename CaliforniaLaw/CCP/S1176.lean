/-!
# Code of Civil Procedure § 1176

Status: **passed**

## The law

Stats. 1985, Ch. 1279, Sec. 3. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** (a) An appeal taken by the defendant shall not automatically stay proceedings upon the judgment.

**P02** Petition for stay of the judgment pending appeal shall first be directed to the judge before whom it was rendered.

**P03** Stay of judgment shall be granted when the court finds that the moving party will suffer extreme hardship in the absence of a stay and that the nonmoving party will not be irreparably injured by its issuance.

**P04** If the stay is denied by the trial court, the defendant may forthwith file a petition for an extraordinary writ with the appropriate appeals court.

**P05** If the trial or appellate
court stays enforcement of the judgment, the court may condition the stay on whatever conditions the court deems just, but in any case it shall order the payment of the reasonable monthly rental value to the court monthly in advance as rent would otherwise become due as a condition of issuing the stay of enforcement.

**P06** As used in this subdivision, “reasonable rental value” means the contract rent unless the rental value has been modified by the trial court in which case that modified rental value shall be used.

**P07** (b) A new cause of action on the same agreement for the rental of real property shall not be barred because of an appeal by any party.
-/

/-!
## Choices made where the text is open

- "Extreme hardship" and "irreparably injured" are court findings; the header takes them as given facts.
- P03 says the court "shall" grant the stay on both findings; whether a stay may still be granted when they are not both found is not decided here.
- If the trial court modified the rent to a figure, that figure is used even if zero.
- The text says "rent" and "reasonable monthly rental value" interchangeably; the amount is assumed to be a single month's figure.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says a stay 'shall be granted' when both findings are made; it doesn't say a stay must be refused otherwise. The code only models the mandatory case and says so.
-/

namespace CaliforniaLaw.CCP.S1176

/-- Facts about a defendant's appeal of an unlawful detainer-type judgment and a request for stay (CCP 1176). -/
structure Case where
  /-- P03: the trial court finds the moving party will suffer extreme hardship without a stay. -/
  movingPartyExtremeHardship : Bool := false
  /-- P03: the court finds the nonmoving party will NOT be irreparably injured by a stay. -/
  nonmovingPartyNotIrreparablyInjured : Bool := false
  /-- P05: the trial or appellate court actually stayed enforcement of the judgment. -/
  stayIssued : Bool := false
  /-- P06: contract rent for one month, in cents. -/
  contractMonthlyRentCents : Nat := 0
  /-- P06: monthly rental value as modified by the trial court, in cents, if the trial court modified it. -/
  modifiedMonthlyRentCents : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the court must grant the stay of judgment pending appeal under P03 (true when both findings are made). False means P03 does not compel a stay; it does not cover discretionary stays or the writ process in P04. -/
/- P03: "Stay of judgment shall be granted when the court finds that the moving party will suffer extreme hardship in the absence of a stay and that the nonmoving party will not be irreparably injured by its issuance." Both findings ("and"). -/
def stayMustBeGranted (c : Case) : Bool :=
  c.movingPartyExtremeHardship && c.nonmovingPartyNotIrreparablyInjured

/-- Monthly "reasonable rental value" in cents that must be paid to the court, monthly in advance, as a condition of a stay (P05, P06): the modified rental value if the trial court modified it, otherwise the contract rent. Zero if no stay was issued. Does NOT cover other conditions the court may impose. -/
/- P05: "...it shall order the payment of the reasonable monthly rental value to the court monthly in advance ... as a condition of issuing the stay of enforcement."
   P06: "'reasonable rental value' means the contract rent unless the rental value has been modified by the trial court in which case that modified rental value shall be used." -/
def monthlyPaymentToCourtCents (c : Case) : Nat :=
  if c.stayIssued then
    match c.modifiedMonthlyRentCents with
    | some m => m
    | none => c.contractMonthlyRentCents
  else 0

#guard stayMustBeGranted { movingPartyExtremeHardship := true, nonmovingPartyNotIrreparablyInjured := true } = true
#guard stayMustBeGranted { movingPartyExtremeHardship := true } = false
#guard stayMustBeGranted { nonmovingPartyNotIrreparablyInjured := true } = false
#guard stayMustBeGranted {} = false
#guard monthlyPaymentToCourtCents { stayIssued := true, contractMonthlyRentCents := 150000 } = 150000
#guard monthlyPaymentToCourtCents { stayIssued := true, contractMonthlyRentCents := 150000, modifiedMonthlyRentCents := some 120000 } = 120000
#guard monthlyPaymentToCourtCents { stayIssued := true, contractMonthlyRentCents := 150000, modifiedMonthlyRentCents := some 0 } = 0
#guard monthlyPaymentToCourtCents { stayIssued := false, contractMonthlyRentCents := 150000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both findings (P03): stay shall be granted when both found
#guard (stayMustBeGranted {movingPartyExtremeHardship := true, nonmovingPartyNotIrreparablyInjured := true} == true)

-- hardship only (P03): needs both findings
#guard (stayMustBeGranted {movingPartyExtremeHardship := true, nonmovingPartyNotIrreparablyInjured := false} == false)

-- no injury only (P03): needs both findings
#guard (stayMustBeGranted {movingPartyExtremeHardship := false, nonmovingPartyNotIrreparablyInjured := true} == false)

-- neither finding (P01 P03): no automatic stay; no findings
#guard (stayMustBeGranted {} == false)

-- stay, contract rent (P05 P06): reasonable rental value is contract rent
#guard (monthlyPaymentToCourtCents {stayIssued := true, contractMonthlyRentCents := 150000} == 150000)

-- stay, modified lower (P05 P06): modified rental value used
#guard (monthlyPaymentToCourtCents {stayIssued := true, contractMonthlyRentCents := 150000, modifiedMonthlyRentCents := some 120000} == 120000)

-- stay, modified higher (P05 P06): modified rental value used
#guard (monthlyPaymentToCourtCents {stayIssued := true, contractMonthlyRentCents := 150000, modifiedMonthlyRentCents := some 200000} == 200000)

-- no stay (P05): payment is a condition of a stay only
#guard (monthlyPaymentToCourtCents {stayIssued := false, contractMonthlyRentCents := 150000} == 0)

-- no stay, modified value (P05): no stay issued
#guard (monthlyPaymentToCourtCents {stayIssued := false, contractMonthlyRentCents := 150000, modifiedMonthlyRentCents := some 120000} == 0)

-- stay with findings, contract rent (P03 P05 P06): contract rent when not modified
#guard (monthlyPaymentToCourtCents {movingPartyExtremeHardship := true, nonmovingPartyNotIrreparablyInjured := true, stayIssued := true, contractMonthlyRentCents := 98765} == 98765)

-- stay without P03 findings (P04 P05 P06): any stay by trial or appellate court requires rent payment
#guard (monthlyPaymentToCourtCents {stayIssued := true, contractMonthlyRentCents := 100000} == 100000)

-- modified equal to contract (P06): modified value used, same amount
#guard (monthlyPaymentToCourtCents {stayIssued := true, contractMonthlyRentCents := 100000, modifiedMonthlyRentCents := some 100000} == 100000)

end CaliforniaLaw.CCP.S1176

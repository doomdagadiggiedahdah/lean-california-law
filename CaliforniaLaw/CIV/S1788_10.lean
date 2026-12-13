/-!
# Civil Code § 1788.10

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 3 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** No debt collector shall collect or attempt to collect a covered debt by means of the following conduct:

**P02** (a) The use, or threat of use, of physical force or violence or any criminal means to cause harm to the person, or the reputation, or the property of any person.

**P03** (b) The threat that the failure to pay a covered debt will result in an accusation that the debtor has committed a crime where the accusation, if made, would be false.

**P04** (c) The communication of, or threat to communicate to any person the fact that a debtor has engaged in conduct, other
than the failure to pay a covered debt, which the debt collector knows or has reason to believe will defame the debtor.

**P05** (d) The threat to the debtor to sell or assign to another person the obligation of the debtor to pay a covered debt, with an accompanying false representation that the result of the sale or assignment would be that the debtor would lose any defense to the covered debt.

**P06** (e) The threat to any person that nonpayment of the covered debt may result in the arrest of the debtor or the seizure, garnishment, attachment, or sale of any property or the garnishment or attachment of wages of the debtor, unless the action is in fact contemplated by the debt collector and permitted by the law.

**P07** (f) The
threat to take any action against the debtor, which is prohibited by this title.
-/

/-!
## Choices made where the text is open

- In (e), "unless the action is in fact contemplated by the debt collector and permitted by the law" is read as: the threat is allowed only if BOTH contemplated AND permitted; if either is missing, the threat is prohibited.
- In (a), "criminal means to cause harm" is taken as already captured by the single usedForceOrThreat fact.
- In (f), "prohibited by this title" depends on other sections not in this file; the single fact threatenedProhibitedAction stands in for it.
- "Covered debt" and "debt collector" are defined elsewhere; taken from the header facts.
-/

/-!
## Points a checker marked as unclear or missing

- P06 - the exemption applies only when the action is both contemplated and permitted by law. The code follows the conjunction in the text.
- P01 - the requirement that the conduct be used 'to collect or attempt to collect' the debt has no field of its own. It is assumed from how the Case is framed.
- P02 - force, violence and criminal means aimed at the person, reputation or property of any person are combined into one Bool, usedForceOrThreat. Who the target is never gets decided.
- P05 - the model doesn't record whether the sale/assignment threat was made 'to the debtor'. The threatenedSaleOrAssignment flag doesn't restrict who received it.
-/

namespace CaliforniaLaw.CIV.S1788_10

/-- Facts about one debt collector's attempt to collect one debt (CIV 1788.10). -/
structure Case where
  /-- The actor is a debt collector (P01). -/
  isDebtCollector : Bool := false
  /-- The debt is a covered debt (P01). -/
  isCoveredDebt : Bool := false
  /-- The collector used or threatened physical force, violence or criminal means to harm a person, reputation or property (P02). -/
  usedForceOrThreat : Bool := false
  /-- The collector threatened that non-payment would lead to an accusation that the debtor committed a crime (P03). -/
  threatenedCrimeAccusation : Bool := false
  /-- That accusation, if made, would be false (P03). -/
  accusationWouldBeFalse : Bool := false
  /-- The collector communicated or threatened to communicate to any person that the debtor engaged in conduct other than failing to pay a covered debt (P04). -/
  communicatedOtherConduct : Bool := false
  /-- The collector knows or has reason to believe that communication will defame the debtor (P04). -/
  knowsWillDefame : Bool := false
  /-- The collector threatened to sell or assign the debt to another person (P05). -/
  threatenedSaleOrAssignment : Bool := false
  /-- That threat was accompanied by a false representation that the debtor would lose any defense (P05). -/
  falseLossOfDefenseClaim : Bool := false
  /-- The collector threatened any person that non-payment may result in arrest of the debtor, or seizure, garnishment, attachment or sale of property, or garnishment or attachment of wages (P06). -/
  threatenedArrestOrSeizure : Bool := false
  /-- The threatened action is in fact contemplated by the collector (P06). -/
  actionContemplated : Bool := false
  /-- The threatened action is permitted by law (P06). -/
  actionPermittedByLaw : Bool := false
  /-- The collector threatened to take an action against the debtor that is prohibited by this title (P07). -/
  threatenedProhibitedAction : Bool := false
  deriving DecidableEq, Repr

/-- Whether the collector's conduct, used to collect or attempt to collect the covered debt, is prohibited under (a)-(f). Does not cover remedies or penalties. -/
/- "No debt collector shall collect or attempt to collect a covered debt by means of the following conduct:
   (a) The use, or threat of use, of physical force or violence or any criminal means ...
   (b) The threat that the failure to pay a covered debt will result in an accusation that the debtor has committed a crime where the accusation, if made, would be false.
   (c) The communication of, or threat to communicate to any person the fact that a debtor has engaged in conduct, other than the failure to pay a covered debt, which the debt collector knows or has reason to believe will defame the debtor.
   (d) The threat to the debtor to sell or assign ... with an accompanying false representation that the result ... would be that the debtor would lose any defense ...
   (e) The threat to any person that nonpayment ... may result in the arrest of the debtor or the seizure, garnishment, attachment, or sale of any property ... unless the action is in fact contemplated by the debt collector and permitted by the law.
   (f) The threat to take any action against the debtor, which is prohibited by this title."
   Reading of (e): exempt only if contemplated AND permitted (see the open points above). -/
def conductProhibited (c : Case) : Bool :=
  c.isDebtCollector && c.isCoveredDebt &&
    (c.usedForceOrThreat
      || (c.threatenedCrimeAccusation && c.accusationWouldBeFalse)
      || (c.communicatedOtherConduct && c.knowsWillDefame)
      || (c.threatenedSaleOrAssignment && c.falseLossOfDefenseClaim)
      || (c.threatenedArrestOrSeizure && !(c.actionContemplated && c.actionPermittedByLaw))
      || c.threatenedProhibitedAction)

-- Tests
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, usedForceOrThreat := true } == true
#guard conductProhibited { isDebtCollector := false, isCoveredDebt := true, usedForceOrThreat := true } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := false, usedForceOrThreat := true } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedCrimeAccusation := true, accusationWouldBeFalse := true } == true
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedCrimeAccusation := true, accusationWouldBeFalse := false } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, communicatedOtherConduct := true, knowsWillDefame := true } == true
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, communicatedOtherConduct := true } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedSaleOrAssignment := true, falseLossOfDefenseClaim := true } == true
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedSaleOrAssignment := true } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := true, actionPermittedByLaw := true } == false
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := true, actionPermittedByLaw := false } == true
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := false, actionPermittedByLaw := true } == true
#guard conductProhibited { isDebtCollector := true, isCoveredDebt := true, threatenedProhibitedAction := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing done (P01): no listed conduct
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true} == false)

-- force or threat (P01 P02): (a)
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, usedForceOrThreat := true} == true)

-- force but not a debt collector (P01 P02): applies only to debt collectors
#guard (conductProhibited {isDebtCollector := false, isCoveredDebt := true, usedForceOrThreat := true} == false)

-- force but not a covered debt (P01 P02): applies only to collecting a covered debt
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := false, usedForceOrThreat := true} == false)

-- threat of false crime accusation (P01 P03): (b)
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedCrimeAccusation := true, accusationWouldBeFalse := true} == true)

-- threat of true crime accusation (P01 P03): (b) requires the accusation would be false
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedCrimeAccusation := true, accusationWouldBeFalse := false} == false)

-- defamatory communication with knowledge (P01 P04): (c)
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, communicatedOtherConduct := true, knowsWillDefame := true} == true)

-- communication without knowledge of defamation (P01 P04): (c) requires knows or reason to believe it will defame
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, communicatedOtherConduct := true, knowsWillDefame := false} == false)

-- threat to sell with false loss-of-defense claim (P01 P05): (d)
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedSaleOrAssignment := true, falseLossOfDefenseClaim := true} == true)

-- threat to sell without false claim (P01 P05): (d) requires the accompanying false representation
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedSaleOrAssignment := true, falseLossOfDefenseClaim := false} == false)

-- threat of seizure not contemplated (P01 P06): (e) exception needs both contemplated and permitted
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := false, actionPermittedByLaw := true} == true)

-- threat of seizure contemplated but not permitted (P01 P06): (e) exception needs both
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := true, actionPermittedByLaw := false} == true)

-- threat of seizure contemplated and permitted (P01 P06): (e) unless clause satisfied
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := true, actionPermittedByLaw := true} == false)

-- threat of seizure neither contemplated nor permitted (P01 P06): (e)
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true} == true)

-- threat of prohibited action (P01 P07): (f)
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedProhibitedAction := true} == true)

-- permitted seizure threat plus force (P01 P02 P06): (a) still applies
#guard (conductProhibited {isDebtCollector := true, isCoveredDebt := true, threatenedArrestOrSeizure := true, actionContemplated := true, actionPermittedByLaw := true, usedForceOrThreat := true} == true)

end CaliforniaLaw.CIV.S1788_10

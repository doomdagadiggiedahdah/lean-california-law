/-!
# Business and Professions Code § 17500.3

Status: **passed**

## The law

Stats. 1975, Ch. 343. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) It is unlawful for any person to solicit a sale or order for sale of goods or services at the residence of a prospective buyer, in person or by means of telephone, without clearly, affirmatively and expressly revealing at the time the person initially contacts the prospective buyer, and before making any other statement, except a greeting, or asking the prospective buyer any other questions, that the purpose of the contact is to effect a sale, by doing all of the following:

**P02** (1) Stating the identity of the person making the solicitation.

**P03** (2) Stating the trade name of the person represented by the person making the solicitation.

**P04** (3) Stating the kind of goods or services being offered for sale.

**P05** (4) And, in the case of an “in person” contact, the person making the solicitation shall, in addition to meeting the requirements of paragraphs (1), (2) and (3), show or display identification which states the information required by paragraphs (1) and (2) as well as the address of the place of business of one of such persons so identified.

**P06** (b) It is unlawful for any person, in soliciting a sale or order for the sale of goods or services at the residence of a prospective buyer, in person or by telephone, to use any plan, scheme, or ruse which misrepresents his true status or mission for the purpose of
making such sale or order for the sale of goods or services.

**P07** (c) In addition to any other penalties or remedies applicable to violations of this section, the intentional violation of this section shall entitle persons bound to a contract, when there was a sales approach or presentation or both in which such intentional violation of this section took place, to damages of two times the amount of the sale price or up to two hundred fifty dollars ($250), whichever is greater, but in no case shall such damages be less than fifty dollars ($50); provided, however, that as a condition precedent to instituting such action hereunder against the person represented by the person making the solicitation, the aggrieved party shall, in writing, demand that the person represented by the solicitor terminate such contract and return any and all payments made thereunder, and that the person represented by the solicitor shall have refused within a reasonable time,
such termination and return.

**P08** If the person represented by the person making the solicitation elects to terminate, he shall return to the aggrieved party payments received for any and all goods, and for services not rendered, and upon return of such payments, the aggrieved party shall return any and all goods received under the contract.

**P09** For the purposes of this section, a reasonable time shall mean 20 business days from the date of demand.

**P10** This subdivision shall not apply to a cause of action commenced under any other provision of law, including, but not limited to, a cause of action commenced pursuant to Section 382 of the Code of Civil Procedure or Section 1781 of the Civil Code.

**P11** Any rights under this subdivision shall be waived if subsequent to the signing of the contract the party bound by the contract states that identification, as required by this section, was given.

**P12** (d) Persons represented by
the person making the solicitation shall keep and maintain copies of all demands for termination for violation of this section for a period of one year from date of receipt.

**P13** Failure to maintain such records shall create a presumption affecting the burden of proof that demand for termination had been properly made.

**P14** (e) Where any provision of law provides a penalty for the violation of any offense specified in this section, it shall be a defense to the imposition of such penalty as to any defendant who did not commit the act or acts constituting the offense that such defendant did not know, and with the exercise of reasonable care could not have known, that the act was committed, which constitutes the violation of this section.

**P15** (f) As used in this section “person” includes any individual, firm, partnership, corporation, association or other organization, but does not include any
nonprofit charitable organization, or any person selling any intangibles, or any items defined in Section 1590(a)(1), of Title 18 of the California Administrative Code as it read on July 15, 1972.

**P16** (g) This section shall not prohibit nor authorize the enactment by the governing body of any city, county, or city and county, of ordinances relating to home solicitations which are more restrictive of such solicitation than the provisions of this section.
-/

/-!
## Choices made where the text is open

- "two times the amount of the sale price or up to $250, whichever is greater": I read this as the greater of 2x price and $250 (so the $50 minimum never binds). Is "up to $250" meant as a cap on some alternative?
- "Refused within a reasonable time" with a reasonable time of 20 business days: I treat the demand condition as met once 20 or more business days have passed without termination and refund. Should it instead be more than 20?
- No refusal fact exists in the case, so a refusal is inferred from lack of termination after the time ran.
- If the defendant is not the represented person (for example the solicitor), I require no demand or waiting period.
- Subdivision (b) (ruse) is applied only to non-exempt persons at a residence, same as (a).
- The (a) disclosure is treated as failed if any one item is missing; identification is required only for in-person contact.
- P11 waiver: any later statement by the bound party ends the right to damages, whether or not it was true.
- Header: there is no fact for the P14 knowledge defense, the P12-P13 record keeping, or whether the contract was in fact signed at the residence; I assume none is needed.
- Damages when twice the sale price is under $250: "or up to $250, whichever is greater" can mean exactly $250 or any amount up to $250 (with a $50 floor).
- Demand with exactly 20 business days elapsed, or fewer than 20 without termination: unclear whether the represented person has "refused within a reasonable time".
-/

/-!
## Points a checker marked as unclear or missing

- P07 'two times the sale price or up to $250, whichever is greater' could make the $250 alternative a discretionary cap ('up to'). The code always awards at least $250. This is a fair plain reading; the $50 floor then never binds.
- Silence through 20 business days is treated as refusal, and the action may be brought on day 20 itself. Both are fair readings of P07/P09.
- An express refusal by the represented person before 20 business days have run cannot be expressed. The code requires 20 business days to have passed, but P07 is met by a refusal 'within a reasonable time', which can be an early express refusal.
- P06 needs the ruse to be used 'for the purpose of making such sale'; usedRuse carries no purpose element. P14 knowledge defense and P12/P13 record-keeping are not modelled.
-/

namespace CaliforniaLaw.BPC.S17500_3

/-- How the solicitor made contact. -/
inductive Mode where
  /-- In person (P01, P05). -/
  | inPerson
  /-- By telephone (P01). -/
  | telephone
  deriving DecidableEq, Repr

/-- A residential solicitation and any resulting claim (BPC-17500.3). -/
structure Case where
  /-- The solicitation is for a sale or order for goods or services at the residence of a prospective buyer (P01). -/
  atBuyerResidence : Bool := true
  /-- How contact was made (P01). -/
  mode : Mode := Mode.inPerson
  /-- The solicitor is exempt: a nonprofit charitable organization, a seller of intangibles, or a seller of items in 18 CAC 1590(a)(1) as of 1972-07-15 (P15). One yes/no. -/
  solicitorExempt : Bool := false
  /-- At initial contact, before any other statement (except a greeting) or question, the solicitor revealed that the purpose is to effect a sale (P01). -/
  revealedSalePurposeFirst : Bool := false
  /-- Stated the solicitor's identity (P02). -/
  statedIdentity : Bool := false
  /-- Stated the trade name of the person represented (P03). -/
  statedTradeName : Bool := false
  /-- Stated the kind of goods or services offered (P04). -/
  statedKindOfGoods : Bool := false
  /-- In-person only: showed identification stating identity, trade name, and business address of one of them (P05). -/
  showedIdentification : Bool := false
  /-- Solicitor used a plan, scheme or ruse misrepresenting true status or mission (P06). -/
  usedRuse : Bool := false
  /-- The violation was intentional (P07). -/
  intentional : Bool := false
  /-- The claimant is bound to a contract made where the sales approach or presentation included the violation (P07). -/
  boundToContract : Bool := false
  /-- Sale price in cents (P07). -/
  salePriceCents : Nat := 0
  /-- The defendant is the person represented by the solicitor (P07). -/
  defendantIsRepresentedPerson : Bool := true
  /-- Aggrieved party demanded in writing that the represented person terminate and return payments (P07). -/
  writtenDemandMade : Bool := false
  /-- Business days since the demand (P09). -/
  businessDaysSinceDemand : Nat := 0
  /-- Represented person terminated and returned payments (P08) within the reasonable time. -/
  terminatedAndRefunded : Bool := false
  /-- After signing, the bound party stated that the required identification was given (P11). -/
  laterStatedIdentificationGiven : Bool := false
  /-- The claim is a cause of action commenced under another provision of law, e.g. CCP 382 or Civil Code 1781 (P10). -/
  actionUnderOtherLaw : Bool := false
  deriving DecidableEq, Repr

-- (a)(1)-(4): "revealing at the time the person initially contacts the prospective
-- buyer, and before making any other statement, except a greeting, or asking ... any
-- other questions, that the purpose of the contact is to effect a sale, by doing all of
-- the following: (1) Stating the identity ... (2) Stating the trade name ... (3) Stating
-- the kind of goods or services ... (4) And, in the case of an "in person" contact, ...
-- show or display identification ..."
-- All of the items are required ("all"); the identification item only for in-person contact.
def disclosureComplete (c : Case) : Bool :=
  c.revealedSalePurposeFirst && c.statedIdentity && c.statedTradeName && c.statedKindOfGoods
    && (match c.mode with
        | Mode.inPerson => c.showedIdentification
        | Mode.telephone => true)

/-- 1 if the solicitation violates subdivision (a) or (b), else 0. Does not cover penalties or the (e) knowledge defense. -/
-- (a) "It is unlawful for any person to solicit a sale ... at the residence of a
-- prospective buyer, in person or by means of telephone, without clearly ... revealing ..."
-- (b) "It is unlawful ... to use any plan, scheme, or ruse which misrepresents his true
-- status or mission ..."
-- (f) "person" excludes nonprofit charities, sellers of intangibles, listed items.
def isViolation (c : Case) : Nat :=
  if c.atBuyerResidence && !c.solicitorExempt && (!disclosureComplete c || c.usedRuse)
  then 1 else 0

-- (c) "damages of two times the amount of the sale price or up to two hundred fifty
-- dollars ($250), whichever is greater, but in no case shall such damages be less than
-- fifty dollars ($50)". Plainest reading: greater of 2 x price and $250; $50 floor.
-- (c) demand condition applies only "against the person represented by the person making
-- the solicitation": the demand, and refusal within a reasonable time (20 business days,
-- P09). Plainest reading: refusal = not terminated once 20 business days have passed.
def demandConditionMet (c : Case) : Bool :=
  !c.defendantIsRepresentedPerson
    || (c.writtenDemandMade && 20 ≤ c.businessDaysSinceDemand && !c.terminatedAndRefunded)

/-- Damages in cents the aggrieved party may recover under subdivision (c) (greater of 2x price or $250, never under $50); 0 if not entitled. Does not cover other remedies. -/
-- "the intentional violation of this section shall entitle persons bound to a contract ..."
-- (P10) "This subdivision shall not apply to a cause of action commenced under any other
-- provision of law"; (P11) "Any rights under this subdivision shall be waived if
-- subsequent to the signing of the contract the party bound by the contract states that
-- identification, as required by this section, was given."
def damagesCents (c : Case) : Nat :=
  if isViolation c == 1 && c.intentional && c.boundToContract
      && !c.actionUnderOtherLaw && !c.laterStatedIdentificationGiven
      && demandConditionMet c
  then max (max (2 * c.salePriceCents) 25000) 5000
  else 0

def baseClaim : Case :=
  { intentional := true, boundToContract := true, salePriceCents := 10000,
    writtenDemandMade := true, businessDaysSinceDemand := 20 }

def fullDisclosure : Case :=
  { revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true,
    statedKindOfGoods := true, showedIdentification := true }

#guard isViolation {} == 1
#guard isViolation fullDisclosure == 0
#guard isViolation { fullDisclosure with showedIdentification := false } == 1
#guard isViolation { fullDisclosure with mode := Mode.telephone, showedIdentification := false } == 0
#guard isViolation { fullDisclosure with statedTradeName := false } == 1
#guard isViolation { fullDisclosure with usedRuse := true } == 1
#guard isViolation { solicitorExempt := true } == 0
#guard isViolation { atBuyerResidence := false } == 0
#guard damagesCents baseClaim == 25000
#guard damagesCents { baseClaim with salePriceCents := 12500 } == 25000
#guard damagesCents { baseClaim with salePriceCents := 12501 } == 25002
#guard damagesCents { baseClaim with salePriceCents := 20000 } == 40000
#guard damagesCents { baseClaim with businessDaysSinceDemand := 19 } == 0
#guard damagesCents { baseClaim with terminatedAndRefunded := true } == 0
#guard damagesCents { baseClaim with defendantIsRepresentedPerson := false, writtenDemandMade := false } == 25000
#guard damagesCents { baseClaim with intentional := false } == 0
#guard damagesCents { baseClaim with laterStatedIdentificationGiven := true } == 0
#guard damagesCents { baseClaim with actionUnderOtherLaw := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- in person fully compliant (P01 P02 P03 P04 P05): all disclosures and ID shown
#guard (isViolation {mode := Mode.inPerson, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true, statedKindOfGoods := true, showedIdentification := true} == 0)

-- in person no ID (P05): in-person contact must show identification
#guard (isViolation {mode := Mode.inPerson, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true, statedKindOfGoods := true, showedIdentification := false} == 1)

-- telephone compliant without ID (P01 P02 P03 P04 P05): ID only required in person
#guard (isViolation {mode := Mode.telephone, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true, statedKindOfGoods := true} == 0)

-- telephone missing trade name (P03): trade name required
#guard (isViolation {mode := Mode.telephone, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := false, statedKindOfGoods := true} == 1)

-- telephone missing kind of goods (P04): kind of goods required
#guard (isViolation {mode := Mode.telephone, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true, statedKindOfGoods := false} == 1)

-- in person missing identity (P02): identity required
#guard (isViolation {mode := Mode.inPerson, revealedSalePurposeFirst := true, statedIdentity := false, statedTradeName := true, statedKindOfGoods := true, showedIdentification := true} == 1)

-- sale purpose not revealed first (P01): must reveal sale purpose before other statements
#guard (isViolation {mode := Mode.telephone, revealedSalePurposeFirst := false, statedIdentity := true, statedTradeName := true, statedKindOfGoods := true} == 1)

-- compliant but ruse (P06): subdivision (b) ruse
#guard (isViolation {mode := Mode.telephone, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true, statedKindOfGoods := true, usedRuse := true} == 1)

-- exempt solicitor (P15): excluded from person
#guard (isViolation {solicitorExempt := true, usedRuse := true} == 0)

-- not at residence (P01 P06): section covers solicitation at residence only
#guard (isViolation {atBuyerResidence := false, usedRuse := true} == 0)

-- damages 2x price (P07 P09): 2 x $200 = $400 > $250; demand refused past 20 business days
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25} == 40000)

-- damages at $250 crossover (P07): 2 x $125 = $250
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 12500, writtenDemandMade := true, businessDaysSinceDemand := 25} == 25000)

-- damages just over crossover (P07): 2 x 12501 = 25002 > 25000
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 12501, writtenDemandMade := true, businessDaysSinceDemand := 25} == 25002)

-- damages large (P07): 2 x $1000
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 100000, writtenDemandMade := true, businessDaysSinceDemand := 25} == 200000)

-- not intentional (P07): only intentional violations
#guard (damagesCents {mode := Mode.telephone, intentional := false, boundToContract := true, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25} == 0)

-- not bound to contract (P07): only persons bound to a contract
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := false, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25} == 0)

-- no written demand (P07): condition precedent against represented person
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 20000, writtenDemandMade := false, businessDaysSinceDemand := 25} == 0)

-- terminated and refunded (P07 P08): no refusal, so condition precedent not met
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25, terminatedAndRefunded := true} == 0)

-- waived by later statement (P11): rights waived
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25, laterStatedIdentificationGiven := true} == 0)

-- action under other law (P10): subdivision does not apply
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25, actionUnderOtherLaw := true} == 0)

-- defendant is solicitor, no demand needed (P07): demand is a condition only against the represented person
#guard (damagesCents {mode := Mode.telephone, intentional := true, boundToContract := true, salePriceCents := 20000, defendantIsRepresentedPerson := false} == 40000)

-- no violation, no damages (P07): no violation took place
#guard (damagesCents {mode := Mode.telephone, revealedSalePurposeFirst := true, statedIdentity := true, statedTradeName := true, statedKindOfGoods := true, intentional := true, boundToContract := true, salePriceCents := 20000, writtenDemandMade := true, businessDaysSinceDemand := 25} == 0)

end CaliforniaLaw.BPC.S17500_3

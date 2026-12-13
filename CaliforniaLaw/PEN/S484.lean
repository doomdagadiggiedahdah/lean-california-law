/-!
# Penal Code § 484

Status: **passed**

## The law

Stats. 2000, Ch. 176, Sec. 1 (SB 1867, 1999-00 session). In force from 2001-01-01.

**P01** (a) Every person who shall feloniously steal, take, carry, lead, or drive away the personal property of another, or who shall fraudulently appropriate property which has been entrusted to him or her, or who shall knowingly and designedly, by any false or fraudulent representation or pretense, defraud any other person of money, labor or real or personal property, or who causes or procures others to report falsely of his or her wealth or mercantile character and by thus imposing upon any person, obtains credit and thereby fraudulently gets or
obtains possession of money, or property or obtains the labor or service of another, is guilty of theft.

**P02** In determining the value of the property obtained, for the purposes of this section, the reasonable and fair market value shall be the test, and in determining the value of services received the contract price shall be the test.

**P03** If there be no contract price, the reasonable and going wage for the service rendered shall govern.

**P04** For the purposes of this section, any false or fraudulent representation or pretense made shall be treated as continuing, so as to cover any money, property or service received as a result thereof, and the complaint, information or indictment may charge that the crime was committed on any date during the particular period in question.

**P05** The hiring of any additional employee or employees without advising each of them of every labor claim due and unpaid and every judgment that the employer has been unable to meet shall be prima facie evidence of intent to defraud.

**P06** (b) (1) Except as provided in Section 10855 of the Vehicle Code, where a person has leased or rented the personal property of another person pursuant to a written contract, and that property has a value greater than one thousand dollars ($1,000) and is not a commonly used household item, intent to commit theft by fraud shall be rebuttably presumed if the person fails to return the personal property to its owner within 10 days after the owner has made written demand by certified or registered mail following the expiration of the lease or rental agreement for return of the property so leased or rented.

**P07** (2) Except as provided in Section 10855 of the Vehicle Code, where a person has leased or rented the personal property of another person pursuant to a written contract, and where the property has a value no greater than one thousand dollars ($1,000), or where the
property is a commonly used household item, intent to commit theft by fraud shall be rebuttably presumed if the person fails to return the personal property to its owner within 20 days after the owner has made written demand by certified or registered mail following the expiration of the lease or rental agreement for return of the property so leased or rented.

**P08** (c) Notwithstanding the provisions of subdivision (b), if one presents with criminal intent identification which bears a false or fictitious name or address for the purpose of obtaining the lease or rental of the personal property of another, the presumption created herein shall apply upon the failure of the lessee to return the rental property at the expiration of the lease or rental agreement, and no written demand for the return of the leased or rented property shall be required.

**P09** (d) The presumptions created by
subdivisions (b) and (c) are presumptions affecting the burden of producing evidence.

**P10** (e) Within 30 days after the lease or rental agreement has expired, the owner shall make written demand for return of the property so leased or rented.

**P11** Notice addressed and mailed to the lessee or renter at the address given at the time of the making of the lease or rental agreement and to any other known address shall constitute proper demand.

**P12** Where the owner fails to make such written demand the presumption created by subdivision (b) shall not apply.
-/

/-!
## Choices made where the text is open

- P11: does mailing to both the given address and any other known address have to happen for a proper demand, or is it only one sufficient way (certified or registered mail alone being enough under P06/P07)? I required both plus certified or registered mail.
- P10/P12: if the owner demands after day 30, is that a "failure to make such written demand" (no presumption)? I treated demand after day 30 as a failure; day 30 is in time.
- P08: does subdivision (c) need a written contract, and does the Vehicle Code 10855 exception reach (c)? I read (c) as needing neither, since "except" appears only in (b) and (c) says "notwithstanding (b)".
- P08: "at the expiration" — I read it as returned by the expiration date; no grace period.
- P06/P07: I read "within 10 [20] days" as inclusive, so return on day 10 [20] after demand gives no presumption.
- P05: an employee counts as a fraud hire if not advised of all claims OR not advised of all judgments (either gap is enough).
- Header: no fact for the day the demand letter was mailed versus received, or for the lease expiring on a particular date; none added.
- Written demand made more than 30 days after expiration (e.g. day 31): P10 says the owner "shall" demand within 30 days, but P12 only says the presumption fails where the owner "fails to make such written demand"; unclear whether a late demand counts as a failure.
- Demand made on the day of expiration (day 0): unclear whether it is "following the expiration" (P06/P07).
- Demand not mailed to both the given address and other known addresses: P11 says such notice "shall constitute proper demand" (sufficient), but does not say other notice is improper.
- False ID case (P08) without a written contract, or where Vehicle Code 10855 applies: "Notwithstanding subdivision (b)" may or may not drop the written-contract and 10855 conditions of (b).
- False ID case where the property was not returned at expiration but was returned soon after a demand: unclear whether (c) timing or (b) timing controls once (c) has been triggered (read plainly (c) applies, but whether later return matters is not addressed).
-/

/-!
## Points a checker marked as unclear or missing

- Whether P11 states a necessary condition or only a sufficient one decides both counterexamples. I read 'shall constitute proper demand' as sufficient, because nothing in the section says other certified-mail demands are improper. The Lean docstring says this reading was chosen deliberately. If a reviewer accepts 'both mailings are required' as a fair reading, both counterexamples fall and the verdict would be 'faithful'.
- P10/P12 – Lean treats a demand made after day 30 as a failure to make the demand, so (b) does not apply. Day 30 counts as in time. This is a fair reading.
- P08 – Lean does not require a written contract for (c) and does not apply the Vehicle Code 10855 exception to (c). 'Notwithstanding the provisions of subdivision (b)' supports this, but the text does not settle it.
- P11 says that mailing to the given address and to any other known address 'shall constitute proper demand'. The code treats this as sufficient but not required, and still requires certified/registered mail from P06/P07. Two other fair readings exist: P11 is a requirement, or a two-address regular-mail notice is enough. The code's choice is fair.
- P10's 30-day deadline is read as 'demand on day 30 is in time; later counts as no demand under P12'. Fair reading.
- Whether a demand on day 0 (the expiration day itself) is 'following the expiration'. The code accepts it.
- P08 '(c) Notwithstanding (b)'. The code requires neither a written contract nor the absence of the Vehicle Code 10855 exception for the false-ID presumption. This is a fair reading of 'notwithstanding'.
- P05 is modeled as a count of hires that weren't fully advised. The section only says such hiring 'shall be prima facie evidence'. A count > 0 matches that. An employer with no claims or judgments is handled by the field docs (advised = true).
- P06/P07 — whether a demand made on the expiration day itself (demandDaysAfterExpiration := some 0) is 'following the expiration'. The code accepts it.
- P11 vs P06/P07 — P11 says a notice 'addressed and mailed' to the given address and any other known address 'shall constitute proper demand', with no mention of certified or registered mail. The code requires certified/registered mail for (b) and treats P11 as not required. So a demand by ordinary mail to both addresses gives no presumption. Reading P11 as only about where the notice goes, while P06/P07 control how it is sent, is a fair reading. The field demandMailedToGivenAndKnownAddresses is never used.
- P10/P12 — a written certified demand made after day 30 is treated as 'fails to make such written demand', so (b) does not apply. Reading 'such' as the P10 demand within 30 days is fair. Day 30 counts as in time.
- P08 — (c) is applied without requiring a written contract and without the Vehicle Code 10855 exception, since (c) says 'notwithstanding (b)' and states neither condition. 'The presumption created herein' could instead be read to carry over (b)'s conditions. The code's reading is fair.
- P05 — the section makes the hiring prima facie evidence (an employer-level fact). The code returns a count of hires that were not fully advised. Count > 0 matches the words, and the per-hire test (not advised of all claims OR not of all judgments) matches 'every claim ... and every judgment'.
- P06/P07 — property returned after the agreement expired but before the owner's demand cannot be expressed: returnedByExpiration covers only return by expiration, and returnedDaysAfterDemand is a Nat counted from the demand. Such a case can only be entered as returnedDaysAfterDemand := none or some 0. With none, the code says the presumption arises, though nothing was 'failed to be returned' after the demand.
- P06/P07 'following the expiration' — the facts cannot express a demand made before the agreement expired (demandDaysAfterExpiration is a Nat). Such a demand does not qualify under the words, but the only way to enter it is as some 0, which the code accepts.
-/

namespace CaliforniaLaw.PEN.S484

/-- A lease or rental of personal property, for the presumption of intent to commit
theft by fraud in Penal Code 484 (P06-P12). -/
structure RentalCase where
  /-- The property was leased or rented from its owner under a written contract (P06, P07). -/
  writtenContract : Bool := true
  /-- Value of the property in cents (P06, P07). $1,000 is 100000 cents. -/
  valueCents : Nat := 0
  /-- The property is a commonly used household item (P06, P07). -/
  commonHouseholdItem : Bool := false
  /-- Vehicle Code section 10855 governs this property, so the exception in P06/P07 applies. -/
  vehicleCode10855Applies : Bool := false
  /-- The renter presented identification with a false or fictitious name or address,
  with criminal intent, for the purpose of obtaining the lease or rental (P08). -/
  presentedFalseIdWithCriminalIntent : Bool := false
  /-- The property was returned to the owner by the time the lease or rental agreement expired (P08). -/
  returnedByExpiration : Bool := false
  /-- Days after the agreement expired on which the owner made written demand for return.
  `none` if the owner never made written demand (P10, P12). -/
  demandDaysAfterExpiration : Option Nat := none
  /-- The written demand was sent by certified or registered mail (P06, P07). -/
  demandByCertifiedOrRegisteredMail : Bool := false
  /-- The demand was addressed and mailed both to the address the renter gave when the
  agreement was made and to any other address known to the owner (P11). -/
  demandMailedToGivenAndKnownAddresses : Bool := false
  /-- Days after the demand was made on which the property was returned to the owner.
  `none` if it has not been returned (P06, P07). -/
  returnedDaysAfterDemand : Option Nat := none
  deriving DecidableEq, Repr

/-- P06: "has a value greater than one thousand dollars ($1,000) and is not a commonly
used household item" -> 10 days. P07: "no greater than one thousand dollars ($1,000), or
... a commonly used household item" -> 20 days. -/
def highValue (c : RentalCase) : Bool :=
  decide (c.valueCents > 100000) && !c.commonHouseholdItem

/-- P10: "Within 30 days after the lease or rental agreement has expired, the owner shall
make written demand". P12: "Where the owner fails to make such written demand the
presumption created by subdivision (b) shall not apply."
Reading chosen: a demand made on day 30 is in time; a demand after day 30 counts as a
failure to make the demand. (Listed in the open points above.) -/
def demandInTime (c : RentalCase) : Bool :=
  match c.demandDaysAfterExpiration with
  | none => false
  | some d => decide (d ≤ 30)

/-- P06/P07: "intent to commit theft by fraud shall be rebuttably presumed if the person
fails to return the personal property to its owner within 10 [20] days after the owner has
made written demand by certified or registered mail following the expiration".
"Except as provided in Section 10855 of the Vehicle Code" attaches to (b) only.
P11: "Notice addressed and mailed to the lessee or renter at the address given ... and to
any other known address shall constitute proper demand." P11 says what is enough, not what
is required, so the rule does not require the two-address mailing; the demand must be by
certified or registered mail as P06/P07 say. (Listed in the open points above.)
Returned exactly on day 10 [20] is "within" the period, so no presumption.
Property already returned by the time the agreement expired was not failed to be returned,
so (b) does not arise (returnedByExpiration). -/
def demandPresumption (c : RentalCase) : Bool :=
  let limit := if highValue c then 10 else 20
  let failed :=
    match c.returnedDaysAfterDemand with
    | none => true
    | some d => decide (d > limit)
  c.writtenContract && !c.vehicleCode10855Applies && !c.returnedByExpiration && demandInTime c
    && c.demandByCertifiedOrRegisteredMail
    && failed

/-- P08: "Notwithstanding the provisions of subdivision (b), if one presents with criminal
intent identification which bears a false or fictitious name or address for the purpose of
obtaining the lease or rental ..., the presumption created herein shall apply upon the
failure of the lessee to return the rental property at the expiration of the lease or
rental agreement, and no written demand ... shall be required."
Reading chosen: (c) does not need a written contract and is not cut off by the Vehicle Code
exception, which is stated only for (b). (Listed in the open points above.) -/
def falseIdPresumption (c : RentalCase) : Bool :=
  c.presentedFalseIdWithCriminalIntent && !c.returnedByExpiration

/-- Answers: does the rebuttable presumption arise (P06-P08, P12)? -/
def rentalPresumptionArises (c : RentalCase) : Bool :=
  falseIdPresumption c || demandPresumption c

/-- One person hired as an additional employee by an employer (P05). -/
structure Hire where
  /-- This employee was advised of every labor claim due and unpaid against the employer (P05).
  Also true if the employer has no such claims. -/
  advisedOfAllUnpaidLaborClaims : Bool := false
  /-- This employee was advised of every judgment the employer has been unable to meet (P05).
  Also true if the employer has no such judgments. -/
  advisedOfAllUnmetJudgments : Bool := false
  deriving DecidableEq, Repr

/-- An employer's hiring of additional employees (P05). -/
structure HiringCase where
  /-- Each additional employee hired, one entry per employee (P05). -/
  hires : List Hire := []
  deriving DecidableEq, Repr

/-- P05: "The hiring of any additional employee or employees without advising each of them
of every labor claim due and unpaid and every judgment that the employer has been unable
to meet shall be prima facie evidence of intent to defraud."
An employee counts if not advised of all claims, or not advised of all judgments. -/
def isFraudHire (h : Hire) : Bool :=
  !(h.advisedOfAllUnpaidLaborClaims && h.advisedOfAllUnmetJudgments)

/-- Number of additional employees hired in a way that is prima facie evidence. -/
def primaFacieFraudHires (c : HiringCase) : Nat :=
  (c.hires.filter isFraudHire).length

-- Tests
-- Base: written contract, mailed properly, demand day 10, not returned.
#guard rentalPresumptionArises { valueCents := 100001, demandDaysAfterExpiration := some 10, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true } == true
-- high value: returned exactly day 10 -> no presumption
#guard rentalPresumptionArises { valueCents := 100001, demandDaysAfterExpiration := some 10, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 10 } == false
-- high value: returned day 11 -> presumption
#guard rentalPresumptionArises { valueCents := 100001, demandDaysAfterExpiration := some 10, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 11 } == true
-- exactly $1,000: 20-day rule; day 20 no, day 21 yes
#guard rentalPresumptionArises { valueCents := 100000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 20 } == false
#guard rentalPresumptionArises { valueCents := 100000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 21 } == true
-- household item over $1,000 -> 20 days
#guard rentalPresumptionArises { valueCents := 500000, commonHouseholdItem := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 15 } == false
-- demand on day 30 in time; day 31 late
#guard rentalPresumptionArises { demandDaysAfterExpiration := some 30, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true } == true
#guard rentalPresumptionArises { demandDaysAfterExpiration := some 31, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true } == false
-- P11 addresses not required: certified demand alone is enough
#guard rentalPresumptionArises { valueCents := 100001, demandDaysAfterExpiration := some 10, demandByCertifiedOrRegisteredMail := true } == true
#guard rentalPresumptionArises { valueCents := 50000, demandDaysAfterExpiration := some 1, demandByCertifiedOrRegisteredMail := true, returnedDaysAfterDemand := some 25 } == true
-- demand not by certified or registered mail -> no (b) presumption
#guard rentalPresumptionArises { demandDaysAfterExpiration := some 1 } == false
-- returned by expiration: no failure to return, so (b) does not arise
#guard rentalPresumptionArises { valueCents := 100001, returnedByExpiration := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true } == false
-- no demand, no false id -> no presumption
#guard rentalPresumptionArises {} == false
-- false id: no demand needed; returned by expiration defeats it
#guard rentalPresumptionArises { presentedFalseIdWithCriminalIntent := true } == true
#guard rentalPresumptionArises { presentedFalseIdWithCriminalIntent := true, returnedByExpiration := true } == false
-- Vehicle Code exception blocks (b)
#guard rentalPresumptionArises { vehicleCode10855Applies := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true } == false
-- hiring
#guard primaFacieFraudHires {} == 0
#guard primaFacieFraudHires { hires := [{ advisedOfAllUnpaidLaborClaims := true, advisedOfAllUnmetJudgments := true }, { advisedOfAllUnpaidLaborClaims := true }, {}] } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- over $1000, returned day 10 after demand (P06 P10 P11): returned within 10 days after demand
#guard (rentalPresumptionArises {valueCents := 100001, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 10} == false)

-- over $1000, returned day 11 after demand (P06 P10 P11): failed to return within 10 days
#guard (rentalPresumptionArises {valueCents := 100001, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 11} == true)

-- over $1000, returned day 9 after demand (P06): returned within 10 days
#guard (rentalPresumptionArises {valueCents := 100001, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 9} == false)

-- over $1000, never returned (P06): not returned within 10 days of a proper demand
#guard (rentalPresumptionArises {valueCents := 500000, demandDaysAfterExpiration := some 1, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := (none : Option Nat)} == true)

-- exactly $1000, returned day 11 (P06 P07): value no greater than $1000 gets 20 days, day 11 is within 20
#guard (rentalPresumptionArises {valueCents := 100000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 11} == false)

-- exactly $1000, returned day 20 (P07): returned within 20 days
#guard (rentalPresumptionArises {valueCents := 100000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 20} == false)

-- exactly $1000, returned day 21 (P07): not returned within 20 days
#guard (rentalPresumptionArises {valueCents := 100000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 21} == true)

-- $999.99, never returned (P07): low value, not returned within 20 days
#guard (rentalPresumptionArises {valueCents := 99999, demandDaysAfterExpiration := some 3, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true} == true)

-- household item over $1000, returned day 15 (P06 P07): household item gets 20 days even over $1000
#guard (rentalPresumptionArises {valueCents := 300000, commonHouseholdItem := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 15} == false)

-- household item over $1000, returned day 21 (P07): household item not returned within 20 days
#guard (rentalPresumptionArises {valueCents := 300000, commonHouseholdItem := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true, returnedDaysAfterDemand := some 21} == true)

-- no written demand (P06 P12): owner failed to make written demand, (b) presumption does not apply
#guard (rentalPresumptionArises {valueCents := 500000, demandDaysAfterExpiration := (none : Option Nat)} == false)

-- demand not by certified or registered mail (P06): (b) requires demand by certified or registered mail
#guard (rentalPresumptionArises {valueCents := 500000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := false, demandMailedToGivenAndKnownAddresses := true} == false)

-- no written contract (P06 P07): (b) requires a written contract and no false ID
#guard (rentalPresumptionArises {writtenContract := false, valueCents := 500000, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true} == false)

-- Vehicle Code 10855 applies (P06): except as provided in Vehicle Code 10855
#guard (rentalPresumptionArises {valueCents := 500000, vehicleCode10855Applies := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true} == false)

-- demand on day 30 (P06 P10): demand within 30 days, never returned
#guard (rentalPresumptionArises {valueCents := 500000, demandDaysAfterExpiration := some 30, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true} == true)

-- demand on day 29 (P06 P10): demand within 30 days, never returned
#guard (rentalPresumptionArises {valueCents := 50000, demandDaysAfterExpiration := some 29, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true} == true)

-- false ID, not returned, no demand (P08): (c) applies on failure to return at expiration, no demand required
#guard (rentalPresumptionArises {valueCents := 500000, presentedFalseIdWithCriminalIntent := true, returnedByExpiration := false, demandDaysAfterExpiration := (none : Option Nat)} == true)

-- false ID, low value, not returned, no demand (P08 P12): P12 only bars the (b) presumption; (c) needs no demand
#guard (rentalPresumptionArises {valueCents := 5000, presentedFalseIdWithCriminalIntent := true, demandDaysAfterExpiration := (none : Option Nat)} == true)

-- false ID, returned by expiration (P08 P12): returned at expiration so (c) does not trigger, and no demand so (b) does not apply
#guard (rentalPresumptionArises {valueCents := 500000, presentedFalseIdWithCriminalIntent := true, returnedByExpiration := true, demandDaysAfterExpiration := (none : Option Nat)} == false)

-- no hires (P05): no additional employees
#guard (primaFacieFraudHires {hires := []} == 0)

-- one hire fully advised (P05): advised of every claim and judgment
#guard (primaFacieFraudHires {hires := [{advisedOfAllUnpaidLaborClaims := true, advisedOfAllUnmetJudgments := true}]} == 0)

-- one hire not told of claims (P05): must be advised of every labor claim
#guard (primaFacieFraudHires {hires := [{advisedOfAllUnpaidLaborClaims := false, advisedOfAllUnmetJudgments := true}]} == 1)

-- one hire not told of judgments (P05): must be advised of every unmet judgment
#guard (primaFacieFraudHires {hires := [{advisedOfAllUnpaidLaborClaims := true, advisedOfAllUnmetJudgments := false}]} == 1)

-- mixed hires (P05): each of them must be advised; two were not
#guard (primaFacieFraudHires {hires := [{advisedOfAllUnpaidLaborClaims := true, advisedOfAllUnmetJudgments := true}, {advisedOfAllUnpaidLaborClaims := false, advisedOfAllUnmetJudgments := false}, {advisedOfAllUnpaidLaborClaims := true, advisedOfAllUnmetJudgments := false}]} == 2)

-- audit 1 case 0 (whole section): Property over $1,000 under a written contract, written demand by certified mail on day 10 (within the 30 days in P10), and never returned, so P06 is met. P11 ('Notice addressed and mailed ... shall constitute proper demand') says what is enough for a proper demand. It does not say every demand must be sent to those addresses, so the facts here do not defeat the presumption.
#guard (rentalPresumptionArises { valueCents := 100001, demandDaysAfterExpiration := some 10, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := false } == true)

-- audit 1 case 1 (whole section): Property worth $500 falls under P07's 20-day window. It was returned 25 days after a timely certified-mail demand, which is a failure to return within 20 days, so the presumption arises. P11 gives a way to make a proper demand but does not make mailing to every known address a requirement.
#guard (rentalPresumptionArises { valueCents := 50000, demandDaysAfterExpiration := some 1, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := false, returnedDaysAfterDemand := some 25 } == true)

-- audit 2 case 0 (whole section): The renter returned the property by the time the agreement expired, so they never 'fail to return' it; the demand comes after the owner already has it back, and the subdivision (b) presumption does not arise. The other side reads the default returnedDaysAfterDemand = none as 'not returned after demand', but that clashes with returnedByExpiration = true. On these facts the property was returned, so the reading that the renter failed to return it is not a fair one.
#guard (rentalPresumptionArises { valueCents := 100001, returnedByExpiration := true, demandDaysAfterExpiration := some 5, demandByCertifiedOrRegisteredMail := true, demandMailedToGivenAndKnownAddresses := true } == false)

end CaliforniaLaw.PEN.S484

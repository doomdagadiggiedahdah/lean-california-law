/-!
# Civil Code § 1669.5

Status: **passed**

## The law

Stats. 1994, 1 Ex. Sess., Ch. 54, Sec. 1 (SB 35, 1993-94 session, extra session 1). In force from 1994-11-30.

**P01** (a) Any contract for the payment of money or other consideration to a minor who has been alleged to be the victim of an unlawful sex act, or to his or her legal representative, by the alleged perpetrator of that unlawful sex act, or his or her legal representative, entered into on or after the time of the alleged unlawful sex act, and providing for any payments to be made more than one year after the date of the execution of the contract, is void as contrary to public policy.

**P02** A district attorney may bring an action or intervene in any
action to enjoin enforcement of any contract which is in violation of this section.

**P03** (b) This section does not apply after the date of the final judgment in a criminal case against the alleged perpetrator for the unlawful sex act described in subdivision (a).

**P04** (c) This section does not apply to a contract for the payment of money or other consideration made from a nonrevocable trust established for the benefit of the minor if the alleged perpetrator has no direct or indirect access to, or control over, the trust.

**P05** (d) This section does not apply to an alleged perpetrator of an unlawful sex act against a minor to the extent he or she agrees to pay, or is required by court order to pay, child support for that minor upon a dissolution or legal separation.

**P06** (e) For purposes of this section, “unlawful sex act,” means a felony sex offense committed against a minor.

**P07** (f) Notwithstanding subdivision (a), any contract declared void as contrary to public policy under this section may still be enforced by a district attorney against the payor, and the proceeds thereof shall be deposited in the State Children’s Trust Fund pursuant to Section 18969 of the Welfare and Institutions Code.
-/

/-!
## Choices made where the text is open

- (b) "does not apply after the date of the final judgment": read as the section stops applying once a final judgment has been entered (the header's yes/no), so a contract is not void then. Whether a contract void before judgment becomes valid after it is for a person to decide.
- (d) child support exception says "to the extent"; it is modelled as removing the whole contract from the rule, not part of it.
- "more than one year after the date of the execution": the last payment must fall after the same month and day one year later; a contract executed on 29 February is treated as having its anniversary on 29 February of the next year (so 1 March is "more than" a year).
- "entered into on or after the time of the alleged unlawful sex act" is compared by date only (same-day counts as on or after); no time of day is available.
- "to a minor ... or his or her legal representative": whether the payee must still be a minor at execution is read as given by the header's single yes/no.
- (c) "nonrevocable trust ... established for the benefit of the minor" is read as needing both the trust fact and the no-access fact.
- Subdivision (e) "felony sex offense" is a single yes/no; which offenses count is for a person or court.
- The "alleged" act: voidness does not depend on whether the act in fact occurred.
- One year after an execution date of February 29: whether the anniversary is February 28 or March 1 of the next year.
- A contract executed on the same calendar day as the act but possibly before the act's time of day ("on or after the time").
-/

/-!
## Points a checker marked as unclear or missing

- P05 applies 'to the extent' of child support; the code makes it all-or-nothing for a contract flagged as the child-support agreement or order. That is a fair reading given the field's definition.
- 'more than one year after' is measured by comparing the last payment date with the same month and day one year later. An execution date of Feb 29 gives an invalid comparison date, but the comparison still works out sensibly.
- P03 says the section does not apply AFTER the date of final judgment; on the judgment date itself it still applies. The single finalJudgmentEntered flag cannot tell the judgment date apart from later dates.
- P02 and P07 (a district attorney's injunction, and enforcement of a void contract against the payor with proceeds to the State Children's Trust Fund) are not modelled; 'void' here does not mean unenforceable by the DA.
-/

namespace CaliforniaLaw.CIV.S1669_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1994
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one contract (CIV 1669.5). -/
structure Case where
  /-- The payee is a minor alleged to be the victim of an unlawful sex act, or that minor's legal representative (P01). -/
  payeeIsAllegedVictimOrRep : Bool := false
  /-- The payor is the alleged perpetrator or that person's legal representative (P01). -/
  payorIsAllegedPerpetratorOrRep : Bool := false
  /-- The alleged act is a felony sex offense committed against a minor (P06). -/
  actIsFelonySexOffenseAgainstMinor : Bool := false
  /-- Date of the alleged act (P01). -/
  allegedActDate : Date := {}
  /-- Date the contract was executed (P01). -/
  executionDate : Date := {}
  /-- Date of the last payment the contract provides for (P01). -/
  lastPaymentDate : Date := {}
  /-- A final judgment has already been entered in the criminal case against the alleged perpetrator for the act, as of the time of the question (P03). -/
  finalJudgmentEntered : Bool := false
  /-- The payment is made from a nonrevocable trust established for the minor's benefit (P04). -/
  paidFromNonrevocableTrustForMinor : Bool := false
  /-- The alleged perpetrator has no direct or indirect access to or control over that trust (P04). -/
  perpetratorNoAccessToTrust : Bool := false
  /-- The contract is the perpetrator's agreement, or a court order, to pay child support for the minor upon dissolution or legal separation (P05). -/
  childSupportUponDissolutionOrSeparation : Bool := false
  deriving DecidableEq, Repr

-- Strictly earlier date (year, then month, then day).
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day < b.day))))

-- Earlier than or the same date.
def dateLe (a b : Date) : Bool := !dateLt b a

/-- 1 if the contract is void as contrary to public policy under subdivision (a), else 0. Does NOT
cover a district attorney's enforcement or injunction actions (P02, P07). -/
-- (a) "Any contract for the payment of money or other consideration to a minor who has been
-- alleged to be the victim of an unlawful sex act, or to his or her legal representative, by the
-- alleged perpetrator ..., or his or her legal representative, entered into on or after the time
-- of the alleged unlawful sex act, and providing for any payments to be made more than one year
-- after the date of the execution of the contract, is void".
-- (b) "does not apply after the date of the final judgment in a criminal case".
-- (c) "does not apply to a contract ... made from a nonrevocable trust established for the benefit
-- of the minor if the alleged perpetrator has no direct or indirect access to, or control over,
-- the trust."  Both trust facts must hold.
-- (d) "does not apply to an alleged perpetrator ... to the extent he or she agrees to pay, or is
-- required by court order to pay, child support".
-- (e) "'unlawful sex act,' means a felony sex offense committed against a minor."
-- "More than one year after" execution: the last payment date must be after the same month and
-- day one year later.
def contractIsVoid (c : Case) : Nat :=
  let oneYearAfter : Date := { c.executionDate with year := c.executionDate.year + 1 }
  if c.payeeIsAllegedVictimOrRep && c.payorIsAllegedPerpetratorOrRep
      && c.actIsFelonySexOffenseAgainstMinor
      && dateLe c.allegedActDate c.executionDate
      && dateLt oneYearAfter c.lastPaymentDate
      && !c.finalJudgmentEntered
      && !(c.paidFromNonrevocableTrustForMinor && c.perpetratorNoAccessToTrust)
      && !c.childSupportUponDissolutionOrSeparation then 1 else 0

def voidBase : Case :=
  { payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true,
    actIsFelonySexOffenseAgainstMinor := true,
    allegedActDate := { year := 1995, month := 1, day := 1 },
    executionDate := { year := 1995, month := 2, day := 1 },
    lastPaymentDate := { year := 1996, month := 2, day := 2 } }

#guard contractIsVoid voidBase = 1
#guard contractIsVoid {} = 0
#guard contractIsVoid { voidBase with lastPaymentDate := { year := 1996, month := 2, day := 1 } } = 0
#guard contractIsVoid { voidBase with lastPaymentDate := { year := 1996, month := 1, day := 31 } } = 0
#guard contractIsVoid { voidBase with executionDate := { year := 1995, month := 1, day := 1 }, lastPaymentDate := { year := 1996, month := 1, day := 2 } } = 1
#guard contractIsVoid { voidBase with executionDate := { year := 1994, month := 12, day := 31 } } = 0
#guard contractIsVoid { voidBase with payeeIsAllegedVictimOrRep := false } = 0
#guard contractIsVoid { voidBase with payorIsAllegedPerpetratorOrRep := false } = 0
#guard contractIsVoid { voidBase with actIsFelonySexOffenseAgainstMinor := false } = 0
#guard contractIsVoid { voidBase with finalJudgmentEntered := true } = 0
#guard contractIsVoid { voidBase with paidFromNonrevocableTrustForMinor := true, perpetratorNoAccessToTrust := true } = 0
#guard contractIsVoid { voidBase with paidFromNonrevocableTrustForMinor := true } = 1
#guard contractIsVoid { voidBase with perpetratorNoAccessToTrust := true } = 1
#guard contractIsVoid { voidBase with childSupportUponDissolutionOrSeparation := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic void contract (P01 P06): payment over a year after execution
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}} == 1)

-- last payment exactly one year later (P01): not more than one year
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1996, month := 3, day := 10}} == 0)

-- last payment one year and one day (P01): more than one year
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1996, month := 3, day := 11}} == 1)

-- last payment one day short of a year (P01): within one year
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1996, month := 3, day := 9}} == 0)

-- last payment at month before anniversary (P01): within one year
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1996, month := 2, day := 28}} == 0)

-- last payment month after anniversary (P01): more than one year
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1996, month := 4, day := 1}} == 1)

-- all payments same day (P01): no payment more than a year later
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1995, month := 3, day := 10}} == 0)

-- executed on act date (P01): on or after the time of the act
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 3, day := 10}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}} == 1)

-- executed before act (P01): contract entered before the act
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 4, day := 1}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}} == 0)

-- final judgment entered (P01 P03): section does not apply after final judgment
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}, finalJudgmentEntered := true} == 0)

-- nonrevocable trust, no access (P01 P04): trust exception
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}, paidFromNonrevocableTrustForMinor := true, perpetratorNoAccessToTrust := true} == 0)

-- trust but perpetrator has access (P01 P04): exception needs no access
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}, paidFromNonrevocableTrustForMinor := true, perpetratorNoAccessToTrust := false} == 1)

-- no access but no trust (P01 P04): exception needs a nonrevocable trust
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}, paidFromNonrevocableTrustForMinor := false, perpetratorNoAccessToTrust := true} == 1)

-- child support exception (P01 P05): child support upon dissolution excepted
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}, childSupportUponDissolutionOrSeparation := true} == 0)

-- not a felony sex offense (P01 P06): unlawful sex act means felony sex offense against a minor
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := false, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}} == 0)

-- payee not victim (P01): payment must be to the minor or representative
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := false, payorIsAllegedPerpetratorOrRep := true, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}} == 0)

-- payor not perpetrator (P01): payor must be alleged perpetrator or representative
#guard (contractIsVoid {payeeIsAllegedVictimOrRep := true, payorIsAllegedPerpetratorOrRep := false, actIsFelonySexOffenseAgainstMinor := true, allegedActDate := {year := 1995, month := 1, day := 15}, executionDate := {year := 1995, month := 3, day := 10}, lastPaymentDate := {year := 1997, month := 1, day := 1}} == 0)

end CaliforniaLaw.CIV.S1669_5

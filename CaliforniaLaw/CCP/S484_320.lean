/-!
# Code of Civil Procedure § 484.320

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 36. In force from 1983-07-01.

**P01** The application shall be executed under oath and shall include all of the following:

**P02** (a) A statement that the plaintiff has been issued a right to attach order under Article 1 (commencing with Section 484.010) or that the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order.

**P03** (b) A statement of the amount to be secured by the attachment.

**P04** (c) A description of the property to be attached under the writ of
attachment and a statement that the plaintiff is informed and believes that the property is subject to attachment.

**P05** The description shall satisfy the requirements of Section 484.020.

**P06** (d) A statement that the applicant has no information or belief that the claim is discharged in a proceeding under Title 11 of the United States Code (Bankruptcy) or that the prosecution of the action is stayed in a proceeding under Title 11 of the United States Code (Bankruptcy).
-/

namespace CaliforniaLaw.CCP.S484_320

/-- Facts about one application for a writ of attachment. -/
structure Case where
  /-- The application is executed under oath (P01). -/
  underOath : Bool := false
  /-- The application states that the plaintiff has been issued a right to attach order under Article 1, or that the court found under Section 485.240 that the plaintiff is entitled to one (P02). -/
  statesRightToAttachOrder : Bool := false
  /-- The application states the amount to be secured by the attachment (P03). -/
  statesAmountToSecure : Bool := false
  /-- The application describes the property to be attached (P04). -/
  describesProperty : Bool := false
  /-- The description satisfies the requirements of Section 484.020 (a question left to that section; one yes/no) (P05). -/
  descriptionMeets484020 : Bool := false
  /-- The application states that the plaintiff is informed and believes the property is subject to attachment (P04). -/
  statesInformedAndBelievesAttachable : Bool := false
  /-- The application states that the applicant has no information or belief that the claim is discharged in bankruptcy or that the action is stayed in bankruptcy (P06). -/
  statesNoBankruptcyDischargeOrStay : Bool := false
  deriving DecidableEq, Repr

/- "The application shall be executed under oath and shall include all of the following:
(a) A statement that the plaintiff has been issued a right to attach order ... or that the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order.
(b) A statement of the amount to be secured by the attachment.
(c) A description of the property to be attached under the writ of attachment and a statement that the plaintiff is informed and believes that the property is subject to attachment. The description shall satisfy the requirements of Section 484.020.
(d) A statement that the applicant has no information or belief that the claim is discharged in a proceeding under Title 11 ... or that the prosecution of the action is stayed in a proceeding under Title 11 ..."
All of (a)-(d) plus oath are required, so every field must be true.
In (d) the "or" is inside the statement, covered by one field. -/
/-- 1 if the application contains everything required by this section (under oath and all of statements (a)-(d), with a description meeting Section 484.020); else 0. Does not cover whether the writ should issue or whether the statements are true. -/
def applicationComplete (c : Case) : Nat :=
  if c.underOath && c.statesRightToAttachOrder && c.statesAmountToSecure
      && c.describesProperty && c.descriptionMeets484020
      && c.statesInformedAndBelievesAttachable
      && c.statesNoBankruptcyDischargeOrStay then 1 else 0

def fullApp : Case :=
  { underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true,
    describesProperty := true, descriptionMeets484020 := true,
    statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true }

#guard applicationComplete fullApp = 1
#guard applicationComplete {} = 0
#guard applicationComplete { fullApp with underOath := false } = 0
#guard applicationComplete { fullApp with statesRightToAttachOrder := false } = 0
#guard applicationComplete { fullApp with statesAmountToSecure := false } = 0
#guard applicationComplete { fullApp with describesProperty := false } = 0
#guard applicationComplete { fullApp with descriptionMeets484020 := false } = 0
#guard applicationComplete { fullApp with statesInformedAndBelievesAttachable := false } = 0
#guard applicationComplete { fullApp with statesNoBankruptcyDischargeOrStay := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- everything present (P01 P02 P03 P04 P05 P06): under oath and all of (a)-(d) included
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 1)

-- not under oath (P01): shall be executed under oath
#guard (applicationComplete {underOath := false, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

-- no right to attach order statement (P01 P02): (a) missing
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := false, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

-- no amount (P01 P03): (b) missing
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := false, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

-- no property description (P01 P04): (c) description missing
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := false, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

-- description fails 484.020 (P04 P05): description shall satisfy 484.020
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := false, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

-- no informed-and-believes statement (P04): (c) also requires the statement the property is subject to attachment
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := false, statesNoBankruptcyDischargeOrStay := true} == 0)

-- no bankruptcy statement (P01 P06): (d) missing
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := false} == 0)

-- nothing (P01): nothing included
#guard (applicationComplete {} == 0)

-- all statements but nothing sworn, no bankruptcy statement (P01 P06): two requirements missing
#guard (applicationComplete {underOath := false, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := false} == 0)

-- only oath (P01): oath alone not enough
#guard (applicationComplete {underOath := true} == 0)

-- description fields both missing (P04 P05): no description at all
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := true, statesAmountToSecure := true, describesProperty := false, descriptionMeets484020 := false, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

-- amount and order missing (P02 P03): (a) and (b) missing
#guard (applicationComplete {underOath := true, statesRightToAttachOrder := false, statesAmountToSecure := false, describesProperty := true, descriptionMeets484020 := true, statesInformedAndBelievesAttachable := true, statesNoBankruptcyDischargeOrStay := true} == 0)

end CaliforniaLaw.CCP.S484_320

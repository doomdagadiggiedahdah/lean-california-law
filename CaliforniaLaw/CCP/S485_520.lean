/-!
# Code of Civil Procedure § 485.520

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 41. In force from 1983-07-01.

**P01** The application shall be executed under oath and shall include all of the following:

**P02** (a) A statement that the plaintiff has been issued a right to attach order and writ of attachment pursuant to Article 2 (commencing with Section 485.210) in the action.

**P03** (b) A statement of the amount to be secured by the attachment under the right to attach order.

**P04** (c) A description of the property to be attached under the writ of attachment and a statement that the plaintiff
is informed and believes that the property is not exempt from attachment.

**P05** The description shall satisfy the requirements of Section 484.020.

**P06** (d) A statement showing that the requirement of Section 485.010 has been satisfied.
-/

namespace CaliforniaLaw.CCP.S485_520

/-- Contents of an application for a writ of attachment (CCP 485.520). -/
structure Case where
  /-- True if the application is executed under oath (P01). -/
  underOath : Bool := false
  /-- True if it states that the plaintiff has been issued a right to attach order and writ of attachment under Article 2 in the action (P02). -/
  statesRightToAttachIssued : Bool := false
  /-- True if it states the amount to be secured by the attachment under the right to attach order (P03). -/
  statesAmountToBeSecured : Bool := false
  /-- True if it describes the property to be attached (P04). -/
  describesProperty : Bool := false
  /-- True if the description satisfies the requirements of Section 484.020 (P05). Left to that section; one yes/no. -/
  descriptionMeets484020 : Bool := false
  /-- True if it states that the plaintiff is informed and believes the property is not exempt from attachment (P04). -/
  statesBeliefNotExempt : Bool := false
  /-- True if it contains a statement showing that the requirement of Section 485.010 has been satisfied (P06). -/
  showsSection485010Satisfied : Bool := false
  deriving DecidableEq, Repr

/-- True if the application meets all the content requirements of P01-P06. Does NOT cover whether the statements are true or whether the writ should issue. -/
-- "The application shall be executed under oath and shall include all of the following:
--  (a) A statement that the plaintiff has been issued a right to attach order and writ ...
--  (b) A statement of the amount to be secured ...
--  (c) A description of the property ... and a statement that the plaintiff is informed and
--  believes that the property is not exempt from attachment. The description shall satisfy
--  the requirements of Section 484.020.
--  (d) A statement showing that the requirement of Section 485.010 has been satisfied."
def applicationComplete (c : Case) : Bool :=
  c.underOath && c.statesRightToAttachIssued && c.statesAmountToBeSecured
    && c.describesProperty && c.descriptionMeets484020 && c.statesBeliefNotExempt
    && c.showsSection485010Satisfied

def full : Case :=
  { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true,
    describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true,
    showsSection485010Satisfied := true }

#guard applicationComplete full
#guard !applicationComplete {}
#guard !applicationComplete { full with underOath := false }
#guard !applicationComplete { full with statesRightToAttachIssued := false }
#guard !applicationComplete { full with statesAmountToBeSecured := false }
#guard !applicationComplete { full with describesProperty := false }
#guard !applicationComplete { full with descriptionMeets484020 := false }
#guard !applicationComplete { full with statesBeliefNotExempt := false }
#guard !applicationComplete { full with showsSection485010Satisfied := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all contents present (P01 P02 P03 P04 P05 P06): all requirements met
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == true)

-- not under oath (P01): must be executed under oath
#guard (applicationComplete { underOath := false, statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == false)

-- no right to attach statement (P02): (a) missing
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := false, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == false)

-- no amount (P03): (b) missing
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := false, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == false)

-- no description (P04): (c) description missing
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := false, descriptionMeets484020 := true, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == false)

-- description fails 484.020 (P05): description must satisfy 484.020
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := false, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == false)

-- no non-exempt belief statement (P04): (c) belief statement missing
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := false, showsSection485010Satisfied := true } == false)

-- no 485.010 showing (P06): (d) missing
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true, showsSection485010Satisfied := false } == false)

-- nothing (P01): nothing present
#guard (applicationComplete {} == false)

-- under oath only (P01): contents missing
#guard (applicationComplete { underOath := true } == false)

-- contents but no oath and no 485.010 (P01 P06): two requirements missing
#guard (applicationComplete { statesRightToAttachIssued := true, statesAmountToBeSecured := true, describesProperty := true, descriptionMeets484020 := true, statesBeliefNotExempt := true } == false)

-- description items both missing (P04 P05): no description at all
#guard (applicationComplete { underOath := true, statesRightToAttachIssued := true, statesAmountToBeSecured := true, statesBeliefNotExempt := true, showsSection485010Satisfied := true } == false)

end CaliforniaLaw.CCP.S485_520

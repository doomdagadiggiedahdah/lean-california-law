/-!
# Code of Civil Procedure § 487.020

Status: **passed**

## The law

Stats. 1986, Ch. 383, Sec. 7. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** Except as provided in paragraph (2) of subdivision (a) of Section 3439.07 of the Civil Code, the following property is exempt from attachment:

**P02** (a) All property exempt from enforcement of a money judgment.

**P03** (b) Property which is necessary for the support of a defendant who is a natural person or the family of such defendant supported in whole or in part by the defendant.

**P04** (c) “Earnings” as defined by Section 706.011.

**P05** (d) All property not subject to attachment pursuant to Section 487.010.
-/

/-!
## Choices made where the text is open

- Does the opening "Except as provided in ... Civil Code 3439.07(a)(2)" remove the exemption for all four items (a)-(d), as I read it, or only some?
- In (b), "a defendant who is a natural person" is read as a condition on the whole support exemption (both the defendant's and the family's support). Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads the opening 'Except as provided in ... Civil Code 3439.07(a)(2)' as removing every exemption in (a)–(d) whenever that provision applies. That provision's content is outside the section, so this is a fair reading.
- For (b), the code requires the defendant to be a natural person even when the property supports the family. This follows 'the family of such defendant'.
-/

namespace CaliforniaLaw.CCP.S487_020

/-- One item of property of a defendant, considered for attachment (P01-P05). -/
structure Case where
  /-- True if the exception in Civil Code 3439.07(a)(2) applies to this property (P01). A single yes/no left to that other section. -/
  civilCodeExceptionApplies : Bool := false
  /-- True if the property is exempt from enforcement of a money judgment (P02). -/
  exemptFromMoneyJudgment : Bool := false
  /-- True if the defendant is a natural person (P03). -/
  defendantNaturalPerson : Bool := true
  /-- True if the property is necessary for support of the defendant or of the family supported in whole or part by the defendant (P03). -/
  necessaryForSupport : Bool := false
  /-- True if the property is "earnings" as defined by Section 706.011 (P04). -/
  isEarnings : Bool := false
  /-- True if the property is not subject to attachment under Section 487.010 (P05). -/
  notSubjectUnder487010 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the property is exempt from attachment under this section, 0 if not. Does NOT cover other exemptions elsewhere. -/
-- "Except as provided in paragraph (2) of subdivision (a) of Section 3439.07 of the Civil Code, the
-- following property is exempt from attachment: (a) All property exempt from enforcement of a money
-- judgment. (b) Property which is necessary for the support of a defendant who is a natural person or
-- the family of such defendant ... (c) "Earnings" ... (d) All property not subject to attachment
-- pursuant to Section 487.010."
-- The opening exception is read as removing the whole list (all of (a)-(d)).
def exemptFromAttachment (c : Case) : Nat :=
  if !c.civilCodeExceptionApplies &&
      (c.exemptFromMoneyJudgment
        || (c.defendantNaturalPerson && c.necessaryForSupport)
        || c.isEarnings
        || c.notSubjectUnder487010)
  then 1 else 0

#guard exemptFromAttachment { exemptFromMoneyJudgment := true } == 1
#guard exemptFromAttachment { necessaryForSupport := true } == 1
#guard exemptFromAttachment { necessaryForSupport := true, defendantNaturalPerson := false } == 0
#guard exemptFromAttachment { isEarnings := true } == 1
#guard exemptFromAttachment { notSubjectUnder487010 := true } == 1
#guard exemptFromAttachment {} == 0
#guard exemptFromAttachment { exemptFromMoneyJudgment := true, civilCodeExceptionApplies := true } == 0
#guard exemptFromAttachment { isEarnings := true, civilCodeExceptionApplies := true } == 0
#guard exemptFromAttachment { notSubjectUnder487010 := true, civilCodeExceptionApplies := true } == 0
#guard exemptFromAttachment { necessaryForSupport := true, civilCodeExceptionApplies := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing applies (P01): no category
#guard (exemptFromAttachment {} == 0)

-- exempt from money judgment (P02): (a)
#guard (exemptFromAttachment {exemptFromMoneyJudgment := true} == 1)

-- support, natural person (P03): (b)
#guard (exemptFromAttachment {necessaryForSupport := true} == 1)

-- support, not natural person (P03): (b) only for natural person defendants
#guard (exemptFromAttachment {defendantNaturalPerson := false, necessaryForSupport := true} == 0)

-- natural person, not needed for support (P03): not necessary for support
#guard (exemptFromAttachment {defendantNaturalPerson := true, necessaryForSupport := false} == 0)

-- earnings (P04): (c)
#guard (exemptFromAttachment {isEarnings := true} == 1)

-- earnings, non-natural defendant (P04): (c) not limited to natural persons
#guard (exemptFromAttachment {defendantNaturalPerson := false, isEarnings := true} == 1)

-- not subject under 487.010 (P05): (d)
#guard (exemptFromAttachment {notSubjectUnder487010 := true} == 1)

-- not subject under 487.010, non-natural (P05): (d)
#guard (exemptFromAttachment {defendantNaturalPerson := false, notSubjectUnder487010 := true} == 1)

-- civil exception with money judgment exemption (P01 P02): except as provided in Civil Code 3439.07(a)(2)
#guard (exemptFromAttachment {civilCodeExceptionApplies := true, exemptFromMoneyJudgment := true} == 0)

-- civil exception with earnings (P01 P04): exception overrides list
#guard (exemptFromAttachment {civilCodeExceptionApplies := true, isEarnings := true} == 0)

-- civil exception alone (P01): nothing exempt
#guard (exemptFromAttachment {civilCodeExceptionApplies := true} == 0)

-- several categories (P02 P03 P04 P05): any category suffices
#guard (exemptFromAttachment {exemptFromMoneyJudgment := true, necessaryForSupport := true, isEarnings := true, notSubjectUnder487010 := true} == 1)

end CaliforniaLaw.CCP.S487_020

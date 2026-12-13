/-!
# Labor Code § 300

Status: **passed**

## The law

Stats. 1992, Ch. 163, Sec. 99 (AB 2641, 1991-92 session). In force from 1994-01-01.

**P01** (a) As used in this section, the phrase “assignment of wages” includes the sale or assignment of, or giving of an order for, wages or salary but does not include an order or assignment made pursuant to Chapter 8 (commencing with Section 5200) of Part 5 of Division 9 of the Family Code or Section 3088 of the Probate Code.

**P02** (b) No assignment of wages, earned or to be earned, is valid unless all of the following conditions are satisfied:

**P03** (1) The assignment is contained in a separate written instrument, signed by the person by whom the wages or salary have been earned or are to be earned, and identifying specifically the transaction to which the assignment relates.

**P04** (2) Where the assignment is made by a married person, the written consent of the spouse of the person making the assignment is attached to the assignment.

**P05** No such consent is required of any married person (A) after entry of a judgment decreeing a legal separation from such person’s spouse or (B) if the married person and the spouse of the married person are living separate and apart after entry of an interlocutory judgment of dissolution of their marriage, if a written statement by the person making the assignment, setting forth such facts, is attached to or included in the assignment.

**P06** (3) Where the assignment is made by a minor, the written consent of a parent or guardian of the minor is attached to the assignment.

**P07** (4) Where the assignment is made by a person who is unmarried or who is an adult or who is both unmarried and an adult, a written statement by the person making the assignment, setting forth such facts, is attached to or included in the assignment.

**P08** (5) No other assignment exists in connection with the same transaction or series of transactions and a written statement by the person making the assignment to that effect is attached to or included in the assignment.

**P09** (6) A copy of the assignment and of the written statement provided for in paragraphs (2), (4), and (5), authenticated by a notary public, is filed with the employer, accompanied by an itemized statement of the amount then due to the assignee.

**P10** (7) At the time the assignment is filed with the employer, no other assignment of wages of the employee is subject to payment and no earnings withholding order against the employee’s wages or salary is in force.

**P11** (c) Under any assignment of wages, a sum not to exceed 50 per centum of the assignor’s wages or salary shall be withheld by, and be collectible from, the assignor’s employer at the time of each payment of such wages or salary.

**P12** (d) The employer is entitled to rely upon the statements of fact in the written statement provided for in paragraphs (2), (4), and (5) of subdivision (b), without the necessity of inquiring into the truth thereof, and the employer shall incur no liability whatsoever by reason of any payments made by the employer to an assignee under any assignment in reliance upon the facts so stated.

**P13** (e) An assignment of wages to be earned is revocable at any time by the maker thereof.

**P14** Any power of attorney to assign or collect wages or salary is revocable at any time by the maker thereof.

**P15** No revocation of such an assignment or power of attorney is effective as to the employer until the employer receives written notice of revocation from the maker.

**P16** (f) No assignment of wages, earned or to be earned, is valid under any circumstances if the wages or salary earned or to be earned are paid under a plan for payment at a central place or places established under the provisions of Section 204a.

**P17** (g) This section does not apply to deductions which the employer may be requested by the employee to make for the payment of life, retirement, disability or unemployment insurance premiums, for the payment of taxes owing from the employee, for contribution to funds, plans or systems providing for death, retirement, disability, unemployment, or other benefits, for the payment for goods or services furnished by the employer to the employee or the employee’s family at the request of the employee, or for charitable, educational, patriotic or similar purposes.

**P18** (h) No assignment of wages is valid unless at the time of the making thereof, such wages or salary have been earned, except for necessities of life and then only to the person or persons furnishing such necessities of life directly and then only for the amount needed to furnish such necessities.
-/

/-!
## Choices made where the text is open

- Subdivision (h) says no assignment is valid unless the wages were already earned (except for necessities), while (b) and (e) speak of wages "to be earned". I applied (h) literally, so an assignment of future wages is invalid unless it is for necessities furnished directly and limited to the amount needed. Is that intended?
- In (b)(2), the clause "if a written statement ... setting forth such facts, is attached" follows (B). I applied it to both (A) legal separation judgment and (B) living apart after an interlocutory judgment. Should (A) need no statement?
- (b)(4) is read literally: the status statement is needed when the assignor is unmarried, or an adult, or both, so it is not needed only for a married minor.
- Section does not apply (valid returned) when not a wage assignment, a family or probate order, or an exempt requested deduction.
- maxWithholdingCents is 50 percent of the payment rounded down.
- Married person after a legal separation judgment (P05(A)) with no separation statement attached: grammatically unclear whether the "if a written statement ... is attached" proviso applies to clause (A) or only to clause (B).
-/

/-!
## Points a checker marked as unclear or missing

- P05 ends with 'if a written statement ... setting forth such facts, is attached'. The code requires that statement for both the legal-separation exemption (A) and the interlocutory-dissolution exemption (B). Reading it as applying only to (B) is also possible.
- P18 says a necessities assignment is valid 'only for the amount needed'. The code makes an assignment for more than that amount wholly invalid. It could instead be valid up to the amount needed.
- When the section does not apply (family or probate orders P01, requested deductions P17), assignmentValid returns true. That means 'this section does not invalidate it', which is a fair way to encode non-application.
- Revocation (P13-P15) and employer reliance (P12) are not modelled.
-/

namespace CaliforniaLaw.LAB.S300

/-- One purported assignment of wages by an employee (LAB 300). -/
structure Case where
  /-- P01(a): the arrangement is a sale or assignment of, or order for, wages or salary. -/
  isWageAssignment : Bool := true
  /-- P01(a): the order or assignment was made under Family Code Part 5 Div 9 Ch 8 or Probate Code 3088 (excluded from "assignment of wages"). -/
  familyOrProbateOrder : Bool := false
  /-- P17(g): it is a deduction the employee asked the employer to make for insurance premiums, taxes, benefit funds, goods/services from the employer, or charitable or similar purposes. -/
  exemptRequestedDeduction : Bool := false
  /-- P16(f): wages are paid under a central-place payment plan under Section 204a. -/
  centralPaymentPlan : Bool := false
  /-- P03(b)(1): the assignment is in a separate written instrument. -/
  separateWrittenInstrument : Bool := false
  /-- P03(b)(1): signed by the person who earned or will earn the wages. -/
  signedByEarner : Bool := false
  /-- P03(b)(1): it identifies specifically the transaction it relates to. -/
  identifiesTransaction : Bool := false
  /-- P04(b)(2): the assignor is married. -/
  assignorMarried : Bool := false
  /-- P04(b)(2): the spouse's written consent is attached. -/
  spouseConsentAttached : Bool := false
  /-- P05: a judgment decreeing legal separation has been entered. -/
  legalSeparationJudgment : Bool := false
  /-- P05: spouses live separate and apart after an interlocutory judgment of dissolution. -/
  livingApartAfterInterlocutory : Bool := false
  /-- P05: a written statement of those separation facts is attached to or included in the assignment. -/
  separationStatementAttached : Bool := false
  /-- P06(b)(3): the assignor is a minor. -/
  assignorMinor : Bool := false
  /-- P06(b)(3): written consent of a parent or guardian is attached. -/
  parentConsentAttached : Bool := false
  /-- P07(b)(4): a written statement that the assignor is unmarried and/or an adult is attached or included. -/
  statusStatementAttached : Bool := false
  /-- P08(b)(5): no other assignment exists for the same transaction or series (true fact). -/
  noOtherAssignmentSameTransaction : Bool := true
  /-- P08(b)(5): the assignor's written statement to that effect is attached or included. -/
  noOtherAssignmentStatementAttached : Bool := false
  /-- P09(b)(6): a copy of the assignment and the statements, authenticated by a notary public, is filed with the employer. -/
  notarizedCopyFiledWithEmployer : Bool := false
  /-- P09(b)(6): the filing is accompanied by an itemized statement of the amount then due the assignee. -/
  itemizedStatementAccompanied : Bool := false
  /-- P10(b)(7): when filed, another assignment of the employee's wages is subject to payment. -/
  otherAssignmentSubjectToPayment : Bool := false
  /-- P10(b)(7): when filed, an earnings withholding order against the employee is in force. -/
  withholdingOrderInForce : Bool := false
  /-- P18(h): the wages were already earned when the assignment was made. -/
  wagesAlreadyEarned : Bool := false
  /-- P18(h): the assignment is for necessities of life. -/
  forNecessitiesOfLife : Bool := false
  /-- P18(h): the assignee is the person directly furnishing the necessities. -/
  assigneeFurnishesNecessitiesDirectly : Bool := false
  /-- P18(h): the amount assigned is no more than needed to furnish the necessities. -/
  amountWithinNeed : Bool := false
  /-- P11(c): gross wages or salary in one payment, in cents. -/
  wagesPerPaymentCents : Nat := 0
  deriving DecidableEq, Repr

/- Helpers (not part of the header signatures). -/

/- (a) "'assignment of wages' includes the sale or assignment of, or giving of an order for, wages or salary but does not
   include an order or assignment made pursuant to Chapter 8 ... of the Family Code or Section 3088 of the Probate Code."
   (g) "This section does not apply to deductions which the employer may be requested by the employee to make for ..."
   When the section does not apply, assignmentValid returns true. -/
def assignmentApplies (c : Case) : Bool :=
  c.isWageAssignment && !c.familyOrProbateOrder && !c.exemptRequestedDeduction

/- (b)(2) "Where the assignment is made by a married person, the written consent of the spouse ... is attached to the
   assignment. No such consent is required of any married person (A) after entry of a judgment decreeing a legal
   separation ... or (B) if the married person and the spouse ... are living separate and apart after entry of an
   interlocutory judgment of dissolution ..., if a written statement by the person making the assignment, setting forth
   such facts, is attached to or included in the assignment."
   Reading chosen: the statement is needed for both (A) and (B) (see the open points above). -/
def spouseOk (c : Case) : Bool :=
  !c.assignorMarried || c.spouseConsentAttached ||
  ((c.legalSeparationJudgment || c.livingApartAfterInterlocutory) && c.separationStatementAttached)

/-- Whether the assignment is valid under LAB 300(b), (f), (h), taking all conditions together (P02-P10, P16, P18). Returns true also when the section does not apply (not a wage assignment, family/probate order, or exempt requested deduction), since the section then does not invalidate it. Does NOT cover revocation (P13-P15) or employer reliance (P12). -/
/- (b) "No assignment of wages, earned or to be earned, is valid unless all of the following conditions are satisfied:
   (1) The assignment is contained in a separate written instrument, signed by the person by whom the wages or salary have
   been earned or are to be earned, and identifying specifically the transaction to which the assignment relates.
   (2) [spouse consent, see spouseOk]
   (3) Where the assignment is made by a minor, the written consent of a parent or guardian of the minor is attached to the assignment.
   (4) Where the assignment is made by a person who is unmarried or who is an adult or who is both unmarried and an adult,
   a written statement by the person making the assignment, setting forth such facts, is attached to or included in the assignment.
   (5) No other assignment exists in connection with the same transaction or series of transactions and a written
   statement by the person making the assignment to that effect is attached to or included in the assignment.
   (6) A copy of the assignment and of the written statement ..., authenticated by a notary public, is filed with the
   employer, accompanied by an itemized statement of the amount then due to the assignee.
   (7) At the time the assignment is filed with the employer, no other assignment of wages of the employee is subject to
   payment and no earnings withholding order against the employee's wages or salary is in force."
   (f) "No assignment of wages, earned or to be earned, is valid under any circumstances if the wages or salary earned or
   to be earned are paid under a plan for payment at a central place or places established under ... Section 204a."
   (h) "No assignment of wages is valid unless at the time of the making thereof, such wages or salary have been earned,
   except for necessities of life and then only to the person or persons furnishing such necessities of life directly and
   then only for the amount needed to furnish such necessities." -/
def assignmentValid (c : Case) : Bool :=
  if assignmentApplies c then
    !c.centralPaymentPlan &&
    c.separateWrittenInstrument && c.signedByEarner && c.identifiesTransaction &&
    spouseOk c &&
    (!c.assignorMinor || c.parentConsentAttached) &&
    ((c.assignorMarried && c.assignorMinor) || c.statusStatementAttached) &&
    (c.noOtherAssignmentSameTransaction && c.noOtherAssignmentStatementAttached) &&
    (c.notarizedCopyFiledWithEmployer && c.itemizedStatementAccompanied) &&
    (!c.otherAssignmentSubjectToPayment && !c.withholdingOrderInForce) &&
    (c.wagesAlreadyEarned ||
      (c.forNecessitiesOfLife && c.assigneeFurnishesNecessitiesDirectly && c.amountWithinNeed))
  else
    true

/-- Maximum amount in cents that may be withheld from one payment of wages under an assignment (P11(c)): 50 percent of wages per payment, rounded down. Does NOT decide validity. -/
/- (c) "Under any assignment of wages, a sum not to exceed 50 per centum of the assignor's wages or salary shall be
   withheld by, and be collectible from, the assignor's employer at the time of each payment of such wages or salary." -/
def maxWithholdingCents (c : Case) : Nat :=
  c.wagesPerPaymentCents * 50 / 100

/- Tests -/
def validCase : Case :=
  { separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true,
    statusStatementAttached := true, noOtherAssignmentStatementAttached := true,
    notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true,
    wagesAlreadyEarned := true }

#guard assignmentValid validCase
#guard !assignmentValid { validCase with centralPaymentPlan := true }
#guard !assignmentValid { validCase with signedByEarner := false }
#guard !assignmentValid { validCase with separateWrittenInstrument := false }
#guard !assignmentValid { validCase with assignorMarried := true }
#guard assignmentValid { validCase with assignorMarried := true, spouseConsentAttached := true }
#guard !assignmentValid { validCase with assignorMarried := true, legalSeparationJudgment := true }
#guard assignmentValid { validCase with assignorMarried := true, legalSeparationJudgment := true, separationStatementAttached := true }
#guard assignmentValid { validCase with assignorMarried := true, livingApartAfterInterlocutory := true, separationStatementAttached := true }
#guard !assignmentValid { validCase with assignorMinor := true }
#guard assignmentValid { validCase with assignorMinor := true, parentConsentAttached := true }
#guard !assignmentValid { validCase with statusStatementAttached := false }
#guard !assignmentValid { validCase with noOtherAssignmentSameTransaction := false }
#guard !assignmentValid { validCase with notarizedCopyFiledWithEmployer := false }
#guard !assignmentValid { validCase with itemizedStatementAccompanied := false }
#guard !assignmentValid { validCase with withholdingOrderInForce := true }
#guard !assignmentValid { validCase with otherAssignmentSubjectToPayment := true }
#guard !assignmentValid { validCase with wagesAlreadyEarned := false }
#guard assignmentValid { validCase with wagesAlreadyEarned := false, forNecessitiesOfLife := true, assigneeFurnishesNecessitiesDirectly := true, amountWithinNeed := true }
#guard !assignmentValid { validCase with wagesAlreadyEarned := false, forNecessitiesOfLife := true, assigneeFurnishesNecessitiesDirectly := true }
#guard assignmentValid { isWageAssignment := false }
#guard assignmentValid { familyOrProbateOrder := true }
#guard assignmentValid { exemptRequestedDeduction := true }
#guard maxWithholdingCents { wagesPerPaymentCents := 100000 } == 50000
#guard maxWithholdingCents { wagesPerPaymentCents := 100001 } == 50000
#guard maxWithholdingCents { wagesPerPaymentCents := 1 } == 0
#guard maxWithholdingCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant unmarried adult (P02 P03 P07 P08 P09 P10 P18): all conditions met
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == true)

-- not signed by earner (P03): (b)(1) requires signature
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := false, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- no status statement, unmarried adult (P07): (b)(4) statement required
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := false, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- married with spouse consent (P04): spouse consent attached; adult statement attached
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMarried := true, spouseConsentAttached := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == true)

-- married without spouse consent (P04): (b)(2) spouse consent missing, no exception
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMarried := true, spouseConsentAttached := false, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- legal separation with statement (P04 P05): P05(A) exception with statement
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMarried := true, legalSeparationJudgment := true, separationStatementAttached := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == true)

-- living apart after interlocutory with statement (P04 P05): P05(B) exception with statement
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMarried := true, livingApartAfterInterlocutory := true, separationStatementAttached := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == true)

-- living apart after interlocutory without statement (P04 P05): P05(B) requires the written statement; no spouse consent
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMarried := true, livingApartAfterInterlocutory := true, separationStatementAttached := false, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- minor with parent consent (P06 P07): unmarried minor: parent consent and unmarried statement
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMinor := true, parentConsentAttached := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == true)

-- minor without parent consent (P06): (b)(3) parent consent missing
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMinor := true, parentConsentAttached := false, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- married minor, both consents, no status statement (P04 P06 P07): married minor is neither unmarried nor adult, so (b)(4) does not apply
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, assignorMarried := true, spouseConsentAttached := true, assignorMinor := true, parentConsentAttached := true, statusStatementAttached := false, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == true)

-- other assignment for same transaction (P08): (b)(5) another assignment exists
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentSameTransaction := false, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- no-other-assignment statement missing (P08): (b)(5) statement required
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := false, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true} == false)

-- no itemized statement (P09): (b)(6) itemized statement required
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := false, wagesAlreadyEarned := true} == false)

-- withholding order in force (P10): (b)(7)
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true, withholdingOrderInForce := true} == false)

-- central payment plan (P16): (f) invalid under any circumstances
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := true, centralPaymentPlan := true} == false)

-- unearned wages for necessities, direct, within need (P18): (h) necessities exception satisfied
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := false, forNecessitiesOfLife := true, assigneeFurnishesNecessitiesDirectly := true, amountWithinNeed := true} == true)

-- unearned wages, not necessities (P18): (h) wages not yet earned
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := false} == false)

-- unearned wages, necessities but over need (P18): (h) only for amount needed
#guard (assignmentValid {separateWrittenInstrument := true, signedByEarner := true, identifiesTransaction := true, statusStatementAttached := true, noOtherAssignmentStatementAttached := true, notarizedCopyFiledWithEmployer := true, itemizedStatementAccompanied := true, wagesAlreadyEarned := false, forNecessitiesOfLife := true, assigneeFurnishesNecessitiesDirectly := true, amountWithinNeed := false} == false)

-- exempt requested deduction (P17): (g) section does not apply
#guard (assignmentValid {exemptRequestedDeduction := true} == true)

-- family code order (P01): excluded from assignment of wages
#guard (assignmentValid {familyOrProbateOrder := true} == true)

-- withholding 50 percent (P11): 50% of 100000
#guard (maxWithholdingCents {wagesPerPaymentCents := 100000} == 50000)

-- withholding odd amount (P11): 50000.5 rounded down
#guard (maxWithholdingCents {wagesPerPaymentCents := 100001} == 50000)

-- withholding one cent (P11): 0.5 rounded down
#guard (maxWithholdingCents {wagesPerPaymentCents := 1} == 0)

end CaliforniaLaw.LAB.S300

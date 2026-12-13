/-!
# Code of Civil Procedure § 485.220

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 9 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** (a) The court shall examine the application and supporting affidavit and, except as provided in Section 486.030, shall issue a right to attach order, which shall state the amount to be secured by the attachment, and order a writ of attachment to be issued upon the filing of an undertaking as provided by Sections 489.210 and 489.220, if it finds all of the following:

**P02** (1) The claim upon which the attachment is based is one upon which an attachment may be issued.

**P03** (2) The plaintiff has established the probable validity of the claim upon which the attachment is based.

**P04** (3) The attachment is not sought for a purpose other than the recovery upon the claim upon which the attachment is based.

**P05** (4) The affidavit accompanying the application shows that the property sought to be attached, or the portion thereof to be specified in the writ, is not exempt from attachment.

**P06** (5) The plaintiff will suffer great or irreparable injury (within the meaning of Section 485.010) if issuance of the order is delayed until the matter can be heard on notice.

**P07** (6) The amount to be secured by the attachment is greater than zero.

**P08** (b) If the court finds that the application and the supporting affidavit do not satisfy the requirements of Section 485.010, it shall so state and deny the order.

**P09** If denial is solely on the ground that Section 485.010 is not satisfied, the court shall so state and such denial does not preclude the plaintiff from applying for a right to attach order and writ of attachment under Chapter 4 (commencing with Section 484.010) with the same affidavits and supporting papers.
-/

/-!
## Choices made where the text is open

- If Section 486.030 applies, I treat the denial under this section as having another ground, so mayReapplyUnderChapter4 is false. Please confirm.
- The header says satisfies485010 means "great or irreparable injury"; the text of P06 and P08 refer to the same Section 485.010. I treat them as one finding as the header states.
- "Shall issue ... if it finds all" is read as a duty when all findings are made; the section does not say what happens to the order amount when it is below the claim, so the amount is used as given.
- The undertaking and writ issuance are not modelled.
- Whether a plaintiff may reapply under Chapter 4 when Section 486.030 applies and 485.010 is also unsatisfied (the header lists only P02-P07 as "other conditions").
-/

/-!
## Points a checker marked as unclear or missing

- The code treats a §486.030 exception as another ground, so it blocks the P09 non-preclusion. That is a fair reading of 'solely'.
- The undertaking condition on issuing the writ (P01) is not modelled. Only the right to attach order is.
-/

namespace CaliforniaLaw.CCP.S485_220

/-- Facts for a court's ruling on an application for a right to attach order (CCP 485.220). Each field is the court's finding on the application and affidavit. -/
structure Case where
  /-- Section 486.030 provides otherwise, so the court does not issue under this section (P01). -/
  section486030Exception : Bool := false
  /-- The claim is one upon which an attachment may be issued (P02). -/
  claimAttachable : Bool := false
  /-- The plaintiff established the probable validity of the claim (P03). -/
  probableValidity : Bool := false
  /-- The attachment is sought for a purpose other than recovery on the claim (P04). -/
  soughtForOtherPurpose : Bool := false
  /-- The affidavit shows the property to be attached (or the portion specified in the writ) is not exempt from attachment (P05). -/
  affidavitShowsNotExempt : Bool := false
  /-- The application and affidavit satisfy Section 485.010, meaning the plaintiff will suffer great or irreparable injury if issuance is delayed until a noticed hearing. This one field is both the P06 finding and the P08 test; there is no separate field for failure. -/
  satisfies485010 : Bool := false
  /-- The amount to be secured by the attachment, in cents (P01, P07). -/
  amountToSecureCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: every condition of P02 to P05 and P07 holds (all findings except Section 485.010 / P06). -/
def otherFindingsMet (c : Case) : Bool :=
  c.claimAttachable && c.probableValidity && !c.soughtForOtherPurpose &&
    c.affidavitShowsNotExempt && decide (0 < c.amountToSecureCents)

/-- True if the court shall issue a right to attach order (conditioned on the filing of an undertaking): all of P02 to P07 are found. False means it is not issued under this section. Does not cover the undertaking itself or Section 486.030 proceedings. -/
-- "The court shall examine the application and supporting affidavit and, except as provided in Section
-- 486.030, shall issue a right to attach order ... if it finds all of the following: (1) The claim ...
-- is one upon which an attachment may be issued. (2) The plaintiff has established the probable
-- validity of the claim ... (3) The attachment is not sought for a purpose other than the recovery ...
-- (4) The affidavit ... shows that the property ... is not exempt ... (5) The plaintiff will suffer
-- great or irreparable injury ... (6) The amount to be secured by the attachment is greater than zero."
def courtIssuesOrder (c : Case) : Bool :=
  !c.section486030Exception && otherFindingsMet c && c.satisfies485010

/-- The amount, in cents, the right to attach order states as secured; 0 if no order issues. -/
-- "shall issue a right to attach order, which shall state the amount to be secured by the attachment"
def securedAmountCents (c : Case) : Nat :=
  if courtIssuesOrder c then c.amountToSecureCents else 0

/-- True if the court denied the order solely because Section 485.010 is not satisfied (every other condition P02 to P07 is met) and so the plaintiff may still apply under Chapter 4 (commencing with Section 484.010) with the same papers (P08, P09). False if the order issues, or if there is any other ground for denial. -/
-- (b) "If the court finds that the application and the supporting affidavit do not satisfy the
-- requirements of Section 485.010, it shall so state and deny the order. If denial is solely on the
-- ground that Section 485.010 is not satisfied, ... such denial does not preclude the plaintiff from
-- applying for a right to attach order and writ of attachment under Chapter 4 ... with the same
-- affidavits and supporting papers."
-- A Section 486.030 exception is treated as another ground (the order is not issued under this section).
def mayReapplyUnderChapter4 (c : Case) : Bool :=
  !c.section486030Exception && otherFindingsMet c && !c.satisfies485010

#guard courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 1 } = true
#guard courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 0 } = false
#guard courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 100, soughtForOtherPurpose := true } = false
#guard courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 100, section486030Exception := true } = false
#guard courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 100 } = false
#guard courtIssuesOrder { probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 100 } = false
#guard securedAmountCents { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 12345 } = 12345
#guard securedAmountCents { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 12345 } = 0
#guard mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 100 } = true
#guard mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 100 } = false
#guard mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 0 } = false
#guard mayReapplyUnderChapter4 { claimAttachable := true, affidavitShowsNotExempt := true, amountToSecureCents := 100 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all findings, amount 1 cent (P01 P02 P03 P04 P05 P06 P07): all met, amount > 0
#guard (courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 1 } == true)

-- amount zero (P07): must be greater than zero
#guard (courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 0 } == false)

-- amount 2 cents (P07): greater than zero
#guard (courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 2 } == true)

-- 486.030 exception (P01): except as provided in 486.030
#guard (courtIssuesOrder { section486030Exception := true, claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 500000 } == false)

-- claim not attachable (P02): P02 fails
#guard (courtIssuesOrder { probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 500000 } == false)

-- no probable validity (P03): P03 fails
#guard (courtIssuesOrder { claimAttachable := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 500000 } == false)

-- other purpose (P04): P04 fails
#guard (courtIssuesOrder { claimAttachable := true, probableValidity := true, soughtForOtherPurpose := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 500000 } == false)

-- exempt property (P05): P05 fails
#guard (courtIssuesOrder { claimAttachable := true, probableValidity := true, satisfies485010 := true, amountToSecureCents := 500000 } == false)

-- no irreparable injury (P06 P08): 485.010 not satisfied; deny
#guard (courtIssuesOrder { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 500000 } == false)

-- secured amount stated (P01): order states amount
#guard (securedAmountCents { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 500000 } == 500000)

-- secured amount when denied (P01): no order
#guard (securedAmountCents { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 500000 } == 0)

-- reapply: solely 485.010 (P08 P09): denial solely on 485.010
#guard (mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 500000 } == true)

-- reapply: order issues (P09): order issued
#guard (mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, satisfies485010 := true, amountToSecureCents := 500000 } == false)

-- reapply: also zero amount (P07 P09): not solely 485.010
#guard (mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, affidavitShowsNotExempt := true, amountToSecureCents := 0 } == false)

-- reapply: also no validity (P03 P09): not solely 485.010
#guard (mayReapplyUnderChapter4 { claimAttachable := true, affidavitShowsNotExempt := true, amountToSecureCents := 500000 } == false)

-- reapply: also other purpose (P04 P09): not solely 485.010
#guard (mayReapplyUnderChapter4 { claimAttachable := true, probableValidity := true, soughtForOtherPurpose := true, affidavitShowsNotExempt := true, amountToSecureCents := 500000 } == false)

end CaliforniaLaw.CCP.S485_220

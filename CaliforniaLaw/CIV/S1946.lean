/-!
# Civil Code § 1946

Status: **passed**

## The law

Stats. 2024, Ch. 287, Sec. 1 (SB 611, 2023-24 session). In force from 2025-01-01.

**P01** (a) A hiring of real property, for a term not specified by the parties, is deemed to be renewed as stated in Section 1945, at the end of the term implied by law unless one of the parties gives written notice to the other of that party’s intention to terminate the same, at least as long before the expiration thereof as the term of the hiring itself, not exceeding 30 days; provided, however, that as to tenancies from month to month either of the parties may terminate the same by giving at least 30 days’ written notice thereof at any time and the rent shall be due and payable to and including the date of termination.

**P02** It shall be competent for the parties to provide by an agreement at the time the tenancy is created that a notice of the intention to
terminate the same may be given at any time not less than seven days before the expiration of the term thereof.

**P03** The notice herein required shall be given in the manner prescribed in Section 1162 of the Code of Civil Procedure or by sending a copy by certified or registered mail addressed to the other party.

**P04** In addition, the lessee may give the notice by sending a copy by certified or registered mail addressed to the agent of the lessor to whom the lessee has paid the rent for the month prior to the date of the notice or by delivering a copy to the agent personally.

**P05** The notice given by the lessor shall also contain, in substantially the same form, the following:
“State law permits former tenants to reclaim abandoned personal property left at the former address of the tenant, subject to certain conditions.

**P06** You may or may not
be able to reclaim property without incurring additional costs, depending on the cost of storing the property and the length of time before it is reclaimed.

**P07** In general, these costs will be lower the sooner you contact your former landlord after being notified that property belonging to you was left behind after you moved out.”

**P08** (b) A landlord or its agent shall not charge a tenant a fee for serving, posting, or otherwise delivering any notice, as described in this section.
-/

/-!
## Choices made where the text is open

- Does the seven-day agreement (P02) apply to month-to-month tenancies, where P01 sets 30 days "at any time"? P02 speaks of "the expiration of the term". I applied it to both and never raise the minimum above the normal one.
- If the parties did specify a term (termNotSpecified false), this section sets no minimum; I return 0.
- A weekly or shorter implied term (under 7 days) with a seven-day agreement: I keep the shorter number rather than raise it to 7.
- P05-P07: "substantially the same form" of the abandoned-property statement is taken as the header flag; I do not check the wording.
- The lessee's mail to the agent requires that the agent be the one the lessee paid last month's rent to; the header folds this into the delivery type.
- Whether the P05 statement is needed for lessor notices on month-to-month and fixed-period hirings alike: P05 says "the notice given by the lessor", so I require it for all lessor notices.
- "Written notice" (P01) is a notice in writing; electronic forms are not modelled.
- P08 forbids any fee, so the maximum is 0 regardless of the fee charged.
- Month-to-month tenancy with a P02 seven-day agreement: whether the agreement lowers the 30-day month-to-month notice.
- Seven-day agreement where the implied term is shorter than seven days.
-/

/-!
## Points a checker marked as unclear or missing

- the code applies the P02 seven-day agreement to month-to-month tenancies as well, which overrides the 30-day proviso. P02 is general ('the parties ... the tenancy'), so this is a fair reading.
- with an agreement and an implied term under 7 days, the code keeps the shorter term (for example 3 days). P02 only permits a reduction to 7 days, so not raising the requirement is fair.
- the P02 requirement that the agreement be made 'at the time the tenancy is created' is folded into agreedSevenDayNotice.
- the P01 rule that rent is due through the termination date is not modeled.
-/

namespace CaliforniaLaw.CIV.S1946

/-- How a notice was delivered (P03-P04). -/
inductive Delivery where
  /-- In the manner prescribed in CCP Section 1162. -/
  | ccp1162Manner
  /-- Copy sent by certified or registered mail addressed to the other party. -/
  | certifiedMailToParty
  /-- Copy sent by certified or registered mail to the lessor's agent to whom the lessee paid last month's rent (lessee notices only). -/
  | certifiedMailToAgent
  /-- Copy delivered personally to that agent (lessee notices only). -/
  | personalToAgent
  /-- Any other way. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one notice to terminate a hiring of real property (CIV 1946). -/
structure Case where
  /-- P01: the parties did not specify a term for the hiring. -/
  termNotSpecified : Bool := true
  /-- P01: the tenancy is month to month. -/
  isMonthToMonth : Bool := false
  /-- P01: length in days of the term implied by law (for non-month-to-month hirings). -/
  impliedTermDays : Nat := 30
  /-- P02: the parties agreed, when the tenancy was created, that notice may be given not less than seven days before the term expires. -/
  agreedSevenDayNotice : Bool := false
  /-- P01: the notice is in writing. -/
  noticeInWriting : Bool := true
  /-- P01-P05: the notice is given by the lessor (true) or the lessee (false). -/
  givenByLessor : Bool := false
  /-- P03-P04: how the notice was delivered. -/
  delivery : Delivery := Delivery.ccp1162Manner
  /-- P05: the lessor's notice contains, in substantially the same form, the abandoned-property statement. -/
  containsAbandonedPropertyStatement : Bool := false
  /-- P08: fee in cents charged to the tenant for serving, posting or delivering the notice. -/
  feeChargedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum days of written notice needed to terminate: 30 for month to month; otherwise the implied term length capped at 30 (P01); an agreement under P02 lowers it to 7. Applies when no term was specified. Does NOT cover other sections' longer notices. -/
-- "A hiring of real property, for a term not specified by the parties, is deemed to be renewed ... unless one of the
-- parties gives written notice ... at least as long before the expiration thereof as the term of the hiring itself, not
-- exceeding 30 days; provided, however, that as to tenancies from month to month either of the parties may terminate
-- the same by giving at least 30 days' written notice ..."
-- "It shall be competent for the parties to provide by an agreement at the time the tenancy is created that a notice of
-- the intention to terminate the same may be given at any time not less than seven days before the expiration of the term thereof."
-- Reading: the agreement lowers the minimum to 7 (never raises it) and I apply it to month-to-month too. If a term was
-- specified, this section sets no minimum (0). See the open points above.
def minNoticeDays (c : Case) : Nat :=
  if !c.termNotSpecified then 0
  else
    let normal := if c.isMonthToMonth then 30 else min c.impliedTermDays 30
    if c.agreedSevenDayNotice then min normal 7 else normal

/-- Whether the notice is validly delivered under P03-P04 (written; method allowed for the sender; agent methods only for lessee) and, for a lessor, contains the P05 statement. -/
-- "The notice herein required shall be given in the manner prescribed in Section 1162 of the Code of Civil Procedure or
-- by sending a copy by certified or registered mail addressed to the other party. In addition, the lessee may give the
-- notice by sending a copy by certified or registered mail addressed to the agent of the lessor to whom the lessee has
-- paid the rent for the month prior to the date of the notice or by delivering a copy to the agent personally."
-- "The notice given by the lessor shall also contain, in substantially the same form, the following: ..."
def deliveryAllowed (c : Case) : Bool :=
  match c.delivery with
  | Delivery.ccp1162Manner => true
  | Delivery.certifiedMailToParty => true
  | Delivery.certifiedMailToAgent => !c.givenByLessor
  | Delivery.personalToAgent => !c.givenByLessor
  | Delivery.other => false

def noticeIsProper (c : Case) : Bool :=
  c.noticeInWriting && deliveryAllowed c && (!c.givenByLessor || c.containsAbandonedPropertyStatement)

/-- Largest fee in cents a landlord may charge for serving, posting or delivering the notice (P08). -/
-- "A landlord or its agent shall not charge a tenant a fee for serving, posting, or otherwise delivering any notice,
-- as described in this section."
def maxAllowedFeeCents (c : Case) : Nat := 0

#guard minNoticeDays { isMonthToMonth := true } = 30
#guard minNoticeDays { isMonthToMonth := true, impliedTermDays := 7 } = 30
#guard minNoticeDays { impliedTermDays := 365 } = 30
#guard minNoticeDays { impliedTermDays := 31 } = 30
#guard minNoticeDays { impliedTermDays := 30 } = 30
#guard minNoticeDays { impliedTermDays := 29 } = 29
#guard minNoticeDays { impliedTermDays := 7 } = 7
#guard minNoticeDays { impliedTermDays := 3 } = 3
#guard minNoticeDays { impliedTermDays := 365, agreedSevenDayNotice := true } = 7
#guard minNoticeDays { impliedTermDays := 3, agreedSevenDayNotice := true } = 3
#guard minNoticeDays { isMonthToMonth := true, agreedSevenDayNotice := true } = 7
#guard minNoticeDays { termNotSpecified := false } = 0
#guard noticeIsProper {} = true
#guard noticeIsProper { noticeInWriting := false } = false
#guard noticeIsProper { delivery := Delivery.other } = false
#guard noticeIsProper { delivery := Delivery.certifiedMailToAgent } = true
#guard noticeIsProper { delivery := Delivery.personalToAgent } = true
#guard noticeIsProper { givenByLessor := true } = false
#guard noticeIsProper { givenByLessor := true, containsAbandonedPropertyStatement := true } = true
#guard noticeIsProper { givenByLessor := true, containsAbandonedPropertyStatement := true, delivery := Delivery.certifiedMailToAgent } = false
#guard noticeIsProper { givenByLessor := true, containsAbandonedPropertyStatement := true, delivery := Delivery.certifiedMailToParty } = true
#guard maxAllowedFeeCents {} = 0
#guard maxAllowedFeeCents { feeChargedCents := 500 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- month to month (P01): at least 30 days for month to month
#guard (minNoticeDays {isMonthToMonth := true} == 30)

-- implied term 7 days (P01): as long as the term itself
#guard (minNoticeDays {impliedTermDays := 7} == 7)

-- implied term 29 days (P01): term under cap
#guard (minNoticeDays {impliedTermDays := 29} == 29)

-- implied term 30 days (P01): at cap
#guard (minNoticeDays {impliedTermDays := 30} == 30)

-- implied term 31 days (P01): not exceeding 30
#guard (minNoticeDays {impliedTermDays := 31} == 30)

-- implied term 365 days (P01): capped at 30
#guard (minNoticeDays {impliedTermDays := 365} == 30)

-- agreed seven day notice (P02): agreement allows not less than seven days
#guard (minNoticeDays {impliedTermDays := 30, agreedSevenDayNotice := true} == 7)

-- lessee notice by CCP 1162 (P03): allowed method
#guard (noticeIsProper {givenByLessor := false, delivery := Delivery.ccp1162Manner} == true)

-- lessee notice by certified mail to agent (P04): lessee may mail to agent
#guard (noticeIsProper {givenByLessor := false, delivery := Delivery.certifiedMailToAgent} == true)

-- lessee personal delivery to agent (P04): lessee may deliver to agent personally
#guard (noticeIsProper {givenByLessor := false, delivery := Delivery.personalToAgent} == true)

-- lessor using agent method (P03 P04): agent method only for lessee
#guard (noticeIsProper {givenByLessor := true, delivery := Delivery.certifiedMailToAgent, containsAbandonedPropertyStatement := true} == false)

-- lessor certified mail with statement (P03 P05): allowed method and statement included
#guard (noticeIsProper {givenByLessor := true, delivery := Delivery.certifiedMailToParty, containsAbandonedPropertyStatement := true} == true)

-- lessor without statement (P05): lessor notice must contain statement
#guard (noticeIsProper {givenByLessor := true, delivery := Delivery.ccp1162Manner, containsAbandonedPropertyStatement := false} == false)

-- lessee without statement (P05): statement required only of lessor
#guard (noticeIsProper {givenByLessor := false, delivery := Delivery.certifiedMailToParty, containsAbandonedPropertyStatement := false} == true)

-- not in writing (P01): written notice required
#guard (noticeIsProper {noticeInWriting := false, givenByLessor := false, delivery := Delivery.ccp1162Manner} == false)

-- other delivery (P03): not a prescribed method
#guard (noticeIsProper {givenByLessor := false, delivery := Delivery.other} == false)

-- no fee allowed (P08): landlord shall not charge a fee
#guard (maxAllowedFeeCents {givenByLessor := true, feeChargedCents := 500} == 0)

-- no fee allowed, lessee notice (P08): landlord shall not charge a fee for any notice
#guard (maxAllowedFeeCents {givenByLessor := false} == 0)

end CaliforniaLaw.CIV.S1946

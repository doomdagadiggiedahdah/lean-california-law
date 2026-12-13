/-!
# Labor Code § 889

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Notwithstanding any other provision of law to the contrary, Sections 887 and 888 are declaratory of, and do not alter or amend, existing California law and shall apply to any and all actions pending on, or commenced after, October 25, 2017, alleging a violation of Section 11090 of Title 8 of the California Code of Regulations (Industrial Welfare Commission (IWC) Order No. 9-2001) or any amended, successor, or replacement law, regulation, or IWC order.
-/

/-!
## Choices made where the text is open

- "alleging a violation of Section 11090..." could modify only "commenced after" actions or both; I applied it to both.
- Actions commenced exactly on October 25, 2017 are treated as covered (per header note).
-/

/-!
## Points a checker marked as unclear or missing

- the code treats an action commenced on 2017-10-25 as covered, because it is pending on that date. This is consistent with 'pending on, or commenced after'.
- the code reads 'alleging a violation ...' as limiting both pending and later-commenced actions. This is the natural reading.
-/

namespace CaliforniaLaw.LAB.S889

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a lawsuit. -/
structure Case where
  /-- Date the action was commenced. Source: P01. -/
  commencedOn : Date := {}
  /-- The action was pending (not finally concluded) on October 25, 2017. Source: P01. -/
  pendingOnCutoff : Bool := false
  /-- The action alleges a violation of Section 11090 of Title 8 CCR (IWC Order 9-2001) or an amended, successor or replacement law, regulation or IWC order. Source: P01. -/
  allegesSection11090OrSuccessor : Bool := false
  deriving DecidableEq, Repr

/-- Helper: date is on or after October 25, 2017 (an action commenced on the cutoff counts as pending). -/
def onOrAfterCutoff (d : Date) : Bool :=
  decide (d.year > 2017 ∨ (d.year = 2017 ∧ (d.month > 10 ∨ (d.month = 10 ∧ d.day ≥ 25))))

/-- True if Sections 887 and 888 apply to the action: it alleges the described violation and was pending on, or commenced after, October 25, 2017 (an action commenced on that date counts as pending). Does NOT cover what Sections 887/888 provide.
"shall apply to any and all actions pending on, or commenced after, October 25, 2017, alleging a violation of Section 11090 ..."
Reading: "alleging ..." limits both pending and commenced-after actions. -/
def sections887And888Apply (c : Case) : Bool :=
  c.allegesSection11090OrSuccessor && (c.pendingOnCutoff || onOrAfterCutoff c.commencedOn)

#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2017, month := 10, day := 25 } } == true
#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2017, month := 10, day := 24 } } == false
#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2017, month := 10, day := 26 } } == true
#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2010, month := 1, day := 1 }, pendingOnCutoff := true } == true
#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2010, month := 1, day := 1 } } == false
#guard sections887And888Apply { allegesSection11090OrSuccessor := false, commencedOn := { year := 2019, month := 1, day := 1 } } == false
#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2017, month := 11, day := 1 } } == true
#guard sections887And888Apply { allegesSection11090OrSuccessor := true, commencedOn := { year := 2018, month := 1, day := 1 } } == true
#guard sections887And888Apply { allegesSection11090OrSuccessor := false, pendingOnCutoff := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commenced day after cutoff (P01): commenced after Oct 25 2017
#guard (sections887And888Apply { commencedOn := { year := 2017, month := 10, day := 26 }, allegesSection11090OrSuccessor := true } == true)

-- commenced on cutoff (P01): pending on Oct 25 2017
#guard (sections887And888Apply { commencedOn := { year := 2017, month := 10, day := 25 }, allegesSection11090OrSuccessor := true } == true)

-- commenced day before cutoff, not pending (P01): neither pending on nor commenced after
#guard (sections887And888Apply { commencedOn := { year := 2017, month := 10, day := 24 }, allegesSection11090OrSuccessor := true } == false)

-- commenced before, pending (P01): pending on Oct 25 2017
#guard (sections887And888Apply { commencedOn := { year := 2016, month := 3, day := 1 }, pendingOnCutoff := true, allegesSection11090OrSuccessor := true } == true)

-- commenced later year (P01): after cutoff
#guard (sections887And888Apply { commencedOn := { year := 2018, month := 1, day := 1 }, allegesSection11090OrSuccessor := true } == true)

-- commenced next month early day (P01): Nov 1 2017 after cutoff
#guard (sections887And888Apply { commencedOn := { year := 2017, month := 11, day := 1 }, allegesSection11090OrSuccessor := true } == true)

-- commenced Dec 31 2017 (P01): after cutoff
#guard (sections887And888Apply { commencedOn := { year := 2017, month := 12, day := 31 }, allegesSection11090OrSuccessor := true } == true)

-- commenced earlier month late day (P01): before cutoff, not pending
#guard (sections887And888Apply { commencedOn := { year := 2017, month := 9, day := 30 }, allegesSection11090OrSuccessor := true } == false)

-- commenced earlier year late date (P01): before cutoff, not pending
#guard (sections887And888Apply { commencedOn := { year := 2016, month := 12, day := 31 }, allegesSection11090OrSuccessor := true } == false)

-- after cutoff but no allegation (P01): must allege 11090 violation
#guard (sections887And888Apply { commencedOn := { year := 2019, month := 5, day := 5 }, allegesSection11090OrSuccessor := false } == false)

-- pending but no allegation (P01): must allege 11090 violation
#guard (sections887And888Apply { commencedOn := { year := 2015, month := 1, day := 1 }, pendingOnCutoff := true, allegesSection11090OrSuccessor := false } == false)

-- commenced after and pending flag (P01): commenced after cutoff
#guard (sections887And888Apply { commencedOn := { year := 2020, month := 6, day := 15 }, pendingOnCutoff := false, allegesSection11090OrSuccessor := true } == true)

-- commenced before effective date of initiative but after cutoff (P01): cutoff is Oct 25 2017, not effective date
#guard (sections887And888Apply { commencedOn := { year := 2018, month := 12, day := 1 }, allegesSection11090OrSuccessor := true } == true)

-- nothing alleged default (P01): no allegation, year 0
#guard (sections887And888Apply {} == false)

end CaliforniaLaw.LAB.S889

/-!
# Civil Code § 1738.16

Status: **passed**

## The law

Stats. 1990, Ch. 964, Sec. 1 (AB 3456, 1989-90 session). In force from 1991-01-01.

**P01** In a civil action brought by the sales representative pursuant to this chapter, the prevailing party shall be entitled to reasonable attorney’s fees and costs in addition to any other recovery.
-/

/-!
## Choices made where the text is open

- "The prevailing party" is not defined. It could mean either side (the text does not limit it to the rep), or it could be read only in the rep's favor. I let either side be entitled, as the header allows.
- Who counts as prevailing (partial wins, settlements, dismissals) is for the court. I take it as the header's fact.
- Whether fees are owed by the losing side or can be recovered by a prevailing defendant on the same terms is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say who prevails when the result is mixed. The code's 'neither' case gives no fees, which is a fair way to handle it.
-/

namespace CaliforniaLaw.CIV.S1738_16

/-- Who prevailed in the action. -/
inductive Prevailing where
  /-- The sales representative prevailed (P01). -/
  | salesRep
  /-- The other party (the principal) prevailed (P01). -/
  | otherParty
  /-- No party prevailed (for example, undecided). -/
  | neither
  deriving DecidableEq, Repr

/-- Who is entitled to fees. -/
inductive FeeEntitlement where
  /-- The sales representative is entitled to fees and costs. -/
  | salesRep
  /-- The other party is entitled to fees and costs. -/
  | otherParty
  /-- Nobody is entitled under this section. -/
  | nobody
  deriving DecidableEq, Repr

/-- Facts about the action. -/
structure Case where
  /-- The action is a civil action brought by the sales representative pursuant to this chapter (P01). -/
  civilActionByRepUnderChapter : Bool := false
  /-- Who is the prevailing party (P01). -/
  prevailing : Prevailing := Prevailing.neither
  deriving DecidableEq, Repr

/-- Who is entitled to reasonable attorney's fees and costs under this section. Does NOT give the amount (reasonableness is for the court) and does not cover other recovery. -/
/- "In a civil action brought by the sales representative pursuant to this chapter, the
   prevailing party shall be entitled to reasonable attorney's fees and costs in addition
   to any other recovery."
   Plainest reading: whichever side prevails (rep or other party) is entitled; no one if
   no party prevailed or the action is not a rep's action under this chapter. -/
def feeEntitlement (c : Case) : FeeEntitlement :=
  if c.civilActionByRepUnderChapter then
    match c.prevailing with
    | Prevailing.salesRep => FeeEntitlement.salesRep
    | Prevailing.otherParty => FeeEntitlement.otherParty
    | Prevailing.neither => FeeEntitlement.nobody
  else FeeEntitlement.nobody

#guard feeEntitlement { civilActionByRepUnderChapter := true, prevailing := Prevailing.salesRep } == FeeEntitlement.salesRep
#guard feeEntitlement { civilActionByRepUnderChapter := true, prevailing := Prevailing.otherParty } == FeeEntitlement.otherParty
#guard feeEntitlement { civilActionByRepUnderChapter := true, prevailing := Prevailing.neither } == FeeEntitlement.nobody
#guard feeEntitlement { civilActionByRepUnderChapter := false, prevailing := Prevailing.salesRep } == FeeEntitlement.nobody
#guard feeEntitlement { civilActionByRepUnderChapter := false, prevailing := Prevailing.otherParty } == FeeEntitlement.nobody
#guard feeEntitlement { civilActionByRepUnderChapter := false, prevailing := Prevailing.neither } == FeeEntitlement.nobody
#guard feeEntitlement { } == FeeEntitlement.nobody
#guard feeEntitlement { civilActionByRepUnderChapter := true } == FeeEntitlement.nobody

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rep sues, rep prevails (P01): prevailing party entitled
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.salesRep} == FeeEntitlement.salesRep)

-- rep sues, other party prevails (P01): prevailing party, whoever it is, entitled
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.otherParty} == FeeEntitlement.otherParty)

-- rep sues, nobody prevails (P01): no prevailing party
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.neither} == FeeEntitlement.nobody)

-- not rep action, rep prevails (P01): only actions brought by rep under chapter
#guard (feeEntitlement {civilActionByRepUnderChapter := false, prevailing := Prevailing.salesRep} == FeeEntitlement.nobody)

-- not rep action, other prevails (P01): only actions brought by rep under chapter
#guard (feeEntitlement {civilActionByRepUnderChapter := false, prevailing := Prevailing.otherParty} == FeeEntitlement.nobody)

-- not rep action, neither (P01): section does not apply
#guard (feeEntitlement {civilActionByRepUnderChapter := false, prevailing := Prevailing.neither} == FeeEntitlement.nobody)

-- defaults (P01): not a qualifying action
#guard (feeEntitlement {} == FeeEntitlement.nobody)

-- rep prevails, other not entitled (P01): only the prevailing party
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.salesRep} != FeeEntitlement.otherParty)

-- other prevails, rep not entitled (P01): only the prevailing party
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.otherParty} != FeeEntitlement.salesRep)

-- rep prevails, someone entitled (P01): prevailing party shall be entitled
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.salesRep} != FeeEntitlement.nobody)

-- other prevails, someone entitled (P01): prevailing party shall be entitled
#guard (feeEntitlement {civilActionByRepUnderChapter := true, prevailing := Prevailing.otherParty} != FeeEntitlement.nobody)

-- not rep action, rep not entitled (decide) (P01): section does not apply
#guard (decide (feeEntitlement {civilActionByRepUnderChapter := false, prevailing := Prevailing.salesRep} = FeeEntitlement.nobody))

end CaliforniaLaw.CIV.S1738_16

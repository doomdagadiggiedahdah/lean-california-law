/-!
# Civil Code § 1738.14

Status: **passed**

## The law

Stats. 1990, Ch. 964, Sec. 1 (AB 3456, 1989-90 session). In force from 1991-01-01.

**P01** A manufacturer, jobber, or distributor who is not a resident of this state, and who enters into a contract regulated by this chapter is deemed to be doing business in this state for purposes of personal jurisdiction.
-/

namespace CaliforniaLaw.CIV.S1738_14

/-- Kind of business party (P01). -/
inductive PartyKind where
  /-- A manufacturer. -/
  | manufacturer
  /-- A jobber. -/
  | jobber
  /-- A distributor. -/
  | distributor
  /-- Any other party. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a party to a contract (CIV 1738.14). -/
structure Case where
  /-- Kind of party (P01). -/
  party : PartyKind := PartyKind.other
  /-- The party is a resident of California (P01). -/
  resident : Bool := false
  /-- The party entered into a contract regulated by this chapter (P01). -/
  regulatedContract : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the party is a manufacturer, jobber or distributor. -/
def isCoveredKind (p : PartyKind) : Bool :=
  match p with
  | PartyKind.manufacturer => true
  | PartyKind.jobber => true
  | PartyKind.distributor => true
  | PartyKind.other => false

/-- Whether the party is deemed to be doing business in California for personal jurisdiction (true = deemed). Does not cover other grounds of jurisdiction. -/
-- "A manufacturer, jobber, or distributor who is not a resident of this state, and who enters into a
-- contract regulated by this chapter is deemed to be doing business in this state for purposes of
-- personal jurisdiction."
def deemedDoingBusiness (c : Case) : Bool :=
  isCoveredKind c.party && !c.resident && c.regulatedContract

#guard deemedDoingBusiness { party := PartyKind.manufacturer, regulatedContract := true } = true
#guard deemedDoingBusiness { party := PartyKind.jobber, regulatedContract := true } = true
#guard deemedDoingBusiness { party := PartyKind.distributor, regulatedContract := true } = true
#guard deemedDoingBusiness { party := PartyKind.other, regulatedContract := true } = false
#guard deemedDoingBusiness { party := PartyKind.manufacturer, resident := true, regulatedContract := true } = false
#guard deemedDoingBusiness { party := PartyKind.manufacturer, regulatedContract := false } = false
#guard deemedDoingBusiness {} = false
#guard deemedDoingBusiness { party := PartyKind.distributor, resident := true, regulatedContract := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nonresident manufacturer with regulated contract (P01): all elements met
#guard (deemedDoingBusiness {party := PartyKind.manufacturer, resident := false, regulatedContract := true} == true)

-- nonresident jobber with regulated contract (P01): jobber is listed
#guard (deemedDoingBusiness {party := PartyKind.jobber, resident := false, regulatedContract := true} == true)

-- nonresident distributor with regulated contract (P01): distributor is listed
#guard (deemedDoingBusiness {party := PartyKind.distributor, resident := false, regulatedContract := true} == true)

-- nonresident other party with regulated contract (P01): only manufacturer, jobber, distributor are covered
#guard (deemedDoingBusiness {party := PartyKind.other, resident := false, regulatedContract := true} == false)

-- resident manufacturer with regulated contract (P01): section applies only to non-residents
#guard (deemedDoingBusiness {party := PartyKind.manufacturer, resident := true, regulatedContract := true} == false)

-- resident distributor with regulated contract (P01): section applies only to non-residents
#guard (deemedDoingBusiness {party := PartyKind.distributor, resident := true, regulatedContract := true} == false)

-- nonresident manufacturer no regulated contract (P01): must enter into a contract regulated by this chapter
#guard (deemedDoingBusiness {party := PartyKind.manufacturer, resident := false, regulatedContract := false} == false)

-- nonresident jobber no regulated contract (P01): no regulated contract
#guard (deemedDoingBusiness {party := PartyKind.jobber, resident := false, regulatedContract := false} == false)

-- resident jobber no contract (P01): two elements missing
#guard (deemedDoingBusiness {party := PartyKind.jobber, resident := true, regulatedContract := false} == false)

-- default case (P01): other party, no contract
#guard (deemedDoingBusiness {} == false)

-- other party resident with contract (P01): not a listed party and resident
#guard (deemedDoingBusiness {party := PartyKind.other, resident := true, regulatedContract := true} == false)

-- other party nonresident no contract (P01): no element of the listed kinds met
#guard (deemedDoingBusiness {party := PartyKind.other, resident := false, regulatedContract := false} == false)

end CaliforniaLaw.CIV.S1738_14

/-!
# Civil Code § 1952.6

Status: **passed**

## The law

Stats. 1989, Ch. 613, Sec. 1 (AB 1866, 1989-90 session). In force from 1990-01-01.

**P01** (a) Sections 1951 to 1952.2, inclusive, shall not apply to any lease or agreement for a lease of real property between any public entity and any nonprofit corporation whose title or interest in the property is subject to reversion to or vesting in a public entity and which issues bonds or other evidences of indebtedness, the interest on which is exempt from federal income taxes for the purpose of acquiring, constructing, or improving the property or a building or other facility thereon, or between any public entity and any other public entity, unless the lease or the agreement shall
specifically provide that Sections 1951 to 1952.2, inclusive, or any portions thereof, are applicable to the lease or the agreement.

**P02** (b) Except as provided in subdivision (a), a public entity lessee in a contract for a capital lease of real property involving the payment of rents of one million dollars ($1,000,000) or more may elect to waive any of the remedies for a breach of the lease provided in Sections 1951 to 1952.2, inclusive, and contract instead for any other remedy permitted by law.

**P03** As used in this subdivision, “capital lease” refers to a lease entered into for the purpose of acquiring, constructing, or improving the property or a building or other facility thereon.

**P04** (c) As used in this section, “public entity” includes the state, a county, city and county, city, district, public authority, public agency, or any other political subdivision or public
corporation.
-/

/-!
## Choices made where the text is open

- P02 "Except as provided in subdivision (a)": if the lease is in the (a) class but specifically opts in to Sections 1951 to 1952.2, may the public lessee still waive remedies? I treated any lease in the (a) class as outside (b), opt-in or not.
- P01: I read "whose title or interest ... is subject to reversion" and "which issues bonds" as both describing the nonprofit corporation, and both must hold.
- P01: the nonprofit may be on either side of the lease (as the header says); I accepted either side.
- P02: "rents of $1,000,000 or more" is taken as total rents payable over the lease term.
- Whether a public-public (or public/qualifying-nonprofit) lease that specifically makes Sections 1951 to 1952.2 applicable is still "provided in subdivision (a)" for purposes of the waiver under subdivision (b).
- Whether a section number outside 1951 to 1952.2 can be asked about at all.
-/

/-!
## Points a checker marked as unclear or missing

- Under P02 'Except as provided in subdivision (a)', the code denies the (b) waiver for any lease in the (a) class, even one that opts back in to Sections 1951-1952.2. Reading 'except as provided in (a)' as removing (a)-class leases from (b) entirely is a fair reading.
- The nonprofit's bond-issuing purpose is folded into the nonprofitIssuesTaxExemptBonds flag, so the caller must judge it.
-/

namespace CaliforniaLaw.CIV.S1952_6

/-- The kind of party to a real-property lease (P01, P04). -/
inductive PartyKind where
  /-- A public entity: the state, a county, city and county, city, district, public authority, public agency, or other political subdivision or public corporation (P04). -/
  | publicEntity
  /-- A nonprofit corporation (P01). -/
  | nonprofitCorporation
  /-- Any other party. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a lease of real property (Civil Code 1952.6). -/
structure Case where
  /-- Kind of the lessor (P01). -/
  lessor : PartyKind := PartyKind.other
  /-- Kind of the lessee (P01, P02). -/
  lessee : PartyKind := PartyKind.other
  /-- Only if one party is a nonprofit corporation (on either side of the lease): its title or interest in the property is subject to reversion to or vesting in a public entity (P01). -/
  nonprofitInterestReverts : Bool := false
  /-- Only if one party is a nonprofit corporation (on either side): it issues bonds or other evidences of indebtedness whose interest is exempt from federal income tax, for acquiring, constructing, or improving the property or a building or facility on it (P01). -/
  nonprofitIssuesTaxExemptBonds : Bool := false
  /-- The lease or agreement specifically provides that ALL of Sections 1951 to 1952.2 apply (P01). -/
  leaseMakesAllApplicable : Bool := false
  /-- Section numbers (as strings, e.g. "1951.2") that the lease specifically provides apply, when it makes only portions applicable (P01). -/
  leasePortionsMadeApplicable : List String := []
  /-- The one section number (e.g. "1951.2") within 1951 to 1952.2 that `sectionApplies` is asked about. -/
  sectionInQuestion : String := ""
  /-- The lease was entered into for the purpose of acquiring, constructing, or improving the property or a building or facility on it, i.e. a capital lease (P03). -/
  isCapitalLease : Bool := false
  /-- Total rents payable under the lease, in cents (P02). -/
  totalRentsCents : Nat := 0
  deriving DecidableEq, Repr

-- P04: "'public entity' includes the state, a county, ... or any other political subdivision or public corporation."
def isPublic (k : PartyKind) : Bool := k == PartyKind.publicEntity

/-- Helper: the lease is within the class that subdivision (a) takes out of Sections 1951 to 1952.2. -/
-- P01: "between any public entity and any nonprofit corporation whose title or interest ... is subject to reversion ... and which issues bonds ..., or between any public entity and any other public entity"
def excludedByA (c : Case) : Bool :=
  let nonprofitSide :=
    (isPublic c.lessor && c.lessee == PartyKind.nonprofitCorporation) ||
    (isPublic c.lessee && c.lessor == PartyKind.nonprofitCorporation)
  (nonprofitSide && c.nonprofitInterestReverts && c.nonprofitIssuesTaxExemptBonds) ||
    (isPublic c.lessor && isPublic c.lessee)

/-- True if the section named in `sectionInQuestion` (within 1951 to 1952.2) applies to the lease: it applies unless subdivision (a) excludes the lease (public entity with a qualifying nonprofit, or public entity with public entity) and the lease does not specifically make that section (or all sections) applicable (P01). Does NOT cover other conditions on those sections. -/
-- P01: "shall not apply ... unless the lease or the agreement shall specifically provide that Sections 1951 to 1952.2, inclusive, or any portions thereof, are applicable"
def sectionApplies (c : Case) : Bool :=
  !excludedByA c || c.leaseMakesAllApplicable || c.leasePortionsMadeApplicable.contains c.sectionInQuestion

/-- True if a public entity lessee may elect to waive remedies in Sections 1951 to 1952.2 and contract for other remedies under subdivision (b): capital lease, public entity lessee, rents of $1,000,000 or more, and not a lease within the subdivision (a) exclusion. -/
-- P02: "Except as provided in subdivision (a), a public entity lessee in a contract for a capital lease of real property involving the payment of rents of one million dollars ($1,000,000) or more may elect to waive"
-- P03: "'capital lease' refers to a lease entered into for the purpose of acquiring, constructing, or improving the property"
-- Reading: a lease in the subdivision (a) class is out of (b) even if the lease opts in to the sections.
def lesseeMayWaiveRemedies (c : Case) : Bool :=
  isPublic c.lessee && c.isCapitalLease && decide (c.totalRentsCents ≥ 100000000) && !excludedByA c

#guard !sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, sectionInQuestion := "1951.2" }
#guard sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, sectionInQuestion := "1951.2", leasePortionsMadeApplicable := ["1951.2"] }
#guard !sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, sectionInQuestion := "1952", leasePortionsMadeApplicable := ["1951.2"] }
#guard sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, sectionInQuestion := "1952", leaseMakesAllApplicable := true }
#guard !sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951" }
#guard !sectionApplies { lessor := PartyKind.nonprofitCorporation, lessee := PartyKind.publicEntity, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951" }
#guard sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := false, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951" }
#guard sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := false, sectionInQuestion := "1951" }
#guard sectionApplies { sectionInQuestion := "1951" }
#guard sectionApplies { lessor := PartyKind.publicEntity, lessee := PartyKind.other, sectionInQuestion := "1951" }
#guard lesseeMayWaiveRemedies { lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 100000000 }
#guard !lesseeMayWaiveRemedies { lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 99999999 }
#guard !lesseeMayWaiveRemedies { lessee := PartyKind.publicEntity, isCapitalLease := false, totalRentsCents := 200000000 }
#guard !lesseeMayWaiveRemedies { lessee := PartyKind.other, isCapitalLease := true, totalRentsCents := 200000000 }
#guard !lesseeMayWaiveRemedies { lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 200000000 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private parties, sections apply (P01): no public entity, no exclusion
#guard (sectionApplies {lessor := PartyKind.other, lessee := PartyKind.other, sectionInQuestion := "1951.2"} == true)

-- public lessor, qualifying nonprofit lessee (P01): excluded lease, no opt-in
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951.2"} == false)

-- nonprofit reverts but no bonds (P01): nonprofit must both revert and issue bonds
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := false, sectionInQuestion := "1951.2"} == true)

-- nonprofit bonds but no reversion (P01): nonprofit must both revert and issue bonds
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := false, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951.2"} == true)

-- qualifying nonprofit lessor, public lessee (P01): lease between public entity and qualifying nonprofit either way
#guard (sectionApplies {lessor := PartyKind.nonprofitCorporation, lessee := PartyKind.publicEntity, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951.4"} == false)

-- public with public (P01 P04): public entity with public entity excluded
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, sectionInQuestion := "1951.2"} == false)

-- public with public, all made applicable (P01): lease specifically provides sections apply
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, leaseMakesAllApplicable := true, sectionInQuestion := "1951.2"} == true)

-- public with public, this portion made applicable (P01): portion specifically made applicable
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, leasePortionsMadeApplicable := ["1951.2"], sectionInQuestion := "1951.2"} == true)

-- public with public, other portion made applicable (P01): only 1951.2 opted in
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, leasePortionsMadeApplicable := ["1951.2"], sectionInQuestion := "1951.4"} == false)

-- nonprofit with nonprofit (P01): no public entity party
#guard (sectionApplies {lessor := PartyKind.nonprofitCorporation, lessee := PartyKind.nonprofitCorporation, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := true, sectionInQuestion := "1951.2"} == true)

-- public with other party (P01): other party is neither nonprofit nor public
#guard (sectionApplies {lessor := PartyKind.publicEntity, lessee := PartyKind.other, sectionInQuestion := "1951.2"} == true)

-- waive at exactly $1,000,000 (P02 P03): one million or more
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.other, lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 100000000} == true)

-- waive one cent under (P02): below one million
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.other, lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 99999999} == false)

-- waive one cent over (P02): over one million
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.other, lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 100000001} == true)

-- waive not capital lease (P02 P03): must be a capital lease
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.other, lessee := PartyKind.publicEntity, isCapitalLease := false, totalRentsCents := 200000000} == false)

-- waive lessee not public (P02): only public entity lessee
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.publicEntity, lessee := PartyKind.other, isCapitalLease := true, totalRentsCents := 200000000} == false)

-- waive public-public excluded (P01 P02): except as provided in (a)
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.publicEntity, lessee := PartyKind.publicEntity, isCapitalLease := true, totalRentsCents := 200000000} == false)

-- waive qualifying nonprofit lessor excluded (P01 P02): except as provided in (a)
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.nonprofitCorporation, lessee := PartyKind.publicEntity, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := true, isCapitalLease := true, totalRentsCents := 200000000} == false)

-- waive non-qualifying nonprofit lessor (P01 P02): nonprofit lacks bonds, not excluded
#guard (lesseeMayWaiveRemedies {lessor := PartyKind.nonprofitCorporation, lessee := PartyKind.publicEntity, nonprofitInterestReverts := true, nonprofitIssuesTaxExemptBonds := false, isCapitalLease := true, totalRentsCents := 200000000} == true)

end CaliforniaLaw.CIV.S1952_6

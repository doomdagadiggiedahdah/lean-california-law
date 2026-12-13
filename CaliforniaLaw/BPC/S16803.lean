/-!
# Business and Professions Code § 16803

Status: **passed**

## The law

Stats. 1953, Ch. 67. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** Any person who, directly or indirectly, is a party to any combination, conspiracy, or association, which attempts, directly or indirectly, to prevent any other person from freely selling livestock at any market in this State for such persons as see fit to engage his services, or who endeavors to compel, directly or indirectly, any person to charge not less than a fixed minimum sum for services in the sale of livestock, or who, in any way, hinders or prevents any person from lawfully selling livestock for another for such rate of commission as may be agreed upon is guilty of a misdemeanor, and subject to the penalties prescribed in this chapter.
-/

/-!
## Choices made where the text is open

- The two later clauses ("or who endeavors to compel", "or who ... hinders") are read as standing alone, not requiring a combination; the long single sentence could be read otherwise.
- "for such persons as see fit to engage his services" is unclear (whose services, who sees fit); folded into the header fact.
- "subject to the penalties prescribed in this chapter" is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the requirements that the market be 'in this State' and that the selling be 'lawful' are built into the descriptions of the Bool fields, not into separate facts. That is acceptable.
-/

namespace CaliforniaLaw.BPC.S16803

/-- Facts about a person's conduct concerning livestock sales (Business and Professions Code 16803). -/
structure Case where
  /-- True if the person, directly or indirectly, is a party to a combination, conspiracy or association (P01). -/
  partyToCombination : Bool := false
  /-- True if that combination attempts, directly or indirectly, to prevent any other person from freely selling livestock at any market in this State for those who wish to engage that person's services (P01). -/
  combinationPreventsFreeSelling : Bool := false
  /-- True if the person endeavors, directly or indirectly, to compel any person to charge not less than a fixed minimum sum for services in selling livestock (P01). -/
  endeavorsToCompelMinimumCharge : Bool := false
  /-- True if the person in any way hinders or prevents any person from lawfully selling livestock for another at an agreed commission rate (P01). -/
  hindersLawfulSale : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is guilty of a misdemeanor under this section (P01). Does not cover the penalties. -/
-- "Any person who ... is a party to any combination, conspiracy, or association, which attempts ...
-- to prevent any other person from freely selling livestock ..., or who endeavors to compel ... any
-- person to charge not less than a fixed minimum sum ..., or who, in any way, hinders or prevents any
-- person from lawfully selling livestock for another ... is guilty of a misdemeanor"
-- Reading: three alternatives joined by "or"; only the first needs a combination.
def guiltyOfMisdemeanor (c : Case) : Bool :=
  (c.partyToCombination && c.combinationPreventsFreeSelling) ||
  c.endeavorsToCompelMinimumCharge || c.hindersLawfulSale

#guard guiltyOfMisdemeanor {} == false
#guard guiltyOfMisdemeanor { partyToCombination := true, combinationPreventsFreeSelling := true } == true
#guard guiltyOfMisdemeanor { partyToCombination := true } == false
#guard guiltyOfMisdemeanor { combinationPreventsFreeSelling := true } == false
#guard guiltyOfMisdemeanor { endeavorsToCompelMinimumCharge := true } == true
#guard guiltyOfMisdemeanor { hindersLawfulSale := true } == true
#guard guiltyOfMisdemeanor { partyToCombination := true, endeavorsToCompelMinimumCharge := true } == true
#guard guiltyOfMisdemeanor { combinationPreventsFreeSelling := true, hindersLawfulSale := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no conduct (P01): nothing prohibited
#guard (guiltyOfMisdemeanor {} == false)

-- party to combination that prevents free selling (P01): first clause
#guard (guiltyOfMisdemeanor {partyToCombination := true, combinationPreventsFreeSelling := true} == true)

-- party to harmless combination (P01): combination must attempt to prevent free selling
#guard (guiltyOfMisdemeanor {partyToCombination := true} == false)

-- such combination exists but person not a party (P01): person must be a party
#guard (guiltyOfMisdemeanor {combinationPreventsFreeSelling := true} == false)

-- compels minimum charge (P01): second clause, no combination needed
#guard (guiltyOfMisdemeanor {endeavorsToCompelMinimumCharge := true} == true)

-- hinders lawful sale (P01): third clause
#guard (guiltyOfMisdemeanor {hindersLawfulSale := true} == true)

-- all conduct (P01): any clause suffices
#guard (guiltyOfMisdemeanor {partyToCombination := true, combinationPreventsFreeSelling := true, endeavorsToCompelMinimumCharge := true, hindersLawfulSale := true} == true)

-- party to combination and hinders (P01): third clause
#guard (guiltyOfMisdemeanor {partyToCombination := true, hindersLawfulSale := true} == true)

-- party to harmless combination, compels minimum (P01): second clause
#guard (guiltyOfMisdemeanor {partyToCombination := true, endeavorsToCompelMinimumCharge := true} == true)

-- non-party, preventing combination, hinders (P01): third clause
#guard (guiltyOfMisdemeanor {combinationPreventsFreeSelling := true, hindersLawfulSale := true} == true)

-- compels minimum and hinders (P01): either clause
#guard (guiltyOfMisdemeanor {endeavorsToCompelMinimumCharge := true, hindersLawfulSale := true} == true)

-- non-party, preventing combination, compels minimum (P01): second clause
#guard (guiltyOfMisdemeanor {combinationPreventsFreeSelling := true, endeavorsToCompelMinimumCharge := true} == true)

end CaliforniaLaw.BPC.S16803

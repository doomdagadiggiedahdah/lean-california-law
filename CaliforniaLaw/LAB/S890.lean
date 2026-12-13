/-!
# Labor Code § 890

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** The Legislature may amend this chapter by a statute passed in each house of the Legislature by rollcall vote entered in the journal, four-fifths of the membership concurring, provided that the statute is consistent with, and furthers the purposes of, this chapter.

**P02** No bill seeking to amend this chapter may be passed or become a statute unless the bill has been printed and distributed to the Members of the Legislature, and published on the Internet, in its final form, for at least 12 business days prior to its passage in either house of the Legislature.
-/

/-!
## Choices made where the text is open

- "Four-fifths of the membership concurring" is read as 5*yes >= 4*membership (exactly four-fifths suffices). Confirm.
- "At least 12 business days ... prior to its passage in either house" is read as applying separately to each house, with 12 days exactly being enough.
- Whether the statute "is consistent with, and furthers the purposes of" the chapter is left to a court; it is taken as a single yes/no input.
- A house with membership 0 passes the vote test trivially (default Case); this is not a real situation.
- Membership of zero in a house (degenerate; 0 of 0 meets four-fifths arithmetically).
-/

/-!
## Points a checker marked as unclear or missing

- businessDays bundles three things into one number: printed and distributed to Members, published on the Internet, and in final form. A bill published online but never distributed cannot be described separately.
- consistentAndFurthers merges two required conditions into one Bool. This does not change any answer, because both are required.
-/

namespace CaliforniaLaw.LAB.S890

/-- Facts about a bill to amend this chapter. -/
structure Case where
  /-- Number of members of the first house (membership, not just those present) (P01). -/
  membershipHouse1 : Nat := 0
  /-- Members of the first house voting yes on a rollcall vote (P01). -/
  yesHouse1 : Nat := 0
  /-- Rollcall vote entered in the journal in the first house (P01). -/
  journaledHouse1 : Bool := true
  /-- Business days the bill was printed, distributed and published on the Internet in final
  form before passage in the first house (P02). -/
  businessDaysHouse1 : Nat := 0
  /-- Number of members of the second house (P01). -/
  membershipHouse2 : Nat := 0
  /-- Members of the second house voting yes on a rollcall vote (P01). -/
  yesHouse2 : Nat := 0
  /-- Rollcall vote entered in the journal in the second house (P01). -/
  journaledHouse2 : Bool := true
  /-- Business days the bill was printed, distributed and published on the Internet in final
  form before passage in the second house (P02). -/
  businessDaysHouse2 : Nat := 0
  /-- The statute is consistent with and furthers the purposes of the chapter. Left to a court;
  single yes/no (P01). -/
  consistentAndFurthers : Bool := false
  deriving DecidableEq, Repr

/-- Helper: one house meets the vote, journal and 12-business-day requirements.
"by rollcall vote entered in the journal, four-fifths of the membership concurring" (P01);
"for at least 12 business days prior to its passage in either house" (P02).
Four-fifths: 5 * yes >= 4 * membership (exactly four-fifths counts). -/
def houseOk (membership yes days : Nat) (journaled : Bool) : Bool :=
  journaled && decide (5 * yes ≥ 4 * membership) && decide (days ≥ 12)

/-- True if the bill may validly pass and become a statute amending the chapter (P01-P02).
Does NOT cover other requirements of passing a bill. -/
-- "passed in each house ... four-fifths of the membership concurring, provided that the statute
-- is consistent with, and furthers the purposes of, this chapter." Both houses, and the proviso.
def amendmentValid (c : Case) : Bool :=
  houseOk c.membershipHouse1 c.yesHouse1 c.businessDaysHouse1 c.journaledHouse1 &&
  houseOk c.membershipHouse2 c.yesHouse2 c.businessDaysHouse2 c.journaledHouse2 &&
  c.consistentAndFurthers

#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12,
                                          membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true } == true
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 63, businessDaysHouse1 := 12,
                                          membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true } == false
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 11,
                                          membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true } == false
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12,
                                          membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 11, consistentAndFurthers := true } == false
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12,
                                          membershipHouse2 := 40, yesHouse2 := 31, businessDaysHouse2 := 12, consistentAndFurthers := true } == false
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12,
                                          membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := false } == false
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 80, businessDaysHouse1 := 13, journaledHouse1 := false,
                                          membershipHouse2 := 40, yesHouse2 := 40, businessDaysHouse2 := 13, consistentAndFurthers := true } == false
#guard amendmentValid { membershipHouse1 := 80, yesHouse1 := 80, businessDaysHouse1 := 30,
                                          membershipHouse2 := 40, yesHouse2 := 40, businessDaysHouse2 := 13, consistentAndFurthers := true } == true
#guard amendmentValid {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly four-fifths, 12 days (P01 P02): 64/80 and 32/40 are exactly 4/5; 12 days is at least 12
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == true)

-- house 1 one vote short (P01): 63 < 64
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 63, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- house 1 one vote over (P01): 65 >= 64
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 65, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == true)

-- house 2 one vote short (P01): 31 < 32
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 31, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- house 2 one vote over (P01): 33 >= 32
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 33, businessDaysHouse2 := 12, consistentAndFurthers := true} == true)

-- house 1 11 days (P02): less than 12 business days before passage in that house
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 11, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- house 1 13 days (P02): 13 >= 12
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 13, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 13, consistentAndFurthers := true} == true)

-- house 2 11 days (P02): either house needs 12 days
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 64, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 11, consistentAndFurthers := true} == false)

-- house 1 not journaled (P01): rollcall vote must be entered in journal
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 80, journaledHouse1 := false, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 40, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- house 2 not journaled (P01): journal in each house
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 80, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 40, journaledHouse2 := false, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- not consistent (P01): must be consistent with and further purposes
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 80, businessDaysHouse1 := 20, membershipHouse2 := 40, yesHouse2 := 40, businessDaysHouse2 := 20, consistentAndFurthers := false} == false)

-- odd membership 79, 63 yes (P01): 4/5 of 79 = 63.2; 63 is short
#guard (amendmentValid {membershipHouse1 := 79, yesHouse1 := 63, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- odd membership 79, 64 yes (P01): 64 >= 63.2
#guard (amendmentValid {membershipHouse1 := 79, yesHouse1 := 64, businessDaysHouse1 := 12, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == true)

-- short votes and short days (P01 P02): fails both
#guard (amendmentValid {membershipHouse1 := 80, yesHouse1 := 63, businessDaysHouse1 := 11, membershipHouse2 := 40, yesHouse2 := 32, businessDaysHouse2 := 12, consistentAndFurthers := true} == false)

-- default (P01): not consistent; no days
#guard (amendmentValid {} == false)

end CaliforniaLaw.LAB.S890

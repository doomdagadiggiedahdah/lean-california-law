/-!
# Business and Professions Code § 17532

Status: **passed**

## The law

Stats. 1941, Ch. 63. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is unlawful wilfully or knowingly, with intent to defraud, to sell or exchange, or offer or expose for sale or exchange, coal of a specific name or kind under any other name or description, or as the output of any mine other than the mine of which it is the product.
-/

/-!
## Choices made where the text is open

- P01 "wilfully or knowingly, with intent to defraud": read as (wilfully or knowingly) AND intent to defraud. Another reading would make "with intent to defraud" part of only one limb, or make "wilfully or knowingly" alone enough. A person should confirm.
- P01 "under any other name or description, or as the output of any mine other than...": read as either alternative suffices.
- Section effective date is not exactly known (between 1941-01-01 and 1943-01-01); no date logic used.
-/

/-!
## Points a checker marked as unclear or missing

- reading 'wilfully or knowingly' as a disjunction that must also be joined with intent to defraud, and the two misdescription branches as alternatives, matches the text.
-/

namespace CaliforniaLaw.BPC.S17532

/-- A coal sale or offer. -/
structure Case where
  /-- The goods are coal (P01). -/
  isCoal : Bool := false
  /-- The person sold or exchanged, or offered or exposed for sale or exchange, the coal (P01). -/
  soldOrOffered : Bool := false
  /-- The coal was sold or offered under a name or description other than its specific name or kind (P01). -/
  underOtherNameOrDescription : Bool := false
  /-- The coal was sold or offered as the output of a mine other than the mine that produced it (P01). -/
  asOutputOfOtherMine : Bool := false
  /-- The person acted wilfully or knowingly (P01). -/
  wilfullyOrKnowingly : Bool := false
  /-- The person acted with intent to defraud (P01). -/
  intentToDefraud : Bool := false
  deriving DecidableEq, Repr

/-- True if the act is unlawful under this section (P01). Does NOT cover penalties. -/
-- P01: "It is unlawful wilfully or knowingly, with intent to defraud, to sell or exchange, or offer or expose for sale or exchange, coal of a specific name or kind under any other name or description, or as the output of any mine other than the mine of which it is the product."
-- Reading: (wilfully or knowingly) AND intent to defraud; and (other name OR other mine).
def isUnlawful (c : Case) : Bool :=
  c.isCoal && c.soldOrOffered
  && (c.underOtherNameOrDescription || c.asOutputOfOtherMine)
  && c.wilfullyOrKnowingly && c.intentToDefraud

def base : Case :=
  { isCoal := true, soldOrOffered := true, underOtherNameOrDescription := true
    wilfullyOrKnowingly := true, intentToDefraud := true }

#guard isUnlawful base == true
#guard isUnlawful { base with underOtherNameOrDescription := false, asOutputOfOtherMine := true } == true
#guard isUnlawful { base with underOtherNameOrDescription := false } == false
#guard isUnlawful { base with asOutputOfOtherMine := true } == true
#guard isUnlawful { base with intentToDefraud := false } == false
#guard isUnlawful { base with wilfullyOrKnowingly := false } == false
#guard isUnlawful { base with isCoal := false } == false
#guard isUnlawful { base with soldOrOffered := false } == false
#guard isUnlawful {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sold under other name with intent (P01): all elements
#guard (isUnlawful {isCoal := true, soldOrOffered := true, underOtherNameOrDescription := true, wilfullyOrKnowingly := true, intentToDefraud := true} == true)

-- as output of other mine (P01): alternative misdescription
#guard (isUnlawful {isCoal := true, soldOrOffered := true, asOutputOfOtherMine := true, wilfullyOrKnowingly := true, intentToDefraud := true} == true)

-- both misdescriptions (P01): either suffices
#guard (isUnlawful {isCoal := true, soldOrOffered := true, underOtherNameOrDescription := true, asOutputOfOtherMine := true, wilfullyOrKnowingly := true, intentToDefraud := true} == true)

-- no misdescription (P01): no false name or mine
#guard (isUnlawful {isCoal := true, soldOrOffered := true, wilfullyOrKnowingly := true, intentToDefraud := true} == false)

-- no intent to defraud (P01): intent to defraud required
#guard (isUnlawful {isCoal := true, soldOrOffered := true, underOtherNameOrDescription := true, wilfullyOrKnowingly := true, intentToDefraud := false} == false)

-- not wilful or knowing (P01): wilfully or knowingly required
#guard (isUnlawful {isCoal := true, soldOrOffered := true, underOtherNameOrDescription := true, wilfullyOrKnowingly := false, intentToDefraud := true} == false)

-- not coal (P01): applies to coal
#guard (isUnlawful {isCoal := false, soldOrOffered := true, underOtherNameOrDescription := true, wilfullyOrKnowingly := true, intentToDefraud := true} == false)

-- not sold or offered (P01): needs sale, exchange, offer or exposure
#guard (isUnlawful {isCoal := true, soldOrOffered := false, underOtherNameOrDescription := true, wilfullyOrKnowingly := true, intentToDefraud := true} == false)

-- other mine but no intent (P01): intent to defraud required
#guard (isUnlawful {isCoal := true, soldOrOffered := true, asOutputOfOtherMine := true, wilfullyOrKnowingly := true} == false)

-- other mine not wilful (P01): wilfully or knowingly required
#guard (isUnlawful {isCoal := true, soldOrOffered := true, asOutputOfOtherMine := true, intentToDefraud := true} == false)

-- defaults (P01): nothing
#guard (isUnlawful {} == false)

-- other mine, not coal (P01): applies to coal
#guard (isUnlawful {isCoal := false, soldOrOffered := true, asOutputOfOtherMine := true, wilfullyOrKnowingly := true, intentToDefraud := true} == false)

end CaliforniaLaw.BPC.S17532

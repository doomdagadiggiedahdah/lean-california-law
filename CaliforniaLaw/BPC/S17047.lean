/-!
# Business and Professions Code § 17047

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is unlawful for any manufacturer, wholesaler, distributor, jobber, contractor, broker, retailer, or other vendor, or any agent of any such person, to solicit any violation of this chapter.
-/

/-!
## Choices made where the text is open

- The soliciting is unlawful once a person solicits, whether or not the solicited violation then happens. I read "solicit any violation" that way and model only the solicitation.
-/

namespace CaliforniaLaw.BPC.S17047

/-- Facts about a person accused of soliciting (P01). -/
structure Case where
  /-- The person is a manufacturer, wholesaler, distributor, jobber, contractor, broker, retailer or other vendor, or an agent of such a person (P01). -/
  isVendorOrAgent : Bool := false
  /-- The person solicited a violation of this chapter (P01). -/
  solicitedViolation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person's act is unlawful under P01: 1 yes, 0 no.
It does NOT cover the penalty or what counts as a violation of the chapter. -/
-- "It is unlawful for any manufacturer, wholesaler, distributor, jobber, contractor, broker,
-- retailer, or other vendor, or any agent of any such person, to solicit any violation of this
-- chapter."
def solicitationUnlawful (c : Case) : Nat :=
  if c.isVendorOrAgent && c.solicitedViolation then 1 else 0

#guard solicitationUnlawful { isVendorOrAgent := true, solicitedViolation := true } == 1
#guard solicitationUnlawful { isVendorOrAgent := true, solicitedViolation := false } == 0
#guard solicitationUnlawful { isVendorOrAgent := false, solicitedViolation := true } == 0
#guard solicitationUnlawful { isVendorOrAgent := false, solicitedViolation := false } == 0
#guard solicitationUnlawful {} == 0
#guard solicitationUnlawful { solicitedViolation := true } == 0
#guard solicitationUnlawful { isVendorOrAgent := true } == 0
#guard solicitationUnlawful { isVendorOrAgent := true, solicitedViolation := true } != 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vendor solicits violation (P01): covered person solicits violation
#guard (solicitationUnlawful {isVendorOrAgent := true, solicitedViolation := true} == 1)

-- vendor, no solicitation (P01): no solicitation
#guard (solicitationUnlawful {isVendorOrAgent := true, solicitedViolation := false} == 0)

-- non-vendor solicits (P01): only listed persons or agents
#guard (solicitationUnlawful {isVendorOrAgent := false, solicitedViolation := true} == 0)

-- neither (P01): nothing
#guard (solicitationUnlawful {isVendorOrAgent := false, solicitedViolation := false} == 0)

-- defaults (P01): defaults false
#guard (solicitationUnlawful {} == 0)

-- solicitation only via default vendor false (P01): default not vendor
#guard (solicitationUnlawful {solicitedViolation := true} == 0)

-- vendor only via default (P01): default no solicitation
#guard (solicitationUnlawful {isVendorOrAgent := true} == 0)

-- unlawful compare to lawful (P01): solicitation makes the difference
#guard (solicitationUnlawful {isVendorOrAgent := true, solicitedViolation := true} != solicitationUnlawful {isVendorOrAgent := true})

-- vendor status makes difference (P01): vendor status required
#guard (solicitationUnlawful {isVendorOrAgent := true, solicitedViolation := true} != solicitationUnlawful {solicitedViolation := true})

-- sum of all four combos (P01): only both-true is unlawful
#guard (solicitationUnlawful {} + solicitationUnlawful {isVendorOrAgent := true} + solicitationUnlawful {solicitedViolation := true} + solicitationUnlawful {isVendorOrAgent := true, solicitedViolation := true} == 1)

-- decide form both true (P01): covered person solicits violation
#guard (decide (solicitationUnlawful {isVendorOrAgent := true, solicitedViolation := true} = 1))

-- decide form non-vendor (P01): not covered
#guard (decide (solicitationUnlawful {isVendorOrAgent := false, solicitedViolation := true} = 0))

end CaliforniaLaw.BPC.S17047

/-!
# Business and Professions Code § 17755

Status: **passed**

## The law

Stats. 1997, Ch. 310, Sec. 2 (SB 170, 1997-98 session). In force from 1998-01-01.

**P01** “Trading stamp company” means any person engaged in any manner in distributing trading stamps for retail issuance by others or in redeeming trading stamps for retailers.
-/

/-!
## Choices made where the text is open

- "Or" is read as joining two alternative activities (distributing, or redeeming), so either one alone makes a person a trading stamp company. "For retail issuance by others" is read as attaching only to distributing, and "for retailers" only to redeeming.
- "Engaged in any manner" does not say how regular or substantial the activity must be; I used the header facts as given.
-/

/-!
## Points a checker marked as unclear or missing

- The qualifiers 'for retail issuance by others' and 'for retailers' are built into the boolean facts; a person who distributes stamps it issues itself, or redeems not for retailers, must be entered as false by the caller.
-/

namespace CaliforniaLaw.BPC.S17755

/-- Facts about a person's trading stamp activity. -/
structure Case where
  /-- The person is engaged in any manner in distributing trading stamps for retail issuance by others. (P01) -/
  distributesForRetailIssuanceByOthers : Bool := false
  /-- The person is engaged in any manner in redeeming trading stamps for retailers. (P01) -/
  redeemsForRetailers : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is a "trading stamp company" under this definition. Does not cover other legal consequences. (P01) -/
/- "'Trading stamp company' means any person engaged in any manner in distributing trading stamps for retail issuance by others or in redeeming trading stamps for retailers."
   Reading: either activity alone is enough. -/
def isTradingStampCompany (c : Case) : Bool :=
  c.distributesForRetailIssuanceByOthers || c.redeemsForRetailers

#guard isTradingStampCompany { } == false
#guard isTradingStampCompany { distributesForRetailIssuanceByOthers := true } == true
#guard isTradingStampCompany { redeemsForRetailers := true } == true
#guard isTradingStampCompany { distributesForRetailIssuanceByOthers := true, redeemsForRetailers := true } == true
#guard isTradingStampCompany { distributesForRetailIssuanceByOthers := false, redeemsForRetailers := false } == false
#guard isTradingStampCompany { distributesForRetailIssuanceByOthers := false, redeemsForRetailers := true } == true
#guard isTradingStampCompany { distributesForRetailIssuanceByOthers := true, redeemsForRetailers := false } == true
#guard (isTradingStampCompany { } == isTradingStampCompany { redeemsForRetailers := true }) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- distributes only (P01): first prong
#guard (isTradingStampCompany {distributesForRetailIssuanceByOthers := true} == true)

-- redeems only (P01): second prong
#guard (isTradingStampCompany {redeemsForRetailers := true} == true)

-- both (P01): either suffices
#guard (isTradingStampCompany {distributesForRetailIssuanceByOthers := true, redeemsForRetailers := true} == true)

-- neither (P01): no qualifying activity
#guard (isTradingStampCompany {} == false)

-- neither explicit (P01): no qualifying activity
#guard (isTradingStampCompany {distributesForRetailIssuanceByOthers := false, redeemsForRetailers := false} == false)

-- distributes, not redeems (P01): distributing alone suffices
#guard (isTradingStampCompany {distributesForRetailIssuanceByOthers := true, redeemsForRetailers := false} == true)

-- redeems, not distributes (P01): redeeming alone suffices
#guard (isTradingStampCompany {distributesForRetailIssuanceByOthers := false, redeemsForRetailers := true} == true)

-- distributes via decide (P01): first prong
#guard (decide (isTradingStampCompany {distributesForRetailIssuanceByOthers := true} = true))

-- redeems via decide (P01): second prong
#guard (decide (isTradingStampCompany {redeemsForRetailers := true} = true))

-- neither via decide (P01): no activity
#guard (decide (isTradingStampCompany {} = false))

-- both via decide (P01): either suffices
#guard (decide (isTradingStampCompany {distributesForRetailIssuanceByOthers := true, redeemsForRetailers := true} = true))

-- neither is not company (P01): no activity
#guard (!(isTradingStampCompany {}))

end CaliforniaLaw.BPC.S17755

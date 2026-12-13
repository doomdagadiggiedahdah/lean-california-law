/-!
# Labor Code § 1155.2

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) For purposes of this part, to bargain collectively in good faith is the performance of the mutual obligation of the agricultural employer and the representative of the agricultural employees to meet at reasonable times and confer in good faith with respect to wages, hours, and other terms and conditions of employment, or the negotiation of an agreement, or any questions arising thereunder, and the execution of a written contract incorporating any agreement reached if requested by either party, but such obligation does not compel either party to agree to a proposal or require the making of a concession.

**P02** (b) Upon the filing by any person of a petition not earlier than the 90th day nor later than the 60th day preceding the expiration of the 12-month period following initial certification, the board shall determine whether an employer has bargained in good faith with the currently certified labor organization.

**P03** If the board finds that the employer has not bargained in good faith, it may extend the certification for up to one additional year, effective immediately upon the expiration of the previous 12-month period following initial certification.
-/

/-!
## Choices made where the text is open

- P03 does not say the petition must be timely, but it follows P02 ("upon the filing ... the board shall determine"). I require a timely petition before any extension.
- How is the "90th day preceding" counted (is the expiration day itself day 0)? I use the day count given in the header, 60 to 90 inclusive.
- P03 says the board "may" extend: the rule gives only the maximum (12 months), not whether the board does.
- P02 says "any person" may petition; who may file is not checked.
-/

/-!
## Points a checker marked as unclear or missing

- P03 does not itself say a timely petition is a precondition to extension. The code requires one. This is a fair structural reading, since the finding in P03 is the determination triggered by P02.
- P01 (the definition of good-faith bargaining, including that it does not compel agreement or concession) is not modeled. boardFoundBadFaith is an input.
-/

namespace CaliforniaLaw.LAB.S1155_2

/-- Facts about a petition to review an employer's good-faith bargaining after initial certification. -/
structure Case where
  /-- Days before the expiration of the 12-month period following initial certification on which the petition was filed (P02). If filed after expiration, use 0. -/
  petitionDaysBeforeExpiry : Nat := 0
  /-- The petition was filed on or after the expiration (so it is not "preceding" it) (P02). -/
  filedAfterExpiry : Bool := false
  /-- The board found the employer has not bargained in good faith (P03). -/
  boardFoundBadFaith : Bool := false
  deriving DecidableEq, Repr

/-- True if the petition is timely: filed not earlier than the 90th day nor later than the 60th day preceding expiration, so petitionDaysBeforeExpiry is between 60 and 90 inclusive and not filed after expiry (P02). Does NOT cover who may file or the board's finding. -/
/- P02: "Upon the filing by any person of a petition not earlier than the 90th day nor later than the 60th day preceding the expiration of the 12-month period following initial certification" -/
def petitionTimely (c : Case) : Bool :=
  !c.filedAfterExpiry && decide (60 ≤ c.petitionDaysBeforeExpiry) && decide (c.petitionDaysBeforeExpiry ≤ 90)

/-- Maximum number of months by which the board may extend the certification, effective upon expiration of the 12-month period: 12 if the petition is timely and the board found bad-faith bargaining, else 0 (P02-P03). Does NOT cover whether the board chooses to extend. -/
/- P03: "If the board finds that the employer has not bargained in good faith, it may extend the certification for up to one additional year, effective immediately upon the expiration of the previous 12-month period following initial certification."
   Reading: the extension is available only after a timely petition (P02), as the header states. -/
def maxExtensionMonths (c : Case) : Nat :=
  if petitionTimely c && c.boardFoundBadFaith then 12 else 0

-- Tests
#guard petitionTimely { petitionDaysBeforeExpiry := 90 } = true
#guard petitionTimely { petitionDaysBeforeExpiry := 91 } = false
#guard petitionTimely { petitionDaysBeforeExpiry := 60 } = true
#guard petitionTimely { petitionDaysBeforeExpiry := 59 } = false
#guard petitionTimely { petitionDaysBeforeExpiry := 75 } = true
#guard petitionTimely { petitionDaysBeforeExpiry := 75, filedAfterExpiry := true } = false
#guard petitionTimely { petitionDaysBeforeExpiry := 0, filedAfterExpiry := true } = false
#guard maxExtensionMonths { petitionDaysBeforeExpiry := 70, boardFoundBadFaith := true } = 12
#guard maxExtensionMonths { petitionDaysBeforeExpiry := 70, boardFoundBadFaith := false } = 0
#guard maxExtensionMonths { petitionDaysBeforeExpiry := 91, boardFoundBadFaith := true } = 0
#guard maxExtensionMonths { petitionDaysBeforeExpiry := 60, boardFoundBadFaith := true } = 12

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 60 days before (P02): not later than the 60th day
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 60 } : Case) == true)

-- 59 days before (P02): later than the 60th day
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 59 } : Case) == false)

-- 61 days before (P02): inside window
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 61 } : Case) == true)

-- 75 days before (P02): inside window
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 75 } : Case) == true)

-- 89 days before (P02): inside window
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 89 } : Case) == true)

-- 90 days before (P02): not earlier than the 90th day
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 90 } : Case) == true)

-- 91 days before (P02): earlier than the 90th day
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 91 } : Case) == false)

-- filed after expiry (P02): not preceding expiration
#guard (petitionTimely ({ petitionDaysBeforeExpiry := 0, filedAfterExpiry := true } : Case) == false)

-- timely and bad faith (P02 P03): up to one additional year
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 75, boardFoundBadFaith := true } : Case) == 12)

-- timely, good faith (P02 P03): no bad-faith finding
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 75 } : Case) == 0)

-- bad faith, 60 days (P02 P03): edge of window
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 60, boardFoundBadFaith := true } : Case) == 12)

-- bad faith, 90 days (P02 P03): edge of window
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 90, boardFoundBadFaith := true } : Case) == 12)

-- bad faith, 59 days (P02 P03): untimely petition
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 59, boardFoundBadFaith := true } : Case) == 0)

-- bad faith, 91 days (P02 P03): untimely petition
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 91, boardFoundBadFaith := true } : Case) == 0)

-- bad faith, filed after expiry (P02 P03): untimely petition
#guard (maxExtensionMonths ({ petitionDaysBeforeExpiry := 0, filedAfterExpiry := true, boardFoundBadFaith := true } : Case) == 0)

end CaliforniaLaw.LAB.S1155_2

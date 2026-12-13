/-!
# Code of Civil Procedure § 403.050

Status: **passed**

## The law

Stats. 2001, Ch. 824, Sec. 6 (AB 1700, 2001-02 session). In force from 2002-01-01.

**P01** (a) The parties to the action or proceeding may stipulate to reclassification of the case within the time allowed to respond to the initial pleading.

**P02** (b) If the stipulation for reclassification changes the jurisdictional classification of the case from limited to unlimited, the reclassification fee provided in Section 403.060 shall be paid at the time the stipulation is filed.

**P03** (c) Upon filing of the stipulation
and, if required under subdivision (b), the payment of the reclassification fee provided in Section 403.060, the clerk shall promptly reclassify the case.
-/

/-!
## Choices made where the text is open

- If the fee is paid late (not at filing), the section does not say whether the clerk may still reclassify; I return 0.
- "Within the time allowed to respond" is read as a precondition on the stipulation for the clerk's duty; the section does not say what happens to a late stipulation.
- Whether, when going from limited to unlimited, the clerk reclassifies if the fee is paid after filing rather than at filing. Not tested beyond the feePaidWhenFiled flag.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires the P01 time limit as a condition of the clerk reclassifying. P03 does not restate the limit, but only a stipulation made under (a) is authorized, so this is a fair reading.
- Whether all parties joined the stipulation is not modelled separately.
-/

namespace CaliforniaLaw.CCP.S403_050

/-- Facts about a stipulation to reclassify a civil case (P01-P03). -/
structure Case where
  /-- The parties have filed a stipulation to reclassify the case (P01). -/
  stipulationFiled : Bool := false
  /-- The stipulation was filed within the time allowed to respond to the initial pleading (P01). -/
  filedWithinResponseTime : Bool := false
  /-- The reclassification changes the case from limited to unlimited (P02). False if it goes the other way. -/
  limitedToUnlimited : Bool := false
  /-- The reclassification fee of Section 403.060 was paid at the time the stipulation was filed (P02). -/
  feePaidWhenFiled : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the clerk is to promptly reclassify the case on the stipulation, 0 otherwise (P01-P03). Does not cover the amount of any fee. -/
-- "(a) The parties ... may stipulate to reclassification of the case within the time allowed to
-- respond to the initial pleading. (b) If the stipulation ... changes the jurisdictional
-- classification of the case from limited to unlimited, the reclassification fee ... shall be paid
-- at the time the stipulation is filed. (c) Upon filing of the stipulation and, if required under
-- subdivision (b), the payment of the reclassification fee ..., the clerk shall promptly reclassify."
-- Reading: filed in time, and fee paid only if limited-to-unlimited.
def clerkReclassifies (c : Case) : Nat :=
  if c.stipulationFiled && c.filedWithinResponseTime && (!c.limitedToUnlimited || c.feePaidWhenFiled)
  then 1 else 0

#guard clerkReclassifies {} == 0
#guard clerkReclassifies { stipulationFiled := true, filedWithinResponseTime := true } == 1
#guard clerkReclassifies { stipulationFiled := true } == 0
#guard clerkReclassifies { filedWithinResponseTime := true } == 0
#guard clerkReclassifies { stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := true } == 0
#guard clerkReclassifies { stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := true, feePaidWhenFiled := true } == 1
#guard clerkReclassifies { stipulationFiled := true, filedWithinResponseTime := true, feePaidWhenFiled := true } == 1
#guard clerkReclassifies { stipulationFiled := true, limitedToUnlimited := true, feePaidWhenFiled := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- limited to unlimited, timely, fee paid (P01 P02 P03): stipulation filed in time and required fee paid at filing
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := true, feePaidWhenFiled := true} == 1)

-- limited to unlimited, timely, fee not paid (P02 P03): fee required under (b) not paid
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := true, feePaidWhenFiled := false} == 0)

-- unlimited to limited, timely, no fee (P01 P02 P03): fee only required when going limited to unlimited
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := false, feePaidWhenFiled := false} == 1)

-- unlimited to limited, timely, fee paid anyway (P01 P03): fee not required; paying it does not hurt
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := false, feePaidWhenFiled := true} == 1)

-- no stipulation filed (P03): reclassification is upon filing of the stipulation
#guard (clerkReclassifies {stipulationFiled := false, filedWithinResponseTime := true, limitedToUnlimited := false} == 0)

-- no stipulation filed though fee paid (P03): no filing, no reclassification
#guard (clerkReclassifies {stipulationFiled := false, filedWithinResponseTime := true, limitedToUnlimited := true, feePaidWhenFiled := true} == 0)

-- late stipulation, unlimited to limited (P01): parties may stipulate only within the time to respond to the initial pleading
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := false, limitedToUnlimited := false} == 0)

-- late stipulation, limited to unlimited with fee (P01): outside the time allowed
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := false, limitedToUnlimited := true, feePaidWhenFiled := true} == 0)

-- all defaults (P03): nothing filed
#guard (clerkReclassifies {} == 0)

-- fee missing, not 1 (P02 P03): required fee not paid at filing
#guard (clerkReclassifies {stipulationFiled := true, filedWithinResponseTime := true, limitedToUnlimited := true} != 1)

-- late, nothing else (P01): not within response time
#guard (clerkReclassifies {stipulationFiled := true} == 0)

-- not filed, fee paid, downward (P03): no stipulation filed
#guard (clerkReclassifies {filedWithinResponseTime := true, feePaidWhenFiled := true} == 0)

end CaliforniaLaw.CCP.S403_050

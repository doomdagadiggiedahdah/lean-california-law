/-!
# Code of Civil Procedure § 370

Status: **passed**

## The law

Stats. 1975, Ch. 1241. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** A married person may be sued without his or her spouse being joined as a party, and may sue without his or her spouse being joined as a party in all actions.
-/

namespace CaliforniaLaw.CCP.S370

/-- Facts about one civil action involving a person (CCP 370). -/
structure Case where
  /-- The person who sues or is sued is married (P01). -/
  isMarried : Bool := false
  /-- The married person is the plaintiff (true) or the defendant (false) (P01). -/
  isPlaintiff : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section requires the spouse to be joined as a party (P01). Does NOT cover joinder required by other law. -/
/- P01: "A married person may be sued without his or her spouse being joined as a party, and may sue without his or her
   spouse being joined as a party in all actions."
   So this section never requires joinder of the spouse, whether plaintiff or defendant. -/
def spouseJoinderRequired (c : Case) : Bool := false && c.isMarried

#guard spouseJoinderRequired {} == false
#guard spouseJoinderRequired { isMarried := true } == false
#guard spouseJoinderRequired { isMarried := true, isPlaintiff := true } == false
#guard spouseJoinderRequired { isMarried := true, isPlaintiff := false } == false
#guard spouseJoinderRequired { isMarried := false, isPlaintiff := true } == false
#guard spouseJoinderRequired { isMarried := false, isPlaintiff := false } == false
#guard spouseJoinderRequired { isPlaintiff := true } == false
#guard spouseJoinderRequired { isMarried := true, isPlaintiff := true } != true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- married defendant (P01): may be sued without spouse joined
#guard (spouseJoinderRequired { isMarried := true, isPlaintiff := false } == false)

-- married plaintiff (P01): may sue without spouse joined
#guard (spouseJoinderRequired { isMarried := true, isPlaintiff := true } == false)

-- unmarried defendant (P01): section requires no joinder
#guard (spouseJoinderRequired { isMarried := false, isPlaintiff := false } == false)

-- unmarried plaintiff (P01): section requires no joinder
#guard (spouseJoinderRequired { isMarried := false, isPlaintiff := true } == false)

-- defaults (P01): no joinder required
#guard (spouseJoinderRequired {} == false)

-- married defendant (decide) (P01): may be sued without spouse
#guard (decide (spouseJoinderRequired { isMarried := true } = false))

-- married plaintiff (decide) (P01): may sue without spouse
#guard (decide (spouseJoinderRequired { isMarried := true, isPlaintiff := true } = false))

-- married plaintiff not (P01): in all actions
#guard (!(spouseJoinderRequired { isMarried := true, isPlaintiff := true }))

-- married defendant not (P01): in all actions
#guard (!(spouseJoinderRequired { isMarried := true, isPlaintiff := false }))

-- unmarried plaintiff not (P01): no joinder required by section
#guard (!(spouseJoinderRequired { isPlaintiff := true }))

-- unmarried defendant (decide) (P01): no joinder required by section
#guard (decide (spouseJoinderRequired { isMarried := false } = false))

-- married plaintiff != true (P01): may sue without spouse
#guard (spouseJoinderRequired { isMarried := true, isPlaintiff := true } != true)

end CaliforniaLaw.CCP.S370

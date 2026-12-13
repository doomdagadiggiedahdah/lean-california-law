/-!
# Labor Code § 1174.5

Status: **passed**

## The law

Stats. 2000, Ch. 135, Sec. 123 (AB 2539, 1999-00 session). In force from 2001-01-01.

**P01** Any person employing labor who willfully fails to maintain the records required by subdivision (c) of Section 1174 or accurate and complete records required by subdivision (d) of Section 1174, or to allow any member of the commission or employees of the division to inspect records pursuant to subdivision (b) of Section 1174, shall be subject to a civil penalty of five hundred dollars ($500).
-/

/-!
## Choices made where the text is open

- Several failures at once give a single $500 penalty (not $500 per failure). Confirm.
- "willfully" is read as applying to all three failures (records under (c), records under (d), refusing inspection). The text could be read as attaching only to the first.
- Whether "willfully" is met is left to the fact-finder; the header supplies it as a yes/no input.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the penalty is per failure or a single amount is not stated. The code picks a single $500, which is a fair reading.
- Willfulness is folded into each input, so a non-willful failure is entered as false.
-/

namespace CaliforniaLaw.LAB.S1174_5

/-- A person employing labor and its record-keeping and inspection conduct. -/
structure Case where
  /-- True if the person employs labor (P01). -/
  employsLabor : Bool := true
  /-- True if the person willfully failed to maintain the records required by Section 1174(c) (P01). -/
  willfulFailRecordsC : Bool := false
  /-- True if the person willfully failed to maintain accurate and complete records required by Section 1174(d) (P01). -/
  willfulFailRecordsD : Bool := false
  /-- True if the person willfully failed to allow inspection of records under Section 1174(b) by a commission member or division employee (P01). -/
  willfulFailAllowInspection : Bool := false
  deriving DecidableEq, Repr

/-- Civil penalty in cents the person is subject to (P01): 50000 if any willful failure applies, otherwise 0. Does NOT cover other penalties. -/
-- "Any person employing labor who willfully fails to maintain the records required by subdivision
-- (c) of Section 1174 or accurate and complete records required by subdivision (d) of Section 1174,
-- or to allow any member of the commission or employees of the division to inspect records pursuant
-- to subdivision (b) of Section 1174, shall be subject to a civil penalty of five hundred dollars
-- ($500)."
-- The three failures are alternatives; "willfully" is read as covering all three. One $500 penalty
-- in total, not per failure.
def civilPenaltyCents (c : Case) : Nat :=
  if c.employsLabor && (c.willfulFailRecordsC || c.willfulFailRecordsD || c.willfulFailAllowInspection)
  then 50000 else 0

#guard civilPenaltyCents {} == 0
#guard civilPenaltyCents { willfulFailRecordsC := true } == 50000
#guard civilPenaltyCents { willfulFailRecordsD := true } == 50000
#guard civilPenaltyCents { willfulFailAllowInspection := true } == 50000
#guard civilPenaltyCents { employsLabor := false, willfulFailRecordsC := true } == 0
#guard civilPenaltyCents { willfulFailRecordsC := true, willfulFailRecordsD := true } == 50000
#guard civilPenaltyCents { willfulFailRecordsC := true, willfulFailRecordsD := true, willfulFailAllowInspection := true } == 50000
#guard civilPenaltyCents { employsLabor := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no failure (P01): no willful failure
#guard (civilPenaltyCents {} == 0)

-- fail 1174(c) records (P01): $500 penalty
#guard (civilPenaltyCents {willfulFailRecordsC := true} == 50000)

-- fail 1174(d) records (P01): $500 penalty
#guard (civilPenaltyCents {willfulFailRecordsD := true} == 50000)

-- refuse inspection (P01): $500 penalty
#guard (civilPenaltyCents {willfulFailAllowInspection := true} == 50000)

-- c and d (P01): one civil penalty of $500
#guard (civilPenaltyCents {willfulFailRecordsC := true, willfulFailRecordsD := true} == 50000)

-- c and inspection (P01): one civil penalty of $500
#guard (civilPenaltyCents {willfulFailRecordsC := true, willfulFailAllowInspection := true} == 50000)

-- d and inspection (P01): one civil penalty of $500
#guard (civilPenaltyCents {willfulFailRecordsD := true, willfulFailAllowInspection := true} == 50000)

-- all three (P01): one civil penalty of $500
#guard (civilPenaltyCents {willfulFailRecordsC := true, willfulFailRecordsD := true, willfulFailAllowInspection := true} == 50000)

-- not employing labor, c (P01): applies to persons employing labor
#guard (civilPenaltyCents {employsLabor := false, willfulFailRecordsC := true} == 0)

-- not employing labor, all (P01): applies to persons employing labor
#guard (civilPenaltyCents {employsLabor := false, willfulFailRecordsC := true, willfulFailRecordsD := true, willfulFailAllowInspection := true} == 0)

-- not employing labor, none (P01): nothing applies
#guard (civilPenaltyCents {employsLabor := false} == 0)

-- employer explicit, no failure (P01): no willful failure
#guard (civilPenaltyCents {employsLabor := true, willfulFailRecordsC := false, willfulFailRecordsD := false, willfulFailAllowInspection := false} == 0)

end CaliforniaLaw.LAB.S1174_5

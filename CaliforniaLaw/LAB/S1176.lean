/-!
# Labor Code § 1176

Status: **passed**

## The law

Stats. 1949, Ch. 1454. In force from between 1949-01-01 and 1951-01-01 (exact day not in files).

**P01** The commission or any members thereof may subpena witnesses and administer oaths.

**P02** All witnesses subpenaed by the commission shall be paid the fees and mileage fixed by law in civil cases.

**P03** In case of the failure of a person to comply with an order or subpena of the commission or any member thereof, or in the case of the refusal of a witness to testify to any matter regarding which he may lawfully be interrogated before any wage board or the commission, it shall be the duty of the superior court or judge thereof, on the application of a member of the commission, to compel obedience in a manner by which such obedience could be compelled in a proceeding pending before the court.
-/

/-!
## Points a checker marked as unclear or missing

- P01 (subpoena/oath power) and P02 (witness fees and mileage) are not given any output. witnessesSubpoenaed is unused. This does not change the court-duty answer.
-/

namespace CaliforniaLaw.LAB.S1176

structure Case where
  /-- True if a person failed to comply with an order or subpoena of the commission or any member (P03). -/
  failedToComply : Bool := false
  /-- True if a witness refused to testify to a matter on which they may lawfully be interrogated before a wage board or the commission (P03). -/
  refusedToTestify : Bool := false
  /-- True if a member of the commission applied to the superior court or a judge for enforcement (P03). -/
  memberApplied : Bool := false
  /-- Number of witnesses subpoenaed by the commission (P02). -/
  witnessesSubpoenaed : Nat := 0
  deriving DecidableEq, Repr

/-- True if the superior court or judge has the duty to compel obedience (P03): failure to comply or refusal to testify, and a member of the commission applied. Does not cover the manner of compulsion or witness fee amounts (set by other law). -/
-- "In case of the failure of a person to comply with an order or subpena of the commission or
-- any member thereof, or in the case of the refusal of a witness to testify ... it shall be
-- the duty of the superior court or judge thereof, on the application of a member of the
-- commission, to compel obedience"
-- Either trigger, plus an application by a member.
def courtMustCompel (c : Case) : Bool :=
  (c.failedToComply || c.refusedToTestify) && c.memberApplied

#guard courtMustCompel { failedToComply := true, memberApplied := true } = true
#guard courtMustCompel { refusedToTestify := true, memberApplied := true } = true
#guard courtMustCompel { failedToComply := true, refusedToTestify := true, memberApplied := true } = true
#guard courtMustCompel { failedToComply := true } = false
#guard courtMustCompel { refusedToTestify := true } = false
#guard courtMustCompel { memberApplied := true } = false
#guard courtMustCompel {} = false
#guard courtMustCompel { failedToComply := true, memberApplied := true, witnessesSubpoenaed := 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- failed to comply, member applied (P03): failure to comply plus application
#guard (courtMustCompel {failedToComply := true, memberApplied := true} == true)

-- refused to testify, member applied (P03): refusal plus application
#guard (courtMustCompel {refusedToTestify := true, memberApplied := true} == true)

-- both, member applied (P03): either trigger suffices
#guard (courtMustCompel {failedToComply := true, refusedToTestify := true, memberApplied := true} == true)

-- failed to comply, no application (P03): duty arises on application of a member
#guard (courtMustCompel {failedToComply := true, memberApplied := false} == false)

-- refused, no application (P03): duty arises on application of a member
#guard (courtMustCompel {refusedToTestify := true, memberApplied := false} == false)

-- both, no application (P03): no application
#guard (courtMustCompel {failedToComply := true, refusedToTestify := true, memberApplied := false, witnessesSubpoenaed := 1} == false)

-- no failure or refusal, member applied (P03): nothing to compel
#guard (courtMustCompel {memberApplied := true} == false)

-- nothing (P03): no trigger, no application
#guard (courtMustCompel {} == false)

-- failed, applied, 5 witnesses (P02 P03): witness count irrelevant
#guard (courtMustCompel {failedToComply := true, memberApplied := true, witnessesSubpoenaed := 5} == true)

-- no trigger, applied, 3 witnesses (P02 P03): subpoenaing witnesses alone does not trigger the duty
#guard (courtMustCompel {memberApplied := true, witnessesSubpoenaed := 3} == false)

-- refused, applied, 0 witnesses (P03): refusal plus application
#guard (courtMustCompel {refusedToTestify := true, memberApplied := true, witnessesSubpoenaed := 0} == true)

-- refused, applied, 1 witness (P03): refusal plus application
#guard (courtMustCompel {refusedToTestify := true, memberApplied := true, witnessesSubpoenaed := 1} == true)

end CaliforniaLaw.LAB.S1176

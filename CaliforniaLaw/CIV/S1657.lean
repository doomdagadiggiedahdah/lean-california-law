/-!
# Civil Code § 1657

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If no time is specified for the performance of an act required to be performed, a reasonable time is allowed.

**P02** If the act is in its nature capable of being done instantly—as, for example, if it consists in the payment of money only—it must be performed immediately upon the thing to be done being exactly ascertained.
-/

/-!
## Choices made where the text is open

- P02 does not say whether it applies when a time is specified. I read it as applying only when no time is specified (P01's condition). Is that right?
- Time specified and the act is capable of being done instantly (with or without exact ascertainment): P02 is not expressly limited to the no-time case, so it could be read to require immediate performance.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is read as applying only when no time is specified, so a specified time governs even for acts that can be done instantly. That is a fair reading of the two sentences together.
-/

namespace CaliforniaLaw.CIV.S1657

/-- When an act must be performed (P01, P02). -/
inductive Timing where
  /-- A time was specified, so that time governs; this section adds nothing (P01). -/
  | specifiedTimeGoverns
  /-- No time specified; a reasonable time is allowed (P01). -/
  | reasonableTime
  /-- Must be performed immediately, the thing to be done being exactly ascertained (P02). -/
  | immediately
  /-- Capable of being done instantly but the thing to be done is not yet exactly ascertained, so the duty to perform has not yet arisen (P02). -/
  | awaitingAscertainment
  deriving DecidableEq, Repr

/-- Facts about an act required to be performed. -/
structure Case where
  /-- A time is specified for performing the act (P01). -/
  timeSpecified : Bool := false
  /-- The act is in its nature capable of being done instantly, for example payment of money only (P02). -/
  capableOfBeingDoneInstantly : Bool := false
  /-- The thing to be done has been exactly ascertained (P02). -/
  exactlyAscertained : Bool := true
  deriving DecidableEq, Repr

/-- When performance is due. Does NOT cover how long a reasonable time is, or the effect of late performance. -/
/- P01: "If no time is specified for the performance of an act required to be performed, a reasonable
   time is allowed."
   P02: "If the act is in its nature capable of being done instantly ... it must be performed
   immediately upon the thing to be done being exactly ascertained."
   P02 is read as a refinement of P01, applying only when no time is specified. -/
def whenDue (c : Case) : Timing :=
  if c.timeSpecified then Timing.specifiedTimeGoverns
  else if c.capableOfBeingDoneInstantly then
    (if c.exactlyAscertained then Timing.immediately else Timing.awaitingAscertainment)
  else Timing.reasonableTime

#guard whenDue {} == Timing.reasonableTime
#guard whenDue { timeSpecified := true } == Timing.specifiedTimeGoverns
#guard whenDue { timeSpecified := true, capableOfBeingDoneInstantly := true } == Timing.specifiedTimeGoverns
#guard whenDue { capableOfBeingDoneInstantly := true } == Timing.immediately
#guard whenDue { capableOfBeingDoneInstantly := true, exactlyAscertained := false } == Timing.awaitingAscertainment
#guard whenDue { capableOfBeingDoneInstantly := false, exactlyAscertained := false } == Timing.reasonableTime
#guard whenDue { timeSpecified := true, capableOfBeingDoneInstantly := true, exactlyAscertained := false } == Timing.specifiedTimeGoverns
#guard whenDue { exactlyAscertained := true } == Timing.reasonableTime

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no time, ordinary act (P01): reasonable time allowed
#guard (whenDue {} == Timing.reasonableTime)

-- no time, ordinary act, not ascertained (P01): P02 only for instant acts
#guard (whenDue { exactlyAscertained := false } == Timing.reasonableTime)

-- no time, payment, ascertained (P02): immediately upon ascertainment
#guard (whenDue { capableOfBeingDoneInstantly := true, exactlyAscertained := true } == Timing.immediately)

-- no time, payment, not ascertained (P02): not yet ascertained
#guard (whenDue { capableOfBeingDoneInstantly := true, exactlyAscertained := false } == Timing.awaitingAscertainment)

-- time specified, ordinary act (P01): time specified
#guard (whenDue { timeSpecified := true } == Timing.specifiedTimeGoverns)

-- time specified, ordinary, not ascertained (P01): time specified
#guard (whenDue { timeSpecified := true, exactlyAscertained := false } == Timing.specifiedTimeGoverns)

-- instant act not reasonable time (P02): P02 requires immediate performance
#guard (whenDue { capableOfBeingDoneInstantly := true } != Timing.reasonableTime)

-- ordinary act not immediate (P01): reasonable time
#guard (whenDue { capableOfBeingDoneInstantly := false } != Timing.immediately)

-- unascertained payment not immediate (P02): only upon exact ascertainment
#guard (whenDue { capableOfBeingDoneInstantly := true, exactlyAscertained := false } != Timing.immediately)

-- no time not specifiedTimeGoverns (P01): no time specified
#guard (whenDue { timeSpecified := false } != Timing.specifiedTimeGoverns)

-- explicit all false (P01): reasonable time
#guard (whenDue { timeSpecified := false, capableOfBeingDoneInstantly := false, exactlyAscertained := false } == Timing.reasonableTime)

-- explicit payment ascertained (P02): immediately
#guard (whenDue { timeSpecified := false, capableOfBeingDoneInstantly := true, exactlyAscertained := true } == Timing.immediately)

end CaliforniaLaw.CIV.S1657

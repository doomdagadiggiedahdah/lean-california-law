/-!
# Civil Code § 1578

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Mistake of law constitutes a mistake, within the meaning of this Article, only when it arises from:
1.

**P02** A misapprehension of the law by all parties, all supposing that they knew and understood it, and all making substantially the same mistake as to the law; or,
2.

**P03** A misapprehension of the law by one party, of which the others are aware at the time of contracting, but which they do not rectify.
-/

/-!
## Choices made where the text is open

- "only when it arises from" is read as: the mistake counts only if one of the two grounds is met. A mistake of law that meets a ground counts. Whether the grounds are also sufficient in every case is left to a court.
- P03 "the others": read as all other parties being aware, and none rectifying. Is awareness by only some of them enough?
-/

/-!
## Points a checker marked as unclear or missing

- P02 and P03 do not say what happens when several parties are mistaken but not all of them. The facts leave it to the caller to set the 'all' or 'one' flags; that is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1578

/-- Facts about a mistake of law in a contract (CIV 1578). -/
structure Case where
  /-- P02: every party misapprehended the law. -/
  allPartiesMisapprehendedLaw : Bool := false
  /-- P02: all parties supposed they knew and understood the law. -/
  allSupposedTheyKnewLaw : Bool := false
  /-- P02: all parties made substantially the same mistake as to the law. -/
  allSameMistake : Bool := false
  /-- P03: one party misapprehended the law. -/
  onePartyMisapprehendedLaw : Bool := false
  /-- P03: the other parties were aware of that misapprehension at the time of contracting. -/
  othersAwareAtContracting : Bool := false
  /-- P03: the other parties rectified the misapprehension (true = they did rectify it). -/
  othersRectified : Bool := false
  deriving DecidableEq, Repr

/-- True if the mistake of law counts as a "mistake" within the meaning of the Article (P01-P03).
It does NOT say what legal relief follows. -/
/- P01: "Mistake of law constitutes a mistake ... only when it arises from:"
   P02: "A misapprehension of the law by all parties, all supposing that they knew and understood it,
   and all making substantially the same mistake as to the law; or,"
   P03: "A misapprehension of the law by one party, of which the others are aware at the time of
   contracting, but which they do not rectify."
   The two grounds are alternatives (or); inside each, all conditions are joined by "and". -/
def isMistakeOfLaw (c : Case) : Bool :=
  (c.allPartiesMisapprehendedLaw && c.allSupposedTheyKnewLaw && c.allSameMistake) ||
  (c.onePartyMisapprehendedLaw && c.othersAwareAtContracting && !c.othersRectified)

#guard isMistakeOfLaw {} == false
#guard isMistakeOfLaw { allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := true, allSameMistake := true } == true
#guard isMistakeOfLaw { allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := true } == false
#guard isMistakeOfLaw { allPartiesMisapprehendedLaw := true, allSameMistake := true } == false
#guard isMistakeOfLaw { onePartyMisapprehendedLaw := true, othersAwareAtContracting := true } == true
#guard isMistakeOfLaw { onePartyMisapprehendedLaw := true, othersAwareAtContracting := true, othersRectified := true } == false
#guard isMistakeOfLaw { onePartyMisapprehendedLaw := true } == false
#guard isMistakeOfLaw { othersAwareAtContracting := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mutual mistake all elements (P01 P02): P02 met
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := true, allSameMistake := true} == true)

-- mutual, not all misapprehended (P02): all parties must misapprehend
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := false, allSupposedTheyKnewLaw := true, allSameMistake := true} == false)

-- mutual, not all supposed they knew (P02): all must suppose they knew
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := false, allSameMistake := true} == false)

-- mutual, different mistakes (P02): must be substantially the same mistake
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := true, allSameMistake := false} == false)

-- unilateral known not rectified (P01 P03): P03 met
#guard (isMistakeOfLaw {onePartyMisapprehendedLaw := true, othersAwareAtContracting := true, othersRectified := false} == true)

-- unilateral rectified (P03): others rectified
#guard (isMistakeOfLaw {onePartyMisapprehendedLaw := true, othersAwareAtContracting := true, othersRectified := true} == false)

-- unilateral not known (P03): others must be aware
#guard (isMistakeOfLaw {onePartyMisapprehendedLaw := true, othersAwareAtContracting := false, othersRectified := false} == false)

-- no misapprehension (P01): neither ground
#guard (isMistakeOfLaw {} == false)

-- aware but no misapprehension (P03): no party misapprehended
#guard (isMistakeOfLaw {othersAwareAtContracting := true} == false)

-- both grounds (P02 P03): either ground suffices
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := true, allSameMistake := true, onePartyMisapprehendedLaw := true, othersAwareAtContracting := true} == true)

-- mutual fails, unilateral holds (P02 P03): P03 alone suffices
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := true, allSameMistake := false, onePartyMisapprehendedLaw := true, othersAwareAtContracting := true, othersRectified := false} == true)

-- mutual holds, unilateral rectified (P02 P03): P02 alone suffices
#guard (isMistakeOfLaw {allPartiesMisapprehendedLaw := true, allSupposedTheyKnewLaw := true, allSameMistake := true, onePartyMisapprehendedLaw := true, othersAwareAtContracting := true, othersRectified := true} == true)

end CaliforniaLaw.CIV.S1578

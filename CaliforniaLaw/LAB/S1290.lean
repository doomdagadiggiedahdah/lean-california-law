/-!
# Labor Code § 1290

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 148 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** A minor under the age of 16 years shall not be employed, permitted, or suffered to work in or in connection with any manufacturing establishment or other place of labor or employment at any time except as may be provided in this chapter or by the provisions of Part 27 (commencing with Section 48000) of the Education Code.
-/

namespace CaliforniaLaw.LAB.S1290

/-- Facts about a minor's work. -/
structure Case where
  /-- P01: age in whole years. -/
  age : Nat := 16
  /-- P01: the minor is employed, permitted or suffered to work in a manufacturing establishment or other place of labor or employment. -/
  works : Bool := false
  /-- P01: the work is allowed by another provision of this chapter. -/
  allowedByChapter : Bool := false
  /-- P01: the work is allowed by Part 27 of the Education Code (Section 48000 etc.). -/
  allowedByEducationCodePart27 : Bool := false
  deriving DecidableEq, Repr

/-- True if the work is prohibited by this section (P01). Does NOT cover penalties or the contents of the exceptions. -/
-- "A minor under the age of 16 years shall not be employed, permitted, or suffered to work in or in connection with any manufacturing establishment or other place of labor or employment at any time except as may be provided in this chapter or by the provisions of Part 27 ..."
-- The exception applies if either the chapter or Part 27 allows the work.
def workProhibited (c : Case) : Bool :=
  decide (c.age < 16) && c.works && !c.allowedByChapter && !c.allowedByEducationCodePart27

#guard workProhibited {} = false
#guard workProhibited { age := 15, works := true } = true
#guard workProhibited { age := 16, works := true } = false
#guard workProhibited { age := 0, works := true } = true
#guard workProhibited { age := 15, works := false } = false
#guard workProhibited { age := 15, works := true, allowedByChapter := true } = false
#guard workProhibited { age := 15, works := true, allowedByEducationCodePart27 := true } = false
#guard workProhibited { age := 17, works := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 15 working, no exception (P01): under 16
#guard (workProhibited {age := 15, works := true} == true)

-- age 16 working (P01): 16 is not under 16
#guard (workProhibited {age := 16, works := true} == false)

-- age 17 working (P01): not under 16
#guard (workProhibited {age := 17, works := true} == false)

-- age 14 working (P01): under 16
#guard (workProhibited {age := 14, works := true} == true)

-- age 10 working (P01): under 16
#guard (workProhibited {age := 10, works := true} == true)

-- age 15 not working (P01): no work
#guard (workProhibited {age := 15, works := false} == false)

-- age 15, allowed by chapter (P01): exception for this chapter
#guard (workProhibited {age := 15, works := true, allowedByChapter := true} == false)

-- age 15, allowed by Ed Code Part 27 (P01): exception for Education Code Part 27
#guard (workProhibited {age := 15, works := true, allowedByEducationCodePart27 := true} == false)

-- age 15, both exceptions (P01): excepted
#guard (workProhibited {age := 15, works := true, allowedByChapter := true, allowedByEducationCodePart27 := true} == false)

-- age 16 with exception (P01): not under 16
#guard (workProhibited {age := 16, works := true, allowedByChapter := true} == false)

-- age 0 working (P01): under 16
#guard (workProhibited {age := 0, works := true} == true)

-- age 30 not working (P01): adult, no work
#guard (workProhibited {age := 30} == false)

end CaliforniaLaw.LAB.S1290

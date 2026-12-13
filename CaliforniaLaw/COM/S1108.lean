/-!
# Commercial Code § 1108

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 15 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** This chapter modifies, limits, and supersedes the federal Electronic Signatures in Global and National Commerce Act, 15 U.S.C.

**P02** Section 7001 et seq., except that nothing in this chapter modifies, limits, or supersedes Section 7001(c) of that act or authorizes electronic delivery of any of the notices described in Section 7003(b) of that act.
-/

/-!
## Choices made where the text is open

- The main clause is split across P01 and P02 (the citation breaks after "15 U.S.C."); they are read as one sentence.
- "Modifies, limits, or supersedes Section 7001(c) ... or authorizes electronic delivery" is read as two separate carve-outs.
-/

/-!
## Points a checker marked as unclear or missing

- The 7003(b) carve-out says the chapter does not 'authorize electronic delivery' of those notices. It does not literally say the chapter leaves 7003(b) un-superseded. The code models it as 'does not supersede', a fair simplification for a single Bool.
-/

namespace CaliforniaLaw.COM.S1108

/-- Facts about a federal E-SIGN Act (15 U.S.C. 7001 et seq.) provision and this chapter (COM 1108). -/
structure Case where
  /-- True if the question concerns Section 7001(c) of the federal act (P02). -/
  isSection7001c : Bool := false
  /-- True if the question concerns electronic delivery of a notice described in Section 7003(b) of the federal act (P02). -/
  isSection7003bNoticeDelivery : Bool := false
  deriving DecidableEq, Repr

/-- True if this chapter modifies, limits, and supersedes the federal provision in question. False for Section 7001(c), and false as to authorizing electronic delivery of Section 7003(b) notices. It does NOT cover other effects of the chapter. -/
-- "This chapter modifies, limits, and supersedes the federal Electronic Signatures in Global
-- and National Commerce Act, 15 U.S.C. Section 7001 et seq., except that nothing in this chapter
-- modifies, limits, or supersedes Section 7001(c) of that act or authorizes electronic delivery
-- of any of the notices described in Section 7003(b) of that act."
-- The "or" in the exception: either carve-out suppresses supersession.
def chapterSupersedes (c : Case) : Bool :=
  !(c.isSection7001c || c.isSection7003bNoticeDelivery)

#guard chapterSupersedes {} == true
#guard chapterSupersedes { isSection7001c := true } == false
#guard chapterSupersedes { isSection7003bNoticeDelivery := true } == false
#guard chapterSupersedes { isSection7001c := true, isSection7003bNoticeDelivery := true } == false
#guard chapterSupersedes { isSection7001c := false, isSection7003bNoticeDelivery := false } == true
#guard (chapterSupersedes { isSection7001c := true }) != true
#guard (chapterSupersedes { isSection7003bNoticeDelivery := true }) != true
#guard (chapterSupersedes {}) != false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- general federal provision (P01): chapter modifies, limits, and supersedes E-SIGN
#guard (chapterSupersedes {isSection7001c := false, isSection7003bNoticeDelivery := false} == true)

-- Section 7001(c) (P02): nothing modifies or supersedes 7001(c)
#guard (chapterSupersedes {isSection7001c := true, isSection7003bNoticeDelivery := false} == false)

-- 7003(b) notice delivery (P02): does not authorize electronic delivery of 7003(b) notices
#guard (chapterSupersedes {isSection7001c := false, isSection7003bNoticeDelivery := true} == false)

-- both exceptions (P02): either exception defeats supersession
#guard (chapterSupersedes {isSection7001c := true, isSection7003bNoticeDelivery := true} == false)

-- default (P01): general rule
#guard (chapterSupersedes {} == true)

-- only 7001(c) set (P02): 7001(c) exception
#guard (chapterSupersedes {isSection7001c := true} == false)

-- only 7003(b) set (P02): 7003(b) exception
#guard (chapterSupersedes {isSection7003bNoticeDelivery := true} == false)

-- negated 7001(c) (P02): 7001(c) not superseded
#guard (!chapterSupersedes {isSection7001c := true, isSection7003bNoticeDelivery := false})

-- 7001(c) flag changes result (P01 P02): the exception carves out 7001(c)
#guard (chapterSupersedes {isSection7001c := false} != chapterSupersedes {isSection7001c := true})

-- 7003(b) flag changes result (P01 P02): the exception carves out 7003(b) delivery
#guard (chapterSupersedes {isSection7003bNoticeDelivery := false} != chapterSupersedes {isSection7003bNoticeDelivery := true})

-- exceptions independent (P02): each exception alone is enough
#guard (!chapterSupersedes {isSection7001c := true} && !chapterSupersedes {isSection7003bNoticeDelivery := true})

-- exactly one combination true (P01 P02): supersedes only outside both exceptions
#guard (decide ([chapterSupersedes {isSection7001c := false, isSection7003bNoticeDelivery := false}, chapterSupersedes {isSection7001c := true, isSection7003bNoticeDelivery := false}, chapterSupersedes {isSection7001c := false, isSection7003bNoticeDelivery := true}, chapterSupersedes {isSection7001c := true, isSection7003bNoticeDelivery := true}] = [true, false, false, false]))

end CaliforniaLaw.COM.S1108

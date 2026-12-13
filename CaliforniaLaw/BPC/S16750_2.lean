/-!
# Business and Professions Code § 16750.2

Status: **passed**

## The law

Stats. 1983, Ch. 765, Sec. 1. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** Any person, other than the Attorney General or a district attorney, who commences, by writ or appeal, any proceeding in the Supreme Court of California or a state court of appeal in which a violation of this chapter is alleged or any application of this chapter is in issue shall serve notice thereof upon the Attorney General within three days after the commencement of the proceeding, provided that such time may be extended by the Chief Justice or presiding justice for good cause shown.

**P02** No relief, temporary or permanent, shall be granted until proof of service of this notice is filed with the court.
-/

/-!
## Choices made where the text is open

- "By writ or appeal" could modify only the commencement or also limit the proceeding types; I required it for all notice cases.
- Whether an extension to fewer than three days has any effect; I treated the deadline as at least 3.
- Whether relief is barred when notice was required but the deadline has not yet passed: I barred relief until proof of service is filed, per the text.
- Whether the extension can be granted after the three days have passed is not stated; not modelled.
- Whether an "extension" to fewer than three days shortens the deadline.
-/

/-!
## Points a checker marked as unclear or missing

- an 'extension' to fewer than 3 days is treated as no change (max 3 d). This is a fair reading of 'extended'.
- there is no field for whether good cause was shown, or for which justice granted the extension. A recorded extension is simply taken as valid.
-/

namespace CaliforniaLaw.BPC.S16750_2

/-- Which court the proceeding is commenced in (P01). -/
inductive Court where
  | supremeCourt
  | courtOfAppeal
  | other
  deriving DecidableEq, Repr

/-- A proceeding possibly requiring notice to the Attorney General (P01-P02). -/
structure Case where
  /-- The person commencing the proceeding is the Attorney General or a district attorney (P01). -/
  commencerIsAGOrDA : Bool := false
  /-- Court in which the proceeding is commenced (P01). -/
  court : Court := Court.other
  /-- Commenced by writ or appeal (P01). -/
  byWritOrAppeal : Bool := false
  /-- The proceeding alleges a violation of this chapter or puts any application of this chapter in issue (P01). -/
  chapterAtIssue : Bool := false
  /-- Days after commencement by which the Chief Justice or presiding justice extended the time for good cause;
  none if no extension was granted (P01). -/
  extendedToDays : Option Nat := none
  /-- Proof of service of the notice has been filed with the court (P02). -/
  proofOfServiceFiled : Bool := false
  deriving DecidableEq, Repr

/-- Number of days after commencement within which notice must be served on the Attorney General
(3, or the extended number of days); none if no notice is required. Does NOT cover the manner of service. -/
-- P01: "Any person, other than the Attorney General or a district attorney, who commences,
--   by writ or appeal, any proceeding in the Supreme Court ... or a state court of appeal in
--   which a violation of this chapter is alleged or any application of this chapter is in
--   issue shall serve notice thereof upon the Attorney General within three days ...,
--   provided that such time may be extended by the Chief Justice or presiding justice for good cause."
-- Choice: an extension to fewer than 3 days is not an extension, so the deadline is at least 3.
def noticeDeadlineDays (c : Case) : Option Nat :=
  if !c.commencerIsAGOrDA
     && (decide (c.court = Court.supremeCourt) || decide (c.court = Court.courtOfAppeal))
     && c.byWritOrAppeal && c.chapterAtIssue then
    some (match c.extendedToDays with
          | none => 3
          | some d => max 3 d)
  else none

/-- True if the court may grant relief (temporary or permanent) as far as this section is concerned:
true when notice is not required or proof of service has been filed. Does NOT cover the merits. -/
-- P02: "No relief, temporary or permanent, shall be granted until proof of service of this
--   notice is filed with the court."
def reliefPermitted (c : Case) : Bool :=
  (noticeDeadlineDays c).isNone || c.proofOfServiceFiled

-- Tests
def req : Case := { court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true }

#guard noticeDeadlineDays req == some 3
#guard noticeDeadlineDays { req with court := Court.courtOfAppeal } == some 3
#guard noticeDeadlineDays { req with court := Court.other } == none
#guard noticeDeadlineDays { req with commencerIsAGOrDA := true } == none
#guard noticeDeadlineDays { req with byWritOrAppeal := false } == none
#guard noticeDeadlineDays { req with chapterAtIssue := false } == none
#guard noticeDeadlineDays { req with extendedToDays := some 10 } == some 10
#guard noticeDeadlineDays { req with extendedToDays := some 3 } == some 3
#guard noticeDeadlineDays { req with extendedToDays := some 2 } == some 3
#guard reliefPermitted req == false
#guard reliefPermitted { req with proofOfServiceFiled := true } == true
#guard reliefPermitted { req with commencerIsAGOrDA := true } == true
#guard reliefPermitted {} == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- writ in Supreme Court, chapter in issue (P01): three days
#guard (noticeDeadlineDays {court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true} == some 3)

-- appeal in Court of Appeal (P01): three days
#guard (noticeDeadlineDays {court := Court.courtOfAppeal, byWritOrAppeal := true, chapterAtIssue := true} == some 3)

-- extended to 10 days (P01): time extended for good cause
#guard (noticeDeadlineDays {court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true, extendedToDays := some 10} == some 10)

-- commenced by AG or DA (P01): AG and DA excluded
#guard (noticeDeadlineDays {commencerIsAGOrDA := true, court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true} == (none : Option Nat))

-- AG with an extension recorded (P01): no notice required
#guard (noticeDeadlineDays {commencerIsAGOrDA := true, court := Court.courtOfAppeal, byWritOrAppeal := true, chapterAtIssue := true, extendedToDays := some 10} == (none : Option Nat))

-- other court (P01): only Supreme Court or court of appeal
#guard (noticeDeadlineDays {court := Court.other, byWritOrAppeal := true, chapterAtIssue := true} == (none : Option Nat))

-- not by writ or appeal (P01): must commence by writ or appeal
#guard (noticeDeadlineDays {court := Court.supremeCourt, byWritOrAppeal := false, chapterAtIssue := true} == (none : Option Nat))

-- chapter not in issue (P01): no violation alleged or application in issue
#guard (noticeDeadlineDays {court := Court.courtOfAppeal, byWritOrAppeal := true, chapterAtIssue := false} == (none : Option Nat))

-- relief without proof of service (P02): no relief until proof filed
#guard (reliefPermitted {court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true, proofOfServiceFiled := false} == false)

-- relief with proof of service (P02): proof filed
#guard (reliefPermitted {court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true, proofOfServiceFiled := true} == true)

-- relief in Court of Appeal with proof (P02): proof filed
#guard (reliefPermitted {court := Court.courtOfAppeal, byWritOrAppeal := true, chapterAtIssue := true, proofOfServiceFiled := true} == true)

-- relief, extension granted but no proof (P01 P02): extension does not lift the bar on relief
#guard (reliefPermitted {court := Court.courtOfAppeal, byWritOrAppeal := true, chapterAtIssue := true, extendedToDays := some 10, proofOfServiceFiled := false} == false)

-- relief, AG commenced, no proof (P01 P02): notice not required
#guard (reliefPermitted {commencerIsAGOrDA := true, court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := true} == true)

-- relief, other court, no proof (P01 P02): notice not required
#guard (reliefPermitted {court := Court.other, byWritOrAppeal := true, chapterAtIssue := true} == true)

-- relief, chapter not in issue (P01 P02): notice not required
#guard (reliefPermitted {court := Court.supremeCourt, byWritOrAppeal := true, chapterAtIssue := false} == true)

end CaliforniaLaw.BPC.S16750_2

/-!
# Labor Code § 207

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Every employer shall keep posted conspicuously at the place of work, if practicable, or otherwise where it can be seen as employees come or go to their places of work, or at the office or nearest agency for payment kept by the employer, a notice specifying the regular pay days and the time and place of payment, in accordance with this article.
-/

/-!
## Choices made where the text is open

- Who decides when posting at the place of work is "practicable"? The header gives it as a flag, so I took it as given.
- Does "if practicable" attach only to the place-of-work posting, so that the other two locations are allowed only when it is not practicable? I read it that way, as the header states.
- Is a notice at the place of work also good when posting there is not practicable? I treated it as good.
- "in accordance with this article" refers to other sections not given, so the notice's content is checked only by the single flag.
- Posting at the place of work is practicable, but the notice is posted only at the payment office: "or at the office or nearest agency for payment" may be a third choice that does not depend on whether posting at the place of work is practicable.
- Posting at the place of work is not practicable, but the notice is posted there anyway and nowhere else.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'at the place of work, if practicable, or otherwise where it can be seen as employees come or go ..., or at the office or nearest agency for payment'. Reading A: the payment office is a separate place that always complies. Reading B: the payment office belongs to the 'otherwise' fallback, so it complies only when posting at the place of work is not practicable. The code takes reading B, so a notice posted only at the payment office when the place of work is practicable is a violation. Both readings fit the grammar, so this is not a counterexample.
-/

namespace CaliforniaLaw.LAB.S207

/-- An employer's pay-day notice situation. -/
structure Case where
  /-- The person is an employer (P01). -/
  isEmployer : Bool := true
  /-- Posting conspicuously at the place of work is practicable (P01). -/
  practicableAtPlaceOfWork : Bool := true
  /-- A notice is posted conspicuously at the place of work (P01). -/
  postedAtPlaceOfWork : Bool := false
  /-- A notice is posted where it can be seen as employees come or go to their places of work (P01). -/
  postedWhereSeenComingAndGoing : Bool := false
  /-- A notice is posted at the office or nearest agency for payment kept by the employer (P01). -/
  postedAtPaymentOffice : Bool := false
  /-- The notice specifies the regular pay days and the time and place of payment (P01). -/
  noticeSpecifiesPayDaysTimeAndPlace : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer is in violation of the posting duty: true if an employer lacks a compliant notice. If practicable, only a posting at the place of work complies; otherwise either of the other two locations complies. Does NOT cover penalties. -/
/- P01: "Every employer shall keep posted conspicuously at the place of work, if practicable, or otherwise where it can be seen as employees come or go to their places of work, or at the office or nearest agency for payment kept by the employer, a notice specifying the regular pay days and the time and place of payment"
   Reading: the notice content is always required. If practicable, the place of work is required. If not practicable, any of the three locations is enough (a posting at the place of work is also good). -/
def postingViolated (c : Case) : Bool :=
  c.isEmployer &&
    !(c.noticeSpecifiesPayDaysTimeAndPlace &&
      (if c.practicableAtPlaceOfWork then c.postedAtPlaceOfWork
       else c.postedAtPlaceOfWork || c.postedWhereSeenComingAndGoing || c.postedAtPaymentOffice))

#guard postingViolated {} = true
#guard postingViolated { postedAtPlaceOfWork := true, noticeSpecifiesPayDaysTimeAndPlace := true } = false
#guard postingViolated { postedAtPlaceOfWork := true } = true
#guard postingViolated { postedAtPaymentOffice := true, noticeSpecifiesPayDaysTimeAndPlace := true } = true
#guard postingViolated { postedWhereSeenComingAndGoing := true, noticeSpecifiesPayDaysTimeAndPlace := true } = true
#guard postingViolated { practicableAtPlaceOfWork := false, postedAtPaymentOffice := true, noticeSpecifiesPayDaysTimeAndPlace := true } = false
#guard postingViolated { practicableAtPlaceOfWork := false, postedWhereSeenComingAndGoing := true, noticeSpecifiesPayDaysTimeAndPlace := true } = false
#guard postingViolated { practicableAtPlaceOfWork := false, postedAtPlaceOfWork := true, noticeSpecifiesPayDaysTimeAndPlace := true } = false
#guard postingViolated { practicableAtPlaceOfWork := false, noticeSpecifiesPayDaysTimeAndPlace := true } = true
#guard postingViolated { isEmployer := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not an employer (P01): duty is on every employer only
#guard (postingViolated {isEmployer := false} == false)

-- not an employer, not practicable, nothing posted (P01): duty is on employers only
#guard (postingViolated {isEmployer := false, practicableAtPlaceOfWork := false} == false)

-- practicable, posted at work, complete notice (P01): complies
#guard (postingViolated {postedAtPlaceOfWork := true, noticeSpecifiesPayDaysTimeAndPlace := true} == false)

-- practicable, posted at work, incomplete notice (P01): notice must specify pay days and time and place
#guard (postingViolated {postedAtPlaceOfWork := true, noticeSpecifiesPayDaysTimeAndPlace := false} == true)

-- practicable, only posted where seen coming and going (P01): that location is allowed only otherwise, when posting at the place of work is not practicable
#guard (postingViolated {postedWhereSeenComingAndGoing := true, noticeSpecifiesPayDaysTimeAndPlace := true} == true)

-- practicable, nothing posted (P01): no notice posted
#guard (postingViolated {noticeSpecifiesPayDaysTimeAndPlace := true} == true)

-- practicable, all locations, complete (P01): posted at place of work
#guard (postingViolated {postedAtPlaceOfWork := true, postedWhereSeenComingAndGoing := true, postedAtPaymentOffice := true, noticeSpecifiesPayDaysTimeAndPlace := true} == false)

-- not practicable, seen coming and going, complete (P01): allowed alternative when posting at the place of work is not practicable
#guard (postingViolated {practicableAtPlaceOfWork := false, postedWhereSeenComingAndGoing := true, noticeSpecifiesPayDaysTimeAndPlace := true} == false)

-- not practicable, payment office, complete (P01): office or nearest agency for payment is an allowed location
#guard (postingViolated {practicableAtPlaceOfWork := false, postedAtPaymentOffice := true, noticeSpecifiesPayDaysTimeAndPlace := true} == false)

-- not practicable, nothing posted (P01): no notice posted anywhere
#guard (postingViolated {practicableAtPlaceOfWork := false, noticeSpecifiesPayDaysTimeAndPlace := true} == true)

-- not practicable, seen coming/going, incomplete (P01): notice lacks required contents
#guard (postingViolated {practicableAtPlaceOfWork := false, postedWhereSeenComingAndGoing := true} == true)

-- not practicable, payment office, incomplete (P01): notice lacks required contents
#guard (postingViolated {practicableAtPlaceOfWork := false, postedAtPaymentOffice := true} == true)

-- not practicable, both alternatives, complete (P01): compliant
#guard (postingViolated {practicableAtPlaceOfWork := false, postedWhereSeenComingAndGoing := true, postedAtPaymentOffice := true, noticeSpecifiesPayDaysTimeAndPlace := true} == false)

end CaliforniaLaw.LAB.S207

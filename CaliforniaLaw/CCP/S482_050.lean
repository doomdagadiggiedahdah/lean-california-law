/-!
# Code of Civil Procedure § 482.050

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) If the plaintiff so requests in writing at the time he files his complaint, the clerk of the court with whom the complaint is filed shall not make available to the public the records and documents in such action before either (1) 30 days after the filing of the complaint or (2) the filing pursuant to this title of the return of service of the notice of hearing and any temporary protective order, or of the writ of attachment if issued without notice, whichever event occurs first.

**P02** (b) Notwithstanding subdivision (a), the clerk of the court
shall make the entire file in the action available for inspection at any time to any party named in the complaint or to his attorney.

**P03** (c) The request by plaintiff that the fact of filing of a complaint or application for relief not be made public may take the form of a notation to that effect, made by rubber stamp or other suitable means, at the top of the first page of the complaint filed with the clerk.
-/

/-!
## Choices made where the text is open

- "Before 30 days after the filing": I read the public as able to see the file on day 30 itself (daysSinceFiling >= 30). Confirm how the 30 days are counted.
- If the return or writ is filed on the same day as the request, I treat the records as available that day. Confirm.
- The header has no fact for whether a request made by stamp or notation is valid in form; I treat plaintiffRequestedInWriting as covering (c).
- A return that is filed after the day of the request is treated as not yet filed for that request.
- Public request on the same day the return/writ is filed (daysSinceFiling = returnFiledOnDay): whether the request comes "before" the filing within that day.
-/

/-!
## Points a checker marked as unclear or missing

- the code makes records available on day 30 itself and on the day the return is filed. That is a fair reading of 'before'.
- a written request made after filing, rather than at filing, gives no protection. The single flag plaintiffRequestedInWriting includes the timing in its definition, so this case can only be expressed by setting the flag to false.
-/

namespace CaliforniaLaw.CCP.S482_050

/-- Who is asking to see the records. -/
inductive Requester where
  /-- A party named in the complaint, or that party's attorney (P02). -/
  | partyOrAttorney
  /-- Anyone else, i.e. the public (P01). -/
  | generalPublic
  deriving DecidableEq, Repr

/-- Facts for CCP 482.050. Days are counted from the filing of the complaint (day 0). -/
structure Case where
  /-- Who is asking. -/
  requester : Requester
  /-- P01, P03: the plaintiff requested in writing, at the time of filing the complaint, that the
  records not be made public (a stamp or notation at the top of the first page counts). -/
  plaintiffRequestedInWriting : Bool := false
  /-- Number of days since the complaint was filed, on the day of the request. -/
  daysSinceFiling : Nat := 0
  /-- P01: day (counted from filing) on which the return of service of the notice of hearing and
  any temporary protective order, or the writ of attachment if issued without notice, was filed
  under this title; none if not yet filed. -/
  returnFiledOnDay : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the clerk must make the records and documents in the action available to the
requester on that day. Parties and their attorneys always get the whole file (P02); the public
only once the plaintiff's non-disclosure request, if any, has lapsed: the earlier of 30 days after
filing or the filing of the return/writ (P01). Does NOT cover sealing under other law. -/
-- (a) "If the plaintiff so requests in writing at the time he files his complaint, the clerk ...
-- shall not make available to the public the records and documents in such action before either
-- (1) 30 days after the filing of the complaint or (2) the filing pursuant to this title of the
-- return of service ... or of the writ of attachment if issued without notice, whichever event
-- occurs first."
-- (b) "Notwithstanding subdivision (a), the clerk of the court shall make the entire file in the
-- action available for inspection at any time to any party named in the complaint or to his
-- attorney."
-- (c) a stamp or notation is one way to make the request (the flag covers it).
-- Plainest reading: available on day 30 itself, and on the day the return is filed.
def recordsAvailable (c : Case) : Bool :=
  match c.requester with
  | Requester.partyOrAttorney => true
  | Requester.generalPublic =>
    if c.plaintiffRequestedInWriting then
      decide (30 ≤ c.daysSinceFiling) ||
        (match c.returnFiledOnDay with
          | some d => decide (d ≤ c.daysSinceFiling)
          | none => false)
    else true

#guard recordsAvailable { requester := Requester.partyOrAttorney, plaintiffRequestedInWriting := true, daysSinceFiling := 0 } == true
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := false, daysSinceFiling := 0 } == true
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 0 } == false
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 29 } == false
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 30 } == true
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 31 } == true
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 10, returnFiledOnDay := some 10 } == true
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 9, returnFiledOnDay := some 10 } == false
#guard recordsAvailable { requester := Requester.generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 40, returnFiledOnDay := some 50 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- party, day 0, request made (P02): parties may inspect at any time
#guard (recordsAvailable {requester := .partyOrAttorney, plaintiffRequestedInWriting := true, daysSinceFiling := 0} == true)

-- party, day 15, request made (P02): notwithstanding (a)
#guard (recordsAvailable {requester := .partyOrAttorney, plaintiffRequestedInWriting := true, daysSinceFiling := 15} == true)

-- public, no request, day 0 (P01): restriction only if plaintiff requests
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := false, daysSinceFiling := 0} == true)

-- public, request, day 0 (P01): before 30 days and no return filed
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 0} == false)

-- public, request, day 29 (P01): one under 30 days
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 29} == false)

-- public, request, day 30 (P01): 30 days after filing has arrived; no longer before it
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 30} == true)

-- public, request, day 31 (P01): past 30 days
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 31} == true)

-- public, request, return filed day 5, asked day 6 (P01): return filed first, so restriction ended
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 6, returnFiledOnDay := some 5} == true)

-- public, request, return filed day 5, asked day 4 (P01): before both events
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 4, returnFiledOnDay := some 5} == false)

-- public, request, return filed day 40, asked day 30 (P01): whichever occurs first: 30 days
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 30, returnFiledOnDay := some 40} == true)

-- public, request, return filed day 40, asked day 29 (P01): neither event yet
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 29, returnFiledOnDay := some 40} == false)

-- public, request, return filed day 0, asked day 1 (P01): return filed before the request day
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 1, returnFiledOnDay := some 0} == true)

-- public, request, return filed day 10, asked day 20 (P01): return filed earlier
#guard (recordsAvailable {requester := .generalPublic, plaintiffRequestedInWriting := true, daysSinceFiling := 20, returnFiledOnDay := some 10} == true)

-- public, no request, day 10 (P01): no request, no restriction
#guard (recordsAvailable {requester := .generalPublic, daysSinceFiling := 10} == true)

-- party, no request (P02): parties always
#guard (recordsAvailable {requester := .partyOrAttorney, daysSinceFiling := 3} == true)

-- party, return filed later (P02): parties always
#guard (recordsAvailable {requester := .partyOrAttorney, plaintiffRequestedInWriting := true, daysSinceFiling := 2, returnFiledOnDay := some 9} == true)

end CaliforniaLaw.CCP.S482_050

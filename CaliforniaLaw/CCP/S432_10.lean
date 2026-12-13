/-!
# Code of Civil Procedure § 432.10

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** A party served with a cross-complaint may within 30 days after service move, demur, or otherwise plead to the cross-complaint in the same manner as to an original complaint.
-/

/-!
## Choices made where the text is open

- "within 30 days after service": the service day is not counted, so the last day is serviceDay + 30. This section does not say how days are counted; confirm.
- A response on the same day as service is treated as timely; a response before service is treated as not timely. The text does not address either.
- Calendar days are assumed (no weekend or holiday extension), as the header excludes adjustments.
- A response on the same day as service (day 0 after service): unclear whether that is "within 30 days after service".
- A response dated before the service day: unclear.
-/

/-!
## Points a checker marked as unclear or missing

- whether a response on the day of service itself is 'after service'. The code counts it as timely, which is a fair reading.
- the Case does not record whether the party was actually served with a cross-complaint, or what kind of response was made (move, demur or plead). The code assumes service took place.
-/

namespace CaliforniaLaw.CCP.S432_10

/-- Facts about response to a cross-complaint (CCP 432.10). -/
structure Case where
  /-- P01: the day on which the cross-complaint was served, as a day count (any consistent numbering). -/
  serviceDay : Nat := 0
  /-- P01: the day on which the party moved, demurred, or otherwise pleaded, in the same numbering; none if not yet. -/
  responseDay : Option Nat := none
  deriving DecidableEq, Repr

/-- The last day (same day numbering) on which the served party may move, demur, or plead: 30 days after service (P01). Does NOT cover extensions or court-day adjustments. -/
-- "A party served with a cross-complaint may within 30 days after service move, demur, or
-- otherwise plead to the cross-complaint in the same manner as to an original complaint."
-- Reading: the service day is day 0, so the 30th day after is serviceDay + 30.
def lastDayToRespond (c : Case) : Nat :=
  c.serviceDay + 30

/-- Whether a response was made within 30 days after service (P01); false if no response. -/
-- Reading: a response on the service day itself or any day up to the 30th day after is timely;
-- a response before service is not "after service".
def responseTimely (c : Case) : Bool :=
  match c.responseDay with
  | none => false
  | some d => c.serviceDay ≤ d && d ≤ lastDayToRespond c

#guard lastDayToRespond ({} : Case) = 30
#guard lastDayToRespond ({ serviceDay := 10 } : Case) = 40
#guard responseTimely ({} : Case) = false
#guard responseTimely ({ responseDay := some 30 } : Case) = true
#guard responseTimely ({ responseDay := some 31 } : Case) = false
#guard responseTimely ({ responseDay := some 29 } : Case) = true
#guard responseTimely ({ responseDay := some 0 } : Case) = true
#guard responseTimely ({ serviceDay := 10, responseDay := some 9 } : Case) = false
#guard responseTimely ({ serviceDay := 10, responseDay := some 40 } : Case) = true
#guard responseTimely ({ serviceDay := 10, responseDay := some 41 } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- last day, served day 0 (P01): 30 days after service
#guard (lastDayToRespond {serviceDay := 0} == 30)

-- last day, served day 10 (P01): 10 + 30
#guard (lastDayToRespond {serviceDay := 10} == 40)

-- last day, served day 100 (P01): 100 + 30
#guard (lastDayToRespond {serviceDay := 100} == 130)

-- last day ignores response (P01): 5 + 30
#guard (lastDayToRespond {serviceDay := 5, responseDay := some 50} == 35)

-- response exactly day 30 (P01): within 30 days
#guard (responseTimely {serviceDay := 10, responseDay := some 40} == true)

-- response day 29 (P01): within 30 days
#guard (responseTimely {serviceDay := 10, responseDay := some 39} == true)

-- response day 31 (P01): beyond 30 days
#guard (responseTimely {serviceDay := 10, responseDay := some 41} == false)

-- response next day (P01): within 30 days
#guard (responseTimely {serviceDay := 10, responseDay := some 11} == true)

-- no response (P01): false if no response
#guard (responseTimely {serviceDay := 10, responseDay := (none : Option Nat)} == false)

-- served day 0, response day 30 (P01): exactly 30
#guard (responseTimely {serviceDay := 0, responseDay := some 30} == true)

-- served day 0, response day 31 (P01): 31 days
#guard (responseTimely {serviceDay := 0, responseDay := some 31} == false)

-- long late response (P01): 100 days
#guard (responseTimely {serviceDay := 100, responseDay := some 200} == false)

-- served day 100, response day 130 (P01): exactly 30
#guard (responseTimely {serviceDay := 100, responseDay := some 130} == true)

end CaliforniaLaw.CCP.S432_10

/-!
# Vehicle Code § 21364

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation may authorize an owner of land adjacent to a state highway to erect and maintain signs to indicate the existence of those places where livestock regularly and frequently cross a state highway, and any sign so erected and maintained shall be an official sign.

**P02** The department shall prescribe the size, shape and character of the signs, which shall be uniform.
-/

/-!
## Choices made where the text is open

- "May authorize" is discretionary; mayAuthorize only says the department is allowed to, not that it must.
- Whether a sign is official when it matches the prescribed form but the owner or place would not have been eligible: read as not official.
- Whether a sign not matching the prescribed form loses official status, or the law just requires uniformity: read as not official.
- Whether a sign the department authorized and that matches the prescribed form is still "official" when the owner is not adjacent or livestock do not regularly cross (an authorization the department had no power to give).
-/

/-!
## Points a checker marked as unclear or missing

- isOfficialSign also requires matchesPrescribedForm. P01 makes 'any sign so erected and maintained' official, and P02 only tells the department to prescribe a uniform form; it does not say that a nonconforming authorized sign loses official status. Still, 'so erected' can fairly be read as 'erected in line with the authorization and the department's prescribed form', so I do not count this as a counterexample. Under the narrower reading, isOfficialSign { ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := false } would be true, but the code gives false.
- whether the place is on a *state* highway is folded into ownerOfAdjacentLand/livestockRegularlyCross rather than checked separately.
-/

namespace CaliforniaLaw.VEH.S21364

/-- A livestock-crossing sign proposal (VEH 21364). -/
structure Case where
  /-- The person is an owner of land adjacent to a state highway (P01). -/
  ownerOfAdjacentLand : Bool := false
  /-- Livestock regularly and frequently cross the state highway at the place the sign marks (P01). -/
  livestockRegularlyCross : Bool := false
  /-- The Department of Transportation authorized this owner to erect and maintain the sign (P01). -/
  departmentAuthorized : Bool := false
  /-- The sign matches the size, shape and character the department prescribed (P02). -/
  matchesPrescribedForm : Bool := false
  deriving DecidableEq, Repr

/- "The Department of Transportation may authorize an owner of land adjacent to a state highway to
erect and maintain signs to indicate the existence of those places where livestock regularly and
frequently cross a state highway" -/
/-- True when the department may authorize this owner to erect and maintain a livestock-crossing sign (P01). -/
def mayAuthorize (c : Case) : Bool :=
  c.ownerOfAdjacentLand && c.livestockRegularlyCross

/- "any sign so erected and maintained shall be an official sign." / "The department shall prescribe
the size, shape and character of the signs, which shall be uniform." Official requires authorization
(which itself needs an eligible owner and crossing place) and the prescribed form. -/
/-- True when the sign is an official sign: authorized, erected and maintained by the owner, and matching the prescribed form (P01, P02). -/
def isOfficialSign (c : Case) : Bool :=
  mayAuthorize c && c.departmentAuthorized && c.matchesPrescribedForm

#guard mayAuthorize { ownerOfAdjacentLand := true, livestockRegularlyCross := true } = true
#guard mayAuthorize { ownerOfAdjacentLand := false, livestockRegularlyCross := true } = false
#guard mayAuthorize { ownerOfAdjacentLand := true, livestockRegularlyCross := false } = false
#guard mayAuthorize {} = false
#guard isOfficialSign { ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := true } = true
#guard isOfficialSign { ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := false, matchesPrescribedForm := true } = false
#guard isOfficialSign { ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := false } = false
#guard isOfficialSign { ownerOfAdjacentLand := false, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adjacent owner, livestock cross (P01): both conditions met
#guard (mayAuthorize {ownerOfAdjacentLand := true, livestockRegularlyCross := true} == true)

-- not adjacent owner (P01): must own adjacent land
#guard (mayAuthorize {ownerOfAdjacentLand := false, livestockRegularlyCross := true} == false)

-- livestock do not regularly cross (P01): signs indicate crossing places
#guard (mayAuthorize {ownerOfAdjacentLand := true, livestockRegularlyCross := false} == false)

-- neither condition (P01): no conditions met
#guard (mayAuthorize {} == false)

-- may authorize regardless of prior authorization (P01): authorization power not dependent on other fields
#guard (mayAuthorize {ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := true} == true)

-- official sign: all met (P01 P02): sign so erected and maintained is official
#guard (isOfficialSign {ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := true} == true)

-- not authorized (P01): only a sign so authorized is official
#guard (isOfficialSign {ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := false, matchesPrescribedForm := true} == false)

-- wrong form (P02): must match prescribed form
#guard (isOfficialSign {ownerOfAdjacentLand := true, livestockRegularlyCross := true, departmentAuthorized := true, matchesPrescribedForm := false} == false)

-- nothing (P01 P02): no authorization
#guard (isOfficialSign {} == false)

-- not authorized and wrong form (P01 P02): neither authorization nor form
#guard (isOfficialSign {ownerOfAdjacentLand := true, livestockRegularlyCross := true} == false)

-- authorized but not adjacent owner (P01): authorization flag does not create power
#guard (mayAuthorize {ownerOfAdjacentLand := false, livestockRegularlyCross := true, departmentAuthorized := true} == false)

-- authorized, no crossing (P01): crossing required
#guard (mayAuthorize {ownerOfAdjacentLand := true, livestockRegularlyCross := false, departmentAuthorized := true, matchesPrescribedForm := true} == false)

end CaliforniaLaw.VEH.S21364

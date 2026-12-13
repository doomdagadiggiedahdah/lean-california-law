/-!
# Labor Code § 1198.4

Status: **passed**

## The law

Stats. 1980, Ch. 1083. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** Upon request, the Chief of the Division of Labor Standards Enforcement shall make available to the public any enforcement policy statements or interpretations of orders of the Industrial Welfare Commission.

**P02** Copies of such policy statements shall be furnished to the Industrial Welfare Commission.
-/

/-!
## Choices made where the text is open

- P02 says "such policy statements"; it is unclear whether interpretations of IWC orders must also be furnished to the IWC. I assumed yes (same documents as P01).
- P01 does not say who may request or by when the Chief must respond; I model only the request and the duty, not timing.
- P02 says "such policy statements"; whether interpretations of IWC orders (not policy statements) must also be furnished to the IWC. The header merges both into one flag.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'such policy statements'; the code extends the IWC-furnishing duty to interpretations of IWC orders as well, because one Bool covers both kinds. A narrower reading (policy statements only) is possible, and the facts cannot separate the two kinds.
-/

namespace CaliforniaLaw.LAB.S1198_4

/-- One situation: a document held by the Division of Labor Standards Enforcement and a request for it. -/
structure Case where
  /-- The document is an enforcement policy statement or an interpretation of orders of the Industrial Welfare Commission (P01, P02). -/
  isPolicyOrInterpretation : Bool := true
  /-- A member of the public has requested it (P01). -/
  publicRequestMade : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Chief of the Division must make the document available to the public (P01). `true` means he or she must. Does NOT cover fees, timing, or format. -/
-- P01: "Upon request, the Chief of the Division of Labor Standards Enforcement shall make
-- available to the public any enforcement policy statements or interpretations of orders of
-- the Industrial Welfare Commission."
-- Both conditions are needed: the document is of the covered kind AND a request was made.
def mustMakeAvailableToPublic (c : Case) : Bool :=
  c.isPolicyOrInterpretation && c.publicRequestMade

/-- Whether copies of the document must be furnished to the Industrial Welfare Commission (P02). `true` means they must. Does NOT depend on any public request. -/
-- P02: "Copies of such policy statements shall be furnished to the Industrial Welfare Commission."
-- Plainest reading: "policy statements" covers the same documents as P01 (policy statements
-- and interpretations); no request is needed. Flagged in the open points above.
def mustFurnishToIwc (c : Case) : Bool :=
  c.isPolicyOrInterpretation

#guard mustMakeAvailableToPublic { publicRequestMade := true } == true
#guard mustMakeAvailableToPublic { publicRequestMade := false } == false
#guard mustMakeAvailableToPublic { isPolicyOrInterpretation := false, publicRequestMade := true } == false
#guard mustMakeAvailableToPublic { isPolicyOrInterpretation := false, publicRequestMade := false } == false
#guard mustFurnishToIwc {} == true
#guard mustFurnishToIwc { publicRequestMade := true } == true
#guard mustFurnishToIwc { isPolicyOrInterpretation := false } == false
#guard mustFurnishToIwc { isPolicyOrInterpretation := false, publicRequestMade := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- policy requested (P01): upon request, shall make available
#guard (mustMakeAvailableToPublic {isPolicyOrInterpretation := true, publicRequestMade := true} == true)

-- policy not requested (P01): duty arises upon request
#guard (mustMakeAvailableToPublic {isPolicyOrInterpretation := true, publicRequestMade := false} == false)

-- other document requested (P01): only policy statements or interpretations
#guard (mustMakeAvailableToPublic {isPolicyOrInterpretation := false, publicRequestMade := true} == false)

-- other document not requested (P01): neither condition
#guard (mustMakeAvailableToPublic {isPolicyOrInterpretation := false, publicRequestMade := false} == false)

-- default case availability (P01): default no request
#guard (mustMakeAvailableToPublic {} == false)

-- furnish policy, requested (P02): copies shall be furnished
#guard (mustFurnishToIwc {isPolicyOrInterpretation := true, publicRequestMade := true} == true)

-- furnish policy, not requested (P02): no request needed for IWC copies
#guard (mustFurnishToIwc {isPolicyOrInterpretation := true, publicRequestMade := false} == true)

-- furnish other document (P02): only policy statements
#guard (mustFurnishToIwc {isPolicyOrInterpretation := false, publicRequestMade := true} == false)

-- furnish other document, no request (P02): not a policy statement
#guard (mustFurnishToIwc {isPolicyOrInterpretation := false} == false)

-- default case furnish (P02): default is a policy document
#guard (mustFurnishToIwc {} == true)

-- requested policy: both duties (P01 P02): both apply
#guard ((mustMakeAvailableToPublic {publicRequestMade := true} && mustFurnishToIwc {publicRequestMade := true}) == true)

-- unrequested policy: only IWC (P01 P02): IWC duty independent of request
#guard ((mustFurnishToIwc {} && !mustMakeAvailableToPublic {}) == true)

end CaliforniaLaw.LAB.S1198_4

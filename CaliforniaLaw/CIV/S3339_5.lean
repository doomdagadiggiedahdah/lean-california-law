/-!
# Civil Code § 3339.5

Status: **passed**

## The law

Stats. 2015, Ch. 151, Sec. 1 (AB 560, 2015-16 session). In force from 2016-01-01.

**P01** (a) The immigration status of a minor child seeking recovery under any applicable law is irrelevant to the issues of liability or remedy, except for employment-related prospective injunctive relief that would directly violate federal law.

**P02** (b) Discovery or other inquiry in a civil action or proceeding relating to a minor child’s immigration status shall not be permitted except where the minor
child’s claims place the minor child’s immigration status directly in contention or the person seeking to make this inquiry has shown by clear and convincing evidence that the inquiry is necessary in order to comply with federal immigration law.

**P03** (c) The provisions of this section are declaratory of existing law.

**P04** (d) The express application of this act to minors is not intended to imply that adults are not likewise protected by existing law in the same circumstances.
-/

/-!
## Choices made where the text is open

- P04 says adults are not implied to be unprotected; this section gives adults no rule, so both functions return 0 for non-minors. Whether adults are protected by other law is not decided here.
- P01 exception: it is unclear whether the exception for injunctive relief that would violate federal law removes the irrelevance rule only for that relief or for the whole claim. I applied it to the whole case where that relief is sought.
- P02: the inquiry bar is not tied to the P01 exception; I bar inquiry for any minor child unless one of the two P02 exceptions applies.
- "directly in contention" and "necessary to comply with federal immigration law" are for a court; the header gives them as facts.
-/

/-!
## Points a checker marked as unclear or missing

- inquiry_barred requires the minor to be the claimant. P02 bars inquiry into 'a minor child's immigration status' in any civil action, so it could also cover a minor who is a witness or non-party. But its exception speaks of 'the minor child's claims', which supports the claimant reading the code chose.
- P01's exception is treated as one combined fact: employment-related, prospective, injunctive, and directly violating federal law. That fits the text.
-/

namespace CaliforniaLaw.CIV.S3339_5

/-- Facts about a minor child's immigration status in a civil matter (CIV 3339.5). -/
structure Case where
  /-- The person seeking recovery is a minor child (P01-P02). -/
  claimantIsMinorChild : Bool := false
  /-- The relief sought is employment-related prospective injunctive relief that would directly violate federal law (P01). -/
  employmentInjunctiveReliefViolatingFederalLaw : Bool := false
  /-- The minor child's claims place the minor child's immigration status directly in contention (P02). -/
  claimsPutStatusInContention : Bool := false
  /-- The person seeking the inquiry has shown by clear and convincing evidence that the inquiry is necessary to comply with federal immigration law (P02). -/
  clearAndConvincingNecessaryForFederalCompliance : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the minor child's immigration status is irrelevant to liability and remedy under this section, else 0 (P01).
Adults are not covered by this section's text (P04). -/
/- Law (P01): "The immigration status of a minor child seeking recovery under any applicable law is irrelevant to the issues of liability or remedy, except for employment-related prospective injunctive relief that would directly violate federal law." -/
def status_irrelevant (c : Case) : Nat :=
  if c.claimantIsMinorChild && !c.employmentInjunctiveReliefViolatingFederalLaw then 1 else 0

/-- 1 if discovery or other inquiry in a civil action into the minor child's immigration status is barred by this section, else 0 (P02). -/
/- Law (P02): "Discovery or other inquiry ... relating to a minor child's immigration status shall not be permitted except where the minor child's claims place the minor child's immigration status directly in contention or the person seeking to make this inquiry has shown by clear and convincing evidence that the inquiry is necessary in order to comply with federal immigration law."
   The two exceptions are joined by "or": either one lifts the bar. -/
def inquiry_barred (c : Case) : Nat :=
  if c.claimantIsMinorChild &&
     !(c.claimsPutStatusInContention || c.clearAndConvincingNecessaryForFederalCompliance) then 1 else 0

#guard status_irrelevant { claimantIsMinorChild := true } = 1
#guard status_irrelevant { claimantIsMinorChild := true, employmentInjunctiveReliefViolatingFederalLaw := true } = 0
#guard status_irrelevant { claimantIsMinorChild := false } = 0
#guard status_irrelevant { claimantIsMinorChild := false, employmentInjunctiveReliefViolatingFederalLaw := true } = 0
#guard inquiry_barred { claimantIsMinorChild := true } = 1
#guard inquiry_barred { claimantIsMinorChild := true, claimsPutStatusInContention := true } = 0
#guard inquiry_barred { claimantIsMinorChild := true, clearAndConvincingNecessaryForFederalCompliance := true } = 0
#guard inquiry_barred { claimantIsMinorChild := true, claimsPutStatusInContention := true, clearAndConvincingNecessaryForFederalCompliance := true } = 0
#guard inquiry_barred { claimantIsMinorChild := false } = 0
#guard inquiry_barred { claimantIsMinorChild := true, employmentInjunctiveReliefViolatingFederalLaw := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minor, ordinary claim (P01): irrelevant
#guard (status_irrelevant {claimantIsMinorChild := true} == 1)

-- minor, employment injunction violating federal law (P01): exception
#guard (status_irrelevant {claimantIsMinorChild := true, employmentInjunctiveReliefViolatingFederalLaw := true} == 0)

-- adult (P01 P04): section covers minors
#guard (status_irrelevant {} == 0)

-- minor, contention does not affect relevance (P01): P01 exception is only injunctive relief
#guard (status_irrelevant {claimantIsMinorChild := true, claimsPutStatusInContention := true} == 1)

-- minor, inquiry no exception (P02): not permitted
#guard (inquiry_barred {claimantIsMinorChild := true} == 1)

-- minor, claims put status in contention (P02): exception
#guard (inquiry_barred {claimantIsMinorChild := true, claimsPutStatusInContention := true} == 0)

-- minor, clear and convincing (P02): exception
#guard (inquiry_barred {claimantIsMinorChild := true, clearAndConvincingNecessaryForFederalCompliance := true} == 0)

-- minor, both exceptions (P02): exceptions
#guard (inquiry_barred {claimantIsMinorChild := true, claimsPutStatusInContention := true, clearAndConvincingNecessaryForFederalCompliance := true} == 0)

-- minor, injunction only (P02): P02 exceptions do not include it
#guard (inquiry_barred {claimantIsMinorChild := true, employmentInjunctiveReliefViolatingFederalLaw := true} == 1)

-- adult inquiry (P02 P04): section applies to minors
#guard (inquiry_barred {} == 0)

-- adult, clear and convincing (P02): not barred by this section
#guard (inquiry_barred {clearAndConvincingNecessaryForFederalCompliance := true} == 0)

-- adult, injunction (P01): not a minor
#guard (status_irrelevant {employmentInjunctiveReliefViolatingFederalLaw := true} == 0)

end CaliforniaLaw.CIV.S3339_5

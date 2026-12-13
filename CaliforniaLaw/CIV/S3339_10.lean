/-!
# Civil Code § 3339.10

Status: **passed**

## The law

Stats. 2017, Ch. 489, Sec. 7 (AB 291, 2017-18 session). In force from 2018-01-01.

**P01** (a) The immigration or citizenship status of any person is irrelevant to any issue of liability or remedy under Chapter 2 (commencing with Section 1940) of Title 5 of Part 4 of Division 3, Chapter 2 (commencing with Section 789) of Title 2 of Part 2 of Division 2 of this code, or under Chapter 4 (commencing with Section 1159) of Title 3 of Part 3 of the Code of Civil Procedure, or in any civil action involving a tenant’s housing rights.

**P02** (b) (1) In proceedings or discovery undertaken in a civil action to enforce Chapter 2 (commencing with Section 1940) of Title 5 of Part 4 of Division 3, Chapter 2 (commencing with Section 789) of Title 2 of Part 2 of Division 2 of this code, or under Chapter 4 (commencing with Section 1159) of Title 3 of Part 3 of the Code of Civil Procedure, or in any civil action involving a tenant’s housing rights, no inquiry shall be permitted into a person’s immigration or citizenship status, except as follows:

**P03** (A) The tenant’s claims or defenses raised place the person’s immigration or citizenship status directly in contention.

**P04** (B) The person seeking to make this inquiry demonstrates by clear and convincing evidence that this inquiry is necessary in order to comply with federal immigration law.

**P05** (2) The assertion of an affirmative defense to an unlawful detainer action under Section 1161.4 of the Code of Civil Procedure does not constitute cause under this subdivision for discovery or other inquiry into that person’s immigration or citizenship status.
-/

/-!
## Choices made where the text is open

- P05 says the 1161.4 defense is not "cause under this subdivision for discovery or other inquiry". It is unclear whether this blocks only the "directly in contention" exception (A) or also the clear-and-convincing exception (B). I applied it to (A) only.
- P03 and P04 are listed as exceptions A and B; I read them as alternatives (either is enough), not both required.
- "Directly in contention" and "necessary to comply with federal immigration law" are left to a court; the header gives them as facts.
- P01 says status is irrelevant to liability or remedy "in any civil action involving a tenant's housing rights"; the header folds this into one `coveredAction` fact.
-/

/-!
## Points a checker marked as unclear or missing

- P05 is read as removing only exception (A) when the 1161.4 defense is the sole basis, while exception (B) (clear and convincing showing) still applies. P05 says the defense 'does not constitute cause', and that does not block a separate federal-law showing, so this is a fair reading.
- A single coveredAction flag stands in for both P01 (liability or remedy under the listed chapters) and P02 (proceedings to enforce them). The two lists are the same.
-/

namespace CaliforniaLaw.CIV.S3339_10

/-- Facts about a civil proceeding and a possible inquiry into immigration or citizenship status (CIV 3339.10). -/
structure Case where
  /-- The proceeding or discovery is in a civil action to enforce Civ. Code ch. 2 (1940 ff.) of Title 5, Part 4, Div. 3; Civ. Code ch. 2 (789 ff.), Title 2, Part 2, Div. 2; CCP ch. 4 (1159 ff.); or any civil action involving a tenant's housing rights (P01, P02). -/
  coveredAction : Bool := false
  /-- The tenant's own claims or defenses place the person's immigration or citizenship status directly in contention (P03). -/
  tenantClaimsPlaceStatusInContention : Bool := false
  /-- The only reason status is said to be in contention is that the tenant asserted an affirmative defense to an unlawful detainer action under CCP 1161.4 (P05). -/
  contentionOnlyFrom1161_4Defense : Bool := false
  /-- The person seeking the inquiry shows, by clear and convincing evidence, that the inquiry is necessary to comply with federal immigration law (P04). -/
  clearAndConvincingNeededForFederalLaw : Bool := false
  deriving DecidableEq, Repr

/-- 1 if an inquiry in proceedings or discovery into a person's immigration or citizenship status is permitted, else 0. In a covered action it is barred unless an exception applies: the tenant's claims or defenses put status directly in contention (not counting the 1161.4 defense alone), or the clear-and-convincing showing is made (P02-P05). For an action not covered, this section does not bar it (1).
Does NOT cover other rules of discovery. -/
/- Law (P02): "no inquiry shall be permitted into a person's immigration or citizenship status, except as follows: (A) The tenant's claims or defenses raised place the person's immigration or citizenship status directly in contention. (B) The person seeking to make this inquiry demonstrates by clear and convincing evidence that this inquiry is necessary in order to comply with federal immigration law."
   Law (P05): "The assertion of an affirmative defense to an unlawful detainer action under Section 1161.4 ... does not constitute cause under this subdivision for discovery or other inquiry".
   Reading: (A) and (B) are alternatives ("except as follows"). The 1161.4 rule removes only the contention exception (A) when that defense is the sole basis; the clear-and-convincing exception (B) still stands (see the open points above). -/
def inquiry_permitted (c : Case) : Nat :=
  if c.coveredAction then
    if (c.tenantClaimsPlaceStatusInContention && !c.contentionOnlyFrom1161_4Defense) ||
       c.clearAndConvincingNeededForFederalLaw then 1 else 0
  else 1

/-- 1 if the person's immigration or citizenship status may be relevant to liability or remedy, else 0. In a covered action it is irrelevant (P01), so 0; in other actions this section says nothing (1).
Does NOT cover inquiry in discovery. -/
/- Law (P01): "The immigration or citizenship status of any person is irrelevant to any issue of liability or remedy under [the listed chapters] or in any civil action involving a tenant's housing rights." -/
def status_relevant_to_liability_or_remedy (c : Case) : Nat :=
  if c.coveredAction then 0 else 1

#guard inquiry_permitted {} = 1
#guard inquiry_permitted { coveredAction := true } = 0
#guard inquiry_permitted { coveredAction := true, tenantClaimsPlaceStatusInContention := true } = 1
#guard inquiry_permitted { coveredAction := true, tenantClaimsPlaceStatusInContention := true, contentionOnlyFrom1161_4Defense := true } = 0
#guard inquiry_permitted { coveredAction := true, clearAndConvincingNeededForFederalLaw := true } = 1
#guard inquiry_permitted { coveredAction := true, tenantClaimsPlaceStatusInContention := true, contentionOnlyFrom1161_4Defense := true, clearAndConvincingNeededForFederalLaw := true } = 1
#guard inquiry_permitted { coveredAction := true, contentionOnlyFrom1161_4Defense := true } = 0
#guard status_relevant_to_liability_or_remedy {} = 1
#guard status_relevant_to_liability_or_remedy { coveredAction := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not covered (P02): section does not bar
#guard (inquiry_permitted {} == 1)

-- covered, no exception (P02): no inquiry permitted
#guard (inquiry_permitted {coveredAction := true} == 0)

-- covered, tenant puts status in contention (P02 P03): exception A
#guard (inquiry_permitted {coveredAction := true, tenantClaimsPlaceStatusInContention := true} == 1)

-- covered, only 1161.4 defense (P03 P05): 1161.4 defense is not cause
#guard (inquiry_permitted {coveredAction := true, tenantClaimsPlaceStatusInContention := true, contentionOnlyFrom1161_4Defense := true} == 0)

-- covered, 1161.4 plus clear and convincing (P04 P05): exception B independent
#guard (inquiry_permitted {coveredAction := true, tenantClaimsPlaceStatusInContention := true, contentionOnlyFrom1161_4Defense := true, clearAndConvincingNeededForFederalLaw := true} == 1)

-- covered, clear and convincing (P04): exception B
#guard (inquiry_permitted {coveredAction := true, clearAndConvincingNeededForFederalLaw := true} == 1)

-- covered, 1161.4 flag without contention (P05): no exception
#guard (inquiry_permitted {coveredAction := true, contentionOnlyFrom1161_4Defense := true} == 0)

-- not covered, 1161.4 (P02): not covered
#guard (inquiry_permitted {tenantClaimsPlaceStatusInContention := true, contentionOnlyFrom1161_4Defense := true} == 1)

-- relevance, covered (P01): irrelevant
#guard (status_relevant_to_liability_or_remedy {coveredAction := true} == 0)

-- relevance, not covered (P01): section silent
#guard (status_relevant_to_liability_or_remedy {} == 1)

-- relevance, covered, contention (P01 P03): discovery exceptions do not change P01
#guard (status_relevant_to_liability_or_remedy {coveredAction := true, tenantClaimsPlaceStatusInContention := true} == 0)

-- relevance, covered, clear and convincing (P01 P04): P01 has no exceptions
#guard (status_relevant_to_liability_or_remedy {coveredAction := true, clearAndConvincingNeededForFederalLaw := true} == 0)

end CaliforniaLaw.CIV.S3339_10

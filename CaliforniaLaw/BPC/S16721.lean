/-!
# Business and Professions Code § 16721

Status: **passed**

## The law

Stats. 2007, Ch. 568, Sec. 3 (AB 14, 2007-08 session). In force from 2008-01-01.

**P01** Recognizing that the California Constitution prohibits a person from being disqualified from entering or pursuing a business, profession, vocation, or employment because of sex, race, creed, color, or national or ethnic origin, and guarantees the free exercise and enjoyment of religion without discrimination or preference; and recognizing that these and other basic, fundamental constitutional principles are directly affected and denigrated by certain ongoing practices in the business and commercial world, it is necessary that provisions protecting and enhancing a
person’s right to enter or pursue business and to freely exercise and enjoy religion, consistent with law, be established.

**P02** (a) No person within the jurisdiction of this state shall be excluded from a business transaction on the basis of a policy expressed in any document or writing and imposed by a third party where that policy requires discrimination against that person on the basis of any characteristic listed or defined in subdivision (b) or (e) of Section 51 of the Civil Code or on the basis that the person conducts or has conducted business in a particular location.

**P03** (b) No person within the jurisdiction of this state shall require another person to be excluded, or be required to exclude another person, from a business transaction on the basis of a policy expressed in any document or writing that requires discrimination against that other person on the basis of any
characteristic listed or defined in subdivision (b) or (e) of Section 51 of the Civil Code or on the basis that the person conducts or has conducted business in a particular location.

**P04** (c) Any violation of any provision of this section is a conspiracy against trade.

**P05** (d) Nothing in this section shall be construed to prohibit any person, on this basis of his or her individual ideology or preferences, from doing business or refusing to do business with any other person consistent with law.
-/

/-!
## Choices made where the text is open

- Subdivision (b) does not say the policy must be imposed by a third party (only (a) does). I did not require it in (b).
- Subdivision (d) saves a refusal only if it is the actor's own ideology or preference AND consistent with law, as the header fields suggest. It is applied to both (a) and (b). Is that intended, in particular for an excluded person under (a) who has no refusal of their own?
- Subdivision (b) "or be required to exclude another person" treats being required as a violation by the person required; I followed the text literally.
- "on this basis of" in (d) looks like a typo for "on the basis of"; read that way.
- Whether P05 saves conduct that otherwise meets every element of (a) or (b): "consistent with law" may itself exclude conduct that this section forbids, so own-preference plus consistent-with-law alongside full (a)/(b) facts is not forced.
- Whether a third party's written policy must be the one in play under (b) the way it is under (a); (b) cases were written only where the third-party flag does not matter.
-/

/-!
## Points a checker marked as unclear or missing

- The P05 saving clause is applied to violations under both (a) and (b), and it needs both 'own ideology/preference' and 'consistent with law'. Conduct that violates (a) or (b) is arguably not 'consistent with law', and an exclusion 'on the basis of' a written policy is arguably not based on individual preference. That makes the interaction circular. The code's choice to let both flags together save the conduct is one fair reading.
- (a) does not require the excluding actor to be within the jurisdiction, only the excluded person. (b) requires the actor to be within the jurisdiction. The code follows this split.
- conductYear < 2008 gives no violation, based on the header's in-force date. This is metadata rather than section text, but it is reasonable.
- P04 (any violation is a conspiracy against trade) has no separate output. isViolation stands in for it.
-/

namespace CaliforniaLaw.BPC.S16721

/-- A business-transaction exclusion in light of a written policy (P02-P05). -/
structure Case where
  /-- Year the conduct happened. The section is in force from 2008-01-01 (header). -/
  conductYear : Nat := 2008
  /-- The policy is expressed in a document or writing (P02, P03). -/
  policyInWriting : Bool := false
  /-- The policy is imposed by a third party (P02). -/
  policyImposedByThirdParty : Bool := false
  /-- The policy requires discrimination on the basis of a characteristic listed or defined in Civil Code 51(b) or (e) (one yes/no, defined by that section) (P02, P03). -/
  basedOnSection51Characteristic : Bool := false
  /-- The policy requires discrimination because the person conducts or has conducted business in a particular location (P02, P03). -/
  basedOnBusinessLocation : Bool := false
  /-- Subdivision (a): the excluded person is within the jurisdiction of this state (P02). -/
  excludedPersonWithinJurisdiction : Bool := false
  /-- Subdivision (a): that person was actually excluded from a business transaction under the policy (P02). -/
  personExcluded : Bool := false
  /-- Subdivision (b): the actor is within the jurisdiction of this state (P03). -/
  actorWithinJurisdiction : Bool := false
  /-- Subdivision (b), active branch: the actor requires another person to be excluded from a business transaction under the policy (P03). -/
  actorRequiresAnotherBeExcluded : Bool := false
  /-- Subdivision (b), passive branch: the actor is required (by another) to exclude another person from a business transaction under the policy (P03). -/
  actorIsRequiredToExclude : Bool := false
  /-- The actor's refusal to do business rests on their own individual ideology or preferences, not merely on following the written policy (P05). -/
  refusalIsActorsOwnIdeologyOrPreference : Bool := false
  /-- The refusal is consistent with law (one yes/no left to other law) (P05). -/
  refusalConsistentWithLaw : Bool := false
  deriving DecidableEq, Repr

/-- True when the conduct violates subdivision (a) (excluded person within jurisdiction, written third-party policy requiring discrimination on a Section 51 characteristic or business location, person excluded) or subdivision (b) (actor within jurisdiction requires exclusion or is required to exclude, under such a written policy) (P02, P03), the conduct is in or after 2008, and it is not saved by the individual ideology/preference clause (own preference and consistent with law) (P05). A violation is a conspiracy against trade (P04). Does NOT cover remedies. -/
/- (a) "No person within the jurisdiction of this state shall be excluded from a business transaction on the basis of a policy
   expressed in any document or writing and imposed by a third party where that policy requires discrimination against that
   person on the basis of any characteristic listed or defined in subdivision (b) or (e) of Section 51 of the Civil Code or on the
   basis that the person conducts or has conducted business in a particular location."
   (b) "No person within the jurisdiction of this state shall require another person to be excluded, or be required to exclude
   another person, from a business transaction on the basis of a policy expressed in any document or writing that requires
   discrimination ..." (the third-party wording is only in (a), so (b) does not require it)
   (c) "Any violation of any provision of this section is a conspiracy against trade."
   (d) "Nothing in this section shall be construed to prohibit any person, on this basis of his or her individual ideology or
   preferences, from doing business or refusing to do business with any other person consistent with law."
   The (d) saving needs BOTH own ideology/preference AND consistency with law. -/
def isViolation (c : Case) : Bool :=
  let characteristic := c.basedOnSection51Characteristic || c.basedOnBusinessLocation
  let violationA :=
    c.policyInWriting && c.policyImposedByThirdParty && characteristic
      && c.excludedPersonWithinJurisdiction && c.personExcluded
  let violationB :=
    c.policyInWriting && characteristic && c.actorWithinJurisdiction
      && (c.actorRequiresAnotherBeExcluded || c.actorIsRequiredToExclude)
  let saved := c.refusalIsActorsOwnIdeologyOrPreference && c.refusalConsistentWithLaw
  decide (2008 ≤ c.conductYear) && (violationA || violationB) && !saved

def bpc16721A : Case :=
  { policyInWriting := true, policyImposedByThirdParty := true, basedOnSection51Characteristic := true,
    excludedPersonWithinJurisdiction := true, personExcluded := true }

def bpc16721B : Case :=
  { policyInWriting := true, basedOnBusinessLocation := true, actorWithinJurisdiction := true,
    actorRequiresAnotherBeExcluded := true }

#guard isViolation {} == false
#guard isViolation bpc16721A == true
#guard isViolation { bpc16721A with conductYear := 2007 } == false
#guard isViolation { bpc16721A with conductYear := 2009 } == true
#guard isViolation { bpc16721A with policyImposedByThirdParty := false } == false
#guard isViolation { bpc16721A with policyInWriting := false } == false
#guard isViolation { bpc16721A with personExcluded := false } == false
#guard isViolation { bpc16721A with basedOnSection51Characteristic := false } == false
#guard isViolation { bpc16721A with basedOnSection51Characteristic := false, basedOnBusinessLocation := true } == true
#guard isViolation { bpc16721A with refusalIsActorsOwnIdeologyOrPreference := true, refusalConsistentWithLaw := true } == false
#guard isViolation { bpc16721A with refusalIsActorsOwnIdeologyOrPreference := true } == true
#guard isViolation { bpc16721A with refusalConsistentWithLaw := true } == true
#guard isViolation bpc16721B == true
#guard isViolation { bpc16721B with actorRequiresAnotherBeExcluded := false } == false
#guard isViolation { bpc16721B with actorRequiresAnotherBeExcluded := false, actorIsRequiredToExclude := true } == true
#guard isViolation { bpc16721B with actorWithinJurisdiction := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) full, Section 51 basis, 2008 (P02): all (a) elements, first year in force
#guard (isViolation {conductYear := 2008, policyInWriting := true, policyImposedByThirdParty := true, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == true)

-- (a) full, 2007 (P02): before 2008-01-01 the section was not in force
#guard (isViolation {conductYear := 2007, policyInWriting := true, policyImposedByThirdParty := true, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == false)

-- (a) full, 2009 (P02): after start
#guard (isViolation {conductYear := 2009, policyInWriting := true, policyImposedByThirdParty := true, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == true)

-- (a) location basis (P02): business in a particular location is a listed basis
#guard (isViolation {policyInWriting := true, policyImposedByThirdParty := true, basedOnBusinessLocation := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == true)

-- (a) no listed basis (P02): policy must require discrimination on a listed basis
#guard (isViolation {policyInWriting := true, policyImposedByThirdParty := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == false)

-- (a) policy not in writing (P02): policy must be expressed in a document or writing
#guard (isViolation {policyInWriting := false, policyImposedByThirdParty := true, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == false)

-- (a) not third-party policy (P02): (a) requires policy imposed by a third party, and (b) facts are absent
#guard (isViolation {policyInWriting := true, policyImposedByThirdParty := false, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := true, personExcluded := true} == false)

-- (a) person outside jurisdiction (P02): person must be within jurisdiction
#guard (isViolation {policyInWriting := true, policyImposedByThirdParty := true, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := false, personExcluded := true} == false)

-- (a) no exclusion (P02): no one excluded
#guard (isViolation {policyInWriting := true, policyImposedByThirdParty := true, basedOnSection51Characteristic := true, excludedPersonWithinJurisdiction := true, personExcluded := false} == false)

-- (b) actor requires exclusion, no third party (P03): (b) has no third-party element
#guard (isViolation {policyInWriting := true, basedOnSection51Characteristic := true, actorWithinJurisdiction := true, actorRequiresAnotherBeExcluded := true} == true)

-- (b) actor is required to exclude (P03): passive branch of (b)
#guard (isViolation {policyInWriting := true, basedOnBusinessLocation := true, actorWithinJurisdiction := true, actorIsRequiredToExclude := true} == true)

-- (b) actor outside jurisdiction (P03): actor must be within jurisdiction
#guard (isViolation {policyInWriting := true, basedOnSection51Characteristic := true, actorWithinJurisdiction := false, actorRequiresAnotherBeExcluded := true} == false)

-- (b) not in writing (P03): policy must be in writing
#guard (isViolation {policyInWriting := false, basedOnSection51Characteristic := true, actorWithinJurisdiction := true, actorRequiresAnotherBeExcluded := true} == false)

-- (b) no listed basis (P03): no listed basis
#guard (isViolation {policyInWriting := true, actorWithinJurisdiction := true, actorRequiresAnotherBeExcluded := true} == false)

-- (b) within jurisdiction, no requiring (P03): neither branch of (b)
#guard (isViolation {policyInWriting := true, basedOnSection51Characteristic := true, actorWithinJurisdiction := true} == false)

-- (b) 2007 (P03): before in force
#guard (isViolation {conductYear := 2007, policyInWriting := true, basedOnSection51Characteristic := true, actorWithinJurisdiction := true, actorRequiresAnotherBeExcluded := true} == false)

-- own preference only, no policy (P05): refusing on own preference consistent with law is not prohibited
#guard (isViolation {refusalIsActorsOwnIdeologyOrPreference := true, refusalConsistentWithLaw := true, actorWithinJurisdiction := true} == false)

-- all defaults (P02 P03): no elements
#guard (isViolation {} == false)

end CaliforniaLaw.BPC.S16721

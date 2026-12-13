/-!
# Business and Professions Code § 17555

Status: **passed**

## The law

Stats. 1995, Ch. 772, Sec. 2 (SB 142, 1995-96 session). In force from 1996-01-01.

**P01** In addition to other requirements and prohibitions of this article, it is a violation of this article for an educational travel organization to place or use any misleading or untruthful advertising or statements or make a substantial misrepresentation in conducting an educational travel program.
-/

/-!
## Choices made where the text is open

- "Misleading or untruthful" and "substantial" misrepresentation are left to a court; the header supplies them as plain facts, so they are taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- it is ambiguous whether 'in conducting an educational travel program' modifies the advertising clause as well as the misrepresentation clause.
- there is no fact for whether the conduct occurred 'in conducting an educational travel program'. Advertising placed outside such a program would still count as a violation in the code.
-/

namespace CaliforniaLaw.BPC.S17555

/-- Facts for BPC 17555 (educational travel organization misrepresentation). -/
structure Case where
  /-- P01: the actor is an educational travel organization (the section applies only to such organizations). -/
  isEducationalTravelOrganization : Bool := false
  /-- P01: the actor placed or used misleading or untruthful advertising or statements. -/
  misleadingOrUntruthfulAdvertising : Bool := false
  /-- P01: the actor made a substantial misrepresentation in conducting an educational travel program. -/
  substantialMisrepresentation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the actor violated the article under P01 (true = violation). Does NOT cover penalties or other violations of the article. -/
-- "it is a violation of this article for an educational travel organization to place or use any
--  misleading or untruthful advertising or statements or make a substantial misrepresentation
--  in conducting an educational travel program."
-- The "or" joins the two kinds of conduct; either suffices. Both attach to the organization.
def isViolation (c : Case) : Bool :=
  c.isEducationalTravelOrganization
    && (c.misleadingOrUntruthfulAdvertising || c.substantialMisrepresentation)

#guard isViolation { isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true } == true
#guard isViolation { isEducationalTravelOrganization := true, substantialMisrepresentation := true } == true
#guard isViolation { isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true, substantialMisrepresentation := true } == true
#guard isViolation { isEducationalTravelOrganization := true } == false
#guard isViolation { misleadingOrUntruthfulAdvertising := true } == false
#guard isViolation { substantialMisrepresentation := true } == false
#guard isViolation { misleadingOrUntruthfulAdvertising := true, substantialMisrepresentation := true } == false
#guard isViolation {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ETO misleading ad (P01): misleading advertising
#guard (isViolation {isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true} == true)

-- ETO substantial misrepresentation (P01): substantial misrepresentation
#guard (isViolation {isEducationalTravelOrganization := true, substantialMisrepresentation := true} == true)

-- ETO both (P01): either suffices
#guard (isViolation {isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true, substantialMisrepresentation := true} == true)

-- ETO neither (P01): no prohibited conduct
#guard (isViolation {isEducationalTravelOrganization := true} == false)

-- not ETO, both (P01): applies only to educational travel organizations
#guard (isViolation {misleadingOrUntruthfulAdvertising := true, substantialMisrepresentation := true} == false)

-- not ETO, misleading only (P01): applies only to educational travel organizations
#guard (isViolation {misleadingOrUntruthfulAdvertising := true} == false)

-- not ETO, misrepresentation only (P01): applies only to educational travel organizations
#guard (isViolation {substantialMisrepresentation := true} == false)

-- nothing (P01): no facts
#guard (isViolation {} == false)

-- adding misrepresentation to misleading ad changes nothing (P01): each is independently a violation
#guard (isViolation {isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true} == isViolation {isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true, substantialMisrepresentation := true})

-- ETO status decides for misleading ad (P01): only ETOs are covered
#guard (isViolation {isEducationalTravelOrganization := true, misleadingOrUntruthfulAdvertising := true} != isViolation {misleadingOrUntruthfulAdvertising := true})

-- ETO status decides for misrepresentation (P01): only ETOs are covered
#guard (isViolation {isEducationalTravelOrganization := true, substantialMisrepresentation := true} != isViolation {substantialMisrepresentation := true})

-- ETO alone is not a violation (P01): status alone is not conduct
#guard ((!isViolation {isEducationalTravelOrganization := true}) == true)

end CaliforniaLaw.BPC.S17555

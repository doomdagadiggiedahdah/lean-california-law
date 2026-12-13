/-!
# Code of Civil Procedure § 484.350

Status: **passed**

## The law

Stats. 1998, Ch. 932, Sec. 15 (AB 1094, 1997-98 session). In force from 1999-01-01.

**P01** (a) If the defendant claims that the property described in the plaintiff’s application, or a portion of such property, is exempt from attachment, the defendant may claim the exemption as provided in this section.

**P02** If the defendant fails to make a claim with respect to personal property, or makes a claim with respect to real or personal property but fails to prove that the property is exempt, the defendant may not later claim the exemption except as provided in Section 482.100.

**P03** (b) The claim of exemption shall:

**P04** (1) Describe the property claimed to be exempt.

**P05** (2) Specify the statute section supporting the claim.

**P06** (c) The claim of exemption shall be accompanied by an affidavit supporting any factual issues raised by the claim and points and authorities supporting any legal issues raised.

**P07** (d) The claim of exemption, together with any supporting affidavit and points and authorities, shall be filed and served on the plaintiff not less than five court days before the date set for the hearing.
-/

/-!
## Choices made where the text is open

- P02 "or": I read it as two separate bars: (no claim on personal property) or (claim on real or personal property not proved). No bar arises for real property with no claim. Confirm.
- P02: a claim that was made and proved exempt returns "may claim later = true" (no bar); the section does not say what happens afterwards.
- claimMeetsRequirements does not test whether a claim was made at all; I followed the header description, which lists only (b)-(d).
- P07 "not less than five court days": filing and service are each tested as 5 or more court days before the hearing, which means exactly five passes.
- P06: the affidavit and the points and authorities are each required only if factual or legal issues are raised (header flags).
- Section 482.100 is outside this section; the header has one yes/no field for it.
-/

namespace CaliforniaLaw.CCP.S484_350

/-- Kind of property claimed exempt (P02). -/
inductive PropKind where
  /-- Real property. -/
  | real
  /-- Personal property. -/
  | personal
  deriving DecidableEq, Repr

/-- Facts about a defendant's exemption claim against attachment. -/
structure Case where
  /-- Kind of property at issue (P02). -/
  kind : PropKind := PropKind.personal
  /-- The defendant made a claim of exemption for the property (P01, P02). -/
  claimMade : Bool := false
  /-- The claim describes the property claimed exempt (P04). -/
  describesProperty : Bool := false
  /-- The claim specifies the statute section supporting it (P05). -/
  specifiesStatute : Bool := false
  /-- The claim raises one or more factual issues, so an affidavit is needed (P06). -/
  raisesFactualIssues : Bool := false
  /-- The claim raises one or more legal issues, so points and authorities are needed (P06). -/
  raisesLegalIssues : Bool := false
  /-- An affidavit supporting the factual issues accompanies the claim (P06). Irrelevant if no factual issues are raised. -/
  hasAffidavit : Bool := false
  /-- Points and authorities supporting the legal issues accompany the claim (P06). Irrelevant if no legal issues are raised. -/
  hasPointsAndAuthorities : Bool := false
  /-- Court days before the hearing on which the claim (with papers) was filed (P07). -/
  filedCourtDaysBeforeHearing : Nat := 0
  /-- Court days before the hearing on which the claim (with papers) was served on the plaintiff (P07). -/
  servedCourtDaysBeforeHearing : Nat := 0
  /-- The defendant proved the property is exempt (P02). -/
  provedExempt : Bool := false
  /-- Section 482.100 (a question left to that section) permits a later claim; one yes/no field (P02). -/
  section482_100Allows : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claim satisfies (b), (c), (d): describes property, specifies statute, has an affidavit if factual issues are raised, has points and authorities if legal issues are raised, and was both filed and served at least five court days before the hearing. Does not cover whether the property is actually exempt. -/
/- P04: "Describe the property claimed to be exempt." P05: "Specify the statute section supporting the claim."
   P06: "accompanied by an affidavit supporting any factual issues raised by the claim and points and authorities
   supporting any legal issues raised."
   P07: "filed and served on the plaintiff not less than five court days before the date set for the hearing."
   Filing and service must each be at least 5 court days before. The function does not itself test claimMade
   (the doc line lists only (b)-(d)); it judges the claim's contents. -/
def claimMeetsRequirements (c : Case) : Bool :=
  c.describesProperty && c.specifiesStatute
    && (!c.raisesFactualIssues || c.hasAffidavit)
    && (!c.raisesLegalIssues || c.hasPointsAndAuthorities)
    && decide (5 ≤ c.filedCourtDaysBeforeHearing)
    && decide (5 ≤ c.servedCourtDaysBeforeHearing)

/-- Whether the defendant may still claim the exemption later (true) or is barred (false) under P02. Barred if no claim was made for personal property, or a claim was made (real or personal) but exemption was not proved, unless Section 482.100 allows. -/
/- P02: "If the defendant fails to make a claim with respect to personal property, or makes a claim with respect
   to real or personal property but fails to prove that the property is exempt, the defendant may not later
   claim the exemption except as provided in Section 482.100."
   Barred = (personal and no claim) or (claim made and not proved); Section 482.100 lifts the bar. -/
def mayClaimLater (c : Case) : Bool :=
  let barred := (decide (c.kind = PropKind.personal) && !c.claimMade)
    || (c.claimMade && !c.provedExempt)
  c.section482_100Allows || !barred

#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = true
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 4, servedCourtDaysBeforeHearing := 5 } = false
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 4 } = false
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 6, servedCourtDaysBeforeHearing := 6 } = true
#guard claimMeetsRequirements { describesProperty := false, specifiesStatute := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = false
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := false, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = false
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = false
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, hasAffidavit := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = true
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, raisesLegalIssues := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = false
#guard claimMeetsRequirements { describesProperty := true, specifiesStatute := true, raisesLegalIssues := true, hasPointsAndAuthorities := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5 } = true
#guard mayClaimLater {} = false
#guard mayClaimLater { section482_100Allows := true } = true
#guard mayClaimLater { kind := PropKind.real } = true
#guard mayClaimLater { claimMade := true } = false
#guard mayClaimLater { kind := PropKind.real, claimMade := true } = false
#guard mayClaimLater { claimMade := true, provedExempt := true } = true
#guard mayClaimLater { kind := PropKind.real, claimMade := true, section482_100Allows := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minimal valid at 5 days (P03 P04 P05 P07): not less than five court days
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5} == true)

-- 6 days (P07): more than five
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 6, servedCourtDaysBeforeHearing := 6} == true)

-- filed 4 days (P07): filed less than five
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 4, servedCourtDaysBeforeHearing := 5} == false)

-- served 4 days (P07): served less than five
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 4} == false)

-- no description (P04): must describe property
#guard (claimMeetsRequirements {claimMade := true, describesProperty := false, specifiesStatute := true, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == false)

-- no statute (P05): must specify statute
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := false, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == false)

-- factual issue no affidavit (P06): affidavit required
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, hasAffidavit := false, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == false)

-- factual issue with affidavit (P06): affidavit given
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, hasAffidavit := true, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == true)

-- legal issue no P&A (P06): points and authorities required
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesLegalIssues := true, hasPointsAndAuthorities := false, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == false)

-- legal issue with P&A (P06): P&A given
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesLegalIssues := true, hasPointsAndAuthorities := true, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == true)

-- both issues only affidavit (P06): legal issues lack P&A
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, raisesLegalIssues := true, hasAffidavit := true, hasPointsAndAuthorities := false, filedCourtDaysBeforeHearing := 10, servedCourtDaysBeforeHearing := 10} == false)

-- both issues both papers (P06 P07): all met at the limit
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, raisesLegalIssues := true, hasAffidavit := true, hasPointsAndAuthorities := true, filedCourtDaysBeforeHearing := 5, servedCourtDaysBeforeHearing := 5} == true)

-- papers good but served late (P06 P07): service too late
#guard (claimMeetsRequirements {claimMade := true, describesProperty := true, specifiesStatute := true, raisesFactualIssues := true, hasAffidavit := true, filedCourtDaysBeforeHearing := 7, servedCourtDaysBeforeHearing := 3} == false)

-- personal no claim barred (P02): failed to claim personal property
#guard (mayClaimLater {kind := PropKind.personal, claimMade := false} == false)

-- personal no claim 482.100 (P02): except as provided in 482.100
#guard (mayClaimLater {kind := PropKind.personal, claimMade := false, section482_100Allows := true} == true)

-- real no claim not barred (P02): no-claim bar is for personal property only
#guard (mayClaimLater {kind := PropKind.real, claimMade := false} == true)

-- real claim not proved barred (P02): claim on real property not proved
#guard (mayClaimLater {kind := PropKind.real, claimMade := true, provedExempt := false} == false)

-- real claim not proved 482.100 (P02): 482.100 exception
#guard (mayClaimLater {kind := PropKind.real, claimMade := true, provedExempt := false, section482_100Allows := true} == true)

-- personal claim not proved barred (P02): claim on personal property not proved
#guard (mayClaimLater {kind := PropKind.personal, claimMade := true, provedExempt := false} == false)

-- personal claim proved (P02): bar does not reach a proved claim
#guard (mayClaimLater {kind := PropKind.personal, claimMade := true, provedExempt := true} == true)

-- real claim proved (P02): bar does not reach a proved claim
#guard (mayClaimLater {kind := PropKind.real, claimMade := true, provedExempt := true} == true)

end CaliforniaLaw.CCP.S484_350

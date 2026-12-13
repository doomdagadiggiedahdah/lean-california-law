/-!
# Code of Civil Procedure § 377.60

Status: **passed**

## The law

Stats. 2020, Ch. 51, Sec. 1 (AB 2445, 2019-20 session). In force from 2020-09-09.

**P01** A cause of action for the death of a person caused by the wrongful act or neglect of another may be asserted by any of the following persons or by the decedent’s personal representative on their behalf:

**P02** (a) The decedent’s surviving spouse, domestic partner, children, and issue of deceased children, or, if there is no surviving issue of the decedent, the persons, including the surviving spouse or domestic partner, who would be entitled to the property of the decedent by intestate succession.

**P03** If the parents of the decedent would be entitled to bring an action under this subdivision, and the parents are deceased, then the legal guardians of the decedent, if any, may
bring an action under this subdivision as if they were the decedent’s parents.

**P04** (b) (1) Whether or not qualified under subdivision (a), if they were dependent on the decedent, the putative spouse, children of the putative spouse, stepchildren, parents, or the legal guardians of the decedent if the parents are deceased.

**P05** (2) As used in this subdivision, “putative spouse” means the surviving spouse of a void or voidable marriage who is found by the court to have believed in good faith that the marriage to the decedent was valid.

**P06** (c) A minor, whether or not qualified under subdivision (a) or (b), if, at the time of the decedent’s death, the minor resided for the previous 180 days in the decedent’s
household and was dependent on the decedent for one-half or more of the minor’s support.

**P07** (d) This section applies to any cause of action arising on or after January 1, 1993.

**P08** (e) The addition of this section by Chapter 178 of the Statutes of 1992 was not intended to adversely affect the standing of any party having standing under prior law, and the standing of parties governed by that version of this section as added by Chapter 178 of the Statutes of 1992 shall be the same as specified herein as amended by Chapter 563 of the Statutes of 1996.

**P09** (f) (1) For the purpose of this section, “domestic partner” means a person who, at the time of the decedent’s death, was the domestic partner of the
decedent in a registered domestic partnership established in accordance with subdivision (b) of Section 297 of the Family Code.

**P10** (2) Notwithstanding paragraph (1), for a death occurring prior to January 1, 2002, a person may maintain a cause of action pursuant to this section as a domestic partner of the decedent by establishing the factors listed in paragraphs (1) to (6), inclusive, of subdivision (b) of Section 297 of the Family Code, as it read pursuant to Section 3 of Chapter 893 of the Statutes of 2001, prior to its becoming inoperative on January 1, 2005.

**P11** (3) The amendments made to this subdivision during the 2003–04 Regular Session of the Legislature are not intended to revive any cause of action that has been fully and finally adjudicated by the courts, or that has been
settled, or as to which the applicable limitations period has run.
-/

/-!
## Choices made where the text is open

- A cause of action arising before 1993-01-01 returns false. P08 keeps prior-law standing for some such parties, which I did not model.
- The "if they were dependent" in (b)(1) is applied to every listed person (putative spouse, stepchildren, parents, guardians). It could be read to attach only to some of them. Please confirm.
- In (a), "if there is no surviving issue" is applied only to the intestate-succession group, not to the spouse, partner, children and issue of deceased children.
- Legal guardians under (a) act only when the parents would be entitled under (a) and are deceased (flag parentsWouldBeEntitledAndDeceased).
- The (f)(3) bar is applied to every domestic-partner claim, not only those under the old pre-2002 factors. It may be meant for the pre-2002 route only.
- The registered-partnership route is allowed for any death date; the old-factors route only for deaths before 2002-01-01.
- The 180-day residence is read as "at least 180 days".
- Whether the putative spouse is "found by the court" to have believed in good faith is a court decision; I used the flag as given.
- The personal representative does not change the result; the representative asserts the same claim on behalf of the person.
- Whether the P11 bar (claim adjudicated, settled, or time-barred) defeats standing of a domestic partner in general, or only claims that would be revived by the 2003-04 amendments (e.g. a registered partner vs. one relying on old factors).
- Whether a legal guardian of a decedent whose parents are deceased but who would not themselves have been entitled under (a) can sue under (a) without dependency.
-/

/-!
## Points a checker marked as unclear or missing

- P11 only says the 2003-04 amendments do not revive adjudicated, settled or time-barred causes of action; the code applies that bar to every domestic-partner claim, including registered partners whose deaths came after those amendments. Since such a claim would not be revived anyway, this is a fair reading.
- P07 is checked by year alone (>= 1993). That is exact because the cutoff is January 1.
- P08 (standing under prior law / the 1992 version) is not modeled; the docstring excludes it.
- P03 relies on a single precomputed flag parentsWouldBeEntitledAndDeceased rather than deriving it from no surviving issue + parents' intestate entitlement; the answer is only as good as that flag.
-/

namespace CaliforniaLaw.CCP.S377_60

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2020
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one person who wants to assert a wrongful death cause of action (CCP 377.60). Relationship fields describe the person whose standing is asked about; if a personal representative sues for that person, set assertedByPersonalRepresentative. -/
structure Case where
  /-- Date the cause of action arose (P07). -/
  causeArisesDate : Date := { year := 2020, month := 1, day := 1 }
  /-- Date of the decedent's death (P10). -/
  deathDate : Date := { year := 2020, month := 1, day := 1 }
  /-- The decedent's death was caused by the wrongful act or neglect of another (P01). -/
  deathCausedByWrongfulAct : Bool := true
  /-- The action is asserted by the decedent's personal representative on behalf of the person described (P01). -/
  assertedByPersonalRepresentative : Bool := false
  /-- The person is the decedent's surviving spouse (P02). -/
  isSurvivingSpouse : Bool := false
  /-- The person was, at the time of death, the decedent's domestic partner in a registered domestic partnership established under Family Code 297(b) (P09). -/
  isRegisteredDomesticPartner : Bool := false
  /-- For a death before 2002-01-01 only: the person establishes the factors in paragraphs (1) to (6) of Family Code 297(b) as it then read (P10). -/
  meetsOldDomesticPartnerFactors : Bool := false
  /-- The domestic-partner cause of action was fully and finally adjudicated, settled, or its limitations period has run (P11). -/
  claimAdjudicatedSettledOrTimeBarred : Bool := false
  /-- The person is a child of the decedent (P02). -/
  isChild : Bool := false
  /-- The person is issue of a deceased child of the decedent (P02). -/
  isIssueOfDeceasedChild : Bool := false
  /-- The decedent has surviving issue (P02). -/
  decedentHasSurvivingIssue : Bool := false
  /-- The person would be entitled to the decedent's property by intestate succession (P02). -/
  entitledByIntestateSuccession : Bool := false
  /-- The person is a legal guardian of the decedent (P03, P04). -/
  isLegalGuardian : Bool := false
  /-- The decedent's parents would be entitled to sue under subdivision (a) and are deceased (P03). -/
  parentsWouldBeEntitledAndDeceased : Bool := false
  /-- The decedent's parents are deceased (P04). -/
  parentsDeceased : Bool := false
  /-- The person is a parent of the decedent (P04). -/
  isParent : Bool := false
  /-- The person is a stepchild of the decedent (P04). -/
  isStepchild : Bool := false
  /-- The person is a child of the decedent's putative spouse (P04). -/
  isChildOfPutativeSpouse : Bool := false
  /-- The person is a surviving spouse of a void or voidable marriage whom the court finds believed in good faith the marriage was valid (P05). -/
  isPutativeSpouse : Bool := false
  /-- The person was dependent on the decedent (P04). -/
  dependentOnDecedent : Bool := false
  /-- The person is a minor (P06). -/
  isMinor : Bool := false
  /-- Days the minor resided in the decedent's household immediately before death (P06). -/
  daysResidedInHousehold : Nat := 0
  /-- The minor was dependent on the decedent for one-half or more of the minor's support at death (P06). -/
  dependentForHalfSupport : Bool := false
  deriving DecidableEq, Repr

/-- True if the person described may assert the wrongful death cause of action (directly or through the personal representative) under subdivisions (a), (b) or (c), given the cause arose on or after 1993-01-01 (P07) and the P11 bar. Does NOT cover damages, limitations periods, or the pre-1993 prior-law standing in P08. -/
-- P01: "A cause of action for the death of a person caused by the wrongful act or neglect of another may be
-- asserted by any of the following persons or by the decedent's personal representative on their behalf"
-- (a) "surviving spouse, domestic partner, children, and issue of deceased children, or, if there is no
-- surviving issue of the decedent, the persons ... who would be entitled to the property of the decedent by
-- intestate succession." Guardians stand in for deceased parents entitled under (a).
-- (b)(1) "Whether or not qualified under subdivision (a), if they were dependent on the decedent, the
-- putative spouse, children of the putative spouse, stepchildren, parents, or the legal guardians of the
-- decedent if the parents are deceased." ("if they were dependent" is applied to every listed person.)
-- (c) "A minor ... if ... the minor resided for the previous 180 days in the decedent's household and was
-- dependent on the decedent for one-half or more of the minor's support." (180 days or more.)
-- (d) "applies to any cause of action arising on or after January 1, 1993."
-- (f)(2) before 2002, old Family Code 297(b) factors suffice for a domestic partner. (f)(3) no revival of a
-- claim adjudicated, settled or time-barred; I apply that bar to the domestic partner route as a whole.
-- A personal representative suing for the person gives the same standing, so it changes nothing.
def mayAssertClaim (c : Case) : Bool :=
  let domesticPartnerOk :=
    !c.claimAdjudicatedSettledOrTimeBarred &&
    (c.isRegisteredDomesticPartner ||
      (decide (c.deathDate.year < 2002) && c.meetsOldDomesticPartnerFactors))
  let subA :=
    c.isSurvivingSpouse || domesticPartnerOk || c.isChild || c.isIssueOfDeceasedChild ||
    (!c.decedentHasSurvivingIssue && c.entitledByIntestateSuccession) ||
    (c.isLegalGuardian && c.parentsWouldBeEntitledAndDeceased)
  let subB :=
    c.dependentOnDecedent &&
    (c.isPutativeSpouse || c.isChildOfPutativeSpouse || c.isStepchild || c.isParent ||
      (c.isLegalGuardian && c.parentsDeceased))
  let subC :=
    c.isMinor && decide (c.daysResidedInHousehold ≥ 180) && c.dependentForHalfSupport
  c.deathCausedByWrongfulAct && decide (c.causeArisesDate.year ≥ 1993) && (subA || subB || subC)

#guard mayAssertClaim { isChild := true } = true
#guard mayAssertClaim {} = false
#guard mayAssertClaim { isChild := true, deathCausedByWrongfulAct := false } = false
#guard mayAssertClaim { isChild := true, causeArisesDate := { year := 1992, month := 12, day := 31 } } = false
#guard mayAssertClaim { isChild := true, causeArisesDate := { year := 1993, month := 1, day := 1 } } = true
#guard mayAssertClaim { isStepchild := true } = false
#guard mayAssertClaim { isStepchild := true, dependentOnDecedent := true } = true
#guard mayAssertClaim { isMinor := true, daysResidedInHousehold := 179, dependentForHalfSupport := true } = false
#guard mayAssertClaim { isMinor := true, daysResidedInHousehold := 180, dependentForHalfSupport := true } = true
#guard mayAssertClaim { isMinor := true, daysResidedInHousehold := 180 } = false
#guard mayAssertClaim { isRegisteredDomesticPartner := true } = true
#guard mayAssertClaim { isRegisteredDomesticPartner := true, claimAdjudicatedSettledOrTimeBarred := true } = false
#guard mayAssertClaim { meetsOldDomesticPartnerFactors := true, deathDate := { year := 2001, month := 12, day := 31 } } = true
#guard mayAssertClaim { meetsOldDomesticPartnerFactors := true, deathDate := { year := 2002, month := 1, day := 1 } } = false
#guard mayAssertClaim { entitledByIntestateSuccession := true } = true
#guard mayAssertClaim { entitledByIntestateSuccession := true, decedentHasSurvivingIssue := true } = false
#guard mayAssertClaim { isLegalGuardian := true, parentsWouldBeEntitledAndDeceased := true } = true
#guard mayAssertClaim { isLegalGuardian := true, parentsDeceased := true } = false
#guard mayAssertClaim { isLegalGuardian := true, parentsDeceased := true, dependentOnDecedent := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- surviving spouse (P01 P02): surviving spouse listed in (a)
#guard (mayAssertClaim {isSurvivingSpouse := true} == true)

-- registered domestic partner (P02 P09): domestic partner listed in (a)
#guard (mayAssertClaim {isRegisteredDomesticPartner := true} == true)

-- old domestic partner factors, death 2001-12-31 (P10): death before Jan 1 2002 allows the old factors
#guard (mayAssertClaim {deathDate := {year := 2001, month := 12, day := 31}, causeArisesDate := {year := 2001, month := 12, day := 31}, meetsOldDomesticPartnerFactors := true} == true)

-- old domestic partner factors, death 2002-01-01 (P09 P10): death not prior to Jan 1 2002 and not registered
#guard (mayAssertClaim {deathDate := {year := 2002, month := 1, day := 1}, causeArisesDate := {year := 2002, month := 1, day := 1}, meetsOldDomesticPartnerFactors := true} == false)

-- child (P02): children listed in (a)
#guard (mayAssertClaim {isChild := true} == true)

-- issue of deceased child (P02): issue of deceased children listed in (a)
#guard (mayAssertClaim {isIssueOfDeceasedChild := true} == true)

-- intestate heir, no surviving issue (P02): if no surviving issue, intestate heirs may sue
#guard (mayAssertClaim {entitledByIntestateSuccession := true, decedentHasSurvivingIssue := false} == true)

-- intestate heir, decedent has surviving issue (P02): intestate-heir route only when no surviving issue
#guard (mayAssertClaim {entitledByIntestateSuccession := true, decedentHasSurvivingIssue := true} == false)

-- legal guardian, parents would be entitled and deceased (P03): guardians stand in for deceased parents under (a)
#guard (mayAssertClaim {isLegalGuardian := true, parentsWouldBeEntitledAndDeceased := true, parentsDeceased := true} == true)

-- legal guardian, parents alive, not dependent (P03 P04): neither (a) substitute nor (b) applies
#guard (mayAssertClaim {isLegalGuardian := true} == false)

-- dependent legal guardian, parents deceased (P04): (b) covers dependent legal guardians if parents deceased
#guard (mayAssertClaim {isLegalGuardian := true, parentsDeceased := true, dependentOnDecedent := true} == true)

-- dependent parent (P04): (b) covers dependent parents whether or not qualified under (a)
#guard (mayAssertClaim {isParent := true, dependentOnDecedent := true, decedentHasSurvivingIssue := true} == true)

-- non-dependent parent, decedent has issue (P02 P04): not dependent and intestate route closed by surviving issue
#guard (mayAssertClaim {isParent := true, entitledByIntestateSuccession := true, decedentHasSurvivingIssue := true} == false)

-- dependent stepchild (P04): (b) covers dependent stepchildren
#guard (mayAssertClaim {isStepchild := true, dependentOnDecedent := true} == true)

-- non-dependent stepchild (P04): (b) requires dependency
#guard (mayAssertClaim {isStepchild := true} == false)

-- dependent putative spouse (P04 P05): (b) covers dependent putative spouse
#guard (mayAssertClaim {isPutativeSpouse := true, dependentOnDecedent := true} == true)

-- minor 180 days, half support (P06): resided for the previous 180 days and half support
#guard (mayAssertClaim {isMinor := true, daysResidedInHousehold := 180, dependentForHalfSupport := true} == true)

-- minor 179 days, half support (P06): short of 180 days
#guard (mayAssertClaim {isMinor := true, daysResidedInHousehold := 179, dependentForHalfSupport := true} == false)

-- minor 180 days, not half support (P06): needs one-half or more of support
#guard (mayAssertClaim {isMinor := true, daysResidedInHousehold := 180, dependentForHalfSupport := false} == false)

-- cause arose 1992-12-31 (P07): section applies to causes arising on or after Jan 1 1993
#guard (mayAssertClaim {isSurvivingSpouse := true, causeArisesDate := {year := 1992, month := 12, day := 31}, deathDate := {year := 1992, month := 12, day := 31}} == false)

-- cause arose 1993-01-01 (P07): on or after Jan 1 1993
#guard (mayAssertClaim {isSurvivingSpouse := true, causeArisesDate := {year := 1993, month := 1, day := 1}, deathDate := {year := 1993, month := 1, day := 1}} == true)

-- death not caused by wrongful act (P01): cause of action is for death by wrongful act or neglect
#guard (mayAssertClaim {isSurvivingSpouse := true, deathCausedByWrongfulAct := false} == false)

-- personal representative for a child (P01 P02): personal representative may assert on their behalf
#guard (mayAssertClaim {assertedByPersonalRepresentative := true, isChild := true} == true)

-- personal representative for nobody qualified (P01): representative sues only on behalf of listed persons
#guard (mayAssertClaim {assertedByPersonalRepresentative := true} == false)

end CaliforniaLaw.CCP.S377_60

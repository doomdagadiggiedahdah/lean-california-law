/-!
# Code of Civil Procedure § 372

Status: **passed**

## The law

Stats. 2022, Ch. 843, Sec. 1 (SB 1279, 2021-22 session). In force from 2023-01-01.

**P01** (a) (1) When a minor, a person who lacks legal capacity to make decisions, or a person for whom a conservator has been appointed is a party, that person shall appear either by a guardian or conservator of the estate or by a guardian ad litem appointed by the court in which the action or proceeding is pending, or by a judge thereof, in each case.

**P02** (2) (A) A guardian ad
litem may be appointed in any case when it is deemed by the court in which the action or proceeding is prosecuted, or by a judge thereof, expedient to appoint a guardian ad litem to represent the minor, person who lacks legal capacity to make decisions, or person for whom a conservator has been appointed, notwithstanding that the person may have a guardian or conservator of the estate and may have appeared by the guardian or conservator of the estate.

**P03** (B) If application is made for appointment of a guardian ad litem for a person described in paragraph (1), and that person has a guardian or conservator of the estate, the application may be granted only if all of the following occur:

**P04** (i) The applicant gives notice and a copy of the application to the guardian or conservator of the estate upon filing the application.

**P05** (ii) The application discloses the existence of a guardian or conservator of the estate.

**P06** (iii) The application sets forth the reasons why the guardian or conservator of the estate is inadequate to represent the interests of the proposed ward in the action.

**P07** (C) The guardian or conservator of the estate shall have five court days from receiving notice of the application to file any opposition to the application.

**P08** (3) The guardian or conservator of the estate or guardian ad litem so appearing for any minor, person who lacks legal capacity to make decisions, or person for whom a conservator has been appointed shall have power, with the approval of the court in which the action or proceeding is pending, to compromise the same, to agree to the order or judgment to be entered therein for or against the ward or conservatee, and to satisfy any judgment or order in favor of the ward or conservatee or release or discharge any claim of the ward or
conservatee pursuant to that compromise.

**P09** Money or other property to be paid or delivered pursuant to the order or judgment for the benefit of a minor, person lacking legal capacity to make decisions, or person for whom a conservator has been appointed shall be paid and delivered as provided in Chapter 4 (commencing with Section 3600) of Part 8 of Division 4 of the Probate Code.

**P10** (4) Where reference is made in this chapter to “a person who lacks legal capacity to make decisions,” the reference shall be deemed to include all of the following:

**P11** (A) A person who lacks capacity to understand the nature or consequences of the action or proceeding.

**P12** (B) A person who lacks capacity to assist the person’s attorney in the preparation
of the case.

**P13** (C) A person for whom a conservator may be appointed pursuant to Section 1801 of the Probate Code.

**P14** (5) Nothing in this section, or in any other provision of this code, the Civil Code, the Family Code, or the Probate Code is intended by the Legislature to prohibit a minor from exercising an intelligent and knowing waiver of the minor’s constitutional rights in a proceeding under the Juvenile Court Law (Chapter 2 (commencing with Section 200) of Part 1 of Division 2 of the Welfare and Institutions Code).

**P15** (b) (1) Notwithstanding subdivision (a), a minor 12 years of age or older may appear in court without a guardian, counsel, or guardian ad litem, for the purpose of requesting or opposing a request
for any of the following:

**P16** (A) An injunction or temporary restraining order or both to prohibit harassment pursuant to Section 527.6.

**P17** (B) An injunction or temporary restraining order or both against violence or a credible threat of violence in the workplace pursuant to Section 527.8.

**P18** (C) A protective order pursuant to Division 10 (commencing with Section 6200) of the Family Code.

**P19** (D) A protective order pursuant to Sections 7710 and 7720 of the Family Code.

**P20** The court may, either upon motion or in its own discretion, and after considering reasonable objections by the minor to the appointment of specific individuals,
appoint a guardian ad litem to assist the minor in obtaining or opposing the order, provided that the appointment of the guardian ad litem does not delay the issuance or denial of the order being sought.

**P21** In making the determination concerning the appointment of a particular guardian ad litem, the court shall consider whether the minor and the guardian have divergent interests.

**P22** (2) For purposes of this subdivision only, upon the issuance of an order pursuant to paragraph (1), if the minor initially appeared in court seeking an order without a guardian or guardian ad litem, and if the minor is residing with a parent or guardian, the court shall send a copy of the order to at least one parent or guardian designated by the minor, unless, in the discretion of the court, notification of a parent or guardian would be contrary to the best interest
of the minor.

**P23** The court is not required to send the order to more than one parent or guardian.

**P24** (c) (1) Notwithstanding subdivision (a), a minor may appear in court without a guardian ad litem in the following proceedings if the minor is a parent of the child who is the subject of the proceedings:

**P25** (A) Family court proceedings pursuant to Part 3 (commencing with Section 7600) of Division 12 of the Family Code.

**P26** (B) Dependency proceedings pursuant to Chapter 2 (commencing with Section 200) of Part 1 of Division 2 of the Welfare and Institutions Code.

**P27** (C) Guardianship proceedings for a minor child pursuant to Part 2 (commencing with Section 1500) of Division 4 of
the Probate Code.

**P28** (D) Any other proceedings concerning child custody, visitation, or support.

**P29** (2) If the court finds that the minor parent is unable to understand the nature of the proceedings or to assist counsel in preparing the case, the court shall, upon its own motion or upon a motion by the minor parent or the minor parent’s counsel, appoint a guardian ad litem.

**P30** (d) Before a court appoints a guardian ad litem pursuant to this chapter, a proposed guardian ad litem shall disclose both of the
following to the court and all parties to the action or proceeding:

**P31** (1) Any known actual or potential conflicts of interest that would or might arise from the appointment.

**P32** (2) Any familial or affiliate relationship the proposed guardian ad litem has with any of the parties.

**P33** (e) If a guardian ad litem becomes aware that a potential conflict of interest has become an actual conflict of interest or that a new potential or actual conflict of interest exists, the guardian ad litem shall promptly disclose the conflict of interest to the court.
-/

/-!
## Choices made where the text is open

- A party of kind `other` (not a minor, not lacking capacity, no conservator) is outside subdivision (a); I return `mayAppearAlone` because the enum has no "not covered" value. Should the header have a separate value?
- Subdivision (b) applies to "a minor 12 years of age or older"; I read age exactly 12 as included. A minor who also lacks capacity is treated like any minor.
- Subdivision (c) has no age limit; I apply it to any minor who is a parent of the child in the listed proceedings. If (c) and (b) could both apply, they cannot overlap on proceeding kinds, so no conflict arises.
- If the court has not made the P29 finding, I return `withoutGalUnlessUnable`; the court's finding is taken from the header field `courtFindsMinorParentUnable`.
- P02 (court finds appointment "expedient") and P20 (court discretion, objections, no delay) are left to the court and not modelled.
- Header gap: `mayGrantGalApplication` ignores `gAlApplicationMade`; if no application was made the function still returns true when there is no guardian. Should a "no application" case be handled?
- The opposition period (P07, five court days) is not a condition on granting in the header's function; whether the court may grant before the five court days pass is not modelled.
- Appearance for a party of kind `other` (not a minor, not lacking capacity, not a conservatee): the section says nothing about how such a party appears, and none of the four results fits.
- A minor parent the court finds unable, in a proceeding not listed in P25-P28: P01 already requires a representative, but it is unclear whether the answer should be `byRepresentative` or `mustHaveGal`.
- A minor parent aged 12 or older seeking a Family Code protective order (P18) where the matter also concerns custody (P28): both (b) and (c) could apply.
-/

/-!
## Points a checker marked as unclear or missing

- mayGrantGalApplication returns true when there is no guardian or conservator, as a permissive default. P03 constrains only applications, not appointments the court makes on its own motion under P02.
- A party of kind 'other' is treated as free to appear alone, since (a) does not reach that party.
- PartyKind holds a single value, so a minor who is also a conservatee, or who also lacks capacity, cannot be expressed. This could matter where a 12+ minor in a P16-P19 proceeding also lacks capacity.
- P07 (5 court days to oppose), P08-P09, P20-P23 (GAL in protective-order proceedings, sending the order to a parent) and P30-P33 (disclosures) are not modeled.
-/

namespace CaliforniaLaw.CCP.S372

/-- Kind of party (P01, P10-P13). -/
inductive PartyKind where
  /-- A minor (P01). -/
  | minor
  /-- Lacks legal capacity to make decisions: cannot understand the nature or consequences of the action, cannot assist own attorney, or could have a conservator appointed under Probate Code 1801 (P10-P13). -/
  | lacksCapacity
  /-- A person for whom a conservator has been appointed (P01). -/
  | conservatee
  /-- None of these. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of proceeding (P15-P19, P24-P28). -/
inductive ProceedingKind where
  /-- Harassment injunction/TRO under CCP 527.6 (P16). -/
  | harassment527_6
  /-- Workplace violence injunction/TRO under CCP 527.8 (P17). -/
  | workplaceViolence527_8
  /-- Protective order under Family Code Division 10 or Sections 7710 and 7720 (P18-P19). -/
  | familyProtective
  /-- Family court proceeding under Family Code Part 3 of Division 12 (P25). -/
  | familyCourtPart3
  /-- Dependency proceeding under Welfare and Institutions Code Chapter 2 of Part 1 of Division 2 (P26). -/
  | dependency
  /-- Guardianship proceeding for a minor child under Probate Code Part 2 of Division 4 (P27). -/
  | guardianshipOfChild
  /-- Any other proceeding about child custody, visitation or support (P28). -/
  | otherCustodyVisitationSupport
  /-- Any other proceeding. -/
  | other
  deriving DecidableEq, Repr

/-- How the party must or may appear. -/
inductive Appearance where
  /-- Must appear by guardian or conservator of the estate, or by court-appointed guardian ad litem (P01). -/
  | byRepresentative
  /-- May appear in court without guardian, counsel or guardian ad litem (P15). -/
  | mayAppearAlone
  /-- May appear without a guardian ad litem (P24); a guardian ad litem must still be appointed if the court finds the minor parent cannot understand or assist (P29). -/
  | withoutGalUnlessUnable
  /-- The court must appoint a guardian ad litem (P29). -/
  | mustHaveGal
  deriving DecidableEq, Repr

/-- Facts about a party and a proceeding. -/
structure Case where
  /-- What kind of party this is (P01). -/
  party : PartyKind := PartyKind.other
  /-- The party's age in whole years (P15). -/
  age : Nat := 0
  /-- Kind of proceeding (P15-P28). -/
  proceeding : ProceedingKind := ProceedingKind.other
  /-- The party is a minor who is a parent of the child who is the subject of the proceeding (P24). -/
  minorIsParentOfChild : Bool := false
  /-- The court finds the minor parent unable to understand the proceedings or to assist counsel (P29). -/
  courtFindsMinorParentUnable : Bool := false
  /-- The party already has a guardian or conservator of the estate (P03). -/
  hasGuardianOrConservator : Bool := false
  /-- An application for a guardian ad litem has been made (P03). -/
  gAlApplicationMade : Bool := false
  /-- Applicant gave notice and a copy of the application to the guardian or conservator upon filing (P04). -/
  noticeGiven : Bool := false
  /-- The application discloses the existence of the guardian or conservator (P05). -/
  applicationDisclosesGuardian : Bool := false
  /-- The application states why the guardian or conservator is inadequate to represent the ward (P06). -/
  applicationStatesInadequacy : Bool := false
  /-- Days of court days since the guardian or conservator received notice of the application (P07). -/
  courtDaysSinceNotice : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the protective-order proceedings of subdivision (b)(1)(A)-(D) (P16-P19). -/
def isProtectiveProceeding (p : ProceedingKind) : Bool :=
  match p with
  | ProceedingKind.harassment527_6 => true
  | ProceedingKind.workplaceViolence527_8 => true
  | ProceedingKind.familyProtective => true
  | _ => false

/-- Helper: the custody-type proceedings of subdivision (c)(1)(A)-(D) (P25-P28). -/
def isCustodyProceeding (p : ProceedingKind) : Bool :=
  match p with
  | ProceedingKind.familyCourtPart3 => true
  | ProceedingKind.dependency => true
  | ProceedingKind.guardianshipOfChild => true
  | ProceedingKind.otherCustodyVisitationSupport => true
  | _ => false

/-- How the party must or may appear in the proceeding. Does NOT cover compromise approval, payment of money (P08-P09), or disclosure duties (P30-P33). -/
/- P01: "When a minor, a person who lacks legal capacity to make decisions, or a person for whom a conservator has been appointed is a party, that person shall appear either by a guardian or conservator of the estate or by a guardian ad litem".
   P15: "Notwithstanding subdivision (a), a minor 12 years of age or older may appear in court without a guardian, counsel, or guardian ad litem, for the purpose of requesting or opposing a request for" (harassment, workplace violence, protective orders).
   P24: "Notwithstanding subdivision (a), a minor may appear in court without a guardian ad litem in the following proceedings if the minor is a parent of the child".
   P29: "If the court finds that the minor parent is unable to understand the nature of the proceedings or to assist counsel in preparing the case, the court shall ... appoint a guardian ad litem."
   Reading: a party who is none of the listed kinds is not covered by (a), so may appear alone (plainest reading; see the open points above). -/
def appearance (c : Case) : Appearance :=
  match c.party with
  | PartyKind.other => Appearance.mayAppearAlone
  | PartyKind.minor =>
    if c.minorIsParentOfChild && isCustodyProceeding c.proceeding then
      (if c.courtFindsMinorParentUnable then Appearance.mustHaveGal
       else Appearance.withoutGalUnlessUnable)
    else if c.age >= 12 && isProtectiveProceeding c.proceeding then
      Appearance.mayAppearAlone
    else Appearance.byRepresentative
  | _ => Appearance.byRepresentative

/-- Whether the court may grant a guardian ad litem application (P03-P06) when the person already has a guardian or conservator of the estate: true only if all three requirements are met. If there is no guardian or conservator, returns true (court's general discretion under P02). Does NOT decide whether the court finds it expedient, nor the opposition period (P07). -/
/- P03: "the application may be granted only if all of the following occur:" P04: "The applicant gives notice and a copy of the application to the guardian or conservator of the estate upon filing". P05: "The application discloses the existence of a guardian or conservator of the estate." P06: "The application sets forth the reasons why the guardian or conservator of the estate is inadequate". -/
def mayGrantGalApplication (c : Case) : Bool :=
  if c.hasGuardianOrConservator then
    c.noticeGiven && c.applicationDisclosesGuardian && c.applicationStatesInadequacy
  else true

#guard appearance { party := PartyKind.minor } == Appearance.byRepresentative
#guard appearance { party := PartyKind.minor, age := 12, proceeding := ProceedingKind.harassment527_6 } == Appearance.mayAppearAlone
#guard appearance { party := PartyKind.minor, age := 11, proceeding := ProceedingKind.harassment527_6 } == Appearance.byRepresentative
#guard appearance { party := PartyKind.minor, age := 17, proceeding := ProceedingKind.workplaceViolence527_8 } == Appearance.mayAppearAlone
#guard appearance { party := PartyKind.minor, age := 13, proceeding := ProceedingKind.other } == Appearance.byRepresentative
#guard appearance { party := PartyKind.conservatee, age := 40, proceeding := ProceedingKind.harassment527_6 } == Appearance.byRepresentative
#guard appearance { party := PartyKind.minor, minorIsParentOfChild := true, proceeding := ProceedingKind.dependency } == Appearance.withoutGalUnlessUnable
#guard appearance { party := PartyKind.minor, minorIsParentOfChild := true, proceeding := ProceedingKind.dependency, courtFindsMinorParentUnable := true } == Appearance.mustHaveGal
#guard appearance { party := PartyKind.minor, minorIsParentOfChild := false, proceeding := ProceedingKind.dependency } == Appearance.byRepresentative
#guard appearance { party := PartyKind.other } == Appearance.mayAppearAlone
#guard mayGrantGalApplication {} == true
#guard mayGrantGalApplication { hasGuardianOrConservator := true } == false
#guard mayGrantGalApplication { hasGuardianOrConservator := true, noticeGiven := true, applicationDisclosesGuardian := true, applicationStatesInadequacy := true } == true
#guard mayGrantGalApplication { hasGuardianOrConservator := true, noticeGiven := true, applicationDisclosesGuardian := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minor 12 harassment (P15 P16): 12 or older may appear alone for 527.6 order
#guard (appearance {party := PartyKind.minor, age := 12, proceeding := ProceedingKind.harassment527_6} == Appearance.mayAppearAlone)

-- minor 11 harassment (P01 P15): under 12, P15 does not apply; P01 governs
#guard (appearance {party := PartyKind.minor, age := 11, proceeding := ProceedingKind.harassment527_6} == Appearance.byRepresentative)

-- minor 13 harassment (P15 P16): over 12
#guard (appearance {party := PartyKind.minor, age := 13, proceeding := ProceedingKind.harassment527_6} == Appearance.mayAppearAlone)

-- minor 17 workplace violence (P15 P17): 527.8 order listed
#guard (appearance {party := PartyKind.minor, age := 17, proceeding := ProceedingKind.workplaceViolence527_8} == Appearance.mayAppearAlone)

-- minor 12 family protective order (P15 P18 P19): Family Code protective order listed
#guard (appearance {party := PartyKind.minor, age := 12, proceeding := ProceedingKind.familyProtective} == Appearance.mayAppearAlone)

-- minor 11 family protective order (P01 P15): under 12
#guard (appearance {party := PartyKind.minor, age := 11, proceeding := ProceedingKind.familyProtective} == Appearance.byRepresentative)

-- minor 15 other proceeding (P01): minor must appear by guardian or GAL
#guard (appearance {party := PartyKind.minor, age := 15, proceeding := ProceedingKind.other} == Appearance.byRepresentative)

-- adult lacking capacity, harassment (P01 P15): P15 is only for minors
#guard (appearance {party := PartyKind.lacksCapacity, age := 30, proceeding := ProceedingKind.harassment527_6} == Appearance.byRepresentative)

-- conservatee other proceeding (P01): conservatee appears by representative
#guard (appearance {party := PartyKind.conservatee, age := 40, proceeding := ProceedingKind.other} == Appearance.byRepresentative)

-- minor parent dependency (P24 P26): minor parent may appear without GAL
#guard (appearance {party := PartyKind.minor, age := 16, proceeding := ProceedingKind.dependency, minorIsParentOfChild := true} == Appearance.withoutGalUnlessUnable)

-- minor parent family court part 3 (P24 P25): no age limit in (c)
#guard (appearance {party := PartyKind.minor, age := 10, proceeding := ProceedingKind.familyCourtPart3, minorIsParentOfChild := true} == Appearance.withoutGalUnlessUnable)

-- minor parent guardianship (P24 P27): guardianship proceeding listed
#guard (appearance {party := PartyKind.minor, age := 15, proceeding := ProceedingKind.guardianshipOfChild, minorIsParentOfChild := true} == Appearance.withoutGalUnlessUnable)

-- minor parent other custody/support (P24 P28): any other custody, visitation, support proceeding
#guard (appearance {party := PartyKind.minor, age := 17, proceeding := ProceedingKind.otherCustodyVisitationSupport, minorIsParentOfChild := true} == Appearance.withoutGalUnlessUnable)

-- minor parent unable, dependency (P24 P29): court shall appoint GAL
#guard (appearance {party := PartyKind.minor, age := 16, proceeding := ProceedingKind.dependency, minorIsParentOfChild := true, courtFindsMinorParentUnable := true} == Appearance.mustHaveGal)

-- minor parent unable, family court (P24 P25 P29): court shall appoint GAL
#guard (appearance {party := PartyKind.minor, age := 14, proceeding := ProceedingKind.familyCourtPart3, minorIsParentOfChild := true, courtFindsMinorParentUnable := true} == Appearance.mustHaveGal)

-- minor not parent in dependency (P01 P24): (c) only for a minor who is parent of the child
#guard (appearance {party := PartyKind.minor, age := 16, proceeding := ProceedingKind.dependency, minorIsParentOfChild := false} == Appearance.byRepresentative)

-- minor 12 harassment with guardian (P15): notwithstanding (a)
#guard (appearance {party := PartyKind.minor, age := 12, proceeding := ProceedingKind.harassment527_6, hasGuardianOrConservator := true} == Appearance.mayAppearAlone)

-- no guardian: may grant (P02 P03): P03 limits apply only with existing guardian
#guard (mayGrantGalApplication {party := PartyKind.minor, gAlApplicationMade := true, hasGuardianOrConservator := false} == true)

-- guardian, all three met (P03 P04 P05 P06): all conditions occur
#guard (mayGrantGalApplication {party := PartyKind.minor, gAlApplicationMade := true, hasGuardianOrConservator := true, noticeGiven := true, applicationDisclosesGuardian := true, applicationStatesInadequacy := true} == true)

-- guardian, no notice (P03 P04): notice missing
#guard (mayGrantGalApplication {party := PartyKind.minor, gAlApplicationMade := true, hasGuardianOrConservator := true, noticeGiven := false, applicationDisclosesGuardian := true, applicationStatesInadequacy := true} == false)

-- guardian, no disclosure (P03 P05): disclosure missing
#guard (mayGrantGalApplication {party := PartyKind.conservatee, gAlApplicationMade := true, hasGuardianOrConservator := true, noticeGiven := true, applicationDisclosesGuardian := false, applicationStatesInadequacy := true} == false)

-- guardian, no inadequacy reasons (P03 P06): reasons missing
#guard (mayGrantGalApplication {party := PartyKind.minor, gAlApplicationMade := true, hasGuardianOrConservator := true, noticeGiven := true, applicationDisclosesGuardian := true, applicationStatesInadequacy := false} == false)

-- guardian, nothing met (P03): none of the conditions
#guard (mayGrantGalApplication {party := PartyKind.lacksCapacity, gAlApplicationMade := true, hasGuardianOrConservator := true} == false)

end CaliforniaLaw.CCP.S372

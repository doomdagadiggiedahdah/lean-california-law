/-!
# Business and Professions Code § 17535

Status: **passed**

## The law

Amended November 2, 2004, by initiative Proposition 64, Sec. 5.. In force from between 2004-11-02 and 2004-12-22 (exact day not in files).

**P01** Obtaining Injunctive Relief
Any person, corporation, firm, partnership, joint stock company, or any other association or organization which violates or proposes to violate this chapter may be enjoined by any court of competent jurisdiction.

**P02** The court may make such orders or judgments, including
the appointment of a receiver, as may be necessary to prevent the use or employment by any person, corporation, firm, partnership, joint stock company, or any other association or organization of any practices which violate this chapter, or which may be necessary to restore to any person in interest any money or property, real or personal, which may have been acquired by means of any practice in this chapter declared to be unlawful.

**P03** Actions for injunction under this section may be prosecuted by the Attorney General or any district attorney, county counsel, city attorney, or city prosecutor in this state in the name of the people of the State of California upon their own complaint or upon the complaint of any board, officer, person, corporation or association or by any person who has suffered injury in fact and has lost money or property as a result of a violation of this chapter.

**P04** Any person may pursue representative claims or relief on behalf of others only if the
claimant meets the standing requirements of this section and complies with Section 382 of the Code of Civil Procedure, but these limitations do not apply to claims brought under this chapter by the Attorney General, or any district attorney, county counsel, city attorney, or city prosecutor in this state.
-/

/-!
## Choices made where the text is open

- "Any person who has suffered injury in fact and has lost money or property" is read as both conditions (and), and "as a result of a violation" is folded into lostMoneyOrProperty. Confirm.
- Does the "representative" limit in P04 apply to a private person suing for an injunction only, or to other claims too? Used: any representative claim by a private person needs CCP 382.
- Whether a plaintiff public prosecutor must act within their own jurisdiction is not stated; not modelled.
- The section's date window (2004-11-02 to 2004-12-22) is only roughly known; nothing here depends on it.
-/

namespace CaliforniaLaw.BPC.S17535

/-- Who is bringing the action (P03, P04). -/
inductive Plaintiff where
  /-- The Attorney General, in the name of the people (P03). -/
  | attorneyGeneral
  /-- A district attorney (P03). -/
  | districtAttorney
  /-- A county counsel (P03). -/
  | countyCounsel
  /-- A city attorney (P03). -/
  | cityAttorney
  /-- A city prosecutor (P03). -/
  | cityProsecutor
  /-- Any other person (individual, company, association) suing on their own (P03). -/
  | privatePerson
  deriving DecidableEq, Repr

/-- An action for an injunction under this chapter. -/
structure Case where
  /-- Who brings the action (P03). -/
  plaintiff : Plaintiff := Plaintiff.privatePerson
  /-- For a private person: they suffered injury in fact (P03). -/
  injuryInFact : Bool := false
  /-- For a private person: they lost money or property as a result of the violation (P03). -/
  lostMoneyOrProperty : Bool := false
  /-- The claim seeks representative claims or relief on behalf of others (P04). -/
  representative : Bool := false
  /-- The claimant complies with Code of Civil Procedure section 382 (P04). -/
  complies382 : Bool := false
  deriving DecidableEq, Repr

/-- True when the plaintiff may prosecute the injunction action: a public prosecutor listed
in P03 always may (including representative relief, P04); a private person only if they
have injury in fact and lost money or property, and, for representative relief, also comply
with CCP 382. Does NOT cover whether a violation occurred or what relief the court orders. -/
-- P03: "Actions for injunction under this section may be prosecuted by the Attorney General
-- or any district attorney, county counsel, city attorney, or city prosecutor ... or by any
-- person who has suffered injury in fact and has lost money or property as a result of a
-- violation of this chapter."
-- P04: "Any person may pursue representative claims or relief on behalf of others only if the
-- claimant meets the standing requirements of this section and complies with Section 382 of
-- the Code of Civil Procedure, but these limitations do not apply to claims brought under
-- this chapter by the Attorney General, or any district attorney, county counsel, city
-- attorney, or city prosecutor in this state."
def mayProsecute (c : Case) : Bool :=
  match c.plaintiff with
  | Plaintiff.privatePerson =>
      c.injuryInFact && c.lostMoneyOrProperty && (!c.representative || c.complies382)
  | _ => true

#guard mayProsecute { injuryInFact := true, lostMoneyOrProperty := true } = true
#guard mayProsecute { injuryInFact := true } = false
#guard mayProsecute { lostMoneyOrProperty := true } = false
#guard mayProsecute {} = false
#guard mayProsecute { injuryInFact := true, lostMoneyOrProperty := true, representative := true } = false
#guard mayProsecute { injuryInFact := true, lostMoneyOrProperty := true, representative := true, complies382 := true } = true
#guard mayProsecute { injuryInFact := true, representative := true, complies382 := true } = false
#guard mayProsecute { plaintiff := Plaintiff.attorneyGeneral } = true
#guard mayProsecute { plaintiff := Plaintiff.districtAttorney, representative := true } = true
#guard mayProsecute { plaintiff := Plaintiff.countyCounsel } = true
#guard mayProsecute { plaintiff := Plaintiff.cityAttorney, representative := true, complies382 := false } = true
#guard mayProsecute { plaintiff := Plaintiff.cityProsecutor } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Attorney General, no injury (P03): AG may prosecute
#guard (mayProsecute {plaintiff := Plaintiff.attorneyGeneral} == true)

-- DA representative without 382 (P03 P04): limits do not apply to DA
#guard (mayProsecute {plaintiff := Plaintiff.districtAttorney, representative := true, complies382 := false} == true)

-- county counsel (P03): listed
#guard (mayProsecute {plaintiff := Plaintiff.countyCounsel} == true)

-- city attorney representative (P03 P04): limits do not apply
#guard (mayProsecute {plaintiff := Plaintiff.cityAttorney, representative := true} == true)

-- city prosecutor (P03): listed
#guard (mayProsecute {plaintiff := Plaintiff.cityProsecutor} == true)

-- AG representative without 382 (P04): limits do not apply to AG
#guard (mayProsecute {plaintiff := Plaintiff.attorneyGeneral, representative := true, complies382 := false} == true)

-- private: injury and loss (P03): standing met
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, injuryInFact := true, lostMoneyOrProperty := true} == true)

-- private: injury, no loss (P03): must lose money or property
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, injuryInFact := true, lostMoneyOrProperty := false} == false)

-- private: loss, no injury (P03): must suffer injury in fact
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, injuryInFact := false, lostMoneyOrProperty := true} == false)

-- private: neither (P03): no standing
#guard (mayProsecute {} == false)

-- private representative with 382 (P04): standing + 382
#guard (mayProsecute {injuryInFact := true, lostMoneyOrProperty := true, representative := true, complies382 := true} == true)

-- private representative without 382 (P04): must comply with 382
#guard (mayProsecute {injuryInFact := true, lostMoneyOrProperty := true, representative := true, complies382 := false} == false)

-- private representative 382 but no standing (P04): must meet standing
#guard (mayProsecute {injuryInFact := false, lostMoneyOrProperty := true, representative := true, complies382 := true} == false)

-- private non-representative with 382 flag (P03): 382 irrelevant
#guard (mayProsecute {injuryInFact := true, lostMoneyOrProperty := true, representative := false, complies382 := true} == true)

end CaliforniaLaw.BPC.S17535

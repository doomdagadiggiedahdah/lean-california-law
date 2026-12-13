/-!
# Labor Code § 1304

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 154 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Failure to produce any permit or certificate either to work or to employ is prima facie evidence of the illegal employment of any minor whose permit or certificate is not produced.

**P02** Proof that any person was the manager or superintendent of any place of employment subject to this chapter at the time any minor is alleged to have been employed therein in violation of this chapter, is prima facie evidence that the person employed, or permitted the minor to work.

**P03** The sworn statement of the Labor Commissioner or his deputy or agents as to the age of any child affected by this chapter is prima facie evidence of the age of the child.
-/

/-!
## Choices made where the text is open

- P01: "any permit or certificate either to work or to employ" could mean one permit or both kinds (a work permit and an employer's permit). The header has one produced flag per minor, so I count a minor when the required permit is not produced.
- P01: the section applies only to a minor "whose permit or certificate is not produced"; I count only minors for whom a permit was required.
- P02: "employed, or permitted the minor to work" is taken as one prima facie conclusion; the header has a single Bool.
- P03: the section says "any child affected by this chapter", while P01 and P02 say "minor"; I treat them alike.
- P02: the person is only prima facie shown; whether the manager is also liable is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P01 counts only minors for whom a permit was required (permitRequired). The text just says 'any minor whose permit or certificate is not produced'. Limiting it to minors who needed a permit is a reasonable reading.
-/

namespace CaliforniaLaw.LAB.S1304

/-- One minor alleged to have been employed in violation of the chapter (P01). -/
structure Minor where
  /-- A permit or certificate to work or to employ was required for this minor (P01). -/
  permitRequired : Bool := true
  /-- The permit or certificate for this minor was produced (P01). -/
  permitProduced : Bool := false
  deriving DecidableEq, Repr

/-- Facts of a proceeding about employment of minors (P01-P03). -/
structure Case where
  /-- The minors alleged to have been employed (P01). -/
  minors : List Minor := []
  /-- Proof exists that the person was the manager or superintendent of a place of employment subject to the chapter when the minor was alleged to be employed there in violation (P02). -/
  provedManagerOrSuperintendent : Bool := false
  /-- A sworn statement of the Labor Commissioner, a deputy or agents states the child's age (P03). -/
  swornAgeStatement : Bool := false
  deriving DecidableEq, Repr

/-- Number of minors for whom failure to produce the required permit or certificate is prima facie evidence of illegal employment (P01). Does not cover whether the prima facie case is rebutted. -/
/- P01: "Failure to produce any permit or certificate either to work or to employ is prima facie evidence of the illegal
   employment of any minor whose permit or certificate is not produced." Counted per minor whose required permit
   was not produced. -/
def primaFacieIllegalEmploymentCount (c : Case) : Nat :=
  (c.minors.filter (fun m => m.permitRequired && !m.permitProduced)).length

/-- Whether the person is prima facie shown to have employed or permitted the minor to work (P02). -/
/- P02: "Proof that any person was the manager or superintendent of any place of employment subject to this chapter at
   the time any minor is alleged to have been employed therein in violation of this chapter, is prima facie evidence
   that the person employed, or permitted the minor to work." -/
def personPrimaFacieEmployed (c : Case) : Bool :=
  c.provedManagerOrSuperintendent

/-- Whether the sworn statement is prima facie evidence of the child's age (P03). -/
/- P03: "The sworn statement of the Labor Commissioner or his deputy or agents as to the age of any child affected by
   this chapter is prima facie evidence of the age of the child." -/
def agePrimaFacieProved (c : Case) : Bool :=
  c.swornAgeStatement

#guard primaFacieIllegalEmploymentCount {} == 0
#guard primaFacieIllegalEmploymentCount { minors := [{}] } == 1
#guard primaFacieIllegalEmploymentCount { minors := [{ permitProduced := true }] } == 0
#guard primaFacieIllegalEmploymentCount { minors := [{}, { permitProduced := true }, {}] } == 2
#guard primaFacieIllegalEmploymentCount { minors := [{ permitRequired := false }] } == 0
#guard personPrimaFacieEmployed {} == false
#guard personPrimaFacieEmployed { provedManagerOrSuperintendent := true } == true
#guard agePrimaFacieProved {} == false
#guard agePrimaFacieProved { swornAgeStatement := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no minors (P01): nobody
#guard (primaFacieIllegalEmploymentCount {} == 0)

-- one minor, permit not produced (P01): failure to produce
#guard (primaFacieIllegalEmploymentCount {minors := [{}]} == 1)

-- one minor, permit produced (P01): produced
#guard (primaFacieIllegalEmploymentCount {minors := [{permitProduced := true}]} == 0)

-- one minor, no permit required (P01): no permit required
#guard (primaFacieIllegalEmploymentCount {minors := [{permitRequired := false}]} == 0)

-- mixed three (P01): two not produced
#guard (primaFacieIllegalEmploymentCount {minors := [{}, {permitProduced := true}, {}]} == 2)

-- mixed four (P01): two required and not produced
#guard (primaFacieIllegalEmploymentCount {minors := [{}, {permitRequired := false}, {permitProduced := true}, {permitRequired := true, permitProduced := false}]} == 2)

-- all produced (P01): all produced
#guard (primaFacieIllegalEmploymentCount {minors := [{permitProduced := true}, {permitProduced := true}]} == 0)

-- manager proved (P02): prima facie employed
#guard (personPrimaFacieEmployed {provedManagerOrSuperintendent := true} == true)

-- manager not proved (P02): no proof
#guard (personPrimaFacieEmployed {} == false)

-- manager not proved, minors without permits (P01 P02): P01 is not proof of who employed
#guard (personPrimaFacieEmployed {minors := [{}]} == false)

-- sworn statement (P03): prima facie age
#guard (agePrimaFacieProved {swornAgeStatement := true} == true)

-- no sworn statement (P03): no statement
#guard (agePrimaFacieProved {} == false)

-- no sworn statement, manager proved (P02 P03): independent
#guard (agePrimaFacieProved {provedManagerOrSuperintendent := true} == false)

-- manager proved with sworn statement (P02 P03): P02 met
#guard (personPrimaFacieEmployed {provedManagerOrSuperintendent := true, swornAgeStatement := true, minors := [{permitProduced := true}]} == true)

end CaliforniaLaw.LAB.S1304

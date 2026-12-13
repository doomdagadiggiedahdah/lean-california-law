/-!
# Business and Professions Code § 17500.1

Status: **passed**

## The law

Stats. 1979, Ch. 653. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Notwithstanding any other provision of law, no trade or professional association, or state agency, state board, or state commission within the Department of Consumer Affairs shall enact any rule, regulation, or code of professional ethics which shall restrict or prohibit advertising by any commercial or professional person, firm, partnership or corporation which does not violate the provisions of Section 17500 of the Business and Professions Code, or which is not prohibited by other provisions of law.

**P02** The provisions of this section shall not apply to any rules or regulations heretofore or hereafter formulated pursuant to Section
6076.
-/

/-!
## Choices made where the text is open

- P01 says advertising "which does not violate ... Section 17500, or which is not prohibited by other provisions of law". Read literally, "or" means a rule is forbidden if the advertising lacks either problem (so a rule restricting advertising that violates 17500 but is not otherwise prohibited would be forbidden). I read it as "neither": a rule is forbidden only if the advertising both does not violate 17500 and is not prohibited by other law. Please confirm.
- Whether the Section 6076 exception (P02) covers a rule only partly formulated under it: modelled as a single fact.
- "Heretofore or hereafter" in P02 means timing is irrelevant; not modelled.
- Advertising that violates Section 17500 but is not prohibited by other law (or vice versa): "which does not violate ... 17500, or which is not prohibited by other provisions of law" can be read literally as either condition sufficing, or as requiring the advertising to be lawful under both.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says advertising 'which does not violate ... Section 17500, or which is not prohibited by other provisions of law'. Read literally, that protects advertising meeting either condition. The code reads it as protecting only advertising that violates neither (lawful advertising). That is a fair reading of the drafting.
- coveredRuleMaker merges trade or professional associations with DCA agencies, boards and commissions. This is fine, because both are covered alike.
-/

namespace CaliforniaLaw.BPC.S17500_1

/-- Facts about a rule restricting advertising (P01-P02). -/
structure Case where
  /-- Whether the rule-maker is a trade or professional association, or a state agency, board or commission within the Department of Consumer Affairs (P01). -/
  coveredRuleMaker : Bool := true
  /-- Whether the rule, regulation or code of ethics restricts or prohibits advertising by a commercial or professional person, firm, partnership or corporation (P01). -/
  restrictsAdvertising : Bool := true
  /-- Whether the restricted advertising violates Business and Professions Code Section 17500 (P01). -/
  advertisingViolates17500 : Bool := false
  /-- Whether the restricted advertising is prohibited by other provisions of law (P01). -/
  advertisingProhibitedByOtherLaw : Bool := false
  /-- Whether the rule or regulation was formulated pursuant to Section 6076 (P02). -/
  formulatedUnderSection6076 : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section forbids the rule-maker from enacting the rule. True means enacting it is prohibited. Does not cover other grounds for invalidity. -/
-- "no trade or professional association, or state agency, state board, or state commission within
-- the Department of Consumer Affairs shall enact any rule, regulation, or code of professional
-- ethics which shall restrict or prohibit advertising ... which does not violate the provisions of
-- Section 17500 ..., or which is not prohibited by other provisions of law." P02: "shall not apply to
-- any rules or regulations ... formulated pursuant to Section 6076."
-- Reading chosen: the "or" is read as "neither": a rule may restrict only advertising that violates
-- 17500 or is prohibited by other law; so forbidden when it violates neither.
def enactmentProhibited (c : Case) : Bool :=
  c.coveredRuleMaker && c.restrictsAdvertising &&
    !c.advertisingViolates17500 && !c.advertisingProhibitedByOtherLaw &&
    !c.formulatedUnderSection6076

#guard enactmentProhibited { } = true
#guard enactmentProhibited { advertisingViolates17500 := true } = false
#guard enactmentProhibited { advertisingProhibitedByOtherLaw := true } = false
#guard enactmentProhibited { advertisingViolates17500 := true, advertisingProhibitedByOtherLaw := true } = false
#guard enactmentProhibited { formulatedUnderSection6076 := true } = false
#guard enactmentProhibited { coveredRuleMaker := false } = false
#guard enactmentProhibited { restrictsAdvertising := false } = false
#guard enactmentProhibited { coveredRuleMaker := true, restrictsAdvertising := true, formulatedUnderSection6076 := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lawful advertising restricted (P01): covered rule-maker may not restrict lawful advertising
#guard (enactmentProhibited {} == true)

-- advertising violates 17500 and other law (P01): unlawful advertising may be restricted
#guard (enactmentProhibited {advertisingViolates17500 := true, advertisingProhibitedByOtherLaw := true} == false)

-- not a covered rule-maker (P01): only trade/professional associations and DCA bodies
#guard (enactmentProhibited {coveredRuleMaker := false} == false)

-- rule does not restrict advertising (P01): only advertising restrictions
#guard (enactmentProhibited {restrictsAdvertising := false} == false)

-- Section 6076 rule (P02): section does not apply
#guard (enactmentProhibited {formulatedUnderSection6076 := true} == false)

-- 6076 and not covered (P01 P02): both exclude
#guard (enactmentProhibited {formulatedUnderSection6076 := true, coveredRuleMaker := false} == false)

-- 6076 and unlawful advertising (P01 P02): both exclude
#guard (enactmentProhibited {formulatedUnderSection6076 := true, advertisingViolates17500 := true, advertisingProhibitedByOtherLaw := true} == false)

-- not covered, unlawful advertising (P01): not covered
#guard (enactmentProhibited {coveredRuleMaker := false, advertisingViolates17500 := true, advertisingProhibitedByOtherLaw := true} == false)

-- not restricting, 6076 (P01 P02): both exclude
#guard (enactmentProhibited {restrictsAdvertising := false, formulatedUnderSection6076 := true} == false)

-- not covered and not restricting (P01): not covered
#guard (enactmentProhibited {coveredRuleMaker := false, restrictsAdvertising := false} == false)

-- not restricting, unlawful advertising (P01): no restriction
#guard (enactmentProhibited {restrictsAdvertising := false, advertisingViolates17500 := true, advertisingProhibitedByOtherLaw := true} == false)

-- explicit lawful advertising (P01): lawful advertising restricted by covered body
#guard (enactmentProhibited {coveredRuleMaker := true, restrictsAdvertising := true, advertisingViolates17500 := false, advertisingProhibitedByOtherLaw := false, formulatedUnderSection6076 := false} == true)

end CaliforniaLaw.BPC.S17500_1

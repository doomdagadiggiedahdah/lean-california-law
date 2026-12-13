/-!
# Code of Civil Procedure § 404.1

Status: **passed with doubts**

## The law

Stats. 1972, Ch. 1162. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** Coordination of civil actions sharing a common question of fact or law is appropriate if one judge hearing all of the actions for all purposes in a selected site or sites will promote the ends of justice taking into account whether the common question of fact or law is predominating and significant to the litigation; the convenience of parties, witnesses, and counsel; the relative development of the actions and the work product of counsel; the efficient utilization of judicial facilities and manpower; the calendar of the courts; the disadvantages of duplicative and inconsistent rulings, orders, or judgments; and, the likelihood of settlement of the actions without further
litigation should coordination be denied.
-/

/-!
## Doubts

- The field `promotesEndsOfJustice` hands over the very conclusion P01 is supposed to decide: whether one judge hearing all the actions would promote the ends of justice, taking the listed factors into account. `coordinationAppropriate` reduces to commonQuestion && promotesEndsOfJustice. The seven factor fields then have no effect on the answer. For example: In a case where every factor field is true, including predominance, convenience, efficiency and avoiding inconsistent rulings, but `promotesEndsOfJustice` is left at its default of false, the facts say coordination is not appropriate. The reverse also happens: every factor is unfavorable, `promotesEndsOfJustice` is true, and coordination comes out appropriate. The factors the section lists never affect the result.
-/

/-!
## Choices made where the text is open

- Should the individual factors (predominating common question, convenience, development, efficiency, calendar, inconsistency, settlement likelihood) have any mechanical effect? I treated them as inputs to the court's overall finding promotesEndsOfJustice and did not combine them.
- Does "common question ... predominating and significant" make commonQuestionPredominating a required element rather than one factor? I treated it as a factor only.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says coordination 'is appropriate if' it promotes the ends of justice; the code treats this as the full test (both necessary and sufficient). That is a fair reading of a standard-setting section.
- The code requires a common question of fact or law as a precondition. The text puts it in the subject ('civil actions sharing a common question'), so this is a fair reading.
- The seven factors are recorded as fields but never used; the result depends only on the court's overall finding promotesEndsOfJustice. The section gives no weights, so this cannot be computed, but the factor fields have no effect on the answer.
-/

namespace CaliforniaLaw.CCP.S404_1

/-- Facts about a set of civil actions proposed for coordination (P01). Each factor is a yes/no judgment left to the court; true means it favors coordination. -/
structure Case where
  /-- The actions share a common question of fact or law (P01). -/
  commonQuestion : Bool := false
  /-- The common question is predominating and significant to the litigation (P01). -/
  commonQuestionPredominating : Bool := false
  /-- Coordination favors the convenience of parties, witnesses and counsel (P01). -/
  convenienceFavors : Bool := false
  /-- The relative development of the actions and counsel's work product favor coordination (P01). -/
  developmentFavors : Bool := false
  /-- Coordination favors efficient use of judicial facilities and manpower (P01). -/
  efficiencyFavors : Bool := false
  /-- The calendar of the courts favors coordination (P01). -/
  calendarFavors : Bool := false
  /-- Coordination avoids the disadvantages of duplicative and inconsistent rulings, orders or judgments (P01). -/
  avoidsInconsistency : Bool := false
  /-- Settlement without further litigation is likely if coordination is denied; true weighs AGAINST coordination (P01). -/
  settlementLikelyIfDenied : Bool := false
  /-- Overall, one judge hearing all actions for all purposes at a selected site will promote the ends of justice, as the court finds after weighing the factors (P01). -/
  promotesEndsOfJustice : Bool := false
  deriving DecidableEq, Repr

/-- True if coordination is appropriate under P01: the actions share a common question and one judge hearing them will promote the ends of justice. Does NOT cover the procedure or choice of site. -/
-- "Coordination of civil actions sharing a common question of fact or law is appropriate if
-- one judge hearing all of the actions for all purposes in a selected site or sites will
-- promote the ends of justice taking into account ..." the listed factors.
-- Reading: the individual factors are inputs to the court's overall finding, which is
-- promotesEndsOfJustice; the rule is common question AND that finding. The factors are not
-- recombined here (their weights are for the court).
def coordinationAppropriate (c : Case) : Bool :=
  c.commonQuestion && c.promotesEndsOfJustice

#guard coordinationAppropriate { commonQuestion := true, promotesEndsOfJustice := true } = true
#guard coordinationAppropriate { commonQuestion := true, promotesEndsOfJustice := false } = false
#guard coordinationAppropriate { commonQuestion := false, promotesEndsOfJustice := true } = false
#guard coordinationAppropriate {} = false
#guard coordinationAppropriate { commonQuestion := true, promotesEndsOfJustice := true, settlementLikelyIfDenied := true } = true
#guard coordinationAppropriate { commonQuestion := true, commonQuestionPredominating := true, convenienceFavors := true, developmentFavors := true, efficiencyFavors := true, calendarFavors := true, avoidsInconsistency := true } = false
#guard coordinationAppropriate { commonQuestion := false, commonQuestionPredominating := true, promotesEndsOfJustice := true } = false
#guard coordinationAppropriate { commonQuestion := true, promotesEndsOfJustice := true, commonQuestionPredominating := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing found (P01): no common question and no finding that one judge promotes justice
#guard (coordinationAppropriate {} == false)

-- common question and promotes justice (P01): both conditions of P01 met
#guard (coordinationAppropriate {commonQuestion := true, promotesEndsOfJustice := true} == true)

-- no common question but promotes justice (P01): P01 covers only actions sharing a common question of fact or law
#guard (coordinationAppropriate {commonQuestion := false, promotesEndsOfJustice := true} == false)

-- common question but does not promote justice (P01): appropriate only if one judge will promote the ends of justice
#guard (coordinationAppropriate {commonQuestion := true, promotesEndsOfJustice := false} == false)

-- all factors favor but no overall finding (P01): factors are only taken into account; the test is whether it promotes the ends of justice
#guard (coordinationAppropriate {commonQuestion := true, commonQuestionPredominating := true, convenienceFavors := true, developmentFavors := true, efficiencyFavors := true, calendarFavors := true, avoidsInconsistency := true, promotesEndsOfJustice := false} == false)

-- everything true except common question (P01): actions must share a common question
#guard (coordinationAppropriate {commonQuestion := false, commonQuestionPredominating := true, convenienceFavors := true, developmentFavors := true, efficiencyFavors := true, calendarFavors := true, avoidsInconsistency := true, promotesEndsOfJustice := true} == false)

-- settlement likely but justice promoted (P01): settlement likelihood is only a factor weighed into the overall finding
#guard (coordinationAppropriate {commonQuestion := true, settlementLikelyIfDenied := true, promotesEndsOfJustice := true} == true)

-- not predominating but justice promoted (P01): predominance is a factor taken into account, not a separate requirement
#guard (coordinationAppropriate {commonQuestion := true, commonQuestionPredominating := false, promotesEndsOfJustice := true} == true)

-- convenience and efficiency against, justice promoted (P01): factors are weighed, overall finding governs
#guard (coordinationAppropriate {commonQuestion := true, convenienceFavors := false, efficiencyFavors := false, promotesEndsOfJustice := true} == true)

-- all factors favor and justice promoted (P01): both requirements met
#guard (coordinationAppropriate {commonQuestion := true, commonQuestionPredominating := true, convenienceFavors := true, developmentFavors := true, efficiencyFavors := true, calendarFavors := true, avoidsInconsistency := true, promotesEndsOfJustice := true} == true)

-- predominating common question but not promoting justice (P01): overall finding required
#guard (coordinationAppropriate {commonQuestion := true, commonQuestionPredominating := true, promotesEndsOfJustice := false} == false)

-- several factors against, justice promoted (P01): factors only considered; overall finding governs
#guard (coordinationAppropriate {commonQuestion := true, avoidsInconsistency := false, calendarFavors := false, developmentFavors := false, promotesEndsOfJustice := true} == true)

-- all factors and settlement likely, no finding, no common question (P01): neither requirement met
#guard (coordinationAppropriate {convenienceFavors := true, efficiencyFavors := true, settlementLikelyIfDenied := true} == false)

end CaliforniaLaw.CCP.S404_1

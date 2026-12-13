/-!
# Commercial Code § 5103

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 47 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) This division applies to letters of credit and to certain rights and obligations arising out of transactions involving letters of credit.

**P02** (b) The statement of a rule in this division does not by itself require, imply, or negate application of the same or a different rule to a situation not provided for, or to a person not specified, in this division.

**P03** (c) With the exception of this subdivision, subdivisions (a) and (d), paragraphs 9 and 10 of subdivision (a) of Section 5102, subdivision (d) of Section 5106, and subdivision (d) of Section 5114, and except to the extent prohibited in Section 1302 and subdivision (d) of Section 5117, the effect of this division may be varied by agreement or by a provision stated or incorporated by reference in an undertaking.

**P04** A term in an agreement or undertaking
generally excusing liability or generally limiting remedies for failure to perform obligations is not sufficient to vary obligations prescribed by this division.

**P05** (d) Rights and obligations of an issuer to a beneficiary or a nominated person under a letter of credit are independent of the existence, performance, or nonperformance of a contract or arrangement out of which the letter of credit arises or which underlies it, including contracts or arrangements between the issuer and the applicant and between the applicant and the beneficiary.
-/

/-!
## Choices made where the text is open

- P04: a general exculpatory term is "not sufficient to vary obligations"; I treat it as making the variation ineffective. A term that is general but also specific in part is not distinguished.
- P03: subdivision (d) (independence principle, P05) is listed as non-variable; the header folds that into ruleIsNonvariable, which I rely on.
-/

/-!
## Points a checker marked as unclear or missing

- 'except to the extent prohibited' in 1302/5117(d) suggests partial prohibition; the model uses a single all-or-nothing Boolean, which is a fair simplification.
- Scope (P01), no-implication rule (P02) and independence principle (P05) are not modeled beyond 5103(d) being non-variable.
-/

namespace CaliforniaLaw.COM.S5103

/-- Facts about a term that someone wants to vary by agreement. -/
structure Case where
  /-- The rule concerned is subdivision (a), (c) or (d) of this section (5103), paragraph 9 or 10 of Section 5102(a), Section 5106(d), or Section 5114(d) (P03); these cannot be varied. -/
  ruleIsNonvariable : Bool := false
  /-- Variation is prohibited by Section 1302 (P03). Left to that section: one yes/no. -/
  prohibitedBy1302 : Bool := false
  /-- Variation is prohibited by Section 5117(d) (P03). Left to that section: one yes/no. -/
  prohibitedBy5117d : Bool := false
  /-- The variation is made by agreement or by a provision stated or incorporated by reference in an undertaking (P03). -/
  variedByAgreementOrUndertaking : Bool := false
  /-- The term only generally excuses liability or generally limits remedies for failure to perform obligations (P04). -/
  generalExculpatoryTerm : Bool := false
  deriving DecidableEq, Repr

/-- Whether the term is effective to vary the effect of this division (true = effective). Does not cover whether the underlying rule is otherwise satisfied. -/
-- "With the exception of [the listed provisions], and except to the extent prohibited in Section 1302
-- and subdivision (d) of Section 5117, the effect of this division may be varied by agreement or by a
-- provision stated or incorporated by reference in an undertaking." (P03)
-- "A term ... generally excusing liability or generally limiting remedies ... is not sufficient to
-- vary obligations prescribed by this division." (P04)
def variationEffective (c : Case) : Bool :=
  c.variedByAgreementOrUndertaking && !c.ruleIsNonvariable && !c.prohibitedBy1302
    && !c.prohibitedBy5117d && !c.generalExculpatoryTerm

#guard variationEffective { variedByAgreementOrUndertaking := true } = true
#guard variationEffective {} = false
#guard variationEffective { variedByAgreementOrUndertaking := true, ruleIsNonvariable := true } = false
#guard variationEffective { variedByAgreementOrUndertaking := true, prohibitedBy1302 := true } = false
#guard variationEffective { variedByAgreementOrUndertaking := true, prohibitedBy5117d := true } = false
#guard variationEffective { variedByAgreementOrUndertaking := true, generalExculpatoryTerm := true } = false
#guard variationEffective { ruleIsNonvariable := false, prohibitedBy1302 := false } = false
#guard variationEffective { variedByAgreementOrUndertaking := true, ruleIsNonvariable := false, prohibitedBy1302 := false, prohibitedBy5117d := false, generalExculpatoryTerm := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no agreement (P03): variation must be by agreement or undertaking provision
#guard (variationEffective {} == false)

-- variable rule varied by agreement (P03): effect may be varied by agreement
#guard (variationEffective {variedByAgreementOrUndertaking := true} == true)

-- nonvariable rule (P03): listed provisions excepted
#guard (variationEffective {variedByAgreementOrUndertaking := true, ruleIsNonvariable := true} == false)

-- prohibited by 1302 (P03): except to extent prohibited in Section 1302
#guard (variationEffective {variedByAgreementOrUndertaking := true, prohibitedBy1302 := true} == false)

-- prohibited by 5117(d) (P03): except to extent prohibited in 5117(d)
#guard (variationEffective {variedByAgreementOrUndertaking := true, prohibitedBy5117d := true} == false)

-- general exculpatory term (P04): general excuse of liability not sufficient
#guard (variationEffective {variedByAgreementOrUndertaking := true, generalExculpatoryTerm := true} == false)

-- exculpatory without agreement (P03 P04): neither condition met
#guard (variationEffective {generalExculpatoryTerm := true} == false)

-- nonvariable without agreement (P03): no agreement and nonvariable
#guard (variationEffective {ruleIsNonvariable := true} == false)

-- nonvariable and 1302 (P03): barred twice
#guard (variationEffective {variedByAgreementOrUndertaking := true, ruleIsNonvariable := true, prohibitedBy1302 := true} == false)

-- 1302 and 5117(d) (P03): prohibited
#guard (variationEffective {variedByAgreementOrUndertaking := true, prohibitedBy1302 := true, prohibitedBy5117d := true} == false)

-- exculpatory on nonvariable (P03 P04): barred
#guard (variationEffective {variedByAgreementOrUndertaking := true, ruleIsNonvariable := true, generalExculpatoryTerm := true} == false)

-- everything true (P03 P04): barred
#guard (variationEffective {variedByAgreementOrUndertaking := true, ruleIsNonvariable := true, prohibitedBy1302 := true, prohibitedBy5117d := true, generalExculpatoryTerm := true} == false)

-- variable rule, decide form (P03): freely variable
#guard (decide (variationEffective {variedByAgreementOrUndertaking := true, ruleIsNonvariable := false, prohibitedBy1302 := false, prohibitedBy5117d := false, generalExculpatoryTerm := false} = true))

-- 5117(d) without agreement (P03): no agreement
#guard (variationEffective {prohibitedBy5117d := true} == false)

end CaliforniaLaw.COM.S5103

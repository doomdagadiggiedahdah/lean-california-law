/-!
# Civil Code § 1916.12

Status: **passed**

## The law

Stats. 2026, Ch. 28, Sec. 12 (SB 170, 2025-26 session). In force from 2026-07-01.

**P01** (a) The Legislature finds that the economic environment of financial institutions has become increasingly volatile as a result of regulatory revisions enacted by the United States Congress and federal agencies including, but not necessarily limited to, the Comptroller of the Currency, the Federal Home Loan Bank Board, Federal Reserve Board, and the Depository Institutions Deregulation Committee.

**P02** The Legislature further finds that deposit rate ceilings are being phased out while the cost of and competition for funds have escalated.

**P03** It is the purpose of this section to maintain the quality of competition between state-licensed and federally regulated financial institutions in the field of mortgage lending, as well as promote the convenience, advantage and best interests of California residents in their pursuit of adequate and
available housing.

**P04** In order to remain competitive and provide the optimum housing environment for the citizens of California, state institutions require the ability to respond in a timely manner to changes in mortgage lending parameters initiated at the federal level.

**P05** Local regulatory guidelines must promote continued parity between the state and federal levels in order to avoid creation of discriminatory burdens upon state institutions and to protect interests held by California citizens.

**P06** It is the intent of the Legislature to eliminate past and prevent future inequities between state and federal financial institutions doing business in the State of California by creating a sensitive and responsive mortgage parity procedure.

**P07** (b) The Secretary of Business and Consumer Services or the secretary’s designee as defined by subdivision (c) of Section 1918.5, shall have the authority to prescribe rules and regulations extending to lenders who make loans upon the security of residential real property any right, power, privilege or duty relating to mortgage instruments that is equivalent to authority extended to federally regulated financial institutions by federal statute or regulation.

**P08** (c) In order to grant equivalent mortgage lending authority to state financial institutions to that which has been extended to federal financial institutions, the secretary or the secretary’s designee shall adopt such regulations within 60 days of the effective date of the statute or regulation extending the comparable right, power, privilege, or duty to federally regulated financial institutions.

**P09** (d) The provisions of Sections 1916.5, 1916.6, 1916.7, 1916.8, and 1916.9, and any other provisions of law relating to the requirements for changes in the rate of interest on loans, shall not be applicable to loans made pursuant to the provisions of this section and regulations promulgated thereunder.

**P10** (e) Any regulations adopted pursuant to this section shall expire on January 1 of the second succeeding year following the end of the calendar year in which the regulation was promulgated.

**P11** Subsequent amendments to these regulations cannot extend this expiration date.

**P12** (f) The amendments made to this section
by the act adding this subdivision shall become operative on July 1, 2026.
-/

/-!
## Choices made where the text is open

- P08: "within 60 days of the effective date" is read as deadline = effective day + 60 (inclusive). Confirm how days are counted.
- P10: "January 1 of the second succeeding year following the end of the calendar year" is read as promulgation year + 2 (as the header states). Confirm (a regulation promulgated in 2026 expires January 1, 2028).
- P12: the section is operative July 1, 2026; no date input exists in the header, so the rules do not check it.
-/

/-!
## Points a checker marked as unclear or missing

- P09 rateChangeRulesApply returns true for any loan not made under this section. The section only says those rules do not apply to loans made under it; whether they apply to other loans depends on those other sections. The code's choice is harmless.
- P07 (scope of the secretary's authority: residential real property security, equivalence to federal authority) is not modeled. P01-P06 are findings and purpose with no operative rule.
-/

namespace CaliforniaLaw.CIV.S1916_12

/-- A regulation or loan under the mortgage parity procedure. -/
structure Case where
  /-- Day number (counted from any common day 0) on which the federal statute or regulation extending the comparable right, power, privilege or duty to federally regulated institutions took effect (P08). -/
  federalEffectiveDay : Nat := 0
  /-- Calendar year in which a regulation under this section was promulgated (P10). -/
  promulgationYear : Nat := 0
  /-- True if a loan was made pursuant to this section and its regulations (P09). -/
  loanMadeUnderThisSection : Bool := false
  deriving DecidableEq, Repr

/-- Last day number (same scale as federalEffectiveDay) by which the secretary must adopt the regulations: 60 days after the federal effective day (P08). -/
/- "the secretary or the secretary's designee shall adopt such regulations within 60 days of the effective date of the statute or regulation extending the comparable right, power, privilege, or duty to federally regulated financial institutions."
   Plainest reading: the deadline day is the effective day plus 60 (day 60 itself is still in time). -/
def adoptionDeadlineDay (c : Case) : Nat := c.federalEffectiveDay + 60

/-- The year whose January 1 is the expiration date of a regulation: the second succeeding year after the calendar year of promulgation, i.e. promulgationYear + 2 (P10); amendments cannot extend it (P11). -/
/- "Any regulations adopted pursuant to this section shall expire on January 1 of the second succeeding year following the end of the calendar year in which the regulation was promulgated. Subsequent amendments to these regulations cannot extend this expiration date."
   The result depends only on the promulgation year, so amendments cannot change it. -/
def regulationExpiryYear (c : Case) : Nat := c.promulgationYear + 2

/-- True if Sections 1916.5-1916.9 and other rate-change requirements apply to the loan; they do not apply to loans made under this section (P09). -/
/- "The provisions of Sections 1916.5, 1916.6, 1916.7, 1916.8, and 1916.9, and any other provisions of law relating to the requirements for changes in the rate of interest on loans, shall not be applicable to loans made pursuant to the provisions of this section and regulations promulgated thereunder." -/
def rateChangeRulesApply (c : Case) : Bool := !c.loanMadeUnderThisSection

#guard adoptionDeadlineDay {} == 60
#guard adoptionDeadlineDay { federalEffectiveDay := 100 } == 160
#guard adoptionDeadlineDay { federalEffectiveDay := 1 } == 61
#guard regulationExpiryYear { promulgationYear := 2026 } == 2028
#guard regulationExpiryYear { promulgationYear := 2027 } == 2029
#guard regulationExpiryYear { promulgationYear := 2026 } != 2027
#guard rateChangeRulesApply {} == true
#guard rateChangeRulesApply { loanMadeUnderThisSection := true } == false
#guard rateChangeRulesApply { loanMadeUnderThisSection := false, promulgationYear := 2026 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline from day 0 (P08): within 60 days
#guard (adoptionDeadlineDay {federalEffectiveDay := 0} == 60)

-- deadline from day 5 (P08): 5 + 60
#guard (adoptionDeadlineDay {federalEffectiveDay := 5} == 65)

-- deadline from day 100 (P08): 100 + 60
#guard (adoptionDeadlineDay {federalEffectiveDay := 100} == 160)

-- deadline from day 365 (P08): 365 + 60
#guard (adoptionDeadlineDay {federalEffectiveDay := 365} == 425)

-- deadline from day 1000 (P08): 1000 + 60
#guard (adoptionDeadlineDay {federalEffectiveDay := 1000} == 1060)

-- promulgated 2026 (P10): Jan 1 of second succeeding year
#guard (regulationExpiryYear {promulgationYear := 2026} == 2028)

-- promulgated 2027 (P10): +2
#guard (regulationExpiryYear {promulgationYear := 2027} == 2029)

-- promulgated 2030 (P10): +2
#guard (regulationExpiryYear {promulgationYear := 2030} == 2032)

-- promulgated 2025 (P10): +2
#guard (regulationExpiryYear {promulgationYear := 2025} == 2027)

-- promulgated 1999 (P10): +2
#guard (regulationExpiryYear {promulgationYear := 1999} == 2001)

-- loan under section (P09): rate change rules not applicable
#guard (rateChangeRulesApply {loanMadeUnderThisSection := true} == false)

-- other loan (P09): not excluded
#guard (rateChangeRulesApply {loanMadeUnderThisSection := false} == true)

-- loan under section with other facts (P09): other facts irrelevant
#guard (rateChangeRulesApply {loanMadeUnderThisSection := true, federalEffectiveDay := 50, promulgationYear := 2027} == false)

end CaliforniaLaw.CIV.S1916_12

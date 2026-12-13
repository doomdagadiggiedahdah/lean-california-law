/-!
# Civil Code § 1785.1

Status: **passed**

## The law

Stats. 1982, Ch. 1127, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** The Legislature finds and declares as follows:

**P02** (a) An elaborate mechanism has been developed for investigating and evaluating the credit worthiness, credit standing, credit capacity, and general reputation of consumers.

**P03** (b) Consumer credit reporting agencies have assumed a vital role in assembling and evaluating consumer credit and other information on consumers.

**P04** (c) There is a need to insure that consumer credit reporting agencies exercise their grave
responsibilities with fairness, impartiality, and a respect for the consumer’s right to privacy.

**P05** (d) It is the purpose of this title to require that consumer credit reporting agencies adopt reasonable procedures for meeting the needs of commerce for consumer credit, personnel, insurance, hiring of a dwelling unit, and other information in a manner which is fair and equitable to the consumer, with regard to the confidentiality, accuracy, relevancy, and proper utilization of such information in accordance with the requirements of this title.

**P06** (e) The Legislature hereby intends to regulate consumer credit reporting agencies pursuant to this title in a manner which will best protect the interests of the people of the State of California.

**P07** (f) The extension of credit is a privilege and not a right.

**P08** Nothing in this title
shall preclude a creditor from denying credit to any applicant providing such denial is based on factors not inconsistent with present law.

**P09** (g) Any clauses in contracts which prohibit any action required by this title are not in the public interest and shall be considered unenforceable.

**P10** This shall not invalidate the other terms of such a contract.
-/

/-!
## Choices made where the text is open

- P10 says the other terms of the contract are not invalidated. I read this as: the other terms are not made unenforceable by this rule (they stay as they would otherwise be, so the function returns false). Should it say more than that?
- P08 (a creditor may deny credit on factors not inconsistent with present law) is a savings clause and is not modelled. Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- P08 (a creditor may deny credit on factors not inconsistent with present law) is not modeled. The findings P01-P07 are not operative.
-/

namespace CaliforniaLaw.CIV.S1785_1

/-- A contract clause (P09, P10). -/
structure Case where
  /-- True if the clause prohibits an action required by this title (P09). -/
  prohibitsActionRequiredByTitle : Bool := false
  /-- True if the question is about the other terms of the same contract, not the clause itself (P10). -/
  askingAboutOtherTerms : Bool := false
  deriving DecidableEq, Repr

/-- True if the clause or term in question is unenforceable under P09-P10. Other terms of the contract are not invalidated (P10). Does not cover the findings or purposes in the other paragraphs. -/
-- (g) "Any clauses in contracts which prohibit any action required by this title are not in the
-- public interest and shall be considered unenforceable. This shall not invalidate the other
-- terms of such a contract."
def unenforceable (c : Case) : Bool :=
  c.prohibitsActionRequiredByTitle && !c.askingAboutOtherTerms

#guard unenforceable { prohibitsActionRequiredByTitle := true } == true
#guard unenforceable { prohibitsActionRequiredByTitle := false } == false
#guard unenforceable { prohibitsActionRequiredByTitle := true, askingAboutOtherTerms := true } == false
#guard unenforceable { prohibitsActionRequiredByTitle := false, askingAboutOtherTerms := true } == false
#guard unenforceable {} == false
#guard unenforceable { askingAboutOtherTerms := true } == false
#guard unenforceable { prohibitsActionRequiredByTitle := true, askingAboutOtherTerms := false } == true
#guard unenforceable { prohibitsActionRequiredByTitle := false, askingAboutOtherTerms := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- clause prohibits required action (P09): such clauses shall be considered unenforceable
#guard (unenforceable { prohibitsActionRequiredByTitle := true, askingAboutOtherTerms := false } == true)

-- clause prohibits required action (decide) (P09): such clauses shall be considered unenforceable
#guard (decide (unenforceable { prohibitsActionRequiredByTitle := true } = true))

-- clause does not prohibit required action (P09): only clauses prohibiting required actions are unenforceable
#guard (unenforceable { prohibitsActionRequiredByTitle := false, askingAboutOtherTerms := false } == false)

-- defaults (P09): ordinary clause not affected
#guard (unenforceable {} == false)

-- other terms of contract with bad clause (P10): does not invalidate the other terms
#guard (unenforceable { prohibitsActionRequiredByTitle := true, askingAboutOtherTerms := true } == false)

-- other terms of contract with bad clause (decide) (P10): does not invalidate the other terms
#guard (decide (unenforceable { prohibitsActionRequiredByTitle := true, askingAboutOtherTerms := true } = false))

-- other terms, no bad clause (P09 P10): nothing makes them unenforceable
#guard (unenforceable { prohibitsActionRequiredByTitle := false, askingAboutOtherTerms := true } == false)

-- other terms flag only (P10): other terms remain valid
#guard (unenforceable { askingAboutOtherTerms := true } == false)

-- bad clause void but other terms survive (P09 P10): clause unenforceable, rest of contract stands
#guard ((unenforceable { prohibitsActionRequiredByTitle := true } && !unenforceable { prohibitsActionRequiredByTitle := true, askingAboutOtherTerms := true }) == true)

-- bad clause negated check (P09): such clauses are unenforceable
#guard ((!unenforceable { prohibitsActionRequiredByTitle := true }) == false)

-- good clause negated check (P09): ordinary clause enforceable as far as this section says
#guard ((!unenforceable { prohibitsActionRequiredByTitle := false }) == true)

-- only the prohibiting clause flips the result (P09): prohibiting clause unenforceable, other clause not
#guard ((unenforceable { prohibitsActionRequiredByTitle := true } != unenforceable { prohibitsActionRequiredByTitle := false }) == true)

end CaliforniaLaw.CIV.S1785_1

/-!
# Civil Code § 1916.2

Status: **passed**

## The law

Stats. 1987, Ch. 764, Sec. 5. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** The restrictions upon rates of interest contained in Section 1 of Article XV of the California Constitution do not apply to any loans made by, or forbearances of, a public retirement or pension system that is created, authorized, and regulated by the laws of a state other than California, or the laws of a local agency of a state other than California.

**P02** This section establishes as an exempt class of persons pursuant to Section 1 of Article XV of the California Constitution, any public retirement or pension system that is created, authorized, and regulated by the laws of a state other than California, or the laws
of a local agency of a state other than California.
-/

/-!
## Choices made where the text is open

- P02 makes such a pension system an exempt class of lender. Should the exemption also cover transactions that are not a loan or forbearance? It is modelled as requiring a loan or forbearance, as in P01.
- "created, authorized, and regulated by the laws of a state other than California, or the laws of a local agency of a state other than California": read as one set of laws (state or local agency of another state) that must do all three, per the header's single flag.
- A qualifying out-of-state public pension system in a transaction that is not a loan or forbearance: P01 limits the exemption to loans and forbearances, but P02 makes the system an exempt class of persons generally, so whether this section exempts the transaction is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes such systems an 'exempt class of persons' without the loan/forbearance qualifier. The code requires isLoanOrForbearance, following P01. Art. XV §1 restrictions concern loans and forbearances in any case, so this is a fair reading.
- The code requires all three conditions (created, authorized, and regulated) under the same governing laws. A system created by one non-California state law and regulated by a local agency's law of another non-California state cannot be represented in this model. The text reads most naturally as a single body of law.
-/

namespace CaliforniaLaw.CIV.S1916_2

/-- Which government's laws created, authorized and regulate the lender (P01). -/
inductive Source where
  | california
  | otherState
  | localAgencyOfOtherState
  | other
  deriving DecidableEq, Repr

/-- Facts about one transaction (P01, P02). -/
structure Case where
  /-- The transaction is a loan made by, or a forbearance of, the lender (P01). -/
  isLoanOrForbearance : Bool := false
  /-- Lender is a public retirement or pension system (P01). -/
  isPublicRetirementOrPensionSystem : Bool := false
  /-- Whose laws govern the lender (P01). -/
  governedBy : Source := Source.other
  /-- The system is created, authorized, and regulated by those laws (all three) (P01). -/
  createdAuthorizedRegulatedByThoseLaws : Bool := false
  deriving DecidableEq, Repr

/-- True if the interest rate restrictions of Article XV, Section 1 of the California Constitution do NOT apply to this transaction under this section (P01, P02). False means this section does not exempt it; other exemptions are not covered. -/
/- P01 "The restrictions upon rates of interest contained in Section 1 of Article XV ... do not
   apply to any loans made by, or forbearances of, a public retirement or pension system that is
   created, authorized, and regulated by the laws of a state other than California, or the laws
   of a local agency of a state other than California."
   P02 "This section establishes as an exempt class of persons ... any public retirement or
   pension system that is created, authorized, and regulated by the laws of a state other than
   California, or the laws of a local agency of a state other than California."
   Reading chosen: the exemption applies to a loan or forbearance (P01); P02 supplies the same class. -/
def usuryLimitExempt (c : Case) : Bool :=
  c.isLoanOrForbearance && c.isPublicRetirementOrPensionSystem &&
    (match c.governedBy with
     | Source.otherState => true
     | Source.localAgencyOfOtherState => true
     | Source.california => false
     | Source.other => false) &&
    c.createdAuthorizedRegulatedByThoseLaws

-- Tests
#guard usuryLimitExempt ({ isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := true } : Case) == true
#guard usuryLimitExempt ({ isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.localAgencyOfOtherState, createdAuthorizedRegulatedByThoseLaws := true } : Case) == true
#guard usuryLimitExempt ({ isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.california, createdAuthorizedRegulatedByThoseLaws := true } : Case) == false
#guard usuryLimitExempt ({ isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.other, createdAuthorizedRegulatedByThoseLaws := true } : Case) == false
#guard usuryLimitExempt ({ isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := false } : Case) == false
#guard usuryLimitExempt ({ isLoanOrForbearance := false, isPublicRetirementOrPensionSystem := true, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := true } : Case) == false
#guard usuryLimitExempt ({ isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := false, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := true } : Case) == false
#guard usuryLimitExempt ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other-state pension loan (P01 P02): system created, authorized and regulated by another state's laws
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := true} == true)

-- other-state local agency pension loan (P01 P02): laws of a local agency of another state
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.localAgencyOfOtherState, createdAuthorizedRegulatedByThoseLaws := true} == true)

-- California pension system (P01): only states other than California
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.california, createdAuthorizedRegulatedByThoseLaws := true} == false)

-- other source (P01): not another state or its local agency
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.other, createdAuthorizedRegulatedByThoseLaws := true} == false)

-- other state, not a public pension system (P01): lender must be a public retirement or pension system
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := false, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := true} == false)

-- local agency, not a public pension system (P01): lender must be a public retirement or pension system
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := false, governedBy := Source.localAgencyOfOtherState, createdAuthorizedRegulatedByThoseLaws := true} == false)

-- other state, not created/authorized/regulated by those laws (P01): all three required
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.otherState, createdAuthorizedRegulatedByThoseLaws := false} == false)

-- local agency, not created/authorized/regulated (P01): all three required
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.localAgencyOfOtherState, createdAuthorizedRegulatedByThoseLaws := false} == false)

-- California, not pension (P01): two failures
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := false, governedBy := Source.california, createdAuthorizedRegulatedByThoseLaws := true} == false)

-- defaults (P01): nothing met
#guard (usuryLimitExempt {} == false)

-- California loan, not created by those laws (P01): two failures
#guard (usuryLimitExempt {isLoanOrForbearance := true, isPublicRetirementOrPensionSystem := true, governedBy := Source.california, createdAuthorizedRegulatedByThoseLaws := false} == false)

-- other source, not pension, not created (P01): nothing about lender met
#guard (usuryLimitExempt {isLoanOrForbearance := true, governedBy := Source.other} == false)

end CaliforniaLaw.CIV.S1916_2

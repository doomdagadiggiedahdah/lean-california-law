/-!
# Commercial Code § 4203

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 20 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** Subject to Division 3 (commencing with Section 3101) concerning conversion of instruments (Section 3420) and restrictive indorsements (Section 3206), only a collecting bank’s transferor can give instructions that affect the bank or constitute notice to it, and a collecting bank is not liable to prior parties for any action taken pursuant to the instructions or in accordance with any agreement with its transferor.
-/

/-!
## Choices made where the text is open

- "Subject to Division 3 ... (Section 3420) ... (Section 3206)": I made the liability shield return false when either rule applies, but left instructionsAffectBank depending only on the giver being the transferor. Should the Division 3 rules also change the first result?
- Does the liability shield also need the instructions to come from the transferor (giverIsTransferor), or is the fact actionPursuantToTransferorInstructionOrAgreement enough? I used the latter alone.
- Whether either function should change when Section 3420 (conversion) or Section 3206 (restrictive indorsements) applies, since the section is "subject to" them.
- Whether instructionsAffectBank should be false when the bank is not a collecting bank.
-/

/-!
## Points a checker marked as unclear or missing

- instructionsAffectBank returns false for a non-transferor even when restrictiveIndorsementRuleApplies is true. P01 makes the 'only the transferor' rule subject to 3206, but this section does not say what 3206 requires. The docstring says the function does not decide the Division 3 rules, so this is a scope choice, not a contradiction.
- bankNotLiableToPriorParties turns the shield off whenever 3420 or 3206 merely 'applies to the situation'. That is a fair reading of 'subject to'.
-/

namespace CaliforniaLaw.COM.S4203

/-- Facts about instructions given to a collecting bank. -/
structure Case where
  /-- The bank is a collecting bank (P01). -/
  isCollectingBank : Bool := true
  /-- The person giving the instructions is the bank's transferor (P01). -/
  giverIsTransferor : Bool := false
  /-- The bank's action was taken pursuant to the instructions of, or in accordance with an agreement with, its transferor (P01). -/
  actionPursuantToTransferorInstructionOrAgreement : Bool := false
  /-- Section 3420 (conversion of instruments) of Division 3 applies to the situation (P01). -/
  conversionRuleApplies : Bool := false
  /-- Section 3206 (restrictive indorsements) of Division 3 applies to the situation (P01). -/
  restrictiveIndorsementRuleApplies : Bool := false
  deriving DecidableEq, Repr

/-- True if the instructions can affect the bank or constitute notice to it under this section, i.e. the giver is the transferor. Does NOT decide the Division 3 rules on conversion or restrictive indorsements, which this section is subject to. -/
-- "only a collecting bank's transferor can give instructions that affect the bank or
-- constitute notice to it"
-- The Division 3 flags are not consulted: they do not change who the transferor is.
def instructionsAffectBank (c : Case) : Bool :=
  c.isCollectingBank && c.giverIsTransferor

/-- True if this section shields the collecting bank from liability to prior parties for the action taken. Does NOT cover liability under Sections 3420 or 3206. -/
-- "Subject to Division 3 ... concerning conversion of instruments (Section 3420) and
-- restrictive indorsements (Section 3206) ... a collecting bank is not liable to prior
-- parties for any action taken pursuant to the instructions or in accordance with any
-- agreement with its transferor."
-- Plainest reading: where 3420 or 3206 applies, this shield yields (returns false).
def bankNotLiableToPriorParties (c : Case) : Bool :=
  c.isCollectingBank && c.actionPursuantToTransferorInstructionOrAgreement &&
  !c.conversionRuleApplies && !c.restrictiveIndorsementRuleApplies

#guard instructionsAffectBank { giverIsTransferor := true }
#guard !(instructionsAffectBank { giverIsTransferor := false })
#guard !(instructionsAffectBank { giverIsTransferor := true, isCollectingBank := false })
#guard instructionsAffectBank { giverIsTransferor := true, conversionRuleApplies := true }
#guard bankNotLiableToPriorParties { actionPursuantToTransferorInstructionOrAgreement := true }
#guard !(bankNotLiableToPriorParties {})
#guard !(bankNotLiableToPriorParties { actionPursuantToTransferorInstructionOrAgreement := true, conversionRuleApplies := true })
#guard !(bankNotLiableToPriorParties { actionPursuantToTransferorInstructionOrAgreement := true, restrictiveIndorsementRuleApplies := true })
#guard !(bankNotLiableToPriorParties { actionPursuantToTransferorInstructionOrAgreement := true, isCollectingBank := false })
#guard bankNotLiableToPriorParties { actionPursuantToTransferorInstructionOrAgreement := true, giverIsTransferor := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- transferor gives instructions (P01): only the transferor can give instructions that affect the bank
#guard (instructionsAffectBank {giverIsTransferor := true} == true)

-- non-transferor gives instructions (P01): only a transferor can
#guard (instructionsAffectBank {giverIsTransferor := false} == false)

-- non-transferor, collecting bank explicit (P01): giver not the transferor
#guard (instructionsAffectBank {isCollectingBank := true, giverIsTransferor := false, actionPursuantToTransferorInstructionOrAgreement := true} == false)

-- transferor and action pursuant (P01): transferor's instructions affect the bank
#guard (instructionsAffectBank {giverIsTransferor := true, actionPursuantToTransferorInstructionOrAgreement := true} == true)

-- action pursuant to transferor instructions (P01): collecting bank not liable to prior parties for action pursuant to instructions
#guard (bankNotLiableToPriorParties {giverIsTransferor := true, actionPursuantToTransferorInstructionOrAgreement := true} == true)

-- action under agreement with transferor (P01): action in accordance with any agreement with its transferor is shielded
#guard (bankNotLiableToPriorParties {giverIsTransferor := false, actionPursuantToTransferorInstructionOrAgreement := true} == true)

-- action not pursuant (P01): shield covers only action pursuant to instructions or agreement
#guard (bankNotLiableToPriorParties {actionPursuantToTransferorInstructionOrAgreement := false} == false)

-- transferor but action not pursuant (P01): action was not taken pursuant to the instructions or agreement
#guard (bankNotLiableToPriorParties {giverIsTransferor := true, actionPursuantToTransferorInstructionOrAgreement := false} == false)

-- not a collecting bank (P01): shield applies to a collecting bank
#guard (bankNotLiableToPriorParties {isCollectingBank := false, actionPursuantToTransferorInstructionOrAgreement := true} == false)

-- not collecting bank, not pursuant (P01): neither condition
#guard (bankNotLiableToPriorParties {isCollectingBank := false, actionPursuantToTransferorInstructionOrAgreement := false} == false)

-- collecting bank explicit, pursuant (P01): shielded
#guard (bankNotLiableToPriorParties {isCollectingBank := true, giverIsTransferor := true, actionPursuantToTransferorInstructionOrAgreement := true} == true)

-- default facts: no transferor instructions (P01): default giver is not the transferor
#guard (instructionsAffectBank {} == false)

end CaliforniaLaw.COM.S4203

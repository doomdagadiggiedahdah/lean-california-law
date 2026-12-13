/-!
# Labor Code § 1176.1

Status: **passed**

## The law

Stats. 1987, Ch. 863, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Any interested party may petition the commission requesting the adoption, amendment, or repeal of a regulation.

**P02** The petition shall state clearly and concisely all of the following:

**P03** (a) The substance or nature of the regulation, amendment, or repeal that is requested.

**P04** (b) The reason for the request.

**P05** (c) Reference to the commission’s authority to take the action that is requested.
-/

/-!
## Choices made where the text is open

- Whether a statement is "clear and concise" is a judgment; it is taken as the yes/no header fields.
- The file gives no effective day for this section (only a range 1987-01-01 to 1989-01-01); no date logic is modelled.
- "The commission" is not defined in this section; a person should say which commission is meant.
-/

/-!
## Points a checker marked as unclear or missing

- 'clearly and concisely' is folded into each statesX Bool.
-/

namespace CaliforniaLaw.LAB.S1176_1

/-- Facts about a petition to the commission (P01-P05). -/
structure Case where
  /-- Petitioner is an interested party (P01). -/
  petitionerIsInterestedParty : Bool := false
  /-- The petition is addressed to the commission (P01). -/
  petitionToCommission : Bool := false
  /-- The petition requests adoption, amendment, or repeal of a regulation (P01). -/
  requestsRegulationAction : Bool := false
  /-- The petition states clearly and concisely the substance or nature of the requested regulation, amendment, or repeal (P03). -/
  statesSubstance : Bool := false
  /-- The petition states clearly and concisely the reason for the request (P04). -/
  statesReason : Bool := false
  /-- The petition states clearly and concisely a reference to the commission's authority to take the requested action (P05). -/
  statesAuthority : Bool := false
  deriving DecidableEq, Repr

/-- True if the petition is one the person may bring and contains all required statements (P01-P05). Does not say whether the commission must grant it. -/
/- P01: "Any interested party may petition the commission requesting the adoption, amendment, or
   repeal of a regulation."
   P02: "The petition shall state clearly and concisely all of the following:" (a) the substance or
   nature of the regulation, amendment, or repeal requested; (b) the reason for the request;
   (c) reference to the commission's authority to take the action requested.
   "All of the following" means all three statements are needed. -/
def petitionValid (c : Case) : Bool :=
  c.petitionerIsInterestedParty && c.petitionToCommission && c.requestsRegulationAction
    && c.statesSubstance && c.statesReason && c.statesAuthority

#guard petitionValid { petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := true } == true
#guard petitionValid { petitionerIsInterestedParty := false, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := true } == false
#guard petitionValid { petitionerIsInterestedParty := true, petitionToCommission := false, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := true } == false
#guard petitionValid { petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := false, statesSubstance := true, statesReason := true, statesAuthority := true } == false
#guard petitionValid { petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := false, statesReason := true, statesAuthority := true } == false
#guard petitionValid { petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := false, statesAuthority := true } == false
#guard petitionValid { petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := false } == false
#guard petitionValid {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete petition (P01 P02 P03 P04 P05): interested party, to commission, all three statements
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := true} == true)

-- not an interested party (P01): only an interested party may petition
#guard (petitionValid {petitionerIsInterestedParty := false, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := true} == false)

-- not to the commission (P01): petition is to the commission
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := false, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := true} == false)

-- no regulation action requested (P01): must request adoption, amendment or repeal
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := false, statesSubstance := true, statesReason := true, statesAuthority := true} == false)

-- missing substance (P02 P03): all of the following required
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := false, statesReason := true, statesAuthority := true} == false)

-- missing reason (P02 P04): all of the following required
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := false, statesAuthority := true} == false)

-- missing authority reference (P02 P05): all of the following required
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := true, statesAuthority := false} == false)

-- only substance stated (P02): two statements missing
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true} == false)

-- no statements at all (P02): none of the required statements
#guard (petitionValid {petitionerIsInterestedParty := true, petitionToCommission := true, requestsRegulationAction := true} == false)

-- all statements but nothing else (P01): P01 conditions not met
#guard (petitionValid {statesSubstance := true, statesReason := true, statesAuthority := true} == false)

-- defaults (P01): nothing met
#guard (petitionValid {} == false)

-- non-party with missing reason (P01 P04): two failures
#guard (petitionValid {petitionerIsInterestedParty := false, petitionToCommission := true, requestsRegulationAction := true, statesSubstance := true, statesReason := false, statesAuthority := true} == false)

end CaliforniaLaw.LAB.S1176_1

/-!
# Civil Code § 1714.6

Status: **passed**

## The law

Stats. 1971, Ch. 438. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** The violation of any statute or ordinance shall not establish negligence as a matter of law where the act or omission involved was required in order to comply with an order or proclamation of any military commander who is authorized to issue such orders or proclamations; nor when the act or omission involved is required in order to comply with any regulation, directive, or order of the Governor promulgated under the California Emergency Services Act.

**P02** No person shall be prosecuted for a violation of any statute or ordinance when violation of such statute or ordinance is required in order to comply with an order or proclamation of any military commander who is authorized to
issue such orders or proclamations; nor shall any person be prosecuted for a violation of any statute or ordinance when violation of such statute or ordinance is required in order to comply with any regulation, directive, or order of the Governor promulgated under the California Emergency Services Act.

**P03** The provisions of this section shall apply to such acts or omissions whether occurring prior to or after the effective date of this section.
-/

/-!
## Choices made where the text is open

- "Required in order to comply" is read as a plain fact (requiredByMilitaryOrder / requiredByGovernorOrder); whether something was truly "required" is for a court.
- "Authorized" is read as attaching only to the military commander, not to the Governor's orders.
- P03 (applies to acts before or after the effective date) is not modelled: Case has no date field and the effective day is not in the files. The rules are applied without date limits.
- Cases where `violatedStatuteOrOrdinance` is false: the section speaks only of violations; whether the functions should return true or false when there is no violation is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- both functions also require violatedStatuteOrOrdinance. Without a violation the section has nothing to excuse, so false ('no protection from this section') is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1714_6

/-- Facts about one violation of a statute or ordinance (CIV 1714.6). -/
structure Case where
  /-- The act or omission violated a statute or ordinance (P01, P02). -/
  violatedStatuteOrOrdinance : Bool := false
  /-- The act or omission was required to comply with an order or proclamation of a military commander (P01, P02). -/
  requiredByMilitaryOrder : Bool := false
  /-- That military commander was authorized to issue such orders or proclamations (P01, P02). -/
  commanderAuthorized : Bool := false
  /-- The act or omission was required to comply with a regulation, directive or order of the Governor promulgated under the California Emergency Services Act (P01, P02). -/
  requiredByGovernorOrder : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the violation was required by an authorized military commander's order, or by a Governor's order under the Emergency Services Act. "Authorized" attaches only to the commander. -/
def requiredByOrder (c : Case) : Bool :=
  (c.requiredByMilitaryOrder && c.commanderAuthorized) || c.requiredByGovernorOrder

/-- True if the violation does not establish negligence as a matter of law (P01, P03). False means only that this section gives no protection; it does not say negligence is established. -/
-- "The violation of any statute or ordinance shall not establish negligence as a matter of law
-- where the act or omission involved was required in order to comply with an order or proclamation
-- of any military commander who is authorized to issue such orders or proclamations; nor when the
-- act or omission involved is required in order to comply with any regulation, directive, or order
-- of the Governor promulgated under the California Emergency Services Act."
def noNegligencePerSe (c : Case) : Bool :=
  c.violatedStatuteOrOrdinance && requiredByOrder c

/-- True if no person may be prosecuted for the violation (P02, P03). False means only that this section gives no protection. -/
-- "No person shall be prosecuted for a violation of any statute or ordinance when violation of
-- such statute or ordinance is required in order to comply with an order or proclamation of any
-- military commander who is authorized ...; nor shall any person be prosecuted ... to comply with
-- any regulation, directive, or order of the Governor promulgated under the California Emergency Services Act."
def noProsecution (c : Case) : Bool :=
  c.violatedStatuteOrOrdinance && requiredByOrder c

#guard noNegligencePerSe { violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := true } = true
#guard noNegligencePerSe { violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := false } = false
#guard noNegligencePerSe { violatedStatuteOrOrdinance := true, requiredByGovernorOrder := true } = true
#guard noNegligencePerSe { violatedStatuteOrOrdinance := false, requiredByGovernorOrder := true } = false
#guard noNegligencePerSe {} = false
#guard noProsecution { violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := true } = true
#guard noProsecution { violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true } = false
#guard noProsecution { violatedStatuteOrOrdinance := true, requiredByGovernorOrder := true } = true
#guard noProsecution { violatedStatuteOrOrdinance := true, commanderAuthorized := true } = false
#guard noProsecution {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- authorized military order requires violation (P01): required to comply with order of authorized military commander
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := true} == true)

-- military order but commander not authorized - negligence (P01): commander must be authorized to issue such orders
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := false} == false)

-- governor order requires violation (P01): required to comply with Governor order under Emergency Services Act
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true, requiredByGovernorOrder := true} == true)

-- no order at all - negligence (P01): no qualifying order; section gives no protection
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true} == false)

-- authorized commander but act not required by order - negligence (P01): act must be required to comply with the order
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true, commanderAuthorized := true} == false)

-- unauthorized commander plus governor order - negligence (P01): governor branch alone suffices
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := false, requiredByGovernorOrder := true} == true)

-- both orders - negligence (P01): either branch suffices
#guard (noNegligencePerSe {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := true, requiredByGovernorOrder := true} == true)

-- authorized military order - prosecution (P02): no person prosecuted when violation required by authorized commander's order
#guard (noProsecution {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := true} == true)

-- unauthorized commander - prosecution (P02): commander must be authorized
#guard (noProsecution {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, commanderAuthorized := false} == false)

-- governor order - prosecution (P02): Governor order under Emergency Services Act
#guard (noProsecution {violatedStatuteOrOrdinance := true, requiredByGovernorOrder := true} == true)

-- no order - prosecution (P02): no qualifying order
#guard (noProsecution {violatedStatuteOrOrdinance := true} == false)

-- unauthorized commander plus governor - prosecution (P02): governor branch suffices
#guard (noProsecution {violatedStatuteOrOrdinance := true, requiredByMilitaryOrder := true, requiredByGovernorOrder := true} == true)

-- authorized commander, not required - prosecution (P02): violation must be required by the order
#guard (noProsecution {violatedStatuteOrOrdinance := true, commanderAuthorized := true} == false)

end CaliforniaLaw.CIV.S1714_6

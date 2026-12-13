/-!
# Commercial Code § 1204

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 2 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** Except as otherwise provided in Divisions 3, 4, 5, 6, and 12, a person gives value for rights if the person acquires them:

**P02** (1) in return for a binding commitment to extend credit or for the extension of immediately available credit, whether or not drawn upon and whether or not a chargeback is provided for in the event of difficulties in collection;

**P03** (2) as security for, or in total or partial satisfaction of, a preexisting claim;

**P04** (3) by accepting delivery under a preexisting contract for purchase; or

**P05** (4) in return for any consideration sufficient to support a simple contract.
-/

/-!
## Points a checker marked as unclear or missing

- when another Division otherwise provides, the code returns false. Strictly, this section then gives no answer either way; the documentation states this choice.
-/

namespace CaliforniaLaw.COM.S1204

/-- Facts about how a person acquired rights (Commercial Code 1204). -/
structure Case where
  /-- Another provision in Divisions 3, 4, 5, 6, or 12 otherwise provides on whether value is given (P01). -/
  otherwiseProvidedInOtherDivisions : Bool := false
  /-- Rights acquired in return for a binding commitment to extend credit (P02). -/
  bindingCommitmentToExtendCredit : Bool := false
  /-- Rights acquired in return for the extension of immediately available credit, whether or not drawn upon or chargeback provided (P02). -/
  extensionOfImmediatelyAvailableCredit : Bool := false
  /-- Rights acquired as security for a preexisting claim (P03). -/
  securityForPreexistingClaim : Bool := false
  /-- Rights acquired in total or partial satisfaction of a preexisting claim (P03). -/
  satisfactionOfPreexistingClaim : Bool := false
  /-- Rights acquired by accepting delivery under a preexisting contract for purchase (P04). -/
  acceptingDeliveryUnderPreexistingPurchaseContract : Bool := false
  /-- Rights acquired in return for any consideration sufficient to support a simple contract (P05). -/
  considerationSufficientForSimpleContract : Bool := false
  deriving DecidableEq, Repr

/-- True if the person gives value for the rights under this section (any of the four listed ways applies and no other Division provides otherwise). If another Division otherwise provides, this answers false; it does NOT say what that Division provides. -/
/- "Except as otherwise provided in Divisions 3, 4, 5, 6, and 12, a person gives value for rights if the
   person acquires them: (1) in return for a binding commitment to extend credit or for the extension of
   immediately available credit, whether or not drawn upon and whether or not a chargeback is provided for
   in the event of difficulties in collection; (2) as security for, or in total or partial satisfaction
   of, a preexisting claim; (3) by accepting delivery under a preexisting contract for purchase; or
   (4) in return for any consideration sufficient to support a simple contract."
   The four items are alternatives; within (1) and (2) the "or" is also alternative. -/
def givesValue (c : Case) : Bool :=
  !c.otherwiseProvidedInOtherDivisions &&
  (c.bindingCommitmentToExtendCredit || c.extensionOfImmediatelyAvailableCredit ||
   c.securityForPreexistingClaim || c.satisfactionOfPreexistingClaim ||
   c.acceptingDeliveryUnderPreexistingPurchaseContract ||
   c.considerationSufficientForSimpleContract)

#guard givesValue {} == false
#guard givesValue { bindingCommitmentToExtendCredit := true } == true
#guard givesValue { extensionOfImmediatelyAvailableCredit := true } == true
#guard givesValue { securityForPreexistingClaim := true } == true
#guard givesValue { satisfactionOfPreexistingClaim := true } == true
#guard givesValue { acceptingDeliveryUnderPreexistingPurchaseContract := true } == true
#guard givesValue { considerationSufficientForSimpleContract := true } == true
#guard givesValue { considerationSufficientForSimpleContract := true, otherwiseProvidedInOtherDivisions := true } == false
#guard givesValue { otherwiseProvidedInOtherDivisions := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no listed way
#guard (givesValue {} == false)

-- binding commitment (P02): (1)
#guard (givesValue {bindingCommitmentToExtendCredit := true} == true)

-- immediately available credit (P02): (1)
#guard (givesValue {extensionOfImmediatelyAvailableCredit := true} == true)

-- security for preexisting claim (P03): (2)
#guard (givesValue {securityForPreexistingClaim := true} == true)

-- satisfaction of preexisting claim (P03): (2)
#guard (givesValue {satisfactionOfPreexistingClaim := true} == true)

-- accepting delivery (P04): (3)
#guard (givesValue {acceptingDeliveryUnderPreexistingPurchaseContract := true} == true)

-- consideration (P05): (4)
#guard (givesValue {considerationSufficientForSimpleContract := true} == true)

-- otherwise provided, consideration (P01 P05): other Division governs; header says false
#guard (givesValue {otherwiseProvidedInOtherDivisions := true, considerationSufficientForSimpleContract := true} == false)

-- otherwise provided, credit (P01 P02): exception
#guard (givesValue {otherwiseProvidedInOtherDivisions := true, bindingCommitmentToExtendCredit := true} == false)

-- otherwise provided, nothing (P01): nothing
#guard (givesValue {otherwiseProvidedInOtherDivisions := true} == false)

-- two ways (P03 P04): any way suffices
#guard (givesValue {securityForPreexistingClaim := true, acceptingDeliveryUnderPreexistingPurchaseContract := true} == true)

-- all ways (P02 P03 P04 P05): all
#guard (givesValue {bindingCommitmentToExtendCredit := true, extensionOfImmediatelyAvailableCredit := true, securityForPreexistingClaim := true, satisfactionOfPreexistingClaim := true, acceptingDeliveryUnderPreexistingPurchaseContract := true, considerationSufficientForSimpleContract := true} == true)

end CaliforniaLaw.COM.S1204

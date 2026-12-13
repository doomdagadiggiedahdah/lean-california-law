/-!
# Labor Code § 405

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any property put up by any employee or applicant as a bond shall not be used for any purpose other than liquidating accounts between the employer and employee or for return to the employee or applicant and shall be held in trust for this purpose and not mingled with the property of the employer.

**P02** No contract between the employer and employee or applicant shall abrogate the provisions of this section.

**P03** Any employer or prospective employer, or agent or officer thereof, who misappropriates any such property, mingles it with his own, or uses it for any other purpose than that herein set forth is guilty of theft and shall be punished in accordance with the provisions of the Penal Code relating to theft.
-/

/-!
## Choices made where the text is open

- "Misappropriates" in P03 is read as the same as using the property for another purpose. Confirm it adds nothing else.
- Header gap: no field says whether the property was held in trust. Theft here depends only on misuse or mingling, so none is needed unless a person says otherwise.
-/

/-!
## Points a checker marked as unclear or missing

- P03 lists 'misappropriates' as its own ground for theft. The code folds it into use = otherPurpose. Misappropriation that is not a 'use', such as keeping the property and refusing to return it, can only be expressed by setting otherPurpose. There is no separate field for it.
- P03 makes it theft for the handler to mingle the property 'with his own'. The field says 'mingled with the employer's property'. If an agent or officer mingles it with their own personal property, that only fits if the field is read broadly.
- P01's duty to hold the property in trust is not modelled except through the mingling and use fields. The output only decides theft under P03.
-/

namespace CaliforniaLaw.LAB.S405

/-- What the bond property was used for. -/
inductive BondUse where
  /-- Liquidating accounts between employer and employee (P01). -/
  | liquidatingAccounts
  /-- Returned to the employee or applicant (P01). -/
  | returnedToEmployee
  /-- Any other purpose (P01, P03). -/
  | otherPurpose
  deriving DecidableEq, Repr

/-- Facts about property put up as a bond and what was done with it (Labor Code 405). -/
structure Case where
  /-- The property was put up by an employee or applicant as a bond (P01). -/
  putUpAsBond : Bool := false
  /-- The person who handled the property is an employer, prospective employer, or an agent or officer of one (P03). -/
  handlerIsEmployerSide : Bool := false
  /-- What the property was used for (P01, P03). -/
  use : BondUse := BondUse.liquidatingAccounts
  /-- The property was mingled with the employer's own property (P01, P03). -/
  mingledWithEmployerProperty : Bool := false
  /-- A contract between employer and employee or applicant purports to allow the use or mingling. It has no effect (P02). -/
  contractPurportsToAllow : Bool := false
  deriving DecidableEq, Repr

/-- Whether the handler is guilty of theft under this section (P03). Does NOT cover the Penal Code punishment. -/
/- P01: "Any property put up by any employee or applicant as a bond shall not be used for any purpose other than
   liquidating accounts between the employer and employee or for return to the employee or applicant and shall be held
   in trust for this purpose and not mingled with the property of the employer."
   P02: "No contract between the employer and employee or applicant shall abrogate the provisions of this section."
   (so contractPurportsToAllow is deliberately ignored)
   P03: "Any employer or prospective employer, or agent or officer thereof, who misappropriates any such property,
   mingles it with his own, or uses it for any other purpose than that herein set forth is guilty of theft..."
   Reading: "misappropriates" is taken to be covered by use for another purpose. -/
def guiltyOfTheft (c : Case) : Bool :=
  let otherUse :=
    match c.use with
    | BondUse.otherPurpose => true
    | _ => false
  c.putUpAsBond && c.handlerIsEmployerSide && (otherUse || c.mingledWithEmployerProperty)

#guard guiltyOfTheft {} == false
#guard guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.otherPurpose } == true
#guard guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, mingledWithEmployerProperty := true } == true
#guard guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.returnedToEmployee } == false
#guard guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.liquidatingAccounts } == false
#guard guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.otherPurpose, contractPurportsToAllow := true } == true
#guard guiltyOfTheft { putUpAsBond := true, use := BondUse.otherPurpose } == false
#guard guiltyOfTheft { handlerIsEmployerSide := true, use := BondUse.otherPurpose } == false
#guard guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, mingledWithEmployerProperty := true, contractPurportsToAllow := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer uses bond for other purpose (P01 P03): uses it for other purpose
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.otherPurpose } == true)

-- employer mingles bond (P01 P03): mingles it with his own
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.liquidatingAccounts, mingledWithEmployerProperty := true } == true)

-- liquidating accounts, not mingled (P01 P03): permitted use
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.liquidatingAccounts } == false)

-- returned to employee, not mingled (P01 P03): permitted use
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.returnedToEmployee } == false)

-- returned but mingled (P01 P03): mingling is theft
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.returnedToEmployee, mingledWithEmployerProperty := true } == true)

-- other purpose with contract allowing (P02 P03): contract cannot abrogate
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.otherPurpose, contractPurportsToAllow := true } == true)

-- mingling with contract allowing (P02 P03): contract cannot abrogate
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, mingledWithEmployerProperty := true, contractPurportsToAllow := true } == true)

-- proper use with contract (P02 P03): no misuse
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.liquidatingAccounts, contractPurportsToAllow := true } == false)

-- not employer side (P03): P03 covers employer, prospective employer, agent or officer
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := false, use := BondUse.otherPurpose, mingledWithEmployerProperty := true } == false)

-- not a bond (P01 P03): only such property
#guard (guiltyOfTheft { putUpAsBond := false, handlerIsEmployerSide := true, use := BondUse.otherPurpose, mingledWithEmployerProperty := true } == false)

-- defaults (P03): nothing
#guard (guiltyOfTheft {} == false)

-- other purpose and mingled (P03): both misuses
#guard (guiltyOfTheft { putUpAsBond := true, handlerIsEmployerSide := true, use := BondUse.otherPurpose, mingledWithEmployerProperty := true } == true)

end CaliforniaLaw.LAB.S405

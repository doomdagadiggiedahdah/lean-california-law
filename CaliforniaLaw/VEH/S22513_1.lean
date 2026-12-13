/-!
# Vehicle Code § 22513.1

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 254 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) (1) A business taking possession of a vehicle from a tow truck during hours the business is open to the public shall document all of the following:

**P02** (A) The name, address, and telephone number of the towing company.

**P03** (B) The name and driver’s license number, driver’s identification number issued by a motor club, as defined in Section 12142 of the Insurance Code, or other government authorized unique identifier of the tow truck operator.

**P04** (C) The make, model, and license plate or vehicle identification number.

**P05** (D) The date and time that possession was
taken of the vehicle.

**P06** (2) For purposes of subparagraph (B) of paragraph (1), if a tow truck operator refuses to provide information described in subparagraph (B) of paragraph (1) to a new motor vehicle dealer, as defined in Section 426, a new motor vehicle dealer is in compliance with this section if the new motor vehicle dealer documents the reasonable efforts made to obtain this information from the tow truck operator.

**P07** (b) A business taking possession of a vehicle from a tow truck when the business is closed to the public shall document all of the following:

**P08** (1) The make, model, and license plate or vehicle identification number.

**P09** (2) The date and time that the business first observed the vehicle on its property.

**P10** (3) The reasonable effort made by the business to contact the towing company, if identifying information was left with the vehicle, and the vehicle’s owner or operator to obtain and document both of the following:

**P11** (A) The name, address, and telephone number of the towing company.

**P12** (B) The name and driver’s license number, driver’s identification number issued by a motor club, as defined in Section 12142 of the Insurance Code, or other government authorized unique identifier of the tow truck operator.

**P13** (c) The information required in this section shall be maintained for three years and shall be available for inspection and copying within 48 hours of a written request by any officer or agent of a police department, a sheriff’s department, the Department of the
California Highway Patrol, the Attorney General’s office, the Bureau of Automotive Repair, a district attorney’s office, or a city attorney’s office.

**P14** (d) For purposes of this section, a new motor vehicle dealer, as defined in Section 426, is not open to the public during hours its repair shop is closed to the public.

**P15** (e) A person who willfully violates this section is guilty of a misdemeanor, and that violation is punishable by a fine of not more than two thousand five hundred dollars ($2,500), or by imprisonment in a county jail for not more than three months, or by both that fine and imprisonment.
-/

/-!
## Choices made where the text is open

- P06: the dealer excuse is read as replacing only the operator-identification item (B); the towing company, vehicle and time items are still required. Also, it applies only if the dealer is a new motor vehicle dealer and the operator refused.
- P10: the closed-hours duty to document contact efforts applies "if identifying information was left with the vehicle". The header has one yes/no field for the effort, so I require it always. Should a business that had no tow company information left with the vehicle be excused from the towing-company part?
- P14: a dealer whose repair shop is closed is treated as closed even if the dealership as a whole was open. A dealer whose repair shop was open while the business was not open is still closed (businessOpen is false).
- P15: the section does not say whether each failure to document is a separate violation, or what "willfully" requires; I take the header's single yes/no field.
- P03: "other government authorized unique identifier" is accepted as satisfying the operator ID item.
- A non-dealer with `dealerRepairShopClosed` set to true (the field is meant only for dealers).
- Closed business when no identifying information about the towing company was left: whether a contact effort with only the owner/operator is still required.
-/

/-!
## Points a checker marked as unclear or missing

- in the closed case, documentedContactEffort is one flag covering effort to contact the tow company (only if identifying information was left) and the owner/operator. This is fair if set accordingly.
- maxFineCents uses a willfulViolation flag independent of isCompliant. The caller must keep the two consistent.
- the 3-year retention and the 48-hour production to listed agencies (P13) are not modeled, and neither is the jail term (P15).
-/

namespace CaliforniaLaw.VEH.S22513_1

/-- A business that took possession of a vehicle from a tow truck, and what it documented (P01-P15). -/
structure Case where
  /-- The business is a new motor vehicle dealer (Veh. Code 426) (P06, P14). -/
  isNewVehicleDealer : Bool := false
  /-- The business was open to the public when possession was taken, before applying the dealer rule (P01, P07). -/
  businessOpen : Bool := false
  /-- For a dealer: its repair shop was closed to the public at that time; the dealer then counts as not open (P14). -/
  dealerRepairShopClosed : Bool := false
  /-- Documented the towing company's name, address, telephone number (P02). -/
  documentedTowCompany : Bool := false
  /-- Documented the operator's name and driver's license, motor-club ID, or other government unique identifier (P03). -/
  documentedOperatorId : Bool := false
  /-- The tow operator refused to give the operator identification (P06). -/
  operatorRefusedId : Bool := false
  /-- The dealer documented reasonable efforts to obtain it (P06). -/
  documentedReasonableEfforts : Bool := false
  /-- Documented make, model, and license plate or VIN (P04, P08). -/
  documentedVehicle : Bool := false
  /-- Documented date and time possession was taken (P05). -/
  documentedPossessionTime : Bool := false
  /-- Documented date and time the business first saw the vehicle on its property (closed case) (P09). -/
  documentedFirstObserved : Bool := false
  /-- Documented the reasonable effort to contact the towing company (if identifying information was left) and the owner/operator to get the company and operator information (closed case) (P10-P12). -/
  documentedContactEffort : Bool := false
  /-- The business willfully violated this section (P15). -/
  willfulViolation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the business counts as open to the public when possession was taken (P01, P07, P14). -/
-- "a new motor vehicle dealer ... is not open to the public during hours its repair shop is closed
-- to the public."
def effectivelyOpen (c : Case) : Bool :=
  c.businessOpen && !(c.isNewVehicleDealer && c.dealerRepairShopClosed)

/-- Whether the business has documented everything this section requires for its situation (open or closed; dealer exception) (P01-P12, P14). Does not cover the 3-year retention or the 48-hour production. -/
-- (a) "A business taking possession of a vehicle from a tow truck during hours the business is open
-- to the public shall document all of the following: (A) The name, address, and telephone number of
-- the towing company. (B) The name and driver's license number ... of the tow truck operator. (C) The
-- make, model, and license plate or vehicle identification number. (D) The date and time that
-- possession was taken of the vehicle."
-- (a)(2) "if a tow truck operator refuses to provide information described in subparagraph (B) ...
-- to a new motor vehicle dealer ... a new motor vehicle dealer is in compliance with this section if
-- the new motor vehicle dealer documents the reasonable efforts made to obtain this information"
-- Reading: the dealer excuse replaces only item (B); the other items are still needed.
-- (b) "A business taking possession of a vehicle from a tow truck when the business is closed to the
-- public shall document all of the following: (1) The make, model, and license plate or vehicle
-- identification number. (2) The date and time that the business first observed the vehicle on its
-- property. (3) The reasonable effort made by the business to contact the towing company, if
-- identifying information was left with the vehicle, and the vehicle's owner or operator ..."
def isCompliant (c : Case) : Bool :=
  if effectivelyOpen c then
    c.documentedTowCompany
      && (c.documentedOperatorId
          || (c.isNewVehicleDealer && c.operatorRefusedId && c.documentedReasonableEfforts))
      && c.documentedVehicle && c.documentedPossessionTime
  else
    c.documentedVehicle && c.documentedFirstObserved && c.documentedContactEffort

/-- Maximum fine in cents for a willful violation: 250000, or 0 if no willful violation (P15). Does not cover jail. -/
-- "A person who willfully violates this section is guilty of a misdemeanor, and that violation is
-- punishable by a fine of not more than two thousand five hundred dollars ($2,500)"
def maxFineCents (c : Case) : Nat :=
  if c.willfulViolation then 250000 else 0

def openAll : Case :=
  { businessOpen := true, documentedTowCompany := true, documentedOperatorId := true,
    documentedVehicle := true, documentedPossessionTime := true }

#guard isCompliant openAll
#guard !(isCompliant { openAll with documentedTowCompany := false })
#guard !(isCompliant { openAll with documentedOperatorId := false })
#guard !(isCompliant { openAll with documentedVehicle := false })
#guard !(isCompliant { openAll with documentedPossessionTime := false })
#guard isCompliant { openAll with documentedOperatorId := false, isNewVehicleDealer := true, operatorRefusedId := true, documentedReasonableEfforts := true }
#guard !(isCompliant { openAll with documentedOperatorId := false, isNewVehicleDealer := true, operatorRefusedId := true })
#guard !(isCompliant { openAll with documentedOperatorId := false, operatorRefusedId := true, documentedReasonableEfforts := true })
#guard !(isCompliant { openAll with documentedOperatorId := false, isNewVehicleDealer := true, documentedReasonableEfforts := true })
#guard !(isCompliant { documentedVehicle := true, documentedFirstObserved := true })
#guard isCompliant { documentedVehicle := true, documentedFirstObserved := true, documentedContactEffort := true }
#guard !(isCompliant { documentedFirstObserved := true, documentedContactEffort := true })
#guard !(isCompliant { documentedVehicle := true, documentedContactEffort := true })
#guard isCompliant { openAll with isNewVehicleDealer := true, dealerRepairShopClosed := true, documentedTowCompany := false, documentedOperatorId := false, documentedPossessionTime := false, documentedFirstObserved := true, documentedContactEffort := true }
#guard isCompliant { openAll with dealerRepairShopClosed := true }
#guard maxFineCents {} == 0
#guard maxFineCents { willfulViolation := true } == 250000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- open, everything documented (P01 P02 P03 P04 P05): all four items of (a)(1)
#guard (isCompliant {businessOpen := true, documentedTowCompany := true, documentedOperatorId := true, documentedVehicle := true, documentedPossessionTime := true} == true)

-- open, missing possession time (P01 P05): (D) missing
#guard (isCompliant {businessOpen := true, documentedTowCompany := true, documentedOperatorId := true, documentedVehicle := true} == false)

-- open, missing tow company (P01 P02): (A) missing
#guard (isCompliant {businessOpen := true, documentedOperatorId := true, documentedVehicle := true, documentedPossessionTime := true} == false)

-- open, missing vehicle (P01 P04): (C) missing
#guard (isCompliant {businessOpen := true, documentedTowCompany := true, documentedOperatorId := true, documentedPossessionTime := true} == false)

-- open non-dealer, operator refused, efforts documented (P01 P03 P06): the reasonable-efforts substitute is only for new motor vehicle dealers
#guard (isCompliant {businessOpen := true, operatorRefusedId := true, documentedReasonableEfforts := true, documentedTowCompany := true, documentedVehicle := true, documentedPossessionTime := true} == false)

-- open dealer, operator refused, efforts documented (P06): dealer documenting reasonable efforts complies for (B)
#guard (isCompliant {isNewVehicleDealer := true, businessOpen := true, operatorRefusedId := true, documentedReasonableEfforts := true, documentedTowCompany := true, documentedVehicle := true, documentedPossessionTime := true} == true)

-- open dealer, operator refused, no efforts documented (P06): neither operator ID nor efforts documented
#guard (isCompliant {isNewVehicleDealer := true, businessOpen := true, operatorRefusedId := true, documentedTowCompany := true, documentedVehicle := true, documentedPossessionTime := true} == false)

-- open dealer, operator did not refuse, only efforts documented (P03 P06): substitute only applies when operator refuses
#guard (isCompliant {isNewVehicleDealer := true, businessOpen := true, documentedReasonableEfforts := true, documentedTowCompany := true, documentedVehicle := true, documentedPossessionTime := true} == false)

-- closed, everything documented (P07 P08 P09 P10): all three items of (b)
#guard (isCompliant {businessOpen := false, documentedVehicle := true, documentedFirstObserved := true, documentedContactEffort := true} == true)

-- closed, missing contact effort (P07 P10): (b)(3) missing
#guard (isCompliant {businessOpen := false, documentedVehicle := true, documentedFirstObserved := true} == false)

-- closed, missing first observed (P07 P09): (b)(2) missing
#guard (isCompliant {businessOpen := false, documentedVehicle := true, documentedContactEffort := true} == false)

-- closed, only open-hours items documented (P07 P09 P10): closed rules require first-observed time and contact effort
#guard (isCompliant {businessOpen := false, documentedTowCompany := true, documentedOperatorId := true, documentedVehicle := true, documentedPossessionTime := true} == false)

-- dealer open but repair shop closed, closed items documented (P07 P14): dealer is not open when its repair shop is closed, so (b) governs
#guard (isCompliant {isNewVehicleDealer := true, businessOpen := true, dealerRepairShopClosed := true, documentedVehicle := true, documentedFirstObserved := true, documentedContactEffort := true} == true)

-- dealer open but repair shop closed, only open items documented (P01 P07 P14): (b) governs and first-observed and contact effort are missing
#guard (isCompliant {isNewVehicleDealer := true, businessOpen := true, dealerRepairShopClosed := true, documentedTowCompany := true, documentedOperatorId := true, documentedVehicle := true, documentedPossessionTime := true} == false)

-- dealer open with repair shop open (P01 P14): (a) governs and is satisfied
#guard (isCompliant {isNewVehicleDealer := true, businessOpen := true, dealerRepairShopClosed := false, documentedTowCompany := true, documentedOperatorId := true, documentedVehicle := true, documentedPossessionTime := true} == true)

-- willful violation fine (P15): not more than $2,500
#guard (maxFineCents {willfulViolation := true} == 250000)

-- no willful violation (P15): no willful violation, no fine
#guard (maxFineCents {willfulViolation := false} == 0)

-- willful violation, open business (P15): cap is the same in any situation
#guard (maxFineCents {businessOpen := true, willfulViolation := true} == 250000)

end CaliforniaLaw.VEH.S22513_1

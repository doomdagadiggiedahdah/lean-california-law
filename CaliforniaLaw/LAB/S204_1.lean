/-!
# Labor Code § 204.1

Status: **passed**

## The law

Stats. 1967, Ch. 1170. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** Commission wages paid to any person employed by an employer licensed as a vehicle dealer by the Department of Motor Vehicles are due and payable once during each calendar month on a day designated in advance by the employer as the regular payday.

**P02** Commission wages are compensation paid to any person for services rendered in the sale of such employer’s property or services and based proportionately upon the amount or value thereof.

**P03** The provisions of this section shall not apply if there exists a collective bargaining agreement between the employer and his employees which provides for the date on which wages shall be paid.
-/

/-!
## Choices made where the text is open

- P03 exempts when a collective bargaining agreement "provides for the date on which wages shall be paid". I read the exemption as covering all of the employer's commission wages if such an agreement exists; a person should confirm.
- P02 defines commission wages in the header fact payIsCommissionWages; "such employer's property or services" is assumed to be checked there.
-/

/-!
## Points a checker marked as unclear or missing

- the requirement that the payday be designated in advance by the employer is not modelled. The output is only a count per month.
-/

namespace CaliforniaLaw.LAB.S204_1

/-- One employee's commission wages situation (LAB 204.1). -/
structure Case where
  /-- The employer is licensed as a vehicle dealer by the Department of Motor Vehicles (P01). -/
  employerLicensedVehicleDealer : Bool := false
  /-- The pay in question is commission wages: compensation for services in selling the employer's
  property or services, based proportionately on the amount or value of the sales (P02). -/
  payIsCommissionWages : Bool := false
  /-- A collective bargaining agreement between the employer and its employees exists that
  provides for the date on which wages shall be paid (P03). -/
  cbaSetsPayDate : Bool := false
  deriving DecidableEq, Repr

/-- Number of times per calendar month this section requires the commission wages to be paid
(on a payday designated in advance by the employer). 1 if the section applies; 0 if it does not apply.
Does NOT say which day of the month, nor cover non-commission wages or other pay-timing laws. -/
-- "Commission wages paid to any person employed by an employer licensed as a vehicle dealer by the
-- Department of Motor Vehicles are due and payable once during each calendar month on a day
-- designated in advance by the employer as the regular payday."
-- "Commission wages are compensation paid to any person for services rendered in the sale of such
-- employer's property or services and based proportionately upon the amount or value thereof."
-- "The provisions of this section shall not apply if there exists a collective bargaining agreement
-- between the employer and his employees which provides for the date on which wages shall be paid."
def paydaysRequiredPerMonth (c : Case) : Nat :=
  if c.employerLicensedVehicleDealer && c.payIsCommissionWages && !c.cbaSetsPayDate then 1 else 0

#guard paydaysRequiredPerMonth { employerLicensedVehicleDealer := true, payIsCommissionWages := true } == 1
#guard paydaysRequiredPerMonth { employerLicensedVehicleDealer := true, payIsCommissionWages := true, cbaSetsPayDate := true } == 0
#guard paydaysRequiredPerMonth { employerLicensedVehicleDealer := false, payIsCommissionWages := true } == 0
#guard paydaysRequiredPerMonth { employerLicensedVehicleDealer := true, payIsCommissionWages := false } == 0
#guard paydaysRequiredPerMonth {} == 0
#guard paydaysRequiredPerMonth { employerLicensedVehicleDealer := true } == 0
#guard paydaysRequiredPerMonth { payIsCommissionWages := true } == 0
#guard paydaysRequiredPerMonth { employerLicensedVehicleDealer := true, payIsCommissionWages := true, cbaSetsPayDate := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dealer, commission, no CBA (P01 P02): once each calendar month
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := true, cbaSetsPayDate := false} == 1)

-- dealer, commission, CBA sets date (P01 P03): CBA exception
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := true, cbaSetsPayDate := true} == 0)

-- dealer, not commission (P01 P02): only commission wages
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := false} == 0)

-- not dealer, commission (P01): only vehicle dealer employers
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := false, payIsCommissionWages := true} == 0)

-- neither (P01): section does not apply
#guard (paydaysRequiredPerMonth {} == 0)

-- not dealer, commission, CBA (P01 P03): not dealer
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := false, payIsCommissionWages := true, cbaSetsPayDate := true} == 0)

-- dealer, not commission, CBA (P01 P03): not commission
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := false, cbaSetsPayDate := true} == 0)

-- only CBA (P03): section does not apply
#guard (paydaysRequiredPerMonth {cbaSetsPayDate := true} == 0)

-- result not 2 (P01): once, not twice
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := true} != 2)

-- applies, defaults for CBA (P01 P02 P03): no CBA by default
#guard (decide (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := true} = 1))

-- CBA turns off (P03): shall not apply
#guard (decide (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true, payIsCommissionWages := true, cbaSetsPayDate := true} = 0))

-- dealer only (P01): no commission wages
#guard (paydaysRequiredPerMonth {employerLicensedVehicleDealer := true} == 0)

end CaliforniaLaw.LAB.S204_1

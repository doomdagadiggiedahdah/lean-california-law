/-!
# Civil Code § 3322

Status: **passed**

## The law

Stats. 2004, Ch. 518, Sec. 1 (AB 2201, 2003-04 session). In force from 2005-01-01.

**P01** (a) (1) A broker of construction trucking services shall pay all transportation charges submitted by a motor carrier of property in dump truck equipment by the 25th day following the last day of the calendar month in which the transportation was performed, if the charges, including all necessary documentation, are submitted by the fifth day following the last day of the calendar month in which the transportation was performed.

**P02** If there is a good faith dispute over a portion of the charges claimed, the broker may
withhold payment of an amount not to exceed 150 percent of the estimated cost of the disputed amount.

**P03** (2) A broker who violates paragraph (1) shall pay to the motor carrier of property in dump truck equipment a penalty of 2 percent per month on the improperly withheld amount.

**P04** (3) In an action for the collection of moneys not paid in accordance with paragraph (1), the prevailing party shall be entitled to his or her attorney’s fees and costs.

**P05** (b) For purposes of subdivision (a), the following definitions apply:

**P06** (1) A “broker of construction trucking services” means any person, excluding a licensed contractor, that, as a principal or agent, arranges for transportation services to be provided by an independent contractor motor carrier of property in dump
truck equipment and who is responsible for paying the transportation charges of the motor carrier.

**P07** (2) A “motor carrier of property in dump truck equipment” means a motor carrier of property permitted by the Department of Motor Vehicles that hauls any type of construction commodity or material in dump truck equipment.

**P08** (c) Subdivision (a) only applies if a motor carrier of property is in compliance with Division 14.85 (commencing with Section 36000) of the Vehicle Code at the time the dump truck transportation work is performed.
-/

/-!
## Choices made where the text is open

- Is the 2 percent per month simple or compounded? Simple is used, rounded down to whole cents.
- The 150 percent cap is rounded down to whole cents.
- Late submission (after day 5) is read as the broker owing nothing under this section. The text does not say what happens to late-submitted charges.
- Is the 25th-day deadline met by payment on that day? It is read that way, with the unpaid amount measured at the end of day 25.
- Attorney's fees and costs (P04) are not modelled. The header excludes them.
- Does the withholding allowance apply only to the disputed portion's estimated cost? It is read as an overall cap on the unpaid amount that may be withheld.
- The header has no field showing whether a withheld amount is actually the disputed amount. The withheld amount is taken to be the unpaid amount.
- Rounding of 150 percent of an odd-cent disputed amount, and of 2 percent penalties that are not whole cents.
- Whether the 2 percent per month compounds; tests use the header's simple multiplication only in whole-cent cases where it was specified.
- Whether the permitted withholding should be capped at the disputed portion or the total charges.
-/

/-!
## Points a checker marked as unclear or missing

- The permitted withholding is rounded down to whole cents, which can inflate the improper amount by under one cent.
- Attorney's fees and costs for the prevailing party (P04) are not modelled. The 'independent contractor' status of the carrier is folded into the broker flag.
- monthsUnpaidAfterDue is user-supplied, so how partial months count under '2 percent per month' is left to the user.
-/

namespace CaliforniaLaw.CIV.S3322

/-- Facts about one broker's payment of one motor carrier's dump-truck charges for one calendar month. -/
structure Case where
  /-- The payer is a person other than a licensed contractor who, as principal or agent, arranges transportation by an independent contractor motor carrier of property in dump truck equipment and is responsible for paying the carrier's charges (P06). -/
  isBrokerOfConstructionTrucking : Bool := false
  /-- The carrier is permitted by the Department of Motor Vehicles as a motor carrier of property (P07). -/
  carrierPermittedByDMV : Bool := false
  /-- The carrier hauls construction commodities or materials in dump truck equipment (P07). -/
  haulsConstructionMaterialInDumpTruck : Bool := false
  /-- The carrier was in compliance with Vehicle Code Division 14.85 when the work was performed (P08). -/
  carrierCompliantWithVehicleCodeDiv14_85 : Bool := false
  /-- Days after the last day of the calendar month of the transportation on which the charges, with all necessary documentation, were submitted (P01). -/
  submittedDaysAfterMonthEnd : Nat := 0
  /-- Total charges submitted, in cents (P01). -/
  chargesCents : Nat := 0
  /-- There is a good faith dispute over a portion of the charges (P02). -/
  goodFaithDispute : Bool := false
  /-- Estimated cost of the disputed amount, in cents (P02). -/
  disputedEstimatedCostCents : Nat := 0
  /-- Amount still unpaid at the end of the 25th day after the last day of the month, in cents (P01). -/
  unpaidAtDay25Cents : Nat := 0
  /-- Number of months (or part months counted as whole months by the asker) the improperly withheld amount stayed unpaid after the due date (P03). -/
  monthsUnpaidAfterDue : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: subdivision (a) applies and the charges were submitted in time.
"(b)(1) ... any person, excluding a licensed contractor, that ... arranges for transportation services ... and who is responsible for paying"
"(2) ... a motor carrier of property permitted by the Department of Motor Vehicles that hauls any type of construction commodity or material in dump truck equipment."
"(c) Subdivision (a) only applies if a motor carrier of property is in compliance with Division 14.85 ... at the time"
"if the charges ... are submitted by the fifth day following the last day of the calendar month" (day 5 is in time). -/
def applies (c : Case) : Bool :=
  c.isBrokerOfConstructionTrucking && c.carrierPermittedByDMV && c.haulsConstructionMaterialInDumpTruck
  && c.carrierCompliantWithVehicleCodeDiv14_85 && decide (c.submittedDaysAfterMonthEnd ≤ 5)

/-- Helper: the amount the broker may withhold.
"If there is a good faith dispute over a portion of the charges claimed, the broker may withhold payment of an amount not to exceed 150 percent
of the estimated cost of the disputed amount." Rounded down to a whole cent. -/
def permittedWithholding (c : Case) : Nat :=
  if c.goodFaithDispute then c.disputedEstimatedCostCents * 3 / 2 else 0

/-- The amount, in cents, that the broker improperly withheld at the due date (25th day after month end):
zero if the section does not apply or the charges were submitted late (after day 5); otherwise the unpaid
amount minus any permitted withholding (up to 150 percent of the estimated cost of the disputed amount, only
when there is a good faith dispute). Does NOT include the penalty or attorney's fees. -/
/- "A broker of construction trucking services shall pay all transportation charges ... by the 25th day following the last day of the calendar month
   ... if the charges, including all necessary documentation, are submitted by the fifth day ..." Unpaid minus permitted withholding, floored at zero. -/
def improperlyWithheldCents (c : Case) : Nat :=
  if applies c then c.unpaidAtDay25Cents - permittedWithholding c else 0

/-- The penalty in cents owed by the broker: 2 percent per month on the improperly withheld amount, times
`monthsUnpaidAfterDue`. Zero if no violation. Does NOT include attorney's fees or costs (P04). -/
/- "A broker who violates paragraph (1) shall pay ... a penalty of 2 percent per month on the improperly withheld amount."
   Simple (not compounded) interest, rounded down to a whole cent. -/
def penaltyCents (c : Case) : Nat :=
  improperlyWithheldCents c * 2 * c.monthsUnpaidAfterDue / 100

def testBase : Case :=
  { isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true,
    haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true,
    submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000 }

#guard improperlyWithheldCents testBase = 100000
#guard improperlyWithheldCents { testBase with submittedDaysAfterMonthEnd := 6 } = 0
#guard improperlyWithheldCents { testBase with submittedDaysAfterMonthEnd := 0 } = 100000
#guard improperlyWithheldCents { testBase with carrierCompliantWithVehicleCodeDiv14_85 := false } = 0
#guard improperlyWithheldCents { testBase with isBrokerOfConstructionTrucking := false } = 0
#guard improperlyWithheldCents { testBase with carrierPermittedByDMV := false } = 0
#guard improperlyWithheldCents { testBase with haulsConstructionMaterialInDumpTruck := false } = 0
#guard improperlyWithheldCents { testBase with goodFaithDispute := true, disputedEstimatedCostCents := 40000 } = 40000
#guard improperlyWithheldCents { testBase with goodFaithDispute := false, disputedEstimatedCostCents := 40000 } = 100000
#guard improperlyWithheldCents { testBase with goodFaithDispute := true, disputedEstimatedCostCents := 100000 } = 0
#guard improperlyWithheldCents { testBase with unpaidAtDay25Cents := 0 } = 0
#guard penaltyCents { testBase with monthsUnpaidAfterDue := 3 } = 6000
#guard penaltyCents { testBase with monthsUnpaidAfterDue := 0 } = 0
#guard penaltyCents { testBase with monthsUnpaidAfterDue := 1, submittedDaysAfterMonthEnd := 6 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- submitted day 5, $1000 unpaid (P01): submitted by the fifth day, all unpaid
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 100000)

-- submitted day 6 (P01): late submission, duty does not arise
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 6, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 0)

-- submitted day 4 (P01): timely
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 4, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 100000)

-- dispute, withhold over 150% (P02): 50000 - 150% of 20000 (30000) = 20000
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, goodFaithDispute := true, disputedEstimatedCostCents := 20000, unpaidAtDay25Cents := 50000} == 20000)

-- dispute, withhold exactly 150% (P02): not to exceed 150%
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, goodFaithDispute := true, disputedEstimatedCostCents := 20000, unpaidAtDay25Cents := 30000} == 0)

-- dispute, withhold 1 cent over 150% (P02): one cent above allowance
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, goodFaithDispute := true, disputedEstimatedCostCents := 20000, unpaidAtDay25Cents := 30001} == 1)

-- no good faith dispute (P02): withholding allowed only with good faith dispute
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, goodFaithDispute := false, disputedEstimatedCostCents := 20000, unpaidAtDay25Cents := 50000} == 50000)

-- licensed contractor not a broker (P06): not a broker
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := false, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 0)

-- carrier not DMV permitted (P07): not a defined carrier
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := false, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 0)

-- carrier not hauling in dump truck (P07): not a defined carrier
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := false, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 0)

-- carrier not compliant with Div 14.85 (P08): (a) only applies if compliant
#guard (improperlyWithheldCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := false, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000} == 0)

-- penalty 3 months on $1000 (P03): 2% x 100000 x 3 = 6000
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000, monthsUnpaidAfterDue := 3} == 6000)

-- penalty 1 month on $1000 (P03): 2% of 100000
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000, monthsUnpaidAfterDue := 1} == 2000)

-- penalty 0 months (P03): no months
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000, monthsUnpaidAfterDue := 0} == 0)

-- penalty on disputed excess (P02 P03): 2% x 20000 x 2 = 800
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, goodFaithDispute := true, disputedEstimatedCostCents := 20000, unpaidAtDay25Cents := 50000, monthsUnpaidAfterDue := 2} == 800)

-- penalty when late submission (P01 P03): no violation
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 6, chargesCents := 100000, unpaidAtDay25Cents := 100000, monthsUnpaidAfterDue := 4} == 0)

-- penalty when carrier not compliant (P08 P03): subdivision (a) does not apply
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := false, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 100000, monthsUnpaidAfterDue := 5} == 0)

-- fully paid (P01 P03): nothing withheld
#guard (penaltyCents {isBrokerOfConstructionTrucking := true, carrierPermittedByDMV := true, haulsConstructionMaterialInDumpTruck := true, carrierCompliantWithVehicleCodeDiv14_85 := true, submittedDaysAfterMonthEnd := 5, chargesCents := 100000, unpaidAtDay25Cents := 0, monthsUnpaidAfterDue := 3} == 0)

end CaliforniaLaw.CIV.S3322

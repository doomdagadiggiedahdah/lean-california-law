/-!
# Labor Code § 1062

Status: **passed**

## The law

Stats. 2001, Ch. 795, Sec. 1 (SB 20, 2001-02 session). In force from 2002-01-01.

**P01** (a) An employee, who was not offered employment or who has been discharged in violation of this chapter by a successor contractor or successor subcontractor, or an agent of the employee may bring an action against a successor contractor or successor subcontractor in any superior court of the State of California having jurisdiction over the successor contractor or successor subcontractor.

**P02** Upon finding a violation of this chapter, the court shall award backpay, including the value of benefits, for each day during which the violation has occurred and continues to occur.

**P03** The amount of backpay shall be calculated as the greater of either of the following:

**P04** (1) The average regular rate of pay received by the employee during the last three years of the employee’s employment in the same occupation classification multiplied by the average hours worked during the last three years of the employee’s employment.

**P05** (2) The final regular rate of pay received by the employee at the time of termination of the predecessor contract multiplied by the number of hours usually worked by the employee.

**P06** (b) The court may order a preliminary or permanent injunction to stop the continued violation of this chapter.

**P07** (c) If the employee is the prevailing party in the legal action, the court shall award the employee reasonable attorney’s fees and costs as part of the costs recoverable.

**P08** (d) In the absence of a claim by an employee that he or she was terminated in violation of this chapter, an employee may not maintain a cause of action under this chapter solely for the failure of an employer to provide a written performance evaluation.
-/

/-!
## Choices made where the text is open

- Does "greater of" apply to pay alone (my reading and the header's) or to pay plus benefits? Subdivisions (1) and (2) mention only rate times hours, while the lead-in says backpay includes the value of benefits.
- "Average hours worked" and "hours usually worked" are taken as hours per day, matching the per-day award.
- Rounding down per figure (before comparing) follows the header; the text says nothing about rounding.
- The days count is supplied by the caller; whether non-working days count as "each day" is not decided by the text.
- Rounding when rate x minutes is not divisible by 60: the section is silent on rounding.
-/

/-!
## Points a checker marked as unclear or missing

- The code compares the two pay figures and then adds benefits once per day. P02-P03 allow this reading.
- Each pay figure is rounded down to whole cents before the greater-of; the section gives no rounding rule.
- P07 attorney's fees, P06 injunction and the P08 performance-evaluation bar are not modelled.
-/

namespace CaliforniaLaw.LAB.S1062

/-- An employee's action against a successor contractor/subcontractor. -/
structure Case where
  /-- The court found the employee was not offered employment or was discharged in violation of the chapter by a successor contractor or subcontractor (P01-P02). -/
  violationFound : Bool := false
  /-- Average regular hourly rate received during the last three years of employment in the same occupation classification, in cents per hour (P04). -/
  avgRateCentsPerHour : Nat := 0
  /-- Average hours worked per day over those last three years, in minutes per day (P04). -/
  avgMinutesPerDay : Nat := 0
  /-- Final regular hourly rate at termination of the predecessor contract, in cents per hour (P05). -/
  finalRateCentsPerHour : Nat := 0
  /-- Hours usually worked per day, in minutes per day (P05). -/
  usualMinutesPerDay : Nat := 0
  /-- Value of benefits per day, in cents (P02). Added once on top of whichever pay figure is greater. -/
  benefitsCentsPerDay : Nat := 0
  /-- Number of days during which the violation occurred and continues to occur (P02). -/
  daysOfViolation : Nat := 0
  deriving DecidableEq, Repr

/-- Total backpay in cents: for each violation day, the greater of (avg rate x avg hours) and (final rate x usual hours), each computed as rate x minutes / 60 rounded down, plus daily benefits (P02-P05). 0 if no violation found. Does NOT cover injunctions or attorney's fees/costs (P06-P07), or the performance-evaluation bar (P08). -/
-- "Upon finding a violation of this chapter, the court shall award backpay, including
-- the value of benefits, for each day during which the violation has occurred and
-- continues to occur. The amount of backpay shall be calculated as the greater of either
-- of the following: (1) The average regular rate ... multiplied by the average hours
-- worked ... (2) The final regular rate ... multiplied by the number of hours usually worked"
-- Reading (per header): the greater-of is over the two pay figures; benefits added once per day.
def backpayCents (c : Case) : Nat :=
  if c.violationFound then
    let a := c.avgRateCentsPerHour * c.avgMinutesPerDay / 60
    let b := c.finalRateCentsPerHour * c.usualMinutesPerDay / 60
    c.daysOfViolation * (max a b + c.benefitsCentsPerDay)
  else 0

def sample : Case :=
  { violationFound := true, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480,
    finalRateCentsPerHour := 2500, usualMinutesPerDay := 360, benefitsCentsPerDay := 1000,
    daysOfViolation := 2 }

#guard backpayCents sample == 34000
#guard backpayCents { sample with violationFound := false } == 0
#guard backpayCents { sample with daysOfViolation := 0 } == 0
#guard backpayCents { sample with daysOfViolation := 1 } == 17000
#guard backpayCents { sample with finalRateCentsPerHour := 3000 } == 2 * (18000 + 1000)
#guard backpayCents { sample with finalRateCentsPerHour := 2000, usualMinutesPerDay := 480 } == 2 * (16000 + 1000)
#guard backpayCents { sample with benefitsCentsPerDay := 0 } == 32000
#guard backpayCents { violationFound := true, avgRateCentsPerHour := 1001, avgMinutesPerDay := 1, daysOfViolation := 1 } == 16
#guard backpayCents { avgRateCentsPerHour := 1000, avgMinutesPerDay := 60, daysOfViolation := 1 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- final figure greater (P02 P03 P04 P05): max(16000, 17500) + 1000 = 18500 x 10
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480, finalRateCentsPerHour := 2500, usualMinutesPerDay := 420, benefitsCentsPerDay := 1000, daysOfViolation := 10} == 185000)

-- average figure greater (P03 P04): max(24000, 17500) + 500 = 24500 x 4
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 3000, avgMinutesPerDay := 480, finalRateCentsPerHour := 2500, usualMinutesPerDay := 420, benefitsCentsPerDay := 500, daysOfViolation := 4} == 98000)

-- equal figures (P03): 16000 x 3
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480, finalRateCentsPerHour := 2000, usualMinutesPerDay := 480, daysOfViolation := 3} == 48000)

-- no violation (P02): award only upon finding a violation
#guard (backpayCents {violationFound := false, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480, finalRateCentsPerHour := 2500, usualMinutesPerDay := 420, benefitsCentsPerDay := 1000, daysOfViolation := 10} == 0)

-- zero days (P02): per day of violation
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480, benefitsCentsPerDay := 1000, daysOfViolation := 0} == 0)

-- half hour usual (P05): max(9000, 1300 x 7.5 = 9750)
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 1500, avgMinutesPerDay := 360, finalRateCentsPerHour := 1300, usualMinutesPerDay := 450, daysOfViolation := 1} == 9750)

-- average greater by 1 cent (P03): greater of 1001 and 1000
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 1001, avgMinutesPerDay := 60, finalRateCentsPerHour := 1000, usualMinutesPerDay := 60, daysOfViolation := 1} == 1001)

-- final greater by 1 cent (P03): greater of 1000 and 1001
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 1000, avgMinutesPerDay := 60, finalRateCentsPerHour := 1001, usualMinutesPerDay := 60, daysOfViolation := 1} == 1001)

-- benefits only (P02): 700 x 5
#guard (backpayCents {violationFound := true, benefitsCentsPerDay := 700, daysOfViolation := 5} == 3500)

-- benefits added once (P02 P03): (16000 + 2000) x 2
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480, finalRateCentsPerHour := 1000, usualMinutesPerDay := 480, benefitsCentsPerDay := 2000, daysOfViolation := 2} == 36000)

-- half-hour average (P04): 1200 x 7
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 2400, avgMinutesPerDay := 30, daysOfViolation := 7} == 8400)

-- full year (P02 P04): 20000 x 365
#guard (backpayCents {violationFound := true, avgRateCentsPerHour := 2000, avgMinutesPerDay := 480, benefitsCentsPerDay := 4000, daysOfViolation := 365} == 7300000)

end CaliforniaLaw.LAB.S1062

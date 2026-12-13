/-!
# Vehicle Code § 23572

Status: **passed**

## The law

Stats. 1999, Ch. 22, Sec. 38 (SB 24, 1999-00 session). In force from 1999-07-01.

**P01** (a) If any person is convicted of a violation of Section 23152 and a minor under 14 years of age was a passenger in the vehicle at the time of the offense, the court shall impose the following penalties in addition to any other penalty prescribed:

**P02** (1) If the person is convicted of a violation of Section 23152 punishable under Section 23536, the punishment shall be enhanced by an imprisonment of 48 continuous hours in the county jail, whether or not
probation is granted, no part of which shall be stayed.

**P03** (2) If a person is convicted of a violation of Section 23152 punishable under Section 23540, the punishment shall be enhanced by an imprisonment of 10 days in the county jail, whether or not probation is granted, no part of which may be stayed.

**P04** (3) If a person is convicted of a violation of Section 23152 punishable under Section 23546, the punishment shall be enhanced by an imprisonment of 30 days in the county jail, whether or not probation is granted, no part of which may be stayed.

**P05** (4) If a person is convicted of a violation of Section 23152 which is punished as a misdemeanor under Section 23550, the punishment shall be enhanced by an imprisonment of 90 days in the county jail, whether or not probation is granted, no part of which may be stayed.

**P06** (b) The driving of a vehicle in which a minor under 14 years of age was a passenger shall be pled and proven.

**P07** (c) No punishment enhancement shall be imposed pursuant to this section if the person is also convicted of a violation of Section 273a of the Penal Code arising out of the same facts and incident.
-/

/-!
## Choices made where the text is open

- P06 "shall be pled and proven": I require pledAndProven for any enhancement to apply.
- The 48 continuous hours and day counts are converted at 24 hours per day, as the header states.
- Where more than one punishment label could apply, the header gives one; I use it as is.
-/

/-!
## Points a checker marked as unclear or missing

- the under-14 age is a boolean, so the age limit itself (for example, exactly 14) cannot be tested. The 'whether or not probation is granted / no stay' wording is not modeled beyond the doc comment.
-/

namespace CaliforniaLaw.VEH.S23572

/-- Which punishing section the Section 23152 conviction falls under. -/
inductive Punishment where
  /-- P02: punishable under Section 23536. -/
  | s23536
  /-- P03: punishable under Section 23540. -/
  | s23540
  /-- P04: punishable under Section 23546. -/
  | s23546
  /-- P05: punished as a misdemeanor under Section 23550. -/
  | s23550Misdemeanor
  /-- None of those (including 23550 punished as a felony, or 23550.5). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a conviction. -/
structure Case where
  /-- P01: the person is convicted of violating Section 23152. -/
  convicted23152 : Bool := false
  /-- P01: how the conviction is punishable. -/
  punishment : Punishment := Punishment.other
  /-- P01: a minor under 14 was a passenger in the vehicle at the time of the offense. -/
  minorUnder14Passenger : Bool := false
  /-- P06: the minor passenger fact was pled and proven. -/
  pledAndProven : Bool := false
  /-- P07: also convicted under Penal Code 273a arising out of the same facts and incident. -/
  also273aSameIncident : Bool := false
  deriving DecidableEq, Repr

-- P01: "If any person is convicted of a violation of Section 23152 and a minor under 14 years of
-- age was a passenger in the vehicle at the time of the offense, the court shall impose the
-- following penalties in addition to any other penalty prescribed"
-- P06: "The driving of a vehicle in which a minor under 14 years of age was a passenger shall be
-- pled and proven."
-- P07: "No punishment enhancement shall be imposed pursuant to this section if the person is also
-- convicted of a violation of Section 273a of the Penal Code arising out of the same facts and incident."
-- P02: 23536 -> "48 continuous hours" = 48
-- P03: 23540 -> "10 days" = 240 hours
-- P04: 23546 -> "30 days" = 720 hours
-- P05: 23550 misdemeanor -> "90 days" = 2160 hours
def baseHours (p : Punishment) : Nat :=
  match p with
  | Punishment.s23536 => 48
  | Punishment.s23540 => 240
  | Punishment.s23546 => 720
  | Punishment.s23550Misdemeanor => 2160
  | Punishment.other => 0

/-- Mandatory added jail imprisonment, in hours (48 hours, 10 days = 240, 30 days = 720, 90 days = 2160), none of which may be stayed; 0 if no enhancement applies. Does not cover the base penalty. -/
def enhancementHours (c : Case) : Nat :=
  if c.convicted23152 && c.minorUnder14Passenger && c.pledAndProven && !c.also273aSameIncident then
    baseHours c.punishment
  else 0

#guard enhancementHours { convicted23152 := true, punishment := .s23536, minorUnder14Passenger := true, pledAndProven := true } == 48
#guard enhancementHours { convicted23152 := true, punishment := .s23540, minorUnder14Passenger := true, pledAndProven := true } == 240
#guard enhancementHours { convicted23152 := true, punishment := .s23546, minorUnder14Passenger := true, pledAndProven := true } == 720
#guard enhancementHours { convicted23152 := true, punishment := .s23550Misdemeanor, minorUnder14Passenger := true, pledAndProven := true } == 2160
#guard enhancementHours { convicted23152 := true, punishment := .other, minorUnder14Passenger := true, pledAndProven := true } == 0
#guard enhancementHours { convicted23152 := true, punishment := .s23536, minorUnder14Passenger := true, pledAndProven := false } == 0
#guard enhancementHours { convicted23152 := true, punishment := .s23536, minorUnder14Passenger := false, pledAndProven := true } == 0
#guard enhancementHours { convicted23152 := false, punishment := .s23536, minorUnder14Passenger := true, pledAndProven := true } == 0
#guard enhancementHours { convicted23152 := true, punishment := .s23540, minorUnder14Passenger := true, pledAndProven := true, also273aSameIncident := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 23536 with minor (P01 P02 P06): 48 continuous hours
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23536, minorUnder14Passenger := true, pledAndProven := true} == 48)

-- 23540 with minor (P01 P03 P06): 10 days = 240 hours
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23540, minorUnder14Passenger := true, pledAndProven := true} == 240)

-- 23546 with minor (P01 P04 P06): 30 days = 720 hours
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23546, minorUnder14Passenger := true, pledAndProven := true} == 720)

-- 23550 misdemeanor with minor (P01 P05 P06): 90 days = 2160 hours
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23550Misdemeanor, minorUnder14Passenger := true, pledAndProven := true} == 2160)

-- other punishment (P01): no listed category
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.other, minorUnder14Passenger := true, pledAndProven := true} == 0)

-- no minor passenger (P01): requires minor under 14
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23540, minorUnder14Passenger := false, pledAndProven := true} == 0)

-- not pled and proven (P06): must be pled and proven
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23546, minorUnder14Passenger := true, pledAndProven := false} == 0)

-- also 273a same incident (P07): no enhancement if also convicted of PC 273a
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23550Misdemeanor, minorUnder14Passenger := true, pledAndProven := true, also273aSameIncident := true} == 0)

-- not convicted of 23152 (P01): requires 23152 conviction
#guard (enhancementHours {convicted23152 := false, punishment := Punishment.s23536, minorUnder14Passenger := true, pledAndProven := true} == 0)

-- 273a on 23536 (P02 P07): 273a bar
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23536, minorUnder14Passenger := true, pledAndProven := true, also273aSameIncident := true} == 0)

-- nothing set (P01): no conviction
#guard (enhancementHours {} == 0)

-- 23536, minor but not pled (P02 P06): must be pled and proven
#guard (enhancementHours {convicted23152 := true, punishment := Punishment.s23536, minorUnder14Passenger := true, pledAndProven := false} == 0)

end CaliforniaLaw.VEH.S23572

/-!
# Vehicle Code § 23124

Status: **passed**

## The law

Stats. 2013, Ch. 754, Sec. 1 (SB 194, 2013-14 session). In force from 2014-01-01.

**P01** (a) This section applies to a person under the age of 18 years.

**P02** (b) Notwithstanding Sections 23123 and 23123.5, a person described in subdivision (a) shall not drive a motor vehicle while using a wireless telephone or an electronic wireless communications device, even if equipped with a hands-free device.

**P03** (c) A violation of this section is an infraction punishable by a base fine of twenty dollars ($20) for a first offense and fifty dollars ($50) for each subsequent offense.

**P04** (d) A law enforcement officer shall not stop a vehicle for the sole purpose of
determining whether the driver is violating subdivision (b).

**P05** (e) Subdivision (d) does not prohibit a law enforcement officer from stopping a vehicle for a violation of Section 23123 or 23123.5.

**P06** (f) This section does not apply to a person using a wireless telephone or a mobile service device for emergency purposes, including, but not limited to, an emergency call to a law enforcement agency, health care provider, fire department, or other emergency services agency or entity.

**P07** (g) For the purposes of this section, “electronic wireless communications device” includes, but is not limited to, a broadband personal communication device, specialized mobile radio device, handheld device or laptop computer with mobile data access, pager, and two-way messaging device.
-/

/-!
## Choices made where the text is open

- The emergency exemption (f) names "a wireless telephone or a mobile service device", while (b) and (g) use "wireless telephone or electronic wireless communications device". Are these the same? I applied the exemption to every covered device.
- "Subsequent offense" is read as any violation with at least one prior violation of this section. Does it need a prior conviction or a time window? The text does not say.
-/

/-!
## Points a checker marked as unclear or missing

- P06 exempts emergency use of 'a wireless telephone or a mobile service device'. The code applies the exemption to any covered device, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23124

/-- Facts about a minor's use of a wireless device while driving (VEH 23124). -/
structure Case where
  /-- Age of the person in whole years (P01). -/
  ageYears : Nat := 17
  /-- The person was driving a motor vehicle (P02). -/
  driving : Bool := true
  /-- The person was using a wireless telephone or electronic wireless communications device (including a broadband personal communication device, specialized mobile radio device, handheld device or laptop with mobile data access, pager, two-way messaging device), even if hands-free (P02, P07). -/
  usingDevice : Bool := false
  /-- The use was for emergency purposes, such as an emergency call to law enforcement, a health care provider, a fire department or other emergency services (P06). -/
  emergencyPurpose : Bool := false
  /-- Number of prior violations of this section by the person (P03). -/
  priorViolations : Nat := 0
  /-- The officer has some ground other than checking for a violation of subdivision (b) to stop the vehicle, such as a violation of Section 23123 or 23123.5 (P04, P05). -/
  otherGroundForStop : Bool := false
  deriving DecidableEq, Repr

/-- True if the person violated this section: under 18, driving, using a covered device (even hands-free), and not for emergency purposes (P01, P02, P06). -/
-- "(a) This section applies to a person under the age of 18 years. (b) ... a person described in
-- subdivision (a) shall not drive a motor vehicle while using a wireless telephone or an
-- electronic wireless communications device, even if equipped with a hands-free device."
-- "(f) This section does not apply to a person using a wireless telephone or a mobile service
-- device for emergency purposes" -- applied to any covered device (see the open points above).
def isViolation (c : Case) : Bool :=
  decide (c.ageYears < 18) && c.driving && c.usingDevice && !c.emergencyPurpose

/-- Base fine in cents for the violation: 2000 for a first offense, 5000 for each subsequent offense (P03); 0 if there is no violation. Does NOT cover penalty assessments or other add-ons. -/
-- "(c) ... a base fine of twenty dollars ($20) for a first offense and fifty dollars ($50) for
-- each subsequent offense." Subsequent = at least one prior violation.
def baseFineCents (c : Case) : Nat :=
  if isViolation c then (if c.priorViolations == 0 then 2000 else 5000) else 0

/-- True if an officer may stop the vehicle: false when the sole purpose is to determine whether subdivision (b) is being violated, true if there is another ground for the stop (P04, P05). -/
-- "(d) A law enforcement officer shall not stop a vehicle for the sole purpose of determining
-- whether the driver is violating subdivision (b). (e) Subdivision (d) does not prohibit a law
-- enforcement officer from stopping a vehicle for a violation of Section 23123 or 23123.5."
def officerMayStop (c : Case) : Bool :=
  c.otherGroundForStop

#guard isViolation { usingDevice := true } = true
#guard isViolation { usingDevice := true, ageYears := 18 } = false
#guard isViolation { usingDevice := true, ageYears := 17 } = true
#guard isViolation { usingDevice := true, ageYears := 0 } = true
#guard isViolation { usingDevice := true, driving := false } = false
#guard isViolation {} = false
#guard isViolation { usingDevice := true, emergencyPurpose := true } = false
#guard baseFineCents { usingDevice := true } = 2000
#guard baseFineCents { usingDevice := true, priorViolations := 1 } = 5000
#guard baseFineCents { usingDevice := true, priorViolations := 5 } = 5000
#guard baseFineCents { usingDevice := true, ageYears := 18 } = 0
#guard baseFineCents { priorViolations := 2 } = 0
#guard officerMayStop {} = false
#guard officerMayStop { otherGroundForStop := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 17 using device (P01 P02): under 18 driving and using
#guard (isViolation {ageYears := 17, usingDevice := true} == true)

-- exactly 18 (P01): 18 is not under 18
#guard (isViolation {ageYears := 18, usingDevice := true} == false)

-- 19 (P01): over 18
#guard (isViolation {ageYears := 19, usingDevice := true} == false)

-- 16 (P01 P02): under 18
#guard (isViolation {ageYears := 16, usingDevice := true} == true)

-- not driving (P02): must be driving
#guard (isViolation {driving := false, usingDevice := true} == false)

-- not using (P02): must be using a device
#guard (isViolation {usingDevice := false} == false)

-- emergency (P06): section does not apply to emergency use
#guard (isViolation {usingDevice := true, emergencyPurpose := true} == false)

-- fine first offense (P03): $20 first offense
#guard (baseFineCents {usingDevice := true, priorViolations := 0} == 2000)

-- fine second offense (P03): $50 subsequent
#guard (baseFineCents {usingDevice := true, priorViolations := 1} == 5000)

-- fine fourth offense (P03): $50 each subsequent
#guard (baseFineCents {usingDevice := true, priorViolations := 3} == 5000)

-- fine no violation (P03): no violation
#guard (baseFineCents {usingDevice := false} == 0)

-- fine adult (P01 P03): section does not apply
#guard (baseFineCents {ageYears := 18, usingDevice := true, priorViolations := 2} == 0)

-- fine emergency (P06 P03): emergency exempt
#guard (baseFineCents {usingDevice := true, emergencyPurpose := true} == 0)

-- stop sole purpose (P04): may not stop solely to check (b)
#guard (officerMayStop {usingDevice := true, otherGroundForStop := false} == false)

-- stop other ground (P04 P05): e.g. violation of 23123
#guard (officerMayStop {usingDevice := true, otherGroundForStop := true} == true)

end CaliforniaLaw.VEH.S23124

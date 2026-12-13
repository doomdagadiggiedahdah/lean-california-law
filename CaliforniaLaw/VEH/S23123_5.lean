/-!
# Vehicle Code § 23123.5

Status: **passed**

## The law

Stats. 2017, Ch. 297, Sec. 1 (AB 1222, 2017-18 session). In force from 2018-01-01.

**P01** (a) A person shall not drive a motor vehicle while holding and operating a handheld wireless telephone or an electronic wireless communications device unless the wireless telephone or electronic wireless communications device is specifically designed and configured to allow voice-operated and hands-free operation, and it is used in that manner while driving.

**P02** (b) This section shall not apply to manufacturer-installed systems that are embedded in the vehicle.

**P03** (c) A handheld wireless telephone or electronic wireless communications device may be operated in a manner requiring the use of the driver’s hand while the driver is operating the vehicle only if both of the following conditions are
satisfied:

**P04** (1) The handheld wireless telephone or electronic wireless communications device is mounted on a vehicle’s windshield in the same manner a portable Global Positioning System (GPS) is mounted pursuant to paragraph (12) of subdivision (b) of Section 26708 or is mounted on or affixed to a vehicle’s dashboard or center console in a manner that does not hinder the driver’s view of the road.

**P05** (2) The driver’s hand is used to activate or deactivate a feature or function of the handheld wireless telephone or wireless communications device with the motion of a single swipe or tap of the driver’s finger.

**P06** (d) A violation of this section is an infraction punishable by a base fine of twenty dollars ($20) for a first offense and fifty dollars ($50) for each subsequent offense.

**P07** (e) This section does not apply to an emergency services professional using an electronic wireless communications device while operating an authorized emergency vehicle, as defined in Section 165, in the course and scope of his or her duties.

**P08** (f) For the purposes of this section, “electronic wireless communications device” includes, but is not limited to, a broadband personal communication device, a handheld device or laptop computer with mobile data access, or a pager.
-/

/-!
## Choices made where the text is open

- Is a "prior violation" counted only if there was a conviction or finding, and is there a look-back period? The text says nothing; I used the priorViolations fact as given.
- Does the emergency exception in (e) require the device be used for duty purposes? The text only requires course and scope of duties while operating an authorized emergency vehicle.
- (a) bars "holding and operating" a device, but (c) speaks of "operated in a manner requiring the use of the driver's hand". Do these mean the same thing? I treated both as the holdingAndOperating fact.
- Is a device that is mounted (c) but not operated by hand a violation? I treated it as no violation because holdingAndOperating would be false.
-/

/-!
## Points a checker marked as unclear or missing

- P07 exempts an emergency services professional using an 'electronic wireless communications device'; the field emergencyProfessionalOnDuty is not limited to EWCDs, so it also exempts use of a handheld wireless telephone. Treating a phone as an EWCD is a fair reading given P08's 'includes, but is not limited to'.
- P06 says 'each subsequent offense'. The code uses priorViolations > 0 to decide this, which is a fair proxy, though prior violations are not the same thing as prior convictions.
- P04's windshield option depends on the GPS-mounting rules of Section 26708(b)(12), which are not in this section. They are folded into the single input properlyMounted.
-/

namespace CaliforniaLaw.VEH.S23123_5

/-- Facts about a driver's use of a wireless device (VEH 23123.5). -/
structure Case where
  /-- The person was driving a motor vehicle (P01). -/
  driving : Bool := true
  /-- The device is a handheld wireless telephone or an electronic wireless communications device (including a broadband personal communication device, handheld device or laptop with mobile data access, or pager) (P01, P08). -/
  isCoveredDevice : Bool := true
  /-- The driver was holding and operating the device (P01). -/
  holdingAndOperating : Bool := false
  /-- The device is specifically designed and configured to allow voice-operated and hands-free operation (P01). -/
  designedHandsFree : Bool := false
  /-- The driver was in fact using it in a voice-operated, hands-free manner while driving (P01). -/
  usedHandsFree : Bool := false
  /-- The device is a manufacturer-installed system embedded in the vehicle (P02). -/
  manufacturerInstalledEmbedded : Bool := false
  /-- The device is mounted on the windshield the way a portable GPS may be mounted under Section 26708(b)(12), or mounted on or affixed to the dashboard or center console in a way that does not hinder the driver's view of the road (P04). -/
  properlyMounted : Bool := false
  /-- The driver's hand was used only to activate or deactivate a feature or function with a single swipe or tap of a finger (P05). -/
  singleSwipeOrTapOnly : Bool := false
  /-- The person is an emergency services professional using the device while operating an authorized emergency vehicle (Section 165) in the course and scope of duties (P07). -/
  emergencyProfessionalOnDuty : Bool := false
  /-- Number of prior violations of this section by the driver (P06). -/
  priorViolations : Nat := 0
  deriving DecidableEq, Repr

/-
(a) "A person shall not drive a motor vehicle while holding and operating a handheld wireless
telephone or an electronic wireless communications device unless the wireless telephone or
electronic wireless communications device is specifically designed and configured to allow
voice-operated and hands-free operation, and it is used in that manner while driving."
(b) "This section shall not apply to manufacturer-installed systems that are embedded in the vehicle."
(c) "... may be operated in a manner requiring the use of the driver's hand ... only if both of the
following conditions are satisfied: (1) [mounted properly] (2) [single swipe or tap]."
(e) "This section does not apply to an emergency services professional using an electronic wireless
communications device while operating an authorized emergency vehicle ... in the course and scope of his or her duties."
In (a) the "unless" needs both "designed" AND "used in that manner".
-/
/-- True if the driver violated this section (P01-P05, P07): driving while holding and operating a covered device, unless used hands-free as designed, or embedded manufacturer system, or properly mounted with only single swipe or tap use, or the emergency exception applies. -/
def isViolation (c : Case) : Bool :=
  c.driving && c.isCoveredDevice && c.holdingAndOperating
    && !(c.designedHandsFree && c.usedHandsFree)
    && !c.manufacturerInstalledEmbedded
    && !(c.properlyMounted && c.singleSwipeOrTapOnly)
    && !c.emergencyProfessionalOnDuty

/-
(d) "... an infraction punishable by a base fine of twenty dollars ($20) for a first offense and
fifty dollars ($50) for each subsequent offense."
-/
/-- Base fine in cents for the violation: 2000 for a first offense, 5000 for each subsequent offense (P06); 0 if there is no violation. Does NOT cover penalty assessments or other add-ons. -/
def baseFineCents (c : Case) : Nat :=
  if isViolation c then (if c.priorViolations = 0 then 2000 else 5000) else 0

def holding : Case := { holdingAndOperating := true }

#guard isViolation holding
#guard !isViolation {}
#guard !isViolation { holding with driving := false }
#guard !isViolation { holding with isCoveredDevice := false }
#guard !isViolation { holding with designedHandsFree := true, usedHandsFree := true }
#guard isViolation { holding with designedHandsFree := true, usedHandsFree := false }
#guard isViolation { holding with designedHandsFree := false, usedHandsFree := true }
#guard !isViolation { holding with manufacturerInstalledEmbedded := true }
#guard !isViolation { holding with properlyMounted := true, singleSwipeOrTapOnly := true }
#guard isViolation { holding with properlyMounted := true, singleSwipeOrTapOnly := false }
#guard isViolation { holding with properlyMounted := false, singleSwipeOrTapOnly := true }
#guard !isViolation { holding with emergencyProfessionalOnDuty := true }
#guard baseFineCents holding == 2000
#guard baseFineCents { holding with priorViolations := 1 } == 5000
#guard baseFineCents { holding with priorViolations := 4 } == 5000
#guard baseFineCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- holding and operating phone (P01): basic prohibition
#guard (isViolation {holdingAndOperating := true} == true)

-- not holding (P01): not holding and operating
#guard (isViolation {} == false)

-- not driving (P01): only while driving
#guard (isViolation {holdingAndOperating := true, driving := false} == false)

-- not a covered device (P01 P08): only covered devices
#guard (isViolation {holdingAndOperating := true, isCoveredDevice := false} == false)

-- designed and used hands-free (P01): hands-free exception
#guard (isViolation {holdingAndOperating := true, designedHandsFree := true, usedHandsFree := true} == false)

-- designed hands-free but not used so (P01): must be used in that manner
#guard (isViolation {holdingAndOperating := true, designedHandsFree := true} == true)

-- used hands-free but not designed (P01): must be designed and configured for hands-free
#guard (isViolation {holdingAndOperating := true, usedHandsFree := true} == true)

-- embedded manufacturer system (P02): section does not apply
#guard (isViolation {holdingAndOperating := true, manufacturerInstalledEmbedded := true} == false)

-- mounted and single tap (P03 P04 P05): both conditions met
#guard (isViolation {holdingAndOperating := true, properlyMounted := true, singleSwipeOrTapOnly := true} == false)

-- mounted but more than a tap (P03 P04 P05): both conditions needed
#guard (isViolation {holdingAndOperating := true, properlyMounted := true} == true)

-- single tap but not mounted (P03 P04 P05): both conditions needed
#guard (isViolation {holdingAndOperating := true, singleSwipeOrTapOnly := true} == true)

-- emergency professional on duty (P07): emergency exception
#guard (isViolation {holdingAndOperating := true, emergencyProfessionalOnDuty := true} == false)

-- first offense fine (P06): $20 first offense
#guard (baseFineCents {holdingAndOperating := true} == 2000)

-- second offense fine (P06): $50 subsequent
#guard (baseFineCents {holdingAndOperating := true, priorViolations := 1} == 5000)

-- fourth offense fine (P06): $50 each subsequent
#guard (baseFineCents {holdingAndOperating := true, priorViolations := 3} == 5000)

-- no violation, priors (P06): no violation
#guard (baseFineCents {priorViolations := 2} == 0)

-- emergency exception, no fine (P06 P07): no violation
#guard (baseFineCents {holdingAndOperating := true, emergencyProfessionalOnDuty := true, priorViolations := 1} == 0)

end CaliforniaLaw.VEH.S23123_5

/-!
# Vehicle Code § 21367

Status: **passed**

## The law

Stats. 1986, Ch. 748, Sec. 2. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** (a) As provided in Section 125 of the Streets and Highways Code and in Section 21100 of this code, respectively, the duly authorized representative of the Department of Transportation or local authorities, with respect to highways under their respective jurisdictions, including, but not limited to, persons contracting to perform construction, maintenance, or repair of a highway, may, with the approval of the department or local authority, as the case may be, and while engaged in the performance of that work, restrict the use of, and regulate the movement of traffic through or around, the affected area whenever the traffic would endanger
the safety of workers or the work would interfere with or endanger the movement of traffic through the area.

**P02** Traffic may be regulated by warning signs, lights, appropriate control devices, or by a person or persons controlling and directing the flow of traffic.

**P03** (b) It is unlawful to disobey the instructions of a person controlling and directing traffic pursuant to subdivision (a).

**P04** (c) It is unlawful to fail to comply with the directions of warning signs, lights, or other control devices provided for the regulation of traffic pursuant to subdivision (a).
-/

/-!
## Choices made where the text is open

- Does a road user's duty in (b)/(c) depend on the restriction being validly made under (a) (authorized, approved, in work, with a safety or interference reason)? I read "pursuant to subdivision (a)" as requiring all of those.
-/

/-!
## Points a checker marked as unclear or missing

- the code makes the 'whenever traffic would endanger ... or work would interfere' condition a requirement for (b)/(c) liability. That is a fair reading of 'pursuant to subdivision (a)'.
-/

namespace CaliforniaLaw.VEH.S21367

/-- Who is giving the traffic direction (P01, P02). -/
inductive Source where
  /-- A person controlling and directing the flow of traffic. -/
  | person
  /-- A warning sign, light, or other control device. -/
  | deviceOrSign
  deriving DecidableEq, Repr

/-- One road-work traffic restriction and one road user's conduct (VEH 21367). -/
structure Case where
  /-- P01(a): the one restricting traffic is a duly authorized representative of the Department of Transportation or local authority (including a contractor) for a highway under its jurisdiction. -/
  authorizedRepresentative : Bool := false
  /-- P01(a): the department or local authority approved the restriction. -/
  approved : Bool := false
  /-- P01(a): the representative is engaged in construction, maintenance or repair work at the time. -/
  engagedInWork : Bool := false
  /-- P01(a): traffic would endanger workers' safety, or the work would interfere with or endanger traffic movement. -/
  safetyOrInterferenceReason : Bool := false
  /-- P01-P02: whether the direction came from a person or from a sign/light/device. -/
  source : Source := Source.person
  /-- P03, P04: the road user disobeyed the person's instructions, or failed to comply with the sign/light/device directions (as per `source`). -/
  roadUserDisobeyed : Bool := false
  deriving DecidableEq, Repr

/-- Answer (1 = the road user's disobedience is unlawful under P03/P04, 0 = not). Does NOT cover penalty. -/
-- (a) "...the duly authorized representative of the Department of Transportation or local authorities
-- ... may, with the approval of the department or local authority ... and while engaged in the
-- performance of that work, restrict the use of, and regulate the movement of traffic ..."
-- (b) "It is unlawful to disobey the instructions of a person controlling and directing traffic
-- pursuant to subdivision (a)."
-- (c) "It is unlawful to fail to comply with the directions of warning signs, lights, or other control
-- devices provided for the regulation of traffic pursuant to subdivision (a)."
-- "Traffic may be regulated by warning signs, lights, appropriate control devices, or by a person..."
-- Both sources lead to the same result, so the match below only documents that each is covered.
def disobedienceUnlawful (c : Case) : Nat :=
  let underSubdivisionA :=
    c.authorizedRepresentative && c.approved && c.engagedInWork && c.safetyOrInterferenceReason
  let covered :=
    match c.source with
    | Source.person => true
    | Source.deviceOrSign => true
  if underSubdivisionA && covered && c.roadUserDisobeyed then 1 else 0

#guard disobedienceUnlawful {} == 0
#guard disobedienceUnlawful { authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true, roadUserDisobeyed := true } == 1
#guard disobedienceUnlawful { authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true, roadUserDisobeyed := true, source := Source.deviceOrSign } == 1
#guard disobedienceUnlawful { authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true } == 0
#guard disobedienceUnlawful { approved := true, engagedInWork := true, safetyOrInterferenceReason := true, roadUserDisobeyed := true } == 0
#guard disobedienceUnlawful { authorizedRepresentative := true, engagedInWork := true, safetyOrInterferenceReason := true, roadUserDisobeyed := true } == 0
#guard disobedienceUnlawful { authorizedRepresentative := true, approved := true, safetyOrInterferenceReason := true, roadUserDisobeyed := true } == 0
#guard disobedienceUnlawful { authorizedRepresentative := true, approved := true, engagedInWork := true, roadUserDisobeyed := true } == 0
#guard disobedienceUnlawful { authorizedRepresentative := true, approved := true, engagedInWork := true, roadUserDisobeyed := true, source := Source.deviceOrSign } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- person directing, disobeyed (P01 P02 P03): disobeying person directing traffic under (a)
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.person, roadUserDisobeyed := true} == 1)

-- sign or device, not complied (P01 P02 P04): failing to comply with signs/devices under (a)
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.deviceOrSign, roadUserDisobeyed := true} == 1)

-- person, obeyed (P03): no disobedience
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.person} == 0)

-- device, complied (P04): no failure to comply
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.deviceOrSign} == 0)

-- not authorized representative (P01 P03): not pursuant to subdivision (a)
#guard (disobedienceUnlawful {approved := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.person, roadUserDisobeyed := true} == 0)

-- not approved (P01 P03): needs approval of department or local authority
#guard (disobedienceUnlawful {authorizedRepresentative := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.person, roadUserDisobeyed := true} == 0)

-- not engaged in work (P01 P03): while engaged in the performance of that work
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, safetyOrInterferenceReason := true, source := Source.person, roadUserDisobeyed := true} == 0)

-- no safety or interference reason (P01 P03): restriction only whenever danger or interference
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, engagedInWork := true, source := Source.person, roadUserDisobeyed := true} == 0)

-- device, not approved (P01 P04): not pursuant to (a)
#guard (disobedienceUnlawful {authorizedRepresentative := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.deviceOrSign, roadUserDisobeyed := true} == 0)

-- device, not engaged (P01 P04): not pursuant to (a)
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, safetyOrInterferenceReason := true, source := Source.deviceOrSign, roadUserDisobeyed := true} == 0)

-- device, no reason (P01 P04): not pursuant to (a)
#guard (disobedienceUnlawful {authorizedRepresentative := true, approved := true, engagedInWork := true, source := Source.deviceOrSign, roadUserDisobeyed := true} == 0)

-- device, not authorized (P01 P04): not pursuant to (a)
#guard (disobedienceUnlawful {approved := true, engagedInWork := true, safetyOrInterferenceReason := true, source := Source.deviceOrSign, roadUserDisobeyed := true} == 0)

-- nothing (P03 P04): nothing met
#guard (disobedienceUnlawful {} == 0)

end CaliforniaLaw.VEH.S21367

/-!
# Vehicle Code § 22651.4

Status: **passed**

## The law

Stats. 2006, Ch. 288, Sec. 6 (AB 3011, 2005-06 session). In force from 2007-01-01.

**P01** (a) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may impound a vehicle and its cargo pursuant to Section 34517.

**P02** (b) A member of the department may impound a vehicle and its cargo pursuant to Section 34518.

**P03** (c) A member of the department may store or impound a vehicle upon determination that the registrant of the vehicle or the driver of the
vehicle has failed to pay registration, regulatory, fuel permit, or other fees, or has an outstanding warrant in a county in the state.

**P04** The impoundment charges are the responsibility of the owner of the vehicle.

**P05** The stored or impounded vehicle shall be released upon payment of those fees or fines or the posting of bail.

**P06** The driver or owner of the vehicle may request a hearing to determine the validity of the seizure.
-/

/-!
## Choices made where the text is open

- P05 "payment of those fees or fines or the posting of bail": if the vehicle was held for both unpaid fees and a warrant, is payment of fees alone enough to release? I used the single header flag as given.
- A person who is both a peace officer and a department member: I let each capacity use only its own path.
- The header has no fact for who is the owner or whether a hearing was requested; P04 and P06 are not modelled.
- An actor who is both a peace officer and a department member: the flags overlap and the section does not say whether a department member is a peace officer for (a).
-/

/-!
## Points a checker marked as unclear or missing

- mustRelease applies to vehicles held under subdivision (c), and its doc says so. P05's 'those fees or fines' ties the release rule to (c).
- Who pays impoundment charges (owner, P04) and the hearing right (P06) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22651_4

/-- Facts about a vehicle impound under this section. -/
structure Case where
  /-- The person acting is a peace officer as defined in Penal Code ch. 4.5 (P01). -/
  actorIsPeaceOfficer : Bool := false
  /-- The person acting is a member of the department (P02, P03). -/
  actorIsDepartmentMember : Bool := false
  /-- The impound is made under Section 34517 (P01). -/
  underSection34517 : Bool := false
  /-- The impound is made under Section 34518 (P02). -/
  underSection34518 : Bool := false
  /-- The registrant or driver has failed to pay registration, regulatory, fuel permit, or other fees (P03). -/
  unpaidFees : Bool := false
  /-- The registrant or driver has an outstanding warrant in a county in the state (P03). -/
  outstandingWarrant : Bool := false
  /-- The fees or fines have been paid, or bail has been posted (P05). -/
  feesPaidOrBailPosted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the actor is authorized by this section to impound (or, for (c), store or impound) the vehicle: peace officer under 34517, department member under 34518, or department member under (c) with unpaid fees or an outstanding warrant. Does not cover hearing rights or who bears charges. -/
/- "A peace officer ... may impound a vehicle and its cargo pursuant to Section 34517."
   "A member of the department may impound a vehicle and its cargo pursuant to Section 34518."
   "A member of the department may store or impound a vehicle upon determination that the
   registrant of the vehicle or the driver of the vehicle has failed to pay registration,
   regulatory, fuel permit, or other fees, or has an outstanding warrant in a county in the state." -/
def mayImpound (c : Case) : Bool :=
  (c.actorIsPeaceOfficer && c.underSection34517)
  || (c.actorIsDepartmentMember && c.underSection34518)
  || (c.actorIsDepartmentMember && (c.unpaidFees || c.outstandingWarrant))

/-- Whether a vehicle held under subdivision (c) must be released (true when fees or fines are paid or bail posted; P05). Does not cover impounds under 34517 or 34518. -/
/- "The stored or impounded vehicle shall be released upon payment of those fees or fines or the
   posting of bail." -/
def mustRelease (c : Case) : Bool := c.feesPaidOrBailPosted

-- Tests
#guard mayImpound { actorIsPeaceOfficer := true, underSection34517 := true } == true
#guard mayImpound { actorIsPeaceOfficer := true, underSection34517 := false } == false
#guard mayImpound { actorIsPeaceOfficer := false, underSection34517 := true } == false
#guard mayImpound { actorIsDepartmentMember := true, underSection34518 := true } == true
#guard mayImpound { actorIsDepartmentMember := true, underSection34518 := false } == false
#guard mayImpound { actorIsPeaceOfficer := true, underSection34518 := true } == false
#guard mayImpound { actorIsDepartmentMember := true, unpaidFees := true } == true
#guard mayImpound { actorIsDepartmentMember := true, outstandingWarrant := true } == true
#guard mayImpound { actorIsDepartmentMember := true } == false
#guard mayImpound { actorIsPeaceOfficer := true, unpaidFees := true } == false
#guard mustRelease { feesPaidOrBailPosted := true } == true
#guard mustRelease {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- peace officer under 34517 (P01): subdivision (a)
#guard (mayImpound {actorIsPeaceOfficer := true, underSection34517 := true} == true)

-- peace officer under 34518 only (P01 P02): 34518 is for department members
#guard (mayImpound {actorIsPeaceOfficer := true, underSection34518 := true} == false)

-- department member under 34518 (P02): subdivision (b)
#guard (mayImpound {actorIsDepartmentMember := true, underSection34518 := true} == true)

-- department member unpaid fees (P03): subdivision (c) fees
#guard (mayImpound {actorIsDepartmentMember := true, unpaidFees := true} == true)

-- department member warrant (P03): subdivision (c) warrant
#guard (mayImpound {actorIsDepartmentMember := true, outstandingWarrant := true} == true)

-- department member no grounds (P03): no fees, warrant or section
#guard (mayImpound {actorIsDepartmentMember := true} == false)

-- peace officer unpaid fees (P03): (c) is for department members
#guard (mayImpound {actorIsPeaceOfficer := true, unpaidFees := true, outstandingWarrant := true} == false)

-- no actor (P01 P02 P03): no authorized actor
#guard (mayImpound {underSection34517 := true, underSection34518 := true, unpaidFees := true} == false)

-- release after payment (P05): released upon payment or bail
#guard (mustRelease {actorIsDepartmentMember := true, unpaidFees := true, feesPaidOrBailPosted := true} == true)

-- no release without payment (P05): nothing paid
#guard (mustRelease {actorIsDepartmentMember := true, unpaidFees := true, feesPaidOrBailPosted := false} == false)

-- warrant, bail posted (P05): posting of bail
#guard (mustRelease {actorIsDepartmentMember := true, outstandingWarrant := true, feesPaidOrBailPosted := true} == true)

-- warrant, no bail (P05): no bail posted
#guard (mustRelease {actorIsDepartmentMember := true, outstandingWarrant := true} == false)

end CaliforniaLaw.VEH.S22651_4

/-!
# Code of Civil Procedure § 116.340

Status: **passed**

## The law

Stats. 2005, Ch. 706, Sec. 5 (AB 1742, 2005-06 session). In force from 2006-01-01.

**P01** (a) Service of the claim and order on the defendant may be made by any one of the following methods:

**P02** (1) The clerk may cause a copy of the claim and order to be mailed to the defendant by any form of mail providing for a return receipt.

**P03** (2) The plaintiff may cause a copy of the claim and order to be delivered to the defendant in person.

**P04** (3) The
plaintiff may cause service of a copy of the claim and order to be made by substituted service as provided in subdivision (a) or (b) of Section 415.20 without the need to attempt personal service on the defendant.

**P05** For these purposes, substituted service as provided in subdivision (b) of Section 415.20 may be made at the office of the sheriff or marshal who shall deliver a copy of the claim and order to any person authorized by the defendant to receive service, as provided in Section 416.90, who is at least 18 years of age, and thereafter mailing a copy of the claim and order to the defendant’s usual mailing address.

**P06** (4) The clerk may cause a copy of the claim to be mailed, the order to be issued, and a copy of the order to be mailed as provided in subdivision (b) of Section 116.330.

**P07** (b) Service of the claim and order on the defendant shall be completed at least 15 days before the
hearing date if the defendant resides within the county in which the action is filed, or at least 20 days before the hearing date if the defendant resides outside the county in which the action is filed.

**P08** (c) Proof of service of the claim and order shall be filed with the small claims court at least five days before the hearing.

**P09** (d) Service by the methods described in subdivision (a) shall be deemed complete on the date that the defendant signs the mail return receipt, on the date of the personal service, as provided in Section 415.20, or as established by other competent evidence, whichever applies to the method of service used.

**P10** (e) Service shall be made within this state, except as provided in subdivisions (f) and (g).

**P11** (f) The owner of record of real
property in California who resides in another state and who has no lawfully designated agent in California for service of process may be served by any of the methods described in this section if the claim relates to that property.

**P12** (g) A nonresident owner or operator of a motor vehicle involved in an accident within this state may be served pursuant to the provisions on constructive service in Sections 17450 to 17461, inclusive, of the Vehicle Code without regard to whether the defendant was a nonresident at the time of the accident or when the claim was filed.

**P13** Service shall be made by serving both the Director of the California Department of Motor Vehicles and the defendant, and may be made by any of the methods authorized by this chapter or by registered mail as authorized by Section 17454 or 17455 of the Vehicle Code.

**P14** (h) If an action is filed against a principal and his or her
guaranty or surety pursuant to a guarantor or suretyship agreement, a reasonable attempt shall be made to complete service on the principal.

**P15** If service is not completed on the principal, the action shall be transferred to the court of appropriate jurisdiction.
-/

/-!
## Choices made where the text is open

- P09: Completion of service may be shown by "other competent evidence"; left to the court, not modelled.
- Header has no fact for which service method was used, so the method lists (P02-P06) and the proof-of-service deadline (P08) are not modelled.
- P13: I read the motorist exception as allowed only when both the DMV Director and the defendant were served (servedDMVAndDefendant).
- P11: the header has no fact for whether the defendant has a designated California agent beyond the owner flag; I treat nonresidentRealPropertyOwner as already including that.
-/

namespace CaliforniaLaw.CCP.S116_340

/-- Facts about service of a small claims claim and order (CCP 116.340). -/
structure Case where
  /-- True if the defendant resides within the county in which the action is filed (P07). -/
  defendantInCounty : Bool := true
  /-- True if service is made within California (P10). -/
  serviceInState : Bool := true
  /-- True if the defendant is the owner of record of California real property, resides in another state, and has no lawfully designated California agent (P11). -/
  nonresidentRealPropertyOwner : Bool := false
  /-- True if the claim relates to that property (P11). -/
  claimRelatesToProperty : Bool := false
  /-- True if the defendant is a nonresident owner or operator of a motor vehicle involved in an accident in California (P12). -/
  nonresidentMotorist : Bool := false
  /-- True if both the DMV Director and the defendant were served as P13 requires. -/
  servedDMVAndDefendant : Bool := false
  deriving DecidableEq, Repr

/-- Minimum days before the hearing by which service must be completed: 15 if defendant resides in the county, else 20 (P07). Does NOT cover proof-of-service timing. -/
-- "Service of the claim and order on the defendant shall be completed at least 15 days before the
-- hearing date if the defendant resides within the county in which the action is filed, or at least 20 days
-- before the hearing date if the defendant resides outside the county"
def serviceDaysBeforeHearing (c : Case) : Nat :=
  if c.defendantInCounty then 15 else 20

/-- True if service at the described place is permitted: in state, or out of state under the P11 owner exception or the P12-P13 motorist exception. -/
-- "(e) Service shall be made within this state, except as provided in subdivisions (f) and (g)."
-- (f) nonresident owner of record may be served if the claim relates to that property.
-- (g)/P13 "Service shall be made by serving both the Director ... and the defendant".
def serviceLocationAllowed (c : Case) : Bool :=
  c.serviceInState
    || (c.nonresidentRealPropertyOwner && c.claimRelatesToProperty)
    || (c.nonresidentMotorist && c.servedDMVAndDefendant)

#guard serviceDaysBeforeHearing {} = 15
#guard serviceDaysBeforeHearing { defendantInCounty := false } = 20
#guard serviceLocationAllowed {} = true
#guard serviceLocationAllowed { serviceInState := false } = false
#guard serviceLocationAllowed { serviceInState := false, nonresidentRealPropertyOwner := true } = false
#guard serviceLocationAllowed { serviceInState := false, nonresidentRealPropertyOwner := true, claimRelatesToProperty := true } = true
#guard serviceLocationAllowed { serviceInState := false, claimRelatesToProperty := true } = false
#guard serviceLocationAllowed { serviceInState := false, nonresidentMotorist := true } = false
#guard serviceLocationAllowed { serviceInState := false, nonresidentMotorist := true, servedDMVAndDefendant := true } = true
#guard serviceLocationAllowed { serviceInState := false, servedDMVAndDefendant := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defendant in county (P07): 15 days if within county
#guard (serviceDaysBeforeHearing {defendantInCounty := true} == 15)

-- defendant outside county (P07): 20 days if outside county
#guard (serviceDaysBeforeHearing {defendantInCounty := false} == 20)

-- defaults days (P07): default resides in county
#guard (serviceDaysBeforeHearing {} == 15)

-- outside county, served out of state as owner (P07 P11): resides outside county
#guard (serviceDaysBeforeHearing {defendantInCounty := false, serviceInState := false, nonresidentRealPropertyOwner := true, claimRelatesToProperty := true} == 20)

-- in-state service (P10): service within state
#guard (serviceLocationAllowed {} == true)

-- out of state, no exception (P10): must be within state
#guard (serviceLocationAllowed {serviceInState := false} == false)

-- out of state, owner, claim on property (P10 P11): P11 exception
#guard (serviceLocationAllowed {serviceInState := false, nonresidentRealPropertyOwner := true, claimRelatesToProperty := true} == true)

-- out of state, owner, claim not on property (P10 P11): claim must relate to the property
#guard (serviceLocationAllowed {serviceInState := false, nonresidentRealPropertyOwner := true, claimRelatesToProperty := false} == false)

-- out of state, claim on property, not qualifying owner (P10 P11): must be nonresident owner without agent
#guard (serviceLocationAllowed {serviceInState := false, nonresidentRealPropertyOwner := false, claimRelatesToProperty := true} == false)

-- out of state, motorist, DMV and defendant served (P10 P12 P13): P12 exception with P13 service
#guard (serviceLocationAllowed {serviceInState := false, nonresidentMotorist := true, servedDMVAndDefendant := true} == true)

-- out of state, motorist, not both served (P12 P13): must serve both DMV director and defendant
#guard (serviceLocationAllowed {serviceInState := false, nonresidentMotorist := true, servedDMVAndDefendant := false} == false)

-- out of state, both served but not motorist (P10 P12): not a nonresident motorist
#guard (serviceLocationAllowed {serviceInState := false, nonresidentMotorist := false, servedDMVAndDefendant := true} == false)

-- in state, out-of-county defendant (P10): in-state service allowed
#guard (serviceLocationAllowed {defendantInCounty := false, serviceInState := true} == true)

end CaliforniaLaw.CCP.S116_340

/-!
# Vehicle Code § 23518.5

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** The county, a court, any facility visited pursuant to the program, the agents, employees, or independent contractors of the court, county, or facility visited pursuant to the program, and any person supervising a probationer during the visitation, is not liable for any civil damages resulting from injury to the probationer, or civil damages caused by the probationer, during, or from any activities relating to, the visitation, except for willful or grossly negligent acts intended to, or reasonably
expected to result in, that injury or damage and except for workers’ compensation for the probationer as prescribed by law if the probationer performs community service at the facility as an additional term or condition of probation.
-/

/-!
## Choices made where the text is open

- P01: Does "intended to, or reasonably expected to result in, that injury or damage" qualify only "grossly negligent" or both "willful" and "grossly negligent"? The header uses one combined flag, so it is read as both.
- P01: "The program" is not defined in this section; the header's party and visitation flags are taken as given.
- P01: Workers' compensation claim without community service at the facility is treated as still covered by the immunity, since the exception is conditioned on community service.
-/

namespace CaliforniaLaw.VEH.S23518_5

/-- Who is being sued over a probationer's visitation (P01). -/
inductive Party where
  /-- The county, a court, a facility visited, their agents, employees or independent contractors, or a person supervising the probationer during the visit. -/
  | protectedParty
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about civil liability related to a probationer's visitation (VEH 23518.5). -/
structure Case where
  /-- Who is the defendant. -/
  party : Party := Party.protectedParty
  /-- True if the damages result from injury to the probationer or damages caused by the probationer, during or from activities relating to the visitation (P01). -/
  arisesFromVisitation : Bool := false
  /-- True if the act was willful or grossly negligent and intended to, or reasonably expected to, result in the injury or damage (P01). -/
  willfulOrGrosslyNegligent : Bool := false
  /-- True if the claim is for workers' compensation for the probationer as prescribed by law (P01). -/
  isWorkersCompClaim : Bool := false
  /-- True if the probationer performs community service at the facility as an additional term or condition of probation (P01). -/
  communityServiceAtFacility : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendant is immune from civil damages for the claim (P01). False if the exceptions apply (willful/grossly negligent act, or workers' compensation where the probationer does community service at the facility). Does NOT cover amounts. -/
-- "is not liable for any civil damages resulting from injury to the probationer, or civil damages
--  caused by the probationer, during, or from any activities relating to, the visitation, except
--  for willful or grossly negligent acts intended to, or reasonably expected to result in, that
--  injury or damage and except for workers' compensation for the probationer as prescribed by law
--  if the probationer performs community service at the facility as an additional term or
--  condition of probation."
-- Two separate exceptions. The community-service condition attaches only to the workers' comp one.
def immuneFromCivilDamages (c : Case) : Bool :=
  decide (c.party = Party.protectedParty) && c.arisesFromVisitation
    && !c.willfulOrGrosslyNegligent
    && !(c.isWorkersCompClaim && c.communityServiceAtFacility)

#guard immuneFromCivilDamages { arisesFromVisitation := true }
#guard !immuneFromCivilDamages {}
#guard !immuneFromCivilDamages { arisesFromVisitation := true, party := Party.other }
#guard !immuneFromCivilDamages { arisesFromVisitation := true, willfulOrGrosslyNegligent := true }
#guard !immuneFromCivilDamages { arisesFromVisitation := true, isWorkersCompClaim := true, communityServiceAtFacility := true }
#guard immuneFromCivilDamages { arisesFromVisitation := true, isWorkersCompClaim := true }
#guard immuneFromCivilDamages { arisesFromVisitation := true, communityServiceAtFacility := true }
#guard !immuneFromCivilDamages { arisesFromVisitation := true, willfulOrGrosslyNegligent := true, isWorkersCompClaim := true, communityServiceAtFacility := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary visitation injury (P01): not liable for civil damages
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := true } == true)

-- willful or grossly negligent (P01): willful/gross exception
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := true, willfulOrGrosslyNegligent := true } == false)

-- other party (P01): not a listed protected party
#guard (immuneFromCivilDamages { party := Party.other, arisesFromVisitation := true } == false)

-- not from visitation (P01): immunity covers visitation damages only
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := false } == false)

-- workers comp with community service (P01): workers' comp exception
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := true, isWorkersCompClaim := true, communityServiceAtFacility := true } == false)

-- workers comp without community service (P01): exception requires community service at the facility
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := true, isWorkersCompClaim := true, communityServiceAtFacility := false } == true)

-- community service but not workers comp (P01): exception only for workers' comp claims
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := true, isWorkersCompClaim := false, communityServiceAtFacility := true } == true)

-- willful and workers comp (P01): both exceptions
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := true, willfulOrGrosslyNegligent := true, isWorkersCompClaim := true, communityServiceAtFacility := true } == false)

-- other party not from visitation (P01): neither condition
#guard (immuneFromCivilDamages { party := Party.other } == false)

-- willful not from visitation (P01): no immunity
#guard (immuneFromCivilDamages { party := Party.protectedParty, arisesFromVisitation := false, willfulOrGrosslyNegligent := true } == false)

-- other party, workers comp no service (P01): not protected
#guard (immuneFromCivilDamages { party := Party.other, arisesFromVisitation := true, isWorkersCompClaim := true } == false)

-- defaults (P01): default does not arise from visitation
#guard (immuneFromCivilDamages {} == false)

end CaliforniaLaw.VEH.S23518_5

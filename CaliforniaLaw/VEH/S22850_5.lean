/-!
# Vehicle Code § 22850.5

Status: **passed**

## The law

Stats. 2015, Ch. 740, Sec. 17 (AB 281, 2015-16 session). In force from 2016-01-01.

**P01** (a) A city, county, or city and county, or a state agency may adopt a regulation, ordinance, or resolution establishing procedures for the release of properly impounded vehicles to the registered owner or the agent of the registered owner and for the imposition of a charge equal to its administrative costs relating to the removal, impound, storage, or release of the vehicles to the registered owner or to the agent of the registered owner.

**P02** Those administrative costs may be waived by the local or state authority upon verifiable proof that the vehicle was reported stolen at the time the vehicle was removed.

**P03** (b) The following apply to any charges
imposed for administrative costs pursuant to subdivision (a):

**P04** (1) The charges shall only be imposed on the registered owner or the agents of that owner and shall not include any vehicle towed under an abatement program or sold at a lien sale pursuant to Sections 3068.1 to 3074, inclusive, of, and Section 22851 of, the Civil Code unless the sale is sufficient in amount to pay the lienholder’s total charges and proper administrative costs.

**P05** (2) Any charges shall be collected by the local or state authority only from the registered owner or an agent of the registered owner.

**P06** (3) The charges shall be in addition to any other charges authorized or imposed pursuant to this code.

**P07** (4) No charge may be imposed for any hearing or appeal relating to the removal, impound, storage, or release of a vehicle unless that hearing or appeal was requested in writing by the registered or legal owner of the vehicle or an agent of that registered or legal owner.

**P08** In addition, the charge may be imposed only upon the person requesting that hearing or appeal.

**P09** No administrative costs authorized under subdivision (a) shall be charged to the legal owner who redeems the vehicle unless the legal owner voluntarily requests a poststorage hearing.

**P10** No city, county, city and county, or state agency shall require a legal owner or a legal owner’s agent to request a poststorage hearing as a requirement for release of the vehicle to the legal owner or the legal owner’s agent.

**P11** The impounding agency, or any person acting on behalf of the agency, shall not
require the legal owner or the legal owner’s agent to produce any documents other than those specified in paragraph (3) of subdivision (f) of Section 14602.6 or paragraph (3) of subdivision (e) of Section 14602.7.

**P12** The impounding agency, or any person acting on behalf of the agency, shall not require any documents to be notarized.
-/

/-!
## Choices made where the text is open

- P04: "unless the sale is sufficient" — I read it as attaching only to the lien-sale exclusion, so abatement-towed vehicles are never charged. Does it also reach abatement tows?
- P04: the header treats a legal owner as not chargeable for administrative costs. P09 implies a legal owner who voluntarily requests a poststorage hearing could be charged administrative costs. I followed the header, so P09 changes nothing in the cap.
- P07/P08: I require the charged person (payer) to be the requester, who must be a registered or legal owner or their agent. Should the hearing charge also depend on any other fact?
- P01/P07: I require procedureAdopted and properlyImpounded for hearing charges too, since P03 ties them to subdivision (a).
- P02: waiver needs both the proof and the authority's choice to waive. "May be waived" is permissive, so without the choice the cost stays chargeable.
- Missing facts: the header has no flags for P10 (requiring a legal owner to request a hearing for release), P11 (documents required) or P12 (notarization), so those are not modelled.
- "Legal owner" versus "registered owner" when one person is both is not covered by the header.
- Whether the lien-sale "unless the sale is sufficient" clause also rescues an abatement-towed vehicle.
- Whether an improperly impounded vehicle (properlyImpounded false) yields a 0 administrative charge.
- Whether waiver without verifiable proof of theft has any effect (header says only possible with proof, but the section does not forbid waiver otherwise).
- Whether hearing charges depend on procedureAdopted, abatement, or lien-sale status.
-/

/-!
## Points a checker marked as unclear or missing

- in P04 the code attaches the 'unless the sale is sufficient' exception only to lien sales, so abatement tows are always excluded. Attaching it to both is grammatically possible, but the code's reading is fair.
- P09 ('No administrative costs ... to the legal owner who redeems ... unless the legal owner voluntarily requests a poststorage hearing') suggests a legal owner can be charged after a voluntary request. P04 and P05 say charges go only to the registered owner or agent. The code follows P04/P05 and never charges a legal owner administrative costs.
- P10 to P12 (no required poststorage hearing, limits on documents, no notarization) are prohibitions on the agency and are not modelled. P06 (charges are in addition to others) is not modelled either.
-/

namespace CaliforniaLaw.VEH.S22850_5

/-- Who a charge would be imposed on (P04, P05, P07-P09). -/
inductive Payer where
  /-- The registered owner. -/
  | registeredOwner
  /-- An agent of the registered owner. -/
  | registeredOwnerAgent
  /-- The legal owner. -/
  | legalOwner
  /-- An agent of the legal owner. -/
  | legalOwnerAgent
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one impounded vehicle and one person who might be charged. -/
structure Case where
  /-- The city, county, city and county, or state agency has adopted a regulation, ordinance or resolution establishing release procedures and the charge (P01). -/
  procedureAdopted : Bool := true
  /-- The vehicle was properly impounded (P01). -/
  properlyImpounded : Bool := true
  /-- The person the charge would be imposed on or collected from (P04, P05). -/
  payer : Payer := Payer.registeredOwner
  /-- Administrative costs relating to removal, impound, storage or release, in cents (P01). -/
  administrativeCostsCents : Nat := 0
  /-- Costs of a hearing or appeal about removal, impound, storage or release, in cents (P07). -/
  hearingCostsCents : Nat := 0
  /-- The vehicle was towed under an abatement program (P04). -/
  towedUnderAbatement : Bool := false
  /-- The vehicle was sold at a lien sale under Civil Code Sections 3068.1 to 3074 or 22851 (P04). -/
  soldAtLienSale : Bool := false
  /-- For a lien sale: the sale is sufficient in amount to pay the lienholder's total charges and proper administrative costs (P04). -/
  lienSaleSufficient : Bool := false
  /-- Verifiable proof exists that the vehicle was reported stolen at the time it was removed (P02). -/
  verifiableProofReportedStolen : Bool := false
  /-- The authority chooses to waive the administrative costs (P02). Only possible with verifiable proof of theft. -/
  authorityWaives : Bool := false
  /-- Whether a hearing or appeal was requested, and who requested it; none if no hearing or appeal (P07, P08). -/
  hearingRequester : Option Payer := none
  /-- The hearing or appeal was requested in writing (P07). -/
  hearingRequestedInWriting : Bool := false
  /-- The legal owner redeems the vehicle (P09). -/
  legalOwnerRedeems : Bool := false
  /-- The legal owner voluntarily requested a poststorage hearing (P09). -/
  legalOwnerVoluntarilyRequestedPoststorageHearing : Bool := false
  deriving DecidableEq, Repr

/-- True for the registered owner or its agent. -/
def isRegisteredSide (p : Payer) : Bool :=
  p == Payer.registeredOwner || p == Payer.registeredOwnerAgent

/-- True for the registered or legal owner or an agent of either. -/
def isOwnerSide (p : Payer) : Bool :=
  isRegisteredSide p || p == Payer.legalOwner || p == Payer.legalOwnerAgent

/-- The most, in cents, that may be charged to the payer as administrative costs for removal, impound, storage or release (P01-P06, P09). Charges go only to the registered owner or its agent, never for abatement-towed vehicles or insufficient lien sales, and are 0 if waived on proof of theft. Does not cover hearing or appeal costs, or other charges authorized elsewhere in the code (P06). A legal owner or its agent is treated as not chargeable under P04 and P05. -/
/- P01: "may adopt a regulation ... establishing procedures for the release of properly impounded vehicles ... and for the imposition of a
   charge equal to its administrative costs"  -> cap is the costs, needs procedure and proper impound.
   P02: "may be waived ... upon verifiable proof that the vehicle was reported stolen"  -> waiver needs both proof and the choice.
   P04: "shall only be imposed on the registered owner or the agents of that owner and shall not include any vehicle towed under an
   abatement program or sold at a lien sale ... unless the sale is sufficient in amount ..."  Plainest: "unless" attaches to the lien sale only;
   abatement tows are always excluded (matches the header note).
   P05: "collected ... only from the registered owner or an agent of the registered owner."
   P09: "No administrative costs ... shall be charged to the legal owner who redeems the vehicle unless the legal owner voluntarily requests
   a poststorage hearing." Per the header, a legal owner is not chargeable under P04/P05, so P09 adds nothing to the cap. -/
def maxAdministrativeChargeCents (c : Case) : Nat :=
  if c.procedureAdopted && c.properlyImpounded
      && isRegisteredSide c.payer
      && !(c.verifiableProofReportedStolen && c.authorityWaives)
      && !c.towedUnderAbatement
      && !(c.soldAtLienSale && !c.lienSaleSufficient)
  then c.administrativeCostsCents
  else 0

/-- The most, in cents, that may be charged for a hearing or appeal (P07-P09). Only if requested in writing by the registered or legal owner or its agent, and only to the person who requested it. Does not cover administrative costs. -/
/- P07: "No charge may be imposed for any hearing or appeal ... unless that hearing or appeal was requested in writing by the registered or
   legal owner of the vehicle or an agent of that registered or legal owner."
   P08: "the charge may be imposed only upon the person requesting that hearing or appeal."
   Reading: the payer must be the requester, and the requester must be one of the four owner-side persons. -/
def maxHearingChargeCents (c : Case) : Nat :=
  match c.hearingRequester with
  | none => 0
  | some r =>
    if c.procedureAdopted && c.properlyImpounded && c.hearingRequestedInWriting
        && isOwnerSide r && r == c.payer
    then c.hearingCostsCents
    else 0

#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000 } : Case) == 5000
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, payer := .registeredOwnerAgent } : Case) == 5000
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, payer := .legalOwner } : Case) == 0
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, payer := .other } : Case) == 0
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, procedureAdopted := false } : Case) == 0
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, verifiableProofReportedStolen := true, authorityWaives := true } : Case) == 0
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, verifiableProofReportedStolen := true, authorityWaives := false } : Case) == 5000
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, towedUnderAbatement := true } : Case) == 0
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, soldAtLienSale := true, lienSaleSufficient := false } : Case) == 0
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 5000, soldAtLienSale := true, lienSaleSufficient := true } : Case) == 5000
#guard maxAdministrativeChargeCents ({ administrativeCostsCents := 0 } : Case) == 0
#guard maxHearingChargeCents ({ hearingCostsCents := 3000 } : Case) == 0
#guard maxHearingChargeCents ({ hearingCostsCents := 3000, hearingRequester := some .registeredOwner, hearingRequestedInWriting := true } : Case) == 3000
#guard maxHearingChargeCents ({ hearingCostsCents := 3000, hearingRequester := some .registeredOwner, hearingRequestedInWriting := false } : Case) == 0
#guard maxHearingChargeCents ({ hearingCostsCents := 3000, hearingRequester := some .legalOwner, payer := .legalOwner, hearingRequestedInWriting := true } : Case) == 3000
#guard maxHearingChargeCents ({ hearingCostsCents := 3000, hearingRequester := some .legalOwner, payer := .registeredOwner, hearingRequestedInWriting := true } : Case) == 0
#guard maxHearingChargeCents ({ hearingCostsCents := 3000, hearingRequester := some .other, payer := .other, hearingRequestedInWriting := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registered owner charged admin costs (P01 P04 P05): charge equal to administrative costs
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwner, administrativeCostsCents := 5000} == 5000)

-- registered owner's agent charged (P01 P04 P05): agent of registered owner may be charged
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwnerAgent, administrativeCostsCents := 5000} == 5000)

-- legal owner not charged (P04 P05): only registered owner or agent
#guard (maxAdministrativeChargeCents {payer := Payer.legalOwner, administrativeCostsCents := 5000} == 0)

-- legal owner agent not charged (P04 P05): only registered owner or agent
#guard (maxAdministrativeChargeCents {payer := Payer.legalOwnerAgent, administrativeCostsCents := 5000} == 0)

-- other person not charged (P05): only registered owner or agent
#guard (maxAdministrativeChargeCents {payer := Payer.other, administrativeCostsCents := 5000} == 0)

-- legal owner redeems after voluntary poststorage hearing request (P04 P05 P09): header: legal owner treated as not chargeable under P04/P05
#guard (maxAdministrativeChargeCents {payer := Payer.legalOwner, administrativeCostsCents := 5000, legalOwnerRedeems := true, legalOwnerVoluntarilyRequestedPoststorageHearing := true} == 0)

-- abatement tow (P04): shall not include abatement vehicles
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwner, administrativeCostsCents := 5000, towedUnderAbatement := true} == 0)

-- lien sale insufficient (P04): lien sale excluded unless sufficient
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwner, administrativeCostsCents := 5000, soldAtLienSale := true, lienSaleSufficient := false} == 0)

-- lien sale sufficient (P04): unless the sale is sufficient
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwner, administrativeCostsCents := 5000, soldAtLienSale := true, lienSaleSufficient := true} == 5000)

-- waived on proof of theft (P02): costs may be waived
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwner, administrativeCostsCents := 5000, verifiableProofReportedStolen := true, authorityWaives := true} == 0)

-- proof of theft but not waived (P02): waiver is discretionary
#guard (maxAdministrativeChargeCents {payer := Payer.registeredOwner, administrativeCostsCents := 5000, verifiableProofReportedStolen := true, authorityWaives := false} == 5000)

-- no procedure adopted (P01): charge only via adopted regulation/ordinance/resolution
#guard (maxAdministrativeChargeCents {procedureAdopted := false, payer := Payer.registeredOwner, administrativeCostsCents := 5000} == 0)

-- hearing requested in writing by registered owner, charged to them (P07 P08): written request by registered owner; charged to requester
#guard (maxHearingChargeCents {payer := Payer.registeredOwner, hearingCostsCents := 3000, hearingRequester := some Payer.registeredOwner, hearingRequestedInWriting := true} == 3000)

-- hearing requested orally (P07): must be in writing
#guard (maxHearingChargeCents {payer := Payer.registeredOwner, hearingCostsCents := 3000, hearingRequester := some Payer.registeredOwner, hearingRequestedInWriting := false} == 0)

-- no hearing requested (P07): no request
#guard (maxHearingChargeCents {payer := Payer.registeredOwner, hearingCostsCents := 3000, hearingRequester := (none : Option Payer), hearingRequestedInWriting := true} == 0)

-- hearing requested by other person (P07): must be owner or agent
#guard (maxHearingChargeCents {payer := Payer.other, hearingCostsCents := 3000, hearingRequester := some Payer.other, hearingRequestedInWriting := true} == 0)

-- charge to someone other than requester (P08): only upon the person requesting
#guard (maxHearingChargeCents {payer := Payer.registeredOwner, hearingCostsCents := 3000, hearingRequester := some Payer.legalOwner, hearingRequestedInWriting := true} == 0)

-- legal owner requested in writing, charged (P07 P08): legal owner may request; charged to requester
#guard (maxHearingChargeCents {payer := Payer.legalOwner, hearingCostsCents := 3000, hearingRequester := some Payer.legalOwner, hearingRequestedInWriting := true} == 3000)

-- registered owner's agent requested in writing (P07 P08): agent of registered owner
#guard (maxHearingChargeCents {payer := Payer.registeredOwnerAgent, hearingCostsCents := 3000, hearingRequester := some Payer.registeredOwnerAgent, hearingRequestedInWriting := true} == 3000)

end CaliforniaLaw.VEH.S22850_5

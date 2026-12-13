/-!
# Commercial Code § 8107

Status: **passed**

## The law

Stats. 1998, Ch. 242, Sec. 1 (AB 1683, 1997-98 session). In force from 1999-01-01.

**P01** (a) “Appropriate person” means any of the following:

**P02** (1) With respect to an endorsement, the person specified by a security certificate or by an effective special endorsement to be entitled to the security.

**P03** (2) With respect to an instruction, the registered owner of an uncertificated security.

**P04** (3) With respect to an entitlement order, the entitlement holder.

**P05** (4) If the person designated in paragraph (1), (2), or (3) is deceased, the designated person’s successor taking under other law or the designated person’s personal representative acting for the estate of the decedent, or the beneficiary of a security, as defined in subdivision (d) of Section 5501 of the Probate Code, registered in beneficiary form, as defined in subdivision (a) of Section 5501 of the Probate Code, if the beneficiary has survived the death of the registered owner or all registered
owners.

**P06** (5) If the person designated in paragraph (1), (2), or (3) lacks capacity, the designated person’s guardian, conservator, or other similar representative who has power under other law to transfer the security or financial asset.

**P07** (b) An endorsement, instruction, or entitlement order is effective if it is made by any of the following:

**P08** (1) It is made by the appropriate person.

**P09** (2) It is made by a person who has power under the law of agency to transfer the security or financial asset on behalf of the appropriate person, including, in the case of an instruction or entitlement order, a person who has control under paragraph (2) of subdivision (c) or paragraph (2) of subdivision (d) of Section 8106.

**P10** (3) The appropriate person has ratified it or is otherwise precluded from asserting its ineffectiveness.

**P11** (c) An endorsement, instruction,
or entitlement order made by a representative is effective even if:

**P12** (1) The representative has failed to comply with a controlling instrument or with the law of the state having jurisdiction of the representative relationship, including any law requiring the representative to obtain court approval of the transaction.

**P13** (2) The representative’s action in making the endorsement, instruction, or entitlement order or using the proceeds of the transaction is otherwise a breach of duty.

**P14** (d) If a security is registered in the name of or specially endorsed to a person described as a representative, or if a securities account is maintained in the name of a person described as a representative, an endorsement, instruction, or entitlement order made by the person is effective even though the person is no longer serving in the described capacity.

**P15** (e) Effectiveness of an endorsement, instruction, or
entitlement order is determined as of the date the endorsement, instruction, or entitlement order is made, and an endorsement, instruction, or entitlement order does not become ineffective by reason of any later change of circumstances.
-/

/-!
## Choices made where the text is open

- P05/P06: I read (a)(4) and (a)(5) as adding people to the list of appropriate persons, so the designated person stays appropriate even if deceased or lacking capacity (whether such a person can really act is left to other law). Is that right, or do they replace the designated person?
- P05: the beneficiary needs only "registered in beneficiary form" and "survived all registered owners"; I do not separately require the designated-person-deceased flag.
- P11: "made by a representative" is taken to mean the madeByRepresentative fact alone makes the act effective.
- Whether the designated person (paragraphs (1)-(3)) who lacks capacity remains an "appropriate person" when making the act personally; (a) says "any of the following", so both the person and the guardian might qualify.
- Whether `madeByRepresentative` alone (without the (a)(4)/(5) facts set) should make the act effective; subdivision (c) only removes defects and does not itself create authority.
-/

/-!
## Points a checker marked as unclear or missing

- P05/P06 add successors and guardians as appropriate persons. The code keeps the designated person appropriate even when deceased or lacking capacity at the time of the act. The words of (a) do not expressly remove them, so this is a fair reading.
- madeByRepresentative alone makes the act effective. The field doc limits it to a representative already within (a)(4)/(5), so P11-P13 work only to cure noncompliance or breach. If the flag were set for a representative outside (a)(4)/(5) and outside P09, the result would be too broad. That depends on input discipline, not the logic.
- the type of act (endorsement, instruction, or entitlement order) is not a fact. P09's 8106 control inclusion applies only to instructions and entitlement orders, and is folded into madeByAgentWithPower.
-/

namespace CaliforniaLaw.COM.S8107

/-- Facts about one endorsement, instruction, or entitlement order (the "act"). -/
structure Case where
  /-- The maker is the person designated by paragraph (1), (2) or (3) of subdivision (a): for an endorsement, the person the security certificate or an effective special endorsement says is entitled to the security; for an instruction, the registered owner of the uncertificated security; for an entitlement order, the entitlement holder (P02-P04). -/
  makerIsDesignatedPerson : Bool := false
  /-- The designated person is deceased (P05). -/
  designatedPersonDeceased : Bool := false
  /-- The maker is the deceased designated person's successor taking under other law, or the personal representative acting for the estate (P05). -/
  makerIsSuccessorOrPersonalRep : Bool := false
  /-- The security is registered in beneficiary form (Probate Code 5501(a)) and the maker is its beneficiary (P05). -/
  makerIsBeneficiaryOfBeneficiaryFormSecurity : Bool := false
  /-- The beneficiary has survived the death of the registered owner or all registered owners; false while any registered owner is still alive (P05). -/
  beneficiarySurvivedAllRegisteredOwners : Bool := false
  /-- The designated person lacks capacity (P06). -/
  designatedPersonLacksCapacity : Bool := false
  /-- The maker is the incapacitated designated person's guardian, conservator, or similar representative who has power under other law to transfer the security or financial asset. Lack of required court approval or other noncompliance does not make this false; it is still true if the representative holds that power under the law (P06, P12). -/
  makerIsGuardianOrSimilarWithPower : Bool := false
  /-- The maker has power under the law of agency to transfer on behalf of the appropriate person, including a person with control under Section 8106(c)(2) or (d)(2) for an instruction or entitlement order (P09). -/
  madeByAgentWithPower : Bool := false
  /-- The appropriate person has ratified the act or is otherwise precluded from asserting its ineffectiveness (P10). -/
  ratifiedOrPrecluded : Bool := false
  /-- The maker is a representative who is otherwise within (a)(4) or (5) (successor, personal representative, surviving beneficiary, guardian or conservator), whether or not the representative failed to follow a controlling instrument or law (including court approval) or breached a duty (P11-P13). -/
  madeByRepresentative : Bool := false
  /-- The security is registered in the name of, or specially endorsed to, a person described as a representative, or the securities account is maintained in such a name, and the maker is that person, even if no longer serving in that capacity (P14). -/
  madeByNamedRepresentativeNoLongerServing : Bool := false
  deriving DecidableEq, Repr

/-- Whether the endorsement, instruction, or entitlement order is effective (P07-P15), judged as of the date it was made; later changes of circumstances do not matter. Does NOT cover liability for breach of duty. -/
-- (a) "Appropriate person" means: (1)-(3) the designated person; (4) "If the person designated ... is
--     deceased, the designated person's successor taking under other law or the designated person's
--     personal representative ..., or the beneficiary of a security ... registered in beneficiary
--     form ... if the beneficiary has survived the death of the registered owner or all registered
--     owners"; (5) "If the person designated ... lacks capacity, the designated person's guardian,
--     conservator, or other similar representative who has power under other law to transfer".
--     Reading: (4) and (5) ADD people to the list; the designated person stays on it. Successor or
--     personal representative needs the death; the beneficiary needs survival (which implies death).
-- (b) "is effective if it is made by any of the following": appropriate person; agent with power;
--     or ratified / precluded. These are alternatives ("or").
-- (c) "made by a representative is effective even if" the representative failed to comply with a
--     controlling instrument or law, or breached a duty: so madeByRepresentative suffices.
-- (d) a named representative no longer serving: still effective.
-- (e) "determined as of the date ... made ... does not become ineffective by reason of any later
--     change of circumstances": the function takes only facts as of the act.
def isEffective (c : Case) : Bool :=
  let appropriate :=
    c.makerIsDesignatedPerson
    || (c.designatedPersonDeceased && c.makerIsSuccessorOrPersonalRep)
    || (c.makerIsBeneficiaryOfBeneficiaryFormSecurity && c.beneficiarySurvivedAllRegisteredOwners)
    || (c.designatedPersonLacksCapacity && c.makerIsGuardianOrSimilarWithPower)
  appropriate
    || c.madeByAgentWithPower
    || c.ratifiedOrPrecluded
    || c.madeByRepresentative
    || c.madeByNamedRepresentativeNoLongerServing

#guard isEffective {} == false
#guard isEffective { makerIsDesignatedPerson := true } == true
#guard isEffective { makerIsSuccessorOrPersonalRep := true } == false
#guard isEffective { designatedPersonDeceased := true } == false
#guard isEffective { designatedPersonDeceased := true, makerIsSuccessorOrPersonalRep := true } == true
#guard isEffective { makerIsBeneficiaryOfBeneficiaryFormSecurity := true } == false
#guard isEffective { makerIsBeneficiaryOfBeneficiaryFormSecurity := true, beneficiarySurvivedAllRegisteredOwners := true } == true
#guard isEffective { makerIsGuardianOrSimilarWithPower := true } == false
#guard isEffective { designatedPersonLacksCapacity := true, makerIsGuardianOrSimilarWithPower := true } == true
#guard isEffective { madeByAgentWithPower := true } == true
#guard isEffective { ratifiedOrPrecluded := true } == true
#guard isEffective { madeByRepresentative := true } == true
#guard isEffective { madeByNamedRepresentativeNoLongerServing := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no basis at all (P07 P08 P09 P10): not made by appropriate person, agent, or ratified
#guard (isEffective {} == false)

-- made by designated person (P02 P08): designated person is an appropriate person
#guard (isEffective {makerIsDesignatedPerson := true} == true)

-- successor after death (P05 P08): successor or personal representative of deceased designated person is appropriate
#guard (isEffective {designatedPersonDeceased := true, makerIsSuccessorOrPersonalRep := true} == true)

-- successor but designated person alive (P05 P08): (a)(4) applies only if designated person is deceased
#guard (isEffective {makerIsSuccessorOrPersonalRep := true} == false)

-- surviving beneficiary (P05 P08): beneficiary who survived all registered owners is appropriate
#guard (isEffective {designatedPersonDeceased := true, makerIsBeneficiaryOfBeneficiaryFormSecurity := true, beneficiarySurvivedAllRegisteredOwners := true} == true)

-- beneficiary not surviving all owners (P05): beneficiary qualifies only if survived all registered owners
#guard (isEffective {designatedPersonDeceased := true, makerIsBeneficiaryOfBeneficiaryFormSecurity := true, beneficiarySurvivedAllRegisteredOwners := false} == false)

-- guardian of incapacitated person (P06 P08): guardian with power to transfer is appropriate
#guard (isEffective {designatedPersonLacksCapacity := true, makerIsGuardianOrSimilarWithPower := true} == true)

-- guardian but person has capacity (P06): (a)(5) applies only if designated person lacks capacity
#guard (isEffective {makerIsGuardianOrSimilarWithPower := true} == false)

-- guardian power but person deceased not incapacitated (P05 P06): guardian route needs lack of capacity; guardian is not successor or beneficiary
#guard (isEffective {designatedPersonDeceased := true, makerIsGuardianOrSimilarWithPower := true} == false)

-- agent with power (P09): agent with power under law of agency
#guard (isEffective {madeByAgentWithPower := true} == true)

-- ratified (P10): appropriate person ratified or precluded
#guard (isEffective {ratifiedOrPrecluded := true} == true)

-- ratified with deceased designated person (P05 P10): ratification is an independent ground
#guard (isEffective {designatedPersonDeceased := true, ratifiedOrPrecluded := true} == true)

-- named representative no longer serving (P14): effective even though no longer serving
#guard (isEffective {madeByNamedRepresentativeNoLongerServing := true} == true)

-- representative breached duty (P05 P11 P12 P13): failure to comply or breach of duty does not defeat effectiveness
#guard (isEffective {designatedPersonDeceased := true, makerIsSuccessorOrPersonalRep := true, madeByRepresentative := true} == true)

-- guardian without court approval (P06 P11 P12): lack of court approval does not make it ineffective
#guard (isEffective {designatedPersonLacksCapacity := true, makerIsGuardianOrSimilarWithPower := true, madeByRepresentative := true} == true)

end CaliforniaLaw.COM.S8107

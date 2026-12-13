/-!
# Business and Professions Code § 16728

Status: **passed**

## The law

Stats. 1998, Ch. 829, Sec. 3 (SB 1652, 1997-98 session). In force from 1999-01-01.

**P01** (a) Notwithstanding any other provision of law, motor carriers of property, as defined in Section 34601 of the Vehicle Code, may voluntarily elect to participate in uniform cargo liability rules, uniform bills of lading or receipts for property being transported, uniform cargo credit rules, joint line rates or routes, classifications, mileage guides, and pooling.

**P02** Motor carriers of property that so elect shall comply with all requirements of Section 14501(c) of Title 49 of the United States Code and with federal regulations promulgated pursuant
to that section.

**P03** The Legislature intends by this section to provide to motor carriers of property the antitrust immunity authorized by state action pursuant to Section 14501(c) of Title 49 of the United States Code.

**P04** (b) The election authorized by this section shall be exercised in either of the following ways:

**P05** (1) Participation in an agreement pursuant to Section 13703 of Title 49 of the United States Code.

**P06** (2) Filing with the Department of Motor Vehicles a notice of adoption of any or all of the uniform cargo liability rules, uniform bills of lading or receipts for property being transported, uniform cargo credit rules, joint rates or routes, classifications, mileage guides, and pooling contained in an identified publication authorized by Section 13703 of Title 49 of the United States Code, along with a written
certification issued by the organization establishing those uniform rules or provisions in accordance with Section 13703(g)(1)(B) of Title 49 of the United States Code, affirming participation of the motor carrier of property in the collective publication.

**P07** The certification shall be made available for public inspection.

**P08** (c) The elections made by a motor carrier of property pursuant to this section may be canceled by the motor carrier.
-/

/-!
## Choices made where the text is open

- Does failure to comply with 49 U.S.C. 14501(c) void the election, or is it only a duty on carriers that elected? Used: election not in effect (matches the header's description).
- Is the certification being "made available for public inspection" (P07) a condition of a valid election? Treated as not modelled.
- Can a canceled election be re-elected later? The model only has a single canceled flag.
-/

namespace CaliforniaLaw.BPC.S16728

/-- Facts about a motor carrier's election to join collective rate and cargo arrangements. -/
structure Case where
  /-- The carrier is a motor carrier of property as defined in Vehicle Code 34601 (a legal definition left to that section) (P01). -/
  isMotorCarrierOfProperty : Bool := true
  /-- The carrier participates in an agreement under 49 U.S.C. 13703 (P05). -/
  participatesInAgreement : Bool := false
  /-- The carrier filed with the Department of Motor Vehicles a notice of adoption of the uniform rules/provisions in an identified publication authorized by 49 U.S.C. 13703 (P06). -/
  filedNoticeWithDMV : Bool := false
  /-- A written certification issued by the organization establishing the uniform rules, under 49 U.S.C. 13703(g)(1)(B), affirming the carrier's participation, accompanied the filing (P06). -/
  hasWrittenCertification : Bool := false
  /-- The carrier complies with 49 U.S.C. 14501(c) and its federal regulations (P02). -/
  compliesWithFederalLaw : Bool := true
  /-- The carrier has canceled its election (P08). -/
  canceled : Bool := false
  deriving DecidableEq, Repr

/-- True if the carrier has a valid, uncanceled election under this section: motor carrier of property, elected by (b)(1) participation in a 13703 agreement or (b)(2) DMV filing with written certification, complying with 14501(c), and not canceled (P01, P02, P04-P06, P08). Does NOT decide whether antitrust immunity applies to any particular conduct. -/
-- P01: "motor carriers of property ... may voluntarily elect to participate in ..."
-- P02: "Motor carriers of property that so elect shall comply with all requirements of Section
-- 14501(c) of Title 49 ..."
-- P04: "The election ... shall be exercised in either of the following ways:"
-- P05: "(1) Participation in an agreement pursuant to Section 13703 ..."
-- P06: "(2) Filing with the Department of Motor Vehicles a notice of adoption ... along with a
-- written certification ..."
-- P08: "The elections made by a motor carrier of property ... may be canceled by the motor carrier."
-- Reading: compliance with federal law is treated as a condition for the election being in effect.
def electionInEffect (c : Case) : Bool :=
  c.isMotorCarrierOfProperty
  && (c.participatesInAgreement || (c.filedNoticeWithDMV && c.hasWrittenCertification))
  && c.compliesWithFederalLaw
  && !c.canceled

#guard electionInEffect { participatesInAgreement := true } = true
#guard electionInEffect { filedNoticeWithDMV := true, hasWrittenCertification := true } = true
#guard electionInEffect { filedNoticeWithDMV := true, hasWrittenCertification := false } = false
#guard electionInEffect { filedNoticeWithDMV := false, hasWrittenCertification := true } = false
#guard electionInEffect {} = false
#guard electionInEffect { participatesInAgreement := true, canceled := true } = false
#guard electionInEffect { participatesInAgreement := true, compliesWithFederalLaw := false } = false
#guard electionInEffect { participatesInAgreement := true, isMotorCarrierOfProperty := false } = false
#guard electionInEffect { participatesInAgreement := true, filedNoticeWithDMV := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no election made (P04): neither way of election used
#guard (electionInEffect {} == false)

-- 13703 agreement (P01 P02 P05): (b)(1)
#guard (electionInEffect {participatesInAgreement := true} == true)

-- DMV filing with certification (P06): (b)(2)
#guard (electionInEffect {filedNoticeWithDMV := true, hasWrittenCertification := true} == true)

-- DMV filing without certification (P06): certification must accompany filing
#guard (electionInEffect {filedNoticeWithDMV := true} == false)

-- certification without filing (P06): no DMV filing
#guard (electionInEffect {hasWrittenCertification := true} == false)

-- both ways (P05 P06): either way suffices
#guard (electionInEffect {participatesInAgreement := true, filedNoticeWithDMV := true, hasWrittenCertification := true} == true)

-- agreement plus incomplete filing (P05 P06): (b)(1) suffices
#guard (electionInEffect {participatesInAgreement := true, filedNoticeWithDMV := true} == true)

-- not motor carrier of property (P01): only motor carriers of property may elect
#guard (electionInEffect {isMotorCarrierOfProperty := false, participatesInAgreement := true} == false)

-- not complying with federal law (P02): must comply with 14501(c)
#guard (electionInEffect {participatesInAgreement := true, compliesWithFederalLaw := false} == false)

-- DMV route not complying (P02 P06): must comply with 14501(c)
#guard (electionInEffect {filedNoticeWithDMV := true, hasWrittenCertification := true, compliesWithFederalLaw := false} == false)

-- canceled agreement election (P08): election canceled
#guard (electionInEffect {participatesInAgreement := true, canceled := true} == false)

-- canceled DMV election (P06 P08): election canceled
#guard (electionInEffect {filedNoticeWithDMV := true, hasWrittenCertification := true, canceled := true} == false)

-- not motor carrier, DMV route (P01 P06): only motor carriers of property
#guard (electionInEffect {isMotorCarrierOfProperty := false, filedNoticeWithDMV := true, hasWrittenCertification := true} == false)

-- audit 1 case 0 (whole section): Other side: (b)(1) says the election is made by joining a 13703 agreement, and P02 only places a duty on carriers that have already elected, so the election could exist even if the carrier breaks that duty. But electionInEffect is defined as a valid election that includes compliance with 14501(c), and P02 makes that compliance mandatory for any electing carrier. A carrier that does not comply fails that requirement, so the claim is false.
#guard !(electionInEffect { participatesInAgreement := true, compliesWithFederalLaw := false } == true)

end CaliforniaLaw.BPC.S16728

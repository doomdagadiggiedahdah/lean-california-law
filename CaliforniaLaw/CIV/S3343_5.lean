/-!
# Civil Code § 3343.5

Status: **passed**

## The law

Stats. 2013, Ch. 531, Sec. 1 (AB 502, 2013-14 session). In force from 2014-07-01.

**P01** (a) Any one or more of the following who suffers any damage proximately resulting from one or more acts of unlawful motor vehicle subleasing, as described in Chapter 12.7 (commencing with Section 570) of Title 13 of Part 1 of the Penal Code, may bring an action against the person who has engaged in those acts:

**P02** (1) A seller or other
secured party under a conditional sale contract or a security agreement.

**P03** (2) A lender under a direct loan agreement.

**P04** (3) A lessor under a lease contract.

**P05** (4) A buyer under a conditional sale contract.

**P06** (5) A purchaser under a direct loan agreement, an agreement which provides for a security interest, or an agreement which is equivalent to these types of agreements.

**P07** (6) A lessee under a lease contract.

**P08** (7) An actual or purported transferee or assignee of any right or interest of a buyer, a purchaser, or a lessee.

**P09** (b) The court in an action under subdivision (a)
may award actual damages; equitable relief, including, but not limited to, an injunction and restitution of money and property; punitive damages; reasonable attorney’s fees and costs; and any other relief which the court deems proper.

**P10** (c) As used in this section, the following terms have the following meanings:

**P11** (1) “Buyer” has the meaning set forth in subdivision (c) of Section 2981.

**P12** (2) “Conditional sale contract” has the meaning set forth in subdivision (a) of Section 2981.

**P13** Notwithstanding subdivision (k) of Section 2981, “conditional sale contract” includes any contract for the sale or bailment of a motor vehicle between a buyer and a seller primarily for business or commercial purposes.

**P14** (3) “Direct loan agreement” means an agreement between a lender
and a purchaser whereby the lender has advanced funds pursuant to a loan secured by the motor vehicle which the purchaser has purchased.

**P15** (4) “Lease contract” means a lease contract between a lessor and lessee as this term and these parties are defined in Section 2985.7.

**P16** Notwithstanding subdivision (d) of Section 2985.7, “lease contract” includes a lease for business or commercial purposes.

**P17** (5) “Motor vehicle” means any vehicle required to be registered under the Vehicle Code.

**P18** (6) “Person” means an individual, company, firm, association, partnership, trust, corporation, limited liability company, or other legal entity.

**P19** (7) “Purchaser” has the meaning set forth in paragraph (30) of subdivision (b) of Section 1201 of the Commercial Code.

**P20** (8) “Security agreement” and “secured party” have the meanings set forth, respectively, in paragraphs (74) and (73) of subdivision (a) of Section 9102 of the Commercial Code. “Security interest” has the meaning set forth in paragraph (35) of subdivision (b) of Section 1201 of the Commercial Code.

**P21** (9) “Seller” has the meaning set forth in subdivision (b) of Section 2981, and includes the present holder of the conditional sale contract.

**P22** (d) The rights and remedies provided in this section are in addition to any other rights and remedies provided by law.
-/

/-!
## Choices made where the text is open

- Whether a person really fits a role (for example "purchaser" or "buyer" with business contracts) depends on definitions in other sections (Civil Code 2981, 2985.7, Commercial Code 1201 and 9102); the rules rely on the role field and do not check them.
- Whether the acts are "unlawful motor vehicle subleasing" is left to Penal Code Chapter 12.7, outside this section.
- The motor vehicle definition (P17) is treated as a condition: a vehicle not required to be registered means no action. Confirm this is meant as a limit and not just a definition.
- A vehicle not required to be registered under the Vehicle Code (`vehicleRequiredRegistered := false`): P01 takes "unlawful motor vehicle subleasing" as described in the Penal Code chapter, so it is unclear whether P17's definition of "motor vehicle" narrows the action.
-/

/-!
## Points a checker marked as unclear or missing

- P02-P08, P11-P21: whether the plaintiff actually holds a listed role (including commercial contracts, and a seller as 'present holder') is taken as an input enum. The definitions are not checked.
- P09: the remedies the court may award are not modeled.
-/

namespace CaliforniaLaw.CIV.S3343_5

/-- The role of the plaintiff (P02-P08). -/
inductive Role where
  /-- Seller or other secured party under a conditional sale contract or security agreement (a)(1). -/
  | sellerOrSecuredParty
  /-- Lender under a direct loan agreement (a)(2). -/
  | lender
  /-- Lessor under a lease contract (a)(3). -/
  | lessor
  /-- Buyer under a conditional sale contract (a)(4). -/
  | buyer
  /-- Purchaser under a direct loan agreement, security-interest agreement, or equivalent (a)(5). -/
  | purchaser
  /-- Lessee under a lease contract (a)(6). -/
  | lessee
  /-- Actual or purported transferee or assignee of a buyer's, purchaser's or lessee's right or interest (a)(7). -/
  | transfereeOrAssignee
  /-- None of the above. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a possible lawsuit. -/
structure Case where
  /-- The plaintiff's role (P01-P08). The contract roles are as defined in P11-P21, including business or commercial contracts. -/
  role : Role := .none
  /-- True if the plaintiff suffered damage proximately resulting from the acts (P01). -/
  damageProximatelyCaused : Bool := false
  /-- True if the defendant engaged in acts of unlawful motor vehicle subleasing under Penal Code Chapter 12.7 (Section 570 on) (P01). Whether the acts are unlawful is left to that chapter. -/
  defendantEngagedInUnlawfulSubleasing : Bool := false
  /-- True if the vehicle involved is required to be registered under the Vehicle Code (P17). -/
  vehicleRequiredRegistered : Bool := true
  deriving DecidableEq, Repr

/-- True if the plaintiff may bring an action under subdivision (a) against the defendant. Does NOT cover what the court awards (P09 is discretionary) or other remedies (P22). -/
/- P01: "Any one or more of the following who suffers any damage proximately resulting from one or more acts of unlawful motor vehicle subleasing, as described in Chapter 12.7 ... of Title 13 of Part 1 of the Penal Code, may bring an action against the person who has engaged in those acts:" followed by the seven roles (P02-P08).
   P17: "'Motor vehicle' means any vehicle required to be registered under the Vehicle Code." -/
def mayBringAction (c : Case) : Bool :=
  let roleOk :=
    match c.role with
    | Role.none => false
    | _ => true
  roleOk && c.damageProximatelyCaused && c.defendantEngagedInUnlawfulSubleasing && c.vehicleRequiredRegistered

#guard mayBringAction { role := Role.sellerOrSecuredParty, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.lender, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.lessor, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.buyer, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.purchaser, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.lessee, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.transfereeOrAssignee, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = true
#guard mayBringAction { role := Role.none, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true } = false
#guard mayBringAction { role := Role.buyer, damageProximatelyCaused := false, defendantEngagedInUnlawfulSubleasing := true } = false
#guard mayBringAction { role := Role.buyer, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := false } = false
#guard mayBringAction { role := Role.buyer, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true, vehicleRequiredRegistered := false } = false
#guard mayBringAction {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- secured party, all met (P01 P02): (a)(1)
#guard (mayBringAction {role := Role.sellerOrSecuredParty, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- lender, all met (P01 P03): (a)(2)
#guard (mayBringAction {role := Role.lender, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- lessor, all met (P01 P04): (a)(3)
#guard (mayBringAction {role := Role.lessor, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- buyer, all met (P01 P05): (a)(4)
#guard (mayBringAction {role := Role.buyer, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- purchaser, all met (P01 P06): (a)(5)
#guard (mayBringAction {role := Role.purchaser, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- lessee, all met (P01 P07): (a)(6)
#guard (mayBringAction {role := Role.lessee, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- transferee or assignee, all met (P01 P08): (a)(7)
#guard (mayBringAction {role := Role.transfereeOrAssignee, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == true)

-- no listed role (P01): plaintiff must be one of the listed persons
#guard (mayBringAction {role := Role.none, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := true} == false)

-- lessor, no damage (P01 P04): must suffer damage proximately resulting
#guard (mayBringAction {role := Role.lessor, damageProximatelyCaused := false, defendantEngagedInUnlawfulSubleasing := true} == false)

-- buyer, defendant did not sublease (P01 P05): action is against the person who engaged in unlawful subleasing
#guard (mayBringAction {role := Role.buyer, damageProximatelyCaused := true, defendantEngagedInUnlawfulSubleasing := false} == false)

-- lender, neither damage nor acts (P01 P03): no damage and no acts
#guard (mayBringAction {role := Role.lender} == false)

-- no role, nothing (P01): nothing met
#guard (mayBringAction {} == false)

-- lessee, no damage (P01 P07): no damage
#guard (mayBringAction {role := Role.lessee, damageProximatelyCaused := false, defendantEngagedInUnlawfulSubleasing := true} == false)

end CaliforniaLaw.CIV.S3343_5

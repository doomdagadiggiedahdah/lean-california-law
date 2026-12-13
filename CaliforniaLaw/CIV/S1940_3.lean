/-!
# Civil Code § 1940.3

Status: **passed**

## The law

Stats. 2017, Ch. 490, Sec. 1.5 (AB 299, 2017-18 session). In force from 2018-01-01.

**P01** (a) A public entity shall not, by ordinance, regulation, policy, or administrative action implementing any ordinance, regulation, policy, or administrative action, compel a landlord or any agent of the landlord to make any inquiry, compile, disclose, report, or provide any information, prohibit offering or continuing to offer, accommodations in the property for rent or lease, or otherwise take any action regarding
or based on the immigration or citizenship status of a tenant, prospective tenant, occupant, or prospective occupant of residential rental property.

**P02** (b) A landlord, or any agent of the landlord, shall not do any of the following:

**P03** (1) Make any inquiry regarding or based on the immigration or citizenship status of a tenant, prospective tenant, occupant, or prospective occupant of residential rental property.

**P04** (2) Require that any tenant, prospective tenant, occupant, or prospective occupant of the rental property disclose or make any statement, representation, or certification concerning his or her immigration or citizenship status.

**P05** (3) Disclose to any person or entity information regarding or relating to the immigration or citizenship status of any
tenant, prospective tenant, occupant, or prospective occupant of the rental property for the purpose of, or with the intent of, harassing or intimidating a tenant, prospective tenant, occupant, or prospective occupant, retaliating against a tenant or occupant for the exercise of his or her rights, influencing a tenant or occupant to vacate a dwelling, or recovering possession of the dwelling.

**P06** (c) This section does not prohibit a landlord from doing any of the following:

**P07** (1) Complying with any legal obligation under federal law, including, but not limited to, any legal obligation under any federal government program that provides for rent limitations or rental assistance to a qualified tenant, or a subpoena, warrant, or other order issued by a court.

**P08** (2) Requesting information or documentation necessary to determine
or verify the financial qualifications of a prospective tenant, or to determine or verify the identity of a prospective tenant or prospective occupant.

**P09** (d) For purposes of this section, both of the following shall apply:

**P10** (1) “Public entity” includes the state, a city, county, city and county, district, public authority, public agency, and any other political subdivision or public corporation in the state.

**P11** (2) “State” includes any state office, department, division, bureau, board, or commission and the Trustees of the California State University and the California State University.
-/

/-!
## Choices made where the text is open

- Can the (c)(2) exception (verifying finances or identity) excuse an inquiry about immigration status? I let it excuse any (b) act when the flag is set. The text does not say.
- Do the (c) exceptions also cover a disclosure made with harassing intent (for example, under a subpoena)? I treat them as covering it.
- Does subdivision (a) reach acts by a public entity other than compelling a landlord? I treat only compelLandlord as prohibited.
- Missing header fact: whether the landlord's request was actually "necessary" for the verification. I rely on the single flag verifiesFinancialOrIdentity.
- Public entity compelling a landlord where the act is not about immigration/citizenship status: P01's "regarding or based on the immigration or citizenship status" may modify only "otherwise take any action" or the whole list (compile, disclose, prohibit offering accommodations).
- Public entity compelling a landlord in order to comply with federal law or a court order: the (c) exceptions are framed as not prohibiting a landlord, so whether they also save the public entity's action is unclear.
- Public entity itself making an inquiry, requiring disclosure, or disclosing status: (a) speaks only of compelling landlords; whether "otherwise take any action" reaches the entity's own direct acts is unclear.
- Landlord disclosure to others with a harassing purpose that is also made to comply with a subpoena/federal obligation (or to verify identity): whether the (c) exception overrides the harassing intent is unclear.
- Landlord/agent recorded as doing `compelLandlord` (an act defined for public entities): no rule addresses it.
-/

/-!
## Points a checker marked as unclear or missing

- P08 lets a landlord request information needed to verify a prospective tenant's financial qualifications or identity. The code treats this as excusing even a status inquiry (P03) or a required disclosure (P04). That is a fair reading of 'This section does not prohibit'.
- the code applies the (c) exceptions to every (b) act, including a disclosure with a harassing purpose when the compliance or verification flag is also set. Those flag combinations barely hang together, and (c) does say 'this section does not prohibit'.
- the Case does not record whether the person is a prospective tenant/occupant or a current one, so P08's limit to prospective persons depends on how the caller sets the flag.
-/

namespace CaliforniaLaw.CIV.S1940_3

/-- Who acted. -/
inductive Actor where
  /-- A landlord or agent of the landlord. P02 -/
  | landlordOrAgent
  /-- A public entity (state, city, county, district, agency, etc.). P01, P10, P11 -/
  | publicEntity
  deriving DecidableEq, Repr

/-- What the actor did. -/
inductive Act where
  /-- Made an inquiry about immigration or citizenship status. P03 -/
  | inquiry
  /-- Required a person to disclose or state/certify immigration or citizenship status. P04 -/
  | requireDisclosure
  /-- Disclosed status information to another person or entity. P05 -/
  | discloseToOthers
  /-- A public entity, by ordinance, regulation, policy or administrative action, compelled a landlord/agent to inquire, compile, disclose, report, provide information, stop offering accommodations, or otherwise act based on status. P01 -/
  | compelLandlord
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one act (CIV 1940.3). -/
structure Case where
  /-- Who acted. -/
  actor : Actor := .landlordOrAgent
  /-- What was done. -/
  act : Act := .other
  /-- The act concerns a tenant, prospective tenant, occupant or prospective occupant of residential rental property and their immigration or citizenship status. P01-P05 -/
  aboutStatusOfResidentialRentalPerson : Bool := true
  /-- For disclosure to others: done for the purpose or intent of harassing or intimidating, retaliating for exercising rights, influencing to vacate, or recovering possession. P05 -/
  harassingPurpose : Bool := false
  /-- The act was complying with a legal obligation under federal law (including federal rent-limitation/rental-assistance programs) or a subpoena, warrant or court order. P07 -/
  compliesWithFederalOrCourtObligation : Bool := false
  /-- The act was requesting information or documents needed to determine or verify a prospective tenant's financial qualifications, or a prospective tenant's or prospective occupant's identity. P08 -/
  verifiesFinancialOrIdentity : Bool := false
  deriving DecidableEq, Repr

/-- True if the section prohibits this act (public entity: subdivision (a); landlord/agent: subdivision (b) unless excepted by (c)). -/
/-
"(a) A public entity shall not ... compel a landlord or any agent of the landlord to make any inquiry, ... or otherwise take any action regarding or based on the immigration or citizenship status of a tenant..."
"(b) A landlord, or any agent of the landlord, shall not ... (1) Make any inquiry ... (2) Require that any ... disclose ... (3) Disclose ... for the purpose of, or with the intent of, harassing or intimidating ..."
"(c) This section does not prohibit a landlord from ... (1) Complying with any legal obligation under federal law ... or a subpoena, warrant, or other order issued by a court. (2) Requesting information or documentation necessary to determine or verify the financial qualifications ... or ... identity ..."
Reading: the (c) exceptions apply to any (b) act by a landlord or agent, not to public entities.
-/
def actIsProhibited (c : Case) : Bool :=
  if !c.aboutStatusOfResidentialRentalPerson then false
  else match c.actor with
    | .publicEntity => c.act == .compelLandlord
    | .landlordOrAgent =>
      if c.compliesWithFederalOrCourtObligation || c.verifiesFinancialOrIdentity then false
      else match c.act with
        | .inquiry => true
        | .requireDisclosure => true
        | .discloseToOthers => c.harassingPurpose
        | .compelLandlord => false
        | .other => false

#guard actIsProhibited { actor := .publicEntity, act := .compelLandlord } = true
#guard actIsProhibited { actor := .publicEntity, act := .inquiry } = false
#guard actIsProhibited { actor := .publicEntity, act := .compelLandlord, aboutStatusOfResidentialRentalPerson := false } = false
#guard actIsProhibited { act := .inquiry } = true
#guard actIsProhibited { act := .requireDisclosure } = true
#guard actIsProhibited { act := .discloseToOthers } = false
#guard actIsProhibited { act := .discloseToOthers, harassingPurpose := true } = true
#guard actIsProhibited { act := .inquiry, verifiesFinancialOrIdentity := true } = false
#guard actIsProhibited { act := .requireDisclosure, compliesWithFederalOrCourtObligation := true } = false
#guard actIsProhibited { act := .other } = false
#guard actIsProhibited { act := .inquiry, aboutStatusOfResidentialRentalPerson := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- landlord inquiry about status (P02 P03): (b)(1) bars inquiry about status
#guard (actIsProhibited {actor := .landlordOrAgent, act := .inquiry} == true)

-- landlord requires disclosure (P02 P04): (b)(2) bars requiring status statement
#guard (actIsProhibited {actor := .landlordOrAgent, act := .requireDisclosure} == true)

-- landlord discloses to harass (P02 P05): (b)(3) disclosure for harassing purpose
#guard (actIsProhibited {actor := .landlordOrAgent, act := .discloseToOthers, harassingPurpose := true} == true)

-- landlord discloses without listed purpose (P05): (b)(3) only reaches disclosure for listed purposes
#guard (actIsProhibited {actor := .landlordOrAgent, act := .discloseToOthers, harassingPurpose := false} == false)

-- landlord other act (P02): not among (b)(1)-(3)
#guard (actIsProhibited {actor := .landlordOrAgent, act := .other} == false)

-- landlord inquiry not about status (P03): (b)(1) only covers status inquiries
#guard (actIsProhibited {actor := .landlordOrAgent, act := .inquiry, aboutStatusOfResidentialRentalPerson := false} == false)

-- landlord require disclosure not about status (P04): (b)(2) only covers status
#guard (actIsProhibited {actor := .landlordOrAgent, act := .requireDisclosure, aboutStatusOfResidentialRentalPerson := false} == false)

-- landlord harassing disclosure not about status (P05): (b)(3) only covers status information
#guard (actIsProhibited {actor := .landlordOrAgent, act := .discloseToOthers, harassingPurpose := true, aboutStatusOfResidentialRentalPerson := false} == false)

-- landlord inquiry complying with federal law (P03 P06 P07): (c)(1) exception
#guard (actIsProhibited {actor := .landlordOrAgent, act := .inquiry, compliesWithFederalOrCourtObligation := true} == false)

-- landlord require disclosure complying with court order (P04 P06 P07): (c)(1) exception
#guard (actIsProhibited {actor := .landlordOrAgent, act := .requireDisclosure, compliesWithFederalOrCourtObligation := true} == false)

-- landlord inquiry verifying identity (P03 P06 P08): (c)(2) exception
#guard (actIsProhibited {actor := .landlordOrAgent, act := .inquiry, verifiesFinancialOrIdentity := true} == false)

-- landlord require disclosure verifying financial (P04 P06 P08): (c)(2) exception
#guard (actIsProhibited {actor := .landlordOrAgent, act := .requireDisclosure, verifiesFinancialOrIdentity := true} == false)

-- public entity compels landlord (P01 P10): (a) bars public entity compelling landlord on status
#guard (actIsProhibited {actor := .publicEntity, act := .compelLandlord} == true)

-- public entity compels landlord, harassing flag irrelevant (P01): (a) has no purpose element
#guard (actIsProhibited {actor := .publicEntity, act := .compelLandlord, harassingPurpose := true} == true)

-- public entity other act (P01): (a) only reaches compelling landlords
#guard (actIsProhibited {actor := .publicEntity, act := .other} == false)

-- landlord inquiry with harassing flag (P03): (b)(1) prohibited regardless of purpose
#guard (actIsProhibited {actor := .landlordOrAgent, act := .inquiry, harassingPurpose := true} == true)

end CaliforniaLaw.CIV.S1940_3

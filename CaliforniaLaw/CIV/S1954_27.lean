/-!
# Civil Code § 1954.27

Status: **passed**

## The law

Stats. 1987, Ch. 824, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) No public entity shall enact any measure constituting commercial rental control, nor shall any public entity enforce any commercial rental control, whether enacted prior to or on or after January 1, 1988.

**P02** (b) However, nothing in this chapter shall be construed to do any of the following:

**P03** (1) Relieve any party to a commercial lease or rental agreement of the duty to perform any obligation thereunder.

**P04** (2) Preclude express establishment in a commercial lease or rental agreement of the price at which real property may be offered to a subtenant or sublessee.

**P05** (3) Impair any obligation of any contract entered into prior to January 1, 1988.

**P06** (4) Affect any provision of, or requirement for mitigation of damages under, Sections 1951 to 1952.6, inclusive.

**P07** (5) Limit any adjustment of price required or permitted by law due to constructive eviction.

**P08** (6) Enlarge or diminish in any way any power which a public entity may have with respect to regulation of rental rates or the ownership, conveyance, or use of any property specified in paragraph (1), (2), or (3) of subdivision (d) of Section 1954.26.

**P09** (7) Relieve any party of any requirement or mandate to arbitrate, or deprive any party of any right to arbitrate or compel arbitration, which mandate or right exists pursuant to Title 9 (commencing with Section 1280) of Part 3 of the Code of Civil Procedure, titled “Arbitration,” Chapter 2.5 (commencing with Section 1141.10) of Title 3 of Part 3 of the Code of Civil Procedure, titled “Judicial Arbitration,” Title 1 (commencing with Section 1823) of Part 3 of the Code of Civil Procedure, titled “Pilot Projects,” or any other provision of state law.

**P10** (8) Affect in any way, or preclude the inclusion of, any provision in a lease creating any lawful option, right of first refusal, or any covenant to renew or extend the lease or sell the real property or any interest therein.

**P11** (9) Relieve any person of any duty or deprive any person of any right or cause of action which may
exist pursuant to Section 51, 53, or 782.
-/

/-!
## Choices made where the text is open

- Excluded property (P08): the section says it neither enlarges nor diminishes public entity power over such property. I read this as "the ban does not apply there", so measureProhibited is false for it. Is that right?
- The savings clauses in (b) (P03 to P11) concern private contracts and other statutes. I left them out of the rules, as the header says. Confirm.
- Whether a measure is a "commercial rental control" and whether the actor is a public entity depend on other sections; they are taken as given facts.
- A public entity's commercial rental control measure that concerns property excluded under Section 1954.26(d): P08 says the chapter does not diminish powers over such property, but whether a measure on excluded property can still be "commercial rental control" depends on the definition in 1954.26(f), which is not in this section.
-/

/-!
## Points a checker marked as unclear or missing

- P08 says the chapter neither enlarges nor diminishes power over property in 1954.26(d)(1)-(3). The code reads this as the ban not reaching excluded property. That is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1954_27

/-- The facts about a governmental measure. -/
structure Case where
  /-- The actor is a public entity as defined in Gov. Code 811.2 (P01). -/
  actorIsPublicEntity : Bool := false
  /-- The measure is a "commercial rental control" as defined in Section 1954.26(f); one yes/no field because the definition is in another section (P01). -/
  isCommercialRentalControl : Bool := false
  /-- The property falls within an exclusion from "commercial real property" in Section 1954.26(d) (dwelling, residential hotel, certain hotel units, mobilehome park) (P01, P08). -/
  propertyExcluded : Bool := false
  deriving DecidableEq, Repr

/-- True if the public entity is barred from enacting or enforcing the measure under subdivision (a), whether the measure was enacted before or after January 1, 1988. Does NOT cover the savings provisions in (b) about private contracts, or the exceptions in Sections 1954.28 to 1954.31. -/
-- "No public entity shall enact any measure constituting commercial rental control, nor shall any
-- public entity enforce any commercial rental control, whether enacted prior to or on or after
-- January 1, 1988."
-- (b)(6): nothing "enlarge[s] or diminish[es]" public entity power over excluded property, so the
-- ban is not applied to excluded property (plainest reading; see the open points above).
-- The enactment date does not matter, so no date field is used.
def measureProhibited (c : Case) : Bool :=
  c.actorIsPublicEntity && c.isCommercialRentalControl && !c.propertyExcluded

#guard measureProhibited {} == false
#guard measureProhibited { actorIsPublicEntity := true, isCommercialRentalControl := true } == true
#guard measureProhibited { actorIsPublicEntity := true, isCommercialRentalControl := true, propertyExcluded := true } == false
#guard measureProhibited { actorIsPublicEntity := false, isCommercialRentalControl := true } == false
#guard measureProhibited { actorIsPublicEntity := true, isCommercialRentalControl := false } == false
#guard measureProhibited { actorIsPublicEntity := true } == false
#guard measureProhibited { isCommercialRentalControl := true } == false
#guard measureProhibited { propertyExcluded := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public entity, commercial rental control (P01): no public entity shall enact or enforce commercial rental control
#guard (measureProhibited {actorIsPublicEntity := true, isCommercialRentalControl := true} == true)

-- public entity, CRC, property not excluded explicit (P01): plain case of the prohibition
#guard (measureProhibited {actorIsPublicEntity := true, isCommercialRentalControl := true, propertyExcluded := false} == true)

-- measure enacted before 1988 still barred (P01): enforcement barred whether enacted prior to or on or after January 1, 1988
#guard (measureProhibited {actorIsPublicEntity := true, isCommercialRentalControl := true} == true)

-- not a public entity (P01): prohibition applies only to public entities
#guard (measureProhibited {actorIsPublicEntity := false, isCommercialRentalControl := true} == false)

-- public entity, not commercial rental control (P01): only commercial rental control is barred
#guard (measureProhibited {actorIsPublicEntity := true, isCommercialRentalControl := false} == false)

-- neither (P01): no public entity and no commercial rental control
#guard (measureProhibited {} == false)

-- public entity, not CRC, excluded property (P01 P08): not commercial rental control and P08 preserves powers over excluded property
#guard (measureProhibited {actorIsPublicEntity := true, isCommercialRentalControl := false, propertyExcluded := true} == false)

-- private actor, CRC, excluded property (P01): not a public entity
#guard (measureProhibited {actorIsPublicEntity := false, isCommercialRentalControl := true, propertyExcluded := true} == false)

-- private actor, not CRC, excluded property (P01): neither condition met
#guard (measureProhibited {propertyExcluded := true} == false)

-- private actor, not CRC, not excluded (P01): neither condition met
#guard (measureProhibited {actorIsPublicEntity := false, isCommercialRentalControl := false, propertyExcluded := false} == false)

-- public entity enforcing CRC (decide form) (P01): nor shall any public entity enforce any commercial rental control
#guard (decide (measureProhibited {actorIsPublicEntity := true, isCommercialRentalControl := true} = true))

-- only CRC flag set (P01): actor not a public entity
#guard (measureProhibited {isCommercialRentalControl := true} == false)

end CaliforniaLaw.CIV.S1954_27

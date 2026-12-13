/-!
# Civil Code § 1761

Status: **passed**

## The law

Stats. 2012, Ch. 457, Sec. 4 (SB 1381, 2011-12 session). In force from 2013-01-01.

**P01** As used in this title:
(a) “Goods” means tangible chattels bought or leased for use primarily for personal, family, or household purposes, including certificates or coupons exchangeable for these goods, and including goods that, at the time of the sale or subsequently, are to be so affixed to real property as to become a part of real property, whether or not
they are severable from the real property.

**P02** (b) “Services” means work, labor, and services for other than a commercial or business use, including services furnished in connection with the sale or repair of goods.

**P03** (c) “Person” means an individual, partnership, corporation, limited liability company, association, or other group, however organized.

**P04** (d) “Consumer” means an individual who seeks or acquires, by purchase or lease, any goods or services for personal, family, or household purposes.

**P05** (e) “Transaction” means an agreement between a consumer and another person, whether or not the agreement is a contract enforceable by action, and includes the making of, and the performance pursuant to, that agreement.

**P06** (f) “Senior citizen” means a person who is 65 years of age or older.

**P07** (g) “Disabled person” means a person who has a physical or mental impairment that substantially limits one or more major life activities.

**P08** (1) As used in this subdivision, “physical or mental impairment” means any of the following:

**P09** (A) A physiological disorder or condition, cosmetic disfigurement, or anatomical loss substantially affecting one or more of the following body systems: neurological; musculoskeletal; special sense organs; respiratory, including speech organs; cardiovascular; reproductive; digestive; genitourinary; hemic and lymphatic; skin; or endocrine.

**P10** (B) A mental or psychological disorder, including intellectual
disability, organic brain syndrome, emotional or mental illness, and specific learning disabilities. “Physical or mental impairment” includes, but is not limited to, diseases and conditions that include orthopedic, visual, speech, and hearing impairment, cerebral palsy, epilepsy, muscular dystrophy, multiple sclerosis, cancer, heart disease, diabetes, intellectual disability, and emotional illness.

**P11** (2) “Major life activities” means functions that include caring for one’s self, performing manual tasks, walking, seeing, hearing, speaking, breathing, learning, and working.

**P12** (h) “Home solicitation” means a transaction made at the consumer’s primary residence, except those transactions initiated by the consumer.

**P13** A consumer response to an advertisement is not a home solicitation.
-/

/-!
## Choices made where the text is open

- P08-P10: (g)(1) says "means any of the following" but P10 says the term "includes, but is not limited to" certain diseases. Is the impairment list closed? The header has one yes/no (hasListedImpairment), so I used it as given.
- P04: the header has no fact for whether the goods or services were bought for use in a business (P01-P02 exclude commercial use). I rely on forPersonalFamilyHousehold.
- P12: "primary residence" and "initiated by the consumer" are taken as given; a consumer who responded to an advertisement is not a home solicitation even if the response was not otherwise consumer-initiated.
- P06: a "person" aged 65 includes non-individuals under P03, but age only makes sense for individuals; I tested age alone.
- Whether a transaction at the primary residence with someone who is not a consumer (e.g. business purpose) can be a home solicitation; "transaction" is defined as an agreement with a consumer, but the function may not check this.
-/

/-!
## Points a checker marked as unclear or missing

- The definitions of goods, services, person and transaction (P01-P03, P05) are not modelled, and the impairment and major-life-activity lists are folded into booleans.
-/

namespace CaliforniaLaw.CIV.S1761

/-- A person and a transaction (CIV 1761 definitions). -/
structure Case where
  /-- Age of the person in whole years (P06). -/
  ageYears : Nat := 0
  /-- The person is an individual (P04). -/
  isIndividual : Bool := true
  /-- The person seeks or acquires goods or services by purchase or lease (P04). -/
  seeksOrAcquiresByPurchaseOrLease : Bool := false
  /-- The goods or services are for personal, family or household purposes (P04). -/
  forPersonalFamilyHousehold : Bool := false
  /-- The person has a physical or mental impairment as listed in (g)(1) (P08-P10). -/
  hasListedImpairment : Bool := false
  /-- The impairment substantially limits one or more major life activities (P07, P11). -/
  substantiallyLimitsMajorLifeActivity : Bool := false
  /-- The transaction was made at the consumer's primary residence (P12). -/
  madeAtPrimaryResidence : Bool := false
  /-- The transaction was initiated by the consumer (P12). -/
  initiatedByConsumer : Bool := false
  /-- The consumer's transaction was a response to an advertisement (P13). -/
  respondedToAdvertisement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is a consumer (P04). -/
-- "'Consumer' means an individual who seeks or acquires, by purchase or lease, any goods or services for
-- personal, family, or household purposes."
def isConsumer (c : Case) : Bool :=
  c.isIndividual && c.seeksOrAcquiresByPurchaseOrLease && c.forPersonalFamilyHousehold

/-- Whether the person is a senior citizen, age 65 or older (P06). -/
-- "'Senior citizen' means a person who is 65 years of age or older."
def isSeniorCitizen (c : Case) : Bool :=
  decide (65 ≤ c.ageYears)

/-- Whether the person is a disabled person (P07-P11). -/
-- "'Disabled person' means a person who has a physical or mental impairment that substantially limits one
-- or more major life activities."
def isDisabledPerson (c : Case) : Bool :=
  c.hasListedImpairment && c.substantiallyLimitsMajorLifeActivity

/-- Whether the transaction is a home solicitation (P12, P13). -/
-- "'Home solicitation' means a transaction made at the consumer's primary residence, except those
-- transactions initiated by the consumer. A consumer response to an advertisement is not a home solicitation."
def isHomeSolicitation (c : Case) : Bool :=
  c.madeAtPrimaryResidence && !c.initiatedByConsumer && !c.respondedToAdvertisement

#guard isConsumer { seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true } == true
#guard isConsumer { seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := false } == false
#guard isConsumer { seeksOrAcquiresByPurchaseOrLease := false, forPersonalFamilyHousehold := true } == false
#guard isConsumer { isIndividual := false, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true } == false
#guard isSeniorCitizen { ageYears := 65 } == true
#guard isSeniorCitizen { ageYears := 64 } == false
#guard isSeniorCitizen { ageYears := 66 } == true
#guard isDisabledPerson { hasListedImpairment := true, substantiallyLimitsMajorLifeActivity := true } == true
#guard isDisabledPerson { hasListedImpairment := true } == false
#guard isDisabledPerson { substantiallyLimitsMajorLifeActivity := true } == false
#guard isHomeSolicitation { madeAtPrimaryResidence := true } == true
#guard isHomeSolicitation { madeAtPrimaryResidence := true, initiatedByConsumer := true } == false
#guard isHomeSolicitation { madeAtPrimaryResidence := true, respondedToAdvertisement := true } == false
#guard isHomeSolicitation {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer: individual buying for household (P04): all elements of consumer
#guard (isConsumer ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true} : Case) == true)

-- not consumer: not individual (P04): consumer must be an individual
#guard (isConsumer ({isIndividual := false, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true} : Case) == false)

-- not consumer: business purpose (P04): must be for personal, family, or household purposes
#guard (isConsumer ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := false} : Case) == false)

-- not consumer: no purchase or lease (P04): must seek or acquire by purchase or lease
#guard (isConsumer ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := false, forPersonalFamilyHousehold := true} : Case) == false)

-- age 65 senior (P06): 65 or older
#guard (isSeniorCitizen ({ageYears := 65} : Case) == true)

-- age 64 not senior (P06): under 65
#guard (isSeniorCitizen ({ageYears := 64} : Case) == false)

-- age 66 senior (P06): older than 65
#guard (isSeniorCitizen ({ageYears := 66} : Case) == true)

-- age 0 not senior (P06): default age 0
#guard (isSeniorCitizen ({} : Case) == false)

-- disabled: impairment that substantially limits (P07): impairment substantially limiting a major life activity
#guard (isDisabledPerson ({hasListedImpairment := true, substantiallyLimitsMajorLifeActivity := true} : Case) == true)

-- impairment without substantial limit (P07): must substantially limit
#guard (isDisabledPerson ({hasListedImpairment := true, substantiallyLimitsMajorLifeActivity := false} : Case) == false)

-- limit without listed impairment (P07 P08): must have physical or mental impairment
#guard (isDisabledPerson ({hasListedImpairment := false, substantiallyLimitsMajorLifeActivity := true} : Case) == false)

-- home solicitation (P12): made at primary residence, not consumer-initiated
#guard (isHomeSolicitation ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true, madeAtPrimaryResidence := true} : Case) == true)

-- consumer-initiated at home (P12): except those initiated by the consumer
#guard (isHomeSolicitation ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true, madeAtPrimaryResidence := true, initiatedByConsumer := true} : Case) == false)

-- response to advertisement at home (P13): response to an advertisement is not a home solicitation
#guard (isHomeSolicitation ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true, madeAtPrimaryResidence := true, respondedToAdvertisement := true} : Case) == false)

-- not at primary residence (P12): must be at primary residence
#guard (isHomeSolicitation ({isIndividual := true, seeksOrAcquiresByPurchaseOrLease := true, forPersonalFamilyHousehold := true, madeAtPrimaryResidence := false} : Case) == false)

end CaliforniaLaw.CIV.S1761

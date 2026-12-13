/-!
# Civil Code § 3344

Status: **passed**

## The law

Stats. 2025, Ch. 590, Sec. 1 (SB 683, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) Any person who knowingly uses another’s name, voice, signature, photograph, or likeness, in any manner, on or in products, merchandise, or goods, or for purposes of advertising or selling, or soliciting purchases of, products, merchandise, goods, or services, without that person’s prior consent, or, in the case of a minor, the prior consent of their parent or legal guardian, shall be liable for any damages sustained by the person or persons injured as a result thereof.

**P02** In addition, in any action brought under this section, the person who violated the
section shall be liable to the injured party or parties in an amount equal to the greater of seven hundred fifty dollars ($750) or the actual damages suffered by them as a result of the unauthorized use, and any profits from the unauthorized use that are attributable to the use and are not taken into account in computing the actual damages.

**P03** In establishing these profits, the injured party or parties are required to present proof only of the gross revenue attributable to the unauthorized use, and the person who violated this section is required to prove their deductible expenses.

**P04** Punitive damages may also be awarded to the injured party
or parties.

**P05** The prevailing party in any action under this section shall also be entitled to attorney’s fees and costs.

**P06** (2) In addition to the remedies available in paragraph (1), a party may seek an injunction or temporary restraining order pursuant to Section 527 of the Code of Civil Procedure.

**P07** If the court grants the applicant an order under subdivision (c) of Section 527 of the Code of Civil Procedure that requires the respondent to remove, recall, or otherwise cease the publication or distribution of the petitioner’s name, voice, signature, photograph, or likeness, the respondent shall complete the removal or recall, or cease the publication or distribution, within two business days from the day the order is served, unless otherwise required by the order.

**P08** (b) As used in this
section, “photograph” means any photograph or photographic reproduction, still or moving, or any videotape or live television transmission, of any person, such that the person is readily identifiable.

**P09** (1) A person shall be deemed to be readily identifiable from a photograph when one who views the photograph with the naked eye can reasonably determine that the person depicted in the photograph is the same person who is complaining of its unauthorized use.

**P10** (2) If the photograph includes more than one person so identifiable, then the person or persons complaining of the use shall be represented as individuals rather than solely as members of a definable group represented in the
photograph.

**P11** A definable group includes, but is not limited to, the following examples: a crowd at any sporting event, a crowd in any street or public building, the audience at any theatrical or stage production, a glee club, or a baseball team.

**P12** (3) A person or persons shall be considered to be represented as members of a definable group if they are represented in the photograph solely as a result of being present at the time the photograph was taken and have not been singled out as individuals in any manner.

**P13** (c) Where a photograph or likeness of an employee of the person using the photograph or likeness appearing in the advertisement or other publication prepared by or in behalf of the user is only incidental, and not essential, to the purpose of the publication in which
it appears, there shall arise a rebuttable presumption affecting the burden of producing evidence that the failure to obtain the consent of the employee was not a knowing use of the employee’s photograph or likeness.

**P14** (d) For purposes of this section, a use of a name, voice, signature, photograph, or likeness in connection with any news,
public affairs, or sports broadcast or account, or any political campaign, shall not constitute a use for which consent is required under subdivision (a).

**P15** (e) The use of a name, voice, signature, photograph, or likeness in a commercial medium shall not constitute a use for which consent is required under subdivision (a) solely because the material containing the use is commercially sponsored or contains paid advertising.

**P16** Rather it shall be a question of fact whether or not the use of the person’s name, voice, signature, photograph, or likeness was so directly connected with the commercial sponsorship or with the paid advertising as to constitute a use for which consent is required under subdivision (a).

**P17** (f) Nothing in this section shall apply to the owners or employees
of any medium used for advertising, including, but not limited to, newspapers, magazines, radio and television networks and stations, cable television systems, billboards, and transit ads, by whom any advertisement or solicitation in violation of this section is published or disseminated, unless it is established that those owners or employees had knowledge of the unauthorized use of the person’s name, voice, signature, photograph, or likeness as prohibited by this section.

**P18** (g) The remedies provided for in this section are cumulative and shall be in addition to any others provided for by law.
-/

/-!
## Choices made where the text is open

- P02: "greater of $750 or the actual damages ..., and any profits" - I add profits on top of the greater figure. The text could also be read as profits being only part of the actual-damages measure.
- P02: whether the $750 minimum applies once or once per injured party is not decided; I apply it once per Case.
- P08 to P12: the readily-identifiable and group-member rules are written for photographs, but I apply them to every use (name, voice, signature, likeness) through the header fields. A person should confirm.
- P13: I treat the employee presumption as ending liability unless rebutted (it removes "knowing"). The text only says the presumption is rebuttable and affects the burden of producing evidence.
- P15 and P16: if the use is in a sponsored medium and is not directly connected to the sponsorship, I find no liability; but a use could still need consent on other grounds (P01 advertising of the defendant's own goods).
- P17: the medium owner or employee exemption is lifted only if knowledge is "established"; I use the single flag mediumHadKnowledge.
- P07: "two business days from the day the order is served" - I give only the number; the counting method is not modelled.
- Header gap: no field for whether the consent was given by a parent or guardian for a minor; priorConsent is taken to cover that.
- If readilyIdentifiable is false: the Case does not say whether the use is a photograph at all, so it is unclear whether this defeats liability.
- If representedOnlyAsGroupMember is true: P10-P12 say how a complainant must be represented but do not say plainly that a group member has no claim.
- Employee incidental use (P13): this creates only a rebuttable presumption about the burden of producing evidence, so it is unclear how it interacts with the separate `knowing` field.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'the greater of $750 or the actual damages ..., and any profits ...' could also be read as max($750, actual + profits). The code uses max($750, actual) + profits. Both readings fit the words, and the code's reading is a fair one.
- P15/P16. The code requires directlyConnectedToSponsorship whenever the use is in a sponsored commercial medium. The case of a use that is independently commercial (for example, a product ad) inside sponsored material is left to that question of fact. This is a fair reading of P16.
- there is no field saying whether the use was of a photograph. readilyIdentifiable and representedOnlyAsGroupMember (P08-P12) only apply to photographs, but isLiable checks them for every use. A caller using a name or voice has to leave them at their defaults. With the defaults, the answer is right.
-/

namespace CaliforniaLaw.CIV.S3344

/-- A claim for unauthorized use of a person's name, voice, signature, photograph or likeness. Money in cents. -/
structure Case where
  /-- The defendant used the claimant's name, voice, signature, photograph or likeness (P01). -/
  usedIdentity : Bool := true
  /-- The use was on or in products, merchandise or goods, or for advertising, selling or soliciting purchases of products, merchandise, goods or services (P01). -/
  commercialUse : Bool := true
  /-- The defendant used it knowingly (P01). -/
  knowing : Bool := true
  /-- Prior consent was given by the person, or by the parent or legal guardian if a minor (P01). -/
  priorConsent : Bool := false
  /-- For a photograph: the person is readily identifiable, meaning a viewer with the naked eye can reasonably determine the person depicted is the complainant (P08, P09). -/
  readilyIdentifiable : Bool := true
  /-- For a photograph of a group: the person appears solely as a member of a definable group, only by being present and not singled out as an individual (P10-P12). -/
  representedOnlyAsGroupMember : Bool := false
  /-- The claimant is an employee of the user and the photograph or likeness in the advertisement or publication is only incidental, not essential, to its purpose (P13). -/
  employeeIncidentalUse : Bool := false
  /-- That presumption of no knowing use has been rebutted (P13). -/
  employeePresumptionRebutted : Bool := false
  /-- The use is in connection with a news, public affairs or sports broadcast or account, or a political campaign (P14). -/
  newsPublicAffairsSportsOrCampaign : Bool := false
  /-- The use is in a commercial medium that is commercially sponsored or contains paid advertising (P15). -/
  inSponsoredCommercialMedium : Bool := false
  /-- A fact finder finds the use was so directly connected with the sponsorship or paid advertising as to need consent (P16). Matters only if in a sponsored medium. -/
  directlyConnectedToSponsorship : Bool := false
  /-- The defendant is an owner or employee of a medium used for advertising that published or disseminated the advertisement (P17). -/
  defendantIsAdMedium : Bool := false
  /-- That owner or employee had knowledge of the unauthorized use (P17). -/
  mediumHadKnowledge : Bool := false
  /-- The claimant's actual damages, in cents (P02). -/
  actualDamagesCents : Nat := 0
  /-- Gross revenue from the use attributable to it and not counted in actual damages, in cents (P02, P03). -/
  grossRevenueNotInActualCents : Nat := 0
  /-- Deductible expenses the defendant proved against that revenue, in cents (P03). -/
  provenDeductibleExpensesCents : Nat := 0
  /-- A court order under CCP 527(c) requires removal, recall or ceasing of publication or distribution has been granted and served (P07). -/
  removalOrderServed : Bool := false
  /-- The order itself sets a different time limit, in business days; none if it does not (P07). -/
  orderDeadlineBusinessDays : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the defendant is liable under subdivision (a) (P01), after the exceptions and limits in (b)-(f). Does not cover punitive damages, attorney's fees, injunctions or other remedies. -/
/- "Any person who knowingly uses another's name, voice, signature, photograph, or likeness, in any manner, on or in products, merchandise, or goods, or for purposes of advertising or selling ... without that person's prior consent ... shall be liable"
   (b) a person is "readily identifiable" from a photograph when a viewer can reasonably determine it is the complainant; a person represented "solely as a result of being present" and not singled out is a member of a definable group, and the complainant must be represented as an individual.
   (c) "there shall arise a rebuttable presumption ... that the failure to obtain the consent of the employee was not a knowing use" - applied unless rebutted.
   (d) "a use ... in connection with any news, public affairs, or sports broadcast or account, or any political campaign, shall not constitute a use for which consent is required"
   (e) a commercial medium being sponsored or having paid advertising does not alone require consent; it is a question of fact whether the use was "so directly connected" with it.
   (f) "Nothing in this section shall apply to the owners or employees of any medium used for advertising ... unless it is established that those owners or employees had knowledge" -/
def isLiable (c : Case) : Bool :=
  let knowingUse : Bool :=
    c.knowing && !(c.employeeIncidentalUse && !c.employeePresumptionRebutted)
  let sponsorshipOk : Bool :=
    !c.inSponsoredCommercialMedium || c.directlyConnectedToSponsorship
  let mediumOk : Bool :=
    !c.defendantIsAdMedium || c.mediumHadKnowledge
  c.usedIdentity
  && c.commercialUse
  && knowingUse
  && !c.priorConsent
  && c.readilyIdentifiable
  && !c.representedOnlyAsGroupMember
  && !c.newsPublicAffairsSportsOrCampaign
  && sponsorshipOk
  && mediumOk

/-- Cents owed in the section's damages: the greater of 75000 (that is $750) or actual damages, plus profits (gross revenue less proven deductible expenses, not less than 0). 0 if not liable. Excludes punitive damages and attorney's fees and costs (P02-P05). -/
/- "the person who violated the section shall be liable ... in an amount equal to the greater of seven hundred fifty dollars ($750) or the actual damages suffered by them ..., and any profits from the unauthorized use that are attributable to the use and are not taken into account in computing the actual damages."
   "the injured party ... [must] present proof only of the gross revenue ..., and the person who violated this section is required to prove their deductible expenses." -/
def damagesCents (c : Case) : Nat :=
  if isLiable c then
    max 75000 c.actualDamagesCents + (c.grossRevenueNotInActualCents - c.provenDeductibleExpensesCents)
  else
    0

/-- Business days within which the respondent must complete removal or recall or cease publication after the order is served: 2 unless the order says otherwise; none if no order was served (P07). -/
/- "the respondent shall complete the removal or recall, or cease the publication or distribution, within two business days from the day the order is served, unless otherwise required by the order." -/
def removalDeadlineBusinessDays (c : Case) : Option Nat :=
  if c.removalOrderServed then
    match c.orderDeadlineBusinessDays with
    | some n => some n
    | none => some 2
  else
    none

#guard isLiable ({} : Case) == true
#guard isLiable ({ priorConsent := true } : Case) == false
#guard isLiable ({ knowing := false } : Case) == false
#guard isLiable ({ commercialUse := false } : Case) == false
#guard isLiable ({ readilyIdentifiable := false } : Case) == false
#guard isLiable ({ representedOnlyAsGroupMember := true } : Case) == false
#guard isLiable ({ employeeIncidentalUse := true } : Case) == false
#guard isLiable ({ employeeIncidentalUse := true, employeePresumptionRebutted := true } : Case) == true
#guard isLiable ({ newsPublicAffairsSportsOrCampaign := true } : Case) == false
#guard isLiable ({ inSponsoredCommercialMedium := true } : Case) == false
#guard isLiable ({ inSponsoredCommercialMedium := true, directlyConnectedToSponsorship := true } : Case) == true
#guard isLiable ({ defendantIsAdMedium := true } : Case) == false
#guard isLiable ({ defendantIsAdMedium := true, mediumHadKnowledge := true } : Case) == true
#guard damagesCents ({} : Case) == 75000
#guard damagesCents ({ actualDamagesCents := 75000 } : Case) == 75000
#guard damagesCents ({ actualDamagesCents := 74999 } : Case) == 75000
#guard damagesCents ({ actualDamagesCents := 75001 } : Case) == 75001
#guard damagesCents ({ actualDamagesCents := 100000, grossRevenueNotInActualCents := 50000, provenDeductibleExpensesCents := 20000 } : Case) == 130000
#guard damagesCents ({ grossRevenueNotInActualCents := 10000, provenDeductibleExpensesCents := 20000 } : Case) == 75000
#guard damagesCents ({ priorConsent := true, actualDamagesCents := 100000 } : Case) == 0
#guard removalDeadlineBusinessDays ({} : Case) == none
#guard removalDeadlineBusinessDays ({ removalOrderServed := true } : Case) == some 2
#guard removalDeadlineBusinessDays ({ removalOrderServed := true, orderDeadlineBusinessDays := some 5 } : Case) == some 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- knowing commercial use without consent (P01): all elements met
#guard (isLiable {} == true)

-- prior consent (P01): consent given
#guard (isLiable {priorConsent := true} == false)

-- not knowing (P01): must be knowing
#guard (isLiable {knowing := false} == false)

-- not commercial (P01): must be commercial use
#guard (isLiable {commercialUse := false} == false)

-- identity not used (P01): no use
#guard (isLiable {usedIdentity := false} == false)

-- news use (P14): news exempt
#guard (isLiable {newsPublicAffairsSportsOrCampaign := true} == false)

-- sponsored medium not directly connected (P15 P16): sponsorship alone not enough
#guard (isLiable {inSponsoredCommercialMedium := true} == false)

-- sponsored medium directly connected (P15 P16): fact finder found connection
#guard (isLiable {inSponsoredCommercialMedium := true, directlyConnectedToSponsorship := true} == true)

-- ad medium without knowledge (P17): medium exempt absent knowledge
#guard (isLiable {defendantIsAdMedium := true} == false)

-- ad medium with knowledge (P17): knowledge established
#guard (isLiable {defendantIsAdMedium := true, mediumHadKnowledge := true} == true)

-- minimum damages (P02): greater of $750 or 0
#guard (damagesCents {} == 75000)

-- actual 74999 (P02): $750 is greater
#guard (damagesCents {actualDamagesCents := 74999} == 75000)

-- actual 75000 (P02): equal
#guard (damagesCents {actualDamagesCents := 75000} == 75000)

-- actual 75001 (P02): actual is greater
#guard (damagesCents {actualDamagesCents := 75001} == 75001)

-- actual plus profits (P02 P03): 100000 + (50000-20000)
#guard (damagesCents {actualDamagesCents := 100000, grossRevenueNotInActualCents := 50000, provenDeductibleExpensesCents := 20000} == 130000)

-- expenses exceed revenue (P02 P03): profits not below 0
#guard (damagesCents {grossRevenueNotInActualCents := 10000, provenDeductibleExpensesCents := 30000} == 75000)

-- minimum plus profits (P02 P03): 75000 + 40000
#guard (damagesCents {actualDamagesCents := 1000, grossRevenueNotInActualCents := 40000} == 115000)

-- consent means no damages (P01 P02): not liable
#guard (damagesCents {priorConsent := true, actualDamagesCents := 100000} == 0)

-- news means no damages (P14 P02): not liable
#guard (damagesCents {newsPublicAffairsSportsOrCampaign := true, actualDamagesCents := 200000} == 0)

-- no order served (P07): no order
#guard (removalDeadlineBusinessDays {} == (none : Option Nat))

-- order served, default deadline (P07): two business days
#guard (removalDeadlineBusinessDays {removalOrderServed := true} == some 2)

-- order sets 5 days (P07): unless order requires otherwise
#guard (removalDeadlineBusinessDays {removalOrderServed := true, orderDeadlineBusinessDays := some 5} == some 5)

-- order deadline but not served (P07): not served
#guard (removalDeadlineBusinessDays {orderDeadlineBusinessDays := some 5} == (none : Option Nat))

end CaliforniaLaw.CIV.S3344

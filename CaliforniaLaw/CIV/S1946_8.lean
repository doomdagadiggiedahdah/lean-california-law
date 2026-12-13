/-!
# Civil Code § 1946.8

Status: **passed**

## The law

Stats. 2021, Ch. 626, Sec. 6 (AB 1171, 2021-22 session). In force from 2022-01-01.

**P01** (a) For purposes of this section:

**P02** (1) “Individual in an emergency” means a person who believes that immediate action is required to prevent or mitigate the loss or impairment of life, health, or property.

**P03** (2) “Occupant” means a person residing in a dwelling unit with the tenant. “Occupant” includes lodgers as defined in Section 1946.5.

**P04** (3) “Penalties” means the following:

**P05** (A) The actual or threatened assessment of fees, fines, or penalties.

**P06** (B) The actual or threatened termination of a tenancy or the actual or
threatened failure to renew a tenancy.

**P07** (C) Subjecting a tenant to inferior terms, privileges, and conditions of tenancy in comparison to tenants who have not sought law enforcement assistance or emergency assistance.

**P08** (4) “Resident” means a member of the tenant’s household or any other occupant living in the dwelling unit with the consent of the tenant.

**P09** (5) “Victim of abuse” includes:

**P10** (A) A victim of domestic violence as defined in Section 6211 of the Family Code.

**P11** (B) A victim of elder or dependent adult abuse as defined in Section 15610.07 of the Welfare and Institutions Code.

**P12** (C) A victim of human trafficking as described in
Section 236.1 of the Penal Code.

**P13** (D) A victim of sexual assault, meaning a victim of any act made punishable by Section 261, 264.1, 285, 286, 288, 288a, or 289 of the Penal Code.

**P14** (E) A victim of stalking as described in Section 1708.7 of this code or Section 646.9 of the Penal Code.

**P15** (6) “Victim of crime” means any victim of a misdemeanor or felony.

**P16** (b) Any provision in a rental or lease agreement for a dwelling unit that prohibits or limits, or threatens to prohibit or limit, a tenant’s, resident’s, or other person’s right to summon law enforcement assistance or emergency assistance as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency, if the tenant, resident, or other person believes that the law enforcement
assistance or emergency assistance is necessary to prevent or address the perpetration, escalation, or exacerbation of the abuse, crime, or emergency, shall be void as contrary to public policy.

**P17** (c) A landlord shall not impose, or threaten to impose, penalties on a tenant or resident who exercises the tenant’s or resident’s right to summon law enforcement assistance or emergency assistance as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency, based on the person’s belief that the assistance is necessary, as described in subdivision (b).

**P18** A landlord shall not impose, or threaten to impose, penalties on a tenant or resident as a consequence of a person who is not a resident or tenant summoning law enforcement assistance or emergency assistance on the tenant’s, resident’s, or other person’s behalf, based on the person’s belief that the assistance is necessary.

**P19** (d) Documentation is not required to establish belief for purposes of subdivision (b) or (c), but belief may be established by documents such as those described in Section 1161.3 of the Code of Civil Procedure.

**P20** (e) Any waiver of the provisions of this section is contrary to public policy and is void and unenforceable.

**P21** (f) (1) In an action for unlawful detainer, a tenant, resident, or occupant may raise, as an affirmative defense, that the landlord or owner violated this section.

**P22** (2) There is a rebuttable presumption that a tenant, resident, or occupant has established an affirmative defense under this subdivision if the landlord or owner files a complaint for unlawful detainer within 30 days of a resident, tenant, or other person
summoning law enforcement assistance or emergency assistance and the complaint is based upon a notice that alleges that the act of summoning law enforcement assistance or emergency assistance as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency constitutes a rental agreement violation, lease violation, or a nuisance.

**P23** A reference to a person summoning law enforcement in a notice that is the basis for a complaint for unlawful detainer that is necessary to describe conduct that is alleged to constitute a violation of a rental agreement or lease is not, in itself, an allegation for purposes of this paragraph.

**P24** (3) A landlord or owner may rebut the presumption described in paragraph (2) by demonstrating that a reason other than the summoning of law enforcement or emergency assistance as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency was a substantial motivating factor
for filing the complaint.

**P25** (g) In addition to other remedies provided by law, a violation of this section entitles a tenant, a resident, or other aggrieved person to seek injunctive relief prohibiting the landlord from creating or enforcing policies in violation of this section, or from imposing or threatening to impose penalties against the tenant, resident, or other aggrieved person based on summoning law enforcement or emergency assistance as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency.

**P26** (h) This section does not permit an injunction to be entered that would prohibit the filing of an unlawful detainer action.

**P27** (i) This section does not limit a landlord’s exercise of the landlord’s other rights under a lease or rental agreement, or under other law pertaining to the hiring
of property, with regard to matters that are not addressed by this section.
-/

/-!
## Choices made where the text is open

- P22 "within 30 days": read as including day 30 (days at most 30).
- P22 presumption: the text mentions summoning "as, or on behalf of, a victim ..." but not the belief in necessity; read as still requiring belief (as the header says "summoning qualifies").
- P16 "abuse, crime, or emergency" with "or": read as any one category suffices, plus belief of necessity.
- P24 "substantial motivating factor": read as a yes/no fact the landlord must demonstrate; burden and standard of proof are for a court.
- P17-P18: the penalty must be "because of" the summoning; the case field landlordImposedOrThreatenedPenalty is taken to already state that causation.
- Header gap: no field for whether the summoning was by a non-resident for P18 affecting outcome; both branches give the same result.
- P25-P26 remedies, P20 waiver, and P21 affirmative defense are not modelled.
- Whether the (f)(2) presumption requires the summoner's belief that assistance was necessary; P22 does not mention belief, so cases with belief false were left out.
-/

/-!
## Points a checker marked as unclear or missing

- P18 (summoning by a non-resident/non-tenant on the tenant's behalf) does not repeat the 'as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency' categories that P17 has. It requires only the summoner's belief that assistance is necessary. The code requires one of the three categories for P18 too. That is defensible, because 'necessary' arguably refers back to (b).
- P22's category is something the notice alleges ('summoning as, or on behalf of, a victim...'), but the code tests whether the summoning actually fell in a category.
- defensePresumed folds the (f)(3) rebuttal into the result, so it is 'presumption stands unrebutted' and not just 'presumption arises'. That is a fair way to combine P22 and P24.
- defensePresumed does not require belief of necessity. P22 does not mention belief, so this is a fair reading.
- P18 (summoning by a non-resident/non-tenant) does not repeat the victim-of-abuse/crime/emergency qualifier; penaltyProhibited drops the category for that case and keeps only the belief. That is a fair reading of the words.
- P22 does not mention belief, so defensePresumed not requiring believedNecessary is a fair reading. It requires the notice to allege that a qualifying summoning is a violation, which matches P22.
- Penalties (P04-P07) and the P23 'mere reference' exclusion are each collapsed into one Bool given as input (landlordImposedOrThreatenedPenalty, noticeAllegesSummoningIsViolation), so the code never tests those definitions itself.
- The affirmative defense in P21 when there is no presumption, waivers (P20), and injunctive relief and its limit (P25-P26) are not modelled.
-/

namespace CaliforniaLaw.CIV.S1946_8

/-- Facts about a summoning of law enforcement or emergency assistance in a dwelling unit tenancy. -/
structure Case where
  /-- True if the assistance was summoned as, or on behalf of, a victim of abuse (domestic violence, elder/dependent abuse, trafficking, sexual assault, stalking) (P09-P14). -/
  victimOfAbuse : Bool := false
  /-- True if summoned as, or on behalf of, a victim of any misdemeanor or felony (P15). -/
  victimOfCrime : Bool := false
  /-- True if summoned by or for an individual who believes immediate action is needed to prevent or mitigate loss or impairment of life, health, or property (P02). -/
  individualInEmergency : Bool := false
  /-- True if the tenant, resident or other person believed the assistance was necessary to prevent or address the abuse, crime or emergency (P16-P17). Documentation is not required (P19). -/
  believedNecessary : Bool := false
  /-- True if a rental or lease provision prohibits, limits, or threatens to limit the right to summon such assistance (P16). -/
  leaseProvisionRestrictsSummoning : Bool := false
  /-- True if the person who summoned was the tenant or a resident (a member of the household or other occupant with tenant's consent); false if a non-resident, non-tenant summoned on the tenant's, resident's or other person's behalf (P08, P17-P18). -/
  summonerIsTenantOrResident : Bool := true
  /-- True if the landlord imposed or threatened a penalty (fees, fines, termination or non-renewal, or inferior terms) because of the summoning (P04-P07, P17-P18). -/
  landlordImposedOrThreatenedPenalty : Bool := false
  /-- True if the landlord filed an unlawful detainer complaint (P22). -/
  unlawfulDetainerFiled : Bool := false
  /-- Days from the summoning to the filing of the unlawful detainer complaint, if filed (P22). -/
  daysSummoningToComplaint : Nat := 0
  /-- True if the complaint is based on a notice alleging that the act of summoning assistance itself is a lease violation, rental agreement violation, or nuisance. A mere reference to the summoning needed to describe the alleged conduct does not count (P22-P23). -/
  noticeAllegesSummoningIsViolation : Bool := false
  /-- True if the landlord demonstrates that a reason other than the summoning was a substantial motivating factor for filing (P24). -/
  otherSubstantialMotivation : Bool := false
  deriving DecidableEq, Repr

-- Helper.
-- "'Individual in an emergency' means a person who believes that immediate action is required ..."
-- "'Victim of abuse' includes ..." and "'Victim of crime' means any victim of a misdemeanor or felony."
-- True if the summoning was as, or on behalf of, a victim of abuse, a victim of crime,
-- or an individual in an emergency. These are joined by "or", so any one is enough.
def qualifyingSummoning (c : Case) : Bool :=
  c.victimOfAbuse || c.victimOfCrime || c.individualInEmergency

/-- Whether a lease provision is void as contrary to public policy under subdivision (b): it restricts summoning assistance as or for a victim of abuse/crime or individual in emergency, with belief that assistance was necessary. Doesn't cover waivers (e). -/
/- (b) "Any provision in a rental or lease agreement for a dwelling unit that prohibits or limits,
   or threatens to prohibit or limit, a tenant's, resident's, or other person's right to summon law
   enforcement assistance or emergency assistance as, or on behalf of, a victim of abuse, a victim of
   crime, or an individual in an emergency, if the tenant, resident, or other person believes that the
   law enforcement assistance or emergency assistance is necessary ... shall be void as contrary to
   public policy."
   (d) "Documentation is not required to establish belief" - so only the belief fact is needed. -/
def provisionVoid (c : Case) : Bool :=
  c.leaseProvisionRestrictsSummoning && qualifyingSummoning c && c.believedNecessary

/-- Whether the landlord's imposing or threatening a penalty violates subdivision (c) (including summoning by a non-resident on the tenant's behalf). True if the penalty was imposed and the summoning qualifies. Does not cover remedies. -/
/- (c) "A landlord shall not impose, or threaten to impose, penalties on a tenant or resident who
   exercises the tenant's or resident's right to summon law enforcement assistance or emergency
   assistance as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an
   emergency, based on the person's belief that the assistance is necessary ..."
   "A landlord shall not impose, or threaten to impose, penalties on a tenant or resident as a
   consequence of a person who is not a resident or tenant summoning law enforcement assistance or
   emergency assistance on the tenant's, resident's, or other person's behalf, based on the person's
   belief that the assistance is necessary."
   The first paragraph needs the victim/emergency category; the second (non-resident summoner)
   only needs a belief that the assistance is necessary. -/
def penaltyProhibited (c : Case) : Bool :=
  c.landlordImposedOrThreatenedPenalty && c.believedNecessary &&
    (if c.summonerIsTenantOrResident then qualifyingSummoning c else true)

/-- Whether, in an unlawful detainer action, the tenant is presumed to have established the affirmative defense under (f)(2)-(3): complaint filed within 30 days of summoning, based on a notice alleging the summoning is a violation, summoning qualifies, and the landlord has not rebutted with another substantial motivating reason. -/
/- (f)(2) "There is a rebuttable presumption that a tenant, resident, or occupant has established an
   affirmative defense under this subdivision if the landlord or owner files a complaint for unlawful
   detainer within 30 days of a resident, tenant, or other person summoning law enforcement assistance
   or emergency assistance and the complaint is based upon a notice that alleges that the act of
   summoning ... as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an
   emergency constitutes a rental agreement violation, lease violation, or a nuisance."
   (f)(3) "A landlord or owner may rebut the presumption ... by demonstrating that a reason other than
   the summoning ... was a substantial motivating factor for filing the complaint."
   Plainest reading: "within 30 days" includes day 30; belief is not listed in (f)(2), so not required. -/
def defensePresumed (c : Case) : Bool :=
  c.unlawfulDetainerFiled && decide (c.daysSummoningToComplaint ≤ 30) &&
    c.noticeAllegesSummoningIsViolation && qualifyingSummoning c &&
    !c.otherSubstantialMotivation

#guard provisionVoid { leaseProvisionRestrictsSummoning := true, victimOfCrime := true, believedNecessary := true } = true
#guard provisionVoid { leaseProvisionRestrictsSummoning := true, individualInEmergency := true, believedNecessary := true } = true
#guard provisionVoid { leaseProvisionRestrictsSummoning := true, victimOfCrime := true } = false
#guard provisionVoid { leaseProvisionRestrictsSummoning := false, victimOfAbuse := true, believedNecessary := true } = false
#guard provisionVoid { leaseProvisionRestrictsSummoning := true, believedNecessary := true } = false
#guard penaltyProhibited { landlordImposedOrThreatenedPenalty := true, believedNecessary := true, summonerIsTenantOrResident := false } = true
#guard penaltyProhibited { landlordImposedOrThreatenedPenalty := true, believedNecessary := true, victimOfAbuse := true } = true
#guard penaltyProhibited { landlordImposedOrThreatenedPenalty := true, believedNecessary := true } = false
#guard penaltyProhibited { landlordImposedOrThreatenedPenalty := false, believedNecessary := true, victimOfAbuse := true } = false
#guard penaltyProhibited { landlordImposedOrThreatenedPenalty := true, victimOfAbuse := true } = false
#guard defensePresumed { unlawfulDetainerFiled := true, daysSummoningToComplaint := 30, noticeAllegesSummoningIsViolation := true, victimOfCrime := true } = true
#guard defensePresumed { unlawfulDetainerFiled := true, daysSummoningToComplaint := 31, noticeAllegesSummoningIsViolation := true, victimOfCrime := true } = false
#guard defensePresumed { unlawfulDetainerFiled := true, daysSummoningToComplaint := 29, noticeAllegesSummoningIsViolation := true, victimOfCrime := true } = true
#guard defensePresumed { unlawfulDetainerFiled := true, daysSummoningToComplaint := 5, noticeAllegesSummoningIsViolation := true, victimOfCrime := true, otherSubstantialMotivation := true } = false
#guard defensePresumed { unlawfulDetainerFiled := true, daysSummoningToComplaint := 5, victimOfCrime := true } = false
#guard defensePresumed { daysSummoningToComplaint := 5, noticeAllegesSummoningIsViolation := true, victimOfCrime := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- void: crime victim (P15 P16): restricts summoning for victim of crime with belief
#guard (provisionVoid {leaseProvisionRestrictsSummoning := true, victimOfCrime := true, believedNecessary := true} == true)

-- void: abuse victim (P09 P16): victim of abuse
#guard (provisionVoid {leaseProvisionRestrictsSummoning := true, victimOfAbuse := true, believedNecessary := true} == true)

-- void: emergency (P02 P16): individual in an emergency
#guard (provisionVoid {leaseProvisionRestrictsSummoning := true, individualInEmergency := true, believedNecessary := true} == true)

-- no restrictive provision (P16): no provision restricting summoning
#guard (provisionVoid {leaseProvisionRestrictsSummoning := false, victimOfCrime := true, believedNecessary := true} == false)

-- void: no belief (P16): requires belief assistance necessary
#guard (provisionVoid {leaseProvisionRestrictsSummoning := true, victimOfCrime := true, believedNecessary := false} == false)

-- void: no qualifying category (P16): not for a victim or emergency
#guard (provisionVoid {leaseProvisionRestrictsSummoning := true, believedNecessary := true} == false)

-- penalty on tenant who summoned (P17): landlord shall not penalize
#guard (penaltyProhibited {landlordImposedOrThreatenedPenalty := true, victimOfCrime := true, believedNecessary := true, summonerIsTenantOrResident := true} == true)

-- penalty after non-resident summoned (P18): non-resident summoning on tenant's behalf also protected
#guard (penaltyProhibited {landlordImposedOrThreatenedPenalty := true, victimOfAbuse := true, believedNecessary := true, summonerIsTenantOrResident := false} == true)

-- penalty: emergency (P17): individual in an emergency
#guard (penaltyProhibited {landlordImposedOrThreatenedPenalty := true, individualInEmergency := true, believedNecessary := true} == true)

-- no penalty (P17): nothing imposed or threatened
#guard (penaltyProhibited {landlordImposedOrThreatenedPenalty := false, victimOfCrime := true, believedNecessary := true} == false)

-- penalty: no qualifying category (P17): summoning not as or for victim or emergency
#guard (penaltyProhibited {landlordImposedOrThreatenedPenalty := true, believedNecessary := true} == false)

-- penalty: no belief (P17): based on belief assistance necessary
#guard (penaltyProhibited {landlordImposedOrThreatenedPenalty := true, victimOfCrime := true, believedNecessary := false} == false)

-- defense: 30 days (P22): within 30 days
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 30, noticeAllegesSummoningIsViolation := true} == true)

-- defense: 29 days (P22): within 30 days
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 29, noticeAllegesSummoningIsViolation := true} == true)

-- defense: 31 days (P22): beyond 30 days
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 31, noticeAllegesSummoningIsViolation := true} == false)

-- defense: same day (P22): within 30 days
#guard (defensePresumed {victimOfAbuse := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 0, noticeAllegesSummoningIsViolation := true} == true)

-- defense: notice only references summoning (P22 P23): notice must allege summoning is the violation
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 10, noticeAllegesSummoningIsViolation := false} == false)

-- defense: rebutted (P24): landlord rebutted with another substantial motivating factor
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 10, noticeAllegesSummoningIsViolation := true, otherSubstantialMotivation := true} == false)

-- defense: no complaint filed (P22): requires a UD complaint
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := false, daysSummoningToComplaint := 10, noticeAllegesSummoningIsViolation := true} == false)

-- defense: summoning not qualifying (P22): summoning must be as or for victim or emergency
#guard (defensePresumed {believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 10, noticeAllegesSummoningIsViolation := true} == false)

-- defense: late and rebutted (P22 P24): two failures
#guard (defensePresumed {victimOfCrime := true, believedNecessary := true, unlawfulDetainerFiled := true, daysSummoningToComplaint := 45, noticeAllegesSummoningIsViolation := true, otherSubstantialMotivation := true} == false)

-- audit 1 case 0 (whole section): The other side would say the presumed defense is a violation of the section, and (b)-(c) require belief that help was needed. But (f)(2) lists its own triggers: filing within 30 days, and a notice that calls a summoning for a victim of abuse a violation. Belief is not one of them, and under (f)(3) the landlord can rebut only by showing another substantial motivating reason, which is not shown here. So the presumption arises.
#guard (defensePresumed { unlawfulDetainerFiled := true, daysSummoningToComplaint := 10, noticeAllegesSummoningIsViolation := true, victimOfAbuse := true, believedNecessary := false } == true)

-- audit 2 case 0 (whole section): The second paragraph of (c), which covers summoning by a non-resident, requires only that the summoning be on someone's behalf and based on a belief that the assistance is necessary. Unlike the first paragraph, it does not add the 'as, or on behalf of, a victim of abuse, a victim of crime, or an individual in an emergency' condition. The penalty was imposed and the belief existed, so the penalty is prohibited.
#guard (penaltyProhibited ({ landlordImposedOrThreatenedPenalty := true, believedNecessary := true, summonerIsTenantOrResident := false } : Case) == true)

end CaliforniaLaw.CIV.S1946_8

/-!
# Business and Professions Code § 17605

Status: **passed**

## The law

Stats. 2009, Ch. 350, Sec. 1 (SB 340, 2009-10 session). In force from 2010-12-01.

**P01** The following are exempt from the requirements of this article:

**P02** (a) Any service provided by a business or its affiliate where either the business or its affiliate is doing business pursuant to a franchise issued by a political subdivision of the state or a license, franchise, certificate, or other authorization issued by the California
Public Utilities Commission (CPUC).

**P03** (b) Any service provided by a business or its affiliate where either the business or its affiliate is regulated by the CPUC, the Federal Communications Commission, or the Federal Energy Regulatory Commission.

**P04** (c) Any entity regulated by the Department of Insurance.

**P05** (d) Alarm company operators, as defined in Section 7590.2, and regulated pursuant to Chapter 11.6 (commencing with Section 7590) of Division 3.

**P06** (e) A bank, bank holding company, or the subsidiary or affiliate of either, or a credit union or other financial institution, licensed under state or federal law.

**P07** (f) Service contract sellers and service contract administrators regulated by the Bureau
of Electronic and Appliance Repair pursuant to Article 4.5 (commencing with Section 9855) of Chapter 20 of Division 3.
-/

/-!
## Choices made where the text is open

- Exemptions (a) and (b) cover a "service" while (c)-(f) cover an "entity". The header has one yes/no per ground, so an exemption for one service is treated as exempting the business as a whole. Is that intended?
- Whether a given business meets each ground (for example "regulated by") is a fact left to the caller.
-/

/-!
## Points a checker marked as unclear or missing

- in P06, it is unclear whether 'licensed under state or federal law' modifies every listed entity or only 'other financial institution'. The code's single field licensedFinancialInstitution requires a license for all of them, which is a fair reading.
- P02 and P03 cover a service provided by the business or its affiliate where 'either' of them qualifies. The fields describe this disjunction in their docs, so the 'either' is handled at the input level.
- P05 needs both 'as defined in Section 7590.2' AND 'regulated pursuant to Chapter 11.6'. The code collapses these into one Bool, so the conjunction is left to whoever enters the facts.
-/

namespace CaliforniaLaw.BPC.S17605

/-- A business and its status (P01). -/
structure Case where
  /-- The service is provided by the business or its affiliate, and either of them does business
      under a franchise issued by a political subdivision of the state (P02). -/
  localFranchise : Bool := false
  /-- Same, under a license, franchise, certificate or other authorization from the CPUC (P02). -/
  cpucAuthorization : Bool := false
  /-- The service is provided by the business or its affiliate and either is regulated by the
      CPUC (P03). -/
  regulatedByCpuc : Bool := false
  /-- Same, regulated by the Federal Communications Commission (P03). -/
  regulatedByFcc : Bool := false
  /-- Same, regulated by the Federal Energy Regulatory Commission (P03). -/
  regulatedByFerc : Bool := false
  /-- The entity is regulated by the Department of Insurance (P04). -/
  regulatedByInsuranceDept : Bool := false
  /-- The entity is an alarm company operator as defined in Section 7590.2 and regulated under
      Chapter 11.6 of Division 3 (P05). One yes/no field. -/
  alarmCompanyOperator : Bool := false
  /-- The entity is a bank, bank holding company, subsidiary or affiliate of either, credit union
      or other financial institution, licensed under state or federal law (P06). -/
  licensedFinancialInstitution : Bool := false
  /-- The entity is a service contract seller or administrator regulated by the Bureau of
      Electronic and Appliance Repair under Article 4.5 of Chapter 20 of Division 3 (P07). -/
  serviceContractRegulated : Bool := false
  deriving DecidableEq, Repr

/-- Whether the business is exempt from the requirements of this article (P01-P07). Does not
    cover what the article requires. -/
/- "The following are exempt from the requirements of this article: (a) Any service provided by a business or its affiliate where either ... is doing business pursuant to a franchise ... or a license, franchise, certificate, or other authorization issued by the [CPUC]. (b) ... regulated by the CPUC, the FCC, or the FERC. (c) Any entity regulated by the Department of Insurance. (d) Alarm company operators ... (e) A bank ... or other financial institution, licensed under state or federal law. (f) Service contract sellers and service contract administrators regulated by the Bureau of Electronic and Appliance Repair ..."
   Reading: the list is a list of separate exemptions; any one suffices. Within (a) and (b) the "or"s are alternatives. -/
def isExempt (c : Case) : Bool :=
  c.localFranchise || c.cpucAuthorization ||
  c.regulatedByCpuc || c.regulatedByFcc || c.regulatedByFerc ||
  c.regulatedByInsuranceDept || c.alarmCompanyOperator ||
  c.licensedFinancialInstitution || c.serviceContractRegulated

#guard !isExempt {}
#guard isExempt { localFranchise := true }
#guard isExempt { cpucAuthorization := true }
#guard isExempt { regulatedByCpuc := true }
#guard isExempt { regulatedByFcc := true }
#guard isExempt { regulatedByFerc := true }
#guard isExempt { regulatedByInsuranceDept := true }
#guard isExempt { alarmCompanyOperator := true }
#guard isExempt { licensedFinancialInstitution := true }
#guard isExempt { serviceContractRegulated := true }
#guard isExempt { localFranchise := true, regulatedByFcc := true, alarmCompanyOperator := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing applies (P01): no exemption category met
#guard (isExempt {} == false)

-- local franchise (P02): franchise issued by political subdivision
#guard (isExempt {localFranchise := true} == true)

-- CPUC authorization (P02): license or authorization from CPUC
#guard (isExempt {cpucAuthorization := true} == true)

-- regulated by CPUC (P03): regulated by CPUC
#guard (isExempt {regulatedByCpuc := true} == true)

-- regulated by FCC (P03): regulated by FCC
#guard (isExempt {regulatedByFcc := true} == true)

-- regulated by FERC (P03): regulated by FERC
#guard (isExempt {regulatedByFerc := true} == true)

-- Department of Insurance (P04): entity regulated by Department of Insurance
#guard (isExempt {regulatedByInsuranceDept := true} == true)

-- alarm company operator (P05): alarm company operators
#guard (isExempt {alarmCompanyOperator := true} == true)

-- licensed financial institution (P06): bank, credit union or financial institution
#guard (isExempt {licensedFinancialInstitution := true} == true)

-- service contract regulated (P07): service contract sellers/administrators regulated by Bureau
#guard (isExempt {serviceContractRegulated := true} == true)

-- two categories at once (P03 P04): any category exempts
#guard (isExempt {regulatedByFcc := true, regulatedByInsuranceDept := true} == true)

-- all categories (P01 P02 P03 P04 P05 P06 P07): exempt
#guard (isExempt {localFranchise := true, cpucAuthorization := true, regulatedByCpuc := true, regulatedByFcc := true, regulatedByFerc := true, regulatedByInsuranceDept := true, alarmCompanyOperator := true, licensedFinancialInstitution := true, serviceContractRegulated := true} == true)

end CaliforniaLaw.BPC.S17605

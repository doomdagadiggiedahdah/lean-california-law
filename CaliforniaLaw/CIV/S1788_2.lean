/-!
# Civil Code § 1788.2

Status: **passed**

## The law

Stats. 2025, Ch. 200, Sec. 3 (AB 1521, 2025-26 session). In force from 2026-01-01.

**P01** (a) Definitions and rules of construction set forth in this section are applicable for the purpose of this title.

**P02** (b) The term “debt collection” means any act or practice in connection with the collection of covered debts.

**P03** (c) The term “debt collector” means any person who, in the ordinary course of business, regularly, on behalf of that person or others, engages in debt collection.

**P04** The term includes any person who composes and sells, or offers to compose and sell, forms, letters, and other collection media used or intended to be used for debt collection.

**P05** (d) The term “debt” means money, property, or their equivalent that is due or owing
or alleged to be due or owing from a natural person to another person.

**P06** (e) The term “consumer credit transaction” means a transaction between a natural person and another person in which property, services, or money is acquired on credit by that natural person from the other person primarily for personal, family, or household purposes.

**P07** (f) The terms “consumer debt” and “consumer credit” mean money, property, or their equivalent, due or owing or alleged to be due or owing from a natural person by reason of a consumer credit transaction.

**P08** The term “consumer debt” includes a mortgage debt.

**P09** (g) The term “person” means a natural person, partnership, corporation, limited liability company, trust, estate, cooperative, association, or other similar entity.

**P10** (h) (1) Except as provided in Section 1788.18, the term “debtor” means a natural person from whom a debt collector seeks to collect a covered debt that is due and owing or alleged to be due and owing from that person.

**P11** (2) In relation to a covered commercial debt or covered commercial credit, a “debtor” shall mean a natural person who guarantees an obligation related to a covered commercial credit transaction.

**P12** (i) The term “creditor” means a person who extends covered credit to a debtor.

**P13** (j) The term “consumer credit report” means any written, oral, or other communication of any information by a consumer reporting agency bearing on a consumer’s creditworthiness, credit standing, credit capacity, character, general reputation, personal characteristics, or mode of living that is used
or expected to be used or collected in whole or in part for the purpose of serving as a factor in establishing the consumer’s eligibility for (1) credit or insurance to be used primarily for personal, family, or household purposes, or (2) employment purposes, or (3) other purposes authorized under any applicable federal or state law or regulation.

**P14** The term does not include (a) any report containing information solely as to transactions or experiences between the consumer and the person making the report; (b) any authorization or approval of a specific extension of credit directly or indirectly by the issuer of a credit card or similar device; or (c) any report in which a person who has been requested by a third party to make a specific extension of credit directly or indirectly to a consumer conveys that person’s decision with respect to that request, if the third party advises the consumer of the name and address of the person to whom the request was made, and the person makes the disclosures to the
consumer required under any applicable federal or state law or regulation.

**P15** (k) The term “consumer reporting agency” means any person that, for monetary fees, dues, or on a cooperative nonprofit basis, regularly engages, in whole or in part, in the practice of assembling or evaluating consumer credit information or other information on consumers for the purpose of furnishing consumer credit reports to third parties and uses any means or facility for the purpose of preparing or furnishing consumer credit reports.

**P16** (l) The term “covered debt” means a consumer debt or a covered commercial debt.

**P17** (m) The term “covered credit” means consumer credit or covered commercial credit.

**P18** (n) (1) The terms “covered commercial debt” and “covered
commercial credit” mean money due or owing or alleged to be due or owing from a natural person to a lender, a commercial financing provider, as defined in Section 22800 of the Financial Code, or a debt buyer, as defined in Section 1788.50, by reason of one or more covered commercial credit transactions, provided the total amount of all covered commercial credit transactions and all other noncovered commercial credit transactions due and owing by the debtor or other person obligated under the transactions to the same lender, commercial financing provider, or debt buyer is no more than five hundred thousand dollars ($500,000).

**P19** (A) For credit owed to a lender or commercial financing provider, the total value of credit per transaction is determined as of when the transaction is first entered into and is the maximum amount that the creditor is contractually required to provide or make available to the debtor over the life of the transaction or is
the maximum amount that is enumerated in an open-end credit agreement.

**P20** (B) The value of credit for each transaction for a debt buyer is the amount owing or alleged to be owing to the debt buyer when the debt buyer acquires the rights of the lender or commercial financing provider in the commercial credit.

**P21** (2) Notwithstanding any other provision of this section, covered commercial debt does not include either of the following:

**P22** (A) Trade credit.
(B) A commercial financing transaction in which the recipient is a dealer as defined by Section 285 of the Vehicle Code, or an affiliate of the dealer, pursuant to a specific commercial financing offer or commercial open-end credit plan of at least fifty thousand dollars ($50,000), including, but not limited to, a
commercial loan made pursuant to that commercial financing transaction.

**P23** (o) The term “covered commercial credit transaction” means a transaction between a person and another person in which a total value of no more than five hundred thousand dollars ($500,000), is acquired on credit by that person from the other person for use primarily for other than personal, family, or household purposes.

**P24** (p) The term “trade credit” means an extension of credit that meets both of the following conditions:

**P25** (1) The credit is extended by a person whose primary business is the furnishing or provision of goods, materials, equipment, or services.

**P26** (2) The credit is extended in connection with the furnishing or provision of goods, materials, equipment, or services, unless
the transaction is structured as “lease financing” as defined in Section 22800 of the Financial Code.
-/

/-!
## Choices made where the text is open

- In (p)(2), does "unless the transaction is structured as lease financing" attach only to condition (2) or to the whole trade credit definition? The rule attaches it to (2) only; with the header facts the result is the same.
- Must the cap total include the debt's own transaction value? The rule checks both the transaction value and the total against $500,000 separately.
- Does a guarantor need any test other than the ordinary commercial-debt test? The rule applies the same test (debtorIsGuarantor is not used).
- Must a commercial debt be owed to a lender, commercial financing provider or debt buyer? The rule says yes; a creditor kind of other is not covered commercial debt.
- The dealer exclusion is called a "commercial financing transaction"; the rule does not check any further definition and uses only the dealer flag and the $50,000 threshold ("at least", so exactly $50,000 is excluded).
- Does the media-selling limb of "debt collector" need regular collecting? Read as no.
- Does a person who regularly collects only non-covered debts count as a debt collector? Read as no, since debt collection is defined by covered debts.
- Whether trade credit or the dealer exclusion can also remove a consumer debt: read as no, they only limit covered commercial debt.
- Header gap: no field says the debtor under (h)(1) is a person from whom a collector seeks payment, or the Section 1788.18 exception; not modelled.
- Commercial debt owed to a lender by a natural person who is neither the borrower nor a guarantor: P11 limits "debtor" to guarantors for commercial debt, but P18 says only "from a natural person", so whether it is covered depends on the reading.
- Dealer exclusion (P22(B)) when the creditor is a debt buyer rather than the original commercial financing party.
-/

/-!
## Points a checker marked as unclear or missing

- P26 - the 'unless ... lease financing' clause is attached to condition (2), so lease-financed transactions are not trade credit; a fair reading.
- P04 - the media-seller limb is read as not requiring regular collecting; fair.
- P10 - the Section 1788.18 exception to 'debtor' and P13-P15 consumer credit report / consumer reporting agency definitions are not modeled.
-/

namespace CaliforniaLaw.CIV.S1788_2

/-- Who the money is owed to (P18). -/
inductive CreditorKind where
  /-- A lender (P18). -/
  | lender
  /-- A commercial financing provider as defined in Fin. Code 22800 (P18). -/
  | commercialFinancingProvider
  /-- A debt buyer as defined in Civ. Code 1788.50 (P18, P20). -/
  | debtBuyer
  /-- Any other person. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one debt, to decide whether it is a "covered debt" (P16). -/
structure Case where
  /-- The money or property is owed or alleged to be owed by a natural person (P05). -/
  owedByNaturalPerson : Bool := true
  /-- The amount is owed or alleged owed by reason of a credit transaction, i.e. property, services or money acquired on credit (P06, P07, P18, P23). False for obligations that do not come from a credit transaction (for example a tort judgment or a sanction). -/
  arisesFromCreditTransaction : Bool := true
  /-- The owing person is a natural person who guarantees an obligation related to a covered commercial credit transaction (P11). -/
  debtorIsGuarantor : Bool := false
  /-- The credit was acquired by a natural person primarily for personal, family or household purposes, i.e. a consumer credit transaction (P06). Mortgage debt of this kind counts (P08). False means primarily for other purposes. -/
  primarilyPersonalFamilyHousehold : Bool := false
  /-- Kind of creditor the debt is owed to (P18). -/
  creditorKind : CreditorKind := CreditorKind.other
  /-- Value in cents of THIS credit transaction, for a non-consumer transaction, fixed under P19/P20, NOT the current balance: for a lender or commercial financing provider, the maximum amount the creditor must provide over the life of the transaction, or the maximum stated in an open-end agreement, as of when the transaction was first entered into (P19); for a debt buyer, the amount owing or alleged owing when the debt buyer acquired the rights (P20). Used with P23. -/
  transactionValueCents : Nat := 0
  /-- Total in cents of the values of ALL commercial credit transactions (covered and not covered) owed to the same lender, commercial financing provider or debt buyer by the debtor or any other person obligated under them. Each transaction is valued by the P19/P20 rule (maximum contractual or open-end amount fixed at entry; for a debt buyer, the amount owing when acquired), not by the balance now outstanding (P18, P19, P20). -/
  totalCommercialCreditToSameCreditorCents : Nat := 0
  /-- The credit was extended by a person whose primary business is furnishing or providing goods, materials, equipment or services (P25). -/
  creditorPrimaryBusinessGoodsOrServices : Bool := false
  /-- The credit was extended in connection with furnishing or providing goods, materials, equipment or services (P26). -/
  extendedInConnectionWithGoodsOrServices : Bool := false
  /-- The transaction is structured as "lease financing" under Fin. Code 22800 (P26). -/
  structuredAsLeaseFinancing : Bool := false
  /-- A commercial financing transaction whose recipient is a dealer (Veh. Code 285) or a dealer's affiliate (P22). -/
  recipientIsDealerOrAffiliate : Bool := false
  /-- Size in cents of the specific commercial financing offer or commercial open-end credit plan under which a dealer/affiliate transaction was made; 0 if none (P22). -/
  dealerOfferOrPlanCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one person, to decide whether they are a "debt collector" (P03, P04). The debts they collect are listed so that whether each is a covered debt is decided by the section's own tests. -/
structure Collector where
  /-- Is a person: natural person, partnership, corporation, LLC, trust, estate, cooperative, association or similar entity (P09). -/
  isPerson : Bool := true
  /-- Any act or practice in connection with collection of the debts in `debtsCollected`, done in the ordinary course of business and regularly, for itself or for others (P02, P03). This says nothing about whether those debts are covered debts; that is decided from the Case entries. -/
  collectsRegularlyInOrdinaryCourse : Bool := false
  /-- The debts the person collects in that regular activity, one Case per debt (P03, P16). -/
  debtsCollected : List Case := []
  /-- Composes and sells, or offers to compose and sell, forms, letters or other collection media used or intended for debt collection (P04). -/
  sellsCollectionMedia : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the 500,000 dollar cap in cents. -/
def capCents : Nat := 50000000

/-- Helper: the 50,000 dollar dealer threshold in cents. -/
def dealerThresholdCents : Nat := 5000000

/-- Helper: a consumer debt. -/
/- (f) "'consumer debt' ... mean money, property, or their equivalent, due or owing or alleged to be due or owing
   from a natural person by reason of a consumer credit transaction." (e) a consumer credit transaction is
   acquired on credit by a natural person "primarily for personal, family, or household purposes".
   "The term 'consumer debt' includes a mortgage debt." (the header's primarilyPersonalFamilyHousehold covers it) -/
def isConsumerDebt (c : Case) : Bool :=
  c.owedByNaturalPerson && c.arisesFromCreditTransaction && c.primarilyPersonalFamilyHousehold

/-- Helper: trade credit. -/
/- (p) "'trade credit' means an extension of credit that meets both of the following conditions: (1) The credit is
   extended by a person whose primary business is the furnishing or provision of goods, materials, equipment, or
   services. (2) The credit is extended in connection with the furnishing or provision of goods, materials,
   equipment, or services, unless the transaction is structured as 'lease financing'".
   Reading: the "unless" attaches to condition (2), so lease financing fails condition (2). -/
def isTradeCredit (c : Case) : Bool :=
  c.creditorPrimaryBusinessGoodsOrServices
    && c.extendedInConnectionWithGoodsOrServices && !c.structuredAsLeaseFinancing

/-- Helper: the dealer exclusion. -/
/- (n)(2)(B) "A commercial financing transaction in which the recipient is a dealer ... or an affiliate of the
   dealer, pursuant to a specific commercial financing offer or commercial open-end credit plan of at least fifty
   thousand dollars ($50,000)". "At least" means 50,000 itself is excluded. -/
def isDealerExcluded (c : Case) : Bool :=
  c.recipientIsDealerOrAffiliate && decide (c.dealerOfferOrPlanCents ≥ dealerThresholdCents)

/-- Helper: a covered commercial debt. -/
/- (n)(1) "money due or owing or alleged to be due or owing from a natural person to a lender, a commercial
   financing provider ..., or a debt buyer ... by reason of one or more covered commercial credit transactions,
   provided the total amount of all covered commercial credit transactions and all other noncovered commercial
   credit transactions due and owing by the debtor or other person obligated ... to the same lender, commercial
   financing provider, or debt buyer is no more than five hundred thousand dollars ($500,000)."
   (o) a covered commercial credit transaction is for no more than $500,000, for other than personal, family or
   household use. (h)(2) a guarantor who is a natural person is a debtor; the same tests apply to the guarantor.
   (n)(2) "Notwithstanding any other provision ... covered commercial debt does not include ... Trade credit"
   or the dealer transaction. -/
def isCommercialDebt (c : Case) : Bool :=
  c.owedByNaturalPerson && c.arisesFromCreditTransaction && !c.primarilyPersonalFamilyHousehold
    && (c.creditorKind != CreditorKind.other)
    && decide (c.transactionValueCents ≤ capCents)
    && decide (c.totalCommercialCreditToSameCreditorCents ≤ capCents)
    && !isTradeCredit c && !isDealerExcluded c

/-- 1 if the debt in the case is a "covered debt" (consumer debt, including mortgage debt, or covered commercial debt incl. guarantor debtors, within the $500,000 cap and outside the trade credit and dealer exclusions), else 0. Does not cover whether the debt is actually due, or whether any particular collection act is lawful. -/
/- (l) "The term 'covered debt' means a consumer debt or a covered commercial debt." -/
def isCoveredDebt (c : Case) : Nat :=
  if isConsumerDebt c || isCommercialDebt c then 1 else 0

/-- 1 if the person is a "debt collector" under this section, else 0. Does not cover whether any act was lawful. Collector is separate from Case; its debts are Case values. -/
/- (c) "'debt collector' means any person who, in the ordinary course of business, regularly, on behalf of that
   person or others, engages in debt collection. The term includes any person who composes and sells, or offers to
   compose and sell, forms, letters, and other collection media used or intended to be used for debt collection."
   (b) debt collection is acts in connection with collecting covered debts, so at least one collected debt must be
   covered. The media seller limb is read as needing no regular collecting. -/
def isDebtCollector (c : Collector) : Nat :=
  if c.isPerson
      && ((c.collectsRegularlyInOrdinaryCourse && c.debtsCollected.any (fun d => isCoveredDebt d == 1))
          || c.sellsCollectionMedia)
  then 1 else 0

def consumerCase : Case := { primarilyPersonalFamilyHousehold := true }
def commercialCase : Case := { creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000 }

#guard isCoveredDebt consumerCase = 1
#guard isCoveredDebt { consumerCase with owedByNaturalPerson := false } = 0
#guard isCoveredDebt { consumerCase with arisesFromCreditTransaction := false } = 0
#guard isCoveredDebt commercialCase = 1
#guard isCoveredDebt { commercialCase with creditorKind := CreditorKind.other } = 0
#guard isCoveredDebt { commercialCase with transactionValueCents := 50000000, totalCommercialCreditToSameCreditorCents := 50000000 } = 1
#guard isCoveredDebt { commercialCase with transactionValueCents := 50000001, totalCommercialCreditToSameCreditorCents := 50000001 } = 0
#guard isCoveredDebt { commercialCase with totalCommercialCreditToSameCreditorCents := 50000001 } = 0
#guard isCoveredDebt { commercialCase with creditorPrimaryBusinessGoodsOrServices := true, extendedInConnectionWithGoodsOrServices := true } = 0
#guard isCoveredDebt { commercialCase with creditorPrimaryBusinessGoodsOrServices := true, extendedInConnectionWithGoodsOrServices := true, structuredAsLeaseFinancing := true } = 1
#guard isCoveredDebt { commercialCase with recipientIsDealerOrAffiliate := true, dealerOfferOrPlanCents := 5000000 } = 0
#guard isCoveredDebt { commercialCase with recipientIsDealerOrAffiliate := true, dealerOfferOrPlanCents := 4999999 } = 1
#guard isCoveredDebt { commercialCase with debtorIsGuarantor := true, creditorKind := CreditorKind.debtBuyer } = 1
#guard isDebtCollector { collectsRegularlyInOrdinaryCourse := true, debtsCollected := [consumerCase] } = 1
#guard isDebtCollector { collectsRegularlyInOrdinaryCourse := true, debtsCollected := [{ consumerCase with owedByNaturalPerson := false }] } = 0
#guard isDebtCollector { collectsRegularlyInOrdinaryCourse := false, debtsCollected := [consumerCase] } = 0
#guard isDebtCollector { collectsRegularlyInOrdinaryCourse := true, debtsCollected := [] } = 0
#guard isDebtCollector { sellsCollectionMedia := true } = 1
#guard isDebtCollector { isPerson := false, sellsCollectionMedia := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer debt, other creditor (P06 P07 P16): consumer credit transaction by natural person
#guard (isCoveredDebt {primarilyPersonalFamilyHousehold := true} == 1)

-- consumer purpose but owed by non-natural person (P06 P07 P16): consumer debt must be owed by a natural person
#guard (isCoveredDebt {owedByNaturalPerson := false, primarilyPersonalFamilyHousehold := true} == 0)

-- not from credit transaction (P07 P16 P18): consumer debt arises by reason of consumer credit transaction
#guard (isCoveredDebt {arisesFromCreditTransaction := false, primarilyPersonalFamilyHousehold := true} == 0)

-- consumer debt over $500,000 (P07 P16): cap applies only to commercial debt
#guard (isCoveredDebt {primarilyPersonalFamilyHousehold := true, creditorKind := CreditorKind.lender, transactionValueCents := 60000000, totalCommercialCreditToSameCreditorCents := 60000000} == 1)

-- consumer debt with trade-credit facts (P07 P16 P21): trade credit exclusion only limits covered commercial debt
#guard (isCoveredDebt {primarilyPersonalFamilyHousehold := true, creditorPrimaryBusinessGoodsOrServices := true, extendedInConnectionWithGoodsOrServices := true} == 1)

-- commercial, lender, well under cap (P18 P23): $100,000 owed to lender
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 10000000, totalCommercialCreditToSameCreditorCents := 10000000} == 1)

-- commercial, total exactly $500,000 (P18 P23): no more than $500,000
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 50000000, totalCommercialCreditToSameCreditorCents := 50000000} == 1)

-- commercial, total $500,000.01 (P18): total over $500,000
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 10000000, totalCommercialCreditToSameCreditorCents := 50000001} == 0)

-- commercial, transaction $500,000.01 (P18 P23): over the cap
#guard (isCoveredDebt {creditorKind := CreditorKind.commercialFinancingProvider, transactionValueCents := 50000001, totalCommercialCreditToSameCreditorCents := 50000001} == 0)

-- commercial, debt buyer under cap (P18 P20): debt buyer is listed creditor
#guard (isCoveredDebt {creditorKind := CreditorKind.debtBuyer, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000} == 1)

-- commercial, other creditor (P18): must be owed to lender, CFP or debt buyer
#guard (isCoveredDebt {creditorKind := CreditorKind.other, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000} == 0)

-- commercial, guarantor debtor (P11 P18): guarantor natural person owing covered commercial debt
#guard (isCoveredDebt {debtorIsGuarantor := true, creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000} == 1)

-- trade credit excluded (P21 P22 P24 P25 P26): both trade credit conditions met
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000, creditorPrimaryBusinessGoodsOrServices := true, extendedInConnectionWithGoodsOrServices := true} == 0)

-- trade-credit facts but lease financing (P26): lease financing is not trade credit
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000, creditorPrimaryBusinessGoodsOrServices := true, extendedInConnectionWithGoodsOrServices := true, structuredAsLeaseFinancing := true} == 1)

-- goods seller, credit not tied to goods (P24 P26): trade credit needs both conditions
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000, creditorPrimaryBusinessGoodsOrServices := true} == 1)

-- dealer plan exactly $50,000 (P22): at least $50,000 excluded
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000, recipientIsDealerOrAffiliate := true, dealerOfferOrPlanCents := 5000000} == 0)

-- dealer plan $49,999.99 (P22): under $50,000 not excluded
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000, recipientIsDealerOrAffiliate := true, dealerOfferOrPlanCents := 4999999} == 1)

-- dealer plan $50,000.01 (P22): over $50,000 excluded
#guard (isCoveredDebt {creditorKind := CreditorKind.lender, transactionValueCents := 1000000, totalCommercialCreditToSameCreditorCents := 1000000, recipientIsDealerOrAffiliate := true, dealerOfferOrPlanCents := 5000001} == 0)

-- collector of consumer debts (P02 P03): regularly collects covered debt
#guard (isDebtCollector {collectsRegularlyInOrdinaryCourse := true, debtsCollected := [{primarilyPersonalFamilyHousehold := true}]} == 1)

-- collector of non-covered debts only (P02 P03): debt collection means collection of covered debts
#guard (isDebtCollector {collectsRegularlyInOrdinaryCourse := true, debtsCollected := [{arisesFromCreditTransaction := false, primarilyPersonalFamilyHousehold := true}]} == 0)

-- mixed covered and non-covered debts (P02 P03): one covered debt suffices
#guard (isDebtCollector {collectsRegularlyInOrdinaryCourse := true, debtsCollected := [{creditorKind := CreditorKind.other, transactionValueCents := 100, totalCommercialCreditToSameCreditorCents := 100}, {primarilyPersonalFamilyHousehold := true}]} == 1)

-- not regular collector (P03): must regularly engage in ordinary course
#guard (isDebtCollector {collectsRegularlyInOrdinaryCourse := false, debtsCollected := [{primarilyPersonalFamilyHousehold := true}]} == 0)

-- sells collection forms only (P04): composes and sells collection media
#guard (isDebtCollector {sellsCollectionMedia := true} == 1)

-- not a person, sells forms (P04 P09): must be a person
#guard (isDebtCollector {isPerson := false, sellsCollectionMedia := true} == 0)

end CaliforniaLaw.CIV.S1788_2

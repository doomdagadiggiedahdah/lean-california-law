/-!
# Commercial Code § 9103

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 35 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (a) In this section:
(1) “Purchase money collateral” means goods or software that secures a purchase money obligation incurred with respect to that collateral.

**P02** (2) “Purchase money obligation” means an obligation of an obligor incurred as all or part of the price of the collateral or for value given to enable the debtor to acquire rights in or the use of the collateral if the value is in fact
so used.

**P03** (b) A security interest in goods is a purchase money security interest as follows:

**P04** (1) To the extent that the goods are purchase money collateral with respect to that security interest.

**P05** (2) If the security interest is in inventory that is or was purchase money collateral, also to the extent that the security interest secures a purchase money obligation incurred with respect to other inventory in which the secured party holds or held a purchase money security interest.

**P06** (3) Also to the extent that the security interest secures a purchase money obligation incurred with respect to software in which the secured party holds or held a purchase money security interest.

**P07** (c) A security
interest in software is a purchase money security interest to the extent that the security interest also secures a purchase money obligation incurred with respect to goods in which the secured party holds or held a purchase money security interest if both of the following conditions are satisfied:

**P08** (1) The debtor acquired its interest in the software in an integrated transaction in which it acquired an interest in the goods.

**P09** (2) The debtor acquired its interest in the software for the principal purpose of using the software in the goods.

**P10** (d) The security interest of a consignor in goods that are the subject of a consignment is a purchase money security interest in inventory.

**P11** (e) In a transaction other than a consumer-goods transaction, if the extent to
which a security interest is a purchase money security interest depends on the application of a payment to a particular obligation, the payment must be applied as follows:

**P12** (1) In accordance with any reasonable method of application to which the parties agree.

**P13** (2) In the absence of the parties’ agreement to a reasonable method, in accordance with any intention of the obligor manifested at or before the time of payment.

**P14** (3) In the absence of an agreement to a reasonable method and a timely manifestation of the obligor’s intention, in the following order:

**P15** (A) To obligations that are not secured.

**P16** (B) If more than one obligation is secured, to obligations secured by purchase money security
interests in the order in which those obligations were incurred.

**P17** (f) In a transaction other than a consumer-goods transaction, a purchase money security interest does not lose its status as such, even if any of the following conditions are satisfied:

**P18** (1) The purchase money collateral also secures an obligation that is not a purchase money obligation.

**P19** (2) Collateral that is not purchase money collateral also secures the purchase money obligation.

**P20** (3) The purchase money obligation has been renewed, refinanced, consolidated, or restructured.

**P21** (g) In a transaction other than a consumer-goods transaction, a secured party claiming a purchase money security interest has the burden of establishing
the extent to which the security interest is a purchase money security interest.

**P22** (h) The limitation of the rules in subdivisions (e), (f), and (g) to transactions other than consumer-goods transactions is intended to leave to the court the determination of the proper rules in consumer-goods transactions.

**P23** The court may not infer from that limitation the nature of the proper rule in consumer-goods transactions and may continue to apply established approaches.
-/

/-!
## Choices made where the text is open

- Software collateral and (b)(1): subdivision (b) speaks of "a security interest in goods" and (c) is the only subdivision that makes a software interest purchase money. I therefore did not let a software interest qualify through its own purchase money obligation alone. A person should confirm, since (a)(1) says purchase money collateral can be "goods or software".
- (b)(3) and (d) are read as applying to goods only (not software collateral).
- Consumer-goods transactions (P22, P23): the section leaves the rule to the court. keepsPurchaseMoneyStatus returns false there, which means "not decided by this section", not "status is lost".
- The extent ("to the extent that") of a purchase money security interest is not modelled; only whether it is one to some extent.
- Payment application (P11 to P16) and burden of proof (P21) are not modelled because the header has no facts for them.
- Whether a consignor's interest in software (not goods) can be a consignment under (d) is not addressed; I treated (d) as goods only.
- Software collateral securing only its own price (no goods obligation): software is "purchase money collateral" under (a)(1), but (c) makes a software interest PMSI only via goods; not clearly settled by the words.
- PMSI with none of the (f) events, especially in a consumer-goods transaction: (f) speaks only to the listed events, so the result is not fixed by the section.
-/

/-!
## Points a checker marked as unclear or missing

- keepsPurchaseMoneyStatus returns false for consumer-goods transactions; P22-P23 leave that question to the court rather than deciding status is lost. 'false' here can only mean '(f) does not establish it', which matches the docstring, but it should not be read as a loss of status.
- P05's precondition (inventory that is or was purchase money collateral) is bundled into the single fact securesObligationForOtherPMInventory rather than checked separately; acceptable as long as callers set it correctly.
- Payment-application order (P11-P16: agreed reasonable method, then obligor's timely manifested intention, then unsecured first and PMSI-secured obligations in order incurred) is not modeled; no facts for agreement reasonableness, timing of manifestation, or obligations.
- Extent ('to the extent') of PMSI status is not modeled; the code only answers whether the interest is a PMSI to some extent.
- Burden of proof in non-consumer-goods transactions (P21) is not modeled.
-/

namespace CaliforniaLaw.COM.S9103

/-- Kind of collateral. (P01, P03, P07) -/
inductive CollateralKind where
  /-- Goods that are inventory. -/
  | inventory
  /-- Goods that are not inventory. -/
  | otherGoods
  /-- Software. -/
  | software
  deriving DecidableEq, Repr

/-- Facts about one security interest. -/
structure Case where
  /-- Kind of collateral the security interest is in. (P03, P07) -/
  collateral : CollateralKind := CollateralKind.otherGoods
  /-- The secured party is a consignor and the goods are the subject of a consignment. (P10) -/
  isConsignment : Bool := false
  /-- The security interest secures an obligation incurred as all or part of the price of the collateral, or as value given to enable the debtor to acquire rights in or use of the collateral, and the value was in fact so used. (P01, P02, P04) -/
  securesPurchaseMoneyObligationForThisCollateral : Bool := false
  /-- The goods are inventory that is or was purchase money collateral, and the interest also secures a purchase money obligation incurred for other inventory in which the secured party holds or held a purchase money security interest. (P05) -/
  securesObligationForOtherPMInventory : Bool := false
  /-- The interest in goods also secures a purchase money obligation incurred for software in which the secured party holds or held a purchase money security interest. (P06) -/
  securesObligationForPMSoftware : Bool := false
  /-- The interest in software also secures a purchase money obligation incurred for goods in which the secured party holds or held a purchase money security interest. (P07) -/
  securesObligationForPMGoods : Bool := false
  /-- The debtor acquired its interest in the software in an integrated transaction in which it acquired an interest in the goods. (P08) -/
  softwareIntegratedWithGoods : Bool := false
  /-- The debtor acquired the software for the principal purpose of using it in the goods. (P09) -/
  softwarePrincipalPurposeInGoods : Bool := false
  /-- The transaction is a consumer-goods transaction. (P11, P17, P21, P22) -/
  consumerGoodsTransaction : Bool := false
  /-- The security interest was a purchase money security interest before any of the later events below. (P17) -/
  wasPurchaseMoneySecurityInterest : Bool := false
  /-- The purchase money collateral also secures an obligation that is not a purchase money obligation. (P18) -/
  collateralAlsoSecuresNonPurchaseMoney : Bool := false
  /-- Collateral that is not purchase money collateral also secures the purchase money obligation. (P19) -/
  nonPMCollateralAlsoSecures : Bool := false
  /-- The purchase money obligation was renewed, refinanced, consolidated, or restructured. (P20) -/
  obligationRenewedOrRestructured : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the collateral is goods (inventory or other goods), not software. -/
def isGoodsKind (k : CollateralKind) : Bool :=
  match k with
  | CollateralKind.software => false
  | _ => true

/-- True if the security interest is a purchase money security interest to at least some extent under subdivisions (b) to (d) (collateral, inventory, software, and consignment rules). Does not cover how much of it is purchase money, payment application, or burden of proof. (P03-P10) -/
/- "(b) A security interest in goods is a purchase money security interest as follows: (1) To the extent that the goods are purchase money collateral with respect to that security interest. (2) If the security interest is in inventory that is or was purchase money collateral, also to the extent that the security interest secures a purchase money obligation incurred with respect to other inventory in which the secured party holds or held a purchase money security interest. (3) Also to the extent that the security interest secures a purchase money obligation incurred with respect to software in which the secured party holds or held a purchase money security interest."
   "(c) A security interest in software is a purchase money security interest to the extent that the security interest also secures a purchase money obligation incurred with respect to goods in which the secured party holds or held a purchase money security interest if both of the following conditions are satisfied: (1) The debtor acquired its interest in the software in an integrated transaction in which it acquired an interest in the goods. (2) The debtor acquired its interest in the software for the principal purpose of using the software in the goods."
   "(d) The security interest of a consignor in goods that are the subject of a consignment is a purchase money security interest in inventory."
   Reading: (b) and (d) apply to goods only; software qualifies only through (c) (both conditions required). -/
def isPurchaseMoneySecurityInterest (c : Case) : Bool :=
  let goods := isGoodsKind c.collateral
  let b1 := goods && c.securesPurchaseMoneyObligationForThisCollateral
  let b2 := (c.collateral == CollateralKind.inventory) && c.securesObligationForOtherPMInventory
  let b3 := goods && c.securesObligationForPMSoftware
  let sw := (c.collateral == CollateralKind.software) && c.securesObligationForPMGoods
              && c.softwareIntegratedWithGoods && c.softwarePrincipalPurposeInGoods
  let d := goods && c.isConsignment
  b1 || b2 || b3 || sw || d

/-- True if an interest that was a purchase money security interest keeps that status despite the listed later events (non-purchase-money obligation, non-purchase-money collateral, renewal or restructuring). Under (f) this applies only outside consumer-goods transactions; for consumer-goods transactions the section leaves the answer to the court, so return false. Also false if it was not a purchase money security interest. (P17-P20, P22-P23) -/
/- "(f) In a transaction other than a consumer-goods transaction, a purchase money security interest does not lose its status as such, even if any of the following conditions are satisfied: (1) The purchase money collateral also secures an obligation that is not a purchase money obligation. (2) Collateral that is not purchase money collateral also secures the purchase money obligation. (3) The purchase money obligation has been renewed, refinanced, consolidated, or restructured."
   Reading: the status is kept whether or not any of the events happened, so the event facts do not change the answer. -/
def keepsPurchaseMoneyStatus (c : Case) : Bool :=
  c.wasPurchaseMoneySecurityInterest && !c.consumerGoodsTransaction

#guard isPurchaseMoneySecurityInterest { } == false
#guard isPurchaseMoneySecurityInterest { securesPurchaseMoneyObligationForThisCollateral := true } == true
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.inventory, securesPurchaseMoneyObligationForThisCollateral := true } == true
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.software, securesPurchaseMoneyObligationForThisCollateral := true } == false
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.inventory, securesObligationForOtherPMInventory := true } == true
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.otherGoods, securesObligationForOtherPMInventory := true } == false
#guard isPurchaseMoneySecurityInterest { securesObligationForPMSoftware := true } == true
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.software, securesObligationForPMGoods := true, softwareIntegratedWithGoods := true, softwarePrincipalPurposeInGoods := true } == true
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.software, securesObligationForPMGoods := true, softwareIntegratedWithGoods := true, softwarePrincipalPurposeInGoods := false } == false
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.software, securesObligationForPMGoods := true, softwareIntegratedWithGoods := false, softwarePrincipalPurposeInGoods := true } == false
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.software, securesObligationForPMGoods := false, softwareIntegratedWithGoods := true, softwarePrincipalPurposeInGoods := true } == false
#guard isPurchaseMoneySecurityInterest { collateral := CollateralKind.inventory, isConsignment := true } == true
#guard keepsPurchaseMoneyStatus { wasPurchaseMoneySecurityInterest := true } == true
#guard keepsPurchaseMoneyStatus { wasPurchaseMoneySecurityInterest := true, collateralAlsoSecuresNonPurchaseMoney := true, nonPMCollateralAlsoSecures := true, obligationRenewedOrRestructured := true } == true
#guard keepsPurchaseMoneyStatus { wasPurchaseMoneySecurityInterest := true, consumerGoodsTransaction := true } == false
#guard keepsPurchaseMoneyStatus { wasPurchaseMoneySecurityInterest := false, obligationRenewedOrRestructured := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goods securing own price (P01 P02 P04): (b)(1)
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.otherGoods, securesPurchaseMoneyObligationForThisCollateral := true} == true)

-- goods, no PM obligation (P04): no ground in (b)-(d)
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.otherGoods} == false)

-- inventory securing own price (P04): inventory is goods, (b)(1)
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.inventory, securesPurchaseMoneyObligationForThisCollateral := true} == true)

-- inventory cross-collateral (P05): (b)(2)
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.inventory, securesObligationForOtherPMInventory := true} == true)

-- goods securing PM software obligation (P06): (b)(3)
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.otherGoods, securesObligationForPMSoftware := true} == true)

-- consignment (P10): (d) consignor's interest is PMSI
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.inventory, isConsignment := true} == true)

-- consignment of other goods (P10): (d) applies to goods subject of consignment
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.otherGoods, isConsignment := true} == true)

-- software, both conditions (P07 P08 P09): (c) satisfied
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.software, securesObligationForPMGoods := true, softwareIntegratedWithGoods := true, softwarePrincipalPurposeInGoods := true} == true)

-- software, not integrated (P07 P08): (c)(1) fails
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.software, securesObligationForPMGoods := true, softwarePrincipalPurposeInGoods := true} == false)

-- software, wrong purpose (P07 P09): (c)(2) fails
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.software, securesObligationForPMGoods := true, softwareIntegratedWithGoods := true} == false)

-- software, no PM goods obligation (P07): (c) needs also securing PM goods obligation
#guard (isPurchaseMoneySecurityInterest {collateral := CollateralKind.software, softwareIntegratedWithGoods := true, softwarePrincipalPurposeInGoods := true} == false)

-- keeps despite non-PM obligation (P17 P18): (f)(1)
#guard (keepsPurchaseMoneyStatus {wasPurchaseMoneySecurityInterest := true, collateralAlsoSecuresNonPurchaseMoney := true} == true)

-- keeps despite extra collateral (P17 P19): (f)(2)
#guard (keepsPurchaseMoneyStatus {wasPurchaseMoneySecurityInterest := true, nonPMCollateralAlsoSecures := true} == true)

-- keeps despite refinancing (P17 P20): (f)(3)
#guard (keepsPurchaseMoneyStatus {wasPurchaseMoneySecurityInterest := true, obligationRenewedOrRestructured := true} == true)

-- keeps despite all three (P17 P18 P19 P20): any of the conditions
#guard (keepsPurchaseMoneyStatus {wasPurchaseMoneySecurityInterest := true, collateralAlsoSecuresNonPurchaseMoney := true, nonPMCollateralAlsoSecures := true, obligationRenewedOrRestructured := true} == true)

-- consumer-goods refinancing (P17 P22 P23): (f) excludes consumer-goods transactions; left to court
#guard (keepsPurchaseMoneyStatus {wasPurchaseMoneySecurityInterest := true, consumerGoodsTransaction := true, obligationRenewedOrRestructured := true} == false)

-- never PMSI (P17): no status to keep
#guard (keepsPurchaseMoneyStatus {collateralAlsoSecuresNonPurchaseMoney := true} == false)

end CaliforniaLaw.COM.S9103

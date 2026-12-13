/-!
# Commercial Code § 7202

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A warehouse receipt need not be in any particular form.

**P02** (b) Unless a warehouse receipt provides for each of the following, the warehouse is liable for damages caused to a person injured by its omission:

**P03** (1) a statement of the location of the warehouse facility where the goods are stored;

**P04** (2) the date of issue of the receipt;

**P05** (3) the unique identification code of the receipt;

**P06** (4) a statement whether the goods received will be delivered to the bearer, to a named person, or to a named person or its order;

**P07** (5) the rate of storage and handling charges, unless goods are stored under a field warehousing arrangement, in which case a statement of that fact is
sufficient on a nonnegotiable receipt;

**P08** (6) a description of the goods or the packages containing them;

**P09** (7) the signature of the warehouse or its agent;

**P10** (8) if the receipt is issued for goods that the warehouse owns, either solely, jointly, or in common with others, a statement of the fact of that ownership; and

**P11** (9) a statement of the amount of advances made and of liabilities incurred for which the warehouse claims a lien or security interest, unless the precise amount of advances made or liabilities incurred, at the time of the issue of the receipt, is unknown to the warehouse or to its agent that issued the receipt, in which case a statement of the fact that advances have been made or liabilities incurred and the purpose of the advances or liabilities is sufficient.

**P12** (c) A warehouse may insert in its receipt any terms that are not contrary to the provisions of this code
and do not impair its obligation of delivery under Section 7403 or its duty of care under Section 7204.

**P13** Any contrary provision is ineffective.
-/

/-!
## Choices made where the text is open

- (b)(8) and (b)(9) are only counted as missing when the warehouse owns the goods or claims a lien; I read each as conditional on that fact.
- (b)(5): the field-warehousing statement counts as sufficient only if the goods are field warehoused, the receipt is nonnegotiable, and the statement is present. If the receipt is negotiable, the rate is still required.
- Liability is the full damages figure when any term is missing and a person was injured by the omission; the header has no fact tying the injury to a specific missing term, so I did not check that.
- The (c) rule (other terms allowed unless contrary to the code or impairing delivery or care duties) and "any contrary provision is ineffective" are not modelled; the header has no facts for them.
- Field warehousing on a negotiable receipt with no rate stated: "unless goods are stored under a field warehousing arrangement" may excuse the rate entirely, or the statement may be sufficient only on nonnegotiable receipts, leaving the rate required.
- Whether (b)(9) requires any statement when the warehouse claims no lien or security interest at all (claimsLien false).
-/

/-!
## Points a checker marked as unclear or missing

- (c) / P12-P13 (other terms are ineffective if contrary to the code or if they impair the 7403 delivery or 7204 care duties) and (a) / P01 (no particular form) are not modelled.
-/

namespace CaliforniaLaw.COM.S7202

/-- One warehouse receipt and the injury, from COM 7202. -/
structure Case where
  /-- (b)(1) P03: receipt states the location of the warehouse facility where goods are stored. -/
  hasLocation : Bool := false
  /-- (b)(2) P04: receipt states its date of issue. -/
  hasIssueDate : Bool := false
  /-- (b)(3) P05: receipt states its unique identification code. -/
  hasIdCode : Bool := false
  /-- (b)(4) P06: receipt states whether goods will be delivered to bearer, a named person, or a named person or its order. -/
  hasDeliveryStatement : Bool := false
  /-- (b)(5) P07: receipt states the rate of storage and handling charges. -/
  hasRate : Bool := false
  /-- (b)(5) P07: goods are stored under a field warehousing arrangement. -/
  fieldWarehousing : Bool := false
  /-- (b)(5) P07: the receipt is nonnegotiable. -/
  nonnegotiable : Bool := false
  /-- (b)(5) P07: receipt states the fact of field warehousing. -/
  statesFieldWarehousing : Bool := false
  /-- (b)(6) P08: receipt describes the goods or the packages containing them. -/
  hasDescription : Bool := false
  /-- (b)(7) P09: receipt bears the signature of the warehouse or its agent. -/
  hasSignature : Bool := false
  /-- (b)(8) P10: the warehouse owns the goods, solely, jointly, or in common with others. -/
  warehouseOwnsGoods : Bool := false
  /-- (b)(8) P10: receipt states the fact of that ownership. -/
  statesOwnership : Bool := false
  /-- (b)(9) P11: the warehouse claims a lien or security interest for advances made or liabilities incurred. -/
  claimsLien : Bool := false
  /-- (b)(9) P11: receipt states the amount of advances and liabilities. -/
  statesLienAmount : Bool := false
  /-- (b)(9) P11: the precise amount of advances/liabilities at issue was unknown to the warehouse or its issuing agent. -/
  lienAmountUnknown : Bool := false
  /-- (b)(9) P11: receipt states the fact that advances/liabilities exist and their purpose. -/
  statesLienFactAndPurpose : Bool := false
  /-- P02: a person was injured by the omission of a required term. -/
  personInjuredByOmission : Bool := false
  /-- P02: damages caused to that person by the omission, in cents. -/
  damagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Count 1 for true, 0 for false. -/
def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Number of required terms (b)(1)-(b)(9) the receipt fails to provide, counting the exceptions
in (b)(5), (b)(8), (b)(9) as satisfying them. Range 0..9. Does not cover liability. -/
-- (b) "Unless a warehouse receipt provides for each of the following ..."
-- (1)-(4), (6), (7): plain presence of the statement.
-- (5) "the rate of storage and handling charges, unless goods are stored under a field warehousing
-- arrangement, in which case a statement of that fact is sufficient on a nonnegotiable receipt"
-- (8) "if the receipt is issued for goods that the warehouse owns ... a statement of the fact of
-- that ownership"
-- (9) "a statement of the amount of advances made and of liabilities incurred for which the
-- warehouse claims a lien or security interest, unless the precise amount ... is unknown ..., in
-- which case a statement of the fact that advances have been made or liabilities incurred and the
-- purpose of the advances or liabilities is sufficient."
-- Reading: (9) applies only where a lien or security interest is claimed.
def missingTermCount (c : Case) : Nat :=
  b2n (!c.hasLocation) +
  b2n (!c.hasIssueDate) +
  b2n (!c.hasIdCode) +
  b2n (!c.hasDeliveryStatement) +
  b2n (!c.hasRate && !(c.fieldWarehousing && c.nonnegotiable && c.statesFieldWarehousing)) +
  b2n (!c.hasDescription) +
  b2n (!c.hasSignature) +
  b2n (c.warehouseOwnsGoods && !c.statesOwnership) +
  b2n (c.claimsLien && !c.statesLienAmount &&
    !(c.lienAmountUnknown && c.statesLienFactAndPurpose))

/-- Damages in cents the warehouse is liable for to the injured person under (b): 0 if no
required term is missing or nobody was injured by the omission. Does not cover other remedies
or the (c) validity of other terms. -/
-- (b) "the warehouse is liable for damages caused to a person injured by its omission"
def liabilityCents (c : Case) : Nat :=
  if 0 < missingTermCount c && c.personInjuredByOmission then c.damagesCents else 0

def fullReceipt : Case :=
  { hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true,
    hasRate := true, hasDescription := true, hasSignature := true }

#guard missingTermCount fullReceipt == 0
#guard missingTermCount {} == 7
#guard missingTermCount { fullReceipt with hasLocation := false } == 1
#guard missingTermCount { fullReceipt with hasRate := false } == 1
#guard missingTermCount { fullReceipt with hasRate := false, fieldWarehousing := true, nonnegotiable := true, statesFieldWarehousing := true } == 0
#guard missingTermCount { fullReceipt with hasRate := false, fieldWarehousing := true, nonnegotiable := false, statesFieldWarehousing := true } == 1
#guard missingTermCount { fullReceipt with warehouseOwnsGoods := true } == 1
#guard missingTermCount { fullReceipt with warehouseOwnsGoods := true, statesOwnership := true } == 0
#guard missingTermCount { fullReceipt with claimsLien := true } == 1
#guard missingTermCount { fullReceipt with claimsLien := true, lienAmountUnknown := true, statesLienFactAndPurpose := true } == 0
#guard missingTermCount { fullReceipt with claimsLien := true, lienAmountUnknown := false, statesLienFactAndPurpose := true } == 1
#guard liabilityCents { fullReceipt with hasSignature := false, personInjuredByOmission := true, damagesCents := 5000 } == 5000
#guard liabilityCents { fullReceipt with personInjuredByOmission := true, damagesCents := 5000 } == 0
#guard liabilityCents { fullReceipt with hasSignature := false, damagesCents := 5000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete receipt (P02 P03 P04 P05 P06 P07 P08 P09 P11): all required terms present; goods not owned by warehouse
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true} == 0)

-- complete receipt, injured: no liability (P02): no omission
#guard (liabilityCents {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true, personInjuredByOmission := true, damagesCents := 5000} == 0)

-- missing location (P03): (b)(1) omitted
#guard (missingTermCount {hasLocation := false, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true} == 1)

-- missing signature, injured (P02 P09): liable for damages caused by the omission
#guard (liabilityCents {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := false, claimsLien := true, statesLienAmount := true, personInjuredByOmission := true, damagesCents := 12345} == 12345)

-- missing signature, nobody injured (P02 P09): liability only to a person injured by the omission
#guard (liabilityCents {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := false, claimsLien := true, statesLienAmount := true, personInjuredByOmission := false, damagesCents := 12345} == 0)

-- field warehousing nonnegotiable, stated, no rate (P07): statement of field warehousing sufficient on nonnegotiable receipt
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := false, fieldWarehousing := true, nonnegotiable := true, statesFieldWarehousing := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true} == 0)

-- field warehousing nonnegotiable, nothing stated, no rate (P07): neither rate nor the sufficient statement
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := false, fieldWarehousing := true, nonnegotiable := true, statesFieldWarehousing := false, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true} == 1)

-- not field warehousing, states field warehousing, no rate (P07): exception requires actual field warehousing
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := false, fieldWarehousing := false, nonnegotiable := true, statesFieldWarehousing := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true} == 1)

-- warehouse owns goods, not stated (P10): (b)(8) requires statement of ownership
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, warehouseOwnsGoods := true, statesOwnership := false, claimsLien := true, statesLienAmount := true} == 1)

-- warehouse owns goods, stated (P10): ownership stated
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, warehouseOwnsGoods := true, statesOwnership := true, claimsLien := true, statesLienAmount := true} == 0)

-- lien claimed, amount unknown, fact and purpose stated (P11): statement of fact and purpose sufficient when amount unknown
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := false, lienAmountUnknown := true, statesLienFactAndPurpose := true} == 0)

-- lien claimed, amount known, only fact and purpose (P11): amount known, so amount must be stated
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := false, lienAmountUnknown := false, statesLienFactAndPurpose := true} == 1)

-- lien claimed, amount unknown, nothing stated (P11): neither amount nor the sufficient statement
#guard (missingTermCount {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := false, lienAmountUnknown := true, statesLienFactAndPurpose := false} == 1)

-- eight missing (P03 P04 P05 P06 P07 P08 P09 P11): (1)-(7) and (9) missing; (8) not required since warehouse does not own goods
#guard (missingTermCount {claimsLien := true} == 8)

-- all nine missing (P03 P04 P05 P06 P07 P08 P09 P10 P11): every required term omitted
#guard (missingTermCount {claimsLien := true, warehouseOwnsGoods := true} == 9)

-- three missing (P04 P05 P08): date, code and description omitted
#guard (missingTermCount {hasLocation := true, hasIssueDate := false, hasIdCode := false, hasDeliveryStatement := true, hasRate := true, hasDescription := false, hasSignature := true, claimsLien := true, statesLienAmount := true} == 3)

-- many missing, injured, zero damages (P02): liable only for damages caused, which are 0
#guard (liabilityCents {claimsLien := true, personInjuredByOmission := true, damagesCents := 0} == 0)

-- delivery statement missing, injured (P02 P06): omission of (b)(4) and injury
#guard (liabilityCents {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := false, hasRate := true, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true, personInjuredByOmission := true, damagesCents := 1} == 1)

-- rate missing ordinary, injured (P02 P07): rate omitted, no field warehousing
#guard (liabilityCents {hasLocation := true, hasIssueDate := true, hasIdCode := true, hasDeliveryStatement := true, hasRate := false, hasDescription := true, hasSignature := true, claimsLien := true, statesLienAmount := true, personInjuredByOmission := true, damagesCents := 700} == 700)

end CaliforniaLaw.COM.S7202

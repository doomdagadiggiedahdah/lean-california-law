/-!
# Commercial Code § 9106

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 35 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (a) A person has control of a certificated security, uncertificated security, or security entitlement as provided in Section 8106.

**P02** (b) A secured party has control of a commodity contract if either of the following conditions is satisfied:

**P03** (1) The secured party is the commodity intermediary with which the commodity contract is carried.

**P04** (2) The commodity customer, secured party, and commodity intermediary have agreed that the commodity intermediary will apply any value distributed on account of the commodity contract as directed by the secured party without further consent by the commodity customer.

**P05** (c) A secured party having control of all security entitlements or commodity contracts carried in a securities account or commodity account has control over the securities account or commodity account.
-/

/-!
## Choices made where the text is open

- Does a secured party have control of an account that carries no holdings? Subdivision (c) is vacuously satisfied, but the header says at least one holding is needed; modelled as no control.
- Subdivision (a) also covers certificated and uncertificated securities; the header only has securities entitlements and commodity contracts, so those are not modelled.
- An account carrying no holdings: "control of all" is vacuously met under the words of (c), but the header requires at least one holding; not tested.
- (c) is phrased as a sufficient condition ("has control ... if"); whether account control can arise otherwise is not stated. Answers with false assume the header's "only if" reading for nonempty accounts where some holding is uncontrolled.
-/

/-!
## Points a checker marked as unclear or missing

- P05 on an account carrying no security entitlements or commodity contracts. 'Control of all' is vacuously true, but the model returns false. The section does not address empty accounts, so this is a fair reading.
- P04 requires all three parties (customer, secured party, intermediary) to agree. The model takes this as one Bool, threePartyAgreement, which is acceptable because the field is defined as the three-party agreement.
-/

namespace CaliforniaLaw.COM.S9106

/-- Kind of holding in an account. -/
inductive Kind where
  /-- A security entitlement (control is decided under Section 8106). -/
  | securityEntitlement
  /-- A commodity contract. -/
  | commodityContract
  deriving DecidableEq, Repr

/-- One security entitlement or commodity contract, from the secured party's standpoint. -/
structure Holding where
  /-- P01-P02: which kind of holding this is. -/
  kind : Kind := Kind.commodityContract
  /-- P01: for a security entitlement, the secured party has control as provided in Section 8106
  (decided elsewhere; one yes/no field). Ignored for commodity contracts. -/
  controlUnder8106 : Bool := false
  /-- P03: for a commodity contract, the secured party is the commodity intermediary with which it is carried. -/
  securedPartyIsIntermediary : Bool := false
  /-- P04: for a commodity contract, the commodity customer, secured party and intermediary agreed that the
  intermediary will apply value distributed on the contract as the secured party directs, without further customer consent. -/
  threePartyAgreement : Bool := false
  deriving DecidableEq, Repr

/-- A securities or commodity account and what it carries. -/
structure Case where
  /-- P05: all security entitlements or commodity contracts carried in the account. -/
  holdings : List Holding := []
  deriving DecidableEq, Repr

/-
(a) "A person has control of a certificated security, uncertificated security, or security
entitlement as provided in Section 8106."
(b) "A secured party has control of a commodity contract if either of the following conditions is
satisfied: (1) The secured party is the commodity intermediary with which the commodity contract
is carried. (2) The commodity customer, secured party, and commodity intermediary have agreed that
the commodity intermediary will apply any value distributed on account of the commodity contract
as directed by the secured party without further consent by the commodity customer."
-/
def holdingControl (h : Holding) : Bool :=
  match h.kind with
  | Kind.securityEntitlement => h.controlUnder8106
  | Kind.commodityContract => h.securedPartyIsIntermediary || h.threePartyAgreement

-- Whether the secured party has control of the whole account under (c): true only if the
-- account carries at least one holding and the secured party has control of every one
-- (commodity contract: (b) conditions; security entitlement: controlUnder8106).
-- Does NOT cover control of a certificated or uncertificated security.
/-
(c) "A secured party having control of all security entitlements or commodity contracts carried in
a securities account or commodity account has control over the securities account or commodity account."
An empty account is read as not controlled (per the header); see the open points above.
-/
def hasAccountControl (c : Case) : Bool :=
  !c.holdings.isEmpty && c.holdings.all holdingControl

#guard hasAccountControl ({} : Case) == false
#guard hasAccountControl ({ holdings := [{ kind := Kind.securityEntitlement, controlUnder8106 := true }] } : Case) == true
#guard hasAccountControl ({ holdings := [{ kind := Kind.securityEntitlement, controlUnder8106 := false }] } : Case) == false
#guard hasAccountControl ({ holdings := [{ kind := Kind.commodityContract, securedPartyIsIntermediary := true }] } : Case) == true
#guard hasAccountControl ({ holdings := [{ kind := Kind.commodityContract, threePartyAgreement := true }] } : Case) == true
#guard hasAccountControl ({ holdings := [{ kind := Kind.commodityContract }] } : Case) == false
#guard hasAccountControl ({ holdings := [{ kind := Kind.securityEntitlement, controlUnder8106 := true }, { kind := Kind.commodityContract }] } : Case) == false
#guard hasAccountControl ({ holdings := [{ kind := Kind.securityEntitlement, controlUnder8106 := true }, { kind := Kind.commodityContract, threePartyAgreement := true }] } : Case) == true
#guard hasAccountControl ({ holdings := [{ kind := Kind.securityEntitlement, securedPartyIsIntermediary := true }] } : Case) == false
#guard hasAccountControl ({ holdings := [{ kind := Kind.commodityContract, controlUnder8106 := true }] } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one commodity contract, secured party is intermediary (P03 P05): (b)(1) control of all contracts -> account control
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract, securedPartyIsIntermediary := true}]} == true)

-- one commodity contract, three-party agreement (P04 P05): (b)(2)
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract, threePartyAgreement := true}]} == true)

-- commodity contract, both conditions (P02 P05): either condition suffices
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract, securedPartyIsIntermediary := true, threePartyAgreement := true}]} == true)

-- commodity contract, neither condition (P02 P05): no control of the contract
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract}]} == false)

-- commodity contract, only 8106 flag (P02): 8106 governs securities entitlements, not commodity contracts
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract, controlUnder8106 := true}]} == false)

-- security entitlement, control under 8106 (P01 P05): (a) then (c)
#guard (hasAccountControl {holdings := [{kind := Kind.securityEntitlement, controlUnder8106 := true}]} == true)

-- security entitlement, no 8106 control (P01 P05): no control of entitlement
#guard (hasAccountControl {holdings := [{kind := Kind.securityEntitlement}]} == false)

-- security entitlement, only commodity flags (P01): (b) conditions apply only to commodity contracts
#guard (hasAccountControl {holdings := [{kind := Kind.securityEntitlement, securedPartyIsIntermediary := true, threePartyAgreement := true}]} == false)

-- two commodity contracts, both controlled (P03 P04 P05): control of all
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract, securedPartyIsIntermediary := true}, {kind := Kind.commodityContract, threePartyAgreement := true}]} == true)

-- two commodity contracts, one not controlled (P05): not all
#guard (hasAccountControl {holdings := [{kind := Kind.commodityContract, securedPartyIsIntermediary := true}, {kind := Kind.commodityContract}]} == false)

-- mixed, all controlled (P01 P03 P05): control of all
#guard (hasAccountControl {holdings := [{kind := Kind.securityEntitlement, controlUnder8106 := true}, {kind := Kind.commodityContract, securedPartyIsIntermediary := true}]} == true)

-- mixed, entitlement not controlled (P01 P05): not all
#guard (hasAccountControl {holdings := [{kind := Kind.securityEntitlement}, {kind := Kind.commodityContract, securedPartyIsIntermediary := true}]} == false)

-- three entitlements, last not controlled (P01 P05): not all
#guard (hasAccountControl {holdings := [{kind := Kind.securityEntitlement, controlUnder8106 := true}, {kind := Kind.securityEntitlement, controlUnder8106 := true}, {kind := Kind.securityEntitlement}]} == false)

end CaliforniaLaw.COM.S9106

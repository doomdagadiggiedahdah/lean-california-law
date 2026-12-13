/-!
# Commercial Code § 5116

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 16 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) The liability of an issuer, nominated person, or adviser for action or omission is governed by the law of the jurisdiction chosen by an agreement in the form of a record signed by the affected parties or by a provision in the person’s letter of credit, confirmation, or other undertaking.

**P02** The jurisdiction whose law is chosen need not bear any relation to the transaction.

**P03** (b) Unless subdivision (a) applies, the liability of an issuer, nominated person, or adviser for action or omission is governed by the law of the jurisdiction in which the person is located.

**P04** The person is considered to be located at the address indicated in the person’s
undertaking.

**P05** If more than one address is indicated, the person is considered to be located at the address from which the person’s undertaking was issued.

**P06** (c) For the purpose of jurisdiction, choice of law, and recognition of interbranch letters of credit, but not enforcement of a judgment, all branches of a bank are considered separate juridical entities and a bank is considered to be located at the place where its relevant branch is considered to be located under
subdivision (d).

**P07** (d) A branch of a bank is considered to be located at the address indicated in the branch’s undertaking.

**P08** If more than one address is indicated, the branch is considered to be located at the address from which the undertaking was issued.

**P09** (e) Except as otherwise provided in this subdivision, the liability of an issuer, nominated person, or adviser is governed by any rules of custom or practice, such as the Uniform Customs and Practice for Documentary Credits, to which the letter of credit, confirmation, or other undertaking is expressly made subject.

**P10** If (i) this division would govern the liability of an issuer, nominated person, or adviser under subdivision (a) or (b), (ii) the relevant undertaking incorporates rules of custom or practice, and (iii)
there is conflict between this division and those rules applied to that undertaking, those rules govern except to the extent of any conflict with the nonvariable provisions specified in subdivision (c) of Section 5103.

**P11** (f) If there is conflict between this division and Division 3 (commencing with Section 3101), Division 4 (commencing with Section 4101), or Division 9 (commencing with Section 9101), this division governs.

**P12** (g) The forum for settling disputes arising out of an undertaking within this division may be chosen in the manner and with the binding effect that governing law may be chosen in accordance with subdivision (a).
-/

/-!
## Choices made where the text is open

- P01: if both an agreement and an undertaking provision choose different jurisdictions, which prevails? I let the agreement win (as the header says); the text is silent.
- P05/P08: if several addresses are indicated and the issuing address is unknown, I return none.
- P05: if several addresses are listed but all in the same jurisdiction, I still use the issuing address (none if unknown).
- P10: "except to the extent of any conflict" suggests a partial override; the Nat result is all-or-nothing, so I return 0 when the conflict is with a nonvariable provision.
- P10: if this division does not govern (e.g. another law governs), I let custom rules govern since the nonvariable exception only protects this division.
- P06: bank (as opposed to branch) location via its relevant branch is left to the caller to supply as inputs.
- Both an agreement and an undertaking provision choose different jurisdictions: P01 gives no priority.
- Expressly subject to custom rules, division governs, but no conflict: whether the rules govern "in place of" the division.
- Several indicated addresses that are all in the same jurisdiction with no issuing address known.
- No indicated address but an issuing jurisdiction is given.
-/

/-!
## Points a checker marked as unclear or missing

- When a signed agreement and a provision in the undertaking choose different jurisdictions, P01 does not say which wins. The code prefers the agreement.
- When the custom rules conflict with a nonvariable provision of 5103(c), the code says the custom rules do not govern at all (0). P10 says they lose only 'to the extent of' that conflict.
- P06 makes bank branches separate for jurisdiction, choice of law and recognition, but not for enforcing a judgment. The code does not model enforcement or the forum choice in P12. The P11 rule on conflicts with Divisions 3, 4 and 9 is not modeled either.
-/

namespace CaliforniaLaw.COM.S5116

/-- Facts about the liability of one issuer, nominated person, or adviser for an action or omission, under a letter of credit, confirmation, or other undertaking. Jurisdictions are named by String. -/
structure Case where
  /-- Jurisdiction chosen by an agreement in the form of a record signed by the affected parties; none if there is no such agreement (P01-P02). It need not relate to the transaction. -/
  agreedJurisdiction : Option String := none
  /-- Jurisdiction chosen by a provision in the person's letter of credit, confirmation, or other undertaking; none if no such provision (P01). -/
  undertakingJurisdiction : Option String := none
  /-- The person is a branch of a bank; then the branch is treated as a separate entity located by its own undertaking's addresses (P06-P08). -/
  isBankBranch : Bool := false
  /-- Jurisdictions of every address indicated in the person's (or branch's) undertaking, in any order (P04, P07). Empty if none indicated. -/
  indicatedAddressJurisdictions : List String := []
  /-- Jurisdiction of the address from which the undertaking was issued; none if unknown (P05, P08). Used only when more than one address is indicated. -/
  issuedFromJurisdiction : Option String := none
  /-- The undertaking expressly is made subject to rules of custom or practice such as UCP (P09-P10). -/
  expresslySubjectToCustomRules : Bool := false
  /-- This division would govern the liability under (a) or (b) (P10). -/
  divisionGoverns : Bool := false
  /-- The incorporated rules conflict with this division as applied to the undertaking (P10). -/
  customRulesConflictWithDivision : Bool := false
  /-- The conflict is with a nonvariable provision specified in Section 5103(c) (P10). -/
  conflictIsWithNonvariableProvision : Bool := false
  deriving DecidableEq, Repr

/-- The jurisdiction whose law governs the person's liability: the agreed or undertaking-chosen jurisdiction if any (agreement first), else the jurisdiction where the person is located (sole indicated address, or the issuing address if several). none if it cannot be determined from the facts. Does not cover custom-rule effects or forum. -/
/- "(a) The liability ... is governed by the law of the jurisdiction chosen by an agreement in the form of a
   record signed by the affected parties or by a provision in the person's letter of credit, confirmation, or
   other undertaking. The jurisdiction whose law is chosen need not bear any relation to the transaction."
   "(b) Unless subdivision (a) applies, ... governed by the law of the jurisdiction in which the person is
   located. The person is considered to be located at the address indicated in the person's undertaking. If
   more than one address is indicated, ... the address from which the person's undertaking was issued."
   (d) gives the same for a branch. Agreement is tried before the undertaking provision (plainest reading). -/
def governingJurisdiction (c : Case) : Option String :=
  match c.agreedJurisdiction with
  | some j => some j
  | none =>
    match c.undertakingJurisdiction with
    | some j => some j
    | none =>
      match c.indicatedAddressJurisdictions with
      | [] => none
      | [j] => some j
      | _ => c.issuedFromJurisdiction

/-- 1 if the rules of custom or practice govern the liability in place of this division (P09-P10), else 0. Does not cover which jurisdiction's law applies. -/
/- "(e) Except as otherwise provided in this subdivision, the liability ... is governed by any rules of custom
   or practice, such as the Uniform Customs and Practice for Documentary Credits, to which the letter of
   credit ... is expressly made subject. If (i) this division would govern ... (ii) the relevant undertaking
   incorporates rules of custom or practice, and (iii) there is conflict ..., those rules govern except to the
   extent of any conflict with the nonvariable provisions specified in subdivision (c) of Section 5103."
   Result is 0 only when all of: subject to rules, division governs, conflict, and the conflict is with a
   nonvariable provision. -/
def customRulesGovern (c : Case) : Nat :=
  if c.expresslySubjectToCustomRules
     && !(c.divisionGoverns && c.customRulesConflictWithDivision && c.conflictIsWithNonvariableProvision)
  then 1 else 0

-- Tests
#guard governingJurisdiction { agreedJurisdiction := some "NY", undertakingJurisdiction := some "TX" } == some "NY"
#guard governingJurisdiction { undertakingJurisdiction := some "TX", indicatedAddressJurisdictions := ["CA"] } == some "TX"
#guard governingJurisdiction { indicatedAddressJurisdictions := ["CA"] } == some "CA"
#guard governingJurisdiction { indicatedAddressJurisdictions := ["CA", "NY"], issuedFromJurisdiction := some "NY" } == some "NY"
#guard governingJurisdiction { indicatedAddressJurisdictions := ["CA", "NY"] } == none
#guard governingJurisdiction {} == none
#guard governingJurisdiction { indicatedAddressJurisdictions := ["CA"], issuedFromJurisdiction := some "NY" } == some "CA"
#guard governingJurisdiction { agreedJurisdiction := some "FR", isBankBranch := true, indicatedAddressJurisdictions := ["CA"] } == some "FR"
#guard customRulesGovern { expresslySubjectToCustomRules := true } == 1
#guard customRulesGovern {} == 0
#guard customRulesGovern { expresslySubjectToCustomRules := true, divisionGoverns := true, customRulesConflictWithDivision := true } == 1
#guard customRulesGovern { expresslySubjectToCustomRules := true, divisionGoverns := true, customRulesConflictWithDivision := true, conflictIsWithNonvariableProvision := true } == 0
#guard customRulesGovern { expresslySubjectToCustomRules := true, customRulesConflictWithDivision := true, conflictIsWithNonvariableProvision := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreed jurisdiction (P01): signed agreement chooses law
#guard (governingJurisdiction {agreedJurisdiction := some "NY", indicatedAddressJurisdictions := ["CA"]} == some "NY")

-- agreed unrelated jurisdiction, no address (P01 P02): need not relate to transaction
#guard (governingJurisdiction {agreedJurisdiction := some "Delaware"} == some "Delaware")

-- undertaking provision (P01): provision in undertaking chooses law
#guard (governingJurisdiction {undertakingJurisdiction := some "England", indicatedAddressJurisdictions := ["CA"]} == some "England")

-- no choice, one address (P03 P04): located at indicated address
#guard (governingJurisdiction {indicatedAddressJurisdictions := ["CA"]} == some "CA")

-- one address, issuedFrom differs (P04 P05): issuing address only used with more than one address
#guard (governingJurisdiction {indicatedAddressJurisdictions := ["CA"], issuedFromJurisdiction := some "NY"} == some "CA")

-- two addresses, issued from NY (P05): more than one address: issuing address
#guard (governingJurisdiction {indicatedAddressJurisdictions := ["CA", "NY"], issuedFromJurisdiction := some "NY"} == some "NY")

-- three addresses (P05): issuing address
#guard (governingJurisdiction {indicatedAddressJurisdictions := ["CA", "NY", "TX"], issuedFromJurisdiction := some "CA"} == some "CA")

-- two addresses, issuing unknown (P05): cannot determine
#guard (governingJurisdiction {indicatedAddressJurisdictions := ["CA", "NY"]} == (none : Option String))

-- no address, no choice (P03 P04): cannot determine
#guard (governingJurisdiction {} == (none : Option String))

-- bank branch, one address (P06 P07): branch located at its undertaking address
#guard (governingJurisdiction {isBankBranch := true, indicatedAddressJurisdictions := ["Singapore"]} == some "Singapore")

-- bank branch, two addresses (P06 P08): issuing address
#guard (governingJurisdiction {isBankBranch := true, indicatedAddressJurisdictions := ["HK", "Singapore"], issuedFromJurisdiction := some "HK"} == some "HK")

-- bank branch with agreement (P01 P06): (a) applies over (b)
#guard (governingJurisdiction {isBankBranch := true, agreedJurisdiction := some "NY", indicatedAddressJurisdictions := ["HK"]} == some "NY")

-- custom: not subject (P09): no rules incorporated
#guard (customRulesGovern {} == 0)

-- custom: subject, division not governing (P09): rules to which expressly made subject govern
#guard (customRulesGovern {expresslySubjectToCustomRules := true, divisionGoverns := false} == 1)

-- custom: conflict, variable (P10): rules govern over conflicting division
#guard (customRulesGovern {expresslySubjectToCustomRules := true, divisionGoverns := true, customRulesConflictWithDivision := true} == 1)

-- custom: conflict with nonvariable (P10): except to extent of conflict with nonvariable provisions
#guard (customRulesGovern {expresslySubjectToCustomRules := true, divisionGoverns := true, customRulesConflictWithDivision := true, conflictIsWithNonvariableProvision := true} == 0)

-- custom: not subject but conflict flags (P09 P10): undertaking does not incorporate rules
#guard (customRulesGovern {expresslySubjectToCustomRules := false, divisionGoverns := true, customRulesConflictWithDivision := true} == 0)

end CaliforniaLaw.COM.S5116

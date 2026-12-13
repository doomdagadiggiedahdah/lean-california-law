/-!
# Business and Professions Code § 16802

Status: **passed**

## The law

Stats. 1953, Ch. 67. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** No trust, combination, or conspiracy shall be organized or exist in this State to prevent any person or corporation from selling livestock on commission at such rate as the person or corporation may see fit to charge.

**P02** Any rule, regulation, by-law, or agreement of any corporation, association, society, or combination of persons, whereby any such parties are required to charge not less than a given sum for commissions, or whereby any person or commission merchant is, in any respect, restrained from charging less than a certain fixed sum for his services as such commission merchant in the sale of livestock, is declared to be contrary to the public policy of this State, and is unlawful.

**P03** Any person who enters into any such trust, combination, or conspiracy, or who enforces or aids, abets, assists, or encourages the enforcement of any such rule, regulation, by-law, or agreement, is liable to the penalties prescribed in this chapter.
-/

/-!
## Choices made where the text is open

- P03 says "any such trust" and "any such rule". I read entering as tied to the P01 kind (preventsSettingOwnCommissionRate) and enforcing as tied to the P02 kind (requiresMinimumCommission). Should entering a P02-type agreement, or enforcing a P01-type conspiracy, also count?
- The penalties are "prescribed in this chapter", which is outside this section, so they are not modelled.
- Whether a person who "entered" only a minimum-commission agreement of a combination of persons (P02) counts as entering "such trust, combination, or conspiracy" (P03), and whether enforcing a P01 conspiracy counts as enforcing "such rule ... or agreement"; cross-cases left out.
- Whether an arrangement flagged as preventing rates or requiring minimums but marked as not concerning livestock commissions is unlawful (inconsistent facts); left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'enters into any such trust, combination, or conspiracy' is tied only to the P01 flag (preventsSettingOwnCommissionRate). A combination of persons that agrees on a minimum commission (P02) also, in substance, prevents members from charging what they see fit. The code treats entering an arrangement flagged only as requiresMinimumCommission as not penalised (guard line 42). That is consistent only if the user sets both flags for such a combination.
- The section does not state the penalties; the chapter does.
-/

namespace CaliforniaLaw.BPC.S16802

/-- Facts about an arrangement and a person's role in it (Business and Professions Code 16802). -/
structure Case where
  /-- True if the arrangement concerns commissions charged for selling livestock (P01, P02). -/
  concernsLivestockCommission : Bool := false
  /-- True if it is a trust, combination or conspiracy to prevent a person or corporation from selling livestock on commission at whatever rate they see fit (P01). -/
  preventsSettingOwnCommissionRate : Bool := false
  /-- True if it is a rule, regulation, by-law or agreement of a corporation, association, society or combination of persons requiring parties to charge not less than a given sum, or restraining a person or commission merchant from charging less than a fixed sum, for selling livestock (P02). -/
  requiresMinimumCommission : Bool := false
  /-- True if the person entered into the trust, combination or conspiracy (P03). -/
  personEntered : Bool := false
  /-- True if the person enforces, or aids, abets, assists or encourages enforcement of such a rule, regulation, by-law or agreement (P03). -/
  personEnforcedOrAided : Bool := false
  deriving DecidableEq, Repr

/-- Whether the arrangement is unlawful / contrary to public policy (P01, P02). Does not cover the penalties. -/
/- P01: "No trust, combination, or conspiracy shall be organized or exist in this State to prevent
   any person or corporation from selling livestock on commission at such rate as the person or
   corporation may see fit to charge."
   P02: "Any rule, regulation, by-law, or agreement ... whereby any such parties are required to
   charge not less than a given sum for commissions ... is declared to be contrary to the public
   policy of this State, and is unlawful." -/
def arrangementUnlawful (c : Case) : Bool :=
  c.concernsLivestockCommission && (c.preventsSettingOwnCommissionRate || c.requiresMinimumCommission)

/-- Whether the person is liable to the penalties prescribed in the chapter (P03). Does not say what the penalties are. -/
/- P03: "Any person who enters into any such trust, combination, or conspiracy, or who enforces or
   aids, abets, assists, or encourages the enforcement of any such rule, regulation, by-law, or
   agreement, is liable to the penalties prescribed in this chapter."
   "Such trust" means the P01 kind; "such rule" means the P02 kind. -/
def personLiableToPenalties (c : Case) : Bool :=
  c.concernsLivestockCommission
    && ((c.personEntered && c.preventsSettingOwnCommissionRate)
        || (c.personEnforcedOrAided && c.requiresMinimumCommission))

#guard arrangementUnlawful {} == false
#guard arrangementUnlawful { concernsLivestockCommission := true } == false
#guard arrangementUnlawful { concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true } == true
#guard arrangementUnlawful { concernsLivestockCommission := true, requiresMinimumCommission := true } == true
#guard arrangementUnlawful { requiresMinimumCommission := true } == false
#guard personLiableToPenalties { concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true, personEntered := true } == true
#guard personLiableToPenalties { concernsLivestockCommission := true, requiresMinimumCommission := true, personEnforcedOrAided := true } == true
#guard personLiableToPenalties { concernsLivestockCommission := true, requiresMinimumCommission := true, personEntered := true } == false
#guard personLiableToPenalties { concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true } == false
#guard personLiableToPenalties { preventsSettingOwnCommissionRate := true, personEntered := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conspiracy to fix rate unlawful (P01): no such trust or conspiracy shall exist
#guard (arrangementUnlawful {concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true} == true)

-- minimum commission rule unlawful (P02): rule requiring charges not less than a given sum is unlawful
#guard (arrangementUnlawful {concernsLivestockCommission := true, requiresMinimumCommission := true} == true)

-- both kinds (P01 P02): either suffices
#guard (arrangementUnlawful {concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true, requiresMinimumCommission := true} == true)

-- livestock commission arrangement with neither feature (P01 P02): no rate-prevention or minimum requirement
#guard (arrangementUnlawful {concernsLivestockCommission := true} == false)

-- nothing at all (P01 P02): no prohibited arrangement
#guard (arrangementUnlawful {} == false)

-- entered rate-fixing conspiracy (P01 P03): enters into such trust or conspiracy
#guard (personLiableToPenalties {concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true, personEntered := true} == true)

-- enforced minimum commission rule (P02 P03): enforces or aids enforcement of such a rule
#guard (personLiableToPenalties {concernsLivestockCommission := true, requiresMinimumCommission := true, personEnforcedOrAided := true} == true)

-- no role in unlawful arrangements (P03): neither entered nor enforced
#guard (personLiableToPenalties {concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true, requiresMinimumCommission := true} == false)

-- entered lawful arrangement (P03): not a 'such' trust, combination or conspiracy
#guard (personLiableToPenalties {concernsLivestockCommission := true, personEntered := true} == false)

-- enforced lawful rule (P03): not a 'such' rule or agreement
#guard (personLiableToPenalties {concernsLivestockCommission := true, personEnforcedOrAided := true} == false)

-- both roles both arrangements (P03): liable either way
#guard (personLiableToPenalties {concernsLivestockCommission := true, preventsSettingOwnCommissionRate := true, requiresMinimumCommission := true, personEntered := true, personEnforcedOrAided := true} == true)

-- enforced and minimum rule only, unlawful arrangement (P02): person role does not change unlawfulness
#guard (arrangementUnlawful {concernsLivestockCommission := true, requiresMinimumCommission := true, personEnforcedOrAided := true} == true)

end CaliforniaLaw.BPC.S16802

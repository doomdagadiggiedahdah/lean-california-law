/-!
# Code of Civil Procedure § 348

Status: **passed**

## The law

Stats. 1955, Ch. 208. In force from between 1955-01-01 and 1957-01-01 (exact day not in files).

**P01** To actions brought to recover money or other property deposited with any bank, banker, trust company, building and loan association, or savings and loan society or evidenced by a certificate issued by an industrial loan company or credit union there is no limitation.

**P02** This section shall not apply to banks, bankers, trust companies, building and loan associations, industrial loan companies, credit unions, and savings and loan societies which have become insolvent and are in process of liquidation and in such cases the statute of limitations shall be deemed to have commenced to run from the beginning of the process of liquidation;
provided, however, nothing herein contained shall be construed so as to relieve any stockholder of any banking corporation or trust company from stockholders’ liability as shall at any time, be provided by law.
-/

/-!
## Choices made where the text is open

- Stockholder liability action: I treat it as not covered by this section (the section neither limits nor frees it). Should a stockholder liability action brought alongside a deposit claim get "no limit" instead?
- P02 "insolvent and in process of liquidation": I treat an institution as in liquidation whenever the flag is true, whatever the date. The section does not say what happens to a claim after liquidation has ended. The start date field is not used for the result.
- P02 "the statute of limitations shall be deemed to have commenced to run": the section does not say which statute or how long the period is.
- Header has no fact for an action against a non-listed kind of institution; such an action is "not covered" via isDepositRecoveryAction being false.
- Institution flagged insolvent and in liquidation but with no liquidation start date recorded.
- Institution insolvent but not yet in liquidation (or liquidating while solvent): P02 needs both, the single flag cannot express this.
-/

/-!
## Points a checker marked as unclear or missing

- deposit with liquidation, stockholder flag: One reading: this is a deposit-recovery action against an institution in liquidation, so P02's clock runs from the start of liquidation. The other reading: applying that clock to an action enforcing stockholder liability could bar the claim and so relieve the stockholder, which the proviso forbids, leaving such actions to the law that governs stockholder liability (not covered). Both readings can be defended from these words.
- 'Insolvent' and 'in process of liquidation' are one Bool, so an insolvent institution not yet in liquidation (which stays under P01's no-limit rule) cannot be told apart from one in liquidation.
- The deposit-versus-certificate rule (credit unions and industrial loan companies are covered only when the claim is evidenced by a certificate) is folded into the single input isDepositRecoveryAction.
-/

namespace CaliforniaLaw.CCP.S348

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Result about the limitation period. -/
inductive Limitation where
  /-- There is no limitation on the action (P01). -/
  | noLimit
  /-- The statute of limitations is deemed to have begun running at the start of liquidation; the length of the period is set elsewhere (P02). -/
  | runsFromLiquidationStart
  /-- This section does not apply to the action. -/
  | notCovered
  deriving DecidableEq, Repr

/-- Facts about an action over a deposit. -/
structure Case where
  /-- The action is to recover money or other property deposited with a bank, banker, trust company, building and loan association, or savings and loan society, or evidenced by a certificate issued by an industrial loan company or credit union. P01 -/
  isDepositRecoveryAction : Bool := false
  /-- The institution is insolvent and in process of liquidation. P02 -/
  institutionInsolventInLiquidation : Bool := false
  /-- Date the liquidation process began, if any. P02 -/
  liquidationStart : Option Date := none
  /-- The action is to enforce a stockholder's liability of a stockholder of a banking corporation or trust company. P02 -/
  isStockholderLiabilityAction : Bool := false
  deriving DecidableEq, Repr

/-- Limitation status of the action under this section. Does not give the length of any period. -/
/- P01 "To actions brought to recover money or other property deposited with any bank, banker, trust
   company, building and loan association, or savings and loan society or evidenced by a certificate
   issued by an industrial loan company or credit union there is no limitation."
   P02 "This section shall not apply to banks ... which have become insolvent and are in process of
   liquidation and in such cases the statute of limitations shall be deemed to have commenced to run
   from the beginning of the process of liquidation".
   A deposit action against an insolvent institution in liquidation: the period runs from the start of
   liquidation. Any other deposit action: no limit. Anything else: not covered. The stockholder
   proviso only says stockholders are not relieved; it does not take a deposit action out of P01. -/
def limitation (c : Case) : Limitation :=
  if !c.isDepositRecoveryAction then Limitation.notCovered
  else if c.institutionInsolventInLiquidation then Limitation.runsFromLiquidationStart
  else Limitation.noLimit

/-- Does this section relieve a stockholder of stockholder's liability? true = relieved; the section says nothing is relieved (always false for a stockholder liability action). -/
/- "provided, however, nothing herein contained shall be construed so as to relieve any stockholder of
   any banking corporation or trust company from stockholders' liability as shall at any time, be
   provided by law." So the section never relieves a stockholder. -/
def stockholderRelieved (c : Case) : Bool :=
  false

#guard limitation {} = Limitation.notCovered
#guard limitation { isDepositRecoveryAction := true } = Limitation.noLimit
#guard limitation { isDepositRecoveryAction := true, institutionInsolventInLiquidation := true } = Limitation.runsFromLiquidationStart
#guard limitation { isDepositRecoveryAction := true, institutionInsolventInLiquidation := true, liquidationStart := some { year := 1950, month := 3, day := 1 } } = Limitation.runsFromLiquidationStart
#guard limitation { institutionInsolventInLiquidation := true } = Limitation.notCovered
#guard limitation { isDepositRecoveryAction := true, isStockholderLiabilityAction := true } = Limitation.noLimit
#guard limitation { isStockholderLiabilityAction := true } = Limitation.notCovered
#guard limitation { isDepositRecoveryAction := true, isStockholderLiabilityAction := true, institutionInsolventInLiquidation := true } = Limitation.runsFromLiquidationStart
#guard stockholderRelieved {} = false
#guard stockholderRelieved { isStockholderLiabilityAction := true } = false
#guard stockholderRelieved { isDepositRecoveryAction := true, institutionInsolventInLiquidation := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deposit action, solvent bank (P01): no limitation
#guard (limitation {isDepositRecoveryAction := true} == Limitation.noLimit)

-- deposit action, bank in liquidation (P02): runs from beginning of liquidation
#guard (limitation {isDepositRecoveryAction := true, institutionInsolventInLiquidation := true, liquidationStart := some {year := 1990, month := 3, day := 1}} == Limitation.runsFromLiquidationStart)

-- deposit action, liquidation date recent (P02): insolvent and liquidating
#guard (limitation {isDepositRecoveryAction := true, institutionInsolventInLiquidation := true, liquidationStart := some {year := 2024, month := 12, day := 31}} == Limitation.runsFromLiquidationStart)

-- not a deposit action (P01): section covers deposit recovery only
#guard (limitation {isDepositRecoveryAction := false} == Limitation.notCovered)

-- not deposit action, institution liquidating (P01 P02): not an action of the kind in P01
#guard (limitation {isDepositRecoveryAction := false, institutionInsolventInLiquidation := true, liquidationStart := some {year := 1990, month := 3, day := 1}} == Limitation.notCovered)

-- stockholder liability action, not deposit (P01 P02): not a deposit recovery action
#guard (limitation {isStockholderLiabilityAction := true} == Limitation.notCovered)

-- stockholder not relieved, liquidation (P02): nothing relieves stockholder liability
#guard (stockholderRelieved {isStockholderLiabilityAction := true, institutionInsolventInLiquidation := true, liquidationStart := some {year := 1990, month := 3, day := 1}} == false)

-- stockholder not relieved, solvent (P02): nothing relieves stockholder liability
#guard (stockholderRelieved {isStockholderLiabilityAction := true} == false)

-- stockholder not relieved, deposit action (P02): never relieved
#guard (stockholderRelieved {isDepositRecoveryAction := true, isStockholderLiabilityAction := true} == false)

-- relief on plain deposit action (P02): section relieves nobody
#guard (stockholderRelieved {isDepositRecoveryAction := true} == false)

-- deposit action with stockholder flag, solvent (P01): The action is a deposit-recovery action against a solvent institution, so P01 applies on its words. The stockholder proviso only stops the section from relieving stockholders, and a rule of no limitation relieves no one, so nothing removes this action from P01.
#guard (limitation {isDepositRecoveryAction := true, isStockholderLiabilityAction := true} == Limitation.noLimit)

end CaliforniaLaw.CCP.S348

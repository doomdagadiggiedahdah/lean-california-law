/-!
# Code of Civil Procedure § 346

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** An action to redeem a mortgage of real property, with or without an account of rents and profits, may be brought by the mortgagor or those claiming under him, against the mortgagee in possession, or those claiming under him, unless he or they have continuously maintained an adverse possession of the mortgaged premises for five years after breach of some condition of the mortgage.
-/

/-!
## Choices made where the text is open

- Exactly five years (60 months) of adverse possession: I treated it as barring the action. Please confirm.
- Whether possession is "adverse" and "continuous" is for a court; the header supplies it as a number of months.
- "He or they" in the unless-clause could refer to the mortgagee only or to the mortgagee and those claiming under; I assumed the defendant side as a whole, as the header does.
- Plaintiff not the mortgagor (or claiming under), defendant not a mortgagee in possession (or claiming under), or mortgage not of real property: the section neither grants nor bars such an action, so whether `mayBringRedemptionAction` should be true or false is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- whole-month granularity cannot express a period of 59 months plus some days; the code rounds down, which never bars early.
-/

namespace CaliforniaLaw.CCP.S346

/-- One mortgage redemption dispute. -/
structure Case where
  /-- The plaintiff is the mortgagor or claims under the mortgagor (P01). -/
  plaintiffIsMortgagorOrClaimsUnder : Bool := true
  /-- The defendant is the mortgagee in possession or claims under that mortgagee (P01). -/
  defendantIsMortgageeInPossessionOrClaimsUnder : Bool := true
  /-- The mortgage is of real property (P01). -/
  realProperty : Bool := true
  /-- Whole months of adverse possession of the mortgaged premises continuously maintained by the defendant side after breach of some condition of the mortgage; 0 if none or no breach (P01). Five years is 60 months. -/
  continuousAdversePossessionMonthsAfterBreach : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the action to redeem the mortgage (with or without an account of rents and profits) may be brought. `true` means it may; it may not once the defendant side has continuously held adverse possession for five years after breach (P01). Does NOT cover other limits. -/
-- P01: "An action to redeem a mortgage of real property, with or without an account of rents
-- and profits, may be brought by the mortgagor or those claiming under him, against the
-- mortgagee in possession, or those claiming under him, unless he or they have continuously
-- maintained an adverse possession of the mortgaged premises for five years after breach of
-- some condition of the mortgage."
-- The "unless" attaches to the whole permission. Five years = 60 months; having held for
-- exactly 60 months counts as having held "for five years", so the action is barred.
def mayBringRedemptionAction (c : Case) : Bool :=
  c.plaintiffIsMortgagorOrClaimsUnder
    && c.defendantIsMortgageeInPossessionOrClaimsUnder
    && c.realProperty
    && decide (c.continuousAdversePossessionMonthsAfterBreach < 60)

#guard mayBringRedemptionAction {} == true
#guard mayBringRedemptionAction { continuousAdversePossessionMonthsAfterBreach := 59 } == true
#guard mayBringRedemptionAction { continuousAdversePossessionMonthsAfterBreach := 60 } == false
#guard mayBringRedemptionAction { continuousAdversePossessionMonthsAfterBreach := 61 } == false
#guard mayBringRedemptionAction { realProperty := false } == false
#guard mayBringRedemptionAction { plaintiffIsMortgagorOrClaimsUnder := false } == false
#guard mayBringRedemptionAction { defendantIsMortgageeInPossessionOrClaimsUnder := false } == false
#guard mayBringRedemptionAction { continuousAdversePossessionMonthsAfterBreach := 1 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no adverse possession (P01): no bar
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 0} == true)

-- 12 months (P01): under five years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 12} == true)

-- 59 months (P01): one month short of five years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 59} == true)

-- 60 months (P01): five years of adverse possession bars the action
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 60} == false)

-- 61 months (P01): over five years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 61} == false)

-- 120 months (P01): ten years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 120} == false)

-- default case (P01): mortgagor v mortgagee in possession, real property, no adverse possession
#guard (mayBringRedemptionAction {} == true)

-- explicit parties, 59 months (P01): under five years
#guard (mayBringRedemptionAction {plaintiffIsMortgagorOrClaimsUnder := true, defendantIsMortgageeInPossessionOrClaimsUnder := true, realProperty := true, continuousAdversePossessionMonthsAfterBreach := 59} == true)

-- explicit parties, 60 months (P01): five years
#guard (mayBringRedemptionAction {plaintiffIsMortgagorOrClaimsUnder := true, defendantIsMortgageeInPossessionOrClaimsUnder := true, realProperty := true, continuousAdversePossessionMonthsAfterBreach := 60} == false)

-- 36 months (P01): three years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 36} == true)

-- 72 months (P01): six years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 72} == false)

-- 1 month (P01): far under five years
#guard (mayBringRedemptionAction {continuousAdversePossessionMonthsAfterBreach := 1} == true)

end CaliforniaLaw.CCP.S346

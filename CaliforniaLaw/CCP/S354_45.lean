/-!
# Code of Civil Procedure § 354.45

Status: **passed**

## The law

Stats. 2006, Ch. 443, Sec. 2 (SB 1524, 2005-06 session). In force from 2007-01-01.

**P01** (a) For purposes of this section, the following terms have the following meanings:

**P02** (1) “Armenian Genocide victim” means any person of Armenian or other ancestry living in the Ottoman Empire during the period of 1890 to 1923, inclusive, who died, was injured in person or property, was deported, or escaped to avoid persecution during that period.

**P03** (2) “Bank” means any banking or financial institution, including any
institution that issued bonds, that conducted business in Ottoman Turkey at any time during the period of 1890 to 1923, inclusive.

**P04** (3) “Deposited assets” means any and all cash, securities, bonds, gold, jewels or jewelry, or any other tangible or intangible items of personal property, or any documents indicating ownership or possessory interests in real, personal, or intangible property, that were deposited with and held by a bank.

**P05** (4) “Looted assets” means any and all personal, commercial, real, and intangible property, including cash, securities, gold, jewelry, businesses, artwork, equipment, and intellectual property, that was taken from the ownership or control of an individual, organization, or entity, by theft, forced transfer, or exploitation, during the period of 1890 to 1923, inclusive, by any person, organization, or entity acting on behalf of, or in furtherance of the
acts of, the Turkish Government, that were received by and deposited with a bank.

**P06** (b) Notwithstanding any other law, any Armenian Genocide victim, or heir or beneficiary of an Armenian Genocide victim, who resides in this state and has a claim arising out of a failure of a bank to pay or turn over deposited assets, or to turn over looted assets, may bring an action or may continue a pending action, to recover on that claim in any court of competent jurisdiction in this state, which court shall be deemed the proper forum for that action until its completion or resolution.

**P07** (c) Any action, including any pending action brought by an Armenian Genocide victim, or the heir or beneficiary of an Armenian Genocide victim, who resides in this state, seeking payment for, or the return of, deposited assets, or the return of looted assets, shall not be dismissed for failure to comply with the
applicable statute of limitation, if the action is filed on or before December 31, 2016.

**P08** (d) The provisions of this section are severable.

**P09** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- Does subdivision (c) require that the defendant be a bank, or that the court be a California court? The text of (c) says neither, so I required only the victim/heir plaintiff, California residence, a deposited or looted asset claim, and the filing date. A person should confirm.
- Is December 31, 2016 inclusive? I read "on or before" as inclusive.
- "Resides in this state" is checked at one time only (header fact); whether residence is judged at filing or at some other time is unclear.
- (c) mentions deposited assets "or the return of looted assets" (payment for deposited assets, return of looted ones). I treat both claim kinds the same way.
- A claim of kind "other" is never covered; the header cannot express a claim that mixes both kinds.
- "Heir or beneficiary" is a single fact; whether a person can be both victim and heir is not an issue for the rules.
- For (b), "to pay or turn over deposited assets" requires a claim from the bank's failure; I rely on claimKind to express that failure.
- Subdivision (c) protection when the defendant is not a "bank" as defined, or the court is not a California court: (c) does not repeat those requirements, though "deposited assets" and "looted assets" are defined by reference to a bank.
-/

/-!
## Points a checker marked as unclear or missing

- P07 does not mention a bank defendant or court; the code does not require them for SOL protection, matching the text.
- whether the claimant (victim vs. heir/beneficiary) must be the one residing in California is read as the plaintiff residing in California; fair reading.
- victim, bank, deposited/looted asset definitions (P02-P05, incl. the 1890-1923 window) are each collapsed into input flags/enum; their internals are not checked.
-/

namespace CaliforniaLaw.CCP.S354_45

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The kind of claim (P06, P07). -/
inductive ClaimKind where
  /-- Claim from a bank's failure to pay or turn over deposited assets (P04). -/
  | deposited
  /-- Claim from a bank's failure to turn over looted assets (P05). -/
  | looted
  /-- Any other claim. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one plaintiff and action (CCP 354.45). -/
structure Case where
  /-- True if the plaintiff is an Armenian Genocide victim: a person living in the Ottoman Empire 1890-1923 who died, was injured in person or property, was deported or escaped persecution then (P02). -/
  isVictim : Bool := false
  /-- True if the plaintiff is an heir or beneficiary of such a victim (P06). -/
  isHeirOrBeneficiary : Bool := false
  /-- True if the plaintiff resides in California (P06, P07). -/
  residesInCalifornia : Bool := false
  /-- True if the defendant is a bank: a banking or financial institution, including a bond issuer, that did business in Ottoman Turkey at any time 1890-1923 (P03). -/
  defendantIsBank : Bool := false
  /-- The kind of claim (P04, P05, P06). -/
  claimKind : ClaimKind := ClaimKind.other
  /-- True if the court is a court of competent jurisdiction in California (P06). -/
  californiaCourt : Bool := true
  /-- The date the action was filed (P07). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

-- Helpers (not part of the header).
/-- Sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- The plaintiff is a victim, or an heir or beneficiary of one, and resides in California. -/
def qualifiedPlaintiff (c : Case) : Bool :=
  (c.isVictim || c.isHeirOrBeneficiary) && c.residesInCalifornia

/-- The claim is for deposited or looted assets. -/
def assetClaim (c : Case) : Bool :=
  match c.claimKind with
  | ClaimKind.deposited => true
  | ClaimKind.looted => true
  | ClaimKind.other => false

/-- Whether the plaintiff may bring or continue the action in a California court under subdivision (b): 1 yes, 0 no. -/
/- P06: "(b) Notwithstanding any other law, any Armenian Genocide victim, or heir or beneficiary of an
   Armenian Genocide victim, who resides in this state and has a claim arising out of a failure of a bank
   to pay or turn over deposited assets, or to turn over looted assets, may bring an action or may
   continue a pending action, to recover on that claim in any court of competent jurisdiction in this
   state ..." -/
def mayBringAction (c : Case) : Nat :=
  if qualifiedPlaintiff c && c.defendantIsBank && assetClaim c && c.californiaCourt then 1 else 0

/-- Whether the action is protected from dismissal for failing to meet the statute of limitations under subdivision (c): 1 protected, 0 not protected by this section. It does NOT say whether the limitations period was in fact missed or whether other defences apply. -/
/- P07: "(c) Any action, including any pending action brought by an Armenian Genocide victim, or the heir or
   beneficiary of an Armenian Genocide victim, who resides in this state, seeking payment for, or the
   return of, deposited assets, or the return of looted assets, shall not be dismissed for failure to
   comply with the applicable statute of limitation, if the action is filed on or before December 31,
   2016."
   Subdivision (c) does not mention a bank defendant or the court, so neither is required here
   (see questions). The date is inclusive. -/
def protectedFromLimitationsDismissal (c : Case) : Nat :=
  if qualifiedPlaintiff c && assetClaim c && Nat.ble (dateKey c.filingDate) 20161231 then 1 else 0

def okCase : Case :=
  { isVictim := true, residesInCalifornia := true, defendantIsBank := true,
    claimKind := ClaimKind.deposited, filingDate := { year := 2016, month := 12, day := 31 } }

#guard mayBringAction okCase == 1
#guard mayBringAction { okCase with claimKind := ClaimKind.looted } == 1
#guard mayBringAction { okCase with claimKind := ClaimKind.other } == 0
#guard mayBringAction { okCase with isVictim := false, isHeirOrBeneficiary := true } == 1
#guard mayBringAction { okCase with isVictim := false } == 0
#guard mayBringAction { okCase with residesInCalifornia := false } == 0
#guard mayBringAction { okCase with defendantIsBank := false } == 0
#guard mayBringAction { okCase with californiaCourt := false } == 0
#guard protectedFromLimitationsDismissal okCase == 1
#guard protectedFromLimitationsDismissal { okCase with filingDate := { year := 2017, month := 1, day := 1 } } == 0
#guard protectedFromLimitationsDismissal { okCase with filingDate := { year := 2016, month := 12, day := 30 } } == 1
#guard protectedFromLimitationsDismissal { okCase with claimKind := ClaimKind.other } == 0
#guard protectedFromLimitationsDismissal { okCase with residesInCalifornia := false } == 0
#guard protectedFromLimitationsDismissal { okCase with isVictim := false } == 0
#guard protectedFromLimitationsDismissal { okCase with defendantIsBank := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- victim deposited (P02 P03 P04 P06): resident victim, bank, deposited assets
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited} == 1)

-- victim looted (P05 P06): looted assets claim
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.looted} == 1)

-- heir deposited (P06): heir or beneficiary may sue
#guard (mayBringAction {isHeirOrBeneficiary := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited} == 1)

-- other claim (P06): only deposited or looted claims
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.other} == 0)

-- not victim or heir (P06): plaintiff must be victim or heir/beneficiary
#guard (mayBringAction {residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited} == 0)

-- non-resident (P06): must reside in this state
#guard (mayBringAction {isVictim := true, residesInCalifornia := false, defendantIsBank := true, claimKind := ClaimKind.deposited} == 0)

-- not a bank (P03 P06): claim must arise from failure of a bank
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsBank := false, claimKind := ClaimKind.deposited} == 0)

-- not California court (P06): court of competent jurisdiction in this state
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited, californiaCourt := false} == 0)

-- late filing still may bring (P06): (b) has no date limit
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.looted, filingDate := ⟨2020, 5, 1⟩} == 1)

-- filed 2016-12-31 (P07): on or before December 31, 2016
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited, filingDate := ⟨2016, 12, 31⟩} == 1)

-- filed 2016-12-30 (P07): before deadline
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited, filingDate := ⟨2016, 12, 30⟩} == 1)

-- filed 2017-01-01 (P07): after deadline
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited, filingDate := ⟨2017, 1, 1⟩} == 0)

-- looted filed 2010 (P07): return of looted assets, timely
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.looted, filingDate := ⟨2010, 6, 1⟩} == 1)

-- heir filed 2016-12-31 (P07): heir or beneficiary covered
#guard (protectedFromLimitationsDismissal {isHeirOrBeneficiary := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.looted, filingDate := ⟨2016, 12, 31⟩} == 1)

-- other claim not protected (P07): only deposited or looted assets claims
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.other, filingDate := ⟨2010, 6, 1⟩} == 0)

-- non-resident not protected (P07): plaintiff must reside in this state
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := false, defendantIsBank := true, claimKind := ClaimKind.deposited, filingDate := ⟨2010, 6, 1⟩} == 0)

-- stranger not protected (P07): must be victim or heir/beneficiary
#guard (protectedFromLimitationsDismissal {residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.deposited, filingDate := ⟨2010, 6, 1⟩} == 0)

-- filed 2018 looted (P07): after deadline
#guard (protectedFromLimitationsDismissal {isHeirOrBeneficiary := true, residesInCalifornia := true, defendantIsBank := true, claimKind := ClaimKind.looted, filingDate := ⟨2018, 1, 15⟩} == 0)

end CaliforniaLaw.CCP.S354_45

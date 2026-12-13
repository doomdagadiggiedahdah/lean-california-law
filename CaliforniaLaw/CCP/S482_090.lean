/-!
# Code of Civil Procedure § 482.090

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) Several writs in the same form may be issued simultaneously or from time to time upon the same undertaking, whether or not any writ previously issued has been returned.

**P02** (b) After the return of the writ of attachment, or upon the filing by the plaintiff of an affidavit setting forth the loss of the writ of attachment, the clerk, upon demand of the plaintiff at any time before judgment, may issue an alias writ which shall be in the same form as the original without requirement of a new undertaking.

**P03** (c) The date of
issuance of a writ of attachment shall be deemed to be the date the writ is first issued.
-/

/-!
## Choices made where the text is open

- P02 says the clerk "may" issue the alias writ; I read the function as "is permitted", not that the clerk must. Please confirm.
- P01 (several writs on the same undertaking) is not modelled; the header has no field for it.
- The header says the in-force date is only known to be between 1974-01-01 and 1976-01-01; nothing is modelled from that.
-/

/-!
## Points a checker marked as unclear or missing

- P03 deems a writ's issuance date to be the date that writ was first issued. The code returns the head of one list of dates for all writs on the undertaking. Under P01, separately issued writs could each have their own first-issue date. With one writ plus alias re-issuances the code is right. It also relies on the list being sorted earliest first, as its documentation says.
- P01 permits several writs on the same undertaking whether or not earlier writs were returned. There is no function for this. It is permissive and does not change the modelled answers.
-/

namespace CaliforniaLaw.CCP.S482_090

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Writ of attachment situation, from CCP 482.090. -/
structure Case where
  /-- P01, P03: dates on which writs of attachment on this undertaking were issued, as first issuances, earliest first. -/
  issueDates : List Date := []
  /-- (b) P02: the original writ has been returned. -/
  writReturned : Bool := false
  /-- (b) P02: the plaintiff filed an affidavit setting forth the loss of the writ. -/
  lossAffidavitFiled : Bool := false
  /-- (b) P02: the plaintiff demanded an alias writ. -/
  plaintiffDemanded : Bool := false
  /-- (b) P02: the demand is made before judgment. -/
  beforeJudgment : Bool := false
  deriving DecidableEq, Repr

/-- Whether the clerk may issue an alias writ under (b) without a new undertaking (writ returned or
loss affidavit filed, plaintiff's demand, before judgment). -/
/- P02: "After the return of the writ of attachment, or upon the filing by the plaintiff of an
affidavit setting forth the loss of the writ of attachment, the clerk, upon demand of the plaintiff
at any time before judgment, may issue an alias writ which shall be in the same form as the original
without requirement of a new undertaking."
Reading: (returned OR loss affidavit) AND demand AND before judgment. -/
def mayIssueAlias (c : Case) : Bool :=
  (c.writReturned || c.lossAffidavitFiled) && c.plaintiffDemanded && c.beforeJudgment

/-- Date deemed the date of issuance of the writ under (c): the first issue date in issueDates,
or none if no writ has been issued. -/
/- P03: "The date of issuance of a writ of attachment shall be deemed to be the date the writ is
first issued." -/
def deemedIssuanceDate (c : Case) : Option Date :=
  c.issueDates.head?

#guard mayIssueAlias { writReturned := true, plaintiffDemanded := true, beforeJudgment := true } == true
#guard mayIssueAlias { lossAffidavitFiled := true, plaintiffDemanded := true, beforeJudgment := true } == true
#guard mayIssueAlias { plaintiffDemanded := true, beforeJudgment := true } == false
#guard mayIssueAlias { writReturned := true, beforeJudgment := true } == false
#guard mayIssueAlias { writReturned := true, plaintiffDemanded := true } == false
#guard mayIssueAlias { writReturned := true, lossAffidavitFiled := true, plaintiffDemanded := true, beforeJudgment := true } == true
#guard mayIssueAlias {} == false
#guard deemedIssuanceDate {} == (none : Option Date)
#guard deemedIssuanceDate { issueDates := [{ year := 1980, month := 3, day := 5 }, { year := 1980, month := 4, day := 1 }] } == some ({ year := 1980, month := 3, day := 5 } : Date)
#guard deemedIssuanceDate { issueDates := [{ year := 1981, month := 1, day := 1 }] } == some ({ year := 1981, month := 1, day := 1 } : Date)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- returned, demanded, before judgment (P02): all conditions
#guard (mayIssueAlias {writReturned := true, plaintiffDemanded := true, beforeJudgment := true} == true)

-- loss affidavit, demanded, before judgment (P02): affidavit of loss alternative
#guard (mayIssueAlias {lossAffidavitFiled := true, plaintiffDemanded := true, beforeJudgment := true} == true)

-- both returned and affidavit (P02): either suffices
#guard (mayIssueAlias {writReturned := true, lossAffidavitFiled := true, plaintiffDemanded := true, beforeJudgment := true} == true)

-- neither returned nor affidavit (P02): needs return or loss affidavit
#guard (mayIssueAlias {plaintiffDemanded := true, beforeJudgment := true} == false)

-- no demand (P02): upon demand of the plaintiff
#guard (mayIssueAlias {writReturned := true, beforeJudgment := true} == false)

-- after judgment (P02): at any time before judgment
#guard (mayIssueAlias {writReturned := true, plaintiffDemanded := true} == false)

-- affidavit, after judgment (P02): before judgment required
#guard (mayIssueAlias {lossAffidavitFiled := true, plaintiffDemanded := true} == false)

-- default (P02): nothing met
#guard (mayIssueAlias {} == false)

-- no writ issued (P03): no issuance
#guard (deemedIssuanceDate {} == (none : Option Date))

-- one writ (P03): first issued date
#guard (deemedIssuanceDate {issueDates := [⟨2024, 3, 5⟩]} == some (⟨2024, 3, 5⟩ : Date))

-- several writs (P01 P03): date the writ is first issued
#guard (deemedIssuanceDate {issueDates := [⟨2024, 3, 5⟩, ⟨2024, 4, 1⟩, ⟨2025, 1, 2⟩]} == some (⟨2024, 3, 5⟩ : Date))

-- several writs same year (P03): first date, not later
#guard (deemedIssuanceDate {issueDates := [⟨2024, 1, 31⟩, ⟨2024, 2, 1⟩]} == some (⟨2024, 1, 31⟩ : Date))

end CaliforniaLaw.CCP.S482_090

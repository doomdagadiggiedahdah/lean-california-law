/-!
# Business and Professions Code § 17511.8

Status: **passed**

## The law

Stats. 1985, Ch. 1009, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** No salesperson shall solicit prospective purchasers on behalf of a telephonic seller who is not currently registered with the department pursuant to this article.

**P02** Any salesperson who violates this section is guilty of a misdemeanor punishable by imprisonment in the county jail for not more than six months, by a fine not exceeding two thousand five hundred dollars ($2,500), or by both that fine and imprisonment.
-/

/-!
## Points a checker marked as unclear or missing

- The punishment is modeled only by its maximums (6 months, $2,500). The text sets no minimum, so this matches.
-/

namespace CaliforniaLaw.BPC.S17511_8

/-- Facts about a salesperson soliciting for a telephonic seller (BPC 17511.8). -/
structure Case where
  /-- P01: the person is a salesperson. -/
  isSalesperson : Bool := false
  /-- P01: the person solicited prospective purchasers. -/
  solicitedProspectivePurchasers : Bool := false
  /-- P01: the solicitation was on behalf of a telephonic seller. -/
  onBehalfOfTelephonicSeller : Bool := false
  /-- P01: the seller was currently registered with the department under this article. -/
  sellerCurrentlyRegistered : Bool := false
  deriving DecidableEq, Repr

/-- True if the salesperson violated the section (P01) and so is guilty of a misdemeanor (P02). -/
/- P01 "No salesperson shall solicit prospective purchasers on behalf of a telephonic seller who is not currently registered with the department pursuant to this article." -/
def isViolation (c : Case) : Bool :=
  c.isSalesperson && c.solicitedProspectivePurchasers && c.onBehalfOfTelephonicSeller && !c.sellerCurrentlyRegistered

/-- Maximum fine in cents for the violation (P02: $2,500 = 250000); 0 if no violation. Fine may be combined with jail. -/
/- P02 "a fine not exceeding two thousand five hundred dollars ($2,500)" -/
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 250000 else 0

/-- Maximum county jail time in months for the violation (P02: six); 0 if no violation. -/
/- P02 "imprisonment in the county jail for not more than six months" -/
def maxJailMonths (c : Case) : Nat :=
  if isViolation c then 6 else 0

#guard isViolation ({ isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true } : Case) == true
#guard isViolation ({ isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true, sellerCurrentlyRegistered := true } : Case) == false
#guard isViolation ({ solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true } : Case) == false
#guard isViolation ({ isSalesperson := true, onBehalfOfTelephonicSeller := true } : Case) == false
#guard isViolation ({ isSalesperson := true, solicitedProspectivePurchasers := true } : Case) == false
#guard maxFineCents ({ isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true } : Case) == 250000
#guard maxJailMonths ({ isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true } : Case) == 6
#guard maxFineCents ({} : Case) == 0
#guard maxJailMonths ({} : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation (P01 P02): unregistered seller
#guard (isViolation {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true, sellerCurrentlyRegistered := false} == true)

-- registered seller (P01): seller registered
#guard (isViolation {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true, sellerCurrentlyRegistered := true} == false)

-- not salesperson (P01): applies to salespersons
#guard (isViolation {isSalesperson := false, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true} == false)

-- no solicitation (P01): no solicitation
#guard (isViolation {isSalesperson := true, solicitedProspectivePurchasers := false, onBehalfOfTelephonicSeller := true} == false)

-- not for telephonic seller (P01): not on behalf of telephonic seller
#guard (isViolation {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := false} == false)

-- fine on violation (P02): $2,500
#guard (maxFineCents {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true} == 250000)

-- fine no violation (P02): no violation
#guard (maxFineCents {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true, sellerCurrentlyRegistered := true} == 0)

-- fine not salesperson (P02): no violation
#guard (maxFineCents {solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true} == 0)

-- jail on violation (P02): six months
#guard (maxJailMonths {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true} == 6)

-- jail no violation (P02): no violation
#guard (maxJailMonths {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true, sellerCurrentlyRegistered := true} == 0)

-- jail no solicitation (P02): no violation
#guard (maxJailMonths {isSalesperson := true, onBehalfOfTelephonicSeller := true} == 0)

-- both penalties together (P02): both may be imposed
#guard (maxFineCents {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true} == 250000 && maxJailMonths {isSalesperson := true, solicitedProspectivePurchasers := true, onBehalfOfTelephonicSeller := true} == 6)

end CaliforniaLaw.BPC.S17511_8

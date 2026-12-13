/-!
# Code of Civil Procedure § 354.5

Status: **passed**

## The law

Stats. 1999, Ch. 827, Sec. 1 (AB 600, 1999-00 session). In force from 1999-10-10.

**P01** (a) The following definitions govern the construction of this section:

**P02** (1) “Holocaust victim” means any person who was persecuted during the period of 1929 to 1945, inclusive, by Nazi Germany, its allies, or sympathizers.

**P03** (2) “Related company” means any parent, subsidiary, reinsurer, successor in interest, managing general agent, or affiliate company of the insurer.

**P04** (3) “Insurer” means an insurance provider doing business in the state, or whose contacts in the state satisfy the constitutional requirements for jurisdiction, that sold life, property, liability, health, annuities, dowry, educational, casualty, or any other insurance covering persons or property to persons in Europe at any time before 1945, directly or through a related company, whether the sale of the insurance occurred before or after the insurer and the related company became related.

**P05** (b) Notwithstanding any other provision of law, any Holocaust victim, or heir or beneficiary of a Holocaust victim, who resides in this state and has a claim arising out of an insurance policy or policies purchased or in effect in Europe before 1945 from an insurer described in paragraph (3) of subdivision (a), may bring a legal action to recover on that claim in any superior court of the state for the
county in which the plaintiff or one of the plaintiffs resides, which court shall be vested with jurisdiction over that action until its completion or resolution.

**P06** (c) Any action brought by a Holocaust victim or the heir or beneficiary of a Holocaust victim, whether a resident or nonresident of this state, seeking proceeds of the insurance policies issued or in effect before 1945 shall not be dismissed for failure to comply with the applicable statute of limitation, provided the action is commenced on or before December 31, 2010.
-/

/-!
## Choices made where the text is open

- Subdivision (c) speaks of "the insurance policies issued or in effect before 1945" without saying Europe or an insurer defendant. Modelled as requiring only victim/heir/beneficiary status, a claim from a pre-1945 European policy (the header's fact), and commencement on or before 2010-12-31. Confirm.
- Subdivision (b): "who resides in this state" is read as applying to both the victim and the heir/beneficiary.
- Header may lack: whether the policy in (c) must be European, and whether the "Holocaust victim" status itself must be proven for an heir (only isVictim of the victim is a fact; an heir case sets isHeirOrBeneficiary only).
- Subdivision (c): whether the defendant must be an insurer as described in (a)(3).
- Subdivision (c): whether the policy must be European (text says only "issued or in effect before 1945").
- Subdivision (c): whether the action must be in the superior court of the plaintiff's county.
-/

/-!
## Points a checker marked as unclear or missing

- P06 speaks of 'the insurance policies issued or in effect before 1945' without saying 'in Europe'; the code requires a pre-1945 European policy (claimFromPre1945EuropeanPolicy) for limitations protection. Reading 'the' as referring back to the European policies of (b) is fair, but a pre-1945 non-European policy could not be expressed either way.
-/

namespace CaliforniaLaw.CCP.S354_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one plaintiff and action (CCP 354.5). -/
structure Case where
  /-- True if the plaintiff is a Holocaust victim: persecuted 1929-1945 by Nazi Germany, its allies or sympathizers (P02). -/
  isVictim : Bool := false
  /-- True if the plaintiff is an heir or beneficiary of a Holocaust victim (P05, P06). -/
  isHeirOrBeneficiary : Bool := false
  /-- True if the plaintiff resides in California (P05). -/
  residesInCalifornia : Bool := false
  /-- True if the defendant is an insurer: doing business in California or with constitutionally sufficient contacts, that sold insurance covering persons or property to persons in Europe before 1945, directly or through a related company (P03, P04). -/
  defendantIsInsurer : Bool := false
  /-- True if the claim arises from an insurance policy purchased or in effect in Europe before 1945 (P05, P06). -/
  claimFromPre1945EuropeanPolicy : Bool := false
  /-- True if the action is in the superior court of the county where the plaintiff or one of the plaintiffs resides (P05). -/
  inSuperiorCourtOfPlaintiffCounty : Bool := false
  /-- The date the action was commenced (P06). -/
  commencementDate : Date := {}
  deriving DecidableEq, Repr

/-- Whether the plaintiff may bring the action in the superior court of the plaintiff's county under subdivision (b): 1 yes, 0 no. -/
-- P05: "any Holocaust victim, or heir or beneficiary of a Holocaust victim, who resides in this state and has a claim arising out of an insurance policy or policies purchased or in effect in Europe before 1945 from an insurer described in paragraph (3) of subdivision (a), may bring a legal action ... in any superior court of the state for the county in which the plaintiff or one of the plaintiffs resides"
def mayBringAction (c : Case) : Nat :=
  if (c.isVictim || c.isHeirOrBeneficiary) && c.residesInCalifornia && c.defendantIsInsurer
      && c.claimFromPre1945EuropeanPolicy && c.inSuperiorCourtOfPlaintiffCounty then 1 else 0

/-- Whether the action is protected from dismissal for failing to comply with the statute of limitations under subdivision (c): 1 protected, 0 not protected by this section. Residence is not required for (c). It does NOT say whether the limitations period was in fact missed. -/
-- P06: "Any action brought by a Holocaust victim or the heir or beneficiary of a Holocaust victim, whether a resident or nonresident of this state, seeking proceeds of the insurance policies issued or in effect before 1945 shall not be dismissed for failure to comply with the applicable statute of limitation, provided the action is commenced on or before December 31, 2010."
-- Plainest reading: (c) does not itself require an insurer defendant or a California court.
def protectedFromLimitationsDismissal (c : Case) : Nat :=
  if (c.isVictim || c.isHeirOrBeneficiary) && c.claimFromPre1945EuropeanPolicy
      && decide (c.commencementDate.year * 10000 + c.commencementDate.month * 100
                  + c.commencementDate.day ≤ 20101231) then 1 else 0

def d2010 : Date := { year := 2010, month := 12, day := 31 }
def d2011 : Date := { year := 2011, month := 1, day := 1 }

#guard mayBringAction {} = 0
#guard mayBringAction { isVictim := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true } = 1
#guard mayBringAction { isHeirOrBeneficiary := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true } = 1
#guard mayBringAction { isVictim := true, residesInCalifornia := false, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true } = 0
#guard mayBringAction { isVictim := true, residesInCalifornia := true, defendantIsInsurer := false, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true } = 0
#guard protectedFromLimitationsDismissal { isVictim := true, claimFromPre1945EuropeanPolicy := true, commencementDate := d2010 } = 1
#guard protectedFromLimitationsDismissal { isVictim := true, claimFromPre1945EuropeanPolicy := true, commencementDate := d2011 } = 0
#guard protectedFromLimitationsDismissal { isHeirOrBeneficiary := true, claimFromPre1945EuropeanPolicy := true, commencementDate := { year := 2010, month := 12, day := 30 } } = 1
#guard protectedFromLimitationsDismissal { claimFromPre1945EuropeanPolicy := true, commencementDate := d2010 } = 0
#guard protectedFromLimitationsDismissal { isVictim := true, residesInCalifornia := false, claimFromPre1945EuropeanPolicy := true, commencementDate := d2010 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- resident victim, all met (P05): all (b) conditions
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true} == 1)

-- resident heir (P05): heir or beneficiary qualifies
#guard (mayBringAction {isHeirOrBeneficiary := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true} == 1)

-- neither victim nor heir (P05): wrong plaintiff
#guard (mayBringAction {residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true} == 0)

-- nonresident under (b) (P05): must reside in state
#guard (mayBringAction {isVictim := true, residesInCalifornia := false, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true} == 0)

-- defendant not insurer (P04 P05): insurer as described in (a)(3)
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsInsurer := false, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true} == 0)

-- claim not from pre-1945 European policy (P05): claim must arise from such a policy
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := false, inSuperiorCourtOfPlaintiffCounty := true} == 0)

-- wrong court (P05): superior court of plaintiff's county
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := false} == 0)

-- (b) has no date limit (P05): (b) sets no deadline
#guard (mayBringAction {isVictim := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true, commencementDate := {year := 2015, month := 6, day := 1}} == 1)

-- nonresident, Dec 31 2010 (P06): on or before Dec 31 2010; residence not required
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := false, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true, commencementDate := {year := 2010, month := 12, day := 31}} == 1)

-- Jan 1 2011 (P06): after deadline
#guard (protectedFromLimitationsDismissal {isVictim := true, residesInCalifornia := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true, commencementDate := {year := 2011, month := 1, day := 1}} == 0)

-- Dec 30 2010 heir (P06): before deadline
#guard (protectedFromLimitationsDismissal {isHeirOrBeneficiary := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true, commencementDate := {year := 2010, month := 12, day := 30}} == 1)

-- (c) neither victim nor heir (P06): wrong plaintiff
#guard (protectedFromLimitationsDismissal {defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := true, inSuperiorCourtOfPlaintiffCounty := true, commencementDate := {year := 2009, month := 1, day := 1}} == 0)

-- (c) not pre-1945 policy (P06): must seek proceeds of pre-1945 policies
#guard (protectedFromLimitationsDismissal {isVictim := true, defendantIsInsurer := true, claimFromPre1945EuropeanPolicy := false, inSuperiorCourtOfPlaintiffCounty := true, commencementDate := {year := 2009, month := 1, day := 1}} == 0)

end CaliforniaLaw.CCP.S354_5

/-!
# Code of Civil Procedure § 354.4

Status: **passed**

## The law

Stats. 2011, Ch. 70, Sec. 1 (AB 173, 2011-12 session). In force from 2011-07-08.

**P01** (a) The following definitions govern the construction of this section:

**P02** (1) “Armenian Genocide victim” means any person of Armenian or other ancestry living in the Ottoman Empire during the period of 1915 to 1923, inclusive, who died, was deported, or escaped to avoid persecution during that period.

**P03** (2) “Insurer” means an insurance provider doing business in the state, or whose contacts in the state satisfy the constitutional requirements for jurisdiction, that sold life, property, liability, health, annuities, dowry, educational, casualty, or any other insurance covering persons or property to persons in Europe or Asia at any time between 1875 and 1923.

**P04** (b) Notwithstanding any other provision of law, any Armenian Genocide victim, or heir or beneficiary of an Armenian Genocide victim, who resides in this state and has a claim arising out of an insurance policy or policies purchased or in effect in Europe or Asia between 1875 and 1923 from an insurer described in paragraph (2) of subdivision (a), may bring a legal action or may continue a pending legal action to recover on that claim in any court of competent jurisdiction in this state, which court shall be deemed the proper forum
for that action until its completion or resolution.

**P05** (c) Any action, including any pending action brought by an Armenian Genocide victim or the heir or beneficiary of an Armenian Genocide victim, whether a resident or nonresident of this state, seeking benefits under the insurance policies issued or in effect between 1875 and 1923 shall not be dismissed for failure to comply with the applicable statute of limitation, provided the action is filed on or before December 31, 2016.

**P06** (d) The provisions of this section are severable.

**P07** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- Subdivision (c) does not say whether the defendant must be an insurer described in (a)(2); I did not require it.
- Subdivision (c) has no residence requirement ("resident or nonresident"); (b) does. I followed that.
- Header has one fact for "doing business in the state" or "contacts satisfying constitutional requirements" and the insurer must also have sold insurance in Europe/Asia; I read it as both facts required.
- Whether the person is "a victim" and who counts as an "heir or beneficiary" is supplied as a fact; the section leaves it to the court.
- (c) says "pending action": I did not model whether an action filed before the section took effect (2011-07-08) counts differently.
- Header has no separate fact for whether the plaintiff's claim "arises out of" the policy beyond seeksPolicyBenefits.
- Whether subdivision (c) protection requires that the defendant be an "insurer" as defined in (a)(2); (c) does not mention the insurer.
- Whether mayBringAction requires `seeksPolicyBenefits` (b) speaks of a claim "arising out of" a policy and an action "to recover on that claim".
-/

/-!
## Points a checker marked as unclear or missing

- (b) also allows 'continuing a pending action', and the deemed-proper-forum effect is not separately modeled. mayBringAction covers both.
- victim status (P02: residence in the Ottoman Empire 1915-1923, plus death, deportation, or escape) and the 1875-1923 window are single flags, so the inclusive year boundaries cannot be tested.
-/

namespace CaliforniaLaw.CCP.S354_4

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One claim by an Armenian Genocide victim or successor against an insurer (CCP 354.4). -/
structure Case where
  /-- The person was of Armenian or other ancestry living in the Ottoman Empire 1915-1923 inclusive and died, was deported, or escaped to avoid persecution then (P02). -/
  personIsArmenianGenocideVictim : Bool := false
  /-- The plaintiff is the victim, or an heir or beneficiary of the victim (P04). -/
  plaintiffIsVictimHeirOrBeneficiary : Bool := false
  /-- The plaintiff resides in this state (P04; not required for subdivision (c), P05). -/
  plaintiffResidesInState : Bool := false
  /-- The policy was purchased or in effect in Europe or Asia between 1875 and 1923 (P04). -/
  policyInEuropeOrAsia1875To1923 : Bool := false
  /-- The policy was issued or in effect between 1875 and 1923 (P05). -/
  policyIssuedOrInEffect1875To1923 : Bool := false
  /-- The defendant does business in this state, or has contacts here meeting constitutional jurisdiction requirements (P03). -/
  insurerDoesBusinessOrContactsInState : Bool := false
  /-- The defendant sold insurance of any kind to persons in Europe or Asia at some time between 1875 and 1923 (P03). -/
  insurerSoldInEuropeOrAsia1875To1923 : Bool := false
  /-- The action is to recover on the claim or seeks benefits under such policies (P04, P05). -/
  seeksPolicyBenefits : Bool := true
  /-- Date the action was filed (P05). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the plaintiff may bring (or continue) a legal action in a competent court of this state under subdivision (b): victim/heir/beneficiary, resident of this state, claim on a policy purchased or in effect in Europe or Asia 1875-1923, against a qualifying insurer (P03, P04). Does not say whether the claim succeeds. -/
/- "any Armenian Genocide victim, or heir or beneficiary of an Armenian Genocide victim, who resides in this
   state and has a claim arising out of an insurance policy or policies purchased or in effect in Europe or
   Asia between 1875 and 1923 from an insurer described in paragraph (2) of subdivision (a), may bring a
   legal action or may continue a pending legal action to recover on that claim in any court of competent
   jurisdiction in this state". Insurer: "doing business in the state, or whose contacts in the state satisfy
   the constitutional requirements for jurisdiction, that sold ... insurance ... to persons in Europe or Asia
   at any time between 1875 and 1923." Reading: (business OR contacts) AND sold; the header combines the
   first two in one fact. -/
def mayBringAction (c : Case) : Bool :=
  c.personIsArmenianGenocideVictim && c.plaintiffIsVictimHeirOrBeneficiary
    && c.plaintiffResidesInState && c.policyInEuropeOrAsia1875To1923
    && c.insurerDoesBusinessOrContactsInState && c.insurerSoldInEuropeOrAsia1875To1923
    && c.seeksPolicyBenefits

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) || (a.year == b.year &&
    (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- True if the action may not be dismissed for failing the statute of limitation under subdivision (c): brought by a victim, heir or beneficiary (resident or not), seeking benefits under policies issued or in effect 1875-1923, and filed on or before December 31, 2016 (P05). false means this section gives no such protection. -/
/- "Any action ... brought by an Armenian Genocide victim or the heir or beneficiary of an Armenian Genocide
   victim, whether a resident or nonresident of this state, seeking benefits under the insurance policies
   issued or in effect between 1875 and 1923 shall not be dismissed for failure to comply with the applicable
   statute of limitation, provided the action is filed on or before December 31, 2016."
   Plainest reading: no insurer-qualification or residence requirement in (c). -/
def protectedFromLimitationDismissal (c : Case) : Bool :=
  c.personIsArmenianGenocideVictim && c.plaintiffIsVictimHeirOrBeneficiary
    && c.policyIssuedOrInEffect1875To1923 && c.seeksPolicyBenefits
    && dateLe c.filingDate (Date.mk 2016 12 31)

def okBring : Case :=
  { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true,
    plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := true,
    policyIssuedOrInEffect1875To1923 := true,
    insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := true }

#guard mayBringAction okBring == true
#guard mayBringAction { okBring with plaintiffResidesInState := false } == false
#guard mayBringAction { okBring with insurerSoldInEuropeOrAsia1875To1923 := false } == false
#guard mayBringAction { okBring with insurerDoesBusinessOrContactsInState := false } == false
#guard mayBringAction { okBring with personIsArmenianGenocideVictim := false } == false
#guard mayBringAction { okBring with policyInEuropeOrAsia1875To1923 := false } == false
#guard protectedFromLimitationDismissal { okBring with filingDate := Date.mk 2016 12 31 } == true
#guard protectedFromLimitationDismissal { okBring with filingDate := Date.mk 2017 1 1 } == false
#guard protectedFromLimitationDismissal { okBring with filingDate := Date.mk 2016 12 30 } == true
#guard protectedFromLimitationDismissal { okBring with plaintiffResidesInState := false, policyIssuedOrInEffect1875To1923 := true, filingDate := Date.mk 2010 5 5 } == true
#guard protectedFromLimitationDismissal { okBring with policyIssuedOrInEffect1875To1923 := false, filingDate := Date.mk 2010 5 5 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- resident heir, qualifying insurer (P02 P03 P04): all elements of (b)
#guard (mayBringAction { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := true, insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := true } == true)

-- non-resident (P04): (b) requires residence in this state
#guard (mayBringAction { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := false, policyInEuropeOrAsia1875To1923 := true, insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := true } == false)

-- not victim (P02 P04): not an Armenian Genocide victim
#guard (mayBringAction { personIsArmenianGenocideVictim := false, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := true, insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := true } == false)

-- plaintiff not heir (P04): wrong plaintiff
#guard (mayBringAction { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := false, plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := true, insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := true } == false)

-- policy outside Europe/Asia window (P04): policy requirement
#guard (mayBringAction { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := false, insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := true } == false)

-- insurer no state contacts (P03): not an insurer as defined
#guard (mayBringAction { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := true, insurerDoesBusinessOrContactsInState := false, insurerSoldInEuropeOrAsia1875To1923 := true } == false)

-- insurer did not sell in Europe/Asia (P03): not an insurer as defined
#guard (mayBringAction { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyInEuropeOrAsia1875To1923 := true, insurerDoesBusinessOrContactsInState := true, insurerSoldInEuropeOrAsia1875To1923 := false } == false)

-- filed 2016-12-31 (P05): on the deadline
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyIssuedOrInEffect1875To1923 := true, filingDate := { year := 2016, month := 12, day := 31 } } == true)

-- filed 2017-01-01 (P05): after the deadline
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyIssuedOrInEffect1875To1923 := true, filingDate := { year := 2017, month := 1, day := 1 } } == false)

-- filed 2016-12-30 (P05): before the deadline
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyIssuedOrInEffect1875To1923 := true, filingDate := { year := 2016, month := 12, day := 30 } } == true)

-- non-resident timely (P05): resident or nonresident
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := false, policyIssuedOrInEffect1875To1923 := true, filingDate := { year := 2012, month := 5, day := 1 } } == true)

-- policy outside window (P05): policy must be issued or in effect 1875-1923
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyIssuedOrInEffect1875To1923 := false, filingDate := { year := 2012, month := 5, day := 1 } } == false)

-- not seeking benefits (P05): must seek benefits under the policies
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := true, policyIssuedOrInEffect1875To1923 := true, seeksPolicyBenefits := false, filingDate := { year := 2012, month := 5, day := 1 } } == false)

-- plaintiff not heir timely (P05): must be brought by victim, heir or beneficiary
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := false, plaintiffResidesInState := true, policyIssuedOrInEffect1875To1923 := true, filingDate := { year := 2012, month := 5, day := 1 } } == false)

-- filed 2018 non-resident (P05): late
#guard (protectedFromLimitationDismissal { personIsArmenianGenocideVictim := true, plaintiffIsVictimHeirOrBeneficiary := true, plaintiffResidesInState := false, policyIssuedOrInEffect1875To1923 := true, filingDate := { year := 2018, month := 1, day := 1 } } == false)

end CaliforniaLaw.CCP.S354_4

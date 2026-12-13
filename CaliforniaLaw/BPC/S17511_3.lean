/-!
# Business and Professions Code § 17511.3

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 2 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** (a) Not less than 10 days before doing business in this state, a telephonic seller shall register with the department by filing with the Consumer Protection Section of the department the information required by Section 17511.4 and a filing fee of fifty dollars ($50).

**P02** A seller shall be deemed to do business in this state if the seller solicits prospective purchasers from locations in this state or solicits prospective purchasers who are located in this state.

**P03** A person claiming an exemption pursuant to paragraph (19) of subdivision (d) of Section 17511.1 shall file with the Consumer Protection Section of the department, in lieu of the information required by subdivisions (a) to (o), inclusive, of Section 17511.4, the information required by
subdivision (p) of Section 17511.4 and a filing fee of fifty dollars ($50).

**P04** The information required by Section 17511.4 shall be submitted on a form provided by the Attorney General and shall be verified by a declaration signed by each principal of the telephonic seller under penalty of perjury.

**P05** The declaration shall specify the date and location of signing.

**P06** Information submitted pursuant to subdivision (j) or (k) of Section 17511.4 shall be clearly identified and appended to the filing.

**P07** The information submitted pursuant to Section 17511.4 shall become part of the investigatory records and intelligence information compiled by the department for law enforcement purposes.

**P08** (b) Registration of a telephonic seller shall be valid for one year from the effective date thereof and may be annually renewed by making the filing required by Section 17511.4 and paying a filing fee of fifty dollars ($50).

**P09** (c) Whenever, before expiration of a seller’s annual registration, there is a material change in the information required by Section 17511.4, the seller shall, within 10 days, file an addendum updating the information with the Consumer Protection Section of the department.

**P10** However, changes in salespersons soliciting on behalf of a seller shall be updated by addendums filed, if necessary, in quarterly intervals computed from the effective date of registration.

**P11** The addendum shall provide the required information for all salespersons who are currently soliciting or have solicited on behalf of the seller at any time during the period between the filing of the registration, or the last addendum, and the current addendum, and shall include salespersons no longer soliciting for the seller as of the date of the filing of the current addendum.

**P12** (d) Upon receipt of a filing and filing fee
pursuant to subdivision (a) or (b), the department shall send the telephonic seller a written confirmation of receipt of the filing.

**P13** If the seller has more than one business location, the written confirmation shall be sent to the principal business location identified in the seller’s filing in sufficient number so that the seller has receipt of filing, within 10 days of receipt thereof, in a conspicuous place at each of the seller’s business locations and shall have available for inspection by any governmental agency at each location a copy of the entire registration statement which has been filed with the department.

**P14** Until confirmation of receipt of filing is received and posted, the seller shall post in a conspicuous place at each of the seller’s business locations within this state a copy of the first page of the registration form sent to the department.

**P15** The seller shall also post in close proximity to either the confirmation of receipt of filing, or until the confirmation is received, the first page of
the submitted registration form, the name of the individual or individuals in charge of each location from which the seller does business in this state, as defined in subdivision (a).
-/

/-!
## Choices made where the text is open

- P01/P03: whether a person claiming the (d)(19) exemption must still "register" under mustRegister; read as yes if they solicit in this state, since they file a reduced filing instead.
- P01: the 10-days-before timing is not modelled; the header has no date facts.
- P09: addendum fee is 0 because none is stated; confirm no fee applies to addendums.
- P08: "valid for one year from the effective date" is not modelled; no date facts in header.
- P02: "solicits ... from locations in this state" and "who are located in this state" both count; no ruling on out-of-state sellers calling in-state numbers beyond that.
- Whether mustRegister should be 1 when the filing kind is an exemption-claim filing (P03): the person files in lieu of the full information, which may or may not count as "registering".
- Whether filingFeeCents depends on whether the filer is a telephonic seller or does business in the state.
-/

/-!
## Points a checker marked as unclear or missing

- The 10-day lead time (P01), the 10-day addendum deadline vs. quarterly salesperson addendums (P09-P10), the one-year validity (P08), and the posting duties (P13-P15) are not modeled. They are outside the functions given.
-/

namespace CaliforniaLaw.BPC.S17511_3

/-- Kind of filing with the Consumer Protection Section (P01, P03, P08). -/
inductive FilingKind where
  /-- Initial registration under P01. -/
  | initialRegistration
  /-- Annual renewal under P08. -/
  | annualRenewal
  /-- Filing by a person claiming an exemption under 17511.1(d)(19) (P03). -/
  | exemptionClaimFiling
  /-- Addendum for a material change (P09). -/
  | addendum
  deriving DecidableEq, Repr

/-- Facts about one telephonic seller (P01-P03, P08-P09). -/
structure Case where
  /-- P01: the person is a telephonic seller. -/
  isTelephonicSeller : Bool := true
  /-- P02: the seller solicits prospective purchasers from locations in this state. -/
  solicitsFromLocationsInState : Bool := false
  /-- P02: the seller solicits prospective purchasers who are located in this state. -/
  solicitsPurchasersLocatedInState : Bool := false
  /-- P01, P03, P08: the kind of filing being made. -/
  filing : FilingKind := FilingKind.initialRegistration
  deriving DecidableEq, Repr

/-- 1 if the seller is deemed to do business in this state (P02) and so must register at least 10 days before doing business there (P01), else 0. Does NOT cover exemptions other than the P03 filing. -/
-- P01: "a telephonic seller shall register with the department" before doing business in this state.
-- P02: "A seller shall be deemed to do business in this state if the seller solicits prospective
-- purchasers from locations in this state or solicits prospective purchasers who are located in this state."
-- Either kind of solicitation suffices ("or"). The filing kind is ignored here.
def mustRegister (c : Case) : Nat :=
  if c.isTelephonicSeller && (c.solicitsFromLocationsInState || c.solicitsPurchasersLocatedInState)
  then 1 else 0

/-- Filing fee in cents for the filing kind: $50 (5000) for registration, renewal, or exemption-claim filing (P01, P03, P08); 0 for an addendum (no fee stated). -/
-- P01: "a filing fee of fifty dollars ($50)"; P03: exemption claimant files "a filing fee of fifty dollars ($50)";
-- P08: renewal by "paying a filing fee of fifty dollars ($50)"; P09 addendum: no fee stated.
def filingFeeCents (c : Case) : Nat :=
  match c.filing with
  | FilingKind.addendum => 0
  | _ => 5000

#guard mustRegister { solicitsFromLocationsInState := true } = 1
#guard mustRegister { solicitsPurchasersLocatedInState := true } = 1
#guard mustRegister { solicitsFromLocationsInState := true, solicitsPurchasersLocatedInState := true } = 1
#guard mustRegister {} = 0
#guard mustRegister { isTelephonicSeller := false, solicitsFromLocationsInState := true } = 0
#guard filingFeeCents { filing := FilingKind.initialRegistration } = 5000
#guard filingFeeCents { filing := FilingKind.annualRenewal } = 5000
#guard filingFeeCents { filing := FilingKind.exemptionClaimFiling } = 5000
#guard filingFeeCents { filing := FilingKind.addendum } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- solicits from CA and CA purchasers (P01 P02): deemed doing business in state
#guard (mustRegister {solicitsFromLocationsInState := true, solicitsPurchasersLocatedInState := true} == 1)

-- solicits only from CA locations (P02): either condition suffices
#guard (mustRegister {solicitsFromLocationsInState := true, solicitsPurchasersLocatedInState := false} == 1)

-- solicits only CA purchasers from outside (P02): either condition suffices
#guard (mustRegister {solicitsFromLocationsInState := false, solicitsPurchasersLocatedInState := true} == 1)

-- no CA connection (P02): not doing business in state
#guard (mustRegister {solicitsFromLocationsInState := false, solicitsPurchasersLocatedInState := false} == 0)

-- not telephonic seller, both (P01): duty is on telephonic sellers
#guard (mustRegister {isTelephonicSeller := false, solicitsFromLocationsInState := true, solicitsPurchasersLocatedInState := true} == 0)

-- not telephonic seller, from CA (P01): not a telephonic seller
#guard (mustRegister {isTelephonicSeller := false, solicitsFromLocationsInState := true} == 0)

-- not telephonic seller, CA purchasers (P01): not a telephonic seller
#guard (mustRegister {isTelephonicSeller := false, solicitsPurchasersLocatedInState := true} == 0)

-- initial registration fee (P01): $50
#guard (filingFeeCents {filing := FilingKind.initialRegistration} == 5000)

-- initial registration fee, in-state seller (P01): $50
#guard (filingFeeCents {filing := FilingKind.initialRegistration, solicitsFromLocationsInState := true, solicitsPurchasersLocatedInState := true} == 5000)

-- annual renewal fee (P08): $50 renewal
#guard (filingFeeCents {filing := FilingKind.annualRenewal} == 5000)

-- exemption claim fee (P03): $50 for exemption filing
#guard (filingFeeCents {filing := FilingKind.exemptionClaimFiling} == 5000)

-- addendum fee (P09): no fee stated for addendum
#guard (filingFeeCents {filing := FilingKind.addendum} == 0)

-- addendum fee, in-state seller (P09): no fee stated for addendum
#guard (filingFeeCents {filing := FilingKind.addendum, solicitsFromLocationsInState := true} == 0)

end CaliforniaLaw.BPC.S17511_3

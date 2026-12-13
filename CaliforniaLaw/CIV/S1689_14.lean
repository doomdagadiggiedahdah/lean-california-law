/-!
# Civil Code § 1689.14

Status: **passed**

## The law

Stats. 1995, Ch. 123, Sec. 1 (AB 1610, 1995-96 session). In force from 1995-07-18.

**P01** (a) Any home solicitation contract or offer for the repair or restoration of residential premises signed by the buyer on or after the date on which a disaster causes damage to the residential premises, but not later than midnight of the seventh business day after this date, shall be void, unless the buyer or his or her agent or insurance representative solicited the contract or offer at the appropriate trade premises of the seller.

**P02** Any contract covered by this subdivision shall not be void if solicited by the buyer or his or her agent
or insurance representative regardless of where the contract is made.

**P03** For purposes of this section, buyer solicitation includes a telephone call from the buyer to the appropriate trade premises of the seller whether or not the call is in response to a prior home solicitation.

**P04** (b) As used in this section and Section 1689.6, “disaster” means an earthquake, flood, fire, hurricane, riot, storm, tidal wave, or other similar sudden or catastrophic occurrence for which a state of emergency has been declared by the President of the United States or the Governor or for which a local emergency has been declared by the executive officer or governing body of any city, county, or city and county.
-/

/-!
## Choices made where the text is open

- P01 vs P02: P01 exempts a buyer-solicited contract only if solicited "at the appropriate trade premises"; P02 says a contract solicited by the buyer is not void "regardless of where the contract is made". I required both buyer-side solicitation and trade premises. Should buyer solicitation anywhere be enough?
- P04: does "for which a state of emergency has been declared" apply to every listed event (earthquake, flood, ...) or only to "other similar" occurrences? I applied it to all.
- P01: "business day" is not defined here. The header gives a count of business days, so I took it as given. "Seventh business day after" is read as 7 or fewer.
- P04: the header has one flag for President or Governor state of emergency; I did not check who declared it.
- Solicitation recorded as at the seller's trade premises but not by the buyer side: the facts are inconsistent, so left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes the exception depend on solicitation at the seller's trade premises. P02 says buyer-side solicitation saves the contract 'regardless of where the contract is made'. The code lets buyerSideSolicited alone exempt the contract. That follows P02's broader words and is a fair reading.
- 'not later than midnight of the seventh business day after this date' is coded as businessDaysAfterDisaster <= 7. The section does not say how to count when the disaster date is not itself a business day; the code takes the count as an input.
-/

namespace CaliforniaLaw.CIV.S1689_14

/-- One contract for repair of residential premises after a possible disaster (CIV 1689.14). -/
structure Case where
  /-- P01: the contract or offer is a home solicitation contract or offer. -/
  isHomeSolicitation : Bool := false
  /-- P01: it is for repair or restoration of residential premises. -/
  isRepairOrRestoration : Bool := false
  /-- P04: the event is an earthquake, flood, fire, hurricane, riot, storm, tidal wave, or similar sudden or catastrophic occurrence. -/
  isCatastrophicEvent : Bool := false
  /-- P04: a state of emergency was declared for it by the President or the Governor. -/
  stateEmergencyDeclared : Bool := false
  /-- P04: a local emergency was declared for it by the executive officer or governing body of a city, county, or city and county. -/
  localEmergencyDeclared : Bool := false
  /-- P01: the disaster caused damage to the residential premises. -/
  disasterDamagedPremises : Bool := false
  /-- P01: the buyer signed before the date of the disaster. -/
  signedBeforeDisaster : Bool := false
  /-- P01: business days from the disaster date to the signing date (0 = same day, 7 = the seventh business day after). Ignored if signed before the disaster. -/
  businessDaysAfterDisaster : Nat := 0
  /-- P01, P02: the buyer, or buyer's agent or insurance representative, solicited the contract or offer. -/
  buyerSideSolicited : Bool := false
  /-- P01, P03: that solicitation was at the seller's appropriate trade premises (including a buyer's telephone call to those premises, even if answering a prior solicitation). -/
  solicitedAtTradePremises : Bool := false
  deriving DecidableEq, Repr

/-- "'disaster' means an earthquake, flood, fire, hurricane, riot, storm, tidal wave, or other
similar sudden or catastrophic occurrence for which a state of emergency has been declared by the
President of the United States or the Governor or for which a local emergency has been declared"
(P04). The "or" between the declarations is a plain disjunction. -/
def isDisaster (c : Case) : Bool :=
  c.isCatastrophicEvent && (c.stateEmergencyDeclared || c.localEmergencyDeclared)

/-- "Any home solicitation contract or offer for the repair or restoration of residential premises
signed by the buyer on or after the date on which a disaster causes damage to the residential
premises, but not later than midnight of the seventh business day after this date, shall be void,
unless the buyer or his or her agent or insurance representative solicited the contract or offer..."
(P01). "Any contract covered by this subdivision shall not be void if solicited by the buyer or his
or her agent or insurance representative regardless of where the contract is made." (P02)
Reading chosen (unclear, see the open points above): P02 says buyer-side solicitation saves the contract
wherever made, so buyerSideSolicited alone exempts; solicitedAtTradePremises is not needed.
The seventh business day is inclusive (<= 7). -/
def isVoid (c : Case) : Nat :=
  if c.isHomeSolicitation && c.isRepairOrRestoration && isDisaster c && c.disasterDamagedPremises
      && !c.signedBeforeDisaster && decide (c.businessDaysAfterDisaster ≤ 7)
      && !c.buyerSideSolicited then 1 else 0

def base : Case :=
  { isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true,
    stateEmergencyDeclared := true, disasterDamagedPremises := true }

#guard isVoid base = 1
#guard isVoid { base with businessDaysAfterDisaster := 7 } = 1
#guard isVoid { base with businessDaysAfterDisaster := 8 } = 0
#guard isVoid { base with businessDaysAfterDisaster := 6 } = 1
#guard isVoid { base with signedBeforeDisaster := true } = 0
#guard isVoid { base with stateEmergencyDeclared := false } = 0
#guard isVoid { base with stateEmergencyDeclared := false, localEmergencyDeclared := true } = 1
#guard isVoid { base with buyerSideSolicited := true } = 0
#guard isVoid { base with buyerSideSolicited := true, solicitedAtTradePremises := true } = 0
#guard isVoid { base with isHomeSolicitation := false } = 0
#guard isVoid { base with disasterDamagedPremises := false } = 0
#guard isVoid { base with isCatastrophicEvent := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 3 after declared disaster (P01 P04): within seven business days, seller-solicited
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3} == 1)

-- local emergency only (P01 P04): local emergency declaration suffices
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, localEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3} == 1)

-- no emergency declared (P04): not a disaster without declaration
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3} == 0)

-- declared but not catastrophic event (P04): must be listed or similar occurrence
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3} == 0)

-- same day as disaster (P01): on or after the date
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 0} == 1)

-- sixth business day (P01): before the limit
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 6} == 1)

-- seventh business day (P01): not later than midnight of seventh business day
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 7} == 1)

-- eighth business day (P01): after the seventh business day
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 8} == 0)

-- signed before disaster (P01): must be signed on or after the disaster date
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, signedBeforeDisaster := true, businessDaysAfterDisaster := 0} == 0)

-- buyer solicited at trade premises (P01 P03): exception for buyer solicitation at trade premises
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3, buyerSideSolicited := true, solicitedAtTradePremises := true} == 0)

-- buyer solicited elsewhere (P02): P02 says that when the buyer solicits the contract, it is not void wherever the solicitation took place. So the trade-premises condition in P01 does not apply here, and the contract is not void.
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3, buyerSideSolicited := true} == 0)

-- buyer solicited, day 7 (P01 P02): Day 7 falls inside the void window, but the buyer solicited the contract. Under P02 that alone means the contract is not void.
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, localEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 7, buyerSideSolicited := true} == 0)

-- not home solicitation (P01): only home solicitation contracts
#guard (isVoid {isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3} == 0)

-- not repair or restoration (P01): only repair or restoration
#guard (isVoid {isHomeSolicitation := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, disasterDamagedPremises := true, businessDaysAfterDisaster := 3} == 0)

-- premises not damaged (P01): disaster must damage the premises
#guard (isVoid {isHomeSolicitation := true, isRepairOrRestoration := true, isCatastrophicEvent := true, stateEmergencyDeclared := true, businessDaysAfterDisaster := 3} == 0)

-- nothing (P01): no element met
#guard (isVoid {} == 0)

end CaliforniaLaw.CIV.S1689_14

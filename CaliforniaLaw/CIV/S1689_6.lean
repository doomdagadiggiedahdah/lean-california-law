/-!
# Civil Code § 1689.6

Status: **passed with doubts**

## The law

Stats. 2025, Ch. 348, Sec. 3 (AB 1327, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) Except for a contract written pursuant to Section 7151.2 or 7159.10 of the Business and Professions Code, in addition to any other right to revoke an offer, the buyer has the right to cancel a home solicitation contract or offer until midnight of the third business day, or until midnight of the fifth business day if the buyer is a senior citizen, after the day on which the buyer signs an agreement or offer to purchase which complies with Section 1689.7.

**P02** (2) In addition to any other right to revoke an offer, the buyer has the right to cancel a home solicitation contract written pursuant to Section 7151.2 of the Business and Professions Code until midnight of the third business day, or until midnight of the fifth business day if the
buyer is a senior citizen, after the buyer receives a signed and dated copy of the contract or offer to purchase that complies with Section 1689.7 of this code.

**P03** (3) (A) In addition to any other right to revoke an offer, the buyer has the right to cancel a home solicitation contract or offer to purchase written pursuant to Section 7159.10 of the Business and Professions Code, until the buyer receives a signed and dated copy of a service and repair contract that complies with the contract requirements specified in Section 7159.10 of the Business and Professions Code and the work commences.

**P04** (B) For any contract written pursuant to Section 7159.10 of the Business and Professions Code, or otherwise presented to the buyer as a service and repair contract, unless all of the conforming requirements listed under subdivision (a) of that section are met, the
requirements set forth under Section 7159 of the Business and Professions Code shall be applicable, regardless of the aggregate contract price, including the right to cancel as set forth under this section.

**P05** (4) The five-day right to cancel added by the act that amended paragraphs (1) and (2) shall apply to contracts entered into, or offers to purchase conveyed, on or after January 1, 2021.

**P06** (b) In addition to any other right to revoke an offer, any buyer has the right to cancel a home solicitation contract or offer for the purchase of a personal emergency response unit until midnight of the seventh business day after the day on which the buyer signs an agreement or offer to purchase which complies with Section 1689.7.

**P07** This subdivision shall not apply to a personal emergency response unit installed with, and as part of, a home security alarm system subject to the Alarm Company Act
(Chapter 11.6 (commencing with Section 7590) of Division 3 of the Business and Professions Code) which has two or more stationary protective devices used to enunciate an intrusion or fire and is installed by an alarm company operator operating under a current license issued pursuant to the Alarm Company Act, which shall instead be subject to subdivision (a).

**P08** (c) In addition to any other right to revoke an offer, a buyer has the right to cancel a home solicitation contract or offer for the repair or restoration of residential premises damaged by a disaster that was not void pursuant to Section 1689.14, until midnight of the seventh business day after the buyer signs and dates the contract unless the provisions of Section 1689.15 are applicable.

**P09** (d) Cancellation occurs when the buyer gives written notice of cancellation to the seller at the address or email address specified in the
agreement or offer.

**P10** (e) Notice of cancellation, if given by mail, is effective when deposited in the mail properly addressed with postage prepaid.

**P11** (f) Notice of cancellation given by the buyer need not take the particular form as provided with the contract or offer to purchase and, however expressed, is effective if it indicates the intention of the buyer not to be bound by the home solicitation contract or offer.

**P12** (g) “Personal emergency response unit,” for purposes of this section, means an in-home radio transmitter device or two-way radio device generally, but not exclusively, worn on a neckchain, wrist strap, or clipped to clothing, and connected to a telephone line through which a monitoring station is alerted of an emergency and emergency assistance is summoned.
-/

/-!
## Doubts

- The doc for cancellationRight reverses P04. P03 gives the 'until a compliant signed and dated copy is received and the work commences' right to contracts that are properly written under 7159.10. P04 says that when the conforming requirements of 7159.10(a) are NOT met, Section 7159 applies, including the right to cancel under this section. That means the ordinary business-day right in (a)(1): 3 days, or 5 for a senior. The doc instead gives the untilCopyReceivedAndWorkCommences right to the non-conforming contracts. For example: A senior buyer signs in 2026 a contract presented as a service and repair contract that fails a 7159.10(a) requirement. The section gives a cancellation period ending at midnight of the 5th business day. The facts produce untilCopyReceivedAndWorkCommences.
- The business-day periods run only from signing, or receiving, an agreement or offer that complies with Section 1689.7. complies1689_7 is a field, but the Right type has no value for 'the period has not started / the right continues'. A non-compliant document must therefore come out as some fixed number of business days or as none, and both are wrong. For example: An ordinary home solicitation contract is signed without the notice that 1689.7 requires. Under P01 the 3-day period never begins, so the buyer can still cancel weeks later. The facts can only answer businessDays 3 or none.
-/

/-!
## Choices made where the text is open

- Disaster repair contracts (P08): each of (a), (b) and (c) says "in addition to any other right to revoke". I let a disaster repair contract also have the general (a)(1) right, in addition to (c). I did the same when the contract is void under 1689.14 or 1689.15 applies, and then (c) shows as notSetBySection. Is that right?
- Personal emergency response units (P06, P07): I gave an ordinary unit only the (b) seven-day right, not (a) as well. P07 says only the qualifying alarm-system unit "shall instead be subject to subdivision (a)", which suggests (a) does not otherwise apply. The opposite reading would give the buyer both rights.
- The (c) disaster right uses "signs and dates the contract", with no Section 1689.7 compliance condition. I gave businessDays 7 whatever the complies1689_7 fact says.
- (a)(3): the header fact conforms7159_10Requirements applies to a contract written under 7159.10. For a contract only "presented as a service and repair contract" (P04) that is not under 7159.10, I used the general (a)(1) right whatever the conforming fact says, because it was not written under 7159.10.
- The five-day period for seniors (P05) is applied to (a)(1) and (a)(2) only. The text says the same for the "act that amended paragraphs (1) and (2)".
- If a contract is both under 7151.2 and under 7159.10, I used the 7151.2 rule. The text does not say which governs.
- Whether "senior citizen" is a defined age is not in this section; I took it as a given fact.
- For a personal emergency response unit NOT in a qualifying alarm system: whether the buyer has the (a)(1) 3/5-day right in addition to (b)'s 7 days (P07's "instead be subject to subdivision (a)" suggests ordinary units are only under (b)), so the full list is left out.
- For a 7159.10 contract that fails the conforming requirements: whether (a)(3)'s "until a complying copy is received and work commences" right also continues alongside the (a)(1) right made applicable by P04.
- A contract presented as service and repair (not written under 7159.10) that does meet all conforming requirements: whether it is treated under (a)(1) or (a)(3).
- Whether (a) also applies to a disaster repair contract void under 1689.14, and so the full list for void or 1689.15 contracts.
- Contracts flagged as both 7151.2 and 7159.10, or a 7151.2/7159.10 contract that is also for a PERU or disaster repair.
-/

/-!
## Points a checker marked as unclear or missing

- a personal emergency response unit contract that falls under (b) gets only the 7-day right, not (a)(1) as well. P07's 'shall instead be subject to subdivision (a)' supports treating (a) and (b) as alternatives. For seniors the result is the same either way, since 7 > 5.
- a disaster-repair contract gets both (a)(1) and (c), based on 'in addition to any other right'. This is a fair reading.
- when a contract is written under both 7151.2 and 7159.10, or is a PEU written under 7151.2, the code resolves it by the order of its if-branches. The text doesn't address these combinations.
-/

namespace CaliforniaLaw.CIV.S1689_6

/-- One cancellation right the buyer has under this section. -/
inductive Right where
  /-- May cancel until midnight of the nth business day after the anchor event: signing the agreement (subdivisions (a)(1), (b)), receiving the signed and dated copy (for 7151.2 contracts, (a)(2)), or signing and dating (disaster repair, (c)) (P01, P02, P06, P08). -/
  | businessDays (n : Nat)
  /-- The anchor event has not occurred because the agreement or offer does not comply with Section 1689.7, so the period has not started and the buyer may still cancel; this section sets no end date (P01, P02, P06). -/
  | periodNotStarted
  /-- May cancel until the buyer receives a compliant signed and dated copy and the work commences (P03). -/
  | untilCopyReceivedAndWorkCommences
  /-- Disaster repair contract that is void under Section 1689.14 or to which Section 1689.15 applies: this section does not set subdivision (c)'s period (P08). -/
  | notSetBySection
  deriving DecidableEq, Repr

/-- Facts about a home solicitation contract (P01-P12). -/
structure Case where
  /-- Written pursuant to Bus. & Prof. Code 7151.2 (P01, P02). -/
  writtenUnder7151_2 : Bool := false
  /-- Written pursuant to Bus. & Prof. Code 7159.10 (P01, P03). -/
  writtenUnder7159_10 : Bool := false
  /-- Not written under 7159.10 but otherwise presented to the buyer as a service and repair contract (P04). -/
  presentedAsServiceAndRepair : Bool := false
  /-- For a contract written under 7159.10 or presented as service and repair: all conforming requirements listed in subdivision (a) of 7159.10 are met (P03, P04). -/
  conforms7159_10Requirements : Bool := true
  /-- The contract or offer is for a personal emergency response unit (P06, P12). -/
  isPersonalEmergencyUnit : Bool := false
  /-- For a personal emergency response unit: installed with, and as part of, a home security alarm system under the Alarm Company Act with two or more stationary protective devices, installed by a currently licensed alarm company operator (P07). -/
  unitPartOfQualifyingAlarmSystem : Bool := false
  /-- The contract or offer is for repair or restoration of residential premises damaged by a disaster (P08). -/
  isDisasterRepair : Bool := false
  /-- For disaster repair: the contract is void under Section 1689.14 (P08). -/
  voidUnder1689_14 : Bool := false
  /-- For disaster repair: Section 1689.15 applies (P08). -/
  section1689_15Applies : Bool := false
  /-- The buyer is a senior citizen (P01, P02). -/
  buyerIsSenior : Bool := false
  /-- The contract was entered or offer conveyed on or after 2021-01-01; the five-day senior period applies only then, otherwise three days (P05). -/
  onOrAfter2021 : Bool := true
  /-- The signed agreement or offer (or, for 7151.2, the copy received) complies with Section 1689.7 (P01, P02, P06). -/
  complies1689_7 : Bool := true
  deriving DecidableEq, Repr

-- Helper: length of the general period.
-- "until midnight of the third business day, or until midnight of the fifth business day if the buyer
-- is a senior citizen" and P05: "The five-day right to cancel ... shall apply to contracts entered
-- into, or offers to purchase conveyed, on or after January 1, 2021."
def seniorDays (c : Case) : Nat :=
  if c.buyerIsSenior && c.onOrAfter2021 then 5 else 3

-- Helper: a period of n business days that starts only if the agreement complies with Section 1689.7.
def periodRight (c : Case) (n : Nat) : Right :=
  if c.complies1689_7 then Right.businessDays n else Right.periodNotStarted

-- Helper: a personal emergency response unit that is NOT in a qualifying alarm system is governed
-- by (b); the qualifying alarm-system unit "shall instead be subject to subdivision (a)" (P07).
def peuUnderB (c : Case) : Bool :=
  c.isPersonalEmergencyUnit && !c.unitPartOfQualifyingAlarmSystem

/-- Every cancellation right that applies to the buyer under subdivisions (a)-(c), in order (a), (b), (c), without duplicates (P01-P08). (a)(1): for contracts not under 7151.2 or 7159.10, 3 business days (5 for a senior on or after 2021), or periodNotStarted if 1689.7 is not complied with; this also applies to a 7159.10-type or service-and-repair contract that fails the conforming requirements, since Section 7159 then applies including this right. (a)(2): same period for 7151.2 contracts. (a)(3): untilCopyReceivedAndWorkCommences for a conforming 7159.10 contract. (b): 7 business days for a personal emergency response unit, except one in a qualifying alarm system, which gets (a)(1) instead. (c): 7 business days for disaster repair, but notSetBySection if void under 1689.14 or 1689.15 applies.
Does NOT cover how notice is given or effective (P09-P11) or calendar dates; whether (a) also applies to a void disaster contract is not decided. -/
-- (a)(1): "Except for a contract written pursuant to Section 7151.2 or 7159.10 ..., in addition to any
-- other right to revoke an offer, the buyer has the right to cancel a home solicitation contract or
-- offer until midnight of the third business day, or ... fifth business day if the buyer is a senior
-- citizen, after the day on which the buyer signs an agreement or offer to purchase which complies with Section 1689.7."
-- (a)(2): 7151.2 contracts, same period from receipt of the signed copy.
-- (a)(3)(A): "until the buyer receives a signed and dated copy of a service and repair contract that
-- complies ... and the work commences." (B): non-conforming -> Section 7159 applies "including the right to cancel as set forth under this section."
-- (b): "until midnight of the seventh business day after the day on which the buyer signs an agreement or
-- offer to purchase which complies with Section 1689.7." / "(P07) shall instead be subject to subdivision (a)."
-- (c): "until midnight of the seventh business day after the buyer signs and dates the contract unless
-- the provisions of Section 1689.15 are applicable" (and not void under 1689.14).
-- Choices: a plain PEU (b) gets only (b); a disaster contract gets (a) AND (c) ("in addition to any other right").
def cancellationRights (c : Case) : List Right :=
  (if peuUnderB c then []
   else if c.writtenUnder7151_2 then [periodRight c (seniorDays c)]
   else if c.writtenUnder7159_10 && c.conforms7159_10Requirements then
     [Right.untilCopyReceivedAndWorkCommences]
   else [periodRight c (seniorDays c)])
  ++ (if peuUnderB c then [periodRight c 7] else [])
  ++ (if c.isDisasterRepair then
        [if c.voidUnder1689_14 || c.section1689_15Applies then Right.notSetBySection
         else Right.businessDays 7]
      else [])

#guard cancellationRights {} == [Right.businessDays 3]
#guard cancellationRights { buyerIsSenior := true } == [Right.businessDays 5]
#guard cancellationRights { buyerIsSenior := true, onOrAfter2021 := false } == [Right.businessDays 3]
#guard cancellationRights { onOrAfter2021 := false } == [Right.businessDays 3]
#guard cancellationRights { complies1689_7 := false } == [Right.periodNotStarted]
#guard cancellationRights { writtenUnder7151_2 := true } == [Right.businessDays 3]
#guard cancellationRights { writtenUnder7151_2 := true, buyerIsSenior := true } == [Right.businessDays 5]
#guard cancellationRights { writtenUnder7151_2 := true, complies1689_7 := false } == [Right.periodNotStarted]
#guard cancellationRights { writtenUnder7159_10 := true } == [Right.untilCopyReceivedAndWorkCommences]
#guard cancellationRights { writtenUnder7159_10 := true, conforms7159_10Requirements := false } == [Right.businessDays 3]
#guard cancellationRights { writtenUnder7159_10 := true, conforms7159_10Requirements := false, buyerIsSenior := true } == [Right.businessDays 5]
#guard cancellationRights { presentedAsServiceAndRepair := true, conforms7159_10Requirements := false } == [Right.businessDays 3]
#guard cancellationRights { isPersonalEmergencyUnit := true } == [Right.businessDays 7]
#guard cancellationRights { isPersonalEmergencyUnit := true, buyerIsSenior := true } == [Right.businessDays 7]
#guard cancellationRights { isPersonalEmergencyUnit := true, complies1689_7 := false } == [Right.periodNotStarted]
#guard cancellationRights { isPersonalEmergencyUnit := true, unitPartOfQualifyingAlarmSystem := true } == [Right.businessDays 3]
#guard cancellationRights { isDisasterRepair := true } == [Right.businessDays 3, Right.businessDays 7]
#guard cancellationRights { isDisasterRepair := true, voidUnder1689_14 := true } == [Right.businessDays 3, Right.notSetBySection]
#guard cancellationRights { isDisasterRepair := true, section1689_15Applies := true } == [Right.businessDays 3, Right.notSetBySection]

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary contract, non-senior (P01): third business day
#guard (cancellationRights {} == [Right.businessDays 3])

-- ordinary contract, senior on/after 2021 (P01 P05): fifth business day for senior
#guard (cancellationRights {buyerIsSenior := true} == [Right.businessDays 5])

-- ordinary contract, senior before 2021 (P01 P05): five-day right only from 2021-01-01
#guard (cancellationRights {buyerIsSenior := true, onOrAfter2021 := false} == [Right.businessDays 3])

-- ordinary contract, non-senior before 2021 (P01 P05): three days
#guard (cancellationRights {onOrAfter2021 := false} == [Right.businessDays 3])

-- ordinary contract not complying with 1689.7 (P01): period runs from signing a complying agreement
#guard (cancellationRights {complies1689_7 := false} == [Right.periodNotStarted])

-- 7151.2 contract (P01 P02): (a)(2), three days after receiving copy
#guard (cancellationRights {writtenUnder7151_2 := true} == [Right.businessDays 3])

-- 7151.2 contract senior (P02 P05): five days for senior
#guard (cancellationRights {writtenUnder7151_2 := true, buyerIsSenior := true} == [Right.businessDays 5])

-- 7151.2 contract, copy not complying (P02): period runs from receipt of complying copy
#guard (cancellationRights {writtenUnder7151_2 := true, complies1689_7 := false} == [Right.periodNotStarted])

-- 7151.2 senior before 2021 (P02 P05): five-day right only from 2021
#guard (cancellationRights {writtenUnder7151_2 := true, buyerIsSenior := true, onOrAfter2021 := false} == [Right.businessDays 3])

-- conforming 7159.10 contract (P01 P03): (a)(3)(A); excluded from (a)(1)
#guard (cancellationRights {writtenUnder7159_10 := true} == [Right.untilCopyReceivedAndWorkCommences])

-- conforming 7159.10 contract, senior (P03): senior status does not change (a)(3)
#guard (cancellationRights {writtenUnder7159_10 := true, buyerIsSenior := true} == [Right.untilCopyReceivedAndWorkCommences])

-- nonconforming contract presented as service and repair (P01 P04): not written under 7159.10, so (a)(1); P04 keeps that right
#guard (cancellationRights {presentedAsServiceAndRepair := true, conforms7159_10Requirements := false} == [Right.businessDays 3])

-- PERU in qualifying alarm system (P06 P07 P01): subject to (a) instead of (b)
#guard (cancellationRights {isPersonalEmergencyUnit := true, unitPartOfQualifyingAlarmSystem := true} == [Right.businessDays 3])

-- PERU in qualifying alarm system, senior (P07 P01): (a)(1) senior period
#guard (cancellationRights {isPersonalEmergencyUnit := true, unitPartOfQualifyingAlarmSystem := true, buyerIsSenior := true} == [Right.businessDays 5])

-- PERU has seven-day right (P06): (b) seven business days
#guard ((cancellationRights {isPersonalEmergencyUnit := true}).contains (Right.businessDays 7) == true)

-- PERU senior still seven days under (b) (P06): (b) has no senior variation
#guard ((cancellationRights {isPersonalEmergencyUnit := true, buyerIsSenior := true}).contains (Right.businessDays 7) == true)

-- PERU not complying with 1689.7 (P06): (b) runs from signing a complying agreement
#guard ((cancellationRights {isPersonalEmergencyUnit := true, complies1689_7 := false}).contains (Right.businessDays 7) == false)

-- disaster repair, plain (P01 P08): (a)(1) plus (c) seven days
#guard (cancellationRights {isDisasterRepair := true} == [Right.businessDays 3, Right.businessDays 7])

-- disaster repair, senior (P01 P05 P08): (a)(1) senior five, (c) seven
#guard (cancellationRights {isDisasterRepair := true, buyerIsSenior := true} == [Right.businessDays 5, Right.businessDays 7])

-- disaster repair, 1689.7 not complied (P01 P08): (c) runs from signing and dating, not 1689.7 compliance
#guard (cancellationRights {isDisasterRepair := true, complies1689_7 := false} == [Right.periodNotStarted, Right.businessDays 7])

-- disaster repair, 1689.15 applies (P08): (c) period not set when 1689.15 applies
#guard ((cancellationRights {isDisasterRepair := true, section1689_15Applies := true}).contains Right.notSetBySection == true)

-- disaster repair void under 1689.14 (P08): (c) applies only to contracts not void under 1689.14
#guard ((cancellationRights {isDisasterRepair := true, voidUnder1689_14 := true}).contains Right.notSetBySection == true)

-- void disaster repair has no seven-day right (P08): (c) seven days not given
#guard ((cancellationRights {isDisasterRepair := true, voidUnder1689_14 := true}).contains (Right.businessDays 7) == false)

end CaliforniaLaw.CIV.S1689_6

/-!
# Labor Code § 212

Status: **passed**

## The law

Stats. 1997, Ch. 352, Sec. 1 (SB 496, 1997-98 session). In force from 1998-01-01.

**P01** (a) No person, or agent or officer thereof, shall issue in payment of wages due, or to become due, or as an advance on wages to be earned:

**P02** (1) Any order, check, draft, note, memorandum, or other acknowledgment of indebtedness, unless it is negotiable and payable in cash, on demand, without discount, at some established place of business in the state, the name and address of which must appear on the instrument, and at the time of its issuance and for a reasonable time thereafter, which must be at least 30 days, the maker or drawer has sufficient funds in, or credit, arrangement, or understanding with the drawee for its payment.

**P03** (2) Any scrip, coupon, cards, or other thing redeemable, in merchandise or purporting to be payable or redeemable otherwise than in money.

**P04** (b) Where an instrument mentioned in subdivision (a) is protested or dishonored, the notice or memorandum of protest or dishonor is admissible as proof of presentation, nonpayment and protest and is presumptive evidence of knowledge of insufficiency of funds or credit with the drawee.

**P05** (c) Notwithstanding paragraph (1) of subdivision (a), if the drawee is a bank, the bank’s address need not appear on the instrument and, in that case, the instrument shall be negotiable and payable in cash, on demand, without discount, at any place of business of the drawee chosen by the person entitled to enforce the instrument.
-/

/-!
## Choices made where the text is open

- Header gap: it has one field for "name and address appear". Subdivision (c) waives only the bank's address, not its name. The rule treats the whole requirement as waived for a bank drawee payable at any branch. A separate name-only field is needed to model this exactly.
- For a bank drawee payable at any branch (c), is the "established place of business in the state" requirement still needed? It is kept.
- Does (c) apply only if the instrument is in fact payable at any branch the holder chooses? It is read that way.
- Is the (b) presumption limited to instruments that violate (a), or does it cover any instrument "mentioned" in (a)? The wider reading is used: any credit instrument or scrip issued for wages.
- "At least 30 days" is read as 30 days or more. The header counts days from issuance.
- "Redeemable in merchandise or purporting to be payable otherwise than in money" is taken as one header category. The rule is that it is always prohibited.
- The (b) rule covers only the presumption of knowledge. The admissibility of the notice as proof of presentation, nonpayment and protest is not modelled.
- Bank drawee, address not shown, payable at any branch the holder chooses: P05 excuses only the bank's *address*, but the header field combines name and address, so it's unclear whether such an instrument passes when `nameAndAddressOnInstrument` is false.
- Bank drawee under P05: it's unclear whether payment at an "established place of business in the state" is still needed, or whether "any place of business of the drawee" (possibly outside California) is enough.
- P04: it's unclear whether scrip or coupons (P03 "things") count as an "instrument mentioned in subdivision (a)".
- P04: it's unclear whether an order or check *not* issued for wages (purpose notWages) counts as an "instrument mentioned in subdivision (a)".
-/

/-!
## Points a checker marked as unclear or missing

- P05 excuses only the bank's ADDRESS. The code waives the combined name-and-address field in the bank case, so it cannot require the bank's NAME to appear. Because the two are a single field, this is a modelling choice rather than a testable divergence.
- in the bank case (P05), the code still requires payableAtEstablishedPlaceInState. P05 substitutes 'any place of business of the drawee chosen by the person entitled to enforce'. That wording arguably drops the in-state requirement, but the 'notwithstanding' could be read as replacing only the address requirement.
- P02 requires funds for a 'reasonable time ... at least 30 days'. The code tests only the 30-day floor, so a case where a reasonable time is longer than 30 days cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S212

/-- Kind of thing issued (P02, P03). -/
inductive Kind where
  /-- An order, check, draft, note, memorandum or other acknowledgment of indebtedness (P02). -/
  | creditInstrument
  /-- Scrip, coupon, cards, or other thing redeemable in merchandise or purporting to be payable or redeemable otherwise than in money (P03). -/
  | scripOrMerchandise
  /-- Anything else, such as cash. -/
  | other
  deriving DecidableEq, Repr

/-- When the thing was issued (P01). -/
inductive Purpose where
  /-- In payment of wages due or to become due. -/
  | wagesDueOrToBecomeDue
  /-- As an advance on wages to be earned. -/
  | advanceOnWages
  /-- Not for wages. -/
  | notWages
  deriving DecidableEq, Repr

/-- Facts about one thing issued to an employee. -/
structure Case where
  /-- The issuer is a person, or an agent or officer of one (P01). -/
  issuerIsPersonOrAgentOrOfficer : Bool := true
  /-- Kind of thing issued (P02, P03). -/
  kind : Kind := Kind.other
  /-- Purpose of issuing it (P01). -/
  purpose : Purpose := Purpose.notWages
  /-- It is negotiable (P02). -/
  negotiable : Bool := false
  /-- It is payable in cash (P02). -/
  payableInCash : Bool := false
  /-- It is payable on demand (P02). -/
  payableOnDemand : Bool := false
  /-- It is payable without discount (P02). -/
  payableWithoutDiscount : Bool := false
  /-- It is payable at an established place of business in California (P02). -/
  payableAtEstablishedPlaceInState : Bool := false
  /-- The name and address of that place appear on the instrument (P02). -/
  nameAndAddressOnInstrument : Bool := false
  /-- The drawee is a bank (P05). -/
  draweeIsBank : Bool := false
  /-- If the drawee is a bank, the instrument is payable at any place of business of the drawee chosen by the person entitled to enforce it (P05). -/
  payableAtAnyDraweeBranchChosenByHolder : Bool := false
  /-- Number of days, from issuance, during which the maker or drawer had sufficient funds in, or credit, arrangement or understanding with, the drawee for payment (P02: must be at least 30 days). -/
  daysFundsOrCreditSufficient : Nat := 0
  /-- The instrument was protested or dishonored (P04). -/
  protestedOrDishonored : Bool := false
  /-- A notice or memorandum of protest or dishonor exists (P04). -/
  noticeOrMemorandumOfProtest : Bool := false
  deriving DecidableEq, Repr

/-- Helper: issued in payment of wages due or to become due, or as an advance on wages (P01). -/
def isWagePurpose (c : Case) : Bool :=
  match c.purpose with
  | Purpose.wagesDueOrToBecomeDue => true
  | Purpose.advanceOnWages => true
  | Purpose.notWages => false

/-- Helper: the (a)(1) conditions are all met.
"unless it is negotiable and payable in cash, on demand, without discount, at some established place of business in the state, the name and
address of which must appear on the instrument, and at the time of its issuance and for a reasonable time thereafter, which must be at least 30 days,
the maker or drawer has sufficient funds in, or credit, arrangement, or understanding with the drawee for its payment."
"(c) Notwithstanding paragraph (1) of subdivision (a), if the drawee is a bank, the bank's address need not appear on the instrument and, in that case,
the instrument shall be negotiable and payable in cash, on demand, without discount, at any place of business of the drawee chosen by the person entitled to enforce the instrument."
Reading: for a bank drawee payable at any branch of the holder's choice, the name-and-address requirement is waived (header has one field for both). -/
def instrumentCompliant (c : Case) : Bool :=
  c.negotiable && c.payableInCash && c.payableOnDemand && c.payableWithoutDiscount
  && c.payableAtEstablishedPlaceInState
  && (c.nameAndAddressOnInstrument || (c.draweeIsBank && c.payableAtAnyDraweeBranchChosenByHolder))
  && decide (30 ≤ c.daysFundsOrCreditSufficient)

/-- Whether issuing this thing is prohibited by subdivision (a) (P01 to P03, P05). Does NOT cover penalties. -/
/- "(a) No person, or agent or officer thereof, shall issue in payment of wages due, or to become due, or as an advance on wages to be earned:
   (1) Any order, check, draft, note, memorandum, or other acknowledgment of indebtedness, unless [it meets the conditions]
   (2) Any scrip, coupon, cards, or other thing redeemable, in merchandise or purporting to be payable or redeemable otherwise than in money."
   Credit instruments are prohibited unless every condition holds. Scrip is always prohibited. -/
def issuanceProhibited (c : Case) : Bool :=
  c.issuerIsPersonOrAgentOrOfficer && isWagePurpose c &&
    match c.kind with
    | Kind.creditInstrument => !instrumentCompliant c
    | Kind.scripOrMerchandise => true
    | Kind.other => false

/-- Whether the notice or memorandum of protest or dishonor is presumptive evidence of the issuer's knowledge of insufficiency of funds or credit (P04). Applies only where the instrument is one mentioned in (a). -/
/- "(b) Where an instrument mentioned in subdivision (a) is protested or dishonored, the notice or memorandum of protest or dishonor is admissible as
   proof of presentation, nonpayment and protest and is presumptive evidence of knowledge of insufficiency of funds or credit with the drawee."
   "Mentioned in (a)": a credit instrument or scrip issued for wages, whether or not compliant. -/
def presumedKnowledgeOfInsufficientFunds (c : Case) : Bool :=
  c.protestedOrDishonored && c.noticeOrMemorandumOfProtest && isWagePurpose c
  && (c.kind != Kind.other)

def goodCheck : Case :=
  { kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true,
    payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true,
    payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true,
    daysFundsOrCreditSufficient := 30 }

#guard issuanceProhibited goodCheck = false
#guard issuanceProhibited { goodCheck with daysFundsOrCreditSufficient := 29 } = true
#guard issuanceProhibited { goodCheck with daysFundsOrCreditSufficient := 31 } = false
#guard issuanceProhibited { goodCheck with negotiable := false } = true
#guard issuanceProhibited { goodCheck with payableWithoutDiscount := false } = true
#guard issuanceProhibited { goodCheck with nameAndAddressOnInstrument := false } = true
#guard issuanceProhibited { goodCheck with nameAndAddressOnInstrument := false, draweeIsBank := true, payableAtAnyDraweeBranchChosenByHolder := true } = false
#guard issuanceProhibited { goodCheck with nameAndAddressOnInstrument := false, draweeIsBank := true } = true
#guard issuanceProhibited { goodCheck with purpose := Purpose.advanceOnWages, negotiable := false } = true
#guard issuanceProhibited { goodCheck with purpose := Purpose.notWages, negotiable := false } = false
#guard issuanceProhibited { goodCheck with kind := Kind.scripOrMerchandise } = true
#guard issuanceProhibited { goodCheck with kind := Kind.other, negotiable := false } = false
#guard issuanceProhibited { goodCheck with kind := Kind.scripOrMerchandise, issuerIsPersonOrAgentOrOfficer := false } = false
#guard presumedKnowledgeOfInsufficientFunds { goodCheck with protestedOrDishonored := true, noticeOrMemorandumOfProtest := true } = true
#guard presumedKnowledgeOfInsufficientFunds { goodCheck with protestedOrDishonored := true } = false
#guard presumedKnowledgeOfInsufficientFunds { goodCheck with protestedOrDishonored := true, noticeOrMemorandumOfProtest := true, purpose := Purpose.notWages } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compliant check, 30 days funds (P01 P02): every condition of (a)(1) met, funds for exactly 30 days
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30} == false)

-- compliant check, 29 days funds (P01 P02): funds must be sufficient for at least 30 days
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 29} == true)

-- compliant check, 31 days funds (P01 P02): over 30 days is enough
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 31} == false)

-- not negotiable (P01 P02): must be negotiable
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := false, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30} == true)

-- not payable in cash (P01 P02): must be payable in cash
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := false, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30} == true)

-- not on demand (P01 P02): must be payable on demand
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := false, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30} == true)

-- discounted (P01 P02): must be payable without discount
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := false, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30} == true)

-- non-bank drawee, address missing (P01 P02 P05): name and address must appear unless drawee is a bank
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := false, daysFundsOrCreditSufficient := 30} == true)

-- non-bank drawee, no place in state (P01 P02): must be payable at an established place of business in the state
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := false, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30} == true)

-- bank drawee, address missing, not payable at chosen branch (P01 P02 P05): without the address, the bank instrument must be payable at any drawee branch chosen by holder; it is not, and (a)(1) is not met either
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := false, draweeIsBank := true, payableAtAnyDraweeBranchChosenByHolder := false, daysFundsOrCreditSufficient := 30} == true)

-- bank drawee, address shown, meets (a)(1) (P01 P02 P05): (c) only relaxes; an instrument meeting (a)(1) is allowed
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, draweeIsBank := true, payableAtAnyDraweeBranchChosenByHolder := false, daysFundsOrCreditSufficient := 30} == false)

-- bank drawee, compliant, 29 days (P01 P02 P05): (c) does not relax the 30 day funds requirement
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, draweeIsBank := true, payableAtAnyDraweeBranchChosenByHolder := true, daysFundsOrCreditSufficient := 29} == true)

-- advance on wages, 29 days (P01 P02): advances on wages are covered too
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.advanceOnWages, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 29} == true)

-- non-wage noncompliant check (P01): only payments of wages or advances are covered
#guard (issuanceProhibited {kind := Kind.creditInstrument, purpose := Purpose.notWages} == false)

-- scrip for wages (P01 P03): scrip is flatly banned
#guard (issuanceProhibited {kind := Kind.scripOrMerchandise, purpose := Purpose.wagesDueOrToBecomeDue} == true)

-- scrip as advance (P01 P03): scrip banned for advances too
#guard (issuanceProhibited {kind := Kind.scripOrMerchandise, purpose := Purpose.advanceOnWages} == true)

-- scrip not for wages (P01 P03): not issued for wages
#guard (issuanceProhibited {kind := Kind.scripOrMerchandise, purpose := Purpose.notWages} == false)

-- cash for wages (P01): not an instrument or scrip
#guard (issuanceProhibited {kind := Kind.other, purpose := Purpose.wagesDueOrToBecomeDue} == false)

-- issuer not a person or agent (P01 P03): ban applies to a person, or agent or officer thereof
#guard (issuanceProhibited {issuerIsPersonOrAgentOrOfficer := false, kind := Kind.scripOrMerchandise, purpose := Purpose.wagesDueOrToBecomeDue} == false)

-- dishonored wage check with notice (P04): notice of dishonor is presumptive evidence of knowledge
#guard (presumedKnowledgeOfInsufficientFunds {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, protestedOrDishonored := true, noticeOrMemorandumOfProtest := true} == true)

-- dishonored compliant-looking wage check with notice (P02 P04): any check mentioned in (a) that is dishonored triggers the presumption
#guard (presumedKnowledgeOfInsufficientFunds {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, negotiable := true, payableInCash := true, payableOnDemand := true, payableWithoutDiscount := true, payableAtEstablishedPlaceInState := true, nameAndAddressOnInstrument := true, daysFundsOrCreditSufficient := 30, protestedOrDishonored := true, noticeOrMemorandumOfProtest := true} == true)

-- dishonored but no notice (P04): the presumption arises from the notice or memorandum
#guard (presumedKnowledgeOfInsufficientFunds {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, protestedOrDishonored := true, noticeOrMemorandumOfProtest := false} == false)

-- not dishonored (P04): no protest or dishonor
#guard (presumedKnowledgeOfInsufficientFunds {kind := Kind.creditInstrument, purpose := Purpose.wagesDueOrToBecomeDue, protestedOrDishonored := false, noticeOrMemorandumOfProtest := false} == false)

-- cash, dishonor facts set (P04): not an instrument mentioned in (a)
#guard (presumedKnowledgeOfInsufficientFunds {kind := Kind.other, purpose := Purpose.wagesDueOrToBecomeDue, protestedOrDishonored := true, noticeOrMemorandumOfProtest := true} == false)

end CaliforniaLaw.LAB.S212

/-!
# Commercial Code § 6106.2

Status: **passed**

## The law

Stats. 1990, Ch. 1191, Sec. 4 (AB 3653, 1989-90 session). In force from 1991-01-01.

**P01** (a) This section applies only to a bulk sale where the consideration is two million dollars ($2,000,000) or less and is substantially all cash or an obligation of the buyer to pay cash in the future to the seller or a combination thereof.

**P02** (b) Upon every bulk sale subject to this section except one made by sale at auction or a sale or series of sales conducted by a liquidator on the seller’s behalf, it is the duty of the buyer or, if the transaction is handled through an escrow, the escrow agent to apply the cash consideration in accordance with this section so far as necessary to pay those debts of the seller for which claims are due and payable on or before the date of the bulk sale and are received in writing on or prior to the date specified as the last date to file claims with the person designated in the notice to receive claims.

**P03** This duty of the buyer or escrow agent runs to each claimant timely filing the claim.

**P04** (c) If the seller disputes whether a claim is due and payable on the date of the bulk sale or the amount of any claim, the buyer or escrow agent shall withhold from distribution an amount equal to (1) 125 percent of the first seven thousand five hundred dollars ($7,500) of the claim, and (2) an amount equal to that portion of the claim in excess of the first seven thousand five hundred dollars ($7,500), or the pro rata amount under subdivision (b) of Section 6106.4, if applicable, and shall send a written notice to the claimant filing the claim on or before two business days after the distribution that the amount will be paid to the seller, or to the other claimants in accordance with subdivision (b) of Section 6106.4, as the case may be, unless attached within 25 days from the mailing of the notice.

**P05** Any portion of the amount withheld which is not attached by the claimant within that time shall be paid by the buyer or escrow agent to the seller, or to the other claimants in accordance with
subdivision (b) of Section 6106.4 if they have not been paid in full.

**P06** An attachment of any amount so withheld shall be limited in its effect to the amount withheld for the attaching claimant and shall give the attaching claimant no greater priority or rights with respect to its claim than the claimant would have had if the claim had not been disputed.

**P07** For purposes of this subdivision, a claimant may obtain the issuance of an attachment for a claim which is less than five hundred dollars ($500) and which otherwise meets the requirements of Section 483.010 of the Code of Civil Procedure or which is a secured claim or lien of the type described in Section 483.010 of the Code of Civil Procedure.

**P08** The remedy in this subdivision shall be in addition to any other remedies the claimant may have, including any right to attach the property intended to be transferred or any other property.

**P09** (d) If the cash consideration payable is not sufficient to pay all of the claims received in full,
where no escrow has been established pursuant to Section 6106.4, the buyer shall follow the procedures specified in subdivisions (a) to (c), inclusive, of Section 6106.4, and the immunity established by paragraph (3) of subdivision (a) of that section shall apply to the buyer.

**P10** (e) The buyer or escrow agent shall, within 45 days after the buyer takes legal title to any of the goods, either pay to the extent of the cash consideration the claims filed and not disputed, or the applicable portion thereof to the extent of the cash consideration under subdivision (b) of Section 6106.4, or institute an action in interpleader pursuant to subdivision (b) of Section 386 of the Code of Civil Procedure and deposit the consideration with the clerk of the court pursuant to subdivision (c) of that section.

**P11** The action shall be brought in the appropriate court in the county where the seller had its principal place of business in this state.

**P12** Sections 386.1 and 386.6 of the Code of Civil Procedure
shall apply in the action.

**P13** (f) The notice shall state, in addition to the matters required by Section 6105, the name and address of the person with whom claims may be filed and the last date for filing claims, which shall be the business day before the date stated in the notice pursuant to paragraph (4) of subdivision (a) of Section 6105.

**P14** Claims shall be deemed timely filed only if actually received by the person designated in the notice to receive claims before the close of business on the day specified in the notice as the last date for filing claims.

**P15** (g) This section shall not be construed to release any security interest or other lien on the property which is the subject of the bulk sale except upon a voluntary release by the secured party or lienholder.
-/

/-!
## Choices made where the text is open

- P04: "125 percent of the first $7,500 of the claim" for a claim under $7,500 is read as 125 percent of the whole claim; the pro rata amount is used only when the claim exceeds $7,500. Please confirm.
- P04: 125 percent is rounded down to the cent by integer division; no rounding rule is stated.
- P02 vs P14: P02 says claims received "on or prior to the date specified" while P14 says "before the close of business on the day specified". Both read as the P14 test.
- P02: whether a claim is "due and payable" on the sale date is not modelled; header has no fact for it.
- P01: "substantially all cash" is taken as a given Bool; no numeric threshold is stated.
- When a pro rata amount applies, whether it replaces only the excess over $7,500 or the whole withholding, and what happens if the claim is $7,500 or less with a pro rata amount given.
- Rounding of 125% when the first $7,500 portion is not a multiple of 4 cents.
-/

/-!
## Points a checker marked as unclear or missing

- The code computes 125% of the first $7,500 with integer division, so fractions of a cent are rounded down. The difference is under one cent.
- P04 says '(2) ... that portion of the claim in excess of ... $7,500, or the pro rata amount under subdivision (b) of Section 6106.4, if applicable'. The code substitutes the pro rata amount only for the excess portion and only when the claim is over $7,500. A reading where the pro rata amount replaces the whole withholding is possible but less natural.
- P02 also requires claims to be 'due and payable on or before the date of the bulk sale'. claimTimelyFiled does not model this; it is a separate condition, not part of timeliness.
- The 45-day duty to pay or interplead (P10), the insufficiency procedure (P09), and attachment (P05-P08) are not modeled.
-/

namespace CaliforniaLaw.COM.S6106_2

/-- Facts about a bulk sale and a claim against the seller (COM 6106.2). Money in cents. -/
structure Case where
  /-- Total consideration of the bulk sale, cents (P01). -/
  considerationCents : Nat := 0
  /-- The consideration is substantially all cash or a buyer obligation to pay cash later, or a combination (P01). -/
  substantiallyAllCash : Bool := true
  /-- The sale was made at auction (P02). -/
  isAuctionSale : Bool := false
  /-- The sale is one or a series conducted by a liquidator on the seller's behalf (P02). -/
  isLiquidatorSale : Bool := false
  /-- The amount of the disputed claim, cents (P04). -/
  claimCents : Nat := 0
  /-- The pro rata amount of the claim's excess under Section 6106.4(b), cents, if that applies; none otherwise (P04). -/
  proRataAmountCents : Option Nat := none
  /-- The claim was received in writing (P02). -/
  claimInWriting : Bool := true
  /-- The claim was actually received by the person designated in the notice (P14). -/
  receivedByDesignatedPerson : Bool := true
  /-- The claim was received before close of business on the last date for filing claims stated in the notice (P14). -/
  receivedBeforeCloseOnLastDate : Bool := true
  deriving DecidableEq, Repr

/-- Whether this section applies to the sale: consideration $2,000,000 or less and substantially all cash (P01). -/
-- P01: "applies only to a bulk sale where the consideration is two million dollars ($2,000,000) or less and is substantially all cash"
def sectionApplies (c : Case) : Bool :=
  decide (c.considerationCents ≤ 200000000) && c.substantiallyAllCash

/-- Whether the buyer/escrow agent has the duty to apply cash to claims: the section applies and the sale is not an auction or liquidator sale (P01, P02). -/
-- P02: "Upon every bulk sale subject to this section except one made by sale at auction or a sale or series of sales conducted by a liquidator"
def buyerDutyApplies (c : Case) : Bool :=
  sectionApplies c && !c.isAuctionSale && !c.isLiquidatorSale

/-- Whether a claim is timely filed (P14): actually received by the designated person before close of business on the last filing date, in writing. -/
-- P14: "Claims shall be deemed timely filed only if actually received by the person designated in the notice ... before the close of business on the day specified"
-- P02: claims "received in writing".
def claimTimelyFiled (c : Case) : Bool :=
  c.claimInWriting && c.receivedByDesignatedPerson && c.receivedBeforeCloseOnLastDate

/-- Amount in cents to withhold from distribution when the seller disputes the claim (P04): 125 percent of the first $7,500 of the claim, plus the portion in excess of $7,500 (or the pro rata amount if one applies). Does NOT cover payment or attachment afterward. -/
-- P04: "withhold ... (1) 125 percent of the first seven thousand five hundred dollars ($7,500) of the claim, and (2) an amount equal to that portion of the claim in excess of the first $7,500, or the pro rata amount under subdivision (b) of Section 6106.4, if applicable"
-- Plain reading: a claim at or under $7,500 has no excess, so the pro rata amount is ignored then.
-- 125 percent is computed with integer division (rounds down to the cent).
def disputedWithholdCents (c : Case) : Nat :=
  let first := min c.claimCents 750000
  let excess :=
    if c.claimCents > 750000 then
      (match c.proRataAmountCents with
       | some p => p
       | none => c.claimCents - 750000)
    else 0
  first * 125 / 100 + excess

#guard sectionApplies { considerationCents := 200000000 } == true
#guard sectionApplies { considerationCents := 200000001 } == false
#guard sectionApplies { considerationCents := 100, substantiallyAllCash := false } == false
#guard buyerDutyApplies {} == true
#guard buyerDutyApplies { isAuctionSale := true } == false
#guard buyerDutyApplies { isLiquidatorSale := true } == false
#guard buyerDutyApplies { considerationCents := 200000001 } == false
#guard claimTimelyFiled {} == true
#guard claimTimelyFiled { receivedBeforeCloseOnLastDate := false } == false
#guard disputedWithholdCents { claimCents := 0 } == 0
#guard disputedWithholdCents { claimCents := 100000 } == 125000
#guard disputedWithholdCents { claimCents := 750000 } == 937500
#guard disputedWithholdCents { claimCents := 750001 } == 937501
#guard disputedWithholdCents { claimCents := 800000 } == 987500
#guard disputedWithholdCents { claimCents := 800000, proRataAmountCents := some 30000 } == 967500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consideration exactly $2,000,000 (P01): two million or less
#guard (sectionApplies {considerationCents := 200000000} == true)

-- consideration $2,000,000.01 (P01): over two million
#guard (sectionApplies {considerationCents := 200000001} == false)

-- consideration $1,999,999.99 (P01): under two million
#guard (sectionApplies {considerationCents := 199999999} == true)

-- not substantially cash (P01): must be substantially all cash
#guard (sectionApplies {considerationCents := 100000000, substantiallyAllCash := false} == false)

-- duty: ordinary sale (P01 P02): section applies, not auction or liquidator
#guard (buyerDutyApplies {considerationCents := 100000000} == true)

-- duty: auction (P02): auction excepted
#guard (buyerDutyApplies {considerationCents := 100000000, isAuctionSale := true} == false)

-- duty: liquidator (P02): liquidator sale excepted
#guard (buyerDutyApplies {considerationCents := 100000000, isLiquidatorSale := true} == false)

-- duty: over limit (P01 P02): section does not apply
#guard (buyerDutyApplies {considerationCents := 200000001} == false)

-- duty: exactly at limit (P01 P02): section applies
#guard (buyerDutyApplies {considerationCents := 200000000} == true)

-- duty: not cash (P01 P02): section does not apply
#guard (buyerDutyApplies {considerationCents := 100000000, substantiallyAllCash := false} == false)

-- claim timely (P02 P14): in writing, received by designated person before close
#guard (claimTimelyFiled {} == true)

-- claim not in writing (P02): must be received in writing
#guard (claimTimelyFiled {claimInWriting := false} == false)

-- claim not received by designee (P14): must be actually received by designated person
#guard (claimTimelyFiled {receivedByDesignatedPerson := false} == false)

-- claim late (P14): must be received before close of business on last date
#guard (claimTimelyFiled {receivedBeforeCloseOnLastDate := false} == false)

-- withhold: claim exactly $7,500 (P04): 125% of 750,000 = 937,500; no excess
#guard (disputedWithholdCents {claimCents := 750000} == 937500)

-- withhold: claim $10,000 (P04): 937,500 + 250,000
#guard (disputedWithholdCents {claimCents := 1000000} == 1187500)

-- withhold: claim $4,000 (P04): 125% of 400,000
#guard (disputedWithholdCents {claimCents := 400000} == 500000)

-- withhold: claim $7,500.04 (P04): 937,500 + 4
#guard (disputedWithholdCents {claimCents := 750004} == 937504)

-- withhold: claim $7,499.96 (P04): 749,996 x 5 / 4 = 937,495
#guard (disputedWithholdCents {claimCents := 749996} == 937495)

-- withhold: pro rata replaces excess (P04): 937,500 + pro rata 100,000
#guard (disputedWithholdCents {claimCents := 1000000, proRataAmountCents := some 100000} == 1037500)

-- withhold: zero claim (P04): nothing to withhold
#guard (disputedWithholdCents {claimCents := 0} == 0)

end CaliforniaLaw.COM.S6106_2

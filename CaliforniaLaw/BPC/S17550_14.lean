/-!
# Business and Professions Code § 17550.14

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 3 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) The seller of travel has an obligation either to provide the air or sea transportation or travel services purchased by the passenger or to make a refund as provided by this section.

**P02** The seller of travel shall return to the passenger all moneys paid for air or sea transportation or travel services not actually provided to the passenger, within either of the following periods, whichever is earlier:

**P03** (1) Thirty days from one of the following dates:

**P04** (A) The scheduled date of departure.

**P05** (B) The day the passenger requests a refund.

**P06** (C) The day of cancellation by the seller of travel.

**P07** (2) Three days from the day the seller of travel is first unable to provide the air or sea transportation or travel services.

**P08** As used in this section, “unable to provide” includes, but is not limited to, any day on which the passenger’s funds are not in the trust account required by Section 17550.15 and subdivision (g) of Section 17550.21 or the funds necessary to provide the passenger’s transportation or travel services have been disbursed other than as allowed by Section 17550.15 or subdivision (a) of Section 17550.16.

**P09** (b) If the seller of travel has disbursed the passenger’s funds pursuant to paragraph (1), (2), (3), or (4) of subdivision (c) of Section 17550.15 and the disbursement is in full payment for the services or transportation purchased by the passenger, the seller of travel may, instead of providing a refund, provide to the passenger a written statement accompanied by bank records establishing that the passenger’s funds were disbursed as required by those provisions and, if disbursed to a seller of travel, proof of current registration of that seller of travel.

**P10** A seller of travel who is exempt from the requirements of Section 17550.15 pursuant to subdivision (a) of Section 17550.16 and who is in compliance with subdivision (a) of Section 17550.16 may comply with this section by maintaining and providing to the passenger documentary proof of disbursement in compliance with subdivision (a) of Section 17550.16, and proof of current registration of the seller of travel to whom the funds were disbursed,
which registration shall note that the registered seller of travel either has a trust account in compliance with Section 17550.15, or is exempt from the requirements of Section 17550.15 pursuant to subdivision (b) or (c) of Section 17550.16.

**P11** This subdivision does not apply to refunds subject to subdivision (c) or (d).

**P12** (c) If terms and conditions relating to a refund upon cancellation by the passenger have been disclosed and agreed to by the passenger and the passenger elects to cancel for any reason other than a seller of travel being unable to provide the air or sea transportation or travel services purchased, the making of a refund in accordance with those terms and conditions shall be deemed to constitute compliance with this section.

**P13** (d) Any material misrepresentation by the seller of travel shall be deemed to be a violation of this article and cancellation by the seller of
travel, necessitating a refund as required by subdivision (a).
-/

/-!
## Choices made where the text is open

- P03 says thirty days from "one of" three dates. I use the earliest of the scheduled departure, refund request and seller cancellation days (a misrepresentation day counts as cancellation). Is that right, or should the passenger or a court pick the date?
- When there is a material misrepresentation, P11 and P13 switch off the P09/P10 proof alternative. I did NOT switch off the P12 agreed-terms rule in that case (the header text only names the proof alternatives). Should P12 also be ignored when there is a misrepresentation?
- P12 requires that the passenger cancels for a reason other than the seller being unable to provide; that is a fact supplied by passengerCancelledUnderAgreedTerms, not checked here.
- P08 ("unable to provide" includes days the funds are not in the trust account) is left to whoever fills firstUnableDay; the rules do not compute it.
- If the 3-day and 30-day periods are both available, the earlier is used (P02 "whichever is earlier").
- P03 says "Thirty days from one of the following dates" but doesn't say which one counts when several exist (departure, refund request, seller cancellation or misrepresentation). The header picks the earliest. I left out every case where that choice changes the answer.
- Whether the P12 agreed-terms cancellation still removes the deadline when a material misrepresentation exists (P13).
- Which result applies when the P09/P10 proof and a P12 agreed-terms cancellation happen together.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 30 days from 'one of' the dates without saying which. The code takes the earliest of departure, refund request, seller cancellation and misrepresentation, which is a fair reading given P02's 'whichever is earlier'.
- when a P12 agreed-terms passenger cancellation exists alongside a P13 material misrepresentation, the code applies P12 and returns none. P13 deems the misrepresentation a seller cancellation that requires a refund under (a). The text does not rank (c) against (d).
-/

namespace CaliforniaLaw.BPC.S17550_14

/-- Facts about a seller of travel's refund duty (BPC 17550.14). Days are day numbers on one shared calendar count (larger = later). -/
structure Case where
  /-- P01/P02: the air or sea transportation or travel services paid for were not actually provided to the passenger. -/
  servicesNotProvided : Bool := true
  /-- P04: scheduled date of departure, as a day number. -/
  scheduledDepartureDay : Nat := 0
  /-- P05: day the passenger requested a refund, if any. -/
  refundRequestDay : Option Nat := none
  /-- P06: day the seller of travel formally cancelled, if any. Does not include a misrepresentation (see materialMisrepresentationDay). -/
  sellerCancelDay : Option Nat := none
  /-- P13 (subdivision (d)): day of the seller's first material misrepresentation, if any. By law it is deemed a cancellation by the seller on that day (starting the P06 clock) and a violation. -/
  materialMisrepresentationDay : Option Nat := none
  /-- P07/P08: first day the seller was unable to provide the services (includes days the funds were not in the required trust account or were disbursed improperly), if any. -/
  firstUnableDay : Option Nat := none
  /-- P09: the seller disbursed the funds under 17550.15(c)(1)-(4) in full payment for the services, and gave the passenger the written statement with bank records (and proof of current registration if paid to another seller of travel). -/
  providedDisbursementProof : Bool := false
  /-- P10: the seller is exempt under 17550.16(a) and in compliance with it, and maintained and gave the passenger documentary proof of disbursement under 17550.16(a) plus proof of the recipient seller's current registration noting its trust account or (b)/(c) exemption. -/
  providedExemptSellerProof : Bool := false
  /-- P12: the passenger elected to cancel for a reason other than the seller being unable to provide the services, under refund terms disclosed and agreed to; refunding under those terms complies. -/
  passengerCancelledUnderAgreedTerms : Bool := false
  deriving DecidableEq, Repr

/-- Earlier of two optional days; a missing day is ignored. -/
def optMin (a b : Option Nat) : Option Nat :=
  match a, b with
  | none, y => y
  | x, none => x
  | some x, some y => some (min x y)

/-- The day number by which the seller must return all moneys for services not provided: the earlier of (30 days after the earliest of the scheduled departure day, the refund request day, and the seller's cancellation day, where a material misrepresentation day counts as a cancellation day; P03-P06, P13) and (3 days after firstUnableDay; P07). `none` if no refund deadline applies: services provided, P12 agreed-terms cancellation, or the P09/P10 proof alternative was used (those do not apply when a material misrepresentation exists, P11/P13). Does NOT compute the refund amount. -/
/- P02: "The seller of travel shall return to the passenger all moneys paid for air or sea transportation or travel services not actually provided to the passenger, within either of the following periods, whichever is earlier:"
   P03: "(1) Thirty days from one of the following dates:" (A) scheduled departure, (B) day the passenger requests a refund, (C) day of cancellation by the seller.
   P07: "(2) Three days from the day the seller of travel is first unable to provide ..."
   P09/P10: "may, instead of providing a refund, provide ... a written statement accompanied by bank records ..." and P11: "This subdivision does not apply to refunds subject to subdivision (c) or (d)."
   P12: "(c) ... the making of a refund in accordance with those terms and conditions shall be deemed to constitute compliance with this section."
   P13: "(d) Any material misrepresentation ... shall be deemed to be a violation of this article and cancellation by the seller of travel"
   Reading: the 30 days run from the earliest of the listed dates (the text says "one of"); P12 applies even with a misrepresentation (see questions). -/
def refundDueDay (c : Case) : Option Nat :=
  let misrep := c.materialMisrepresentationDay.isSome
  if !c.servicesNotProvided then none
  else if c.passengerCancelledUnderAgreedTerms then none
  else if !misrep && (c.providedDisbursementProof || c.providedExemptSellerProof) then none
  else
    let earliest := optMin (optMin (some c.scheduledDepartureDay) c.refundRequestDay)
      (optMin c.sellerCancelDay c.materialMisrepresentationDay)
    let thirty := earliest.map (fun d => d + 30)
    let three := c.firstUnableDay.map (fun d => d + 3)
    optMin thirty three

#guard refundDueDay { scheduledDepartureDay := 100 } = some 130
#guard refundDueDay { scheduledDepartureDay := 100, servicesNotProvided := false } = none
#guard refundDueDay { scheduledDepartureDay := 100, refundRequestDay := some 90 } = some 120
#guard refundDueDay { scheduledDepartureDay := 100, sellerCancelDay := some 80 } = some 110
#guard refundDueDay { scheduledDepartureDay := 100, refundRequestDay := some 150 } = some 130
#guard refundDueDay { scheduledDepartureDay := 100, firstUnableDay := some 100 } = some 103
#guard refundDueDay { scheduledDepartureDay := 100, firstUnableDay := some 127 } = some 130
#guard refundDueDay { scheduledDepartureDay := 100, firstUnableDay := some 128 } = some 130
#guard refundDueDay { scheduledDepartureDay := 100, firstUnableDay := some 126 } = some 129
#guard refundDueDay { scheduledDepartureDay := 100, materialMisrepresentationDay := some 50 } = some 80
#guard refundDueDay { scheduledDepartureDay := 100, providedDisbursementProof := true } = none
#guard refundDueDay { scheduledDepartureDay := 100, providedExemptSellerProof := true } = none
#guard refundDueDay { scheduledDepartureDay := 100, providedDisbursementProof := true, materialMisrepresentationDay := some 50 } = some 80
#guard refundDueDay { scheduledDepartureDay := 100, passengerCancelledUnderAgreedTerms := true } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- departure only (P02 P03 P04): 30 days from departure
#guard (refundDueDay {scheduledDepartureDay := 100} == some 130)

-- unable earlier (P02 P07): the earlier of 130 and 123
#guard (refundDueDay {scheduledDepartureDay := 100, firstUnableDay := some 120} == some 123)

-- unable tie (P02 P07): 127+3 = 130 = 100+30
#guard (refundDueDay {scheduledDepartureDay := 100, firstUnableDay := some 127} == some 130)

-- unable one later (P02 P07): the earlier of 130 and 131
#guard (refundDueDay {scheduledDepartureDay := 100, firstUnableDay := some 128} == some 130)

-- unable one earlier (P02 P07): the earlier of 130 and 129
#guard (refundDueDay {scheduledDepartureDay := 100, firstUnableDay := some 126} == some 129)

-- day zero (P07): the earlier of 30 and 3
#guard (refundDueDay {scheduledDepartureDay := 0, firstUnableDay := some 0} == some 3)

-- services provided (P02): only money for services not provided has to be returned
#guard (refundDueDay {servicesNotProvided := false, scheduledDepartureDay := 100, firstUnableDay := some 50} == (none : Option Nat))

-- agreed terms cancellation (P12): refunding under the agreed terms complies
#guard (refundDueDay {scheduledDepartureDay := 100, passengerCancelledUnderAgreedTerms := true} == (none : Option Nat))

-- disbursement proof (P09): a statement can be given instead of a refund
#guard (refundDueDay {scheduledDepartureDay := 100, providedDisbursementProof := true} == (none : Option Nat))

-- exempt seller proof (P10): an exempt seller can comply with proof
#guard (refundDueDay {scheduledDepartureDay := 100, providedExemptSellerProof := true} == (none : Option Nat))

-- disbursement proof but misrepresentation (P09 P11 P13 P07): (b) doesn't apply under (d); unable+3 = 23 comes before 40 or 130
#guard (refundDueDay {scheduledDepartureDay := 100, materialMisrepresentationDay := some 10, firstUnableDay := some 20, providedDisbursementProof := true} == some 23)

-- exempt proof but misrepresentation (P10 P11 P13 P07): (b) doesn't apply under (d); 23 is the earliest
#guard (refundDueDay {scheduledDepartureDay := 100, materialMisrepresentationDay := some 10, firstUnableDay := some 20, providedExemptSellerProof := true} == some 23)

-- request plus unable (P05 P07): 63 comes before 80 and 130
#guard (refundDueDay {scheduledDepartureDay := 100, refundRequestDay := some 50, firstUnableDay := some 60} == some 63)

-- cancel plus unable (P06 P07): 48 comes before 70 and 130
#guard (refundDueDay {scheduledDepartureDay := 100, sellerCancelDay := some 40, firstUnableDay := some 45} == some 48)

-- services provided with proof (P02): nothing to refund
#guard (refundDueDay {servicesNotProvided := false, scheduledDepartureDay := 10} == (none : Option Nat))

-- late departure, early unable (P07): 1+3
#guard (refundDueDay {scheduledDepartureDay := 500, firstUnableDay := some 1} == some 4)

end CaliforniaLaw.BPC.S17550_14

/-!
# Business and Professions Code § 17762

Status: **passed**

## The law

Stats. 1998, Ch. 485, Sec. 28 (AB 2803, 1997-98 session). In force from 1999-01-01.

**P01** Any trading stamp company shall redeem upon presentation any trading stamp that it has issued, either in merchandise, service, or cash, at the option of the rightful holder.

**P02** However, if the trading stamp company only offers to redeem the trading stamp in cash, the rightful holder of the trading stamp shall not have the option of receiving merchandise or service and shall only receive a cash redemption.

**P03** Trading stamps shall only be presented for redemption in cash in an amount aggregating not less than one dollar ($1).
-/

/-!
## Choices made where the text is open

- If a company offers only merchandise or only service (not cash), P01 still says it redeems in merchandise, service or cash at the holder's option. The rule keeps the choice; only a cash-only company loses it.
- Does a company that offers no form of redemption at all keep the P01 duty? The rule says yes (choice true).
- Does P03 apply to a cash-only company and to a holder who chooses cash among several forms alike? Read yes: any cash presentation needs at least $1 in aggregate.
- A company that offers no form of redemption at all (no merchandise, service or cash flags): whether the holder "has the option" is not settled by P01/P02.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 - a company that offers no form at all keeps the holder's choice; fair reading of the P01 duty.
- P03 - exactly $1 aggregate allowed ('not less than'); code uses >= 100 cents, correct.
-/

namespace CaliforniaLaw.BPC.S17762

/-- Facts about presenting trading stamps for redemption (BPC 17762). -/
structure Case where
  /-- P01: the stamps were issued by the trading stamp company being asked to redeem. -/
  issuedByThisCompany : Bool := true
  /-- P01: the person presenting is the rightful holder. -/
  presenterIsRightfulHolder : Bool := true
  /-- P01: the company offers redemption in merchandise. -/
  companyOffersMerchandise : Bool := false
  /-- P01: the company offers redemption in service. -/
  companyOffersService : Bool := false
  /-- P01-P02: the company offers redemption in cash. -/
  companyOffersCash : Bool := false
  /-- P03: the stamps are presented for redemption in cash. -/
  presentedForCash : Bool := false
  /-- P03: aggregate redeemable value, in cents, of the stamps presented together for cash redemption. -/
  aggregateCashValueCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the rightful holder has the option of choosing among merchandise, service or cash (P01), false if the company offers only cash (P02) or the presentation is not by the rightful holder of the company's stamp. -/
/- P01 "Any trading stamp company shall redeem upon presentation any trading stamp that it has issued, either in
   merchandise, service, or cash, at the option of the rightful holder."
   P02 "However, if the trading stamp company only offers to redeem the trading stamp in cash, the rightful holder
   ... shall not have the option of receiving merchandise or service and shall only receive a cash redemption."
   Reading: the choice exists for the company's own stamps and a rightful holder, unless the company offers cash
   and nothing else. A company that offers no form at all still has the P01 duty, so the choice is kept. -/
def holderHasChoiceOfForm (c : Case) : Bool :=
  c.issuedByThisCompany && c.presenterIsRightfulHolder
    && !(c.companyOffersCash && !c.companyOffersMerchandise && !c.companyOffersService)

/-- Whether the stamps may be presented for cash redemption (P03): presentation for cash requires aggregate value not less than 100 cents; true if not presented for cash. -/
/- P03 "Trading stamps shall only be presented for redemption in cash in an amount aggregating not less than one
   dollar ($1)." -/
def cashPresentationAllowed (c : Case) : Bool :=
  !c.presentedForCash || decide (c.aggregateCashValueCents ≥ 100)

#guard holderHasChoiceOfForm {} = true
#guard holderHasChoiceOfForm { companyOffersCash := true } = false
#guard holderHasChoiceOfForm { companyOffersCash := true, companyOffersMerchandise := true } = true
#guard holderHasChoiceOfForm { companyOffersCash := true, companyOffersService := true } = true
#guard holderHasChoiceOfForm { companyOffersMerchandise := true } = true
#guard holderHasChoiceOfForm { presenterIsRightfulHolder := false } = false
#guard holderHasChoiceOfForm { issuedByThisCompany := false } = false
#guard cashPresentationAllowed { presentedForCash := true, aggregateCashValueCents := 99 } = false
#guard cashPresentationAllowed { presentedForCash := true, aggregateCashValueCents := 100 } = true
#guard cashPresentationAllowed { presentedForCash := true, aggregateCashValueCents := 101 } = true
#guard cashPresentationAllowed { presentedForCash := false, aggregateCashValueCents := 5 } = true
#guard cashPresentationAllowed { presentedForCash := true, aggregateCashValueCents := 0 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all forms offered, rightful holder of own stamp (P01): holder chooses merchandise, service or cash
#guard (holderHasChoiceOfForm {companyOffersMerchandise := true, companyOffersService := true, companyOffersCash := true} == true)

-- company offers cash only (P01 P02): cash-only company: holder has no option of merchandise or service
#guard (holderHasChoiceOfForm {companyOffersCash := true} == false)

-- company offers cash and merchandise (P01 P02): not cash-only, so P02 does not apply
#guard (holderHasChoiceOfForm {companyOffersCash := true, companyOffersMerchandise := true} == true)

-- company offers cash and service (P01 P02): not cash-only
#guard (holderHasChoiceOfForm {companyOffersCash := true, companyOffersService := true} == true)

-- company offers merchandise only (P01 P02): P02 exception is only for cash-only companies; P01 gives holder the option
#guard (holderHasChoiceOfForm {companyOffersMerchandise := true} == true)

-- presenter not rightful holder (P01): option belongs to the rightful holder
#guard (holderHasChoiceOfForm {presenterIsRightfulHolder := false, companyOffersMerchandise := true, companyOffersService := true, companyOffersCash := true} == false)

-- stamp issued by another company (P01): duty covers only stamps the company issued
#guard (holderHasChoiceOfForm {issuedByThisCompany := false, companyOffersMerchandise := true, companyOffersService := true, companyOffersCash := true} == false)

-- cash presentation exactly $1 (P03): not less than one dollar
#guard (cashPresentationAllowed {presentedForCash := true, aggregateCashValueCents := 100} == true)

-- cash presentation 99 cents (P03): under one dollar
#guard (cashPresentationAllowed {presentedForCash := true, aggregateCashValueCents := 99} == false)

-- cash presentation 101 cents (P03): over one dollar
#guard (cashPresentationAllowed {presentedForCash := true, aggregateCashValueCents := 101} == true)

-- cash presentation zero cents (P03): under one dollar
#guard (cashPresentationAllowed {presentedForCash := true, aggregateCashValueCents := 0} == false)

-- not presented for cash, small value (P03): minimum applies only to cash redemption
#guard (cashPresentationAllowed {presentedForCash := false, aggregateCashValueCents := 50} == true)

-- cash-only company, 50 cents presented (P02 P03): even cash-only redemption needs at least $1 aggregate
#guard (cashPresentationAllowed {companyOffersCash := true, presentedForCash := true, aggregateCashValueCents := 50} == false)

-- cash-only company, $5 presented (P02 P03): at least $1
#guard (cashPresentationAllowed {companyOffersCash := true, presentedForCash := true, aggregateCashValueCents := 500} == true)

end CaliforniaLaw.BPC.S17762

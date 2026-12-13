/-!
# Civil Code § 1714.25

Status: **passed**

## The law

Stats. 2017, Ch. 619, Sec. 3 (AB 1219, 2017-18 session). In force from 2018-01-01.

**P01** (a) Except for injury resulting from gross negligence or intentional misconduct in the preparation or handling of donated food, no person, gleaner, or food facility that donates food that is fit for human consumption at the time it was donated to a nonprofit charitable organization or food bank shall be liable for any damage or injury resulting from the consumption of the donated food.

**P02** Food facilities may donate food
directly to end recipients for consumption.

**P03** The immunity from civil liability provided by this subdivision applies regardless of compliance with any laws, regulations, or ordinances regulating the packaging or labeling of food, and regardless of compliance with any laws, regulations, or ordinances regulating the storage or handling of the food by the donee after the donation of the food.

**P04** The donation of nonperishable food that is fit for human consumption but that has exceeded the labeled shelf life date recommended by the manufacturer is protected under the California Good Samaritan Food Donation Act.

**P05** The donation of perishable food that is fit for human consumption but that has exceeded the labeled shelf life date recommended by the manufacturer is protected under the California Good Samaritan Food Donation Act if the person that distributes the food to the end recipient makes a good faith evaluation that the food to be donated is wholesome.

**P06** (b) A nonprofit charitable organization or a food bank that, in good faith, receives and distributes food without charge that is fit for human consumption at the time it was distributed is not liable for an injury or death due to the food unless the injury or death is a direct result of the gross negligence or intentional misconduct of the organization.

**P07** (c) Nothing in this chapter shall be construed to limit the ability of a person, gleaner, or food facility to donate food.

**P08** (d) For the purposes of this section:

**P09** (1) “Food bank” has the same meaning as defined in Section 113783 of the Health and Safety Code.

**P10** (2) “Food facility” has the same meaning as defined in Section 113789 of the Health and
Safety Code.

**P11** (3) “Gleaner” means a person who harvests for free distribution to the needy, or for donation to a nonprofit organization for ultimate distribution to the needy, an agricultural crop that has been donated by the owner.

**P12** (4) “Nonprofit charitable organization” has the same meaning as defined in Section 113841 of the Health and Safety Code.

**P13** (5) “Person” means an individual, school, local educational agency as defined in Section 421 of the Education Code, corporation, partnership, limited liability company, organization, association, or governmental entity, including a retail grocer, wholesaler, hotel, motel, manufacturer, restaurant, caterer, farmer, and nonprofit food distributor or hospital.

**P14** In the case of a corporation, partnership, organization, association, or governmental entity, the term includes an
officer, director, partner, manager or managing member, deacon, trustee, council member, or other elected or appointed individual responsible for the governance of the entity.
-/

/-!
## Choices made where the text is open

- P02 only says food facilities "may donate food directly to end recipients". It does not say the immunity covers such donations. I read it as covered when the donor is a food facility. Please confirm.
- P04 and P05 are read as adding to the immunity for past-shelf-life food only when the food was fit for consumption when donated; the other limits (gross negligence, donor kind, recipient) still apply.
- P05 asks for a good faith evaluation by "the person that distributes the food to the end recipient". The header has one fact for this, and I use it whoever the distributor is.
- P01 immunity covers the donor only for donations to a nonprofit or food bank (or directly to end recipients under my reading of P02). Donations to anyone else are not immune here.
- The donee immunity (P06) is only given when the recipient kind is nonprofit or food bank.
- The header has no fact for whether the donor is a gleaner or whether the gleaner's crop was donated by the owner (P11), so gleaner status is folded into the donor kind. Possible missing fact.
- A food facility donating directly to an end recipient (P02): P02 permits it but P01's immunity speaks only of donations to a nonprofit charitable organization or food bank; whether the donor is immune is not settled.
- Perishable food past its shelf-life date without a good faith wholesome evaluation: P05 conditions protection on the evaluation, but P01 independently protects all food fit for human consumption; the result is not forced.
- Donor gross negligence flag set while testing donee immunity: whose "handling" the flag describes is not clear.
-/

/-!
## Points a checker marked as unclear or missing

- P02 lets food facilities donate directly to end recipients but does not say P01 immunity covers that. P01's text is limited to donations 'to a nonprofit charitable organization or food bank'. The code grants immunity for food-facility direct donations. P05's reference to 'the person that distributes the food to the end recipient' supports that this is a fair reading.
- DonorKind.personGleanerOrFacility and donorIsFoodFacility are independent fields. A Case can mark the donor as DonorKind.other while donorIsFoodFacility is true, and that inconsistent input is not reconciled.
-/

namespace CaliforniaLaw.CIV.S1714_25

/-- Kind of donor (P01, P13). -/
inductive DonorKind where
  /-- A person, gleaner, or food facility (P01, P08-P14). -/
  | personGleanerOrFacility
  /-- Some other donor, not within the definitions (P13). -/
  | other
  deriving DecidableEq, Repr

/-- Kind of recipient (P01, P02, P06). -/
inductive RecipientKind where
  /-- Nonprofit charitable organization or food bank (P01, P09, P12). -/
  | nonprofitOrFoodBank
  /-- End recipient directly, from a food facility (P02). -/
  | endRecipient
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one food donation and an injury claim from it. -/
structure Case where
  /-- Who donated (P01). -/
  donor : DonorKind := DonorKind.personGleanerOrFacility
  /-- Who received the donation from the donor (P01, P02). -/
  recipient : RecipientKind := RecipientKind.nonprofitOrFoodBank
  /-- The donor is a food facility (as defined in Health and Safety Code 113789); needed for donating directly to end recipients (P02, P10). -/
  donorIsFoodFacility : Bool := false
  /-- Food was fit for human consumption when donated (P01). -/
  fitWhenDonated : Bool := true
  /-- Food was perishable (P04, P05). -/
  perishable : Bool := false
  /-- Food had exceeded the manufacturer's labeled shelf life date (P04, P05). -/
  pastShelfLifeDate : Bool := false
  /-- The person distributing to the end recipient made a good faith evaluation that the food is wholesome (P05). -/
  goodFaithWholesomeEvaluation : Bool := false
  /-- Injury resulted from gross negligence or intentional misconduct in preparation or handling of the donated food (P01). -/
  grossNegligenceOrIntentionalInPrepOrHandling : Bool := false
  /-- Packaging/labeling/donee storage-handling laws were not complied with (P03); irrelevant to immunity. -/
  noncompliantPackagingOrDoneeHandling : Bool := false
  /-- The nonprofit or food bank received and distributed the food in good faith (P06). -/
  doneeGoodFaith : Bool := true
  /-- The nonprofit or food bank distributed the food without charge (P06). -/
  doneeDistributedFree : Bool := true
  /-- Food was fit for human consumption when the donee distributed it (P06). -/
  fitWhenDistributed : Bool := true
  /-- Injury or death was a direct result of the donee's gross negligence or intentional misconduct (P06). -/
  doneeGrossNegligenceOrIntentional : Bool := false
  deriving DecidableEq, Repr

/-- Result of the immunity question. -/
inductive Immunity where
  /-- Protected from civil liability. -/
  | immune
  /-- Not protected by this section. -/
  | notImmune
  deriving DecidableEq, Repr

/-- Whether the DONOR (person, gleaner, or food facility) is immune from civil liability for damage
or injury from consuming the donated food under P01-P05. Does not cover the donee's immunity (P06)
or any other law. -/
/- P01: "Except for injury resulting from gross negligence or intentional misconduct in the preparation
or handling of donated food, no person, gleaner, or food facility that donates food that is fit for human
consumption at the time it was donated to a nonprofit charitable organization or food bank shall be liable..."
P02: "Food facilities may donate food directly to end recipients for consumption." (read as also
covered by the immunity; unclear, see the open points above)
P03: "The immunity ... applies regardless of compliance with any laws ... regulating the packaging or labeling
of food, and regardless of compliance with ... storage or handling of the food by the donee" (so
noncompliantPackagingOrDoneeHandling is deliberately ignored).
P04: "donation of nonperishable food that is fit ... but that has exceeded the labeled shelf life date ... is protected"
P05: "donation of perishable food ... that has exceeded the labeled shelf life date ... is protected ... if the
person that distributes the food to the end recipient makes a good faith evaluation that the food ... is wholesome." -/
def donorImmunity (c : Case) : Immunity :=
  let donorOk : Bool :=
    match c.donor with
    | DonorKind.personGleanerOrFacility => true
    | DonorKind.other => false
  let recipientOk : Bool :=
    match c.recipient with
    | RecipientKind.nonprofitOrFoodBank => true
    | RecipientKind.endRecipient => c.donorIsFoodFacility
    | RecipientKind.other => false
  let shelfOk : Bool :=
    !c.pastShelfLifeDate || !c.perishable || c.goodFaithWholesomeEvaluation
  if donorOk && recipientOk && c.fitWhenDonated
      && !c.grossNegligenceOrIntentionalInPrepOrHandling && shelfOk then
    Immunity.immune
  else Immunity.notImmune

/-- Whether the nonprofit charitable organization or food bank (donee) is immune from liability for
injury or death due to food it distributed (P06). Does not cover donors. -/
/- P06: "A nonprofit charitable organization or a food bank that, in good faith, receives and distributes food
without charge that is fit for human consumption at the time it was distributed is not liable for an injury or
death due to the food unless the injury or death is a direct result of the gross negligence or intentional
misconduct of the organization." -/
def doneeImmunity (c : Case) : Immunity :=
  let recipientOk : Bool :=
    match c.recipient with
    | RecipientKind.nonprofitOrFoodBank => true
    | _ => false
  if recipientOk && c.doneeGoodFaith && c.doneeDistributedFree && c.fitWhenDistributed
      && !c.doneeGrossNegligenceOrIntentional then
    Immunity.immune
  else Immunity.notImmune

#guard donorImmunity {} == Immunity.immune
#guard donorImmunity { fitWhenDonated := false } == Immunity.notImmune
#guard donorImmunity { grossNegligenceOrIntentionalInPrepOrHandling := true } == Immunity.notImmune
#guard donorImmunity { pastShelfLifeDate := true, perishable := true } == Immunity.notImmune
#guard donorImmunity { pastShelfLifeDate := true, perishable := true, goodFaithWholesomeEvaluation := true } == Immunity.immune
#guard donorImmunity { pastShelfLifeDate := true, perishable := false } == Immunity.immune
#guard donorImmunity { noncompliantPackagingOrDoneeHandling := true } == Immunity.immune
#guard donorImmunity { recipient := RecipientKind.endRecipient } == Immunity.notImmune
#guard donorImmunity { recipient := RecipientKind.endRecipient, donorIsFoodFacility := true } == Immunity.immune
#guard donorImmunity { donor := DonorKind.other } == Immunity.notImmune
#guard doneeImmunity {} == Immunity.immune
#guard doneeImmunity { doneeDistributedFree := false } == Immunity.notImmune
#guard doneeImmunity { doneeGrossNegligenceOrIntentional := true } == Immunity.notImmune
#guard doneeImmunity { doneeGoodFaith := false } == Immunity.notImmune
#guard doneeImmunity { fitWhenDistributed := false } == Immunity.notImmune

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain donation of fit food to food bank (P01): fit food donated to nonprofit or food bank
#guard (donorImmunity {} == Immunity.immune)

-- food not fit when donated (P01): immunity only for food fit for human consumption
#guard (donorImmunity {fitWhenDonated := false} == Immunity.notImmune)

-- gross negligence in preparation (P01): exception for gross negligence or intentional misconduct
#guard (donorImmunity {grossNegligenceOrIntentionalInPrepOrHandling := true} == Immunity.notImmune)

-- donor outside definitions (P01 P13): only person, gleaner, or food facility
#guard (donorImmunity {donor := DonorKind.other} == Immunity.notImmune)

-- donated to other recipient (P01): immunity is for donations to nonprofit charitable organization or food bank
#guard (donorImmunity {recipient := RecipientKind.other} == Immunity.notImmune)

-- packaging/labeling noncompliance (P01 P03): applies regardless of compliance
#guard (donorImmunity {noncompliantPackagingOrDoneeHandling := true} == Immunity.immune)

-- nonperishable past shelf-life date (P01 P04): nonperishable past date protected
#guard (donorImmunity {perishable := false, pastShelfLifeDate := true} == Immunity.immune)

-- perishable past date with good faith evaluation (P01 P05): perishable past date protected with good faith wholesome evaluation
#guard (donorImmunity {perishable := true, pastShelfLifeDate := true, goodFaithWholesomeEvaluation := true} == Immunity.immune)

-- perishable not past date (P01 P05): P05 condition only for food past date
#guard (donorImmunity {perishable := true, pastShelfLifeDate := false} == Immunity.immune)

-- past date nonperishable but gross negligence (P01 P04): gross negligence exception still applies
#guard (donorImmunity {pastShelfLifeDate := true, grossNegligenceOrIntentionalInPrepOrHandling := true} == Immunity.notImmune)

-- noncompliance plus not fit (P01 P03): P03 does not cure unfit food
#guard (donorImmunity {noncompliantPackagingOrDoneeHandling := true, fitWhenDonated := false} == Immunity.notImmune)

-- donee: good faith, free, fit (P06): all P06 conditions met
#guard (doneeImmunity {} == Immunity.immune)

-- donee charged for food (P06): must distribute without charge
#guard (doneeImmunity {doneeDistributedFree := false} == Immunity.notImmune)

-- donee not in good faith (P06): must act in good faith
#guard (doneeImmunity {doneeGoodFaith := false} == Immunity.notImmune)

-- donee distributed unfit food (P06): must be fit when distributed
#guard (doneeImmunity {fitWhenDistributed := false} == Immunity.notImmune)

-- donee gross negligence (P06): unless direct result of donee gross negligence
#guard (doneeImmunity {doneeGrossNegligenceOrIntentional := true} == Immunity.notImmune)

-- donee immune though donor food unfit at donation (P06): P06 looks at fitness when distributed
#guard (doneeImmunity {fitWhenDonated := false, fitWhenDistributed := true} == Immunity.immune)

end CaliforniaLaw.CIV.S1714_25

/-!
# Business and Professions Code § 17537.3

Status: **passed**

## The law

Stats. 2016, 2 Ex. Sess., Ch. 8, Sec. 1 (SB 7, 2015-16 session, extra session 2). In force from 2016-06-09.

**P01** The following acts are prohibited:

**P02** (a) For any person to offer as part of an advertising plan or program, promotional offers of smokeless tobacco products which require proof of purchase of a smokeless tobacco product unless it carries a designation that the offer is not available to persons under 21 years of age.

**P03** Each promotional offer shall include in any mail-in coupon a statement requesting purchasers to verify that
the purchaser is 21 years of age or older.

**P04** (b) For any person to honor mail-in and telephone requests for promotional offers of smokeless tobacco products unless appropriate efforts are made to ascertain that a purchaser is over 21 years of age.

**P05** For purposes of this subdivision, appropriate efforts to ascertain the age of a purchaser includes, but is not limited to, requests for a purchaser’s birth date.

**P06** (c) For any person by any means, as part of an advertising plan or program, to distribute free samples of smokeless tobacco products within a two-block radius of any premises or facilities whose primary purpose is directed toward persons under 21 years of age including, but not limited to, schools, clubhouses, and youth centers, when those premises are being used for their primary purposes.

**P07** (d) For any person to
distribute, as part of any advertising plan or program, unsolicited samples of smokeless tobacco products through a mail campaign.
-/

/-!
## Choices made where the text is open

- P03: the coupon-statement sentence is not itself worded as a prohibition. Read as part of (a): an offer is prohibited if it lacks the under-21 designation OR lacks the coupon statement. Please confirm.
- P03: "any mail-in coupon" - header has no fact for whether the offer has a coupon at all. An offer with no coupon is treated as failing unless couponHasAgeVerificationStatement is true. Add a fact if needed.
- P02: (a) prohibits offers that "require proof of purchase"; kind proofOfPurchaseOffer is assumed to mean this.
- P04: (b) says "over 21" while (a) says "21 years of age or older"; the exact age line for 21 is unclear and not modelled (no age fact).
- P04: (b) has no "advertising plan or program" wording, so partOfAdvertisingPlan is not required there. Confirm.
- P05: "appropriate efforts" is open-ended ("includes, but is not limited to" birth date); the model takes the fact as given.
- P06: "two-block radius" and "primary purpose" are taken as given facts.
- A proof-of-purchase offer with the under-21 designation but whose mail-in coupon lacks the age-verification statement: P03 says the offer "shall include" the statement, but it is unclear whether omitting it makes the act prohibited under P01-P02.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'Each promotional offer', which may reach promotional offers that do not require proof of purchase or are not part of an advertising plan. The code enforces P03 only inside the proof-of-purchase, advertising-plan branch.
- P04 says 'over 21', while P02/P03 say 'under 21' / '21 or older'. appropriateAgeEfforts is a Bool, so the code does not have to resolve this.
- P04 says 'mail-in and telephone requests'. The code treats honoring either kind as covered, which is the sensible reading.
- P03 requires the age-verification statement only 'in any mail-in coupon'. The Case has no fact for whether the offer has a mail-in coupon at all. With the default couponHasAgeVerificationStatement = false, a designated offer with no coupon is reported as prohibited. A user can avoid this by setting the field to true, because the requirement is vacuously met when there is no coupon.
- ActKind allows only one kind per Case, so an act that fits several subdivisions has to be evaluated once per kind.
-/

namespace CaliforniaLaw.BPC.S17537_3

/-- Which kind of act is being asked about (BPC 17537.3). -/
inductive ActKind where
  /-- P02-P03: offering a promotional offer requiring proof of purchase of smokeless tobacco. -/
  | proofOfPurchaseOffer
  /-- P04-P05: honoring mail-in or telephone requests for promotional offers. -/
  | honorRequest
  /-- P06: distributing free samples near youth premises. -/
  | freeSampleNearYouthPremises
  /-- P07: distributing unsolicited samples through a mail campaign. -/
  | unsolicitedMailSample
  /-- Any other act. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an act involving smokeless tobacco promotion (BPC 17537.3). -/
structure Case where
  /-- Which kind of act. -/
  kind : ActKind := ActKind.other
  /-- P01-P07: the act involves smokeless tobacco products. -/
  involvesSmokelessTobacco : Bool := true
  /-- P02, P06, P07: the act is part of an advertising plan or program. -/
  partOfAdvertisingPlan : Bool := true
  /-- P02: the offer carries a designation that it is not available to persons under 21. -/
  carriesUnder21Designation : Bool := false
  /-- P03: any mail-in coupon includes a statement requesting purchasers to verify they are 21 or older. -/
  couponHasAgeVerificationStatement : Bool := false
  /-- P04-P05: appropriate efforts (such as requesting birth date) were made to ascertain the purchaser is over 21. -/
  appropriateAgeEfforts : Bool := false
  /-- P06: the free samples are distributed within a two-block radius of the premises. -/
  withinTwoBlocks : Bool := false
  /-- P06: the premises' primary purpose is directed toward persons under 21 (schools, clubhouses, youth centers, etc.). -/
  premisesPrimarilyForUnder21 : Bool := false
  /-- P06: the premises are being used for their primary purpose at the time. -/
  premisesInUseForPrimaryPurpose : Bool := false
  /-- P07: the samples are unsolicited and distributed through the mail. -/
  samplesUnsolicitedByMail : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is prohibited by this section (P01-P07). Does NOT cover penalties. -/
-- (a) "to offer as part of an advertising plan or program, promotional offers of smokeless
-- tobacco products which require proof of purchase ... unless it carries a designation that the
-- offer is not available to persons under 21 years of age. Each promotional offer shall include
-- in any mail-in coupon a statement requesting purchasers to verify that the purchaser is 21
-- years of age or older."  Reading: prohibited if no designation OR no coupon statement.
-- (b) "to honor mail-in and telephone requests for promotional offers ... unless appropriate
-- efforts are made to ascertain that a purchaser is over 21 years of age."  No advertising-plan
-- condition appears in (b), so none is required.
-- (c) "by any means, as part of an advertising plan or program, to distribute free samples ...
-- within a two-block radius of any premises ... whose primary purpose is directed toward persons
-- under 21 ... when those premises are being used for their primary purposes."  All four must hold.
-- (d) "to distribute, as part of any advertising plan or program, unsolicited samples ...
-- through a mail campaign."
def isProhibited (c : Case) : Bool :=
  c.involvesSmokelessTobacco &&
    (match c.kind with
     | ActKind.proofOfPurchaseOffer =>
         c.partOfAdvertisingPlan && (!c.carriesUnder21Designation || !c.couponHasAgeVerificationStatement)
     | ActKind.honorRequest => !c.appropriateAgeEfforts
     | ActKind.freeSampleNearYouthPremises =>
         c.partOfAdvertisingPlan && c.withinTwoBlocks && c.premisesPrimarilyForUnder21 && c.premisesInUseForPrimaryPurpose
     | ActKind.unsolicitedMailSample =>
         c.partOfAdvertisingPlan && c.samplesUnsolicitedByMail
     | ActKind.other => false)

#guard isProhibited ({} : Case) = false
#guard isProhibited ({ kind := ActKind.proofOfPurchaseOffer } : Case) = true
#guard isProhibited ({ kind := ActKind.proofOfPurchaseOffer, carriesUnder21Designation := true, couponHasAgeVerificationStatement := true } : Case) = false
#guard isProhibited ({ kind := ActKind.proofOfPurchaseOffer, carriesUnder21Designation := true, couponHasAgeVerificationStatement := false } : Case) = true
#guard isProhibited ({ kind := ActKind.proofOfPurchaseOffer, carriesUnder21Designation := false, couponHasAgeVerificationStatement := true } : Case) = true
#guard isProhibited ({ kind := ActKind.proofOfPurchaseOffer, partOfAdvertisingPlan := false } : Case) = false
#guard isProhibited ({ kind := ActKind.honorRequest } : Case) = true
#guard isProhibited ({ kind := ActKind.honorRequest, appropriateAgeEfforts := true } : Case) = false
#guard isProhibited ({ kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := true, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := true } : Case) = true
#guard isProhibited ({ kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := false, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := true } : Case) = false
#guard isProhibited ({ kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := true, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := false } : Case) = false
#guard isProhibited ({ kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := true, premisesPrimarilyForUnder21 := false, premisesInUseForPrimaryPurpose := true } : Case) = false
#guard isProhibited ({ kind := ActKind.unsolicitedMailSample, samplesUnsolicitedByMail := true } : Case) = true
#guard isProhibited ({ kind := ActKind.unsolicitedMailSample, samplesUnsolicitedByMail := true, partOfAdvertisingPlan := false } : Case) = false
#guard isProhibited ({ kind := ActKind.unsolicitedMailSample } : Case) = false
#guard isProhibited ({ kind := ActKind.honorRequest, involvesSmokelessTobacco := false } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- proof-of-purchase offer without under-21 designation (P02): unless it carries designation
#guard (isProhibited {kind := ActKind.proofOfPurchaseOffer, carriesUnder21Designation := false, couponHasAgeVerificationStatement := true} == true)

-- proof-of-purchase offer with designation and coupon statement (P02 P03): designation carried
#guard (isProhibited {kind := ActKind.proofOfPurchaseOffer, carriesUnder21Designation := true, couponHasAgeVerificationStatement := true} == false)

-- proof-of-purchase offer not part of advertising plan (P02): (a) requires advertising plan or program
#guard (isProhibited {kind := ActKind.proofOfPurchaseOffer, partOfAdvertisingPlan := false, carriesUnder21Designation := false, couponHasAgeVerificationStatement := true} == false)

-- proof-of-purchase offer, not smokeless tobacco (P02): only smokeless tobacco
#guard (isProhibited {kind := ActKind.proofOfPurchaseOffer, involvesSmokelessTobacco := false, carriesUnder21Designation := false, couponHasAgeVerificationStatement := true} == false)

-- honor requests without age efforts (P04): unless appropriate efforts
#guard (isProhibited {kind := ActKind.honorRequest, appropriateAgeEfforts := false} == true)

-- honor requests with age efforts (P04 P05): efforts made
#guard (isProhibited {kind := ActKind.honorRequest, appropriateAgeEfforts := true} == false)

-- honor requests without age efforts, not advertising plan (P04): (b) has no advertising plan requirement
#guard (isProhibited {kind := ActKind.honorRequest, partOfAdvertisingPlan := false, appropriateAgeEfforts := false} == true)

-- honor requests, not smokeless (P04): only smokeless tobacco
#guard (isProhibited {kind := ActKind.honorRequest, involvesSmokelessTobacco := false, appropriateAgeEfforts := false} == false)

-- free samples near school in use (P06): all conditions
#guard (isProhibited {kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := true, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := true} == true)

-- free samples beyond two blocks (P06): outside radius
#guard (isProhibited {kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := false, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := true} == false)

-- free samples near non-youth premises (P06): premises not for under 21
#guard (isProhibited {kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := true, premisesPrimarilyForUnder21 := false, premisesInUseForPrimaryPurpose := true} == false)

-- free samples near school not in use (P06): only when being used for primary purposes
#guard (isProhibited {kind := ActKind.freeSampleNearYouthPremises, withinTwoBlocks := true, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := false} == false)

-- free samples near school, not advertising plan (P06): (c) requires advertising plan
#guard (isProhibited {kind := ActKind.freeSampleNearYouthPremises, partOfAdvertisingPlan := false, withinTwoBlocks := true, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := true} == false)

-- unsolicited mail samples (P07): (d)
#guard (isProhibited {kind := ActKind.unsolicitedMailSample, samplesUnsolicitedByMail := true} == true)

-- mail samples not unsolicited-by-mail (P07): (d) requires unsolicited mail campaign
#guard (isProhibited {kind := ActKind.unsolicitedMailSample, samplesUnsolicitedByMail := false} == false)

-- unsolicited mail samples, not advertising plan (P07): (d) requires advertising plan
#guard (isProhibited {kind := ActKind.unsolicitedMailSample, partOfAdvertisingPlan := false, samplesUnsolicitedByMail := true} == false)

-- unsolicited mail samples, not smokeless (P07): only smokeless tobacco
#guard (isProhibited {kind := ActKind.unsolicitedMailSample, involvesSmokelessTobacco := false, samplesUnsolicitedByMail := true} == false)

-- other act (P01): not listed
#guard (isProhibited {kind := ActKind.other, withinTwoBlocks := true, premisesPrimarilyForUnder21 := true, premisesInUseForPrimaryPurpose := true, samplesUnsolicitedByMail := true} == false)

end CaliforniaLaw.BPC.S17537_3

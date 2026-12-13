/-!
# Business and Professions Code § 17701

Status: **passed**

## The law

Stats. 1941, Ch. 64. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is unlawful for any person to issue coupons unless there shall be specified in or upon such coupons, specifically or by class, the person by whom or with whom such coupon is exchangeable or redeemable, and unless such person specified is either:

**P02** (a) The person issuing such coupon

**P03** (b) Member or members of an association issuing such coupon which association shall be a bona fide organization in existence for a period of at least six months prior to issuing such coupon.

**P04** The name and address by street and number of the principal place of business of the association shall also be specified in or upon such coupon

**P05** (c) A person engaged in the business of issuing coupons for use or distribution by itself or by other persons.
-/

/-!
## Choices made where the text is open

- The sentence requiring the association's name and street address (P04) is read as a condition of option (b) only, not of (a) or (c). Is that right?
- "At least six months" is taken as 180 days or more (as the header suggests); a calendar-month count could differ.
- Association existing exactly 180 to 184 days: header says "at least six months" may be taken as 180 days, but every six-month calendar span is 181-184 days, so the words do not settle 180-184.
- Member of an association old enough, but the association's name and street address are not printed on the coupon (P04): unclear whether P04 is a condition of (b), making the issuance unlawful under P01, or a separate requirement outside the "unlawful unless" test.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires the association's name/address statement (P04) only under route (b). That is the fair reading, since P04 sits inside (b).
- Age is stored in days, but the statute counts calendar months. Between 181 and 184 days, whether six months have passed depends on the start date, which the facts do not hold.
-/

namespace CaliforniaLaw.BPC.S17701

/-- Facts about a person issuing a coupon (BPC 17701). -/
structure Case where
  /-- The device is a "coupon" and the person is "issuing" it (decided by definitions elsewhere; one yes/no) (P01). -/
  isCouponIssuance : Bool := false
  /-- The coupon specifies, in or on it, specifically or by class, the person by whom or with whom it is exchangeable or redeemable (P01). -/
  redeemerSpecified : Bool := false
  /-- The specified person is the person issuing the coupon (P02). -/
  redeemerIsIssuer : Bool := false
  /-- The specified person is a member of an association issuing the coupon (P03). -/
  redeemerIsAssociationMember : Bool := false
  /-- Days the issuing association had existed as a bona fide organization before issuing the coupon (P03). -/
  associationAgeDays : Nat := 0
  /-- The association's name and street-and-number address of principal place of business are specified in or on the coupon (P04). -/
  associationNameAddressSpecified : Bool := false
  /-- The specified person is engaged in the business of issuing coupons for use or distribution by itself or others (P05). -/
  redeemerIsCouponBusiness : Bool := false
  deriving DecidableEq, Repr

/-- Whether the issuance is unlawful under this section (P01): true when it is a coupon issuance and the redeemer is not specified or the specified person fails all of (a), (b), (c). "At least six months" may be taken as 180 days or more. Does NOT cover penalties. -/
/- "It is unlawful for any person to issue coupons unless there shall be specified in or upon such coupons ... the person by whom or with whom such coupon is exchangeable or redeemable, and unless such person specified is either: (a) The person issuing such coupon (b) Member or members of an association issuing such coupon which association shall be a bona fide organization in existence for a period of at least six months prior to issuing such coupon. The name and address by street and number of the principal place of business of the association shall also be specified ... (c) A person engaged in the business of issuing coupons ..."
   Reading: the name/address sentence is a condition of option (b) only. Six months = 180 days (per header). -/
def issuanceUnlawful (c : Case) : Bool :=
  let optB := c.redeemerIsAssociationMember && decide (180 ≤ c.associationAgeDays) && c.associationNameAddressSpecified
  c.isCouponIssuance &&
    (!c.redeemerSpecified || !(c.redeemerIsIssuer || optB || c.redeemerIsCouponBusiness))

#guard issuanceUnlawful { } == false
#guard issuanceUnlawful { isCouponIssuance := true } == true
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true } == true
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsIssuer := true } == false
#guard issuanceUnlawful { isCouponIssuance := true, redeemerIsIssuer := true } == true
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 180, associationNameAddressSpecified := true } == false
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 179, associationNameAddressSpecified := true } == true
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 181, associationNameAddressSpecified := true } == false
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 400 } == true
#guard issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsCouponBusiness := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not a coupon issuance (P01): section only reaches coupon issuance
#guard (issuanceUnlawful {} == false)

-- not a coupon issuance, nothing specified, no category (P01): not coupon issuance
#guard (issuanceUnlawful {isCouponIssuance := false, redeemerIsAssociationMember := true, associationAgeDays := 10} == false)

-- coupon, redeemer not specified (P01): redeemer must be specified
#guard (issuanceUnlawful {isCouponIssuance := true} == true)

-- coupon, issuer is redeemer but not specified (P01 P02): specification is required in addition
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerIsIssuer := true} == true)

-- specified, issuer (P01 P02): (a)
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsIssuer := true} == false)

-- specified, no category (P01): fails (a), (b), (c)
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true} == true)

-- specified, coupon business (P01 P05): (c)
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsCouponBusiness := true} == false)

-- association member, 179 days (P03 P04): 179 days is less than six months
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 179, associationNameAddressSpecified := true} == true)

-- association member, 185 days (P03 P04): 185 days exceeds any six-month span (max 184)
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 185, associationNameAddressSpecified := true} == false)

-- association member, 400 days (P03 P04): well over six months
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 400, associationNameAddressSpecified := true} == false)

-- association member, 0 days (P03): association too new
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 0, associationNameAddressSpecified := true} == true)

-- old association but redeemer not a member (P03): (b) requires a member
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, associationAgeDays := 400, associationNameAddressSpecified := true} == true)

-- association member qualified but redeemer not specified (P01 P03): specification still required
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerIsAssociationMember := true, associationAgeDays := 400, associationNameAddressSpecified := true} == true)

-- new association, member, but also issuer (P02 P03): (a) suffices
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 30, redeemerIsIssuer := true} == false)

-- new association, member, but coupon business (P03 P05): (c) suffices
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 30, redeemerIsCouponBusiness := true} == false)

-- member of new association, no name/address (P03 P04): fails age test regardless of name/address
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 100} == true)

-- issuer and coupon business (P02 P05): qualifies twice
#guard (issuanceUnlawful {isCouponIssuance := true, redeemerSpecified := true, redeemerIsIssuer := true, redeemerIsCouponBusiness := true} == false)

-- audit 1 case 0 (whole section): The redeemer is specified and is a member of the issuing association. The association had existed for 180 days, which counts as 'at least six months' under the stated 180-day convention, and its name and street address appear on the coupon, so (b) is met and the issuance is lawful.
#guard !(issuanceUnlawful { isCouponIssuance := true, redeemerSpecified := true, redeemerIsAssociationMember := true, associationAgeDays := 180, associationNameAddressSpecified := true } == true)

end CaliforniaLaw.BPC.S17701

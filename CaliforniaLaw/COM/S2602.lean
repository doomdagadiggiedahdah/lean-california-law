/-!
# Commercial Code § 2602

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Rejection of goods must be within a reasonable time after their delivery or tender.

**P02** It is ineffective unless the buyer seasonably notifies the seller.

**P03** (2) Subject to the provisions of the two following sections on rejected goods (Sections 2603 and 2604),

**P04** (a) After rejection any exercise of ownership by the buyer with respect to any commercial unit is wrongful as against the seller; and

**P05** (b) If the buyer has before rejection taken physical possession of goods in which he does not have a security
interest under the provisions of this division (subdivision (3) of Section 2711), he is under a duty after rejection to hold them with reasonable care at the seller’s disposition for a time sufficient to permit the seller to remove them; but

**P06** (c) The buyer has no further obligations with regard to goods rightfully rejected.

**P07** (3) The seller’s rights with respect to goods wrongfully rejected are governed by the provisions of this division on seller’s remedies in general (Section 2703).
-/

/-!
## Choices made where the text is open

- P05 "for a time sufficient to permit the seller to remove them": I end the duty once days since rejection reaches the sufficient days (duty only while strictly fewer). Should the duty include the last sufficient day?
- Subdivision (2) is "subject to" Sections 2603 and 2604, which could change the duty to hold in (b) too. The header has a fact for that only on (a), so I applied it to (a) only. The header may be missing a fact for (b).
- sellerRightsUnder2703 is true whenever the rejection was not rightful, even if the rejection was also ineffective under P01-P02. Should an ineffective rejection count as a wrongful rejection here?
- Does the (b) duty to hold require the rejection to be effective? I assumed yes.
- Duty to hold when days since rejection exactly equal the days sufficient for the seller to remove.
- Duty to hold after a wrongful rejection (P05 says "after rejection"; P06 addresses only rightful rejection).
- Duty to hold or seller's 2703 remedies when the rejection itself is ineffective (late or no seasonable notice).
- Whether a post-rejection exercise of ownership is wrongful when the rejection was itself wrongful.
-/

/-!
## Points a checker marked as unclear or missing

- The duties in (2)(a) and (2)(b) are tied to an effective rejection (P01-P02). That is a fair reading of 'after rejection'.
- sellerRightsUnder2703 depends only on rejectionRightful, so an ineffective, wrongful attempt at rejection is still sent to 2703. Whether an ineffective rejection counts as 'goods wrongfully rejected' is ambiguous.
- The holding period is modelled as days since rejection being less than the days sufficient for removal. That is a fair model of 'for a time sufficient to permit the seller to remove them'.
-/

namespace CaliforniaLaw.COM.S2602

/-- Facts about a buyer's rejection of goods. -/
structure Case where
  /-- The buyer's rejection was made within a reasonable time after delivery or tender (a single yes/no judgment) (P01). -/
  rejectionWithinReasonableTime : Bool := true
  /-- The buyer seasonably notified the seller of the rejection (P02). -/
  buyerSeasonablyNotified : Bool := true
  /-- The rejection was rightful, meaning the buyer had a right to reject (decided under other sections) (P06, P07). -/
  rejectionRightful : Bool := true
  /-- After rejection the buyer exercised ownership over a commercial unit of the goods (P04). -/
  buyerExercisedOwnershipAfterRejection : Bool := false
  /-- That exercise of ownership is permitted by Section 2603 or 2604 on rejected goods (P03). -/
  exerciseAuthorizedBy2603Or2604 : Bool := false
  /-- Before rejection the buyer took physical possession of the goods (P05). -/
  buyerTookPossessionBeforeRejection : Bool := false
  /-- The buyer has a security interest in the goods under subdivision (3) of Section 2711 (P05). -/
  buyerHasSecurityInterest : Bool := false
  /-- Days since the rejection (P05). -/
  daysSinceRejection : Nat := 0
  /-- Days that are sufficient to permit the seller to remove the goods (P05). -/
  daysSufficientForSellerToRemove : Nat := 0
  deriving DecidableEq, Repr

/-- True if the rejection is effective: within a reasonable time and the seller was seasonably notified (P01, P02). Does NOT cover whether the rejection was rightful. -/
/- "Rejection of goods must be within a reasonable time after their delivery or tender. It is
   ineffective unless the buyer seasonably notifies the seller." Both are required. -/
def rejectionEffective (c : Case) : Bool :=
  c.rejectionWithinReasonableTime && c.buyerSeasonablyNotified

/-- True if the buyer's post-rejection exercise of ownership is wrongful as against the seller (P04), given an effective rejection and no authorization under Sections 2603 or 2604. -/
/- "(2) Subject to the provisions of the two following sections on rejected goods (Sections 2603 and
   2604), (a) After rejection any exercise of ownership by the buyer with respect to any commercial
   unit is wrongful as against the seller" -/
def ownershipExerciseWrongful (c : Case) : Bool :=
  rejectionEffective c && c.buyerExercisedOwnershipAfterRejection
    && !c.exerciseAuthorizedBy2603Or2604

/-- True if the buyer now has a duty to hold the goods with reasonable care at the seller's disposition (P05); false if no such duty (P06). -/
/- "(b) If the buyer has before rejection taken physical possession of goods in which he does not have
   a security interest ..., he is under a duty after rejection to hold them with reasonable care at
   the seller's disposition for a time sufficient to permit the seller to remove them; but
   (c) The buyer has no further obligations with regard to goods rightfully rejected."
   Reading chosen: the duty runs while days since rejection is below the sufficient days; it does not
   depend on whether the rejection was rightful. -/
def mustHoldGoods (c : Case) : Bool :=
  rejectionEffective c && c.buyerTookPossessionBeforeRejection && !c.buyerHasSecurityInterest
    && decide (c.daysSinceRejection < c.daysSufficientForSellerToRemove)

/-- True if the seller's rights are governed by the seller's remedies in general, Section 2703, because the goods were wrongfully rejected (P07). Does NOT cover what those remedies are. -/
/- "(3) The seller's rights with respect to goods wrongfully rejected are governed by the provisions
   of this division on seller's remedies in general (Section 2703)." -/
def sellerRightsUnder2703 (c : Case) : Bool :=
  !c.rejectionRightful

#guard rejectionEffective {}
#guard !rejectionEffective { rejectionWithinReasonableTime := false }
#guard !rejectionEffective { buyerSeasonablyNotified := false }
#guard ownershipExerciseWrongful { buyerExercisedOwnershipAfterRejection := true }
#guard !ownershipExerciseWrongful { buyerExercisedOwnershipAfterRejection := true, exerciseAuthorizedBy2603Or2604 := true }
#guard !ownershipExerciseWrongful { buyerExercisedOwnershipAfterRejection := false }
#guard !ownershipExerciseWrongful { buyerExercisedOwnershipAfterRejection := true, buyerSeasonablyNotified := false }
#guard mustHoldGoods { buyerTookPossessionBeforeRejection := true, daysSinceRejection := 2, daysSufficientForSellerToRemove := 3 }
#guard !mustHoldGoods { buyerTookPossessionBeforeRejection := true, daysSinceRejection := 3, daysSufficientForSellerToRemove := 3 }
#guard !mustHoldGoods { buyerTookPossessionBeforeRejection := true, daysSinceRejection := 4, daysSufficientForSellerToRemove := 3 }
#guard !mustHoldGoods { buyerTookPossessionBeforeRejection := false, daysSinceRejection := 1, daysSufficientForSellerToRemove := 3 }
#guard !mustHoldGoods { buyerTookPossessionBeforeRejection := true, buyerHasSecurityInterest := true, daysSinceRejection := 1, daysSufficientForSellerToRemove := 3 }
#guard !mustHoldGoods { buyerTookPossessionBeforeRejection := true, buyerSeasonablyNotified := false, daysSinceRejection := 1, daysSufficientForSellerToRemove := 3 }
#guard sellerRightsUnder2703 { rejectionRightful := false }
#guard !sellerRightsUnder2703 { rejectionRightful := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- timely and notified (P01 P02): both met
#guard (rejectionEffective {} == true)

-- not within reasonable time (P01): must be within reasonable time
#guard (rejectionEffective { rejectionWithinReasonableTime := false } == false)

-- not notified (P02): ineffective unless seasonably notified
#guard (rejectionEffective { buyerSeasonablyNotified := false } == false)

-- late and not notified (P01 P02): neither
#guard (rejectionEffective { rejectionWithinReasonableTime := false, buyerSeasonablyNotified := false } == false)

-- ownership exercised after rejection (P04): wrongful as against seller
#guard (ownershipExerciseWrongful { buyerExercisedOwnershipAfterRejection := true } == true)

-- ownership exercise authorized by 2603/2604 (P03 P04): subject to 2603 and 2604
#guard (ownershipExerciseWrongful { buyerExercisedOwnershipAfterRejection := true, exerciseAuthorizedBy2603Or2604 := true } == false)

-- no exercise of ownership (P04): nothing exercised
#guard (ownershipExerciseWrongful {} == false)

-- possession, no security, within time (P05): duty to hold for time sufficient
#guard (mustHoldGoods { buyerTookPossessionBeforeRejection := true, daysSinceRejection := 0, daysSufficientForSellerToRemove := 10 } == true)

-- possession, one day before sufficient time (P05): still within time
#guard (mustHoldGoods { buyerTookPossessionBeforeRejection := true, daysSinceRejection := 9, daysSufficientForSellerToRemove := 10 } == true)

-- possession, after sufficient time (P05): time sufficient has passed
#guard (mustHoldGoods { buyerTookPossessionBeforeRejection := true, daysSinceRejection := 11, daysSufficientForSellerToRemove := 10 } == false)

-- no possession (P05 P06): duty only if possession taken
#guard (mustHoldGoods { buyerTookPossessionBeforeRejection := false, daysSinceRejection := 0, daysSufficientForSellerToRemove := 10 } == false)

-- security interest (P05): duty only without security interest
#guard (mustHoldGoods { buyerTookPossessionBeforeRejection := true, buyerHasSecurityInterest := true, daysSinceRejection := 0, daysSufficientForSellerToRemove := 10 } == false)

-- wrongful rejection (P07): wrongfully rejected goods
#guard (sellerRightsUnder2703 { rejectionRightful := false } == true)

-- rightful rejection (P07): not wrongfully rejected
#guard (sellerRightsUnder2703 { rejectionRightful := true } == false)

-- late rejection no wrongful exercise (P01 P04): requires effective rejection per function definition
#guard (ownershipExerciseWrongful { rejectionWithinReasonableTime := false, buyerExercisedOwnershipAfterRejection := true } == false)

end CaliforniaLaw.COM.S2602

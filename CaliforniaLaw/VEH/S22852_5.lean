/-!
# Vehicle Code § 22852.5

Status: **passed**

## The law

Stats. 1980, Ch. 1111, Sec. 36. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** (a) Whenever the possessory lien upon any vehicle is lost through trick, fraud, or device, the repossession of the vehicle by the lienholder revives the possessory lien, but any lien so revived is subordinate to any right, title, or interest of any person under any sale, transfer, encumbrance, lien, or other interest acquired or secured in good faith and for value between the time of the loss of possession and the time of repossession.

**P02** (b) It is a misdemeanor for any person to obtain possession of any vehicle or any part thereof subject to a lien pursuant to the provisions of this chapter by trick, fraud, or device.

**P03** (c) It is a misdemeanor for any person claiming a lien on a vehicle to knowingly violate any provision of this chapter.
-/

/-!
## Choices made where the text is open

- "in good faith and for value" is read as both required (and), together with being acquired between loss and repossession. Confirm.
- "Acquired or secured" at a boundary moment (exactly at loss or at repossession) is left to the Interest flag; a person must decide how the header sets it.
- Is repossession by the lienholder required to be lawful for the lien to revive? The text does not say; plainest reading: no.
- Under (b), a person who obtains possession by trick, fraud or device is guilty only if the vehicle is subject to a lien under this chapter; that is a header fact, not decided here.
-/

namespace CaliforniaLaw.VEH.S22852_5

/-- An interest in the vehicle held by someone other than the lienholder (P01). -/
structure Interest where
  /-- Acquired between the time possession was lost and the time of repossession (P01). -/
  acquiredBetweenLossAndRepossession : Bool := false
  /-- Acquired in good faith (P01). -/
  goodFaith : Bool := false
  /-- Acquired or secured for value (P01). -/
  forValue : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a vehicle possessory lien (VEH 22852.5, in force from about 1980-1982). -/
structure Case where
  /-- The lienholder lost its possessory lien on the vehicle through trick, fraud or device (P01). -/
  lienLostThroughTrickFraudOrDevice : Bool := false
  /-- The lienholder repossessed the vehicle (P01). -/
  repossessedByLienholder : Bool := false
  /-- Interests in the vehicle held by others, each described by the fields of Interest (P01). -/
  otherInterests : List Interest := []
  /-- The person obtained possession of a vehicle or part of it subject to a lien under this chapter (P02). -/
  obtainedPossessionOfLiencedVehicle : Bool := false
  /-- The person obtained that possession by trick, fraud or device (P02). -/
  obtainedByTrickFraudOrDevice : Bool := false
  /-- The person claims a lien on a vehicle (P03). -/
  claimsLienOnVehicle : Bool := false
  /-- The person knowingly violated a provision of this chapter (P03). -/
  knowinglyViolatedChapter : Bool := false
  deriving DecidableEq, Repr

/-- True if the possessory lien is revived (P01): lost through trick, fraud or device and then repossessed by the lienholder. -/
-- "Whenever the possessory lien upon any vehicle is lost through trick, fraud, or device,
-- the repossession of the vehicle by the lienholder revives the possessory lien"
def lienRevived (c : Case) : Bool :=
  c.lienLostThroughTrickFraudOrDevice && c.repossessedByLienholder

/-- True if an interest is acquired in good faith and for value between loss and repossession. -/
def interestSubordinates (i : Interest) : Bool :=
  i.acquiredBetweenLossAndRepossession && i.goodFaith && i.forValue

/-- Number of the listed other interests to which a revived lien is subordinate (P01): those acquired in good faith and for value between the loss of possession and repossession; 0 if the lien is not revived. -/
-- "but any lien so revived is subordinate to any right, title, or interest of any person
-- under any sale, transfer, encumbrance, lien, or other interest acquired or secured in good
-- faith and for value between the time of the loss of possession and the time of repossession."
-- "in good faith and for value" is read as both required.
def subordinatingInterestCount (c : Case) : Nat :=
  if lienRevived c then c.otherInterests.countP interestSubordinates else 0

/-- True if the person commits a misdemeanor under (b) or (c) (P02, P03). Does NOT cover punishment. -/
-- (b) "It is a misdemeanor for any person to obtain possession of any vehicle or any part
-- thereof subject to a lien pursuant to the provisions of this chapter by trick, fraud, or device."
-- (c) "It is a misdemeanor for any person claiming a lien on a vehicle to knowingly violate
-- any provision of this chapter."
def commitsMisdemeanor (c : Case) : Bool :=
  (c.obtainedPossessionOfLiencedVehicle && c.obtainedByTrickFraudOrDevice)
    || (c.claimsLienOnVehicle && c.knowinglyViolatedChapter)

#guard lienRevived { lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true } = true
#guard lienRevived { lienLostThroughTrickFraudOrDevice := true } = false
#guard lienRevived { repossessedByLienholder := true } = false
#guard subordinatingInterestCount { lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{ acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true }] } = 1
#guard subordinatingInterestCount { lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{ acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := false }] } = 0
#guard subordinatingInterestCount { lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{ acquiredBetweenLossAndRepossession := false, goodFaith := true, forValue := true }, { acquiredBetweenLossAndRepossession := true, goodFaith := false, forValue := true }] } = 0
#guard subordinatingInterestCount { repossessedByLienholder := true, otherInterests := [{ acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true }] } = 0
#guard subordinatingInterestCount { lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{ acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true }, { acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true }] } = 2
#guard commitsMisdemeanor { obtainedPossessionOfLiencedVehicle := true, obtainedByTrickFraudOrDevice := true } = true
#guard commitsMisdemeanor { obtainedPossessionOfLiencedVehicle := true } = false
#guard commitsMisdemeanor { claimsLienOnVehicle := true, knowinglyViolatedChapter := true } = true
#guard commitsMisdemeanor { claimsLienOnVehicle := true } = false
#guard commitsMisdemeanor {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lost by trick then repossessed: revived (P01): repossession revives lien
#guard (lienRevived {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true} == true)

-- lost by trick, not repossessed (P01): revival needs repossession
#guard (lienRevived {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := false} == false)

-- repossessed but not lost by trick (P01): revival only for loss by trick, fraud or device
#guard (lienRevived {lienLostThroughTrickFraudOrDevice := false, repossessedByLienholder := true} == false)

-- revived, empty interests: 0 (P01): no other interests
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true} == 0)

-- revived, one qualifying interest (P01): good faith, for value, in between
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true}]} == 1)

-- interest not in good faith (P01): needs good faith
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{acquiredBetweenLossAndRepossession := true, goodFaith := false, forValue := true}]} == 0)

-- interest not for value (P01): needs value
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := false}]} == 0)

-- interest outside the window (P01): must be between loss and repossession
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{acquiredBetweenLossAndRepossession := false, goodFaith := true, forValue := true}]} == 0)

-- three interests, two qualify (P01): count only qualifying ones
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := true, otherInterests := [{acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true}, {acquiredBetweenLossAndRepossession := true, goodFaith := false, forValue := true}, {acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true}]} == 2)

-- not revived: count 0 (P01): 0 if not revived
#guard (subordinatingInterestCount {lienLostThroughTrickFraudOrDevice := true, repossessedByLienholder := false, otherInterests := [{acquiredBetweenLossAndRepossession := true, goodFaith := true, forValue := true}]} == 0)

-- obtained lienced vehicle by trick: misdemeanor (P02): subdivision (b)
#guard (commitsMisdemeanor {obtainedPossessionOfLiencedVehicle := true, obtainedByTrickFraudOrDevice := true} == true)

-- obtained without trick (P02): needs trick, fraud or device
#guard (commitsMisdemeanor {obtainedPossessionOfLiencedVehicle := true, obtainedByTrickFraudOrDevice := false} == false)

-- trick but no possession obtained (P02): needs obtaining possession
#guard (commitsMisdemeanor {obtainedPossessionOfLiencedVehicle := false, obtainedByTrickFraudOrDevice := true} == false)

-- lien claimant knowingly violates (P03): subdivision (c)
#guard (commitsMisdemeanor {claimsLienOnVehicle := true, knowinglyViolatedChapter := true} == true)

-- lien claimant not knowingly (P03): must be knowing
#guard (commitsMisdemeanor {claimsLienOnVehicle := true, knowinglyViolatedChapter := false} == false)

-- knowing violation by non-claimant only (P03): (c) applies to lien claimants
#guard (commitsMisdemeanor {claimsLienOnVehicle := false, knowinglyViolatedChapter := true} == false)

-- both (b) and (c) (P02 P03): either suffices
#guard (commitsMisdemeanor {obtainedPossessionOfLiencedVehicle := true, obtainedByTrickFraudOrDevice := true, claimsLienOnVehicle := true, knowinglyViolatedChapter := true} == true)

-- default: no misdemeanor (P02 P03): nothing done
#guard (commitsMisdemeanor {} == false)

end CaliforniaLaw.VEH.S22852_5

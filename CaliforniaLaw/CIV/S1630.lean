/-!
# Civil Code § 1630

Status: **passed**

## The law

Stats. 1970, Ch. 1277. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Except as provided in Section 1630.5, a printed contract of bailment providing for the parking or storage of a motor vehicle shall not be binding, either in whole or in part, on the vehicle owner or on the person who leaves the vehicle with another, unless the contract conforms to the following:

**P02** (a) “This contract limits our liability—read it” is printed at the top in capital letters of 10-point type or larger.

**P03** (b) All the provisions of the contract are printed legibly in eight-point type or larger.

**P04** (c) Acceptance of benefits under a contract included within the provisions of this section shall not be construed a waiver of this section, and it shall be unlawful to issue such a contract on condition that provisions of this section are waived.

**P05** A copy of the contract printed in large type, in an area at least 17 by 22 inches, shall be posted in a conspicuous place at each entrance of the parking lot.

**P06** Nothing in this section shall be construed to prohibit the enactment of city ordinances on this subject that are not less restrictive, and such enactments are expressly authorized.
-/

/-!
## Choices made where the text is open

- "An area at least 17 by 22 inches": I accept either orientation (17x22 or 22x17), not a total area of 374 square inches. Please confirm.
- The posting rule is in the paragraph after (c); I treat it as a condition of binding, as the header says. It is unclear whether it is only an unlawful-to-omit duty.
- A contract issued on condition of waiver: I treat it as not conforming, so it cannot bind. The text only says issuing it is unlawful; it does not say outright that the contract is void.
- "Printed legibly" and "conspicuous place" are taken as given yes/no facts; the court decides them.
- "Notice printed at the top" and capital letters are separate facts; "10-point type or larger" is read as at least 10 and "eight-point or larger" as at least 8.
- Posted area with dimensions swapped (22 wide by 17 high): "17 by 22 inches" may or may not fix orientation.
- Posted area with one side under the minimum but total area at least 374 square inches (e.g. 16 by 30): "an area at least 17 by 22" could be read as size of area or as each dimension.
- Contract issued on condition of waiver (P04) but otherwise conforming: P04 makes that unlawful but does not say whether it stops the contract binding.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats a contract issued on condition of waiver as non-conforming, and so not binding. P04 makes such issuance unlawful and lists it among the conformity items. This reading is fair.
- Allowing the posted area to be 22x17 as well as 17x22 is a fair reading of 'at least 17 by 22 inches'.
- coveredByException1630_5 returns true ('may bind'). P01 only defers to 1630.5, which itself prevents theft-liability exemptions when keys are required. This opaque flag makes the outcome depend entirely on how it is set.
- P05 requires the posted copy to be 'printed in large type' and in a 'conspicuous place'; there is no field for large type and conspicuousness is folded into copyPostedAtEveryEntrance.
- City ordinances that are not less restrictive (P06) may impose further requirements; this is not modeled.
-/

namespace CaliforniaLaw.CIV.S1630

/-- Facts about a printed contract of bailment for parking or storage of a motor vehicle (P01-P06). -/
structure Case where
  /-- It is a printed contract of bailment providing for parking or storage of a motor vehicle (P01). -/
  printedParkingBailment : Bool := false
  /-- Section 1630.5 provides otherwise for this contract (P01). -/
  coveredByException1630_5 : Bool := false
  /-- The words "This contract limits our liability—read it" are printed at the top (P02). -/
  noticePrintedAtTop : Bool := false
  /-- That notice is in capital letters (P02). -/
  noticeInCapitals : Bool := false
  /-- Type size of the notice in points (P02). -/
  noticePoints : Nat := 0
  /-- Smallest type size of any contract provision, in points (P03). -/
  smallestProvisionPoints : Nat := 0
  /-- All provisions are printed legibly (P03). -/
  legible : Bool := false
  /-- A copy of the contract in large type is posted conspicuously at each entrance of the parking lot (P05). -/
  copyPostedAtEveryEntrance : Bool := false
  /-- Width in inches of the posted area (P05). -/
  postedWidthInches : Nat := 0
  /-- Height in inches of the posted area (P05). -/
  postedHeightInches : Nat := 0
  /-- The contract was issued on condition that provisions of this section are waived (P04). -/
  issuedOnConditionOfWaiver : Bool := false
  deriving DecidableEq, Repr

/-- True if the contract can be binding (in whole or part) on the owner or the person leaving the vehicle, i.e. it is not barred by this section: not covered by this section, or conforming to P02, P03 and the posting rule of P05 (area at least 17 by 22 inches). Does not cover Section 1630.5 contracts or city ordinances (P06). -/
-- "Except as provided in Section 1630.5, a printed contract of bailment providing for the parking or storage
-- of a motor vehicle shall not be binding ... unless the contract conforms to the following:
-- (a) 'This contract limits our liability—read it' is printed at the top in capital letters of 10-point type or larger.
-- (b) All the provisions of the contract are printed legibly in eight-point type or larger.
-- (c) ... it shall be unlawful to issue such a contract on condition that provisions of this section are waived.
-- A copy of the contract printed in large type, in an area at least 17 by 22 inches, shall be posted in a
-- conspicuous place at each entrance of the parking lot."
-- Readings: the posted area may be turned either way (17x22 or 22x17); a contract issued on condition of
-- waiver is treated as not conforming to (c).
def contractMayBind (c : Case) : Bool :=
  if !c.printedParkingBailment || c.coveredByException1630_5 then true
  else
    c.noticePrintedAtTop && c.noticeInCapitals && decide (10 ≤ c.noticePoints)
    && c.legible && decide (8 ≤ c.smallestProvisionPoints)
    && c.copyPostedAtEveryEntrance
    && ((decide (17 ≤ c.postedWidthInches) && decide (22 ≤ c.postedHeightInches))
        || (decide (22 ≤ c.postedWidthInches) && decide (17 ≤ c.postedHeightInches)))
    && !c.issuedOnConditionOfWaiver

/-- Helper: a fully conforming contract used in tests. -/
def goodContract : Case :=
  { printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true,
    noticePoints := 10, smallestProvisionPoints := 8, legible := true,
    copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22 }

#guard contractMayBind goodContract == true
#guard contractMayBind { goodContract with noticePoints := 9 } == false
#guard contractMayBind { goodContract with smallestProvisionPoints := 7 } == false
#guard contractMayBind { goodContract with postedHeightInches := 21 } == false
#guard contractMayBind { goodContract with postedWidthInches := 16 } == false
#guard contractMayBind { goodContract with postedWidthInches := 22, postedHeightInches := 17 } == true
#guard contractMayBind { goodContract with noticeInCapitals := false } == false
#guard contractMayBind { goodContract with printedParkingBailment := false, noticePoints := 0 } == true
#guard contractMayBind { goodContract with coveredByException1630_5 := true, legible := false } == true
#guard contractMayBind { goodContract with issuedOnConditionOfWaiver := true } == false
#guard contractMayBind { goodContract with copyPostedAtEveryEntrance := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully conforming (P01 P02 P03 P05): all minimums met exactly
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == true)

-- notice 9 point (P02): 10-point or larger
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 9, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == false)

-- notice 11 point (P02): larger than 10 is fine
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 11, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == true)

-- provisions 7 point (P03): eight-point or larger
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 7, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == false)

-- provisions 9 point (P03): over 8
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 9, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == true)

-- notice not in capitals (P02): capital letters required
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := false, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == false)

-- notice not at top (P02): printed at the top required
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := false, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == false)

-- not legible (P03): printed legibly required
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := false, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == false)

-- not posted (P05): posting at each entrance required
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := false, postedWidthInches := 17, postedHeightInches := 22} == false)

-- posted 17 by 21 (P05): below 17 by 22 under any reading
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 21} == false)

-- posted 16 by 22 (P05): below 17 by 22 under any reading
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 16, postedHeightInches := 22} == false)

-- posted 18 by 23 (P05): larger than minimum
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 10, smallestProvisionPoints := 8, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 18, postedHeightInches := 23} == true)

-- not a printed parking bailment (P01): section does not apply
#guard (contractMayBind ({} : Case) == true)

-- 1630.5 exception (P01): except as provided in 1630.5; not barred by this section
#guard (contractMayBind {printedParkingBailment := true, coveredByException1630_5 := true} == true)

-- printed bailment, nothing conforms (P01 P02 P03): does not conform
#guard (contractMayBind {printedParkingBailment := true} == false)

-- two failures together (P02 P03): both type sizes too small
#guard (contractMayBind {printedParkingBailment := true, noticePrintedAtTop := true, noticeInCapitals := true, noticePoints := 9, smallestProvisionPoints := 7, legible := true, copyPostedAtEveryEntrance := true, postedWidthInches := 17, postedHeightInches := 22} == false)

end CaliforniaLaw.CIV.S1630

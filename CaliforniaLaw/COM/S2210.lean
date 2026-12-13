/-!
# Commercial Code § 2210

Status: **passed**

## The law

Stats. 2000, Ch. 1003, Sec. 4 (SB 2002, 1999-00 session). In force from 2001-07-01.

**P01** (1) A party may perform his or her duty through a delegate unless otherwise agreed or unless the other party has a substantial interest in having his or her original promisor perform or control the acts required by the contract.

**P02** No delegation of performance relieves the party delegating of any duty to perform or any liability for breach.

**P03** (2) Except as otherwise provided in Section 9406, unless otherwise agreed, all rights of either seller or buyer can be assigned except where the assignment would materially change the duty of the other party, or increase materially the burden or risk imposed on him or her by his or her contract, or impair materially his or her chance of obtaining return performance.

**P04** A right to damages for breach of the whole contract or a right arising out of the assignor’s due performance of his or her entire obligation can be assigned despite agreement otherwise.

**P05** (3) The creation, attachment,
perfection, or enforcement of a security interest in the seller’s interest under a contract is not a transfer that materially changes the duty of, or increases materially the burden or risk imposed on, the buyer or impairs materially the buyer’s chance of obtaining return performance within the purview of subdivision (2) unless, and then only to the extent that, enforcement actually results in a delegation of material performance of the seller.

**P06** Even in that event, the creation, attachment, perfection, and enforcement of the security interest remain effective, but (A) the seller is liable to the buyer for damages caused by the delegation to the extent that the damages could not reasonably be prevented by the buyer, and (B) a court having jurisdiction may grant other appropriate relief, including cancellation of the contract for sale or an injunction against enforcement of the security interest or consummation of the enforcement.

**P07** (4) Unless the circumstances indicate the contrary,
a prohibition of assignment of “the contract” is to be construed as barring only the delegation to the assignee of the assignor’s performance.

**P08** (5) An assignment of “the contract” or of “all my rights under the contract” or an assignment in similar general terms is an assignment of rights and, unless the language or the circumstances (as in an assignment for security) indicate the contrary, it is a delegation of performance of the duties of the assignor, and its acceptance by the assignee constitutes a promise by him or her to perform those duties.

**P09** This promise is enforceable by either the assignor or the other party to the original contract.

**P10** (6) The other party may treat any assignment which delegates performance as creating reasonable grounds for insecurity and may, without prejudice to his or her rights against the assignor, demand assurances from the assignee (Section 2609).
-/

/-!
## Choices made where the text is open

- Subdivision (2): "Except as otherwise provided in Section 9406" opens the whole subdivision. I took it to cover the damages-right sentence (P04) too, so `none` is returned whenever 9406 governs. Please confirm.
- P04 "can be assigned despite agreement otherwise": I let this override the material-harm exceptions as well as the no-assignment agreement. The text names only the agreement. Please confirm.
- P07: where a prohibition of assignment of "the contract" bars only delegation, I let the rights be assigned subject to the P03 material-harm test.
- P05: when a security interest's enforcement does delegate material performance, I apply the ordinary P03 material-harm facts. The text does not say that the delegation alone counts as material harm.
- P08: the delegation result ignores the P07 prohibition and the P01 limits on delegation. The header gives no fact linking them.
- Whether a prohibition of assignment of "the contract" (P07, construed as barring delegation) makes canDelegate false as an agreement "otherwise" under P01.
- Whether a right to damages for breach of the whole contract (P04) is assignable when the assignment would also materially change the other party's duty, burden or return performance; P04 only overrides contrary agreement.
- Whether a security interest whose enforcement actually results in delegation of material performance is "assignable" (P05 says it then counts as a material change, but P06 says it remains effective).
- Whether P04 applies when Section 9406 governs.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says the listed rights 'can be assigned despite agreement otherwise'. The code also lets P04 override the P03 material-change exceptions, but the text speaks only to contrary agreement.
- the code checks Section 9406 before P04 and returns none even for P04 rights. P04 has no 9406 carve-out of its own, but P03's 9406 proviso can be read to cover the whole subdivision.
- P04 (a damages right, or a right after full performance, is assignable 'despite agreement otherwise') is read as overriding only an agreement, not the P03 material-harm exception. That is a fair reading of the text.
- a security interest in the seller's interest is always treated as assignable, even when enforcement results in delegation of material performance. P06 says it 'remain[s] effective', which supports this. The P06 damages and court relief are not modelled.
- an agreed prohibition on assigning 'the contract' is treated as also barring delegation, whatever the circumstances (P07). This is fair, since a broader prohibition still includes delegation.
- P02 (the delegator is not relieved), P09 (who can enforce the assignee's promise) and P10 (reasonable grounds for insecurity and demanding assurances) are not modelled.
-/

namespace CaliforniaLaw.COM.S2210

/-- Facts about a delegation or assignment under a contract for sale (COM 2210). -/
structure Case where
  /-- True if the parties agreed that performance may not be delegated (P01). -/
  agreedNoDelegation : Bool := false
  /-- True if the other party has a substantial interest in having the original promisor perform or control the acts required (P01). -/
  otherPartyHasSubstantialInterestInOriginalPromisor : Bool := false
  /-- True if Section 9406 provides otherwise for the right being assigned (P03). -/
  section9406Governs : Bool := false
  /-- True if the parties agreed that rights may not be assigned (P03, P04, P07). -/
  agreedNoAssignment : Bool := false
  /-- True if the agreement's prohibition is worded as a prohibition of assignment of "the contract" (P07). -/
  prohibitionWordedAsAssignmentOfTheContract : Bool := false
  /-- True if the circumstances indicate that the prohibition of assignment of "the contract" is meant to bar more than delegation (P07). -/
  circumstancesIndicateBroaderProhibition : Bool := false
  /-- True if the assignment would materially change the other party's duty (P03). -/
  materiallyChangesOtherPartyDuty : Bool := false
  /-- True if the assignment would materially increase the burden or risk imposed on the other party by the contract (P03). -/
  materiallyIncreasesBurdenOrRisk : Bool := false
  /-- True if the assignment would materially impair the other party's chance of obtaining return performance (P03). -/
  materiallyImpairsReturnPerformance : Bool := false
  /-- True if the right assigned is a right to damages for breach of the whole contract, or a right arising out of the assignor's due performance of the entire obligation (P04). -/
  rightIsDamagesForWholeBreachOrAfterFullPerformance : Bool := false
  /-- True if the transfer is the creation, attachment, perfection or enforcement of a security interest in the seller's interest (P05). -/
  isSecurityInterestInSellersInterest : Bool := false
  /-- True if enforcement of that security interest actually results in a delegation of material performance of the seller (P05). -/
  enforcementResultsInDelegationOfMaterialPerformance : Bool := false
  /-- True if the assignment is made in general terms, such as of "the contract" or of "all my rights under the contract" (P08). -/
  assignmentInGeneralTerms : Bool := false
  /-- True if the language or circumstances (for example an assignment for security) indicate that the general assignment is not also a delegation (P08). -/
  languageOrCircumstancesIndicateNoDelegation : Bool := false
  deriving DecidableEq, Repr

/-- True if the party may perform its duty through a delegate (P01). It does NOT say the delegating party is relieved: it never is (P02). -/
/- "A party may perform his or her duty through a delegate unless otherwise agreed or unless the other party has a substantial interest in having his or her original promisor perform or control the acts required by the contract."
   Either exception blocks delegation. Also, "a prohibition of assignment of "the contract" is to be construed as barring only the delegation to the assignee of the assignor's performance": such an agreed prohibition is an agreement otherwise, so delegation is barred. -/
def canDelegate (c : Case) : Bool :=
  !c.agreedNoDelegation && !c.otherPartyHasSubstantialInterestInOriginalPromisor
    && !(c.agreedNoAssignment && c.prohibitionWordedAsAssignmentOfTheContract)

/- "a prohibition of assignment of "the contract" is to be construed as barring only the delegation to the assignee of the assignor's performance" unless the circumstances indicate the contrary.
   So an agreed ban on assigning rights counts only if it is not such a "the contract" ban, or the circumstances show it is broader. -/
def effectiveNoAssignment (c : Case) : Bool :=
  c.agreedNoAssignment
    && !(c.prohibitionWordedAsAssignmentOfTheContract && !c.circumstancesIndicateBroaderProhibition)

/- "except where the assignment would materially change the duty of the other party, or increase materially the burden or risk imposed on him or her by his or her contract, or impair materially his or her chance of obtaining return performance."
   "The creation, attachment, perfection, or enforcement of a security interest in the seller's interest under a contract is not a transfer that materially changes the duty of, or increases materially the burden or risk imposed on, the buyer or impairs materially the buyer's chance of obtaining return performance ... unless ... enforcement actually results in a delegation of material performance of the seller."
   "Even in that event, the creation, attachment, perfection, and enforcement of the security interest remain effective, but (A) the seller is liable to the buyer for damages ... and (B) a court ... may grant other appropriate relief"
   Any one of the three material effects is enough. A security interest never fails for material harm: without delegation it is exempt (P05), and with delegation it stays effective and the buyer's remedy is damages or court relief (P06). -/
def materialHarm (c : Case) : Bool :=
  if c.isSecurityInterestInSellersInterest then false
  else c.materiallyChangesOtherPartyDuty || c.materiallyIncreasesBurdenOrRisk
    || c.materiallyImpairsReturnPerformance

/-- Whether the right can be assigned (P03-P07). `some true` means it can, `some false` means it cannot, `none` means Section 9406 governs and this section does not decide. It does NOT cover the effect of a security interest remaining effective or the damages and relief in P06. -/
/- "Except as otherwise provided in Section 9406, unless otherwise agreed, all rights of either seller or buyer can be assigned except where the assignment would materially change ..."
   "A right to damages for breach of the whole contract or a right arising out of the assignor's due performance of his or her entire obligation can be assigned despite agreement otherwise."
   Reading: the damages right overrides only the agreement, not the material-harm exception (see the open points above). -/
def canAssignRight (c : Case) : Option Bool :=
  if c.section9406Governs then none
  else if effectiveNoAssignment c && !c.rightIsDamagesForWholeBreachOrAfterFullPerformance then some false
  else if materialHarm c then some false
  else some true

/-- True if the assignment is also a delegation of performance of the assignor's duties, with the assignee's acceptance being a promise to perform them (P08, P09). It does NOT cover the other party's right to demand assurances (P10). -/
/- "An assignment of "the contract" or of "all my rights under the contract" or an assignment in similar general terms is an assignment of rights and, unless the language or the circumstances (as in an assignment for security) indicate the contrary, it is a delegation of performance of the duties of the assignor, and its acceptance by the assignee constitutes a promise by him or her to perform those duties." -/
def assignmentAlsoDelegatesDuties (c : Case) : Bool :=
  c.assignmentInGeneralTerms && !c.languageOrCircumstancesIndicateNoDelegation

#guard canDelegate {} == true
#guard canDelegate { agreedNoDelegation := true } == false
#guard canDelegate { otherPartyHasSubstantialInterestInOriginalPromisor := true } == false
#guard canDelegate { agreedNoDelegation := true, otherPartyHasSubstantialInterestInOriginalPromisor := true } == false
#guard canAssignRight {} == some true
#guard canAssignRight { section9406Governs := true } == none
#guard canAssignRight { agreedNoAssignment := true } == some false
#guard canAssignRight { agreedNoAssignment := true, rightIsDamagesForWholeBreachOrAfterFullPerformance := true } == some true
#guard canAssignRight { agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true } == some true
#guard canAssignRight { agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true, circumstancesIndicateBroaderProhibition := true } == some false
#guard canAssignRight { materiallyChangesOtherPartyDuty := true } == some false
#guard canAssignRight { materiallyIncreasesBurdenOrRisk := true } == some false
#guard canAssignRight { materiallyImpairsReturnPerformance := true } == some false
#guard canAssignRight { materiallyChangesOtherPartyDuty := true, isSecurityInterestInSellersInterest := true } == some true
#guard canAssignRight { materiallyChangesOtherPartyDuty := true, isSecurityInterestInSellersInterest := true, enforcementResultsInDelegationOfMaterialPerformance := true } == some true
#guard canAssignRight { materiallyImpairsReturnPerformance := true, isSecurityInterestInSellersInterest := true, enforcementResultsInDelegationOfMaterialPerformance := true } == some true
#guard canDelegate { agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true } == false
#guard canDelegate { agreedNoAssignment := true } == true
#guard canDelegate { prohibitionWordedAsAssignmentOfTheContract := true } == true
#guard assignmentAlsoDelegatesDuties {} == false
#guard assignmentAlsoDelegatesDuties { assignmentInGeneralTerms := true } == true
#guard assignmentAlsoDelegatesDuties { assignmentInGeneralTerms := true, languageOrCircumstancesIndicateNoDelegation := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- delegation, nothing against (P01): a party may perform through a delegate
#guard (canDelegate {} == true)

-- agreed no delegation (P01): unless otherwise agreed
#guard (canDelegate {agreedNoDelegation := true} == false)

-- other party substantial interest (P01): substantial interest in original promisor performing
#guard (canDelegate {otherPartyHasSubstantialInterestInOriginalPromisor := true} == false)

-- assignment, nothing against (P03): all rights can be assigned
#guard (canAssignRight {} == some true)

-- Section 9406 governs (P03): except as otherwise provided in Section 9406
#guard (canAssignRight {section9406Governs := true} == (none : Option Bool))

-- materially changes duty (P03): assignment would materially change other party's duty
#guard (canAssignRight {materiallyChangesOtherPartyDuty := true} == some false)

-- materially increases burden (P03): increase materially burden or risk
#guard (canAssignRight {materiallyIncreasesBurdenOrRisk := true} == some false)

-- materially impairs return performance (P03): impair materially chance of return performance
#guard (canAssignRight {materiallyImpairsReturnPerformance := true} == some false)

-- agreed no assignment (P03): unless otherwise agreed
#guard (canAssignRight {agreedNoAssignment := true} == some false)

-- agreed no assignment, damages for whole breach (P04): can be assigned despite agreement otherwise
#guard (canAssignRight {agreedNoAssignment := true, rightIsDamagesForWholeBreachOrAfterFullPerformance := true} == some true)

-- prohibition of 'the contract' (P07): construed as barring only delegation of performance
#guard (canAssignRight {agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true} == some true)

-- prohibition of 'the contract', circumstances broader (P07): circumstances indicate the contrary
#guard (canAssignRight {agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true, circumstancesIndicateBroaderProhibition := true} == some false)

-- broader prohibition but damages right (P04 P07): damages right assignable despite agreement otherwise
#guard (canAssignRight {agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true, circumstancesIndicateBroaderProhibition := true, rightIsDamagesForWholeBreachOrAfterFullPerformance := true} == some true)

-- security interest, no delegation on enforcement (P05): security interest is not a transfer that materially increases burden unless enforcement delegates material performance
#guard (canAssignRight {isSecurityInterestInSellersInterest := true, materiallyIncreasesBurdenOrRisk := true} == some true)

-- general assignment (P08): general assignment is a delegation of performance
#guard (assignmentAlsoDelegatesDuties {assignmentInGeneralTerms := true} == true)

-- general assignment, circumstances indicate otherwise (P08): e.g. assignment for security
#guard (assignmentAlsoDelegatesDuties {assignmentInGeneralTerms := true, languageOrCircumstancesIndicateNoDelegation := true} == false)

-- not general terms (P08): rule covers assignments in general terms
#guard (assignmentAlsoDelegatesDuties {} == false)

-- audit 1 case 0 (whole section): The parties agreed not to assign "the contract", and nothing suggests a broader meaning, so P07 reads that agreement as a bar on delegation. That is an 'unless otherwise agreed' under P01, so the party cannot perform through a delegate.
#guard (canDelegate { agreedNoAssignment := true, prohibitionWordedAsAssignmentOfTheContract := true } == false)

-- audit 1 case 1 (whole section): Enforcement does result in delegating the seller's material performance, so P05's protection is lost. But P06 says that even then the security interest stays effective, and the buyer's remedy is damages or court relief rather than invalidity. So the right can be assigned.
#guard (canAssignRight { materiallyImpairsReturnPerformance := true, isSecurityInterestInSellersInterest := true, enforcementResultsInDelegationOfMaterialPerformance := true } == some true)

end CaliforniaLaw.COM.S2210

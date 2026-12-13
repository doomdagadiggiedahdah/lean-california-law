/-!
# Civil Code § 1689.15

Status: **passed**

## The law

Stats. 2005, Ch. 385, Sec. 13 (AB 316, 2005-06 session). In force from 2006-01-01.

**P01** Notwithstanding any other provision of law, a contractor who is duly licensed pursuant to Chapter 9 (commencing with Section 7000) of Division 3 of the Business and Professions Code may commence work on a service and repair project as soon as the buyer receives a signed and dated copy of a service and repair contract that meets all of the contract requirements specified in Section 7159.10 of the Business and Professions Code.

**P02** The buyer retains any right of cancellation applicable to home solicitations under Sections 1689.5 to 1689.14, inclusive, until such
time as the buyer receives a signed and dated copy of a service and repair contract that meets all of the contract requirements specified in Section 7159.10 of the Business and Professions Code and the licensee in fact commences that project, at which time any cancellation rights provided in Sections 1689.5 to 1689.14, inclusive, are extinguished by operation of law.
-/

/-!
## Choices made where the text is open

- P01 says the contractor "may commence work as soon as" the buyer receives a conforming copy. It is read as the only condition (if and only if), though other laws may still limit starting work.
- P02 says "the licensee in fact commences"; the header gives `licensed` only for P01, so extinguishment does not test `licensed`. A person should confirm that an unlicensed contractor starting work does not extinguish the right.
- P02 extinguishment is read as needing the service and repair contract to be conforming and received, and work started; a person should confirm the project must also be a service and repair project.
- Whether "signed and dated" must be by the buyer, the contractor, or both is left to the header's single yes/no field.
- Whether the cancellation right is extinguished when the contractor who commences work is not duly licensed (P02 says "the licensee"); and whether P01 applies to a project that is not a service and repair project.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'until such time as' both events occur; the code treats the order of receipt and commencement as irrelevant (work started before the copy was received, followed later by receipt, counts as extinguished once both are true). That is a fair reading.
- P02 says rights are extinguished when 'the licensee' commences; the code also requires licensed && isServiceAndRepair for extinguishment. Reading 'the licensee' as the duly licensed contractor of P01 is fair.
- The facts have no order of events. If work commenced before the compliant copy was received and the copy arrived later, both conditions eventually hold; the Bool facts cannot tell when extinguishment happened.
-/

namespace CaliforniaLaw.CIV.S1689_15

/-- Facts about a service and repair project (CIV 1689.15). -/
structure Case where
  /-- The contractor is duly licensed under Chapter 9 (Section 7000 ff.) of Division 3 of the Business and Professions Code (P01). -/
  licensed : Bool := false
  /-- The project is a service and repair project (P01, P02). -/
  isServiceAndRepair : Bool := true
  /-- The buyer has received a copy of the service and repair contract that is both signed and dated (P01, P02). -/
  buyerReceivedSignedDatedCopy : Bool := false
  /-- That contract meets all the contract requirements of Business and Professions Code Section 7159.10 (P01, P02). One yes/no, decided under that other section. -/
  meetsSection7159_10 : Bool := false
  /-- The project is subject to home-solicitation cancellation rights under Sections 1689.5 to 1689.14 (P02). -/
  homeSolicitationCancellationApplies : Bool := true
  /-- The licensee has in fact commenced work on the project (P02). -/
  workCommenced : Bool := false
  deriving DecidableEq, Repr

/-- True if the contractor may lawfully commence work on the project now (P01). Does NOT cover other legal limits on starting work. -/
-- "Notwithstanding any other provision of law, a contractor who is duly licensed ... may
-- commence work on a service and repair project as soon as the buyer receives a signed and dated
-- copy of a service and repair contract that meets all of the contract requirements specified in
-- Section 7159.10 ..."
def mayCommenceWork (c : Case) : Bool :=
  c.licensed && c.isServiceAndRepair && c.buyerReceivedSignedDatedCopy && c.meetsSection7159_10

/-- True if the buyer still holds the home-solicitation right of cancellation under Sections 1689.5 to 1689.14 (P02). It is false if no such right applied at the start, or if it was extinguished. Does NOT say whether the cancellation period has otherwise run. -/
-- "The buyer retains any right of cancellation applicable to home solicitations ... until such
-- time as the buyer receives a signed and dated copy of a service and repair contract that meets
-- all of the contract requirements specified in Section 7159.10 ... and the licensee in fact
-- commences that project, at which time any cancellation rights ... are extinguished by
-- operation of law."
-- Reading: both events are needed (receipt of a conforming copy AND commencement), and the
-- extinguishing is by a licensee on a service and repair project, i.e. mayCommenceWork holds.
def buyerRetainsCancellationRight (c : Case) : Bool :=
  c.homeSolicitationCancellationApplies && !(mayCommenceWork c && c.workCommenced)

#guard mayCommenceWork { licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true } = true
#guard mayCommenceWork { licensed := false, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true } = false
#guard mayCommenceWork { licensed := true, buyerReceivedSignedDatedCopy := false, meetsSection7159_10 := true } = false
#guard mayCommenceWork { licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := false } = false
#guard mayCommenceWork { licensed := true, isServiceAndRepair := false, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true } = false
#guard buyerRetainsCancellationRight { licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := true } = false
#guard buyerRetainsCancellationRight { licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := false } = true
#guard buyerRetainsCancellationRight { licensed := true, buyerReceivedSignedDatedCopy := false, meetsSection7159_10 := true, workCommenced := true } = true
#guard buyerRetainsCancellationRight { licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := false, workCommenced := true } = true
#guard buyerRetainsCancellationRight { licensed := false, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := true } = true
#guard buyerRetainsCancellationRight { homeSolicitationCancellationApplies := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, may commence (P01): licensed contractor, buyer has signed dated copy meeting 7159.10
#guard (mayCommenceWork {licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true} == true)

-- no signed dated copy received (P01): may commence only as soon as buyer receives the copy
#guard (mayCommenceWork {licensed := true, buyerReceivedSignedDatedCopy := false, meetsSection7159_10 := true} == false)

-- contract fails 7159.10 (P01): contract must meet all requirements of 7159.10
#guard (mayCommenceWork {licensed := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := false} == false)

-- unlicensed contractor (P01): permission is only for a duly licensed contractor
#guard (mayCommenceWork {licensed := false, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true} == false)

-- nothing met (P01): no condition of P01 met
#guard (mayCommenceWork {} == false)

-- right retained, nothing done (P02): buyer retains right until copy received and work commenced
#guard (buyerRetainsCancellationRight {homeSolicitationCancellationApplies := true} == true)

-- all three events, extinguished (P02): copy received, meets 7159.10, work commenced: rights extinguished
#guard (buyerRetainsCancellationRight {licensed := true, homeSolicitationCancellationApplies := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := true} == false)

-- copy received but work not commenced (P02): both receipt and commencement are needed
#guard (buyerRetainsCancellationRight {licensed := true, homeSolicitationCancellationApplies := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := false} == true)

-- work commenced without copy (P02): buyer has not received the copy
#guard (buyerRetainsCancellationRight {licensed := true, homeSolicitationCancellationApplies := true, buyerReceivedSignedDatedCopy := false, meetsSection7159_10 := true, workCommenced := true} == true)

-- work commenced, contract fails 7159.10 (P02): copy must meet all 7159.10 requirements
#guard (buyerRetainsCancellationRight {licensed := true, homeSolicitationCancellationApplies := true, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := false, workCommenced := true} == true)

-- no home solicitation right ever (P02): only applicable rights are retained
#guard (buyerRetainsCancellationRight {homeSolicitationCancellationApplies := false} == false)

-- no home solicitation right, all events (P02): no right applied at start
#guard (buyerRetainsCancellationRight {licensed := true, homeSolicitationCancellationApplies := false, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := true} == false)

-- audit 1 case 0 (whole section): Extinguishment requires that a licensee commence the project, and P01's permission to start work covers only a duly licensed contractor. Here the contractor is unlicensed, so the condition is not met and the buyer keeps the cancellation right. The other side would read 'licensee' as loose shorthand for whoever did the work, but the text uses the word 'licensee' on purpose and ties it to the licensed contractor in P01.
#guard (buyerRetainsCancellationRight { licensed := false, buyerReceivedSignedDatedCopy := true, meetsSection7159_10 := true, workCommenced := true } == true)

end CaliforniaLaw.CIV.S1689_15

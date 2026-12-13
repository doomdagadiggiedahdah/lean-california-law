/-!
# Civil Code § 1670.11

Status: **passed**

## The law

Stats. 2019, Ch. 497, Sec. 25 (AB 991, 2019-20 session). In force from 2020-01-01.

**P01** Notwithstanding any other law, a provision in a contract or settlement agreement entered into on or after January 1, 2019, that waives a party’s right to testify in an administrative, legislative, or judicial proceeding concerning alleged criminal conduct or alleged sexual harassment on the part of the other party to the contract or settlement agreement, or on the part of the agents or employees of the other party, when the party has been required or requested to attend the proceeding pursuant to a court order, subpoena, or written request from an administrative agency or the Legislature, is void and unenforceable.
-/

/-!
## Points a checker marked as unclear or missing

- concernsCriminalOrSexualHarassment merges two conditions: the subject matter (alleged criminal conduct or sexual harassment) and whose conduct it is (the other party, its agents or its employees). A proceeding about the waiving party's own conduct, or a stranger's, would be outside P01 only if the user reads the field description closely. The model doesn't get it wrong, but it can't express the difference.
- the model has no field for the proceeding type (administrative, legislative or judicial). waivesRightToTestify assumes it.
-/

namespace CaliforniaLaw.CIV.S1670_11

/-- Facts about a contract or settlement agreement provision. -/
structure Case where
  /-- The provision is in a contract or settlement agreement entered into on or after January 1, 2019. Source: P01. -/
  enteredOnOrAfter2019 : Bool := false
  /-- The provision waives a party's right to testify in an administrative, legislative, or judicial proceeding. Source: P01. -/
  waivesRightToTestify : Bool := false
  /-- The proceeding concerns alleged criminal conduct or alleged sexual harassment by the other party or its agents or employees. Source: P01. -/
  concernsCriminalOrSexualHarassment : Bool := false
  /-- The party was required or requested to attend the proceeding by court order, subpoena, or written request from an administrative agency or the Legislature. Source: P01. -/
  attendanceRequiredOrRequested : Bool := false
  deriving DecidableEq, Repr

/- P01: "a provision in a contract or settlement agreement entered into on or after January 1, 2019, that waives a party's right to testify ... concerning alleged criminal conduct or alleged sexual harassment ..., when the party has been required or requested to attend the proceeding pursuant to a court order, subpoena, or written request ..., is void and unenforceable."
   All four conditions must hold. -/
/-- True if the provision is void and unenforceable under this section. False means this section does not void it (other law may). -/
def provisionVoid (c : Case) : Bool :=
  c.enteredOnOrAfter2019 && c.waivesRightToTestify && c.concernsCriminalOrSexualHarassment && c.attendanceRequiredOrRequested

#guard provisionVoid { enteredOnOrAfter2019 := true, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := true } == true
#guard provisionVoid { waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := true } == false
#guard provisionVoid { enteredOnOrAfter2019 := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := true } == false
#guard provisionVoid { enteredOnOrAfter2019 := true, waivesRightToTestify := true, attendanceRequiredOrRequested := true } == false
#guard provisionVoid { enteredOnOrAfter2019 := true, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true } == false
#guard provisionVoid {} == false
#guard provisionVoid { enteredOnOrAfter2019 := true } == false
#guard provisionVoid { waivesRightToTestify := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): post-2019 waiver of testimony on alleged crime/harassment when required to attend is void
#guard (provisionVoid {enteredOnOrAfter2019 := true, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := true} == true)

-- entered before 2019 (P01): only contracts entered on or after Jan 1 2019
#guard (provisionVoid {enteredOnOrAfter2019 := false, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := true} == false)

-- no waiver of testimony (P01): provision must waive the right to testify
#guard (provisionVoid {enteredOnOrAfter2019 := true, waivesRightToTestify := false, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := true} == false)

-- not criminal or harassment (P01): proceeding must concern alleged criminal conduct or sexual harassment
#guard (provisionVoid {enteredOnOrAfter2019 := true, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := false, attendanceRequiredOrRequested := true} == false)

-- attendance not required or requested (P01): voidness applies only when required/requested by order, subpoena or written request
#guard (provisionVoid {enteredOnOrAfter2019 := true, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := false} == false)

-- nothing (P01): no element met
#guard (provisionVoid {} == false)

-- only date (P01): missing other elements
#guard (provisionVoid {enteredOnOrAfter2019 := true} == false)

-- only waiver (P01): missing other elements
#guard (provisionVoid {waivesRightToTestify := true} == false)

-- only subject matter (P01): missing other elements
#guard (provisionVoid {concernsCriminalOrSexualHarassment := true} == false)

-- only attendance (P01): missing other elements
#guard (provisionVoid {attendanceRequiredOrRequested := true} == false)

-- old contract and no subpoena (P01): two elements missing
#guard (provisionVoid {enteredOnOrAfter2019 := false, waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true, attendanceRequiredOrRequested := false} == false)

-- waiver and harassment but no date or attendance (P01): two elements missing
#guard (provisionVoid {waivesRightToTestify := true, concernsCriminalOrSexualHarassment := true} == false)

end CaliforniaLaw.CIV.S1670_11

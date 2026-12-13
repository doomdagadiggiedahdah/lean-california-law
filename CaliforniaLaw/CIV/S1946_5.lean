/-!
# Civil Code § 1946.5

Status: **passed**

## The law

Stats. 1986, Ch. 1010, Sec. 1. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** (a) The hiring of a room by a lodger on a periodic basis within a dwelling unit occupied by the owner may be terminated by either party giving written notice to the other of his or her intention to terminate the hiring, at least as long before the expiration of the term of the hiring as specified in Section 1946.

**P02** The notice shall be given in a manner prescribed in Section 1162 of the Code of Civil Procedure or by certified or registered mail, restricted delivery, to the other party, with a return receipt requested.

**P03** (b) Upon
expiration of the notice period provided in the notice of termination given pursuant to subdivision (a), any right of the lodger to remain in the dwelling unit or any part thereof is terminated by operation of law.

**P04** The lodger’s removal from the premises may thereafter be effected pursuant to the provisions of Section 602.3 of the Penal Code or other applicable provisions of law.

**P05** (c) As used in this section, “lodger” means a person contracting with the owner of a dwelling unit for a room or room and board within the dwelling unit personally occupied by the owner, where the owner retains a right of access to all areas of the dwelling unit occupied by the lodger and has overall control of the dwelling unit.

**P06** (d) This section applies only to owner-occupied dwellings where a single lodger resides.

**P07** Nothing in this section shall be construed to determine or affect in any way the rights of
persons residing as lodgers in an owner-occupied dwelling where more than one lodger resides.
-/

/-!
## Choices made where the text is open

- "Where a single lodger resides": I read this as exactly one lodger (lodgerCount = 1). A count of 0 gives false.
- Whether the notice period has already expired (P03) is not in the header, so the result says the termination is valid once the period runs out.
- Only the amount of notice and the manner of service are checked. When the notice must be given relative to the rent period is left to Section 1946, via the header field.
- lodgerCount = 0: the facts contradict each other (there is a lodger being terminated, but zero lodgers reside), and the section doesn't settle it.
-/

/-!
## Points a checker marked as unclear or missing

- P02 mail service is one combined Bool (certified or registered, restricted delivery, return receipt requested). That is fine as long as the field is set only when every element is present.
- lodgerCount = 0 returns false. P06 requires a single lodger to reside, so this is consistent.
- P03 says the lodger's right ends when the notice period expires. The facts have no field for whether that period has passed, so lodgerTerminatedByNotice really means 'a valid termination notice was given' and not 'the right has already ended'.
-/

namespace CaliforniaLaw.CIV.S1946_5

/-- Facts about a lodger's hiring and a notice of termination (CIV 1946.5). -/
structure Case where
  /-- P01: the room is hired on a periodic basis. -/
  periodicHiring : Bool := false
  /-- P05: the lodger contracts with the owner for a room or room and board within a dwelling unit personally occupied by the owner. -/
  ownerPersonallyOccupiesUnit : Bool := false
  /-- P05: the owner retains a right of access to all areas occupied by the lodger. -/
  ownerRetainsAccess : Bool := false
  /-- P05: the owner has overall control of the dwelling unit. -/
  ownerHasOverallControl : Bool := false
  /-- P06, P07: number of lodgers residing in the dwelling unit. -/
  lodgerCount : Nat := 1
  /-- P01: the notice was in writing. -/
  noticeInWriting : Bool := false
  /-- P01: days of notice actually given before the end of the term of the hiring. -/
  noticeDaysGiven : Nat := 0
  /-- P01: days of notice required by Section 1946 for this hiring (looked up from that section, not in this one). -/
  noticeDaysRequiredBySection1946 : Nat := 0
  /-- P02: the notice was given in a manner prescribed in CCP 1162. -/
  servedPerCCP1162 : Bool := false
  /-- P02: the notice was sent by certified or registered mail, restricted delivery, return receipt requested. -/
  servedByCertifiedMailRestrictedDeliveryReturnReceipt : Bool := false
  deriving DecidableEq, Repr

-- P05: "'lodger' means a person contracting with the owner of a dwelling unit for a room or room and board within
-- the dwelling unit personally occupied by the owner, where the owner retains a right of access to all areas of
-- the dwelling unit occupied by the lodger and has overall control of the dwelling unit."
def isLodgerRelationship (c : Case) : Bool :=
  c.ownerPersonallyOccupiesUnit && c.ownerRetainsAccess && c.ownerHasOverallControl

-- P06: "This section applies only to owner-occupied dwellings where a single lodger resides."
-- P07: multi-lodger dwellings are not affected by this section.
def singleLodger (c : Case) : Bool := decide (c.lodgerCount = 1)

-- P01: "written notice ... at least as long before the expiration of the term of the hiring as specified in Section 1946."
def noticeLongEnough (c : Case) : Bool :=
  c.noticeInWriting && decide (c.noticeDaysGiven ≥ c.noticeDaysRequiredBySection1946)

-- P02: "in a manner prescribed in Section 1162 of the Code of Civil Procedure or by certified or registered mail,
-- restricted delivery, ... with a return receipt requested."
def properlyServed (c : Case) : Bool :=
  c.servedPerCCP1162 || c.servedByCertifiedMailRestrictedDeliveryReturnReceipt

-- P03: on expiry of the notice period "any right of the lodger to remain ... is terminated by operation of law."
def lodgerTerminatedByNotice (c : Case) : Bool :=
  c.periodicHiring && isLodgerRelationship c && singleLodger c && noticeLongEnough c && properlyServed c

#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == true
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, noticeInWriting := true, noticeDaysGiven := 29, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, noticeInWriting := true, noticeDaysGiven := 31, noticeDaysRequiredBySection1946 := 30, servedByCertifiedMailRestrictedDeliveryReturnReceipt := true } == true
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30 } == false
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, noticeInWriting := false, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 2, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 0, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false
#guard lodgerTerminatedByNotice { periodicHiring := false, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := false, ownerHasOverallControl := true, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false
#guard lodgerTerminatedByNotice { periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := false, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, notice exactly as required (P01 P02 P03 P05 P06): at least as long as 1946 requires: 30 = 30
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == true)

-- notice one day short (P01): 29 < 30
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 29, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- notice one day longer (P01): 31 >= 30
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 31, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == true)

-- 7-day requirement, 7 days given (P01): meets the 1946 period; certified mail service is allowed
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 7, noticeDaysRequiredBySection1946 := 7, servedByCertifiedMailRestrictedDeliveryReturnReceipt := true} : Case) == true)

-- two lodgers (P06 P07): section applies only where a single lodger resides
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 2, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- notice not in writing (P01): written notice required
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := false, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- improper service (P02): neither CCP 1162 nor certified/registered mail
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30} : Case) == false)

-- certified mail only (P02): either method of service is enough
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedByCertifiedMailRestrictedDeliveryReturnReceipt := true} : Case) == true)

-- both service methods (P02): proper service
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true, servedByCertifiedMailRestrictedDeliveryReturnReceipt := true} : Case) == true)

-- not periodic (P01): applies to hiring on a periodic basis
#guard (lodgerTerminatedByNotice ({periodicHiring := false, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- owner not living there (P01 P05): unit must be personally occupied by owner
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := false, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- owner lacks access (P05): not a lodger as defined
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := false, ownerHasOverallControl := true, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- owner lacks overall control (P05): not a lodger as defined
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := false, lodgerCount := 1, noticeInWriting := true, noticeDaysGiven := 30, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- three lodgers, short notice (P06 P07): more than one lodger and notice short
#guard (lodgerTerminatedByNotice ({periodicHiring := true, ownerPersonallyOccupiesUnit := true, ownerRetainsAccess := true, ownerHasOverallControl := true, lodgerCount := 3, noticeInWriting := true, noticeDaysGiven := 10, noticeDaysRequiredBySection1946 := 30, servedPerCCP1162 := true} : Case) == false)

-- all default (P01): no written notice, no service, not periodic
#guard (lodgerTerminatedByNotice ({} : Case) == false)

end CaliforniaLaw.CIV.S1946_5

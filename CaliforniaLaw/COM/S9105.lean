/-!
# Commercial Code § 9105

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 26 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A purchaser has control of an authoritative electronic copy of a record evidencing chattel paper if a system employed for evidencing the assignment of interests in the chattel paper reliably establishes the
purchaser as the person to which the authoritative electronic copy was assigned.

**P02** (b) A system satisfies subdivision (a) if the record or records evidencing the chattel paper are created, stored, and assigned in such a manner that each of the following conditions is satisfied:

**P03** (1) A single authoritative copy of the record or records exists which is unique, identifiable, and, except as otherwise provided in paragraphs (4), (5), and (6), unalterable.

**P04** (2) The authoritative copy identifies the purchaser as the assignee of the record or records.

**P05** (3) The authoritative copy is communicated to and maintained by the purchaser or its designated
custodian.

**P06** (4) Copies or amendments that add or change an identified assignee of the authoritative copy can be made only with the consent of the purchaser.

**P07** (5) Each copy of the authoritative copy and any copy of a copy is readily identifiable as a copy that is not the authoritative copy.

**P08** (6) Any amendment of the authoritative copy is readily identifiable as authorized or unauthorized.

**P09** (c) A system satisfies subdivision (a), and a purchaser has control of an authoritative electronic copy of a record evidencing chattel paper, if the electronic copy, a record attached to or logically associated with the electronic copy, or a system in which the electronic
copy is recorded satisfies each of the following conditions:

**P10** (1) It enables the purchaser readily to identify each electronic copy as either an authoritative copy or a nonauthoritative copy.

**P11** (2) It enables the purchaser readily to identify itself in any way, including by name, identifying number, cryptographic key, office, or account number, as the assignee of the authoritative electronic copy.

**P12** (3) It gives the purchaser exclusive power, subject to subdivision (d), to do both of the following:

**P13** (A) Prevent others from adding or changing an identified assignee of the authoritative electronic copy.

**P14** (B) Transfer control of the authoritative electronic copy.

**P15** (d) Subject to subdivision (e), a power is exclusive under subparagraphs (A) and (B) of paragraph (3) of subdivision (c) even if either of the following is true:

**P16** (1) The authoritative electronic copy, a record attached to or logically associated with the authoritative electronic copy, or a system in which the authoritative electronic copy is recorded limits the use of the authoritative electronic copy or has a protocol programmed to cause a change, including a transfer or loss of control.

**P17** (2) The power is shared with another person.

**P18** (e) A power of a purchaser is not shared with another person under
paragraph (2) of subdivision (d) and the purchaser’s power is not exclusive if each of the following conditions is satisfied:

**P19** (1) The purchaser can exercise the power only if the power also is exercised by the other person.

**P20** (2) Either of the following is true:

**P21** (A) The other person can exercise the power without exercise of the power by the purchaser.

**P22** (B) The other person is the transferor to the purchaser of an interest in the chattel paper.

**P23** (f) If a purchaser has the powers specified in subparagraphs (A) and (B) of paragraph (3) of subdivision (c), the powers are presumed to be exclusive.

**P24** (g) A purchaser has control of an authoritative electronic copy of a record evidencing chattel paper if another person, other than the transferor to the purchaser of an interest in the chattel paper, satisfies either of the following conditions:

**P25** (1) The other person has control of the authoritative electronic copy and acknowledges that it has control on behalf of the purchaser.

**P26** (2) The other person obtains control of the authoritative electronic copy after having acknowledged that it will obtain control of the electronic copy on behalf of the purchaser.
-/

/-!
## Choices made where the text is open

- (a) "reliably establishes" is a question of fact; taken as the header field systemReliablyEstablishesPurchaser.
- (f) says the powers are "presumed" exclusive; modelled as exclusive unless (e) applies. Who must rebut the presumption, and how, is left to a court.
- (e) is applied whenever its conditions hold, even if powerSharedWithOther is false; (e) says such a power is not shared and not exclusive. Confirm this is the intended reading.
- The header has one set of sharing fields for both powers in (c)(3); the same sharing facts are applied to (A) and (B).
- (g) when the acknowledging person is the transferor: modelled as (g) not applying; the header field acknowledgingPersonIsTransferor covers both (g)(1) and (g)(2).
- (b)(1) "unalterable" except as provided in (b)(4)-(6): taken as one yes/no field.
- (b)(2) and (c)(2) both turn on identifying the purchaser; the header keeps them as separate fields, which are not merged.
- (e) conditions present while powerSharedWithOther is false: (e) speaks of "the other person" with whom a power is shared; whether (e) can apply when the power is not marked shared is unclear; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- Under (f) (P23), the presumption of exclusivity is modelled as 'exclusive unless (e) holds'. The section gives no other rebuttal, so this is a fair reading.
- Subdivision (e) (P18-P22) applies separately to each power in (c)(3): (A) preventing an assignee change and (B) transferring control. The model has one set of (e) facts, so it cannot express a case where the purchaser acts only jointly for one power but alone for the other. Either way the result would be not exclusive, so the outcome only changes if the facts differ in a way the model merges.
- Under (g) (P24-P26), the model has one acknowledgingPersonIsTransferor flag for both the (g)(1) and (g)(2) routes. If different persons meet (g)(1) and (g)(2), and only one of them is the transferor, the model cannot express it.
-/

namespace CaliforniaLaw.COM.S9105

/-- Facts about a purchaser of chattel paper and an authoritative electronic copy of the record evidencing it (COM 9105). -/
structure Case where
  /-- (a) P01: a system used for evidencing assignment of interests in the chattel paper reliably establishes the purchaser as the person to whom the authoritative electronic copy was assigned (general test; a question of fact left open by the section). -/
  systemReliablyEstablishesPurchaser : Bool := false
  /-- (b)(1) P03: a single authoritative copy exists that is unique, identifiable and, except as allowed by (b)(4),(5),(6), unalterable. -/
  singleUniqueUnalterableCopy : Bool := false
  /-- (b)(2) P04: the authoritative copy identifies the purchaser as assignee. -/
  copyIdentifiesPurchaserAsAssignee : Bool := false
  /-- (b)(3) P05: the authoritative copy is communicated to and maintained by the purchaser or its designated custodian. -/
  copyMaintainedByPurchaserOrCustodian : Bool := false
  /-- (b)(4) P06: copies or amendments that add or change an identified assignee can be made only with the purchaser's consent. -/
  assigneeChangesNeedPurchaserConsent : Bool := false
  /-- (b)(5) P07: each copy (and copy of a copy) is readily identifiable as not the authoritative copy. -/
  copiesReadilyIdentifiableAsCopies : Bool := false
  /-- (b)(6) P08: any amendment of the authoritative copy is readily identifiable as authorized or unauthorized. -/
  amendmentsIdentifiableAuthorizedOrNot : Bool := false
  /-- (c)(1) P10: the copy, an attached/associated record, or the recording system enables the purchaser readily to identify each electronic copy as authoritative or nonauthoritative. -/
  canIdentifyAuthoritativeVsNon : Bool := false
  /-- (c)(2) P11: the same means enable the purchaser readily to identify itself (by name, number, key, office, account number, etc.) as assignee of the authoritative copy. -/
  canIdentifySelfAsAssignee : Bool := false
  /-- (c)(3)(A) P13: the purchaser has power to prevent others from adding or changing an identified assignee. -/
  hasPowerToPreventAssigneeChange : Bool := false
  /-- (c)(3)(B) P14: the purchaser has power to transfer control of the authoritative copy. -/
  hasPowerToTransferControl : Bool := false
  /-- (d)(2) P17: the purchaser's power is shared with another person. (A use limit or programmed protocol under (d)(1) does not defeat exclusivity and is not a field.) -/
  powerSharedWithOther : Bool := false
  /-- (e)(1) P19: the purchaser can exercise the power only if the other person also exercises it. -/
  purchaserCanActOnlyWithOther : Bool := false
  /-- (e)(2)(A) P21: the other person can exercise the power without the purchaser exercising it. -/
  otherCanActWithoutPurchaser : Bool := false
  /-- (e)(2)(B) P22: the other person is the transferor to the purchaser of an interest in the chattel paper. -/
  sharingOtherIsTransferor : Bool := false
  /-- (g)(1) P25: a person other than the transferor to the purchaser has control of the authoritative copy and acknowledges it has control on behalf of the purchaser. -/
  otherAcknowledgesControlForPurchaser : Bool := false
  /-- (g)(2) P26: a person other than the transferor obtains control after having acknowledged it will obtain control on behalf of the purchaser. -/
  otherObtainsControlAfterAcknowledging : Bool := false
  /-- (g) P24: the acknowledging person (for the two fields above) is the transferor to the purchaser of an interest in the chattel paper (then (g) does not apply). -/
  acknowledgingPersonIsTransferor : Bool := false
  deriving DecidableEq, Repr

/-
(a) "A purchaser has control of an authoritative electronic copy of a record evidencing chattel
paper if a system employed for evidencing the assignment of interests in the chattel paper reliably
establishes the purchaser as the person to which the authoritative electronic copy was assigned."
-/
def controlA (c : Case) : Bool := c.systemReliablyEstablishesPurchaser

/-
(b) "A system satisfies subdivision (a) if ... each of the following conditions is satisfied: (1) A
single authoritative copy ... unique, identifiable, and ... unalterable. (2) ... identifies the
purchaser as the assignee ... (3) ... communicated to and maintained by the purchaser or its
designated custodian. (4) Copies or amendments that add or change an identified assignee ... only
with the consent of the purchaser. (5) Each copy ... readily identifiable as a copy ... (6) Any
amendment ... readily identifiable as authorized or unauthorized."
-/
def controlB (c : Case) : Bool :=
  c.singleUniqueUnalterableCopy && c.copyIdentifiesPurchaserAsAssignee
    && c.copyMaintainedByPurchaserOrCustodian && c.assigneeChangesNeedPurchaserConsent
    && c.copiesReadilyIdentifiableAsCopies && c.amendmentsIdentifiableAuthorizedOrNot

/-
(d) "a power is exclusive ... even if either of the following is true: (1) ... limits the use ...
or has a protocol programmed to cause a change ... (2) The power is shared with another person."
(e) "A power of a purchaser is not shared ... and the purchaser's power is not exclusive if each of
the following conditions is satisfied: (1) The purchaser can exercise the power only if the power
also is exercised by the other person. (2) Either of the following is true: (A) The other person
can exercise the power without exercise of the power by the purchaser. (B) The other person is the
transferor to the purchaser of an interest in the chattel paper."
(f) The presumption of exclusivity is modelled as: exclusive unless (e) applies.
Sharing alone (d)(2) never defeats exclusivity, so powerSharedWithOther does not change the result;
(e) is applied whenever its conditions hold.
-/
def powerNotExclusive (c : Case) : Bool :=
  c.purchaserCanActOnlyWithOther && (c.otherCanActWithoutPurchaser || c.sharingOtherIsTransferor)

/-
(c) "if the electronic copy, a record attached to ..., or a system in which the electronic copy is
recorded satisfies each of the following conditions: (1) It enables the purchaser readily to
identify each electronic copy as either an authoritative copy or a nonauthoritative copy. (2) It
enables the purchaser readily to identify itself ... as the assignee ... (3) It gives the purchaser
exclusive power, subject to subdivision (d), to do both of the following: (A) Prevent others from
adding or changing an identified assignee ... (B) Transfer control of the authoritative electronic copy."
-/
def controlC (c : Case) : Bool :=
  c.canIdentifyAuthoritativeVsNon && c.canIdentifySelfAsAssignee
    && c.hasPowerToPreventAssigneeChange && c.hasPowerToTransferControl
    && !powerNotExclusive c

/-
(g) "A purchaser has control ... if another person, other than the transferor to the purchaser of an
interest in the chattel paper, satisfies either of the following conditions: (1) The other person
has control of the authoritative electronic copy and acknowledges that it has control on behalf of
the purchaser. (2) The other person obtains control ... after having acknowledged that it will
obtain control ... on behalf of the purchaser."
-/
def controlG (c : Case) : Bool :=
  (c.otherAcknowledgesControlForPurchaser || c.otherObtainsControlAfterAcknowledging)
    && !c.acknowledgingPersonIsTransferor

-- Whether the purchaser has control of the authoritative electronic copy of the record evidencing the chattel paper under any route in COM 9105 (a), (b), (c)-(f) or (g). True = has control. Does not cover other law on perfection or priority.
def purchaserHasControl (c : Case) : Bool :=
  controlA c || controlB c || controlC c || controlG c

#guard purchaserHasControl ({} : Case) == false
#guard purchaserHasControl ({ systemReliablyEstablishesPurchaser := true } : Case) == true
#guard purchaserHasControl ({ singleUniqueUnalterableCopy := true, copyIdentifiesPurchaserAsAssignee := true, copyMaintainedByPurchaserOrCustodian := true, assigneeChangesNeedPurchaserConsent := true, copiesReadilyIdentifiableAsCopies := true, amendmentsIdentifiableAuthorizedOrNot := true } : Case) == true
#guard purchaserHasControl ({ singleUniqueUnalterableCopy := true, copyIdentifiesPurchaserAsAssignee := true, copyMaintainedByPurchaserOrCustodian := true, assigneeChangesNeedPurchaserConsent := true, copiesReadilyIdentifiableAsCopies := true } : Case) == false
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true } : Case) == true
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true } : Case) == false
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true } : Case) == false
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true } : Case) == true
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true, otherCanActWithoutPurchaser := true } : Case) == false
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true, sharingOtherIsTransferor := true } : Case) == false
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true } : Case) == true
#guard purchaserHasControl ({ canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, otherCanActWithoutPurchaser := true } : Case) == true
#guard purchaserHasControl ({ otherAcknowledgesControlForPurchaser := true } : Case) == true
#guard purchaserHasControl ({ otherObtainsControlAfterAcknowledging := true } : Case) == true
#guard purchaserHasControl ({ otherAcknowledgesControlForPurchaser := true, acknowledgingPersonIsTransferor := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no route met
#guard (purchaserHasControl {} == false)

-- (a) general test (P01): (a)
#guard (purchaserHasControl {systemReliablyEstablishesPurchaser := true} == true)

-- (b) all six (P02 P03 P04 P05 P06 P07 P08): system satisfies (a)
#guard (purchaserHasControl {singleUniqueUnalterableCopy := true, copyIdentifiesPurchaserAsAssignee := true, copyMaintainedByPurchaserOrCustodian := true, assigneeChangesNeedPurchaserConsent := true, copiesReadilyIdentifiableAsCopies := true, amendmentsIdentifiableAuthorizedOrNot := true} == true)

-- (b) missing (6) (P02 P08): each condition required
#guard (purchaserHasControl {singleUniqueUnalterableCopy := true, copyIdentifiesPurchaserAsAssignee := true, copyMaintainedByPurchaserOrCustodian := true, assigneeChangesNeedPurchaserConsent := true, copiesReadilyIdentifiableAsCopies := true} == false)

-- (b) missing (3) (P02 P05): each condition required
#guard (purchaserHasControl {singleUniqueUnalterableCopy := true, copyIdentifiesPurchaserAsAssignee := true, assigneeChangesNeedPurchaserConsent := true, copiesReadilyIdentifiableAsCopies := true, amendmentsIdentifiableAuthorizedOrNot := true} == false)

-- (c) all met (P09 P10 P11 P12 P13 P14 P23): powers presumed exclusive
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true} == true)

-- (c) no transfer power (P12 P14): both powers required
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true} == false)

-- (c) no self identification (P11): each (c) condition required
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true} == false)

-- (c) no authoritative identification (P10): each (c) condition required
#guard (purchaserHasControl {canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true} == false)

-- (c) power shared, no (e) (P17): sharing does not defeat exclusivity
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true} == true)

-- (c) shared, (e)(1)+(2)(A) (P18 P19 P21): (e) power not exclusive
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true, otherCanActWithoutPurchaser := true} == false)

-- (c) shared, (e)(1)+(2)(B) (P18 P19 P22): (e) power not exclusive
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true, sharingOtherIsTransferor := true} == false)

-- (c) shared, (e)(1) only (P18 P19 P20): (e)(2) not met, sharing allowed
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true} == true)

-- (c) shared, (e)(2)(A) only (P18 P19 P21): (e)(1) not met
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, otherCanActWithoutPurchaser := true} == true)

-- (c) shared, (e)(2)(B) only (P18 P19 P22): (e)(1) not met
#guard (purchaserHasControl {canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, sharingOtherIsTransferor := true} == true)

-- (g)(1) non-transferor (P24 P25): (g)(1)
#guard (purchaserHasControl {otherAcknowledgesControlForPurchaser := true} == true)

-- (g)(2) non-transferor (P24 P26): (g)(2)
#guard (purchaserHasControl {otherObtainsControlAfterAcknowledging := true} == true)

-- (g)(1) by transferor (P24): transferor excluded
#guard (purchaserHasControl {otherAcknowledgesControlForPurchaser := true, acknowledgingPersonIsTransferor := true} == false)

-- (g)(2) by transferor (P24): transferor excluded
#guard (purchaserHasControl {otherObtainsControlAfterAcknowledging := true, acknowledgingPersonIsTransferor := true} == false)

-- (g) transferor but (a) met (P01 P24): (a) independent route
#guard (purchaserHasControl {systemReliablyEstablishesPurchaser := true, otherAcknowledgesControlForPurchaser := true, acknowledgingPersonIsTransferor := true} == true)

-- (c) not exclusive but (b) met (P02 P18): (b) independent route
#guard (purchaserHasControl {singleUniqueUnalterableCopy := true, copyIdentifiesPurchaserAsAssignee := true, copyMaintainedByPurchaserOrCustodian := true, assigneeChangesNeedPurchaserConsent := true, copiesReadilyIdentifiableAsCopies := true, amendmentsIdentifiableAuthorizedOrNot := true, canIdentifyAuthoritativeVsNon := true, canIdentifySelfAsAssignee := true, hasPowerToPreventAssigneeChange := true, hasPowerToTransferControl := true, powerSharedWithOther := true, purchaserCanActOnlyWithOther := true, otherCanActWithoutPurchaser := true} == true)

end CaliforniaLaw.COM.S9105

/-!
# Commercial Code § 7106

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 18 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A person has control of an electronic document of title if a system employed for evidencing the transfer of interests in the electronic document reliably establishes that person as the person to which the electronic document was issued or transferred.

**P02** (b) A system satisfies subdivision (a), and a person has control of an electronic document of title, if the document is created, stored, and transferred in a manner that:

**P03** (1) a single authoritative copy of the document exists which is unique, identifiable, and, except as otherwise provided in paragraphs (4), (5), and (6),
unalterable;

**P04** (2) the authoritative copy identifies the person asserting control as:

**P05** (A) the person to which the document was issued; or

**P06** (B) if the authoritative copy indicates that the document has been transferred, the person to which the document was most recently transferred;

**P07** (3) the authoritative copy is communicated to and maintained by the person asserting control or its designated custodian;

**P08** (4) copies or amendments that add or change an identified
transferee of the authoritative copy can be made only with the consent of the person asserting control;

**P09** (5) each copy of the authoritative copy and any copy of a copy is readily identifiable as a copy that is not the authoritative copy; and

**P10** (6) any amendment of the authoritative copy is readily identifiable as authorized or unauthorized.

**P11** (c) A system satisfies subdivision (a), and a person has control of an electronic document of title, if an authoritative electronic copy of the document, a record attached to or logically associated with the electronic copy, or a system in which the electronic copy is recorded:

**P12** (1) enables the person readily to
identify each electronic copy as either an authoritative copy or a nonauthoritative copy;

**P13** (2) enables the person readily to identify itself in any way, including by name, identifying number, cryptographic key, office, or account number, as the person to which each authoritative electronic copy was issued or transferred; and

**P14** (3) gives the person exclusive power, subject to subdivision (d), to:

**P15** (A) prevent others from adding or changing the person to which each authoritative electronic copy has been issued or transferred; and

**P16** (B) transfer control of each authoritative electronic copy.

**P17** (d) Subject
to subdivision (e), a power is exclusive under subparagraphs (A) and (B) of paragraph (3) of subdivision (c) even if:

**P18** (1) the authoritative electronic copy, a record attached to or logically associated with the authoritative electronic copy, or a system in which the authoritative electronic copy is recorded limits the use of the document of title or has a protocol that is programmed to cause a change, including a transfer or loss of control; or

**P19** (2) the power is shared with another person.

**P20** (e) A power of a person is not shared with another person under paragraph (2) of subdivision (d) and the person’s power is not exclusive if:

**P21** (1) the person
can exercise the power only if the power also is exercised by the other person; and

**P22** (2) the other person:
(A) can exercise the power without exercise of the power by the person; or

**P23** (B) is the transferor to the person of an interest in the document of title.

**P24** (f) If a person has the powers specified in subparagraphs (A) and (B) of paragraph (3) of subdivision (c), the powers are presumed to be exclusive.

**P25** (g) A person has control of an electronic document of title if another person, other than the transferor to the person of an interest in the document:

**P26** (1) has control of the document and acknowledges that it has control on behalf of the person; or

**P27** (2) obtains control of the document after having acknowledged that it will obtain control of the document on behalf of the person.

**P28** (h) A person that has control under this section is not required
to acknowledge that it has control on behalf of another person.

**P29** (i) If a person acknowledges that it has or will obtain control on behalf of another person, unless the person otherwise agrees or law other than this division or Division 9 (commencing with Section 9101) otherwise provides, the person does not owe any duty to the other person and is not required to confirm the acknowledgment to any other person.
-/

/-!
## Choices made where the text is open

- Subdivisions (a), (b), (c) and (g) are read as alternative routes to control; any one suffices.
- (b) requires all six paragraphs; (b)(1) "except as otherwise provided in (4), (5), (6)" is folded into the single header fact singleAuthoritativeCopy.
- (e) is read as applying whether or not the power is flagged as shared: (e)(1) and (e)(2)(A) or (B) alone make the power non-exclusive.
- (f) presumption: since (c)(3) needs both powers, the presumption is treated as always applying within (c); it is rebutted only by otherwiseShownNotExclusive. Who bears the burden is a legal question not modelled.
- (g) is modelled by one header fact; the exclusion of the transferor is assumed to be built into it.
- "Readily identify", "reliably establishes" and similar terms are left to the header facts and a court.
- If personNeedsOtherToExercise and otherCanExerciseAlone (or otherIsTransferor) are true but sharedWithOther is false, (e) words would make the power non-exclusive, but the facts are inconsistent; left out.
-/

/-!
## Points a checker marked as unclear or missing

- eApplies does not require sharedWithOther. (e)(1) already assumes there is another person whose action the person needs, so the result is the same.
- (d)(1), on protocols that limit use or cause a change, has no input field. Under the text it never defeats exclusivity, so no result changes. P28 and P29 (acknowledgment duties) are not modelled.
-/

namespace CaliforniaLaw.COM.S7106

/-- Facts about one of the two powers in (c)(3) and whether it is exclusive. -/
structure PowerFacts where
  /-- P14-P16 (c)(3): the system gives the person this power. -/
  hasPower : Bool := false
  /-- P17-P19 (d)(2): the power is shared with another person. -/
  sharedWithOther : Bool := false
  /-- P21 (e)(1): the person can exercise this power only if the other person also exercises it. -/
  personNeedsOtherToExercise : Bool := false
  /-- P22 (e)(2)(A): the other person can exercise this power without the person exercising it. -/
  otherCanExerciseAlone : Bool := false
  /-- P23 (e)(2)(B): the other person is the transferor to the person of an interest in the document. -/
  otherIsTransferor : Bool := false
  /-- P24 (f): evidence on grounds other than (e) that rebuts the presumption that this power is exclusive. -/
  otherwiseShownNotExclusive : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one person asserting control of an electronic document of title. -/
structure Case where
  /-- P01 (a): a system employed for evidencing transfer of interests in the document reliably establishes the person as the person to which it was issued or transferred (one yes/no; a person can have control under (a) even if (b), (c) and (g) are not met). -/
  systemReliablyEstablishesPerson : Bool := false
  /-- P03 (b)(1): a single authoritative copy exists that is unique, identifiable, and (except as (4)-(6) allow) unalterable. -/
  singleAuthoritativeCopy : Bool := false
  /-- P04-P06 (b)(2): the authoritative copy identifies the person as the one to whom it was issued or, if it shows a transfer, most recently transferred. -/
  copyIdentifiesPerson : Bool := false
  /-- P07 (b)(3): the authoritative copy is communicated to and maintained by the person or its designated custodian. -/
  copyMaintainedByPersonOrCustodian : Bool := false
  /-- P08 (b)(4): copies or amendments adding or changing an identified transferee can be made only with the person's consent. -/
  changesNeedPersonConsent : Bool := false
  /-- P09 (b)(5): every copy is readily identifiable as not the authoritative copy. -/
  copiesIdentifiableAsCopies : Bool := false
  /-- P10 (b)(6): any amendment is readily identifiable as authorized or unauthorized. -/
  amendmentsIdentifiable : Bool := false
  /-- P12 (c)(1): the person can readily identify each electronic copy as authoritative or nonauthoritative. -/
  canIdentifyAuthoritativeCopies : Bool := false
  /-- P13 (c)(2): the person can readily identify itself as the person to which each authoritative copy was issued or transferred. -/
  canIdentifySelfAsHolder : Bool := false
  /-- P15 (c)(3)(A): the power to prevent others from adding or changing the person to which each authoritative copy was issued or transferred. -/
  preventChangesPower : PowerFacts := {}
  /-- P16 (c)(3)(B): the power to transfer control of each authoritative copy. -/
  transferPower : PowerFacts := {}
  /-- P25-P27 (g): another person, not the transferor to the person of an interest in the document, has control and acknowledges it has control on the person's behalf, or obtains control after acknowledging it will do so. -/
  acknowledgedControlByNonTransferor : Bool := false
  deriving DecidableEq, Repr

/- (e): "A power of a person is not shared with another person under paragraph (2) of subdivision (d) and
   the person's power is not exclusive if: (1) the person can exercise the power only if the power also is
   exercised by the other person; and (2) the other person: (A) can exercise the power without exercise of
   the power by the person; or (B) is the transferor to the person of an interest in the document of title." -/
def eApplies (p : PowerFacts) : Bool :=
  p.personNeedsOtherToExercise && (p.otherCanExerciseAlone || p.otherIsTransferor)

/- (c)(3) with (d), (e), (f): the person has the power; sharing or programmed limits do not defeat
   exclusivity ((d)) unless (e) applies; (f) presumes exclusivity unless otherwise shown. -/
def exclusivePower (p : PowerFacts) : Bool :=
  p.hasPower && !eApplies p && !p.otherwiseShownNotExclusive

/- (b): "if the document is created, stored, and transferred in a manner that: (1) ... (6)". -/
def controlByB (c : Case) : Bool :=
  c.singleAuthoritativeCopy && c.copyIdentifiesPerson && c.copyMaintainedByPersonOrCustodian &&
  c.changesNeedPersonConsent && c.copiesIdentifiableAsCopies && c.amendmentsIdentifiable

/- (c): "(1) enables ... (2) enables ... (3) gives the person exclusive power ... to: (A) ... and (B) ...". -/
def controlByC (c : Case) : Bool :=
  c.canIdentifyAuthoritativeCopies && c.canIdentifySelfAsHolder &&
  exclusivePower c.preventChangesPower && exclusivePower c.transferPower

/-- Whether the person has control of the electronic document of title under any of (a) (P01), (b) (P02-P10), (c)-(f) (P11-P24) or (g) (P25-P27). Powers in (c) are exclusive unless (e) applies or the presumption in (f) is rebutted; the (f) presumption applies only when the person has both powers. Does NOT cover duties from acknowledgments (P28-P29). -/
/- (a): "A person has control of an electronic document of title if a system ... reliably establishes
   that person as the person to which the electronic document was issued or transferred."
   (g): "A person has control ... if another person, other than the transferor ..., has control ... and acknowledges". -/
def hasControl (c : Case) : Bool :=
  c.systemReliablyEstablishesPerson || controlByB c || controlByC c ||
  c.acknowledgedControlByNonTransferor

/-- Helper for tests: a power that is held and exclusive. -/
def goodPower : PowerFacts := { hasPower := true }

#guard hasControl {} == false
#guard hasControl { systemReliablyEstablishesPerson := true } == true
#guard hasControl { acknowledgedControlByNonTransferor := true } == true
#guard hasControl { singleAuthoritativeCopy := true, copyIdentifiesPerson := true, copyMaintainedByPersonOrCustodian := true, changesNeedPersonConsent := true, copiesIdentifiableAsCopies := true, amendmentsIdentifiable := true } == true
#guard hasControl { singleAuthoritativeCopy := true, copyIdentifiesPerson := true, copyMaintainedByPersonOrCustodian := true, changesNeedPersonConsent := true, copiesIdentifiableAsCopies := true } == false
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := goodPower, transferPower := goodPower } == true
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := { goodPower with sharedWithOther := true }, transferPower := goodPower } == true
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := { goodPower with sharedWithOther := true, personNeedsOtherToExercise := true, otherCanExerciseAlone := true }, transferPower := goodPower } == false
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := goodPower, transferPower := { goodPower with personNeedsOtherToExercise := true, otherIsTransferor := true } } == false
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := goodPower, transferPower := { goodPower with personNeedsOtherToExercise := true } } == true
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := goodPower, transferPower := { goodPower with otherwiseShownNotExclusive := true } } == false
#guard hasControl { canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := goodPower } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing shown (P01 P02 P11 P25): no ground for control
#guard (hasControl {} == false)

-- general test (a) met (P01): (a) reliable system establishes person
#guard (hasControl {systemReliablyEstablishesPerson := true} == true)

-- (b) all six met (P02 P03 P04 P07 P08 P09 P10): safe harbor (b) satisfied
#guard (hasControl {singleAuthoritativeCopy := true, copyIdentifiesPerson := true, copyMaintainedByPersonOrCustodian := true, changesNeedPersonConsent := true, copiesIdentifiableAsCopies := true, amendmentsIdentifiable := true} == true)

-- (b) amendments not identifiable (P10): (b) requires all six
#guard (hasControl {singleAuthoritativeCopy := true, copyIdentifiesPerson := true, copyMaintainedByPersonOrCustodian := true, changesNeedPersonConsent := true, copiesIdentifiableAsCopies := true, amendmentsIdentifiable := false} == false)

-- (b) copy not maintained (P07): (b)(3) missing
#guard (hasControl {singleAuthoritativeCopy := true, copyIdentifiesPerson := true, copyMaintainedByPersonOrCustodian := false, changesNeedPersonConsent := true, copiesIdentifiableAsCopies := true, amendmentsIdentifiable := true} == false)

-- (c) met, powers presumed exclusive (P11 P12 P13 P14 P15 P16 P24): (f) both powers presumed exclusive
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true}, transferPower := {hasPower := true}} == true)

-- (c) no transfer power (P16): (c)(3)(B) missing
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true}, transferPower := {}} == false)

-- (c) cannot identify self (P13): (c)(2) missing
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := false, preventChangesPower := {hasPower := true}, transferPower := {hasPower := true}} == false)

-- (c) cannot identify authoritative copies (P12): (c)(1) missing
#guard (hasControl {canIdentifyAuthoritativeCopies := false, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true}, transferPower := {hasPower := true}} == false)

-- (c) power merely shared (P17 P19): (d)(2) sharing does not defeat exclusivity
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true, sharedWithOther := true}, transferPower := {hasPower := true}} == true)

-- (e) needs other and other acts alone (P20 P21 P22): (e)(1) and (e)(2)(A): not exclusive
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true, sharedWithOther := true, personNeedsOtherToExercise := true, otherCanExerciseAlone := true}, transferPower := {hasPower := true}} == false)

-- (e) needs other who is transferor (P20 P21 P23): (e)(1) and (e)(2)(B): not exclusive
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true}, transferPower := {hasPower := true, sharedWithOther := true, personNeedsOtherToExercise := true, otherIsTransferor := true}} == false)

-- (e)(1) only, neither (2) prong (P20 P21 P22 P23): (e) needs both (1) and (2)
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true, sharedWithOther := true, personNeedsOtherToExercise := true}, transferPower := {hasPower := true}} == true)

-- (e)(2)(A) only, person can act alone (P20 P21 P22): (e)(1) not met, so still exclusive
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true, sharedWithOther := true, otherCanExerciseAlone := true}, transferPower := {hasPower := true}} == true)

-- (e)(2)(B) only, person can act alone (P20 P21 P23): (e)(1) not met, so still exclusive
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true}, transferPower := {hasPower := true, sharedWithOther := true, otherIsTransferor := true}} == true)

-- presumption rebutted (P24): (f) presumption rebutted, power not exclusive
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true}, transferPower := {hasPower := true, otherwiseShownNotExclusive := true}} == false)

-- (g) acknowledged control by non-transferor (P25 P26 P27): (g) control through another
#guard (hasControl {acknowledgedControlByNonTransferor := true} == true)

-- (c) fails under (e) but (g) met (P20 P25): (g) is an independent ground
#guard (hasControl {canIdentifyAuthoritativeCopies := true, canIdentifySelfAsHolder := true, preventChangesPower := {hasPower := true, sharedWithOther := true, personNeedsOtherToExercise := true, otherCanExerciseAlone := true}, transferPower := {hasPower := true}, acknowledgedControlByNonTransferor := true} == true)

end CaliforniaLaw.COM.S7106

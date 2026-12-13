/-!
# Commercial Code § 3106

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as provided in this section, for the purposes of subdivision (a) of Section 3104, a promise or order is unconditional unless it states (1) an express condition to payment, (2) that the promise or order is subject to or governed by another writing, or (3) that rights or obligations with respect to the promise or order are stated in another writing.

**P02** A reference to another writing does not of itself make the promise or order conditional.

**P03** (b) A promise or order is not made
conditional (1) by a reference to another writing for a statement of rights with respect to collateral, prepayment, or acceleration, or (2) because payment is limited to resort to a particular fund or source.

**P04** (c) If a promise or order requires, as a condition to payment, a countersignature by a person whose specimen signature appears on the promise or order, the condition does not make the promise or order conditional for the purposes of subdivision (a) of Section 3104.

**P05** If the person whose specimen signature appears on an instrument fails to countersign the instrument, the failure to countersign is a defense to the obligation of the issuer, but the failure does not prevent a transferee of the instrument from becoming a holder of the instrument.

**P06** (d) If a promise or order at the time it is issued or first comes into possession of a holder contains a statement, required by applicable
statutory or administrative law, to the effect that the rights of a holder or transferee are subject to claims or defenses that the issuer could assert against the original payee, the promise or order is not thereby made conditional for the purposes of subdivision (a) of Section 3104; but if the promise or order is an instrument, there cannot be a holder in due course of the instrument.
-/

/-!
## Choices made where the text is open

- Does the (b)(1) carve-out (reference for collateral, prepayment, acceleration) also protect a statement that the promise is "subject to" another writing? We let it neutralise triggers (2) and (3), but not an express condition (1).
- P02 ("a reference to another writing does not of itself make the promise conditional") is modelled only by requiring a statement of subjection or of rights, not a bare reference.
- States it is subject to or governed by another writing while every reference is flagged as solely for collateral/prepayment/acceleration: whether P03 overrides (a)(2) is not clear.
- countersignatureMissing true while requiresCountersignature false: inconsistent facts for the P05 defense.
-/

/-!
## Points a checker marked as unclear or missing

- audit 1 case 0: Reading one: 'subject to or governed by another writing' is its own trigger in (a)(2), and (b)(1) protects only a 'reference ... for a statement of rights', not a statement that the promise is subject to the writing, so the promise is conditional and the claim is true. Reading two: (a) is expressly 'except as provided in this section', and here every reference to the other writing is only about collateral, prepayment or acceleration, so (b)(1) wins and the promise is unconditional, making the claim false. Both readings are fair on these words.
- P05 says a transferee can still become a holder despite a missing countersignature. This is not given as an output.
- P06 timing ('at the time it is issued or first comes into possession of a holder') and the 'required by applicable statutory or administrative law' condition are folded into one flag. A voluntary statement of this kind cannot be expressed separately.
-/

namespace CaliforniaLaw.COM.S3106

/-- Facts about one promise or order (COM 3106). -/
structure Case where
  /-- True if it states an express condition to payment, other than a countersignature condition described in subdivision (c) (P01, P04). -/
  expressConditionToPayment : Bool := false
  /-- True if it states that it is subject to or governed by another writing (P01). -/
  statesSubjectToOtherWriting : Bool := false
  /-- True if it states that rights or obligations with respect to it are stated in another writing (P01). -/
  statesRightsInOtherWriting : Bool := false
  /-- True if every reference to another writing is solely for a statement of rights regarding collateral, prepayment, or acceleration (P03). -/
  referenceOnlyForCollateralPrepaymentAcceleration : Bool := false
  /-- True if payment is limited to resort to a particular fund or source (P03). It does not make the promise conditional. -/
  paymentLimitedToParticularFund : Bool := false
  /-- True if it requires, as a condition to payment, a countersignature by a person whose specimen signature appears on it (P04). -/
  requiresCountersignature : Bool := false
  /-- True if that person failed to countersign (P05). -/
  countersignatureMissing : Bool := false
  /-- True if, when issued or first coming into a holder's possession, it contains a statement required by statutory or administrative law that a holder's or transferee's rights are subject to claims or defenses the issuer could assert against the original payee (P06). -/
  hasRequiredSubjectToClaimsStatement : Bool := false
  /-- True if the promise or order is an instrument (P06). -/
  isInstrument : Bool := false
  deriving DecidableEq, Repr

/-- True if the promise or order is unconditional for purposes of Section 3104(a) under this section (P01-P04, P06). Does not cover other requirements of Section 3104. -/
/- "(a) ... a promise or order is unconditional unless it states (1) an express condition to payment, (2) that the promise or order is subject to or governed by another writing, or (3) that rights or obligations with respect to the promise or order are stated in another writing. A reference to another writing does not of itself make the promise or order conditional.
   (b) A promise or order is not made conditional (1) by a reference to another writing for a statement of rights with respect to collateral, prepayment, or acceleration, or (2) because payment is limited to resort to a particular fund or source.
   (c) ... countersignature ... does not make the promise or order conditional ...
   (d) ... required statement ... is not thereby made conditional ..."
   The (b)(1) carve-out removes triggers (2) and (3) only; an express condition (1) still counts. Fund limits, countersignature and the (d) statement are not triggers. -/
def isUnconditional (c : Case) : Bool :=
  !(c.expressConditionToPayment
    || ((c.statesSubjectToOtherWriting || c.statesRightsInOtherWriting)
        && !c.referenceOnlyForCollateralPrepaymentAcceleration))

/-- True if failure to countersign is a defense to the issuer's obligation (P05): a required countersignature is missing. Such failure does not stop a transferee from becoming a holder. -/
/- "If the person whose specimen signature appears on an instrument fails to countersign the instrument, the failure to countersign is a defense to the obligation of the issuer ..." -/
def countersignDefenseAvailable (c : Case) : Bool :=
  c.requiresCountersignature && c.countersignatureMissing

/-- True if there cannot be a holder in due course of the instrument because of the required subject-to-claims statement on an instrument (P06). False means this section does not bar it; it does not cover other holder-in-due-course requirements. -/
/- "...but if the promise or order is an instrument, there cannot be a holder in due course of the instrument." -/
def holderInDueCourseBarred (c : Case) : Bool :=
  c.hasRequiredSubjectToClaimsStatement && c.isInstrument

#guard isUnconditional {} == true
#guard isUnconditional { expressConditionToPayment := true } == false
#guard isUnconditional { statesSubjectToOtherWriting := true } == false
#guard isUnconditional { statesRightsInOtherWriting := true } == false
#guard isUnconditional { statesRightsInOtherWriting := true, referenceOnlyForCollateralPrepaymentAcceleration := true } == true
#guard isUnconditional { expressConditionToPayment := true, referenceOnlyForCollateralPrepaymentAcceleration := true } == false
#guard isUnconditional { paymentLimitedToParticularFund := true, requiresCountersignature := true, hasRequiredSubjectToClaimsStatement := true } == true
#guard countersignDefenseAvailable { requiresCountersignature := true, countersignatureMissing := true } == true
#guard countersignDefenseAvailable { requiresCountersignature := true } == false
#guard countersignDefenseAvailable { countersignatureMissing := true } == false
#guard holderInDueCourseBarred { hasRequiredSubjectToClaimsStatement := true, isInstrument := true } == true
#guard holderInDueCourseBarred { hasRequiredSubjectToClaimsStatement := true } == false
#guard holderInDueCourseBarred { isInstrument := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain promise is unconditional (P01): unconditional unless it states one of the three things
#guard (isUnconditional {} == true)

-- express condition (P01): (a)(1) express condition to payment
#guard (isUnconditional {expressConditionToPayment := true} == false)

-- subject to another writing (P01): (a)(2)
#guard (isUnconditional {statesSubjectToOtherWriting := true} == false)

-- rights stated in another writing (P01): (a)(3)
#guard (isUnconditional {statesRightsInOtherWriting := true} == false)

-- rights in other writing only for collateral etc. (P03): reference for collateral, prepayment, acceleration does not make conditional
#guard (isUnconditional {statesRightsInOtherWriting := true, referenceOnlyForCollateralPrepaymentAcceleration := true} == true)

-- mere reference to another writing (P02 P03): a reference does not of itself make it conditional
#guard (isUnconditional {referenceOnlyForCollateralPrepaymentAcceleration := true} == true)

-- payment limited to particular fund (P03): (b)(2)
#guard (isUnconditional {paymentLimitedToParticularFund := true} == true)

-- countersignature requirement (P04): countersignature condition does not make conditional
#guard (isUnconditional {requiresCountersignature := true} == true)

-- countersignature required and missing still unconditional (P04 P05): P04 condition does not make it conditional
#guard (isUnconditional {requiresCountersignature := true, countersignatureMissing := true} == true)

-- required subject-to-claims statement (P06): not thereby made conditional
#guard (isUnconditional {hasRequiredSubjectToClaimsStatement := true, isInstrument := true} == true)

-- express condition plus particular fund (P01 P03): express condition still makes it conditional
#guard (isUnconditional {expressConditionToPayment := true, paymentLimitedToParticularFund := true} == false)

-- countersignature plus express condition (P01 P04): other express condition still counts
#guard (isUnconditional {requiresCountersignature := true, expressConditionToPayment := true} == false)

-- countersign missing: defense (P05): failure to countersign is a defense
#guard (countersignDefenseAvailable {requiresCountersignature := true, countersignatureMissing := true} == true)

-- countersigned: no defense (P05): no failure
#guard (countersignDefenseAvailable {requiresCountersignature := true} == false)

-- no countersignature term: no defense (P05): nothing required
#guard (countersignDefenseAvailable {} == false)

-- statement on instrument: no HDC (P06): there cannot be a holder in due course
#guard (holderInDueCourseBarred {hasRequiredSubjectToClaimsStatement := true, isInstrument := true} == true)

-- statement but not instrument (P06): bar applies only if an instrument
#guard (holderInDueCourseBarred {hasRequiredSubjectToClaimsStatement := true} == false)

-- instrument without statement (P06): no statement
#guard (holderInDueCourseBarred {isInstrument := true} == false)

-- nothing: no bar (P06): no statement
#guard (holderInDueCourseBarred {} == false)

end CaliforniaLaw.COM.S3106

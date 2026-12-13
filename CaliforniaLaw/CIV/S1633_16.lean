/-!
# Civil Code § 1633.16

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** If a law other than this title requires that a notice of the right to cancel be provided or sent, an electronic record may not substitute for a writing under that other law unless, in addition to satisfying the requirements of that other law and this title, the notice of cancellation may be returned by electronic means.

**P02** This section may not be varied by agreement.
-/

/-!
## Choices made where the text is open

- "In addition to satisfying the requirements of that other law and this title" is read as all three conditions being required together.
-/

/-!
## Points a checker marked as unclear or missing

- when no other law requires a notice the code returns true; the section is silent there, and the doc string says this section imposes nothing.
-/

namespace CaliforniaLaw.CIV.S1633_16

/-- Facts about a notice of the right to cancel (CIV 1633.16). -/
structure Case where
  /-- P01: a law other than this title requires that a notice of the right to cancel be provided or sent. -/
  otherLawRequiresNotice : Bool := true
  /-- P01: the notice is given as an electronic record rather than a writing. -/
  noticeIsElectronicRecord : Bool := true
  /-- P01: the electronic record satisfies the requirements of that other law. -/
  satisfiesOtherLaw : Bool := false
  /-- P01: the electronic record satisfies the requirements of this title. -/
  satisfiesThisTitle : Bool := false
  /-- P01: the notice of cancellation may be returned by electronic means. -/
  cancellationReturnableElectronically : Bool := false
  deriving DecidableEq, Repr

/-- True if the electronic record may substitute for a writing under the other law (P01). If the other law requires no notice, or the notice is not an electronic record, this section imposes nothing and the answer is true. Does NOT cover whether the other law's requirements are met beyond the given fields. The rule cannot be varied by agreement (P02). -/
/- "If a law other than this title requires that a notice of the right to cancel be provided or sent, an electronic record may not substitute for a writing under that other law unless, in addition to satisfying the requirements of that other law and this title, the notice of cancellation may be returned by electronic means."
   "This section may not be varied by agreement." (no agreement input; nothing varies the rule.) -/
def electronicRecordMaySubstitute (c : Case) : Bool :=
  if c.otherLawRequiresNotice && c.noticeIsElectronicRecord then
    c.satisfiesOtherLaw && c.satisfiesThisTitle && c.cancellationReturnableElectronically
  else true

#guard electronicRecordMaySubstitute { satisfiesOtherLaw := true, satisfiesThisTitle := true, cancellationReturnableElectronically := true } == true
#guard electronicRecordMaySubstitute { satisfiesOtherLaw := true, satisfiesThisTitle := true } == false
#guard electronicRecordMaySubstitute { satisfiesOtherLaw := true, cancellationReturnableElectronically := true } == false
#guard electronicRecordMaySubstitute { satisfiesThisTitle := true, cancellationReturnableElectronically := true } == false
#guard electronicRecordMaySubstitute {} == false
#guard electronicRecordMaySubstitute { otherLawRequiresNotice := false } == true
#guard electronicRecordMaySubstitute { noticeIsElectronicRecord := false } == true
#guard electronicRecordMaySubstitute { otherLawRequiresNotice := false, noticeIsElectronicRecord := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no other law requires notice (P01): section imposes nothing
#guard (electronicRecordMaySubstitute ({otherLawRequiresNotice := false} : Case) == true)

-- notice not electronic (P01): section imposes nothing
#guard (electronicRecordMaySubstitute ({noticeIsElectronicRecord := false} : Case) == true)

-- all requirements met (P01): all conditions met
#guard (electronicRecordMaySubstitute ({satisfiesOtherLaw := true, satisfiesThisTitle := true, cancellationReturnableElectronically := true} : Case) == true)

-- not returnable electronically (P01): must be returnable by electronic means
#guard (electronicRecordMaySubstitute ({satisfiesOtherLaw := true, satisfiesThisTitle := true, cancellationReturnableElectronically := false} : Case) == false)

-- other law not satisfied (P01): in addition to satisfying that other law
#guard (electronicRecordMaySubstitute ({satisfiesOtherLaw := false, satisfiesThisTitle := true, cancellationReturnableElectronically := true} : Case) == false)

-- this title not satisfied (P01): in addition to satisfying this title
#guard (electronicRecordMaySubstitute ({satisfiesOtherLaw := true, satisfiesThisTitle := false, cancellationReturnableElectronically := true} : Case) == false)

-- defaults (P01): nothing satisfied
#guard (electronicRecordMaySubstitute ({} : Case) == false)

-- only returnable electronically (P01): other requirements not met
#guard (electronicRecordMaySubstitute ({cancellationReturnableElectronically := true} : Case) == false)

-- no law requires, nothing satisfied, electronic (P01): section does not apply
#guard (electronicRecordMaySubstitute ({otherLawRequiresNotice := false, noticeIsElectronicRecord := true} : Case) == true)

-- neither required nor electronic (P01): section does not apply
#guard (electronicRecordMaySubstitute ({otherLawRequiresNotice := false, noticeIsElectronicRecord := false} : Case) == true)

-- returnable and other law only (P01): this title not satisfied
#guard (electronicRecordMaySubstitute ({satisfiesOtherLaw := true, cancellationReturnableElectronically := true} : Case) == false)

-- both laws met but not returnable, defaults otherwise (P01 P02): cannot be varied; return by electronic means required
#guard (electronicRecordMaySubstitute ({satisfiesOtherLaw := true, satisfiesThisTitle := true} : Case) == false)

end CaliforniaLaw.CIV.S1633_16

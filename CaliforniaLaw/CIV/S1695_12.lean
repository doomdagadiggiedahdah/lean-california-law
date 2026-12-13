/-!
# Civil Code § 1695.12

Status: **passed**

## The law

Stats. 1980, Ch. 423, Sec. 9. In force from 1980-07-11.

**P01** In any transaction in which an equity seller purports to grant a residence in foreclosure to an equity purchaser by any instrument which appears to be an absolute conveyance and reserves to himself or herself or is given by the equity purchaser an option to repurchase, such transaction shall create a presumption affecting the burden of proof, which may be overcome by clear and convincing evidence to the contrary that the transaction is a loan transaction, and the purported absolute conveyance is a mortgage; however, such presumption shall not apply to a bona fide purchaser or encumbrancer for value without notice of a
violation of this chapter, and knowledge on the part of any such person or entity that the property was “residential real property in foreclosure” shall not constitute notice of a violation of this chapter.

**P02** This section shall not be deemed to abrogate any duty of inquiry which exists as to rights or interests of persons in possession of the residential real property in foreclosure.
-/

/-!
## Choices made where the text is open

- Whether the preserved "duty of inquiry" as to persons in possession can amount to notice of a violation (defeating bona fide purchaser status) is left to a court; the rule uses only the header's notice flag.
- The header merges "reserves to himself or herself" and "is given by the equity purchaser" an option into one flag; that merge is accepted.
- Rebuttal by clear and convincing evidence is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says knowing the property was in foreclosure is not notice of a violation. P02 keeps any duty of inquiry about persons in possession. Both are left to how the caller sets hasNoticeOfViolation; nothing in the facts separates foreclosure-only knowledge from inquiry notice through possession.
-/

namespace CaliforniaLaw.CIV.S1695_12

/-- Facts about one transaction and the party relying on or resisting the presumption. -/
structure Case where
  /-- An equity seller purports to grant a residence in foreclosure to an equity purchaser (P01). -/
  residenceInForeclosureGranted : Bool := false
  /-- The instrument appears to be an absolute conveyance (P01). -/
  appearsAbsoluteConveyance : Bool := false
  /-- The equity seller reserved an option to repurchase, or the equity purchaser gave one (P01). -/
  optionToRepurchase : Bool := false
  /-- The party against whom the presumption is raised is a bona fide purchaser or encumbrancer for value (P01). -/
  isBonaFidePurchaserForValue : Bool := false
  /-- That party had notice of a violation of this chapter. Knowing only that the property was residential real property in foreclosure is NOT notice (P01). -/
  hasNoticeOfViolation : Bool := false
  deriving DecidableEq, Repr

/-- True if the presumption (affecting the burden of proof; rebuttable by clear and convincing evidence) that the transaction is a loan and the conveyance a mortgage applies against this party. Does NOT cover whether it is rebutted, or any duty of inquiry of persons in possession (P02). -/
-- "In any transaction in which an equity seller purports to grant a residence in foreclosure to an
-- equity purchaser by any instrument which appears to be an absolute conveyance and reserves ... or is
-- given ... an option to repurchase, such transaction shall create a presumption ... however, such
-- presumption shall not apply to a bona fide purchaser or encumbrancer for value without notice of a
-- violation of this chapter".
-- The carve-out needs BOTH bona fide purchaser for value AND no notice.
def presumptionApplies (c : Case) : Bool :=
  c.residenceInForeclosureGranted && c.appearsAbsoluteConveyance && c.optionToRepurchase &&
    !(c.isBonaFidePurchaserForValue && !c.hasNoticeOfViolation)

#guard presumptionApplies {} = false
#guard presumptionApplies { residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true } = true
#guard presumptionApplies { residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true } = false
#guard presumptionApplies { residenceInForeclosureGranted := true, optionToRepurchase := true } = false
#guard presumptionApplies { appearsAbsoluteConveyance := true, optionToRepurchase := true } = false
#guard presumptionApplies { residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true, isBonaFidePurchaserForValue := true } = false
#guard presumptionApplies { residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true, isBonaFidePurchaserForValue := true, hasNoticeOfViolation := true } = true
#guard presumptionApplies { residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true, hasNoticeOfViolation := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): presumption of loan/mortgage
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true} == true)

-- no grant (P01): needs residence in foreclosure grant
#guard (presumptionApplies {residenceInForeclosureGranted := false, appearsAbsoluteConveyance := true, optionToRepurchase := true} == false)

-- not absolute conveyance (P01): instrument must appear absolute
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := false, optionToRepurchase := true} == false)

-- no option (P01): needs option to repurchase
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := false} == false)

-- BFP without notice (P01): not against BFP without notice
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true, isBonaFidePurchaserForValue := true, hasNoticeOfViolation := false} == false)

-- BFP with notice (P01): exclusion only for those without notice
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true, isBonaFidePurchaserForValue := true, hasNoticeOfViolation := true} == true)

-- notice, not BFP (P01): not a BFP
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, optionToRepurchase := true, isBonaFidePurchaserForValue := false, hasNoticeOfViolation := true} == true)

-- nothing (P01): no transaction
#guard (presumptionApplies {} == false)

-- BFP without notice, no option (P01): both fail
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true, isBonaFidePurchaserForValue := true} == false)

-- BFP with notice, not absolute (P01): instrument must appear absolute
#guard (presumptionApplies {residenceInForeclosureGranted := true, optionToRepurchase := true, isBonaFidePurchaserForValue := true, hasNoticeOfViolation := true} == false)

-- option only (P01): other elements missing
#guard (presumptionApplies {optionToRepurchase := true} == false)

-- grant and conveyance only (P01): no option
#guard (presumptionApplies {residenceInForeclosureGranted := true, appearsAbsoluteConveyance := true} == false)

end CaliforniaLaw.CIV.S1695_12

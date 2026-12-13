/-!
# Business and Professions Code § 17531.1

Status: **passed**

## The law

Stats. 1959, Ch. 823. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Every manufacturer, wholesaler, jobber, distributor, or other person, who packages children’s toys for sale to any retailer, shall clearly state on the outside of the package that the toy is unassembled if such is the case.

**P02** If children’s toys are packaged outside this State, the first wholesaler, jobber, distributor, or other person who has possession or control of the toys in this State in the course of distribution or marketing of such toys for sale to any retailer shall not further distribute or market such toys if they are unassembled unless and until the outside of each package which contains any such toys clearly states that
the toys are unassembled.
-/

/-!
## Choices made where the text is open

- P01: packagerMustLabel returns true whenever the duty applies, even if the package already carries the label. Confirm that "must label" means the duty exists, not that a breach occurred.
- P02: "unless and until" is modelled as the prohibition lifting as soon as the outside states the toys are unassembled.
- Whether P01 binds a packager whose packaging is done outside California (packagedOutsideState true): the section does not limit P01 by place, but P02 handles out-of-state packaging separately.
-/

/-!
## Points a checker marked as unclear or missing

- outsideStatesUnassembled is one Bool for 'each package'. Setting it to true when any package lacks the statement would be a misuse of the field, not a flaw in the logic.
-/

namespace CaliforniaLaw.BPC.S17531_1

/-- Facts about a person handling packaged toys (BPC 17531.1). -/
structure Case where
  /-- The goods are children's toys (P01). -/
  areChildrensToys : Bool := true
  /-- The toys are unassembled (P01, P02). -/
  unassembled : Bool := false
  /-- The person packages the toys for sale to a retailer (manufacturer, wholesaler, jobber, distributor or other) (P01). -/
  packagesForSaleToRetailer : Bool := false
  /-- The toys were packaged outside California (P02). -/
  packagedOutsideState : Bool := false
  /-- The person is the first wholesaler, jobber, distributor or other person with possession or control of the toys in California in the course of distribution or marketing for sale to a retailer (P02). -/
  firstInStateHolder : Bool := false
  /-- The outside of each package clearly states that the toys are unassembled (P01, P02). -/
  outsideStatesUnassembled : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person must clearly state on the outside of the package that the toy is unassembled, as a packager under P01 (toys packaged by the person, unassembled). Does NOT cover the out-of-state first-holder duty. -/
/- "Every manufacturer, wholesaler, jobber, distributor, or other person, who packages children's toys
for sale to any retailer, shall clearly state on the outside of the package that the toy is unassembled
if such is the case." The duty exists whether or not the label is already there. -/
def packagerMustLabel (c : Case) : Bool :=
  c.areChildrensToys && c.packagesForSaleToRetailer && c.unassembled

/-- Whether the person is prohibited right now from further distributing or marketing the toys under P02: packaged out of state, unassembled, person is the first in-state holder, and the outside does not state they are unassembled. -/
/- "If children's toys are packaged outside this State, the first wholesaler ... who has possession or
control of the toys in this State ... shall not further distribute or market such toys if they are
unassembled unless and until the outside of each package ... clearly states that the toys are
unassembled." -/
def furtherDistributionProhibited (c : Case) : Bool :=
  c.areChildrensToys && c.packagedOutsideState && c.unassembled
  && c.firstInStateHolder && !c.outsideStatesUnassembled

#guard packagerMustLabel { packagesForSaleToRetailer := true, unassembled := true } = true
#guard packagerMustLabel { packagesForSaleToRetailer := true, unassembled := false } = false
#guard packagerMustLabel { packagesForSaleToRetailer := false, unassembled := true } = false
#guard packagerMustLabel { packagesForSaleToRetailer := true, unassembled := true, areChildrensToys := false } = false
#guard packagerMustLabel { packagesForSaleToRetailer := true, unassembled := true, outsideStatesUnassembled := true } = true
#guard furtherDistributionProhibited { packagedOutsideState := true, unassembled := true, firstInStateHolder := true } = true
#guard furtherDistributionProhibited { packagedOutsideState := true, unassembled := true, firstInStateHolder := true, outsideStatesUnassembled := true } = false
#guard furtherDistributionProhibited { packagedOutsideState := false, unassembled := true, firstInStateHolder := true } = false
#guard furtherDistributionProhibited { packagedOutsideState := true, unassembled := false, firstInStateHolder := true } = false
#guard furtherDistributionProhibited { packagedOutsideState := true, unassembled := true, firstInStateHolder := false } = false
#guard furtherDistributionProhibited { packagedOutsideState := true, unassembled := true, firstInStateHolder := true, areChildrensToys := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- packager of unassembled toys (P01): must state unassembled
#guard (packagerMustLabel {areChildrensToys := true, unassembled := true, packagesForSaleToRetailer := true} == true)

-- packager of assembled toys (P01): only if such is the case
#guard (packagerMustLabel {areChildrensToys := true, unassembled := false, packagesForSaleToRetailer := true} == false)

-- not a packager (P01): duty is on one who packages for sale to retailer
#guard (packagerMustLabel {areChildrensToys := true, unassembled := true, packagesForSaleToRetailer := false} == false)

-- not children's toys (P01): children's toys only
#guard (packagerMustLabel {areChildrensToys := false, unassembled := true, packagesForSaleToRetailer := true} == false)

-- packager already labels (P01): duty exists whether or not met
#guard (packagerMustLabel {areChildrensToys := true, unassembled := true, packagesForSaleToRetailer := true, outsideStatesUnassembled := true} == true)

-- first in-state holder, unlabeled (P02): shall not further distribute until labeled
#guard (furtherDistributionProhibited {areChildrensToys := true, unassembled := true, packagedOutsideState := true, firstInStateHolder := true, outsideStatesUnassembled := false} == true)

-- first in-state holder, labeled (P02): label present
#guard (furtherDistributionProhibited {areChildrensToys := true, unassembled := true, packagedOutsideState := true, firstInStateHolder := true, outsideStatesUnassembled := true} == false)

-- packaged in state (P02): P02 only for out-of-state packaging
#guard (furtherDistributionProhibited {areChildrensToys := true, unassembled := true, packagedOutsideState := false, firstInStateHolder := true} == false)

-- assembled out-of-state toys (P02): only if unassembled
#guard (furtherDistributionProhibited {areChildrensToys := true, unassembled := false, packagedOutsideState := true, firstInStateHolder := true} == false)

-- not first in-state holder (P02): duty on the first holder
#guard (furtherDistributionProhibited {areChildrensToys := true, unassembled := true, packagedOutsideState := true, firstInStateHolder := false} == false)

-- not children's toys, out of state (P02): children's toys only
#guard (furtherDistributionProhibited {areChildrensToys := false, unassembled := true, packagedOutsideState := true, firstInStateHolder := true} == false)

-- in-state packager is not P02-barred (P01 P02): P01 applies; P02 needs out-of-state packaging
#guard ((packagerMustLabel {unassembled := true, packagesForSaleToRetailer := true, firstInStateHolder := true} && !furtherDistributionProhibited {unassembled := true, packagesForSaleToRetailer := true, firstInStateHolder := true}) == true)

end CaliforniaLaw.BPC.S17531_1

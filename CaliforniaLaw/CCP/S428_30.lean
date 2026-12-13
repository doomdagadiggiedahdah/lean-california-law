/-!
# Code of Civil Procedure § 428.30

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Where a person files a cross-complaint as authorized by Section 428.10, he may unite with the cause of action asserted in the cross-complaint any other causes of action he has against any of the cross-defendants, other than the plaintiff in an eminent domain proceeding, whether or not such cross-defendant is already a party to the action.
-/

/-!
## Points a checker marked as unclear or missing

- 'other than the plaintiff in an eminent domain proceeding' is read as excluding that cross-defendant. Reading it as excluding causes of action in an eminent domain proceeding seems less natural, and the code's reading is fair.
-/

namespace CaliforniaLaw.CCP.S428_30

/-- Facts about one additional cause of action a cross-complainant wants to add (P01). -/
structure Case where
  /-- The person filed a cross-complaint authorized by Section 428.10 (P01). -/
  crossComplaintAuthorized : Bool := true
  /-- The other cause of action is one the cross-complainant has against a cross-defendant (P01). -/
  causeIsAgainstACrossDefendant : Bool := true
  /-- That cross-defendant is the plaintiff in an eminent domain proceeding (P01). -/
  crossDefendantIsEminentDomainPlaintiff : Bool := false
  /-- That cross-defendant is already a party to the action (P01). Irrelevant to the answer. -/
  crossDefendantAlreadyParty : Bool := false
  deriving DecidableEq, Repr

/-- True if the cross-complainant may unite this cause of action with the cross-complaint (P01). Does NOT cover joinder rules from other sections. -/
-- "Where a person files a cross-complaint as authorized by Section 428.10, he may unite
-- with the cause of action asserted in the cross-complaint any other causes of action he
-- has against any of the cross-defendants, other than the plaintiff in an eminent domain
-- proceeding, whether or not such cross-defendant is already a party to the action."
-- "other than ..." attaches to the cross-defendants; "whether or not ... already a party"
-- makes crossDefendantAlreadyParty irrelevant.
def mayUniteCause (c : Case) : Bool :=
  c.crossComplaintAuthorized && c.causeIsAgainstACrossDefendant
    && !c.crossDefendantIsEminentDomainPlaintiff

#guard mayUniteCause {} == true
#guard mayUniteCause { crossDefendantAlreadyParty := true } == true
#guard mayUniteCause { crossDefendantAlreadyParty := false } == true
#guard mayUniteCause { crossDefendantIsEminentDomainPlaintiff := true } == false
#guard mayUniteCause { crossDefendantIsEminentDomainPlaintiff := true, crossDefendantAlreadyParty := true } == false
#guard mayUniteCause { crossComplaintAuthorized := false } == false
#guard mayUniteCause { causeIsAgainstACrossDefendant := false } == false
#guard mayUniteCause { crossComplaintAuthorized := false, causeIsAgainstACrossDefendant := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary cause against cross-defendant (P01): authorized cross-complaint, cause against a cross-defendant
#guard (mayUniteCause {} == true)

-- cross-defendant already a party (P01): whether or not already a party
#guard (mayUniteCause {crossDefendantAlreadyParty := true} == true)

-- cross-defendant not yet a party (P01): whether or not already a party
#guard (mayUniteCause {crossDefendantAlreadyParty := false} == true)

-- eminent domain plaintiff (P01): other than the plaintiff in an eminent domain proceeding
#guard (mayUniteCause {crossDefendantIsEminentDomainPlaintiff := true} == false)

-- eminent domain plaintiff already a party (P01): exclusion applies regardless of party status
#guard (mayUniteCause {crossDefendantIsEminentDomainPlaintiff := true, crossDefendantAlreadyParty := true} == false)

-- cross-complaint not authorized (P01): needs a cross-complaint authorized by 428.10
#guard (mayUniteCause {crossComplaintAuthorized := false} == false)

-- cause not against a cross-defendant (P01): only causes against cross-defendants
#guard (mayUniteCause {causeIsAgainstACrossDefendant := false} == false)

-- not authorized and eminent domain (P01): both conditions fail
#guard (mayUniteCause {crossComplaintAuthorized := false, crossDefendantIsEminentDomainPlaintiff := true} == false)

-- not against cross-defendant, already party (P01): party status does not cure
#guard (mayUniteCause {causeIsAgainstACrossDefendant := false, crossDefendantAlreadyParty := true} == false)

-- not authorized, already party (P01): needs authorized cross-complaint
#guard (mayUniteCause {crossComplaintAuthorized := false, crossDefendantAlreadyParty := true} == false)

-- all failing (P01): every condition fails
#guard (mayUniteCause {crossComplaintAuthorized := false, causeIsAgainstACrossDefendant := false, crossDefendantIsEminentDomainPlaintiff := true} == false)

-- all explicit allowed (P01): all conditions met
#guard (mayUniteCause {crossComplaintAuthorized := true, causeIsAgainstACrossDefendant := true, crossDefendantIsEminentDomainPlaintiff := false, crossDefendantAlreadyParty := true} == true)

end CaliforniaLaw.CCP.S428_30

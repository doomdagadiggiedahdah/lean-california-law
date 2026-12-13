/-!
# Civil Code § 1788.13

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 6 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** No debt collector shall collect or attempt to collect a covered debt by means of the following practices:

**P02** (a) Any communication with the debtor other than in the name either of the debt collector or the person on whose behalf the debt collector is acting.

**P03** (b) Any false representation that any person is an attorney or counselor at law.

**P04** (c) Any communication with a debtor in the name of an attorney or counselor at law or upon stationery or like written instruments bearing the name of the attorney or counselor at law, unless that communication
is by an attorney or counselor at law or shall have been approved or authorized by that attorney or counselor at law.

**P05** (d) The representation that any debt collector is vouched for, bonded by, affiliated with, or is an instrumentality, agent or official of any federal, state or local government or any agency of federal, state or local government, unless the collector is actually employed by the particular governmental agency in question and is acting on behalf of that agency in the debt collection matter.

**P06** (e) The false representation that the covered debt may be increased by the addition of attorney’s fees, investigation fees, service fees, finance charges, or other charges if, in fact, those fees or charges may not legally be added to the existing obligation.

**P07** (f) The false representation that information concerning a debtor’s failure or alleged failure to pay a covered debt has been or is about to be referred to a consumer reporting agency.

**P08** (g) The false representation that a debt collector is a consumer reporting agency.

**P09** (h) The false representation that collection letters, notices or other printed forms are being sent by or on behalf of a claim, credit, audit, or legal department.

**P10** (i) The false representation of the true nature of the business or services being rendered by the debt collector.

**P11** (j) The false representation that a legal proceeding has been, is about
to be, or will be instituted unless payment of a covered debt is made.

**P12** (k) The false representation that a covered debt has been, is about to be, or will be sold, assigned, or referred to a debt collector for collection.
( l ) Any communication by a collection agency to a debtor demanding money unless the claim is actually assigned to the collection agency.
-/

/-!
## Choices made where the text is open

- (a) says "any communication ... other than in the name" of the collector; I treat every such communication as prohibited, with no falsity needed.
- (d): "employed by the agency and acting on behalf of that agency" is held in one header flag (actuallyEmployedByAgency). Header has no separate "acting on behalf" fact.
- (e): I require both a false representation and that the fees may not legally be added.
- (l) is a separate paragraph in the same piece as (k) and does not say "covered debt"; I apply the opening words of P01 to it as well.
- (l) says "collection agency" while the rest says "debt collector"; I treat them as the same actor.
- (i) is a "false representation of the true nature"; I require representationFalse.
- (e) when representationFalse and feesMayLegallyBeAdded disagree (e.g. representationFalse false but fees may not legally be added): P06 defines falsity by the fees not being addable, so which flag controls is unclear.
- (d) when the collector is employed by the agency but not acting on its behalf in this matter: only one flag is given.
-/

/-!
## Points a checker marked as unclear or missing

- For (e) the code requires both representationFalse and !feesMayLegallyBeAdded. If the fees cannot legally be added, a claim that they may be added is false anyway, so the extra flag only matters for inconsistent inputs.
- In (d), being actually employed by the agency and acting on its behalf in the matter are two separate conditions, but the code holds them in one flag (actuallyEmployedByAgency). This is correct as long as the caller sets the flag only when both are true.
-/

namespace CaliforniaLaw.CIV.S1788_13

/-- The kind of practice (P02-P12). -/
inductive ActKind where
  /-- Communication with the debtor not in the name of the collector or the person it acts for (a). -/
  | notInProperName
  /-- Representing that a person is an attorney (b). -/
  | claimsAttorney
  /-- Communication in an attorney's name or on attorney stationery (c). -/
  | attorneyNameComm
  /-- Representing the collector is vouched for or affiliated with a government or agency (d). -/
  | governmentAffiliation
  /-- Representing the debt may be increased by fees or charges (e). -/
  | feesIncrease
  /-- Representing the failure to pay has been or will be referred to a consumer reporting agency (f). -/
  | creditReportReferral
  /-- Representing the collector is a consumer reporting agency (g). -/
  | claimsConsumerReportingAgency
  /-- Representing collection papers come from a claim, credit, audit or legal department (h). -/
  | claimsDepartment
  /-- Misrepresenting the nature of the collector's business or services (i). -/
  | misdescribesBusiness
  /-- Representing a legal proceeding has been or will be instituted unless paid (j). -/
  | legalProceedingThreat
  /-- Representing the debt has been or will be sold, assigned or referred to a collector (k). -/
  | debtSoldOrAssigned
  /-- Communication by a collection agency demanding money (l). -/
  | demandByCollectionAgency
  /-- Any other practice. -/
  | other
  deriving DecidableEq, Repr

/-- One practice by a debt collector toward a debtor. -/
structure Act where
  /-- Kind of practice. -/
  kind : ActKind := ActKind.other
  /-- The debt is a covered debt (P01). -/
  isCoveredDebt : Bool := true
  /-- For the "false representation" kinds, the representation was false (P03, P06-P12). -/
  representationFalse : Bool := false
  /-- Attorney-name communication: made by an attorney, or approved or authorized by the attorney (P04). -/
  byOrAuthorizedByAttorney : Bool := false
  /-- Government affiliation: the collector is actually employed by that agency and acting for it in this matter (P05). -/
  actuallyEmployedByAgency : Bool := false
  /-- Fees representation: those fees or charges may legally be added to the obligation (P06). -/
  feesMayLegallyBeAdded : Bool := false
  /-- Demand by collection agency: the claim is actually assigned to that agency (P12). -/
  claimActuallyAssigned : Bool := false
  deriving DecidableEq, Repr

/-- A debt collector's practices toward a debtor. -/
structure Case where
  /-- The practices to evaluate. -/
  acts : List Act := []
  deriving DecidableEq, Repr

/- P01: "No debt collector shall collect or attempt to collect a covered debt by means of the following practices".
   So every practice below is prohibited only when the debt is a covered debt.
   (a) any communication not in the name of the collector or the person it acts for.
   (b) "Any false representation that any person is an attorney".
   (c) communication in an attorney's name "unless that communication is by an attorney ... or shall have been
       approved or authorized by that attorney".
   (d) representation of government affiliation "unless the collector is actually employed by the particular
       governmental agency ... and is acting on behalf of that agency" (both parts held in one header flag).
   (e) false representation that the debt may be increased "if, in fact, those fees or charges may not legally be
       added": prohibited when the representation is false and the fees may not legally be added.
   (f) to (k) "The false representation that ..." : prohibited when the representation is false.
   (l) "Any communication by a collection agency to a debtor demanding money unless the claim is actually assigned
       to the collection agency." -/
def actProhibited (a : Act) : Bool :=
  a.isCoveredDebt &&
    (match a.kind with
     | ActKind.notInProperName => true
     | ActKind.claimsAttorney => a.representationFalse
     | ActKind.attorneyNameComm => !a.byOrAuthorizedByAttorney
     | ActKind.governmentAffiliation => !a.actuallyEmployedByAgency
     | ActKind.feesIncrease => a.representationFalse && !a.feesMayLegallyBeAdded
     | ActKind.creditReportReferral => a.representationFalse
     | ActKind.claimsConsumerReportingAgency => a.representationFalse
     | ActKind.claimsDepartment => a.representationFalse
     | ActKind.misdescribesBusiness => a.representationFalse
     | ActKind.legalProceedingThreat => a.representationFalse
     | ActKind.debtSoldOrAssigned => a.representationFalse
     | ActKind.demandByCollectionAgency => !a.claimActuallyAssigned
     | ActKind.other => false)

/-- How many of the listed practices are prohibited by this section (P01-P12). Does not cover penalties or damages. -/
def prohibitedCount (c : Case) : Nat :=
  (c.acts.filter actProhibited).length

#guard prohibitedCount {} == 0
#guard prohibitedCount { acts := [{ kind := ActKind.notInProperName }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.notInProperName, isCoveredDebt := false }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.claimsAttorney, representationFalse := true }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.claimsAttorney, representationFalse := false }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.attorneyNameComm, byOrAuthorizedByAttorney := false }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.attorneyNameComm, byOrAuthorizedByAttorney := true }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.governmentAffiliation, actuallyEmployedByAgency := false }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.governmentAffiliation, actuallyEmployedByAgency := true }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.feesIncrease, representationFalse := true, feesMayLegallyBeAdded := false }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.feesIncrease, representationFalse := true, feesMayLegallyBeAdded := true }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.creditReportReferral, representationFalse := true }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.legalProceedingThreat, representationFalse := false }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.debtSoldOrAssigned, representationFalse := true }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.demandByCollectionAgency, claimActuallyAssigned := false }] } == 1
#guard prohibitedCount { acts := [{ kind := ActKind.demandByCollectionAgency, claimActuallyAssigned := true }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.other }] } == 0
#guard prohibitedCount { acts := [{ kind := ActKind.notInProperName }, { kind := ActKind.other }, { kind := ActKind.misdescribesBusiness, representationFalse := true }] } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- empty list (P01): no practices
#guard (prohibitedCount {acts := []} == 0)

-- (a) wrong name (P02): communication not in proper name is prohibited outright
#guard (prohibitedCount {acts := [({kind := ActKind.notInProperName} : Act)]} == 1)

-- (a) but not covered debt (P01 P02): section covers only covered debts
#guard (prohibitedCount {acts := [({kind := ActKind.notInProperName, isCoveredDebt := false} : Act)]} == 0)

-- (b) false attorney claim (P03): false representation that person is an attorney
#guard (prohibitedCount {acts := [({kind := ActKind.claimsAttorney, representationFalse := true} : Act)]} == 1)

-- (b) true attorney claim (P03): only false representations
#guard (prohibitedCount {acts := [({kind := ActKind.claimsAttorney, representationFalse := false} : Act)]} == 0)

-- (c) attorney stationery without authorization (P04): not by or approved by the attorney
#guard (prohibitedCount {acts := [({kind := ActKind.attorneyNameComm, byOrAuthorizedByAttorney := false} : Act)]} == 1)

-- (c) authorized by attorney (P04): exception applies
#guard (prohibitedCount {acts := [({kind := ActKind.attorneyNameComm, byOrAuthorizedByAttorney := true} : Act)]} == 0)

-- (d) government affiliation, not employed (P05): the representation itself is prohibited, falsity not required
#guard (prohibitedCount {acts := [({kind := ActKind.governmentAffiliation, actuallyEmployedByAgency := false} : Act)]} == 1)

-- (d) actually employed by agency (P05): exception applies
#guard (prohibitedCount {acts := [({kind := ActKind.governmentAffiliation, actuallyEmployedByAgency := true} : Act)]} == 0)

-- (e) fees not legally addable (P06): false representation of fees that may not be added
#guard (prohibitedCount {acts := [({kind := ActKind.feesIncrease, representationFalse := true, feesMayLegallyBeAdded := false} : Act)]} == 1)

-- (e) fees legally addable (P06): fees may legally be added
#guard (prohibitedCount {acts := [({kind := ActKind.feesIncrease, representationFalse := false, feesMayLegallyBeAdded := true} : Act)]} == 0)

-- (f) false credit report referral (P07): false representation
#guard (prohibitedCount {acts := [({kind := ActKind.creditReportReferral, representationFalse := true} : Act)]} == 1)

-- (f) true credit report referral (P07): true statement
#guard (prohibitedCount {acts := [({kind := ActKind.creditReportReferral, representationFalse := false} : Act)]} == 0)

-- (g) false claim to be CRA (P08): false representation
#guard (prohibitedCount {acts := [({kind := ActKind.claimsConsumerReportingAgency, representationFalse := true} : Act)]} == 1)

-- (h) false department claim (P09): false representation
#guard (prohibitedCount {acts := [({kind := ActKind.claimsDepartment, representationFalse := true} : Act)]} == 1)

-- (i) misdescribed business (P10): false representation of nature of business
#guard (prohibitedCount {acts := [({kind := ActKind.misdescribesBusiness, representationFalse := true} : Act)]} == 1)

-- (j) false lawsuit threat (P11): false representation
#guard (prohibitedCount {acts := [({kind := ActKind.legalProceedingThreat, representationFalse := true} : Act)]} == 1)

-- (j) true lawsuit statement (P11): true statement
#guard (prohibitedCount {acts := [({kind := ActKind.legalProceedingThreat, representationFalse := false} : Act)]} == 0)

-- (k) false sale of debt (P12): false representation
#guard (prohibitedCount {acts := [({kind := ActKind.debtSoldOrAssigned, representationFalse := true} : Act)]} == 1)

-- (l) demand without assignment (P12): claim not assigned to agency
#guard (prohibitedCount {acts := [({kind := ActKind.demandByCollectionAgency, claimActuallyAssigned := false} : Act)]} == 1)

-- (l) demand with assignment (P12): exception applies
#guard (prohibitedCount {acts := [({kind := ActKind.demandByCollectionAgency, claimActuallyAssigned := true} : Act)]} == 0)

-- other practice (P01): not a listed practice
#guard (prohibitedCount {acts := [({kind := ActKind.other, representationFalse := true} : Act)]} == 0)

-- mixed list counts three (P02 P03 P04 P05 P12): (a), (c), (l) prohibited; true attorney claim, employed agency and non-covered debt are not
#guard (prohibitedCount {acts := [({kind := ActKind.notInProperName} : Act), ({kind := ActKind.claimsAttorney, representationFalse := false} : Act), ({kind := ActKind.attorneyNameComm} : Act), ({kind := ActKind.governmentAffiliation, actuallyEmployedByAgency := true} : Act), ({kind := ActKind.demandByCollectionAgency} : Act), ({kind := ActKind.notInProperName, isCoveredDebt := false} : Act)]} == 3)

end CaliforniaLaw.CIV.S1788_13

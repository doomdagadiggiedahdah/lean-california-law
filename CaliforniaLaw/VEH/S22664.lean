/-!
# Vehicle Code § 22664

Status: **passed**

## The law

Stats. 1976, Ch. 29. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Any licensed dismantler or commercial enterprise acquiring vehicles removed pursuant to such ordinance shall be excused from the reporting requirements of Section 11520; and any fees and penalties which would otherwise be due the Department of Motor Vehicles are hereby waived, provided that a copy of the resolution or order authorizing disposition of the vehicle is retained in the dismantler’s or commercial enterprise’s business records.
-/

/-!
## Choices made where the text is open

- Does the proviso "provided that a copy of the resolution or order ... is retained" limit only the fee and penalty waiver, or also the excuse from Section 11520 reporting? I applied it to both.
- "Such ordinance" refers to text outside this section; the removal fact is taken as given in the header.
- Whether the "provided that a copy ... is retained" proviso conditions the excuse from Section 11520 reporting, or only the fee and penalty waiver (dismantler, removed under ordinance, no copy retained: reportingExcused left out).
-/

/-!
## Points a checker marked as unclear or missing

- the 'provided that' proviso follows the fee-waiver clause after a semicolon. The code applies it to both the reporting excuse and the fee waiver. Reading it as limited to the waiver would make reportingExcused true without the retained copy. Both readings are fair.
-/

namespace CaliforniaLaw.VEH.S22664

/-- A vehicle acquired after removal under a local ordinance (VEH 22664). -/
structure Case where
  /-- The acquirer is a licensed dismantler or a commercial enterprise (P01). -/
  acquirerIsLicensedDismantlerOrCommercialEnterprise : Bool := true
  /-- The vehicle was removed pursuant to "such ordinance", i.e. the ordinance referred to in the preceding section; decided elsewhere, one yes/no (P01). -/
  removedPursuantToOrdinance : Bool := true
  /-- A copy of the resolution or order authorizing disposition of the vehicle is retained in the acquirer's business records (P01). -/
  copyOfAuthorizingResolutionRetained : Bool := false
  deriving DecidableEq, Repr

/-- Whether the acquirer is excused from the reporting requirements of Section 11520 (true = excused). Does NOT cover other duties. -/
/- "Any licensed dismantler or commercial enterprise acquiring vehicles removed pursuant to
   such ordinance shall be excused from the reporting requirements of Section 11520; and any
   fees and penalties ... are hereby waived, provided that a copy of the resolution or order
   authorizing disposition of the vehicle is retained ..."
   Unclear whether "provided that" governs only the waiver or both clauses. Plainest
   cautious reading chosen: it governs both (see the open points above). -/
def reportingExcused (c : Case) : Bool :=
  c.acquirerIsLicensedDismantlerOrCommercialEnterprise && c.removedPursuantToOrdinance &&
    c.copyOfAuthorizingResolutionRetained

/-- Whether fees and penalties otherwise due the Department of Motor Vehicles for the Section 11520 reporting are waived (true = waived). Does NOT give any amount. -/
/- "any fees and penalties which would otherwise be due the Department of Motor Vehicles are
   hereby waived, provided that a copy of the resolution or order ... is retained in the
   dismantler's or commercial enterprise's business records." -/
def dmvFeesAndPenaltiesWaived (c : Case) : Bool :=
  c.acquirerIsLicensedDismantlerOrCommercialEnterprise && c.removedPursuantToOrdinance &&
    c.copyOfAuthorizingResolutionRetained

#guard reportingExcused ({ copyOfAuthorizingResolutionRetained := true } : Case) == true
#guard reportingExcused ({} : Case) == false
#guard reportingExcused ({ copyOfAuthorizingResolutionRetained := true, acquirerIsLicensedDismantlerOrCommercialEnterprise := false } : Case) == false
#guard reportingExcused ({ copyOfAuthorizingResolutionRetained := true, removedPursuantToOrdinance := false } : Case) == false
#guard dmvFeesAndPenaltiesWaived ({ copyOfAuthorizingResolutionRetained := true } : Case) == true
#guard dmvFeesAndPenaltiesWaived ({} : Case) == false
#guard dmvFeesAndPenaltiesWaived ({ copyOfAuthorizingResolutionRetained := true, acquirerIsLicensedDismantlerOrCommercialEnterprise := false } : Case) == false
#guard dmvFeesAndPenaltiesWaived ({ copyOfAuthorizingResolutionRetained := true, removedPursuantToOrdinance := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- excused with copy retained (P01): dismantler, removed under ordinance, proviso met
#guard (reportingExcused {copyOfAuthorizingResolutionRetained := true} == true)

-- not dismantler, copy retained (P01): only dismantlers or commercial enterprises
#guard (reportingExcused {acquirerIsLicensedDismantlerOrCommercialEnterprise := false, copyOfAuthorizingResolutionRetained := true} == false)

-- not dismantler, no copy (P01): wrong acquirer
#guard (reportingExcused {acquirerIsLicensedDismantlerOrCommercialEnterprise := false} == false)

-- not removed under ordinance, copy (P01): vehicle must be removed under such ordinance
#guard (reportingExcused {removedPursuantToOrdinance := false, copyOfAuthorizingResolutionRetained := true} == false)

-- not removed under ordinance, no copy (P01): vehicle must be removed under such ordinance
#guard (reportingExcused {removedPursuantToOrdinance := false} == false)

-- neither, copy (P01): neither condition
#guard (reportingExcused {acquirerIsLicensedDismantlerOrCommercialEnterprise := false, removedPursuantToOrdinance := false, copyOfAuthorizingResolutionRetained := true} == false)

-- neither, no copy (P01): neither condition
#guard (reportingExcused {acquirerIsLicensedDismantlerOrCommercialEnterprise := false, removedPursuantToOrdinance := false} == false)

-- fees waived with copy (P01): proviso met
#guard (dmvFeesAndPenaltiesWaived {copyOfAuthorizingResolutionRetained := true} == true)

-- fees not waived without copy (P01): waiver provided that copy is retained
#guard (dmvFeesAndPenaltiesWaived {copyOfAuthorizingResolutionRetained := false} == false)

-- fees: not dismantler, copy (P01): wrong acquirer
#guard (dmvFeesAndPenaltiesWaived {acquirerIsLicensedDismantlerOrCommercialEnterprise := false, copyOfAuthorizingResolutionRetained := true} == false)

-- fees: not dismantler, no copy (P01): wrong acquirer
#guard (dmvFeesAndPenaltiesWaived {acquirerIsLicensedDismantlerOrCommercialEnterprise := false} == false)

-- fees: not removed under ordinance, copy (P01): not such a vehicle
#guard (dmvFeesAndPenaltiesWaived {removedPursuantToOrdinance := false, copyOfAuthorizingResolutionRetained := true} == false)

-- fees: not removed, no copy (P01): not such a vehicle
#guard (dmvFeesAndPenaltiesWaived {removedPursuantToOrdinance := false} == false)

-- fees: neither, copy (P01): neither condition
#guard (dmvFeesAndPenaltiesWaived {acquirerIsLicensedDismantlerOrCommercialEnterprise := false, removedPursuantToOrdinance := false, copyOfAuthorizingResolutionRetained := true} == false)

-- fees: neither, no copy (P01): neither condition
#guard (dmvFeesAndPenaltiesWaived {acquirerIsLicensedDismantlerOrCommercialEnterprise := false, removedPursuantToOrdinance := false} == false)

end CaliforniaLaw.VEH.S22664

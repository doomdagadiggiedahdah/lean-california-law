/-!
# Vehicle Code § 22655.5

Status: **passed**

## The law

Stats. 1996, Ch. 1142, Sec. 12 (SB 1797, 1995-96 session). In force from 1996-09-30.

**P01** A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may remove a motor vehicle from the highway or from public or private property within the territorial limits in which the officer may act under the following circumstances:

**P02** (a) When any vehicle is found upon a highway or public or private property and a peace officer has probable cause to believe that the vehicle was used as the means of committing a public offense.

**P03** (b) When any vehicle is found upon a highway or public or private property and a peace officer has probable cause to believe that the vehicle is itself evidence which tends to show that a crime has been committed or that the vehicle contains evidence, which cannot readily be removed, which tends to show that a crime has been committed.

**P04** (c) Notwithstanding Section 3068 of the Civil Code or Section 22851 of this code, no lien shall attach to a vehicle removed under this section unless the vehicle was used by the alleged perpetrator of the crime with the express or implied permission of the owner of the vehicle.

**P05** (d) In any prosecution of the crime for which a vehicle was impounded pursuant to this section, the prosecutor may request, and the court may order, the perpetrator of the crime, if convicted, to pay the costs of
towing and storage of the vehicle, and any administrative charges imposed pursuant to Section 22850.5.

**P06** (e) This section shall become operative on January 1, 1993.
-/

/-!
## Choices made where the text is open

- P04 says no lien attaches "unless" the vehicle was used with the owner's permission. I read permission as a necessary condition only; this section does not say a lien does attach when permission exists, and other law may add conditions. lienMayAttach = 1 therefore means "not barred by this section".
- P04 applies to vehicles "removed under this section"; I did not require mayRemoveVehicle = 1 for lienMayAttach.
- "Alleged perpetrator" use with permission is a single flag; who the perpetrator is cannot be checked from the header.
- Whether `lienMayAttach` should return 0 when the vehicle could not lawfully be removed under this section (the function presumes a removed vehicle).
-/

/-!
## Points a checker marked as unclear or missing

- The requirement that the vehicle be a motor vehicle found on a highway or public or private property (P01-P03) has no field and is assumed.
- P05 conviction-based cost recovery is not modelled.
-/

namespace CaliforniaLaw.VEH.S22655_5

/-- A vehicle found on a highway or on public or private property. -/
structure Case where
  /-- The person acting is a peace officer as defined in Penal Code Chapter 4.5 (commencing with Section 830) (P01). -/
  isPeaceOfficer : Bool := false
  /-- The vehicle is within the territorial limits in which the officer may act (P01). -/
  withinOfficerTerritory : Bool := false
  /-- The officer has probable cause to believe the vehicle was used as the means of committing a public offense (P02). -/
  probableCauseUsedToCommitOffense : Bool := false
  /-- The officer has probable cause to believe the vehicle is itself evidence that a crime has been committed (P03). -/
  probableCauseVehicleIsEvidence : Bool := false
  /-- The officer has probable cause to believe the vehicle contains evidence of a crime that cannot readily be removed (P03). -/
  probableCauseContainsEvidenceNotRemovable : Bool := false
  /-- The vehicle was used by the alleged perpetrator with the express or implied permission of the owner (P04). -/
  usedWithOwnerPermission : Bool := false
  deriving DecidableEq, Repr

/-- Whether the officer may remove the vehicle under this section (P01-P03). 1 = yes, 0 = no. Does NOT cover liens or costs. -/
/- "A peace officer ... may remove a motor vehicle from the highway or from public or private property
   within the territorial limits in which the officer may act under the following circumstances:
   (a) ... probable cause to believe that the vehicle was used as the means of committing a public
   offense. (b) ... probable cause to believe that the vehicle is itself evidence ... or that the vehicle
   contains evidence, which cannot readily be removed ..."
   Any one of (a) or (b) suffices; the officer and territory conditions always apply. -/
def mayRemoveVehicle (c : Case) : Nat :=
  if c.isPeaceOfficer && c.withinOfficerTerritory
      && (c.probableCauseUsedToCommitOffense || c.probableCauseVehicleIsEvidence
          || c.probableCauseContainsEvidenceNotRemovable) then 1 else 0

/-- For a vehicle removed under this section, whether a lien may attach (P04): only if the alleged perpetrator used it with the owner's express or implied permission. 1 = may attach, 0 = no lien. Does NOT cover conviction-based towing and storage costs (P05). -/
/- "(c) Notwithstanding Section 3068 of the Civil Code or Section 22851 of this code, no lien shall attach
   to a vehicle removed under this section unless the vehicle was used by the alleged perpetrator of the
   crime with the express or implied permission of the owner of the vehicle."
   Reading: permission is the only condition modelled; other lien law is outside this section. -/
def lienMayAttach (c : Case) : Nat :=
  if c.usedWithOwnerPermission then 1 else 0

def ok : Case :=
  { isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true }

#guard mayRemoveVehicle ok == 1
#guard mayRemoveVehicle { ok with isPeaceOfficer := false } == 0
#guard mayRemoveVehicle { ok with withinOfficerTerritory := false } == 0
#guard mayRemoveVehicle { ok with probableCauseUsedToCommitOffense := false } == 0
#guard mayRemoveVehicle { ok with probableCauseUsedToCommitOffense := false, probableCauseVehicleIsEvidence := true } == 1
#guard mayRemoveVehicle { ok with probableCauseUsedToCommitOffense := false, probableCauseContainsEvidenceNotRemovable := true } == 1
#guard mayRemoveVehicle {} == 0
#guard lienMayAttach {} == 0
#guard lienMayAttach { usedWithOwnerPermission := true } == 1
#guard lienMayAttach { ok with usedWithOwnerPermission := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- used to commit offense (P01 P02): (a)
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true} == 1)

-- vehicle itself evidence (P01 P03): (b)
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseVehicleIsEvidence := true} == 1)

-- contains unremovable evidence (P01 P03): (b)
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseContainsEvidenceNotRemovable := true} == 1)

-- no probable cause (P01): no circumstance
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true} == 0)

-- not a peace officer (P01): only peace officers
#guard (mayRemoveVehicle {withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true} == 0)

-- outside territory (P01): territorial limits
#guard (mayRemoveVehicle {isPeaceOfficer := true, probableCauseUsedToCommitOffense := true} == 0)

-- all probable causes (P02 P03): any suffices
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true, probableCauseVehicleIsEvidence := true, probableCauseContainsEvidenceNotRemovable := true} == 1)

-- not officer, all causes (P01): only peace officers
#guard (mayRemoveVehicle {withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true, probableCauseVehicleIsEvidence := true, probableCauseContainsEvidenceNotRemovable := true} == 0)

-- lien with owner permission (P04): permission given
#guard (lienMayAttach {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true, usedWithOwnerPermission := true} == 1)

-- no lien without permission (P04): e.g. stolen vehicle
#guard (lienMayAttach {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseUsedToCommitOffense := true} == 0)

-- evidence vehicle with permission (P03 P04): permission given
#guard (lienMayAttach {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseVehicleIsEvidence := true, usedWithOwnerPermission := true} == 1)

-- contains evidence without permission (P03 P04): no permission
#guard (lienMayAttach {isPeaceOfficer := true, withinOfficerTerritory := true, probableCauseContainsEvidenceNotRemovable := true} == 0)

end CaliforniaLaw.VEH.S22655_5

/-!
# Code of Civil Procedure § 400

Status: **passed**

## The law

Stats. 1999, Ch. 344, Sec. 10 (SB 210, 1999-00 session). In force from 1999-09-07.

**P01** When an order is made by the superior court granting or denying a motion to change the place of trial, the party aggrieved by the order may, within 20 days after service of a written notice of the order, petition the court of appeal for the district in which the court granting or denying the motion is situated for a writ of mandate requiring trial of the case in the proper court.

**P02** The superior court may, for good cause, and prior to the expiration of the initial 20-day period, extend the time for one additional period not to exceed 10 days.

**P03** The petitioner shall
file a copy of the petition in the trial court immediately after the petition is filed in the court of appeal.

**P04** The court of appeal may stay all proceedings in the case, pending judgment on the petition becoming final.

**P05** The clerk of the court of appeal shall file with the clerk of the trial court, a copy of any final order or final judgment immediately after the order or judgment becomes final.
-/

/-!
## Choices made where the text is open

- "Within 20 days" is read as inclusive: day 20 is still timely, day 21 is late.
- The extension is added to the 20 days (20 plus up to 10 gives at most 30), not counted from the day the extension is granted.
- "Good cause" is a court finding. The header has no separate fact for it, so extensionGranted is taken to mean it was found.
- Only one extension is allowed. The header has one extension field, so a second extension can't be stated.
- Whether the service date or the order date starts the 20 days is taken from the header (service of written notice).
- An extension granted for more than 10 days: the words say "not to exceed 10 days" but do not say whether such an order is cut to 10 or is void; left out.
-/

/-!
## Points a checker marked as unclear or missing

- Good cause for the extension is taken as met whenever extensionGranted is true. 'Within 20 days' is read as inclusive of day 20. Both readings are fair.
- The Case allows only one extension, so the 'one additional period' limit is enforced by the data model and cannot be tested with two extensions. A grant on exactly day 20 depends on how extensionGrantedBeforeExpiry is filled in.
-/

namespace CaliforniaLaw.CCP.S400

/-- Facts about a superior court order granting or denying a motion to change the place of trial, and a petition for writ of mandate. -/
structure Case where
  /-- The superior court granted or denied a motion to change the place of trial, and the petitioner is the aggrieved party (P01). -/
  petitionerAggrievedByOrder : Bool := true
  /-- The superior court extended the time for good cause (P02). -/
  extensionGranted : Bool := false
  /-- The extension was granted before the initial 20-day period expired (P02). Ignored if no extension. -/
  extensionGrantedBeforeExpiry : Bool := true
  /-- Number of days of extension granted, in days (P02). Ignored if no extension. -/
  extensionDays : Nat := 0
  /-- Days from service of written notice of the order until the petition was filed in the court of appeal, in days (P01). -/
  daysFromServiceToPetition : Nat := 0
  deriving DecidableEq, Repr

/-- Last day on which the petition may be filed, as a count of days after service of written notice of the order (P01, P02): 20, plus the extension if validly granted (capped at 10 days; an extension is valid only if granted for good cause before the 20 days expired, and only one is allowed). If the petitioner is not aggrieved, 0.
    Does NOT cover whether the court of appeal grants the writ or stays proceedings. -/
/- "within 20 days after service of a written notice of the order"; "The superior court may, for good cause, and
   prior to the expiration of the initial 20-day period, extend the time for one additional period not to exceed 10 days."
   Good cause is taken as met when extensionGranted is true. -/
def filingDeadlineDays (c : Case) : Nat :=
  if c.petitionerAggrievedByOrder then
    20 + (if c.extensionGranted && c.extensionGrantedBeforeExpiry then Nat.min c.extensionDays 10 else 0)
  else 0

/-- True if the petition was filed within time: petitioner aggrieved and daysFromServiceToPetition is at most the deadline (P01, P02). Does NOT cover the merits or the duty to file a copy in the trial court (P03). -/
/- "the party aggrieved by the order may, within 20 days ... petition the court of appeal". -/
def petitionTimely (c : Case) : Bool :=
  c.petitionerAggrievedByOrder && decide (c.daysFromServiceToPetition ≤ filingDeadlineDays c)

#guard filingDeadlineDays {} == 20
#guard filingDeadlineDays { petitionerAggrievedByOrder := false } == 0
#guard filingDeadlineDays { extensionGranted := true, extensionDays := 10 } == 30
#guard filingDeadlineDays { extensionGranted := true, extensionDays := 11 } == 30
#guard filingDeadlineDays { extensionGranted := true, extensionDays := 5 } == 25
#guard filingDeadlineDays { extensionGranted := true, extensionGrantedBeforeExpiry := false, extensionDays := 10 } == 20
#guard petitionTimely { daysFromServiceToPetition := 20 } == true
#guard petitionTimely { daysFromServiceToPetition := 21 } == false
#guard petitionTimely { daysFromServiceToPetition := 19 } == true
#guard petitionTimely { daysFromServiceToPetition := 30, extensionGranted := true, extensionDays := 10 } == true
#guard petitionTimely { daysFromServiceToPetition := 31, extensionGranted := true, extensionDays := 10 } == false
#guard petitionTimely { daysFromServiceToPetition := 30, extensionGranted := true, extensionDays := 12 } == true
#guard petitionTimely { daysFromServiceToPetition := 0, petitionerAggrievedByOrder := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no extension deadline (P01): within 20 days after service
#guard (filingDeadlineDays {} == 20)

-- 10-day extension (P02): 20 + 10, at the cap
#guard (filingDeadlineDays {extensionGranted := true, extensionDays := 10} == 30)

-- 9-day extension (P02): 20 + 9
#guard (filingDeadlineDays {extensionGranted := true, extensionDays := 9} == 29)

-- 5-day extension (P02): 20 + 5
#guard (filingDeadlineDays {extensionGranted := true, extensionDays := 5} == 25)

-- extension after expiry (P02): extension must be prior to expiry of initial 20 days
#guard (filingDeadlineDays {extensionGranted := true, extensionGrantedBeforeExpiry := false, extensionDays := 10} == 20)

-- days set but no extension (P01 P02): no extension granted
#guard (filingDeadlineDays {extensionGranted := false, extensionDays := 10} == 20)

-- not aggrieved deadline (P01): only the aggrieved party may petition
#guard (filingDeadlineDays {petitionerAggrievedByOrder := false} == 0)

-- day 20 timely (P01): within 20 days
#guard (petitionTimely {daysFromServiceToPetition := 20} == true)

-- day 19 timely (P01): within 20
#guard (petitionTimely {daysFromServiceToPetition := 19} == true)

-- day 21 late (P01): after 20 days
#guard (petitionTimely {daysFromServiceToPetition := 21} == false)

-- day 0 timely (P01): within 20
#guard (petitionTimely {daysFromServiceToPetition := 0} == true)

-- extended, day 30 (P02): 20 + 10
#guard (petitionTimely {extensionGranted := true, extensionDays := 10, daysFromServiceToPetition := 30} == true)

-- extended, day 29 (P02): within 30
#guard (petitionTimely {extensionGranted := true, extensionDays := 10, daysFromServiceToPetition := 29} == true)

-- extended, day 31 (P02): past 30
#guard (petitionTimely {extensionGranted := true, extensionDays := 10, daysFromServiceToPetition := 31} == false)

-- 5-day extension, day 26 (P02): past 25
#guard (petitionTimely {extensionGranted := true, extensionDays := 5, daysFromServiceToPetition := 26} == false)

-- 5-day extension, day 25 (P02): at 25
#guard (petitionTimely {extensionGranted := true, extensionDays := 5, daysFromServiceToPetition := 25} == true)

-- late extension, day 25 (P02): extension invalid, deadline 20
#guard (petitionTimely {extensionGranted := true, extensionGrantedBeforeExpiry := false, extensionDays := 10, daysFromServiceToPetition := 25} == false)

-- not aggrieved, day 5 (P01): only aggrieved party
#guard (petitionTimely {petitionerAggrievedByOrder := false, daysFromServiceToPetition := 5} == false)

end CaliforniaLaw.CCP.S400

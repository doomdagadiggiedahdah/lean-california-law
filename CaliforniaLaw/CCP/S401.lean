/-!
# Code of Civil Procedure § 401

Status: **passed**

## The law

Stats. 1947, Ch. 306. In force from between 1947-01-01 and 1949-01-01 (exact day not in files).

**P01** (1) Whenever it is provided by any law of this State that an action or proceeding against the State or a department, institution, board, commission, bureau, officer or other agency thereof shall or may be commenced in, tried in, or removed to the County of Sacramento, the same may be commenced and tried in any city or city and county of this State in which the Attorney General has an office.

**P02** (2) Whenever it is provided by any law of this State that the State or a department, institution, board, commission, bureau, officer or other agency thereof shall or may commence an action or proceeding
in the County of Sacramento, the same, on motion of the defendants or some of them, shall be removed for trial to the county or city and county in which the Attorney General has an office nearest to the county in which the defendants or some of them reside or have their principal office in this State.
-/

/-!
## Choices made where the text is open

- P01 "may be commenced and tried": read as permissive only; the rule does not say the case must move to an office city.
- P02 "defendants or some of them": read as nearest office over all moving California defendants (as the header fixes); a court might read it differently (for example, nearest to the first mover).
- P02: whether non-moving defendants' residence counts for nearness is left to the header reading (they are ignored).
- Exact in-force date of the 1947 text is not in the files.
- Ties in distance between two Attorney General offices: the section does not say which is "nearest".
-/

/-!
## Points a checker marked as unclear or missing

- P02 'nearest to the county in which the defendants or some of them reside'. The code counts only defendants who moved, and takes the nearest office across all of them. The text doesn't say whose residence controls when several defendants are involved. The code's reading is fair.
- ties between equally near offices go to the first one listed; the text is silent.
-/

namespace CaliforniaLaw.CCP.S401

/-- Whether the State is defendant or plaintiff. -/
inductive Kind where
  /-- An action or proceeding against the State or a department, institution, board, commission, bureau, officer or other agency (P01). -/
  | AgainstState
  /-- An action or proceeding by the State or a department, institution, board, commission, bureau, officer or other agency (P02). -/
  | ByState
  deriving DecidableEq, Repr

/-- One Attorney General office and its distance from a defendant. -/
structure OfficeDistance where
  /-- The county, or city and county, in which the Attorney General has this office (P02). This is the removal destination. -/
  county : String := ""
  /-- Distance in miles from the defendant's county of residence or principal office to this office's county (P02). -/
  miles : Nat := 0
  deriving DecidableEq, Repr

/-- One defendant (P02). -/
structure Defendant where
  /-- The defendant resides or has its principal office in this State (P02). Defendants that do not are ignored for nearness. -/
  inCalifornia : Bool := true
  /-- This defendant moved for removal (P02). -/
  moved : Bool := false
  /-- Every Attorney General office with its distance from this defendant's county (P02). -/
  officeDistances : List OfficeDistance := []
  deriving DecidableEq, Repr

/-- Facts about venue for an action involving the State (P01, P02). -/
structure Case where
  /-- Which kind of action (P01, P02). -/
  kind : Kind := .AgainstState
  /-- Some other law of this State provides that this action shall or may be commenced in, tried in, or removed to Sacramento County (for AgainstState, P01), or that the State shall or may commence it in Sacramento County (for ByState, P02). If false, this section does not apply. -/
  otherLawSacramento : Bool := false
  /-- The State side actually commenced the action in Sacramento County (P02). -/
  commencedInSacramento : Bool := false
  /-- The cities or cities and counties in which the Attorney General has an office (P01). -/
  officeCities : List String := []
  /-- The defendants (P02). -/
  defendants : List Defendant := []
  deriving DecidableEq, Repr

/-- True if the action may be commenced and tried in any city or city and county where the Attorney General has an office (P01): kind AgainstState, another law names Sacramento County, and at least one office exists. Does NOT say whether it must be. -/
-- "the same may be commenced and tried in any city or city and county of this State in which the Attorney General has an office."
def mayUseAgOfficeCity (c : Case) : Bool :=
  c.kind == Kind.AgainstState && c.otherLawSacramento && !c.officeCities.isEmpty

/-- True if the court must, on motion, remove the action for trial elsewhere (P02): kind ByState, another law names Sacramento County, it was commenced there, and at least one defendant moved. -/
-- "the same, on motion of the defendants or some of them, shall be removed for trial to the county ..."
def mustRemove (c : Case) : Bool :=
  c.kind == Kind.ByState && c.otherLawSacramento && c.commencedInSacramento
    && c.defendants.any (fun d => d.moved)

-- Helper: keep the nearer office; ties keep the earlier one.
def nearerOffice (acc : Option OfficeDistance) (o : OfficeDistance) : Option OfficeDistance :=
  match acc with
  | none => some o
  | some a => if o.miles < a.miles then some o else some a

/-- The county or city and county to which a required removal goes (P02): the Attorney General office county nearest (fewest miles; ties to the first listed) to the county of any moving defendant who resides or has its principal office in California. Reading fixed here: only defendants who moved count, and the minimum is taken over all of them. `none` if removal is not required or no such office/defendant exists. -/
-- "removed for trial to the county or city and county in which the Attorney General has an office nearest to the county in which the defendants or some of them reside or have their principal office in this State."
def removalPlace (c : Case) : Option String :=
  if mustRemove c then
    let ds := c.defendants.filter (fun d => d.moved && d.inCalifornia)
    let best := ds.foldl (fun acc d => d.officeDistances.foldl nearerOffice acc) (none : Option OfficeDistance)
    best.map (fun o => o.county)
  else none

#guard mayUseAgOfficeCity { otherLawSacramento := true, officeCities := ["San Francisco"] } = true
#guard mayUseAgOfficeCity { otherLawSacramento := true, officeCities := [] } = false
#guard mayUseAgOfficeCity { otherLawSacramento := false, officeCities := ["San Francisco"] } = false
#guard mayUseAgOfficeCity { kind := Kind.ByState, otherLawSacramento := true, officeCities := ["San Francisco"] } = false
#guard mustRemove { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := true }] } = true
#guard mustRemove { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := false }] } = false
#guard mustRemove { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := false, defendants := [{ moved := true }] } = false
#guard mustRemove { kind := Kind.AgainstState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := true }] } = false
#guard removalPlace { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := true, officeDistances := [{ county := "LA", miles := 50 }, { county := "SD", miles := 50 }] }] } = some "LA"
#guard removalPlace { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := true, officeDistances := [{ county := "LA", miles := 51 }, { county := "SD", miles := 50 }] }] } = some "SD"
#guard removalPlace { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := false, officeDistances := [{ county := "LA", miles := 1 }] }, { moved := true, officeDistances := [{ county := "SD", miles := 90 }] }] } = some "SD"
#guard removalPlace { kind := Kind.ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := true, inCalifornia := false, officeDistances := [{ county := "LA", miles := 1 }] }] } = none
#guard removalPlace { kind := Kind.AgainstState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{ moved := true, officeDistances := [{ county := "LA", miles := 1 }] }] } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- against State, law names Sacramento, AG office exists (P01): may be commenced where AG has an office
#guard (mayUseAgOfficeCity {kind := .AgainstState, otherLawSacramento := true, officeCities := ["Los Angeles"]} == true)

-- against State, no other law (P01): section applies only where a law names Sacramento
#guard (mayUseAgOfficeCity {kind := .AgainstState, otherLawSacramento := false, officeCities := ["Los Angeles"]} == false)

-- against State, no offices (P01): no AG office city
#guard (mayUseAgOfficeCity {kind := .AgainstState, otherLawSacramento := true, officeCities := []} == false)

-- by State, P01 not applicable (P01): P01 is for actions against the State
#guard (mayUseAgOfficeCity {kind := .ByState, otherLawSacramento := true, officeCities := ["Los Angeles"]} == false)

-- must remove on motion (P02): State commenced in Sacramento, defendant moved
#guard (mustRemove {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := true}]} == true)

-- no motion (P02): removal only on motion
#guard (mustRemove {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := false}]} == false)

-- one of several moved (P02): on motion of the defendants or some of them
#guard (mustRemove {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := false}, {moved := true}]} == true)

-- not commenced in Sacramento (P02): removal from Sacramento only
#guard (mustRemove {kind := .ByState, otherLawSacramento := true, commencedInSacramento := false, defendants := [{moved := true}]} == false)

-- no other law (P02): section applies only where a law names Sacramento
#guard (mustRemove {kind := .ByState, otherLawSacramento := false, commencedInSacramento := true, defendants := [{moved := true}]} == false)

-- against State, no removal under P02 (P02): P02 covers actions by the State
#guard (mustRemove {kind := .AgainstState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := true}]} == false)

-- removal to nearest office (P02): 90 < 400
#guard (removalPlace {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := true, officeDistances := [{county := "Los Angeles", miles := 400}, {county := "San Francisco", miles := 90}]}]} == some "San Francisco")

-- no removal, no place (P02): no motion, no removal
#guard (removalPlace {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := false, officeDistances := [{county := "San Francisco", miles := 90}]}]} == (none : Option String))

-- non-moving defendant ignored (P02): header reading: only movers count; 50 < 300
#guard (removalPlace {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := true, officeDistances := [{county := "Los Angeles", miles := 50}, {county := "San Francisco", miles := 300}]}, {moved := false, officeDistances := [{county := "San Francisco", miles := 10}]}]} == some "Los Angeles")

-- two movers, minimum over both (P02): 20 < 50
#guard (removalPlace {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{moved := true, officeDistances := [{county := "Los Angeles", miles := 50}]}, {moved := true, officeDistances := [{county := "San Francisco", miles := 20}]}]} == some "San Francisco")

-- out-of-state mover ignored (P02): nearness measured from county where defendants reside in this State
#guard (removalPlace {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{inCalifornia := false, moved := true, officeDistances := [{county := "San Francisco", miles := 5}]}, {moved := true, officeDistances := [{county := "Los Angeles", miles := 100}]}]} == some "Los Angeles")

-- only mover out of state (P02): no qualifying defendant county
#guard (removalPlace {kind := .ByState, otherLawSacramento := true, commencedInSacramento := true, defendants := [{inCalifornia := false, moved := true, officeDistances := [{county := "San Francisco", miles := 5}]}]} == (none : Option String))

end CaliforniaLaw.CCP.S401

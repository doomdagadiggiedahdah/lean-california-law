/-!
# Labor Code § 1188

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any person aggrieved directly or indirectly by any final rule or regulation of the commission made under this chapter may apply to the commission for a rehearing in respect to any matters determined or covered therein and specified in the application for rehearing within twenty days after the publication thereof.

**P02** The application for rehearing shall be verified and shall state fully the grounds upon which the application for rehearing is based.

**P03** The commission upon considering an application for rehearing may grant the same by order and notice thereof given by mail to the party applying for the rehearing, and fix a time for the rehearing and reconsider its order, rule, or regulation.

**P04** The commission may redetermine the matter upon the record before it and give notice of its redetermination in the same manner as provided for service of an original order, rule, or regulation.

**P05** The commission may deny such rehearing upon the record before it, giving notice of its decision by mail to the applicant therefor.

**P06** Such rehearing is deemed to be denied unless acted upon by the commission within thirty days after being filed.
-/

/-!
## Choices made where the text is open

- "Within twenty days after the publication": I allow day 20 and reject day 21; day 0 is allowed.
- "Within thirty days after being filed": action on day 30 counts, day 31 is too late. If the commission acts after day 30, I treat the rehearing as already deemed denied (status 2). The text does not say whether a late grant is effective.
- Notice by mail to the applicant (P03, P05) is not a fact in the header, so I do not check it.
- P06 says "unless acted upon"; I count any grant or denial within 30 days as action.
- The header has no fact for how publication is dated or whether the rule is "under this chapter" apart from finalRule.
- Commission grants or denies after more than thirty days from filing: whether the deemed denial controls or the late action is effective.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats 'acted upon' as only grant or deny. P04's redetermination follows a grant, so this reading is fair.
-/

namespace CaliforniaLaw.LAB.S1188

/-- What the commission did with the application (P03-P05). -/
inductive CommissionAction where
  /-- No action taken. -/
  | none
  /-- Granted the rehearing by order (P03). -/
  | granted
  /-- Denied the rehearing by notice (P05). -/
  | denied
  deriving DecidableEq, Repr

/-- Facts about one application for rehearing of a final rule or regulation (P01-P06). -/
structure Case where
  /-- The applicant is aggrieved directly or indirectly by the rule (P01). -/
  aggrieved : Bool := true
  /-- The rule or regulation is final and made by the commission under this chapter (P01). -/
  finalRule : Bool := true
  /-- Days from publication of the rule to the application being filed (P01). -/
  daysFromPublicationToApplication : Nat := 0
  /-- The application is verified (P02). -/
  verified : Bool := true
  /-- The application specifies the matters and states fully the grounds (P01, P02). -/
  statesGrounds : Bool := true
  /-- What the commission did (P03-P05). -/
  action : CommissionAction := .none
  /-- Days after filing when the commission acted (P06); ignored if no action. -/
  daysFromFilingToAction : Nat := 0
  /-- Days elapsed since filing as of the time of the question (P06). -/
  daysSinceFiling : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the application is a valid one: aggrieved, final rule, filed within twenty days after publication, verified, and states grounds (P01, P02). -/
-- "Any person aggrieved ... by any final rule or regulation of the commission ... may apply ... within twenty days after the publication thereof."
-- "The application for rehearing shall be verified and shall state fully the grounds"
def applicationValid (c : Case) : Bool :=
  c.aggrieved && c.finalRule && decide (c.daysFromPublicationToApplication ≤ 20) &&
  c.verified && c.statesGrounds

/-- Status of the rehearing: 0 = granted, 1 = denied (expressly), 2 = deemed denied (no action within thirty days after filing), 3 = still pending, 4 = no valid application. Does NOT cover the later outcome of a granted rehearing. -/
-- "Such rehearing is deemed to be denied unless acted upon by the commission within thirty days after being filed."
-- Reading: an action taken on day 30 or earlier counts; an action after day 30 comes too late and the rehearing is deemed denied.
-- With no action, it is pending through day 30 and deemed denied from day 31.
def rehearingStatus (c : Case) : Nat :=
  if !applicationValid c then 4
  else
    match c.action with
    | .none => if 30 < c.daysSinceFiling then 2 else 3
    | .granted => if 30 < c.daysFromFilingToAction then 2 else 0
    | .denied => if 30 < c.daysFromFilingToAction then 2 else 1

-- Tests
#guard applicationValid {} = true
#guard applicationValid { daysFromPublicationToApplication := 20 } = true
#guard applicationValid { daysFromPublicationToApplication := 21 } = false
#guard applicationValid { verified := false } = false
#guard applicationValid { statesGrounds := false } = false
#guard applicationValid { aggrieved := false } = false
#guard applicationValid { finalRule := false } = false
#guard rehearingStatus { daysFromPublicationToApplication := 21 } = 4
#guard rehearingStatus { daysSinceFiling := 30 } = 3
#guard rehearingStatus { daysSinceFiling := 31 } = 2
#guard rehearingStatus { action := .granted, daysFromFilingToAction := 30 } = 0
#guard rehearingStatus { action := .granted, daysFromFilingToAction := 31 } = 2
#guard rehearingStatus { action := .denied, daysFromFilingToAction := 10 } = 1
#guard rehearingStatus { action := .denied, daysFromFilingToAction := 31 } = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid default (P01 P02): all conditions met
#guard (applicationValid {} == true)

-- filed day 20 (P01): within twenty days
#guard (applicationValid {daysFromPublicationToApplication := 20} == true)

-- filed day 19 (P01): within twenty days
#guard (applicationValid {daysFromPublicationToApplication := 19} == true)

-- filed day 21 (P01): late
#guard (applicationValid {daysFromPublicationToApplication := 21} == false)

-- not verified (P02): must be verified
#guard (applicationValid {verified := false} == false)

-- no grounds (P02): must state grounds fully
#guard (applicationValid {statesGrounds := false} == false)

-- not aggrieved (P01): must be aggrieved
#guard (applicationValid {aggrieved := false} == false)

-- not final rule (P01): only final rules
#guard (applicationValid {finalRule := false} == false)

-- late application status (P01): no valid application
#guard (rehearingStatus {daysFromPublicationToApplication := 21, action := .granted, daysFromFilingToAction := 5, daysSinceFiling := 10} == 4)

-- unverified status (P02): no valid application
#guard (rehearingStatus {verified := false, action := .granted, daysFromFilingToAction := 5, daysSinceFiling := 10} == 4)

-- granted day 10 (P03): granted within thirty days
#guard (rehearingStatus {action := .granted, daysFromFilingToAction := 10, daysSinceFiling := 15} == 0)

-- granted day 30 (P03 P06): acted upon within thirty days
#guard (rehearingStatus {action := .granted, daysFromFilingToAction := 30, daysSinceFiling := 40} == 0)

-- denied day 10 (P05): expressly denied
#guard (rehearingStatus {action := .denied, daysFromFilingToAction := 10, daysSinceFiling := 15} == 1)

-- denied day 30 (P05 P06): expressly denied within thirty days
#guard (rehearingStatus {action := .denied, daysFromFilingToAction := 30, daysSinceFiling := 50} == 1)

-- no action day 31 (P06): deemed denied after thirty days
#guard (rehearingStatus {action := .none, daysSinceFiling := 31} == 2)

-- no action day 100 (P06): deemed denied
#guard (rehearingStatus {action := .none, daysSinceFiling := 100} == 2)

-- no action day 30 (P06): thirty days not yet passed
#guard (rehearingStatus {action := .none, daysSinceFiling := 30} == 3)

-- no action day 29 (P06): pending
#guard (rehearingStatus {action := .none, daysSinceFiling := 29} == 3)

-- filed day 20, pending (P01 P06): valid and pending
#guard (rehearingStatus {daysFromPublicationToApplication := 20, action := .none, daysSinceFiling := 5} == 3)

-- filed day 20, no action day 31 (P01 P06): valid and deemed denied
#guard (rehearingStatus {daysFromPublicationToApplication := 20, action := .none, daysSinceFiling := 31} == 2)

end CaliforniaLaw.LAB.S1188

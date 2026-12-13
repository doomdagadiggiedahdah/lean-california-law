/-!
# Civil Code § 1788.207

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** Notwithstanding Section 473.5 of the Code of Civil Procedure, if service of a summons has not resulted in actual notice to a person in time to defend an action brought by a private education lender or a private education loan collector and a default or default judgment has been entered against the person in the action, the person may serve and file a notice of motion and motion to set aside the default or default judgment and for leave to defend the action utilizing the procedures set forth in Section 1788.61.
-/

/-!
## Choices made where the text is open

- "Notwithstanding Section 473.5": I did not model the interaction with CCP 473.5 time limits; the timing limits of Section 1788.61 are also not modelled, as the header says.
-/

namespace CaliforniaLaw.CIV.S1788_207

/-- Facts about one person against whom a default was entered (Civil Code 1788.207). -/
structure Case where
  /-- P01: the action was brought by a private education lender or a private education loan collector. -/
  byPrivateEducationLenderOrCollector : Bool := false
  /-- P01: service of the summons did not result in actual notice to the person in time to defend. -/
  noActualNoticeInTime : Bool := false
  /-- P01: a default or default judgment has been entered against the person. -/
  defaultEntered : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may serve and file a motion to set aside the default or default judgment and for leave to defend, using Section 1788.61 procedures. Does NOT cover whether the court grants the motion or timing limits of Section 1788.61. -/
/- "if service of a summons has not resulted in actual notice to a person in time to defend an action
brought by a private education lender or a private education loan collector and a default or default
judgment has been entered against the person in the action, the person may serve and file a notice
of motion and motion to set aside the default or default judgment" -/
def maySeekSetAside (c : Case) : Bool :=
  c.noActualNoticeInTime && c.byPrivateEducationLenderOrCollector && c.defaultEntered

-- Tests
#guard maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := true, defaultEntered := true } = true
#guard maySeekSetAside { byPrivateEducationLenderOrCollector := false, noActualNoticeInTime := true, defaultEntered := true } = false
#guard maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := false, defaultEntered := true } = false
#guard maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := true, defaultEntered := false } = false
#guard maySeekSetAside {} = false
#guard maySeekSetAside { defaultEntered := true } = false
#guard maySeekSetAside { noActualNoticeInTime := true } = false
#guard maySeekSetAside { byPrivateEducationLenderOrCollector := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): all elements met
#guard (maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := true, defaultEntered := true } == true)

-- not lender action (P01): action must be by lender/collector
#guard (maySeekSetAside { byPrivateEducationLenderOrCollector := false, noActualNoticeInTime := true, defaultEntered := true } == false)

-- had actual notice (P01): requires lack of actual notice
#guard (maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := false, defaultEntered := true } == false)

-- no default (P01): requires default entered
#guard (maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := true, defaultEntered := false } == false)

-- defaults (P01): nothing met
#guard (maySeekSetAside {} == false)

-- only lender (P01): other elements missing
#guard (maySeekSetAside { byPrivateEducationLenderOrCollector := true } == false)

-- only no notice (P01): other elements missing
#guard (maySeekSetAside { noActualNoticeInTime := true } == false)

-- only default (P01): other elements missing
#guard (maySeekSetAside { defaultEntered := true } == false)

-- all, decide (P01): all elements
#guard (decide (maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := true, defaultEntered := true } = true))

-- lender and default, notice received (P01): had actual notice
#guard (decide (maySeekSetAside { byPrivateEducationLenderOrCollector := true, defaultEntered := true } = false))

-- no notice and default, other plaintiff (P01): plaintiff not lender/collector
#guard (decide (maySeekSetAside { noActualNoticeInTime := true, defaultEntered := true } = false))

-- lender and no notice, no default (P01): no default
#guard (decide (maySeekSetAside { byPrivateEducationLenderOrCollector := true, noActualNoticeInTime := true } = false))

end CaliforniaLaw.CIV.S1788_207

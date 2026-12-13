/-!
# Vehicle Code § 22668

Status: **passed**

## The law

Stats. 1976, Ch. 29. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** No local authority whose abandoned vehicle abatement and removal program is administered pursuant to Section 22665 shall be eligible for any disbursement from the Abandoned Vehicle Trust Fund pursuant to Section 22710.
-/

namespace CaliforniaLaw.VEH.S22668

/-- Facts about a local authority (P01). -/
structure Case where
  /-- The local authority's abandoned vehicle abatement and removal program is administered pursuant to Section 22665 (P01). -/
  programAdministeredUnder22665 : Bool := false
  deriving DecidableEq, Repr

/-- True if the section bars the authority from any disbursement from the Abandoned Vehicle Trust Fund under Section 22710 (P01).
False means this section does not bar it; it does NOT mean the authority is eligible under Section 22710. -/
/- "No local authority whose abandoned vehicle abatement and removal program is administered
   pursuant to Section 22665 shall be eligible for any disbursement from the Abandoned Vehicle
   Trust Fund pursuant to Section 22710." -/
def barredFromDisbursement (c : Case) : Bool :=
  c.programAdministeredUnder22665

#guard barredFromDisbursement ({} : Case) == false
#guard barredFromDisbursement ({ programAdministeredUnder22665 := true } : Case) == true
#guard barredFromDisbursement ({ programAdministeredUnder22665 := false } : Case) == false
#guard barredFromDisbursement { programAdministeredUnder22665 := true } == true
#guard barredFromDisbursement { programAdministeredUnder22665 := false } == false
#guard (barredFromDisbursement { programAdministeredUnder22665 := true }) != (barredFromDisbursement {})
#guard !(barredFromDisbursement {})
#guard barredFromDisbursement ⟨true⟩ == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- administered under 22665 (P01): not eligible for any disbursement
#guard (barredFromDisbursement {programAdministeredUnder22665 := true} == true)

-- not administered under 22665 (P01): section does not bar
#guard (barredFromDisbursement {programAdministeredUnder22665 := false} == false)

-- default case (P01): default is not under 22665
#guard (barredFromDisbursement {} == false)

-- administered, decide form (P01): barred
#guard (decide (barredFromDisbursement {programAdministeredUnder22665 := true} = true))

-- not administered, decide form (P01): not barred
#guard (decide (barredFromDisbursement {programAdministeredUnder22665 := false} = false))

-- administered, negation (P01): barred
#guard (!(barredFromDisbursement {programAdministeredUnder22665 := true} == false))

-- not administered, negation (P01): not barred
#guard (!(barredFromDisbursement {programAdministeredUnder22665 := false}))

-- result equals flag (true) (P01): barred
#guard (barredFromDisbursement {programAdministeredUnder22665 := true} == (true : Bool))

-- result equals flag (false) (P01): not barred
#guard (barredFromDisbursement {programAdministeredUnder22665 := false} == (false : Bool))

-- two authorities differ (P01): only 22665 authority barred
#guard (barredFromDisbursement {programAdministeredUnder22665 := true} != barredFromDisbursement {programAdministeredUnder22665 := false})

-- administered, and form (P01): barred vs not barred
#guard (barredFromDisbursement {programAdministeredUnder22665 := true} && !barredFromDisbursement {})

-- administered, or form (P01): default not barred, 22665 barred
#guard (!(barredFromDisbursement {} || !barredFromDisbursement {programAdministeredUnder22665 := true}))

end CaliforniaLaw.VEH.S22668

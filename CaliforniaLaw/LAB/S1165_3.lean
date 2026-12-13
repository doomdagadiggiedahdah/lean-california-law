/-!
# Labor Code § 1165.3

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The service of summons, subpoena, or other legal process of any superior court upon an officer or agent of a labor organization, in his capacity as such, shall constitute service upon the labor organization.
-/

/-!
## Choices made where the text is open

- "of any superior court" could attach only to "other legal process" or to all of summons, subpoena and other process. I applied it to all three.
-/

/-!
## Points a checker marked as unclear or missing

- Whether 'of any superior court' modifies summons and subpoena as well as 'other legal process'. The code applies it to all three, a fair reading.
-/

namespace CaliforniaLaw.LAB.S1165_3

/-- One attempt to serve legal process on a labor organization. -/
structure Case where
  /-- The summons, subpoena, or other legal process was issued by a superior court of California (P01). -/
  isSuperiorCourtProcess : Bool := true
  /-- The person served is an officer or agent of the labor organization (P01). -/
  servedIsOfficerOrAgent : Bool := false
  /-- The person was served in their capacity as officer or agent of the labor organization (P01). -/
  servedInThatCapacity : Bool := false
  deriving DecidableEq, Repr

/- P01: "The service of summons, subpoena, or other legal process of any superior court upon an
   officer or agent of a labor organization, in his capacity as such, shall constitute service
   upon the labor organization."
   "of any superior court" is read as applying to all three kinds of process (flagged). -/
/-- True if the service counts as service upon the labor organization itself (P01). Does NOT cover whether the service was otherwise made in a proper manner. -/
def isServiceOnOrganization (c : Case) : Bool :=
  c.isSuperiorCourtProcess && c.servedIsOfficerOrAgent && c.servedInThatCapacity

#guard isServiceOnOrganization ({} : Case) = false
#guard isServiceOnOrganization { servedIsOfficerOrAgent := true, servedInThatCapacity := true } = true
#guard isServiceOnOrganization { servedIsOfficerOrAgent := true, servedInThatCapacity := false } = false
#guard isServiceOnOrganization { servedIsOfficerOrAgent := false, servedInThatCapacity := true } = false
#guard isServiceOnOrganization { isSuperiorCourtProcess := false, servedIsOfficerOrAgent := true, servedInThatCapacity := true } = false
#guard isServiceOnOrganization { isSuperiorCourtProcess := false } = false
#guard isServiceOnOrganization { servedIsOfficerOrAgent := true } = false
#guard isServiceOnOrganization { servedInThatCapacity := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- officer served in capacity (P01): all conditions met
#guard (isServiceOnOrganization { isSuperiorCourtProcess := true, servedIsOfficerOrAgent := true, servedInThatCapacity := true } == true)

-- officer served personally (P01): must be in capacity as such
#guard (isServiceOnOrganization { isSuperiorCourtProcess := true, servedIsOfficerOrAgent := true, servedInThatCapacity := false } == false)

-- not an officer or agent (P01): must be officer or agent
#guard (isServiceOnOrganization { isSuperiorCourtProcess := true, servedIsOfficerOrAgent := false, servedInThatCapacity := false } == false)

-- non-officer flagged in capacity (P01): must be officer or agent
#guard (isServiceOnOrganization { isSuperiorCourtProcess := true, servedIsOfficerOrAgent := false, servedInThatCapacity := true } == false)

-- not superior court process (P01): only superior court process
#guard (isServiceOnOrganization { isSuperiorCourtProcess := false, servedIsOfficerOrAgent := true, servedInThatCapacity := true } == false)

-- not superior court, not in capacity (P01): two conditions fail
#guard (isServiceOnOrganization { isSuperiorCourtProcess := false, servedIsOfficerOrAgent := true, servedInThatCapacity := false } == false)

-- not superior court, not officer (P01): two conditions fail
#guard (isServiceOnOrganization { isSuperiorCourtProcess := false, servedIsOfficerOrAgent := false, servedInThatCapacity := true } == false)

-- nothing met (P01): no conditions met
#guard (isServiceOnOrganization { isSuperiorCourtProcess := false, servedIsOfficerOrAgent := false, servedInThatCapacity := false } == false)

-- defaults (P01): default person is not an officer
#guard (isServiceOnOrganization {} == false)

-- defaults with officer in capacity (P01): superior court default true
#guard (isServiceOnOrganization { servedIsOfficerOrAgent := true, servedInThatCapacity := true } == true)

-- negated form, officer personally (P01): not in capacity
#guard (!(isServiceOnOrganization { servedIsOfficerOrAgent := true }))

-- decide form (P01): all conditions met
#guard (decide (isServiceOnOrganization { servedIsOfficerOrAgent := true, servedInThatCapacity := true, isSuperiorCourtProcess := true } = true))

end CaliforniaLaw.LAB.S1165_3

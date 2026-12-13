/-!
# Civil Code § 1785.4

Status: **passed**

## The law

Stats. 1975, Ch. 1271. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Nothing in this title shall apply to any person licensed pursuant to the provisions of Chapter 11 (commencing with Section 7500) of Division 3 of the Business and Professions Code, or to any employee of such person, unless such person is employed directly by a consumer credit reporting agency.
-/

/-!
## Choices made where the text is open

- "Unless such person is employed directly by a consumer credit reporting agency": does "such person" mean only the licensee, or also the employee? I applied it to both, as the header says.
- Can a licensee be "employed directly" by an agency while also being licensed? I read it as removing the exemption.
- An employee of a licensee who is themselves employed directly by a consumer credit reporting agency: "unless such person is employed directly" may refer only to the licensee (the employer), not to the employee, so the employee could still be exempt.
- A person who is both licensed and an employee of a licensee and employed directly by an agency: depends on which "such person" the unless clause reaches.
-/

/-!
## Points a checker marked as unclear or missing

- in 'unless such person is employed directly by a consumer credit reporting agency', 'such person' most naturally means the licensee. The code has one field, employedDirectlyByCreditReportingAgency, about the person being asked about. For an employee, that is the employee, not their licensed employer.
- the facts cannot express an employee of a licensee where the licensee (but not the employee) is employed directly by a CCRA. On the licensee reading the exemption would be lost; the code would say the employee is exempt.
-/

namespace CaliforniaLaw.CIV.S1785_4

/-- Facts about one person. -/
structure Case where
  /-- The person is licensed under Chapter 11 (commencing with Section 7500) of Division 3 of the Business and Professions Code (P01). -/
  isLicensedUnderBPCChapter11 : Bool := false
  /-- The person is an employee of someone so licensed (P01). -/
  isEmployeeOfLicensee : Bool := false
  /-- The person is employed directly by a consumer credit reporting agency (P01). -/
  employedDirectlyByCreditReportingAgency : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section exempts the person from the title (the Consumer Credit Reporting Agencies Act): true if licensed or an employee of a licensee, and not employed directly by a consumer credit reporting agency. Does NOT cover whether the title would otherwise apply. -/
/- "Nothing in this title shall apply to any person licensed pursuant to ... Chapter 11 ... or to
   any employee of such person, unless such person is employed directly by a consumer credit
   reporting agency."
   Reading: the "unless" cuts off the exemption for both the licensee and the employee (as the
   header says). -/
def exemptFromTitle (c : Case) : Bool :=
  (c.isLicensedUnderBPCChapter11 || c.isEmployeeOfLicensee) &&
    !c.employedDirectlyByCreditReportingAgency

#guard exemptFromTitle { isLicensedUnderBPCChapter11 := true }
#guard exemptFromTitle { isEmployeeOfLicensee := true }
#guard exemptFromTitle { isLicensedUnderBPCChapter11 := true, isEmployeeOfLicensee := true }
#guard !exemptFromTitle { isLicensedUnderBPCChapter11 := true, employedDirectlyByCreditReportingAgency := true }
#guard !exemptFromTitle { isEmployeeOfLicensee := true, employedDirectlyByCreditReportingAgency := true }
#guard !exemptFromTitle {}
#guard !exemptFromTitle { employedDirectlyByCreditReportingAgency := true }
#guard !exemptFromTitle { isLicensedUnderBPCChapter11 := true, isEmployeeOfLicensee := true, employedDirectlyByCreditReportingAgency := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary person (P01): not licensed and not an employee of a licensee
#guard (exemptFromTitle {} == false)

-- licensee (P01): title does not apply to licensee
#guard (exemptFromTitle {isLicensedUnderBPCChapter11 := true} == true)

-- employee of licensee (P01): title does not apply to employee of licensee
#guard (exemptFromTitle {isEmployeeOfLicensee := true} == true)

-- licensee employed by agency (P01): unless employed directly by a consumer credit reporting agency
#guard (exemptFromTitle {isLicensedUnderBPCChapter11 := true, employedDirectlyByCreditReportingAgency := true} == false)

-- only employed by agency (P01): not a licensee or employee
#guard (exemptFromTitle {employedDirectlyByCreditReportingAgency := true} == false)

-- licensee who is also employee (P01): licensed, not employed by agency
#guard (exemptFromTitle {isLicensedUnderBPCChapter11 := true, isEmployeeOfLicensee := true} == true)

-- licensee via decide (P01): licensed, unless clause not met
#guard (decide (exemptFromTitle {isLicensedUnderBPCChapter11 := true, employedDirectlyByCreditReportingAgency := false} = true))

-- licensee employed by agency negated (P01): unless clause applies
#guard (!(exemptFromTitle {isLicensedUnderBPCChapter11 := true, employedDirectlyByCreditReportingAgency := true}))

-- unless clause flips licensee (P01): direct agency employment removes exemption
#guard (exemptFromTitle {isLicensedUnderBPCChapter11 := true} != exemptFromTitle {isLicensedUnderBPCChapter11 := true, employedDirectlyByCreditReportingAgency := true})

-- employee explicit false agency (P01): employee of licensee
#guard (exemptFromTitle {isEmployeeOfLicensee := true, employedDirectlyByCreditReportingAgency := false} == true)

-- ordinary via decide (P01): no connection to licensee
#guard (decide (exemptFromTitle {isLicensedUnderBPCChapter11 := false, isEmployeeOfLicensee := false} = false))

-- agency employee unlicensed negated (P01): no licence
#guard (!(exemptFromTitle {employedDirectlyByCreditReportingAgency := true}))

end CaliforniaLaw.CIV.S1785_4

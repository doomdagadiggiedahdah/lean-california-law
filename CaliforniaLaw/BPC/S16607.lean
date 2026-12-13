/-!
# Business and Professions Code § 16607

Status: **passed**

## The law

Stats. 1973, Ch. 1116. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** (a) Except as provided in subdivision (b), the customer list, including the names, addresses and identity of all employer customers who have listed job orders with an employment agency within a period of 180 days prior to the separation of an employee from the agency and including the names, addresses and identity of all applicant customers of the employment agency, shall constitute a trade secret and confidential information of, and shall belong to, the employment agency.

**P02** (b) Notwithstanding the provisions of subdivision (a), no liability shall attach to, and no cause of action shall arise from, the use of a customer list of an employment agency by a former employee who enters into business as an employment agency more than one year immediately following termination of his employment.
-/

/-!
## Choices made where the text is open

- "Within a period of 180 days prior to the separation" is read to include exactly 180 days. Confirm.
- "More than one year" is read as strictly after the same calendar date one year later. Exactly one year is not enough. Confirm, and say how a Feb 29 termination date should be handled.
- "Immediately following termination" is unclear. It could mean the business must start with no gap, or it may just mean "after". The plainest reading, "after", was used.
- Header gap: employer customers are tested by the number of days before separation only. It is unclear whether "listed job orders" means the latest listing or any listing within the window. The latest listing was used.
- Employer customer listed exactly 180 days before separation: whether "within a period of 180 days prior" includes day 180.
- Employer customer listed on the same day as separation (0 days): whether a same-day listing is "prior to the separation".
- Termination on February 29 with business start on February 28 or March 1 of the next year: when exactly "one year" ends.
-/

/-!
## Points a checker marked as unclear or missing

- for a termination on Feb 29, the code compares against the invalid date 'Feb 29 of next year'. So a start on Mar 1 counts as more than one year, while a start on Feb 28 does not. Whether the anniversary is Feb 28 or Mar 1 is a fair matter of interpretation.
- 'more than one year immediately following termination' is read as the business starting more than a year after termination. The code's reading is the natural one.
-/

namespace CaliforniaLaw.BPC.S16607

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of customer-list entry (P01). -/
inductive EntryKind where
  /-- Employer customer who listed a job order with the agency (P01). -/
  | employerCustomer
  /-- Applicant customer of the agency (P01). -/
  | applicantCustomer
  deriving DecidableEq, Repr

/-- Facts about an employment agency's customer list entry and a former employee's use of it. -/
structure Case where
  /-- Kind of the entry in the customer list (P01). -/
  kind : EntryKind := .applicantCustomer
  /-- For an employer customer: days between its latest job order listing with the agency and the employee's separation from the agency; 0 means same day (P01). -/
  daysListedBeforeSeparation : Nat := 0
  /-- For an employer customer: the employer listed a job order with the agency at all before the separation (P01). -/
  listedJobOrder : Bool := false
  /-- The person using the list is a former employee of the agency (P02). -/
  isFormerEmployee : Bool := false
  /-- The former employee has entered into business as an employment agency (P02). -/
  enteredEmploymentAgencyBusiness : Bool := false
  /-- Date the employee's employment terminated (P02). -/
  terminationDate : Date := {}
  /-- Date the former employee entered into business as an employment agency (P02). -/
  businessStartDate : Date := {}
  deriving DecidableEq, Repr

/-- True when this list entry is part of the customer list that is the agency's trade secret and confidential information (P01(a)). Applicant customers always count; employer customers count if they listed a job order within 180 days before separation. Does NOT cover the exception in (b) or any remedy. -/
/- P01: "(a) Except as provided in subdivision (b), the customer list, including the names, addresses and identity of all
   employer customers who have listed job orders with an employment agency within a period of 180 days prior to the
   separation of an employee from the agency and including the names, addresses and identity of all applicant customers
   of the employment agency, shall constitute a trade secret and confidential information of, and shall belong to, the
   employment agency."
   Reading: "within 180 days" includes exactly 180 days. -/
def entryIsAgencyTradeSecret (c : Case) : Bool :=
  match c.kind with
  | EntryKind.applicantCustomer => true
  | EntryKind.employerCustomer => c.listedJobOrder && decide (c.daysListedBeforeSeparation ≤ 180)

/-- Helper: date `a` is strictly later than date `b`. -/
def dateGt (a b : Date) : Bool :=
  decide (a.year > b.year)
    || (decide (a.year = b.year)
        && (decide (a.month > b.month)
            || (decide (a.month = b.month) && decide (a.day > b.day))))

/-- True when no liability or cause of action arises from the former employee's use of the list because the former employee entered business as an employment agency MORE than one year (calendar) after termination (P02). Does NOT cover liability on other grounds. -/
/- P02: "(b) Notwithstanding the provisions of subdivision (a), no liability shall attach to, and no cause of action shall
   arise from, the use of a customer list of an employment agency by a former employee who enters into business as an
   employment agency more than one year immediately following termination of his employment."
   Reading: start date must be strictly after the same month and day one year after termination (exactly one year is
   not "more than"). A Feb 29 termination is compared with Feb 29 of the next year as an ordering only. -/
def useIsFreeOfLiability (c : Case) : Bool :=
  c.isFormerEmployee && c.enteredEmploymentAgencyBusiness
    && dateGt c.businessStartDate
         { year := c.terminationDate.year + 1, month := c.terminationDate.month, day := c.terminationDate.day }

#guard entryIsAgencyTradeSecret {} == true
#guard entryIsAgencyTradeSecret { kind := .employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 180 } == true
#guard entryIsAgencyTradeSecret { kind := .employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 181 } == false
#guard entryIsAgencyTradeSecret { kind := .employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 179 } == true
#guard entryIsAgencyTradeSecret { kind := .employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 0 } == true
#guard entryIsAgencyTradeSecret { kind := .employerCustomer, listedJobOrder := false, daysListedBeforeSeparation := 10 } == false
#guard useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 1 }, businessStartDate := { year := 2021, month := 3, day := 2 } } == true
#guard useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 1 }, businessStartDate := { year := 2021, month := 3, day := 1 } } == false
#guard useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 1 }, businessStartDate := { year := 2021, month := 2, day := 28 } } == false
#guard useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 1 }, businessStartDate := { year := 2022, month := 1, day := 1 } } == true
#guard useIsFreeOfLiability { isFormerEmployee := false, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 1 }, businessStartDate := { year := 2025, month := 1, day := 1 } } == false
#guard useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := false, terminationDate := { year := 2020, month := 3, day := 1 }, businessStartDate := { year := 2025, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- applicant customer (P01): all applicant customers
#guard (entryIsAgencyTradeSecret { kind := EntryKind.applicantCustomer } == true)

-- applicant customer, long ago (P01): 180-day limit only for employer customers
#guard (entryIsAgencyTradeSecret { kind := EntryKind.applicantCustomer, daysListedBeforeSeparation := 1000 } == true)

-- employer listed 179 days before (P01): within 180 days
#guard (entryIsAgencyTradeSecret { kind := EntryKind.employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 179 } == true)

-- employer listed 181 days before (P01): outside 180 days
#guard (entryIsAgencyTradeSecret { kind := EntryKind.employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 181 } == false)

-- employer listed 30 days before (P01): within 180 days
#guard (entryIsAgencyTradeSecret { kind := EntryKind.employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 30 } == true)

-- employer never listed job order (P01): must have listed job orders
#guard (entryIsAgencyTradeSecret { kind := EntryKind.employerCustomer, listedJobOrder := false, daysListedBeforeSeparation := 30 } == false)

-- employer listed 400 days before (P01): outside 180 days
#guard (entryIsAgencyTradeSecret { kind := EntryKind.employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 400 } == false)

-- free: started one year and one day after (P02): more than one year after termination
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 15 }, businessStartDate := { year := 2021, month := 3, day := 16 } } == true)

-- exactly one year (P02): not more than one year
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 15 }, businessStartDate := { year := 2021, month := 3, day := 15 } } == false)

-- one day short of a year (P02): less than one year
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 15 }, businessStartDate := { year := 2021, month := 3, day := 14 } } == false)

-- two years later (P02): more than one year
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2018, month := 6, day := 1 }, businessStartDate := { year := 2020, month := 6, day := 1 } } == true)

-- six months later (P02): less than one year
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 1, day := 10 }, businessStartDate := { year := 2020, month := 7, day := 10 } } == false)

-- next month next year (P02): more than one year
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 3, day := 15 }, businessStartDate := { year := 2021, month := 4, day := 1 } } == true)

-- not a former employee (P02): only former employees
#guard (useIsFreeOfLiability { isFormerEmployee := false, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2018, month := 6, day := 1 }, businessStartDate := { year := 2020, month := 6, day := 1 } } == false)

-- not in agency business (P02): must enter business as employment agency
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := false, terminationDate := { year := 2018, month := 6, day := 1 }, businessStartDate := { year := 2020, month := 6, day := 1 } } == false)

-- free regardless of entry kind (P01 P02): notwithstanding subdivision (a)
#guard (useIsFreeOfLiability { kind := EntryKind.employerCustomer, listedJobOrder := true, daysListedBeforeSeparation := 10, isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2018, month := 6, day := 1 }, businessStartDate := { year := 2020, month := 6, day := 1 } } == true)

-- started before termination (P02): not more than a year following termination
#guard (useIsFreeOfLiability { isFormerEmployee := true, enteredEmploymentAgencyBusiness := true, terminationDate := { year := 2020, month := 6, day := 1 }, businessStartDate := { year := 2019, month := 6, day := 1 } } == false)

end CaliforniaLaw.BPC.S16607

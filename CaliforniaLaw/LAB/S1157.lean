/-!
# Labor Code § 1157

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 12 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) All agricultural employees of the employer whose names appear on the payroll applicable to the payroll period immediately preceding the filing of a petition under this chapter shall be eligible to vote or have their submitted authorization card or other proof of support deemed valid.

**P02** An economic striker shall be eligible to vote or have their authorization card or other proof of support deemed valid under such regulations as the board shall find are consistent with the purposes and provisions of this part in any election or certification proceeding, provided that the striker who has been permanently replaced shall not be eligible to vote in any election conducted more than 12 months after the commencement of the strike or to submit an authorization card or other proof of support after this time.

**P03** (b) In the case of elections conducted within 18 months of the effective date of this part which involve labor disputes which commenced prior to such effective date, the board shall have the jurisdiction to adopt fair, equitable, and appropriate eligibility rules, which shall effectuate the policies of this part, with respect to the eligibility of economic strikers who were paid for work performed or for paid vacation during the payroll period immediately preceding the expiration of a collective-bargaining agreement or the commencement of a strike; provided, however, that in no event
shall the board afford eligibility to any such striker who has not performed any services for the employer during the 36-month period immediately preceding the effective date of this part.

**P04** (c) This section shall remain in effect only until January 1, 2028, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P01 vs P02: a striker who is also on the preceding payroll — is that person eligible by P01, or does P02 send the question to the board? I made payroll eligibility win, except for a permanently replaced striker past 12 months, who is not eligible.
- P03: a transition-period striker with no services in the 36 months is not eligible even if on the payroll? I let payroll eligibility (P01) win; the P03 bar applies only to strikers not otherwise eligible.
- A person who is not on the payroll and not a striker is treated as not eligible; the section does not say so expressly.
- The cutoff compares strictly later than the same month and day one year after the strike start; for a strike starting 29 February this compares against 29 February of the next year, which may not exist.
- For card validity the repeal check uses the card submission date, and the replaced-striker cutoff also uses the card submission date.
- The effective date of "this part" is not in the header; the P03 facts are taken as given booleans.
- A person who is neither on the preceding payroll nor an economic striker: P01 says who is eligible but does not say others are ineligible.
- A person who is both on the preceding payroll and a permanently replaced striker more than 12 months after the strike: P01 says eligible, P02 says not eligible.
- Transition-period (P03) striker who was not paid in the relevant payroll period and performed no services in the 36 months: the "no event" bar refers to "such" (paid) strikers.
- Whether P03's transition rule and its 36-month bar also govern authorization cards (P03 speaks only of elections).
- Transition-period striker who is permanently replaced and the election is more than 12 months after the strike: P02's fixed bar vs. P03's board jurisdiction.
- Agricultural-employee flag false but name on payroll: P01's wording requires both, but status of non-agricultural workers is not otherwise addressed.
-/

/-!
## Points a checker marked as unclear or missing

- A permanently replaced striker still on the pre-petition payroll gets the P02 cutoff before P01 eligibility. The code's ordering is a fair way to reconcile P01 and the P02 proviso.
- P01 only says payroll employees ARE eligible. Returning notEligible for a non-striker not on the payroll is an inference, not stated text.
- '12 months after' is computed as the same calendar day one year later, and a Feb 29 start gives a non-existent date key. The effect at the boundary is negligible.
-/

namespace CaliforniaLaw.LAB.S1157

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2027. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Outcome of an eligibility question. -/
inductive Eligibility where
  /-- Person is eligible. -/
  | eligible
  /-- Person is not eligible. -/
  | notEligible
  /-- The section leaves it to board rules (P02 board regulations, P03 board's discretionary eligibility rules), so no fixed answer. -/
  | boardDecides
  /-- The section is repealed on 2028-01-01 (P04) and the act falls on or after that date, so it gives no answer. -/
  | sectionNotInEffect
  deriving DecidableEq, Repr

/-- One person's situation in an agricultural labor election or certification proceeding. -/
structure Case where
  /-- Date of the election being asked about (P01, P02, P04). -/
  electionDate : Date := { year := 2025, month := 1, day := 1 }
  /-- Date the person's authorization card or other proof of support was submitted (P02, P04). -/
  cardSubmissionDate : Date := { year := 2025, month := 1, day := 1 }
  /-- The person is an agricultural employee of the employer (P01). -/
  isAgriculturalEmployee : Bool := true
  /-- The person's name appears on the employer's payroll for the payroll period immediately preceding the filing of the petition (P01). -/
  onPayrollPrecedingPetition : Bool := false
  /-- The person is an economic striker (P02). -/
  isEconomicStriker : Bool := false
  /-- The striker has been permanently replaced (P02). -/
  permanentlyReplaced : Bool := false
  /-- Date the strike commenced; used for the 12-month cutoffs. "More than 12 months after" means strictly later than the same day-of-month 12 months after this date (P02). -/
  strikeStartDate : Date := { year := 2024, month := 1, day := 1 }
  /-- The election is conducted within 18 months of the effective date of the part and involves a labor dispute that began before that effective date (P03). -/
  withinTransitionRule : Bool := false
  /-- The striker was paid for work performed or paid vacation during the payroll period immediately preceding expiration of the collective-bargaining agreement or the start of the strike (P03). -/
  paidInPayrollPeriodBeforeExpirationOrStrike : Bool := false
  /-- The striker performed any services for the employer during the 36 months immediately preceding the effective date of the part (P03). -/
  performedServicesIn36MonthsBeforeEffectiveDate : Bool := false
  deriving DecidableEq, Repr

/-- Sortable number for a date (year, month, day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- The same day-of-month 12 months after the strike started, as a sortable number. -/
def cutoffKey (s : Date) : Nat := (s.year + 1) * 10000 + s.month * 100 + s.day

/- Core logic, applied to the date of the act (election date or card submission date).
   P04: "This section shall remain in effect only until January 1, 2028, and as of that date is
   repealed." So on or after 2028-01-01 there is no answer.
   P02: "the striker who has been permanently replaced shall not be eligible to vote in any election
   conducted more than 12 months after the commencement of the strike or to submit an authorization
   card ... after this time."
   P01: "All agricultural employees of the employer whose names appear on the payroll applicable to
   the payroll period immediately preceding the filing of a petition ... shall be eligible".
   P02: "An economic striker shall be eligible ... under such regulations as the board shall find" ->
   boardDecides.
   P03: the board has jurisdiction over certain transition strikers "provided, however, that in no
   event shall the board afford eligibility to any such striker who has not performed any services
   for the employer during the 36-month period" -> notEligible.
   Order chosen (flagged in the open points above): repeal, permanent-replacement cutoff, payroll eligibility,
   then striker rules, else not eligible. -/
def eligibilityAt (c : Case) (d : Date) : Eligibility :=
  if dateKey d ≥ 20280101 then Eligibility.sectionNotInEffect
  else if c.isEconomicStriker && c.permanentlyReplaced && decide (dateKey d > cutoffKey c.strikeStartDate) then
    Eligibility.notEligible
  else if c.isAgriculturalEmployee && c.onPayrollPrecedingPetition then Eligibility.eligible
  else if c.isEconomicStriker then
    (if c.withinTransitionRule && c.paidInPayrollPeriodBeforeExpirationOrStrike &&
        !c.performedServicesIn36MonthsBeforeEffectiveDate then Eligibility.notEligible
     else Eligibility.boardDecides)
  else Eligibility.notEligible

/-- Whether the person is eligible to VOTE in the election held on electionDate (P01-P04). A permanently replaced striker is not eligible if electionDate is more than 12 months after strikeStartDate. Board-rule cases return boardDecides. Does NOT cover authorization-card validity. -/
def voteEligibility (c : Case) : Eligibility := eligibilityAt c c.electionDate

/-- Whether the person's authorization card or other proof of support, submitted on cardSubmissionDate, is deemed VALID (P01-P04). A permanently replaced striker cannot submit one more than 12 months after strikeStartDate. Board-rule cases return boardDecides. Does NOT cover voting. -/
def cardEligibility (c : Case) : Eligibility := eligibilityAt c c.cardSubmissionDate

#guard voteEligibility { onPayrollPrecedingPetition := true } = Eligibility.eligible
#guard voteEligibility ({} : Case) = Eligibility.notEligible
#guard voteEligibility { onPayrollPrecedingPetition := true, electionDate := { year := 2027, month := 12, day := 31 } } = Eligibility.eligible
#guard voteEligibility { onPayrollPrecedingPetition := true, electionDate := { year := 2028, month := 1, day := 1 } } = Eligibility.sectionNotInEffect
#guard voteEligibility { isEconomicStriker := true } = Eligibility.boardDecides
#guard voteEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2026, month := 1, day := 15 }, electionDate := { year := 2027, month := 1, day := 15 } } = Eligibility.boardDecides
#guard voteEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2026, month := 1, day := 15 }, electionDate := { year := 2027, month := 1, day := 16 } } = Eligibility.notEligible
#guard voteEligibility { isEconomicStriker := true, permanentlyReplaced := false, strikeStartDate := { year := 2026, month := 1, day := 15 }, electionDate := { year := 2027, month := 1, day := 16 } } = Eligibility.boardDecides
#guard cardEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2026, month := 1, day := 15 }, cardSubmissionDate := { year := 2027, month := 1, day := 16 } } = Eligibility.notEligible
#guard cardEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2026, month := 1, day := 15 }, cardSubmissionDate := { year := 2027, month := 1, day := 14 } } = Eligibility.boardDecides
#guard cardEligibility { onPayrollPrecedingPetition := true, cardSubmissionDate := { year := 2028, month := 3, day := 1 } } = Eligibility.sectionNotInEffect
#guard voteEligibility { isEconomicStriker := true, withinTransitionRule := true, paidInPayrollPeriodBeforeExpirationOrStrike := true } = Eligibility.notEligible
#guard voteEligibility { isEconomicStriker := true, withinTransitionRule := true, paidInPayrollPeriodBeforeExpirationOrStrike := true, performedServicesIn36MonthsBeforeEffectiveDate := true } = Eligibility.boardDecides

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee on payroll votes (P01): name on preceding payroll
#guard (voteEligibility { onPayrollPrecedingPetition := true } == Eligibility.eligible)

-- employee on payroll card valid (P01): card deemed valid
#guard (cardEligibility { onPayrollPrecedingPetition := true } == Eligibility.eligible)

-- election on 2027-12-31 (P01 P04): still in effect
#guard (voteEligibility { onPayrollPrecedingPetition := true, electionDate := { year := 2027, month := 12, day := 31 } } == Eligibility.eligible)

-- election on 2028-01-01 (P04): repealed as of that date
#guard (voteEligibility { onPayrollPrecedingPetition := true, electionDate := { year := 2028, month := 1, day := 1 } } == Eligibility.sectionNotInEffect)

-- card on 2028-01-01 (P04): repealed as of that date
#guard (cardEligibility { onPayrollPrecedingPetition := true, cardSubmissionDate := { year := 2028, month := 1, day := 1 } } == Eligibility.sectionNotInEffect)

-- unreplaced striker (P02): under board regulations
#guard (voteEligibility { isEconomicStriker := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2025, month := 1, day := 1 } } == Eligibility.boardDecides)

-- unreplaced striker long after (P02): 12-month cutoff only for permanently replaced
#guard (voteEligibility { isEconomicStriker := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2026, month := 6, day := 1 } } == Eligibility.boardDecides)

-- replaced striker exactly 12 months (P02): not more than 12 months
#guard (voteEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2025, month := 3, day := 15 } } == Eligibility.boardDecides)

-- replaced striker one day before 12 months (P02): within 12 months
#guard (voteEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2025, month := 3, day := 14 } } == Eligibility.boardDecides)

-- replaced striker 12 months and a day (P02): more than 12 months
#guard (voteEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2025, month := 3, day := 16 } } == Eligibility.notEligible)

-- replaced striker card exactly 12 months (P02): not more than 12 months
#guard (cardEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, cardSubmissionDate := { year := 2025, month := 3, day := 15 } } == Eligibility.boardDecides)

-- replaced striker card after 12 months (P02): submitted after this time
#guard (cardEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, cardSubmissionDate := { year := 2025, month := 3, day := 16 } } == Eligibility.notEligible)

-- replaced striker card later year (P02): more than 12 months
#guard (cardEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, cardSubmissionDate := { year := 2026, month := 1, day := 1 } } == Eligibility.notEligible)

-- replaced striker voting late but card early (P02): card judged by its submission date
#guard (cardEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, cardSubmissionDate := { year := 2024, month := 6, day := 1 }, electionDate := { year := 2025, month := 6, day := 1 } } == Eligibility.boardDecides)

-- replaced striker card late but vote early (P02): vote judged by election date
#guard (voteEligibility { isEconomicStriker := true, permanentlyReplaced := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, cardSubmissionDate := { year := 2025, month := 6, day := 1 }, electionDate := { year := 2024, month := 6, day := 1 } } == Eligibility.boardDecides)

-- transition striker with no services in 36 months (P03): in no event eligible
#guard (voteEligibility { isEconomicStriker := true, withinTransitionRule := true, paidInPayrollPeriodBeforeExpirationOrStrike := true, performedServicesIn36MonthsBeforeEffectiveDate := false, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2024, month := 6, day := 1 } } == Eligibility.notEligible)

-- transition striker with services (P03): board adopts eligibility rules
#guard (voteEligibility { isEconomicStriker := true, withinTransitionRule := true, paidInPayrollPeriodBeforeExpirationOrStrike := true, performedServicesIn36MonthsBeforeEffectiveDate := true, strikeStartDate := { year := 2024, month := 3, day := 15 }, electionDate := { year := 2024, month := 6, day := 1 } } == Eligibility.boardDecides)

end CaliforniaLaw.LAB.S1157

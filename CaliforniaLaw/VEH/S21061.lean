/-!
# Vehicle Code § 21061

Status: **passed**

## The law

Stats. 1986, Ch. 304, Sec. 3. In force from 1987-07-01.

**P01** (a) In addition to any action prescribed in Division 17 (commencing with Section 40000.1), a traffic officer may issue a notice of reexamination to any person who violates any provision of this division and who, at the time of the violation, exhibits evidence of incapacity to the traffic officer which leads the traffic officer to reasonably believe that the person is incapable of operating a motor vehicle in a manner so as not to present a clear or potential danger of risk of injury to that person or others if that person is permitted to resume operation of a motor vehicle.

**P02** (b) For purposes of this section, “evidence of incapacity” means evidence, other than violations of this division, of serious physical injury or illness or mental impairment or disorientation which is apparent to the traffic officer and which presents a clear or potential danger or risk of injury to the person or others if that person is permitted to resume operation of a motor vehicle.
-/

/-!
## Choices made where the text is open

- P01: whether the officer's belief is "reasonable", and whether the danger is "clear or potential", is for a court; both come in as flags.
- P01 says "may issue", so I return only whether the officer is permitted, not whether the officer must.
-/

/-!
## Points a checker marked as unclear or missing

- How far 'serious' and 'other than violations' reach is folded into the showsInjuryIllnessOrImpairment flag, so the caller must judge it.
-/

namespace CaliforniaLaw.VEH.S21061

/-- Facts about a traffic stop (P01-P02). -/
structure Case where
  /-- The issuer is a traffic officer (P01). -/
  issuerIsTrafficOfficer : Bool := true
  /-- The person violated a provision of this division (Division 11, Vehicle Code) (P01). -/
  violatedThisDivision : Bool := false
  /-- At the time, the person showed evidence, other than the violations themselves, of serious physical injury or illness, or mental impairment or disorientation (P02). -/
  showsInjuryIllnessOrImpairment : Bool := false
  /-- That evidence is apparent to the traffic officer (P02). -/
  apparentToOfficer : Bool := false
  /-- The evidence presents a clear or potential danger or risk of injury to the person or others if the person resumes driving (P02). -/
  presentsDanger : Bool := false
  /-- The evidence leads the officer to reasonably believe the person is incapable of driving without clear or potential danger (P01). -/
  officerReasonablyBelievesIncapable : Bool := false
  deriving DecidableEq, Repr

/-- True when the officer may issue a notice of reexamination (P01-P02). Does NOT cover other actions under Division 17. -/
-- P01: "a traffic officer may issue a notice of reexamination to any person who violates any provision of this division and who, at the time of the violation, exhibits evidence of incapacity ... which leads the traffic officer to reasonably believe that the person is incapable of operating a motor vehicle ..."
-- P02: "'evidence of incapacity' means evidence, other than violations of this division, of serious physical injury or illness or mental impairment or disorientation which is apparent to the traffic officer and which presents a clear or potential danger or risk of injury"
def mayIssueReexamination (c : Case) : Bool :=
  c.issuerIsTrafficOfficer && c.violatedThisDivision && c.showsInjuryIllnessOrImpairment &&
    c.apparentToOfficer && c.presentsDanger && c.officerReasonablyBelievesIncapable

#guard mayIssueReexamination { violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true }
#guard !mayIssueReexamination {}
#guard !mayIssueReexamination { issuerIsTrafficOfficer := false, violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true }
#guard !mayIssueReexamination { violatedThisDivision := false, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true }
#guard !mayIssueReexamination { violatedThisDivision := true, showsInjuryIllnessOrImpairment := false, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true }
#guard !mayIssueReexamination { violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := false, presentsDanger := true, officerReasonablyBelievesIncapable := true }
#guard !mayIssueReexamination { violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := false, officerReasonablyBelievesIncapable := true }
#guard !mayIssueReexamination { violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): every element present
#guard (mayIssueReexamination {violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true} == true)

-- no violation (P01): must violate the division
#guard (mayIssueReexamination {violatedThisDivision := false, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true} == false)

-- no injury or impairment (P02): no evidence of incapacity
#guard (mayIssueReexamination {violatedThisDivision := true, showsInjuryIllnessOrImpairment := false, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true} == false)

-- not apparent (P02): must be apparent to officer
#guard (mayIssueReexamination {violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := false, presentsDanger := true, officerReasonablyBelievesIncapable := true} == false)

-- no danger (P02): must present danger
#guard (mayIssueReexamination {violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := false, officerReasonablyBelievesIncapable := true} == false)

-- no reasonable belief (P01): officer must reasonably believe
#guard (mayIssueReexamination {violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := false} == false)

-- not traffic officer (P01): a traffic officer may issue
#guard (mayIssueReexamination {issuerIsTrafficOfficer := false, violatedThisDivision := true, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true} == false)

-- defaults (P01): nothing shown
#guard (mayIssueReexamination {} == false)

-- violation only (P01 P02): violation alone is not evidence of incapacity
#guard (mayIssueReexamination {violatedThisDivision := true} == false)

-- violation and belief only (P01 P02): belief must come from evidence of incapacity
#guard (mayIssueReexamination {violatedThisDivision := true, officerReasonablyBelievesIncapable := true} == false)

-- incapacity evidence without violation or belief (P01 P02): needs violation and belief
#guard (mayIssueReexamination {showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true} == false)

-- all met except issuer and violation (P01): two conditions missing
#guard (mayIssueReexamination {issuerIsTrafficOfficer := false, violatedThisDivision := false, showsInjuryIllnessOrImpairment := true, apparentToOfficer := true, presentsDanger := true, officerReasonablyBelievesIncapable := true} == false)

end CaliforniaLaw.VEH.S21061

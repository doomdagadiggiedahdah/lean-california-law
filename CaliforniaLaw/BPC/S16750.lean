/-!
# Business and Professions Code § 16750

Status: **passed**

## The law

Stats. 1987, Ch. 865, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) Any person who is injured in his or her business or property by reason of anything forbidden or declared unlawful by this chapter, may sue therefor in any court having jurisdiction in the county where the defendant resides or is found, or any agent resides or is found, or where service may be obtained, without respect to the amount in controversy, and to recover three times the damages sustained by him or her, interest on his or her actual damages pursuant to Section 16761, and preliminary or permanent injunctive relief when and under the same conditions and principles as injunctive relief is granted by courts generally under the laws of this state and the rules governing these proceedings, and shall be awarded a reasonable attorneys’ fee together with the costs of the suit.

**P02** This action may be brought by any person who is injured in his or her business or property by reason of anything forbidden or declared unlawful by this chapter, regardless of whether such injured person dealt directly or indirectly with the defendant.

**P03** The amendments to this section adopted at the 1959 Regular Session of the Legislature do not apply to any action commenced prior to September 18, 1959.

**P04** (b) The state and any of its political subdivisions and public agencies shall be deemed a person within the meaning of this section.

**P05** (c) The Attorney General may bring an action on behalf of the state or of any of its political subdivisions or public agencies to recover the damages provided for by this section, or by any comparable provision of federal law, provided that the Attorney General shall notify in writing any political subdivision or public agency of his or her intention to bring any such action on its behalf, and at any time within 30 days thereafter, such political subdivision or public agency may, by formal resolution of its governing body or as otherwise specifically provided by applicable law, withdraw the authority of the Attorney General to bring the intended action.

**P06** In any action brought pursuant to this section on behalf of any political subdivision or public agency of the state, the state shall retain for deposit in the Attorney General antitrust account within the General Fund, out of the proceeds, if any, resulting from such action, an amount equal to the expense incurred by the Attorney General in the investigation and prosecution of such action or an amount equal to 10 percent of the total recovery obtained by the Attorney General, whichever is greater.

**P07** (d) In any antitrust action brought on behalf of the state in which the Attorney General is the class representative of political subdivisions, public agencies, or citizens of the state who have been affected by the matters set forth in the complaint, the state shall retain for deposit in the Attorney General antitrust account within the General Fund, the proceeds, if any, of any attorneys’ fees awarded by the court in which such case is located, to the Attorney General, resulting from such class representation.

**P08** (e) In any action brought by the Attorney General pursuant to either state or federal antitrust laws for the recovery of damages by the state or any of its political subdivisions or public agencies, in addition to his or her other powers and authority, the Attorney General may enter into contracts relating to the investigation and the prosecution of such action with any other party plaintiff who has brought a similar action for the recovery of damages and with whom the Attorney General finds it advantageous to act jointly, or to share common expenses or to cooperate in any manner relative to such action.

**P09** In any such action, notwithstanding the provisions of Section 12520 of the Government Code, the Attorney General may undertake, among other things, either to render legal services as special counsel to, or to obtain the legal services of special counsel from any department or agency of the United States, of this state or any other state or any department or agency thereof, any county, city, public corporation or public district of this state or of any other state, that has brought or intends to bring a similar action for the recovery of damages, or their duly authorized legal representatives in such action.

**P10** The Attorney General may also enter into any agreement authorized by Chapter 5 (commencing with Section 6500) of Division 7 of Title 1 of the Government Code with any governmental entity enumerated in this subdivision, notwithstanding any provision to the contrary contained in Section 6500 of the Government Code.

**P11** Every contract or agreement entered into pursuant to this subdivision (e) shall be approved by the Department of General Services.

**P12** (f) The amounts paid into the Attorney General antitrust account within the General Fund pursuant to subdivisions (c), (d) and (e) arising from the same action or companion actions shall not cumulatively exceed the greater of ten percent (10%) of the total recovery in all actions resulting from the Attorney General’s representation or an amount equal to the expenses incurred by the Attorney General in the investigation and prosecution of such actions.

**P13** Any excess shall be paid into the General Fund.

**P14** (g) The district attorney of any county may prosecute any action on behalf of such county or any city or public agency or political subdivision located wholly within such county which the Attorney General is authorized to bring pursuant to subdivision (c) of this section, whenever it appears that the activities giving rise to such prosecution or the effects of such activities occur primarily within such county.

**P15** The district attorney shall file with the Attorney General at least 30 days prior to the filing of any such action a copy of the proposed complaint together with a confidential memorandum and report explaining the facts giving rise to the proposed prosecution and supporting the filing of the new complaint.

**P16** Prior to entering into any stipulated or consent judgment or other settlement of any such action, the district attorney shall file with the Attorney General at least 30 days prior to the execution thereof a copy of the proposed settlement together with a memorandum of explanation of the settlement.

**P17** The Attorney General may waive any time requirements provided in this subdivision.

**P18** In any investigation or action undertaken or brought by a district attorney pursuant to this section, if the Attorney General deems it necessary and in the public interest, the Attorney General may take full charge of any such investigation or prosecution, and the Attorney General shall have all the powers granted by Section 12550 of the Government Code in respect thereto.

**P19** (h) In any action prosecuted pursuant to the provisions of subdivision (g) a district attorney may exercise all of the powers conferred on the Attorney General by subdivision (e) provided that every contract or agreement entered into pursuant to this subdivision by a district attorney shall first be approved by the governing authority of the agency in his or her county.

**P20** (i) In any action brought pursuant to subdivision (g) a district attorney may represent any political subdivision located within his or her county directly, in which case he or she shall notify in writing such political subdivision of his or her intention to bring any such action on its behalf, and at any time within 30 days thereafter, that political subdivision may, by formal resolution of its governing body or as otherwise specifically provided by applicable law, withdraw the authority of the district attorney to bring the intended action.

**P21** In any action in which a district attorney directly represents any political subdivision located within his county, the district attorney shall retain out of the proceeds, if any, resulting from such action, an amount equal to the expense incurred by the district attorney in the investigation and prosecution of such action or an amount equal to 10 percent of the total recovery obtained by the district attorney, whichever is greater.

**P22** In any action brought pursuant to subdivision (g) in which the county, through the district attorney, is the class representative of political subdivisions located within such county, the district attorney shall retain the proceeds, if any, of any attorneys’ fees awarded by the court in which such action is pending to the district attorney, resulting from such class representation.

**P23** All proceeds retained by a district attorney pursuant to this subdivision shall be deposited in the appropriate account as provided by law.

**P24** (j) Nothing in this section shall be construed to authorize any district attorney to exercise the powers conferred upon the Attorney General by an act of Congress of September 30, 1976, (P.L. 94-905; 90 Stat. 1983) also known as the Hart-Scott-Rodino Antitrust Improvements Act of 1976, except at the direction of the Attorney General.
-/

/-!
## Choices made where the text is open

- P12 caps the total paid to the antitrust account across subdivisions (c), (d) and (e) and across companion actions. Only (c) and (d) amounts for one action are modelled (not (e) contract amounts), so the caller must sum totals and expenses across companion actions into one Case.
- P12 "greater of ... 10% ... or an amount equal to the expenses": the cap is the greater of the two. P06 and P21 use the same greater-of rule for the base amount; so for the AG the cap equals the base amount and class fees alone can only be retained up to the cap.
- P07 does not say class fees are limited to the cap by themselves; they are included in the P12 cumulative cap.
- P21 states no cap for a district attorney; none is applied.
- P21 and P22: it is not clear whether a district attorney who is class representative but not directly representing a subdivision keeps the greater-of amount; modelled as keeping only the class fees.
- 10 percent of the total recovery is rounded down to whole cents.
- Withdrawal (P05, P20) is modelled as retention of 0; whether the action then continues on another footing is not decided.
- P03: the 1959 amendment date rule is not modelled; and the "amount in controversy" and venue language of P01 is not modelled.
- Whether interest under Section 16761 and injunctive relief (P01) should be modelled is not done; the header excludes them.
- Treble damages are computed only from damagesSustainedCents; whether the state's own damages as a plaintiff are included is as given by injuredByViolation.
- Rounding of 10% when total recovery is not a multiple of 10 cents is not set by the section (header says round down).
- Whether withdrawal of authority also removes class-representation fee retention.
-/

/-!
## Points a checker marked as unclear or missing

- 10% is computed as totalRecoveryCents / 10 rounded down, so 10% of 1009 cents becomes 100 rather than 100.9. This is cent-level rounding.
- authorityWithdrawn zeroes all retention, including the (d) class-representation fees, even though a withdrawal under P05 concerns only the action brought on that subdivision's behalf.
- 10 percent of total recovery is rounded down to whole cents. The text does not say how to round.
- The P06/P21 greater-of amount is limited to total recovery ('out of the proceeds, if any'). That is a fair reading.
- Venue (P01), the 1959 rule (P03), the DA filing and notice timing (P15-P17), contract approvals (P11, P19) and Hart-Scott-Rodino (P24) are not modeled.
-/

namespace CaliforniaLaw.BPC.S16750

/-- Who brought the action on behalf of a political subdivision or public agency. -/
inductive Prosecutor where
  /-- The Attorney General (subdivisions (c), (d)). -/
  | attorneyGeneral
  /-- A district attorney (subdivisions (g), (i)). -/
  | districtAttorney
  /-- A private plaintiff or none. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about one antitrust action (BPC 16750). Money in cents. -/
structure Case where
  /-- The plaintiff is a person injured in business or property by something forbidden or declared unlawful by this chapter; the state and its subdivisions and public agencies count as persons (P01, P02, P04). -/
  injuredByViolation : Bool := false
  /-- Damages actually sustained, in cents (P01). -/
  damagesSustainedCents : Nat := 0
  /-- Who brought the action on behalf of a subdivision or agency (P05, P14, P20). -/
  prosecutor : Prosecutor := .none
  /-- The AG is acting for the subdivision/agency (P05), or the DA is directly representing a subdivision (P20). -/
  actingForSubdivisionOrAgency : Bool := false
  /-- The subdivision or agency withdrew authority within 30 days of notice (P05, P20). -/
  authorityWithdrawn : Bool := false
  /-- Total recovery obtained by that prosecutor in the action(s), in cents (P06, P12, P21). -/
  totalRecoveryCents : Nat := 0
  /-- Expense incurred by that prosecutor in investigation and prosecution, in cents (P06, P12, P21). -/
  expenseCents : Nat := 0
  /-- The AG or the county (through the DA) is class representative of subdivisions, agencies or citizens (P07, P22). -/
  isClassRepresentative : Bool := false
  /-- Attorneys' fees awarded by the court to the prosecutor because of that class representation, in cents (P07, P22). -/
  classFeesAwardedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Three times the damages sustained, in cents, recoverable by an injured person (P01); 0 if not injured by a violation. Does NOT cover interest, injunction, or the 1959 amendments rule (P03). -/
/- P01: "Any person who is injured in his or her business or property by reason of anything forbidden or declared unlawful by this chapter, may sue therefor ... and to recover three times the damages sustained by him or her". P02: "regardless of whether such injured person dealt directly or indirectly with the defendant." P04: "The state and any of its political subdivisions and public agencies shall be deemed a person". -/
def trebleDamagesCents (c : Case) : Nat :=
  if c.injuredByViolation then 3 * c.damagesSustainedCents else 0

/-- Whether a reasonable attorneys' fee and costs shall be awarded to the plaintiff (P01): true if injured by a violation. -/
/- P01: "and shall be awarded a reasonable attorneys' fee together with the costs of the suit." -/
def feeAwardMandatory (c : Case) : Bool := c.injuredByViolation

/-- Helper: the greater of the prosecutor's expense or 10 percent (rounded down) of the total recovery (P06, P12, P21). -/
def retentionBase (c : Case) : Nat := max c.expenseCents (c.totalRecoveryCents / 10)

/-- Helper: the retention before the P12 cap: the greater-of amount when acting for a subdivision or agency, limited to the total recovery because it is retained "out of the proceeds, if any" (P06, P21), plus class fees when class representative (P07, P22). -/
def rawRetention (c : Case) : Nat :=
  (if c.actingForSubdivisionOrAgency then min (retentionBase c) c.totalRecoveryCents else 0)
    + (if c.isClassRepresentative then c.classFeesAwardedCents else 0)

/-- Cents retained out of the proceeds: for the AG (P06, P07, P12) the state retains, for deposit in the antitrust account, the greater of expense or 10% (total/10, rounded down) of total recovery when acting for a subdivision/agency, plus class fees, capped at the greater of 10% of total recovery or expense; for a DA (P21, P22) the same retained amount without cap, when directly representing a subdivision, plus class fees. 0 if authority withdrawn or no prosecutor. Does NOT cover contracts under (e) or deposit accounts. -/
/- P06: "the state shall retain ... an amount equal to the expense incurred by the Attorney General ... or an amount equal to 10 percent of the total recovery obtained by the Attorney General, whichever is greater."
   P07: "the state shall retain ... the proceeds ... of any attorneys' fees awarded by the court ... resulting from such class representation."
   The greater-of amount is retained "out of the proceeds, if any", so it can never exceed the total recovery.
   P12: payments "shall not cumulatively exceed the greater of ten percent (10%) of the total recovery ... or an amount equal to the expenses incurred". P21-P22: the district attorney retains the same greater-of amount and the class fees (no cap stated). -/
def retainedCents (c : Case) : Nat :=
  if c.authorityWithdrawn then 0
  else
    match c.prosecutor with
    | Prosecutor.attorneyGeneral => min (rawRetention c) (retentionBase c)
    | Prosecutor.districtAttorney => rawRetention c
    | Prosecutor.none => 0

/-- Cents of the AG's would-be retention above the cap that go to the General Fund (P12, P13); 0 for other prosecutors. -/
/- P12-P13: "Any excess shall be paid into the General Fund." -/
def excessToGeneralFundCents (c : Case) : Nat :=
  if c.authorityWithdrawn then 0
  else
    match c.prosecutor with
    | Prosecutor.attorneyGeneral => rawRetention c - retentionBase c
    | _ => 0

#guard trebleDamagesCents { injuredByViolation := true, damagesSustainedCents := 100 } == 300
#guard trebleDamagesCents { injuredByViolation := false, damagesSustainedCents := 100 } == 0
#guard trebleDamagesCents { injuredByViolation := true, damagesSustainedCents := 0 } == 0
#guard feeAwardMandatory { injuredByViolation := true } == true
#guard feeAwardMandatory {} == false
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 50 } == 100
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 200 } == 200
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1009, expenseCents := 0 } == 100
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 100 } == 100
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 50, isClassRepresentative := true, classFeesAwardedCents := 50 } == 100
#guard excessToGeneralFundCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 50, isClassRepresentative := true, classFeesAwardedCents := 50 } == 50
#guard excessToGeneralFundCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 50 } == 0
#guard retainedCents { prosecutor := Prosecutor.districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 50, isClassRepresentative := true, classFeesAwardedCents := 50 } == 150
#guard excessToGeneralFundCents { prosecutor := Prosecutor.districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 50, isClassRepresentative := true, classFeesAwardedCents := 50 } == 0
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, authorityWithdrawn := true, totalRecoveryCents := 1000 } == 0
#guard retainedCents { totalRecoveryCents := 1000, expenseCents := 500 } == 0
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 0, expenseCents := 500 } == 0
#guard retainedCents { prosecutor := Prosecutor.attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 2000 } == 1000
#guard retainedCents { prosecutor := Prosecutor.districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 0, expenseCents := 500 } == 0
#guard retainedCents { prosecutor := Prosecutor.districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 2000 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- treble damages (P01): 3 x 12345 = 37035
#guard (trebleDamagesCents {injuredByViolation := true, damagesSustainedCents := 12345} == 37035)

-- not injured: no treble (P01): must be injured by violation
#guard (trebleDamagesCents {injuredByViolation := false, damagesSustainedCents := 12345} == 0)

-- injured zero damages (P01): 3 x 0
#guard (trebleDamagesCents {injuredByViolation := true, damagesSustainedCents := 0} == 0)

-- fee mandatory (P01): shall be awarded
#guard (feeAwardMandatory {injuredByViolation := true, damagesSustainedCents := 100} == true)

-- fee not when not injured (P01): no injured person
#guard (feeAwardMandatory {injuredByViolation := false} == false)

-- AG, 10% greater than expense (P06): max(50000, 100000)
#guard (retainedCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000} == 100000)

-- AG, expense greater than 10% (P06 P12): max(150000, 100000), within cap 150000
#guard (retainedCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 150000} == 150000)

-- AG, expense equals 10% (P06): tie
#guard (retainedCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 100000} == 100000)

-- AG with class fees capped (P06 P07 P12): 130000 capped at max(100000, 50000)
#guard (retainedCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000, isClassRepresentative := true, classFeesAwardedCents := 30000} == 100000)

-- AG excess to General Fund (P12 P13): 130000 - 100000
#guard (excessToGeneralFundCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000, isClassRepresentative := true, classFeesAwardedCents := 30000} == 30000)

-- AG no excess (P12 P13): 100000 within cap
#guard (excessToGeneralFundCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000} == 0)

-- AG class fees within cap (P07 P12): 30000 under cap 100000
#guard (retainedCents {prosecutor := .attorneyGeneral, isClassRepresentative := true, classFeesAwardedCents := 30000, totalRecoveryCents := 1000000, expenseCents := 50000} == 30000)

-- DA same facts uncapped (P21 P22): 100000 + 30000, no cap for DA
#guard (retainedCents {prosecutor := .districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000, isClassRepresentative := true, classFeesAwardedCents := 30000} == 130000)

-- DA no General Fund excess (P13): cap is for AG account only
#guard (excessToGeneralFundCents {prosecutor := .districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000, isClassRepresentative := true, classFeesAwardedCents := 30000} == 0)

-- DA direct representation, expense greater (P21): max(200000, 100000)
#guard (retainedCents {prosecutor := .districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 200000} == 200000)

-- DA class fees only (P22): class fees retained
#guard (retainedCents {prosecutor := .districtAttorney, isClassRepresentative := true, classFeesAwardedCents := 20000, totalRecoveryCents := 1000000} == 20000)

-- AG authority withdrawn (P05): no authority, no action
#guard (retainedCents {prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, authorityWithdrawn := true, totalRecoveryCents := 1000000, expenseCents := 50000} == 0)

-- DA authority withdrawn (P20): authority withdrawn
#guard (retainedCents {prosecutor := .districtAttorney, actingForSubdivisionOrAgency := true, authorityWithdrawn := true, totalRecoveryCents := 1000000, expenseCents := 50000} == 0)

-- no prosecutor (P06): no AG or DA
#guard (retainedCents {actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000000, expenseCents := 50000} == 0)

-- AG neither acting nor class (P06 P07): nothing to retain
#guard (retainedCents {prosecutor := .attorneyGeneral, totalRecoveryCents := 1000000, expenseCents := 50000} == 0)

-- audit 1 case 0 (whole section): The amount is retained 'out of the proceeds, if any'. With zero recovery there are no proceeds, so nothing can be retained, even though the formula gives the 500 expense.
#guard (retainedCents { prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 0, expenseCents := 500 } == 0)

-- audit 1 case 1 (whole section): The formula gives 2000 (the expense, and under the P12 cap of the greater of 100 or 2000), but the state retains it 'out of the proceeds'. Only 1000 was recovered, so at most 1000 can be retained.
#guard (retainedCents { prosecutor := .attorneyGeneral, actingForSubdivisionOrAgency := true, totalRecoveryCents := 1000, expenseCents := 2000 } <= 1000)

-- audit 1 case 2 (whole section): The DA retains only out of the proceeds, if any. A zero recovery leaves no proceeds to retain the 500 expense from, so the result is 0.
#guard (retainedCents { prosecutor := .districtAttorney, actingForSubdivisionOrAgency := true, totalRecoveryCents := 0, expenseCents := 500 } == 0)

end CaliforniaLaw.BPC.S16750

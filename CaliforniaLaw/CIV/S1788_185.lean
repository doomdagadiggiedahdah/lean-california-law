/-!
# Civil Code § 1788.185

Status: **passed**

## The law

Stats. 2021, Ch. 473, Sec. 2 (AB 1020, 2021-22 session). In force from 2022-01-01.

**P01** (a) The complaint in an action brought by a debt collector for debt that originated with a general acute care hospital licensed pursuant to subdivision (a) of Section 1250 of the Health and Safety Code shall allege all of the following:

**P02** (1) That the plaintiff is a debt collector.

**P03** (2) That the underlying debt originated with a general acute care hospital.

**P04** (3) The information contained in paragraph (6) of subdivision (e) of Section 127425 of the Health and Safety Code and a statement identifying the language in which that information was sent
to the debtor.

**P05** (4) The balance of the debt upon assignment to the debt collector and an explanation of the amount, nature, and reason for any interest and fees that are added to the debt balance by the debt collector after the assignment of the debt.

**P06** This paragraph shall not be deemed to require a specific itemization, but the explanation shall identify separately the charge-off balance of the debt upon assignment to the debt collector, the total of any interest, and the total of any fees added to the debt balance by the debt collector after the assignment of the debt.

**P07** (5) The date of default or the date of the last payment, and the date the debt was assigned.

**P08** (6) The name and address of the hospital at the time of assignment.

**P09** (7) The hospital’s account number associated with the debt.

**P10** (b) Copies of the application for financial assistance that was provided to the debtor by the hospital and the notice that was provided to the debtor by the hospital about applying for financial assistance shall be attached to the complaint.

**P11** If the notice was provided as part of the hospital bill that cannot be separated, the bill shall be redacted to remove confidential information or a sample hospital bill with the substance of the notice regarding financial assistance in the format in use at the time the patient was billed may be provided.

**P12** (c) This title does not require the disclosure in public records of personal, financial, or medical information, the
confidentiality of which is protected by state or federal law.

**P13** The plaintiff shall
redact protected information filed with the complaint.

**P14** (d) A default or other judgment shall not be entered against a debtor for debt pursuant to this section unless business records, authenticated through a sworn declaration, are submitted by the debt collector to the court to establish the facts required to be alleged pursuant to subdivision (a).

**P15** (e) If a debt collector plaintiff seeks a default judgment and has not complied with this title, the court shall not enter a default judgment for the plaintiff and may, in its discretion, dismiss the action.

**P16** (f) Except as provided in this title, this section does not modify or otherwise amend the procedures established in Section 585 of the Code of Civil
Procedure.
-/

/-!
## Choices made where the text is open

- P13 (redaction): I treated failure to redact as non-compliance with "this title", so it bars only a DEFAULT judgment (via P15), not other judgments. Is that right?
- P14 applies to "debt pursuant to this section" (debt collector plus hospital debt); P15 applies to any "debt collector plaintiff". I gated each that way. Confirm.
- P15 "this title": I assumed all other title requirements are captured by complied_with_rest_of_title. Confirm.
- P04: the content of H&S 127425(e)(6) is not in this section, so the rule only checks a yes/no field that it was alleged.
- P15 discretionary dismissal ("may, in its discretion, dismiss") is left to the court and not modelled.
- P11: I treat a redacted bill or sample bill as satisfying attaches_notice (as the header says); whether a sample bill is allowed only when the notice cannot be separated is not checked.
- Whether judgment_barred is true when the section does not apply (plaintiff not a debt collector or debt not from a general acute care hospital) but no business records were submitted.
- Whether judgment_barred is true or false when no judgment is sought at all (JudgmentSought.none).
-/

/-!
## Points a checker marked as unclear or missing

- A redaction failure (P13) is treated as non-compliance with the title. It bars only a default judgment (P15), not other judgments. That is a fair reading, because P14 bars other judgments only when the business records are missing.
- P07 'date of default or the date of the last payment' is a single Bool. That is consistent with the 'or'.
- P11's alternatives (a redacted inseparable bill, or a sample bill in the format in use at billing time) are folded into the single attaches_notice Bool. Whether a substitute qualifies is left to whoever fills in the facts.
- P15's discretionary dismissal is not modelled.
-/

namespace CaliforniaLaw.CIV.S1788_185

/-- What kind of judgment the plaintiff seeks (P14, P15). -/
inductive JudgmentSought where
  /-- No judgment is sought. -/
  | none
  /-- A default judgment (P14, P15). -/
  | defaultJudgment
  /-- Any other judgment, e.g. summary judgment or judgment after trial (P14). -/
  | otherJudgment
  deriving DecidableEq, Repr

/-- Facts about a debt collector's complaint on hospital debt (CIV 1788.185). -/
structure Case where
  /-- The plaintiff is a debt collector bringing the action (P01). -/
  plaintiff_is_debt_collector : Bool := false
  /-- The debt originated with a general acute care hospital licensed under H&S 1250(a) (P01). -/
  debt_from_general_acute_care_hospital : Bool := false
  /-- Complaint alleges the plaintiff is a debt collector (P02). -/
  alleges_plaintiff_debt_collector : Bool := false
  /-- Complaint alleges the debt originated with a general acute care hospital (P03). -/
  alleges_hospital_origin : Bool := false
  /-- Complaint alleges the information in H&S 127425(e)(6) (P04). -/
  alleges_hs_127425_info : Bool := false
  /-- Complaint states the language in which that information was sent to the debtor (P04). -/
  alleges_language : Bool := false
  /-- Complaint alleges the balance of the debt upon assignment (P05). -/
  alleges_balance_at_assignment : Bool := false
  /-- Complaint explains the amount, nature and reason for added interest and fees, identifying separately the charge-off balance, total interest and total fees (P05, P06). -/
  explains_interest_and_fees_separately : Bool := false
  /-- Complaint alleges the date of default or of last payment (P07). -/
  alleges_default_or_last_payment_date : Bool := false
  /-- Complaint alleges the date the debt was assigned (P07). -/
  alleges_assignment_date : Bool := false
  /-- Complaint alleges the hospital's name and address at assignment (P08). -/
  alleges_hospital_name_and_address : Bool := false
  /-- Complaint alleges the hospital's account number for the debt (P09). -/
  alleges_account_number : Bool := false
  /-- A copy of the financial assistance application given to the debtor is attached (P10). -/
  attaches_application : Bool := false
  /-- A copy of the financial assistance notice given to the debtor is attached; a redacted bill or a sample bill with the notice substance, where the notice was inseparable from the bill, counts (P10, P11). -/
  attaches_notice : Bool := false
  /-- All information protected by state or federal law (personal, financial, medical) in what was filed with the complaint was redacted, as P13 requires. True if there was nothing to redact. -/
  redacted_protected_information : Bool := true
  /-- Which kind of judgment the plaintiff seeks: none, default, or another kind (P14, P15). -/
  judgment_sought : JudgmentSought := JudgmentSought.none
  /-- Business records, authenticated by a sworn declaration, were submitted to the court establishing the facts required to be alleged under (a) (P14). -/
  business_records_with_sworn_declaration_submitted : Bool := false
  /-- The plaintiff has complied with the requirements of this title OTHER than those already recorded in the allegation, attachment and redaction fields above (P15). Compliance with the allegations (a), attachments (b) and redaction (c) of this section is recorded by those fields, and a failure there is also non-compliance with the title. -/
  complied_with_rest_of_title : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the section's complaint rules apply (debt collector plaintiff, hospital debt). -/
def hospitalDebtCollectorCase (c : Case) : Bool :=
  c.plaintiff_is_debt_collector && c.debt_from_general_acute_care_hospital

/-- Whether the complaint has all required allegations (P02 to P09) and attachments (P10).
True also when the section does not apply (not a debt collector on hospital debt). It does NOT cover redaction or judgment entry. -/
/- P01: "The complaint in an action brought by a debt collector for debt that originated with a general acute care hospital ... shall allege all of the following"
   P02-P09: the seven allegations (plaintiff is debt collector; hospital origin; H&S info and language;
   balance on assignment with separate charge-off balance, interest and fees; dates; hospital name and address; account number).
   P10-P11: "Copies of the application for financial assistance ... and the notice ... shall be attached to the complaint."
   Plainest reading: every listed item is required (all "and"). -/
def complaint_complies (c : Case) : Bool :=
  if hospitalDebtCollectorCase c then
    c.alleges_plaintiff_debt_collector
    && c.alleges_hospital_origin
    && c.alleges_hs_127425_info
    && c.alleges_language
    && c.alleges_balance_at_assignment
    && c.explains_interest_and_fees_separately
    && c.alleges_default_or_last_payment_date
    && c.alleges_assignment_date
    && c.alleges_hospital_name_and_address
    && c.alleges_account_number
    && c.attaches_application
    && c.attaches_notice
  else true

/-- Whether the court is barred from entering the judgment sought (P14, P15).
True means entry is forbidden: any judgment (default or other) without authenticated business records, or a default judgment where the plaintiff has not complied with the title (including the allegations, attachments and redaction of this section). False does not mean the court must enter judgment. It does NOT cover discretionary dismissal. -/
/- P14: "A default or other judgment shall not be entered against a debtor for debt pursuant to this section unless business
   records, authenticated through a sworn declaration, are submitted by the debt collector ..." (applies to hospital debt cases).
   P15: "If a debt collector plaintiff seeks a default judgment and has not complied with this title, the court shall not enter a default judgment".
   P13: "The plaintiff shall redact protected information filed with the complaint." Redaction failure counts as
   non-compliance with the title, so it bars a default judgment only (reading chosen; see the open points above).
   The P15 branch needs only a debt collector plaintiff; the P14 branch needs a hospital debt case. -/
def judgment_barred (c : Case) : Bool :=
  let noRecords :=
    hospitalDebtCollectorCase c
    && c.judgment_sought != JudgmentSought.none
    && !c.business_records_with_sworn_declaration_submitted
  let defaultNonCompliant :=
    c.plaintiff_is_debt_collector
    && c.judgment_sought == JudgmentSought.defaultJudgment
    && !(complaint_complies c && c.redacted_protected_information && c.complied_with_rest_of_title)
  noRecords || defaultNonCompliant

/-- Test helper: a fully compliant hospital-debt complaint. -/
def fullCase : Case :=
  { plaintiff_is_debt_collector := true
    debt_from_general_acute_care_hospital := true
    alleges_plaintiff_debt_collector := true
    alleges_hospital_origin := true
    alleges_hs_127425_info := true
    alleges_language := true
    alleges_balance_at_assignment := true
    explains_interest_and_fees_separately := true
    alleges_default_or_last_payment_date := true
    alleges_assignment_date := true
    alleges_hospital_name_and_address := true
    alleges_account_number := true
    attaches_application := true
    attaches_notice := true
    redacted_protected_information := true
    complied_with_rest_of_title := true }

#guard complaint_complies fullCase == true
#guard complaint_complies { fullCase with attaches_notice := false } == false
#guard complaint_complies { fullCase with alleges_account_number := false } == false
#guard complaint_complies ({} : Case) == true
#guard judgment_barred { fullCase with judgment_sought := JudgmentSought.defaultJudgment } == true
#guard judgment_barred { fullCase with judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true } == false
#guard judgment_barred { fullCase with judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true, complied_with_rest_of_title := false } == true
#guard judgment_barred { fullCase with judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true, redacted_protected_information := false } == true
#guard judgment_barred { fullCase with judgment_sought := JudgmentSought.otherJudgment } == true
#guard judgment_barred { fullCase with judgment_sought := JudgmentSought.otherJudgment, business_records_with_sworn_declaration_submitted := true, complied_with_rest_of_title := false } == false
#guard judgment_barred fullCase == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full complaint complies (P01 P02 P03 P04 P05 P06 P07 P08 P09 P10): all allegations in (a) and both attachments in (b) present
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true} == true)

-- language statement missing (P04): P04 requires a statement identifying the language
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true} == false)

-- assignment date missing (P07): P07 requires the date the debt was assigned as well
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true} == false)

-- account number missing (P09): P09 hospital account number required
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, attaches_application := true, attaches_notice := true} == false)

-- interest and fees explanation missing (P05 P06): P05-P06 explanation required
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true} == false)

-- application not attached (P10): P10 application copy must be attached
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_notice := true} == false)

-- notice not attached (P10 P11): P10 notice copy must be attached
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true} == false)

-- not hospital debt: section does not apply (P01): P01 only covers debt originating with a general acute care hospital
#guard (complaint_complies {plaintiff_is_debt_collector := true} == true)

-- not a debt collector: section does not apply (P01): P01 only covers actions by a debt collector
#guard (complaint_complies {debt_from_general_acute_care_hospital := true} == true)

-- redaction failure not part of complaint check (P13): function covers only P02-P10
#guard (complaint_complies {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, redacted_protected_information := false} == true)

-- default judgment, everything complied (P14 P15): records submitted and title complied with
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true, complied_with_rest_of_title := true} == false)

-- default judgment without business records (P14): P14 no judgment without authenticated business records
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, judgment_sought := JudgmentSought.defaultJudgment, complied_with_rest_of_title := true} == true)

-- other judgment without business records (P14): P14 covers 'default or other judgment'
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, judgment_sought := JudgmentSought.otherJudgment, complied_with_rest_of_title := true} == true)

-- other judgment with records, title not complied (P14 P15): P15 non-compliance bar is limited to default judgments
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, judgment_sought := JudgmentSought.otherJudgment, business_records_with_sworn_declaration_submitted := true} == false)

-- default judgment, rest of title not complied (P15): P15 default judgment barred if title not complied with
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true} == true)

-- default judgment, complaint lacks language statement (P04 P15): failure of (a) is non-compliance with title; P15
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true, complied_with_rest_of_title := true} == true)

-- default judgment, protected info not redacted (P13 P15): P13 redaction is part of the title; P15
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, attaches_notice := true, redacted_protected_information := false, judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true, complied_with_rest_of_title := true} == true)

-- default judgment, notice not attached (P10 P15): missing attachment is non-compliance; P15
#guard (judgment_barred {plaintiff_is_debt_collector := true, debt_from_general_acute_care_hospital := true, alleges_plaintiff_debt_collector := true, alleges_hospital_origin := true, alleges_hs_127425_info := true, alleges_language := true, alleges_balance_at_assignment := true, explains_interest_and_fees_separately := true, alleges_default_or_last_payment_date := true, alleges_assignment_date := true, alleges_hospital_name_and_address := true, alleges_account_number := true, attaches_application := true, judgment_sought := JudgmentSought.defaultJudgment, business_records_with_sworn_declaration_submitted := true, complied_with_rest_of_title := true} == true)

end CaliforniaLaw.CIV.S1788_185

/-!
# Civil Code § 1788.11

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 4 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** No debt collector shall collect or attempt to collect a covered debt by means of the following practices:

**P02** (a) Using obscene or profane language.

**P03** (b) Placing a telephone call without disclosing the caller’s identity, provided that an employee of a licensed collection agency may identify oneself by using their registered alias name if they correctly identify the agency that they represent.

**P04** A debt collector shall provide its California debt collector license number, if applicable, upon the consumer’s request.

**P05** (c) Causing expense to any person for long distance telephone calls,
telegram fees, or charges for other similar communications, by misrepresenting to the person the purpose of the telephone call, telegram or similar communication.

**P06** (d) Causing a telephone to ring repeatedly or continuously to annoy the person called.

**P07** (e) Communicating, by telephone or in person, with the debtor with such frequency as to be unreasonable, and to constitute harassment of the debtor under the circumstances.

**P08** (f) Sending written or digital communication to the person that does not display the California license number of the collector, if applicable, in at least 12-point type.
-/

/-!
## Choices made where the text is open

- (b) alias proviso: if a registered alias was used, I require the agency to be correctly identified; if the alias was used without that, I count a violation even if identityDisclosed is true. Please confirm.
- (b) second paragraph (license number on request) is placed under (b) by layout; I treat it as a violation only when a license number is applicable and was not provided. The header comment says licenseNumberProvided is already true if not applicable, so the applicable flag may be redundant.
- (f) "if applicable": no license number applicable means no violation; "at least 12-point" means 12 or more passes.
- (c): header supplies one flag combining misrepresentation and expense; I use it as is.
- (e) and (d): reasonableness/annoyance/harassment are taken as given in the header flags (a court decides them).
- The header has no fact for whether the caller is an employee of a "licensed collection agency"; I rely on usedRegisteredAlias alone.
- Each act is counted once; an act of a kind violating two subdivisions at once is not modelled.
- Failing to provide the license number on request (P04): it is a stand-alone duty inside subdivision (b), not phrased as a prohibited "practice" of collecting; whether it counts as a violation of (a)-(f) is unclear.
- A call where the caller used a registered alias but is not shown to be an employee of a licensed collection agency.
-/

/-!
## Points a checker marked as unclear or missing

- usedRegisteredAlias combines three facts: being an employee of a licensed collection agency, the alias being registered, and the alias being used. None of them can be expressed separately.
-/

namespace CaliforniaLaw.CIV.S1788_11

/-- Kind of collection act (P02-P08). -/
inductive ActKind where
  /-- Using obscene or profane language (P02). -/
  | language
  /-- Placing a telephone call (P03). -/
  | phoneCall
  /-- Consumer asked for the collector's license number (P04). -/
  | licenseRequest
  /-- A call, telegram or similar communication that caused expense to someone (P05). -/
  | expenseCommunication
  /-- Causing a telephone to ring repeatedly or continuously (P06). -/
  | repeatedRinging
  /-- Communicating by telephone or in person with the debtor, as to frequency (P07). -/
  | frequentContact
  /-- Written or digital communication to the person (P08). -/
  | writtenCommunication
  deriving DecidableEq, Repr

/-- One act by the debt collector. Fields not relevant to the kind are ignored. -/
structure Act where
  /-- Kind of act. -/
  kind : ActKind := ActKind.language
  /-- True if the language was obscene or profane (P02). -/
  obsceneOrProfane : Bool := false
  /-- True if the caller disclosed their identity (P03). -/
  identityDisclosed : Bool := false
  /-- True if the caller, an employee of a licensed collection agency, used their registered alias (P03). -/
  usedRegisteredAlias : Bool := false
  /-- True if the caller correctly identified the agency they represent (P03). -/
  correctlyIdentifiedAgency : Bool := false
  /-- True if the collector provided its license number upon request, or has none because not applicable (P04). -/
  licenseNumberProvided : Bool := false
  /-- True if the purpose of the communication was misrepresented and this caused expense for long distance calls, telegram fees or similar charges (P05). -/
  misrepresentedPurposeCausingExpense : Bool := false
  /-- True if the telephone was made to ring repeatedly or continuously to annoy the person called (P06). -/
  ringingToAnnoy : Bool := false
  /-- True if the frequency of communication was unreasonable and constituted harassment under the circumstances (P07). -/
  unreasonableHarassingFrequency : Bool := false
  /-- True if a California collector license number is applicable to the collector (P04, P08). -/
  licenseNumberApplicable : Bool := false
  /-- True if the written or digital communication displays the license number (P08). -/
  licenseNumberDisplayed : Bool := false
  /-- Type size in points of the displayed license number; 0 if not displayed (P08). -/
  licenseNumberPoints : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one debt collector's attempts to collect. -/
structure Case where
  /-- True if the actor is a debt collector (P01). -/
  isDebtCollector : Bool := false
  /-- True if the debt is a covered debt (P01). -/
  debtCovered : Bool := false
  /-- All acts in attempting to collect. -/
  acts : List Act := []
  deriving DecidableEq, Repr

-- One act: does it violate (a)-(f)?
-- (a) "Using obscene or profane language."
-- (b) "Placing a telephone call without disclosing the caller's identity, provided that an
--     employee of a licensed collection agency may identify oneself by using their registered
--     alias name if they correctly identify the agency that they represent."
--     Reading: if an alias was used, it is acceptable only with the agency correctly identified;
--     otherwise the identity must have been disclosed.
-- (b) second paragraph: "A debt collector shall provide its California debt collector license
--     number, if applicable, upon the consumer's request."
-- (c) "Causing expense to any person for long distance telephone calls, telegram fees, or charges
--     for other similar communications, by misrepresenting to the person the purpose"
-- (d) "Causing a telephone to ring repeatedly or continuously to annoy the person called."
-- (e) "Communicating ... with such frequency as to be unreasonable, and to constitute harassment"
-- (f) "Sending written or digital communication to the person that does not display the
--     California license number of the collector, if applicable, in at least 12-point type."
def actViolates (a : Act) : Bool :=
  match a.kind with
  | ActKind.language => a.obsceneOrProfane
  | ActKind.phoneCall =>
      !(if a.usedRegisteredAlias then a.correctlyIdentifiedAgency else a.identityDisclosed)
  | ActKind.licenseRequest => a.licenseNumberApplicable && !a.licenseNumberProvided
  | ActKind.expenseCommunication => a.misrepresentedPurposeCausingExpense
  | ActKind.repeatedRinging => a.ringingToAnnoy
  | ActKind.frequentContact => a.unreasonableHarassingFrequency
  | ActKind.writtenCommunication =>
      a.licenseNumberApplicable && !(a.licenseNumberDisplayed && 12 ≤ a.licenseNumberPoints)

-- P01: "No debt collector shall collect or attempt to collect a covered debt by means of the
-- following practices"
/-- Number of acts in the case that violate subdivisions (a) to (f) of this section. 0 if not a debt collector or the debt is not covered. Does NOT cover remedies or damages. -/
def violationCount (c : Case) : Nat :=
  if c.isDebtCollector && c.debtCovered then c.acts.countP actViolates else 0

def testCase (acts : List Act) : Case :=
  { isDebtCollector := true, debtCovered := true, acts := acts }

#guard violationCount { isDebtCollector := false, debtCovered := true, acts := [{ kind := .language, obsceneOrProfane := true }] } == 0
#guard violationCount { isDebtCollector := true, debtCovered := false, acts := [{ kind := .language, obsceneOrProfane := true }] } == 0
#guard violationCount (testCase [{ kind := .language, obsceneOrProfane := true }]) == 1
#guard violationCount (testCase [{ kind := .language, obsceneOrProfane := false }]) == 0
#guard violationCount (testCase [{ kind := .phoneCall }]) == 1
#guard violationCount (testCase [{ kind := .phoneCall, identityDisclosed := true }]) == 0
#guard violationCount (testCase [{ kind := .phoneCall, usedRegisteredAlias := true, correctlyIdentifiedAgency := true }]) == 0
#guard violationCount (testCase [{ kind := .phoneCall, usedRegisteredAlias := true, correctlyIdentifiedAgency := false }]) == 1
#guard violationCount (testCase [{ kind := .licenseRequest, licenseNumberApplicable := true, licenseNumberProvided := false }]) == 1
#guard violationCount (testCase [{ kind := .licenseRequest, licenseNumberApplicable := true, licenseNumberProvided := true }]) == 0
#guard violationCount (testCase [{ kind := .writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := true, licenseNumberPoints := 12 }]) == 0
#guard violationCount (testCase [{ kind := .writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := true, licenseNumberPoints := 11 }]) == 1
#guard violationCount (testCase [{ kind := .writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := false }]) == 1
#guard violationCount (testCase [{ kind := .writtenCommunication, licenseNumberApplicable := false }]) == 0
#guard violationCount (testCase [{ kind := .repeatedRinging, ringingToAnnoy := true }, { kind := .frequentContact, unreasonableHarassingFrequency := true }, { kind := .expenseCommunication }]) == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- obscene language (P01 P02): (a)
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.language, obsceneOrProfane := true}]} == 1)

-- clean language (P02): not obscene or profane
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.language, obsceneOrProfane := false}]} == 0)

-- call without identity (P03): (b) no disclosure of identity
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.phoneCall, identityDisclosed := false}]} == 1)

-- call with identity (P03): identity disclosed
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.phoneCall, identityDisclosed := true}]} == 0)

-- call with registered alias and agency (P03): alias allowed if agency correctly identified
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.phoneCall, identityDisclosed := false, usedRegisteredAlias := true, correctlyIdentifiedAgency := true}]} == 0)

-- alias without correct agency (P03): alias proviso requires correct agency identification
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.phoneCall, identityDisclosed := false, usedRegisteredAlias := true, correctlyIdentifiedAgency := false}]} == 1)

-- expense by misrepresentation (P05): (c)
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.expenseCommunication, misrepresentedPurposeCausingExpense := true}]} == 1)

-- expense without misrepresentation (P05): (c) requires misrepresentation
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.expenseCommunication, misrepresentedPurposeCausingExpense := false}]} == 0)

-- ringing to annoy (P06): (d)
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.repeatedRinging, ringingToAnnoy := true}]} == 1)

-- ringing not to annoy (P06): (d) requires intent to annoy
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.repeatedRinging, ringingToAnnoy := false}]} == 0)

-- harassing frequency (P07): (e)
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.frequentContact, unreasonableHarassingFrequency := true}]} == 1)

-- reasonable frequency (P07): not unreasonable
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.frequentContact, unreasonableHarassingFrequency := false}]} == 0)

-- letter license at 12 point (P08): at least 12-point
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := true, licenseNumberPoints := 12}]} == 0)

-- letter license at 11 point (P08): below 12-point
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := true, licenseNumberPoints := 11}]} == 1)

-- letter license at 13 point (P08): over 12-point
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := true, licenseNumberPoints := 13}]} == 0)

-- letter without license number (P08): license number not displayed
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := false, licenseNumberPoints := 0}]} == 1)

-- letter, license not applicable (P08): if applicable
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.writtenCommunication, licenseNumberApplicable := false, licenseNumberDisplayed := false, licenseNumberPoints := 0}]} == 0)

-- not a debt collector (P01): applies to debt collectors
#guard (violationCount {isDebtCollector := false, debtCovered := true, acts := [{kind := ActKind.language, obsceneOrProfane := true}]} == 0)

-- debt not covered (P01): applies to covered debt
#guard (violationCount {isDebtCollector := true, debtCovered := false, acts := [{kind := ActKind.language, obsceneOrProfane := true}]} == 0)

-- mixed acts (P02 P06 P08): two violating acts, one compliant letter
#guard (violationCount {isDebtCollector := true, debtCovered := true, acts := [{kind := ActKind.language, obsceneOrProfane := true}, {kind := ActKind.repeatedRinging, ringingToAnnoy := true}, {kind := ActKind.writtenCommunication, licenseNumberApplicable := true, licenseNumberDisplayed := true, licenseNumberPoints := 13}]} == 2)

-- audit 1 case 0 (whole section): The caller identified themself with a registered alias, and the section accepts an alias as disclosure of identity only if the agency is correctly identified. Here the agency was not correctly identified, so the call was placed without disclosing the caller's identity, which is one violation. The other side would say identityDisclosed=true means the caller's real identity was given, which would make the alias rule irrelevant. But since the alias was what the caller used, the proviso decides the case.
#guard !(violationCount { isDebtCollector := true, debtCovered := true, acts := [{ kind := .phoneCall, identityDisclosed := true, usedRegisteredAlias := true, correctlyIdentifiedAgency := false }] } == 0)

end CaliforniaLaw.CIV.S1788_11

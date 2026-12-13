/-!
# Code of Civil Procedure § 382

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** If the consent of any one who should have been joined as plaintiff cannot be obtained, he may be made a defendant, the reason thereof being stated in the complaint; and when the question is one of a common or general interest, of many persons, or when the parties are numerous, and it is impracticable to bring them all before the court, one or more may sue or defend for the benefit of all.
-/

/-!
## Choices made where the text is open

- The text "a common or general interest, of many persons, or when the parties are numerous, and it is impracticable" can be read more than one way. I read it as (common interest of many persons OR numerous parties) AND impracticable to join all. Another reading would make "impracticable" apply only to the numerous-parties ground. Please confirm.
- "of many persons" may be part of the common-interest ground (as the header has it) or a separate ground. I followed the header.
- "he may be made a defendant" is a permission. Whether the court allows it is not modelled.
- Common or general interest of many persons, but NOT impracticable to bring them all before the court: the sentence can be read so that "and it is impracticable" attaches only to "the parties are numerous", or to both alternatives. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- Because of the comma before 'and it is impracticable', the impracticability condition could be read as governing both grounds. The repeated 'when' makes the clause-specific reading the more natural one, and that is the reading used in the counterexample.
- audit 1 case 0: One reading: the repeated 'when' sets up two separate alternatives, and 'it is impracticable to bring them all' attaches only to the numerous-parties branch ('them' = the parties), so common interest alone is enough and the claim is true. The other reading: the impracticability clause, set off by a comma, qualifies both 'when' clauses, so it is also needed here and the claim is false. Both readings can be defended from the words.
- P01 reads 'many persons' as part of the common-interest ground. The model folds it into commonOrGeneralInterest; there is no separate fact for it.
-/

namespace CaliforniaLaw.CCP.S382

/-- Facts about a joinder situation (P01). -/
structure Case where
  /-- The person is someone who should have been joined as plaintiff (P01). -/
  shouldHaveBeenJoinedAsPlaintiff : Bool := false
  /-- True if that person's consent to be joined as plaintiff CANNOT be obtained (true = consent unobtainable, e.g. they refuse) (P01). -/
  consentCannotBeObtained : Bool := false
  /-- The complaint states the reason why the person is made a defendant (P01). -/
  reasonStatedInComplaint : Bool := false
  /-- The question is one of common or general interest of many persons (P01). -/
  commonOrGeneralInterest : Bool := false
  /-- The parties are numerous (P01). -/
  partiesNumerous : Bool := false
  /-- It is impracticable to bring all of them before the court (P01). -/
  impracticableToJoinAll : Bool := false
  deriving DecidableEq, Repr

-- P01: "If the consent of any one who should have been joined as plaintiff cannot be
-- obtained, he may be made a defendant, the reason thereof being stated in the complaint;"
-- All three conditions are required (the reason must be stated in the complaint).
/-- True if the person may be made a defendant (first clause of P01): should have been joined as plaintiff, consent cannot be obtained, and the reason is stated in the complaint. Independent of the representative-suit permission. -/
def mayBeMadeDefendant (c : Case) : Bool :=
  c.shouldHaveBeenJoinedAsPlaintiff && c.consentCannotBeObtained && c.reasonStatedInComplaint

-- P01: "and when the question is one of a common or general interest, of many persons, or
-- when the parties are numerous, and it is impracticable to bring them all before the court,
-- one or more may sue or defend for the benefit of all."
-- Reading: (common interest OR numerous parties) AND impracticable. The "or" joins the two
-- grounds; the "and" requires impracticability in either case (as the header describes).
/-- True if one or more persons may sue or defend for the benefit of all (second clause of P01): the question is of common or general interest of many persons, or the parties are numerous, AND it is impracticable to bring them all before the court. Independent of the defendant permission; both can be true. Does NOT cover whether the court approves. -/
def mayRepresentAll (c : Case) : Bool :=
  (c.commonOrGeneralInterest || c.partiesNumerous) && c.impracticableToJoinAll

#guard mayBeMadeDefendant ({ shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := true } : Case) == true
#guard mayBeMadeDefendant ({ shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := false } : Case) == false
#guard mayBeMadeDefendant ({ shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := false, reasonStatedInComplaint := true } : Case) == false
#guard mayBeMadeDefendant ({ shouldHaveBeenJoinedAsPlaintiff := false, consentCannotBeObtained := true, reasonStatedInComplaint := true } : Case) == false
#guard mayBeMadeDefendant ({} : Case) == false
#guard mayRepresentAll ({ commonOrGeneralInterest := true, impracticableToJoinAll := true } : Case) == true
#guard mayRepresentAll ({ partiesNumerous := true, impracticableToJoinAll := true } : Case) == true
#guard mayRepresentAll ({ commonOrGeneralInterest := true, partiesNumerous := true, impracticableToJoinAll := true } : Case) == true
#guard mayRepresentAll ({ commonOrGeneralInterest := true, partiesNumerous := true, impracticableToJoinAll := false } : Case) == false
#guard mayRepresentAll ({ impracticableToJoinAll := true } : Case) == false
#guard mayRepresentAll ({} : Case) == false
#guard mayBeMadeDefendant ({ commonOrGeneralInterest := true, partiesNumerous := true, impracticableToJoinAll := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- refusing co-plaintiff made defendant with reason stated (P01): consent cannot be obtained and the reason is stated in the complaint
#guard (mayBeMadeDefendant {shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := true} == true)

-- consent obtainable (P01): the permission only arises if consent cannot be obtained
#guard (mayBeMadeDefendant {shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := false, reasonStatedInComplaint := true} == false)

-- reason not stated in complaint (P01): the reason thereof must be stated in the complaint
#guard (mayBeMadeDefendant {shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := false} == false)

-- not someone who should have been joined as plaintiff (P01): clause applies only to one who should have been joined as plaintiff
#guard (mayBeMadeDefendant {shouldHaveBeenJoinedAsPlaintiff := false, consentCannotBeObtained := true, reasonStatedInComplaint := true} == false)

-- nothing at all (P01): no condition of either clause is met
#guard (mayBeMadeDefendant {} == false && mayRepresentAll {} == false)

-- numerous and impracticable (P01): parties numerous and impracticable to bring all before the court
#guard (mayRepresentAll {partiesNumerous := true, impracticableToJoinAll := true} == true)

-- common interest and impracticable (P01): common or general interest of many persons, and impracticable to bring all
#guard (mayRepresentAll {commonOrGeneralInterest := true, impracticableToJoinAll := true} == true)

-- common interest, numerous and impracticable (P01): both alternatives met plus impracticability
#guard (mayRepresentAll {commonOrGeneralInterest := true, partiesNumerous := true, impracticableToJoinAll := true} == true)

-- numerous but practicable to join (P01): numerous parties must also be impracticable to bring before the court
#guard (mayRepresentAll {partiesNumerous := true, impracticableToJoinAll := false} == false)

-- impracticable alone (P01): neither common interest nor numerous parties
#guard (mayRepresentAll {impracticableToJoinAll := true} == false)

-- both permissions at once (P01): the two clauses are independent and can both apply
#guard (mayBeMadeDefendant {shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := true, partiesNumerous := true, impracticableToJoinAll := true} == true && mayRepresentAll {shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := true, partiesNumerous := true, impracticableToJoinAll := true} == true)

-- defendant facts do not give representation (P01): representative suit needs common interest or numerous parties and impracticability
#guard (mayRepresentAll {shouldHaveBeenJoinedAsPlaintiff := true, consentCannotBeObtained := true, reasonStatedInComplaint := true} == false)

-- class facts do not make defendant (P01): first clause needs a person whose consent cannot be obtained
#guard (mayBeMadeDefendant {commonOrGeneralInterest := true, partiesNumerous := true, impracticableToJoinAll := true} == false)

end CaliforniaLaw.CCP.S382

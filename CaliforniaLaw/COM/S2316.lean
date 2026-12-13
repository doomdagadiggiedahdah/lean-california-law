/-!
# Commercial Code § 2316

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Words or conduct relevant to the creation of an express warranty and words or conduct tending to negate or limit warranty shall be construed wherever reasonable as consistent with each other; but subject to the provisions of this division on parol or extrinsic evidence (Section 2202) negation or limitation is inoperative to the extent that such construction is unreasonable.

**P02** (2) Subject to subdivision (3), to exclude or modify the implied warranty of merchantability or any part of it the language must mention merchantability and in case of a writing must be conspicuous, and to exclude or modify any implied warranty of fitness the exclusion must be by a writing and conspicuous.

**P03** Language to exclude all implied warranties of fitness is sufficient if it states, for example, that “There are no warranties which extend beyond the description on the face hereof.”

**P04** (3) Notwithstanding subdivision (2)

**P05** (a) Unless the circumstances indicate otherwise, all implied warranties are excluded by expressions like “as is,” “with all faults” or other language which in common understanding calls the buyer’s attention to the exclusion of warranties and makes plain that there is no implied warranty; and

**P06** (b) When the buyer before entering into the contract has examined the goods or the sample or model as fully as he desired or has refused to examine the goods there is no implied warranty with regard to defects which an examination ought in the circumstances to have revealed to him; and

**P07** (c) An implied warranty can also be excluded or modified by course of dealing or course of performance or usage of trade.

**P08** (4) Remedies for breach of warranty can be limited in accordance with the provisions of this division on liquidation or limitation of damages and on contractual modification of remedy (Sections 2718 and 2719).
-/

/-!
## Choices made where the text is open

- Prior examination (P06) removes the warranty only for defects an examination ought to have revealed. I treat the warranty as excluded (1) when the defect was revealable, and not excluded (0) otherwise. Please confirm that a partial exclusion should be reported as 1.
- The header has no field saying that the writing actually tries to exclude fitness (the P03 example wording). I assume a conspicuous writing is a fitness disclaimer. Please confirm, or add such a field.
- For an oral disclaimer of merchantability I require only that it mentions merchantability (the conspicuousness requirement applies "in case of a writing").
- "As is" language (P05) is read as excluding both warranties unless circumstances indicate otherwise; that "otherwise" attaches only to P05, not to P06 or P07.
- Whether language "in common understanding" calls the buyer's attention (P05) and what an examination "ought" to have revealed (P06) are for a court; they are yes/no fields.
- `excludedByDealingPerformanceOrUsage` true: P07 says course of dealing etc. may "exclude or modify"; the field merges both, so whether the warranty counts as excluded (1) or only modified is not settled.
- Whether meeting the P02 form requirements is enough on its own, or only necessary, is not stated outright; I treated it as enough. A different reading would flip the P02-only cases.
-/

/-!
## Points a checker marked as unclear or missing

- P06 is modelled as exclusion for the specific defect in the Case (examExcludes) rather than as total exclusion; output 1 means 'excluded as to this defect'. Consistent with the text.
- P07 course of dealing/performance/usage is applied to both warranties via one Bool; the text says 'an implied warranty', so it can apply to either.
- there is no fact saying that a writing actually purports to exclude the fitness warranty (or which warranty the disclaimer targets). fitnessExcluded returns 1 for any conspicuous writing, e.g. {inWriting := true, conspicuous := true, mentionsMerchantability := true} - a conspicuous merchantability-only disclaimer also excludes fitness under the code. The facts cannot distinguish this.
- modification (as opposed to exclusion) of warranties, P01 express-warranty construction, and P08 remedy limits are not modelled.
-/

namespace CaliforniaLaw.COM.S2316

/-- One sale of goods and its attempted warranty disclaimer (COM 2316). -/
structure Case where
  /-- P02: the disclaimer language mentions merchantability. -/
  mentionsMerchantability : Bool := false
  /-- P02: the disclaimer is in a writing. -/
  inWriting : Bool := false
  /-- P02: the disclaimer is conspicuous. -/
  conspicuous : Bool := false
  /-- P05: language such as "as is", "with all faults" or similar that in common understanding calls the buyer's attention to the exclusion and makes plain there is no implied warranty. -/
  asIsLanguage : Bool := false
  /-- P05: circumstances indicate that the as-is type language does not exclude warranties. -/
  circumstancesIndicateOtherwise : Bool := false
  /-- P06(b): before contracting the buyer examined the goods/sample/model as fully as desired, or refused to examine. -/
  buyerExaminedOrRefused : Bool := false
  /-- P06(b): the defect is one that an examination ought in the circumstances to have revealed. -/
  defectRevealableByExamination : Bool := false
  /-- P07(c): course of dealing, course of performance or usage of trade excludes or modifies the warranty. -/
  excludedByDealingPerformanceOrUsage : Bool := false
  deriving DecidableEq, Repr

-- P05 (3)(a): "Unless the circumstances indicate otherwise, all implied warranties are
-- excluded by expressions like 'as is,' 'with all faults' ..."
def asIsExcludes (c : Case) : Bool :=
  c.asIsLanguage && !c.circumstancesIndicateOtherwise

-- P06 (3)(b): "When the buyer before entering into the contract has examined the goods
-- ... as fully as he desired or has refused to examine the goods there is no implied
-- warranty with regard to defects which an examination ought in the circumstances to
-- have revealed to him". Treated as excluded for that defect (partial exclusion).
def examExcludes (c : Case) : Bool :=
  c.buyerExaminedOrRefused && c.defectRevealableByExamination

/-- Whether the implied warranty of merchantability is excluded (P02-P07). 1 = excluded, 0 = not. Does not cover express warranties (P01) or remedy limits (P08). -/
-- "to exclude or modify the implied warranty of merchantability or any part of it the
-- language must mention merchantability and in case of a writing must be conspicuous"
-- (P02); subdivision (3) applies "Notwithstanding subdivision (2)" (P04): as-is
-- language (P05), prior examination (P06), course of dealing etc. (P07).
-- Reading: an oral disclaimer needs only to mention merchantability; a written one
-- must also be conspicuous.
def merchantabilityExcluded (c : Case) : Nat :=
  if (c.mentionsMerchantability && (!c.inWriting || c.conspicuous))
      || asIsExcludes c || examExcludes c || c.excludedByDealingPerformanceOrUsage then 1 else 0

/-- Whether the implied warranty of fitness is excluded (P02-P07). 1 = excluded, 0 = not. Does not cover express warranties (P01) or remedy limits (P08). -/
-- "to exclude or modify any implied warranty of fitness the exclusion must be by a
-- writing and conspicuous" (P02), or by (3)(a)-(c) notwithstanding (P04-P07).
-- The header has no field saying the writing actually purports to exclude fitness
-- (P03 example language), so a conspicuous writing is assumed to be a disclaimer.
def fitnessExcluded (c : Case) : Nat :=
  if (c.inWriting && c.conspicuous)
      || asIsExcludes c || examExcludes c || c.excludedByDealingPerformanceOrUsage then 1 else 0

#guard merchantabilityExcluded ({ mentionsMerchantability := true } : Case) == 1
#guard merchantabilityExcluded ({ mentionsMerchantability := true, inWriting := true } : Case) == 0
#guard merchantabilityExcluded ({ mentionsMerchantability := true, inWriting := true, conspicuous := true } : Case) == 1
#guard merchantabilityExcluded ({ inWriting := true, conspicuous := true } : Case) == 0
#guard fitnessExcluded ({ inWriting := true, conspicuous := true } : Case) == 1
#guard fitnessExcluded ({ inWriting := true } : Case) == 0
#guard fitnessExcluded ({ conspicuous := true } : Case) == 0
#guard merchantabilityExcluded ({ asIsLanguage := true } : Case) == 1
#guard fitnessExcluded ({ asIsLanguage := true } : Case) == 1
#guard merchantabilityExcluded ({ asIsLanguage := true, circumstancesIndicateOtherwise := true } : Case) == 0
#guard merchantabilityExcluded ({ buyerExaminedOrRefused := true, defectRevealableByExamination := true } : Case) == 1
#guard fitnessExcluded ({ buyerExaminedOrRefused := true } : Case) == 0
#guard fitnessExcluded ({ excludedByDealingPerformanceOrUsage := true } : Case) == 1
#guard merchantabilityExcluded ({} : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conspicuous writing naming merchantability: merch (P02): mentions merchantability, conspicuous writing
#guard (merchantabilityExcluded {mentionsMerchantability := true, inWriting := true, conspicuous := true} == 1)

-- conspicuous writing naming merchantability: fitness (P02): fitness exclusion by conspicuous writing
#guard (fitnessExcluded {mentionsMerchantability := true, inWriting := true, conspicuous := true} == 1)

-- inconspicuous writing naming merchantability: merch (P02): writing must be conspicuous
#guard (merchantabilityExcluded {mentionsMerchantability := true, inWriting := true, conspicuous := false} == 0)

-- inconspicuous writing: fitness (P02): must be conspicuous
#guard (fitnessExcluded {mentionsMerchantability := true, inWriting := true, conspicuous := false} == 0)

-- oral naming merchantability: merch (P02): conspicuousness only required in case of a writing
#guard (merchantabilityExcluded {mentionsMerchantability := true, inWriting := false} == 1)

-- oral disclaimer: fitness (P02): fitness exclusion must be by a writing
#guard (fitnessExcluded {mentionsMerchantability := true, inWriting := false, conspicuous := true} == 0)

-- conspicuous writing without merchantability: merch (P02): must mention merchantability
#guard (merchantabilityExcluded {mentionsMerchantability := false, inWriting := true, conspicuous := true} == 0)

-- conspicuous writing without merchantability: fitness (P02 P03): fitness needs only conspicuous writing
#guard (fitnessExcluded {mentionsMerchantability := false, inWriting := true, conspicuous := true} == 1)

-- as is: merch (P04 P05): as is excludes all implied warranties
#guard (merchantabilityExcluded {asIsLanguage := true} == 1)

-- as is: fitness (P04 P05): as is excludes all implied warranties
#guard (fitnessExcluded {asIsLanguage := true} == 1)

-- as is, circumstances otherwise: merch (P05): unless circumstances indicate otherwise
#guard (merchantabilityExcluded {asIsLanguage := true, circumstancesIndicateOtherwise := true} == 0)

-- as is, circumstances otherwise: fitness (P05): unless circumstances indicate otherwise
#guard (fitnessExcluded {asIsLanguage := true, circumstancesIndicateOtherwise := true} == 0)

-- as is fails but proper writing: merch (P02 P05): subdivision (2) route still works
#guard (merchantabilityExcluded {asIsLanguage := true, circumstancesIndicateOtherwise := true, mentionsMerchantability := true, inWriting := true, conspicuous := true} == 1)

-- examined, revealable defect: merch (P06): no implied warranty as to such defects
#guard (merchantabilityExcluded {buyerExaminedOrRefused := true, defectRevealableByExamination := true} == 1)

-- examined, revealable defect: fitness (P06): no implied warranty as to such defects
#guard (fitnessExcluded {buyerExaminedOrRefused := true, defectRevealableByExamination := true} == 1)

-- examined, hidden defect (P06): examination would not reveal it
#guard (merchantabilityExcluded {buyerExaminedOrRefused := true, defectRevealableByExamination := false} == 0 && fitnessExcluded {buyerExaminedOrRefused := true, defectRevealableByExamination := false} == 0)

-- not examined, revealable defect (P06): buyer neither examined nor refused
#guard (merchantabilityExcluded {buyerExaminedOrRefused := false, defectRevealableByExamination := true} == 0 && fitnessExcluded {buyerExaminedOrRefused := false, defectRevealableByExamination := true} == 0)

-- nothing (P02): no disclaimer
#guard (merchantabilityExcluded {} == 0 && fitnessExcluded {} == 0)

end CaliforniaLaw.COM.S2316

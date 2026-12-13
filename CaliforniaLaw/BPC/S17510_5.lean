/-!
# Business and Professions Code § 17510.5

Status: **passed**

## The law

Stats. 2004, Ch. 919, Sec. 1 (SB 1262, 2003-04 session). In force from 2005-01-01.

**P01** (a) The financial records of a soliciting organization shall be maintained on the basis of generally accepted accounting principles as defined by the American Institute of Certified Public Accountants, the Governmental Accounting Standards Board, or the Financial Accounting Standards Board.

**P02** (b) The disclosure requirement of paragraph (7) of subdivision (a) of Section 17510.3 shall be based on the same accounting principles used to maintain the soliciting organization’s
financial records.
-/

/-!
## Choices made where the text is open

- P02: if both records and disclosure use "other" bases, are they the "same accounting principles"? I treated equal bases as the same, so two "other" values match. A person may want to split "other" further.
- P02: I treated AICPA, GASB and FASB GAAP as different principles from each other, so mixing them fails.
- Records and disclosure both on `Basis.other`: "other" lumps cash, tax and other bases together, so it cannot be told whether they are the "same accounting principles" (P02).
- Records on GAAP as defined by one body (e.g. FASB) and disclosure on GAAP as defined by another (e.g. AICPA): whether these are "the same accounting principles" (P02) is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- disclosureComplies treats two 'other' bases as 'the same accounting principles'. But 'other' lumps different non-GAAP bases (e.g. cash vs tax basis) together, so a disclosure on cash basis with records on tax basis would wrongly count as the same. This is a coarse type, and (a) is violated in that case anyway.
- P02 read as a pure sameness requirement, kept separate from (a). This is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17510_5

/-- An accounting basis. -/
inductive Basis where
  /-- GAAP as defined by the American Institute of Certified Public Accountants (P01). -/
  | gaapAICPA
  /-- GAAP as defined by the Governmental Accounting Standards Board (P01). -/
  | gaapGASB
  /-- GAAP as defined by the Financial Accounting Standards Board (P01). -/
  | gaapFASB
  /-- Any other basis (cash basis, tax basis, none, etc.). -/
  | other
  deriving DecidableEq, Repr

/-- A soliciting organization's records and its disclosure under BPC 17510.3(a)(7). -/
structure Case where
  /-- Basis on which the organization's financial records are maintained (P01). -/
  recordsBasis : Basis := Basis.other
  /-- Basis of the accounting principles used for the disclosure required by paragraph (7) of subdivision (a) of Section 17510.3 (P02). -/
  disclosureBasis : Basis := Basis.other
  deriving DecidableEq, Repr

/-- 1 if the financial records are maintained on a generally accepted accounting principles basis as defined by AICPA, GASB or FASB (P01); else 0. Does NOT cover the disclosure. -/
-- "The financial records of a soliciting organization shall be maintained on the basis of
-- generally accepted accounting principles as defined by the American Institute of Certified
-- Public Accountants, the Governmental Accounting Standards Board, or the Financial
-- Accounting Standards Board."
def recordsComply (c : Case) : Nat :=
  if c.recordsBasis == Basis.other then 0 else 1

/-- 1 if the 17510.3(a)(7) disclosure is based on the same accounting principles used to maintain the records (P02); else 0. Does NOT cover whether the records themselves are GAAP. -/
-- "The disclosure requirement of paragraph (7) ... shall be based on the same accounting
-- principles used to maintain the soliciting organization's financial records."
-- Plainest reading: the two bases are equal (two "other" bases count as the same).
def disclosureComplies (c : Case) : Nat :=
  if c.disclosureBasis == c.recordsBasis then 1 else 0

#guard recordsComply {} == 0
#guard recordsComply { recordsBasis := Basis.gaapAICPA } == 1
#guard recordsComply { recordsBasis := Basis.gaapGASB } == 1
#guard recordsComply { recordsBasis := Basis.gaapFASB } == 1
#guard disclosureComplies {} == 1
#guard disclosureComplies { recordsBasis := Basis.gaapFASB, disclosureBasis := Basis.gaapFASB } == 1
#guard disclosureComplies { recordsBasis := Basis.gaapFASB, disclosureBasis := Basis.gaapGASB } == 0
#guard disclosureComplies { recordsBasis := Basis.gaapAICPA, disclosureBasis := Basis.other } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- records AICPA GAAP (P01): GAAP as defined by AICPA
#guard (recordsComply {recordsBasis := Basis.gaapAICPA} == 1)

-- records GASB GAAP (P01): GAAP as defined by GASB
#guard (recordsComply {recordsBasis := Basis.gaapGASB} == 1)

-- records FASB GAAP (P01): GAAP as defined by FASB
#guard (recordsComply {recordsBasis := Basis.gaapFASB} == 1)

-- records other basis (P01): not GAAP
#guard (recordsComply {recordsBasis := Basis.other} == 0)

-- records default (P01): default basis is other
#guard (recordsComply {} == 0)

-- records GAAP, disclosure other (P01): records test ignores disclosure
#guard (recordsComply {recordsBasis := Basis.gaapFASB, disclosureBasis := Basis.other} == 1)

-- records other, disclosure GAAP (P01): GAAP disclosure does not cure non-GAAP records
#guard (recordsComply {recordsBasis := Basis.other, disclosureBasis := Basis.gaapFASB} == 0)

-- disclosure same FASB (P02): same principles as records
#guard (disclosureComplies {recordsBasis := Basis.gaapFASB, disclosureBasis := Basis.gaapFASB} == 1)

-- disclosure same GASB (P02): same principles as records
#guard (disclosureComplies {recordsBasis := Basis.gaapGASB, disclosureBasis := Basis.gaapGASB} == 1)

-- disclosure same AICPA (P02): same principles as records
#guard (disclosureComplies {recordsBasis := Basis.gaapAICPA, disclosureBasis := Basis.gaapAICPA} == 1)

-- records GAAP, disclosure other (P02): disclosure not on same principles as records
#guard (disclosureComplies {recordsBasis := Basis.gaapFASB, disclosureBasis := Basis.other} == 0)

-- records other, disclosure GAAP (P02): disclosure not on same principles as records
#guard (disclosureComplies {recordsBasis := Basis.other, disclosureBasis := Basis.gaapGASB} == 0)

-- records GASB, disclosure other (P02): different principles
#guard (disclosureComplies {recordsBasis := Basis.gaapGASB, disclosureBasis := Basis.other} == 0)

end CaliforniaLaw.BPC.S17510_5

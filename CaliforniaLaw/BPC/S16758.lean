/-!
# Business and Professions Code § 16758

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In any action or proceeding brought by the Attorney General or any district attorney for the violation of this chapter no person shall be excused from attending, testifying or producing books, papers, or documents in obedience to subpena or under order of court on the ground that the testimony or evidence required of him may tend to incriminate him or subject him to any penalty.

**P02** No individual shall be prosecuted or subjected to any penalty for or on account of any transaction, matter or thing concerning which he may so testify or produce evidence in any action or proceeding brought by the Attorney General or a district attorney under this chapter.
-/

/-!
## Choices made where the text is open

- When the proceeding is not covered (not brought by the AG or a DA under the chapter, or no subpoena or order), this section says nothing. I return the person's own claim as the answer for "excused". Is that wanted, or should it be false?
- P02 "so testify": does immunity need the testimony to have been compelled under P01, or does any testimony or production in the covered proceeding count? I do not require compulsion.
- P02 says "individual" while P01 says "person"; the header already treats P02 as individuals only.
- P02 says "may so testify": I read it as testimony actually given, not testimony that could be given.
- Whether a person is "excused" when the proceeding is not brought by the AG or a DA under this chapter: the section says nothing either way.
- Whether `excused` should be true when the person is not compelled by subpoena or order, or does not invoke the incrimination ground: P01 only states the rule when both are present.
- Whether immunity under P02 requires that the testimony was compelled by subpoena/order or given over an incrimination claim ("so testify" may refer back to P01's compelled testimony) — cases with actuallyTestifiedOrProduced true but compelledBySubpoenaOrOrder or claimsIncriminationGround false are left out.
-/

/-!
## Points a checker marked as unclear or missing

- when the proceeding is not one brought by the AG or a DA under the chapter, excused returns whether the incrimination ground was claimed. The section is silent there; whether that ground actually succeeds is up to other law.
- in P02, 'concerning which he may so testify' could cover matters he may be compelled to testify about, or only matters he actually testified about or produced evidence on. The code requires actual testimony or production, and it does not require that the testimony was compelled ('so'). Both are fair readings.
- P02 protects only an 'individual'. The code folds being an individual into actuallyTestifiedOrProduced, so the user must set that field false for a non-individual.
-/

namespace CaliforniaLaw.BPC.S16758

structure Case where
  /-- The action or proceeding is brought by the Attorney General or a district attorney for violation of this chapter (P01, P02). -/
  broughtByAGOrDAUnderChapter : Bool := true
  /-- The person is required to attend, testify or produce books, papers or documents by subpoena or court order (P01). -/
  compelledBySubpoenaOrOrder : Bool := true
  /-- The person invokes self-incrimination or exposure to penalty as the ground for refusing (P01). -/
  claimsIncriminationGround : Bool := true
  /-- The person is an individual who actually testified or produced evidence in that action or proceeding (P02). -/
  actuallyTestifiedOrProduced : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is excused from attending, testifying or producing on the ground of self-incrimination or penalty (P01). True means excused; the section says never excused when the proceeding is covered. Does NOT cover other grounds for refusal. -/
-- "In any action or proceeding brought by the Attorney General or any district attorney for the violation of this
-- chapter no person shall be excused from attending, testifying or producing books, papers, or documents in obedience
-- to subpena or under order of court on the ground that the testimony or evidence required of him may tend to incriminate
-- him or subject him to any penalty."
-- Reading: when covered, never excused. When not covered the section is silent, so the ground stands as claimed.
def excused (c : Case) : Bool :=
  if c.broughtByAGOrDAUnderChapter && c.compelledBySubpoenaOrOrder then false
  else c.claimsIncriminationGround

/-- Whether the individual is protected from prosecution or penalty for the matter on which they testified or produced evidence (P02). True means protected. Does NOT cover the effect of BPC 16759 on investigations. -/
-- "No individual shall be prosecuted or subjected to any penalty for or on account of any transaction, matter or thing
-- concerning which he may so testify or produce evidence in any action or proceeding brought by the Attorney General or
-- a district attorney under this chapter."
-- Reading: protected if the proceeding is covered and the individual actually testified or produced.
def immuneFromProsecution (c : Case) : Bool :=
  c.broughtByAGOrDAUnderChapter && c.actuallyTestifiedOrProduced

#guard excused {} == false
#guard excused { broughtByAGOrDAUnderChapter := false } == true
#guard excused { compelledBySubpoenaOrOrder := false } == true
#guard excused { broughtByAGOrDAUnderChapter := false, claimsIncriminationGround := false } == false
#guard excused { claimsIncriminationGround := false } == false
#guard immuneFromProsecution {} == false
#guard immuneFromProsecution { actuallyTestifiedOrProduced := true } == true
#guard immuneFromProsecution { actuallyTestifiedOrProduced := true, broughtByAGOrDAUnderChapter := false } == false
#guard immuneFromProsecution { actuallyTestifiedOrProduced := true, compelledBySubpoenaOrOrder := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered proceeding, subpoenaed, claims incrimination (P01): no person shall be excused on the ground of incrimination
#guard (excused ({ broughtByAGOrDAUnderChapter := true, compelledBySubpoenaOrOrder := true, claimsIncriminationGround := true, actuallyTestifiedOrProduced := false } : Case) == false)

-- covered proceeding, defaults (P01): defaults are a covered proceeding with compelled attendance and the incrimination claim
#guard (excused ({} : Case) == false)

-- covered, already testified, still not excused (P01 P02): testifying does not change the P01 rule
#guard (excused ({ actuallyTestifiedOrProduced := true } : Case) == false)

-- testified in AG/DA proceeding is immune (P02): no individual shall be prosecuted for matters on which he testifies
#guard (immuneFromProsecution ({ broughtByAGOrDAUnderChapter := true, compelledBySubpoenaOrOrder := true, claimsIncriminationGround := true, actuallyTestifiedOrProduced := true } : Case) == true)

-- testified, default flags (P02): covered proceeding plus testimony gives immunity
#guard (immuneFromProsecution ({ actuallyTestifiedOrProduced := true } : Case) == true)

-- did not testify, no immunity (P02): immunity covers only matters he testified to or produced evidence on
#guard (immuneFromProsecution ({ actuallyTestifiedOrProduced := false } : Case) == false)

-- defaults, no testimony (P02): no testimony given
#guard (immuneFromProsecution ({} : Case) == false)

-- testified but proceeding not by AG/DA (P02): immunity limited to proceedings brought by AG or DA under this chapter
#guard (immuneFromProsecution ({ broughtByAGOrDAUnderChapter := false, actuallyTestifiedOrProduced := true } : Case) == false)

-- not AG/DA and no testimony (P02): neither condition met
#guard (immuneFromProsecution ({ broughtByAGOrDAUnderChapter := false, actuallyTestifiedOrProduced := false } : Case) == false)

-- not AG/DA, all else false (P02): no covered proceeding and no testimony
#guard (immuneFromProsecution ({ broughtByAGOrDAUnderChapter := false, compelledBySubpoenaOrOrder := false, claimsIncriminationGround := false, actuallyTestifiedOrProduced := false } : Case) == false)

-- covered, no testimony, other flags false (P02): no testimony so nothing to be immune for
#guard (immuneFromProsecution ({ broughtByAGOrDAUnderChapter := true, compelledBySubpoenaOrOrder := false, claimsIncriminationGround := false, actuallyTestifiedOrProduced := false } : Case) == false)

-- both functions in one covered case (P01 P02): must testify, and gets immunity for it
#guard (excused ({ actuallyTestifiedOrProduced := true } : Case) == false && immuneFromProsecution ({ actuallyTestifiedOrProduced := true } : Case) == true)

end CaliforniaLaw.BPC.S16758

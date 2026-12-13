/-!
# Business and Professions Code § 17087

Status: **passed**

## The law

Stats. 1961, Ch. 795. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** In any action or proceeding, civil or criminal, brought by the Attorney General or any district attorney for the violation of this chapter, no person shall be excused from attending, testifying or producing books, papers, or documents in obedience to subpoena or under order of court on the ground that the testimony or evidence required of him may tend to incriminate him or subject him to any penalty.

**P02** No individual shall be prosecuted or subjected to any penalty for or on account of any transaction, matter, or thing concerning which he may so testify or produce evidence in any action or proceeding brought by the Attorney General or
district attorney under this chapter.
-/

/-!
## Choices made where the text is open

- P02 says "concerning which he may so testify or produce evidence". Does "so" mean the immunity applies only when the person testified under subpoena or court order (as in P01)? I did not require that; I required only that the person did testify or produce in an AG/DA proceeding under this chapter.
- P02 protects "any individual" from prosecution or penalty. Does it also bar penalties in a different jurisdiction or proceeding? I modelled it as a plain yes/no and did not narrow it.
- Whether notExcusedOnIncriminationGround is true when the person does not raise the self-incrimination/penalty objection (objectsSelfIncrimination false); the rule only addresses that ground.
- Whether P02 immunity ("concerning which he may so testify") requires that the testimony was compelled by subpoena/court order, or that the person claimed the privilege; tests hold both true.
-/

/-!
## Points a checker marked as unclear or missing

- notExcusedOnIncriminationGround returns false when objectsSelfIncrimination is false. The P01 rule (that the ground is unavailable) holds whether or not the person raises it, but the code can fairly be read as answering only when the objection is made.
- P02 'so testify' is read as testimony given in obedience to a subpoena or court order, so voluntary testimony gets no immunity. This is a fair reading of 'so', which points back to P01.
- P02 says 'individual' while P01 says 'person'. The code limits immunity to individuals, which follows the words.
-/

namespace CaliforniaLaw.BPC.S17087

/-- A person asked to testify or produce evidence. -/
structure Case where
  /-- The action or proceeding (civil or criminal) was brought by the Attorney General or a district attorney (P01-P02). -/
  broughtByAGOrDA : Bool := false
  /-- It was brought for a violation of this chapter (P01-P02). -/
  forViolationOfChapter : Bool := false
  /-- The person was required by subpoena or court order to attend, testify or produce books, papers or documents (P01). -/
  underSubpoenaOrOrder : Bool := false
  /-- The person's objection is that the evidence may tend to incriminate them or subject them to a penalty (P01). -/
  objectsSelfIncrimination : Bool := false
  /-- The person is an individual (not an entity) (P02). -/
  isIndividual : Bool := false
  /-- The person did testify or produce evidence concerning the transaction, matter or thing in question in such a proceeding (P02). -/
  didTestifyOrProduce : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may NOT be excused from attending, testifying or producing evidence on the self-incrimination/penalty ground (P01). Does NOT cover other grounds for excusal. -/
/- "In any action or proceeding, civil or criminal, brought by the Attorney General or any
   district attorney for the violation of this chapter, no person shall be excused from
   attending, testifying or producing books, papers, or documents in obedience to subpoena or
   under order of court on the ground that the testimony or evidence required of him may tend
   to incriminate him or subject him to any penalty." -/
def notExcusedOnIncriminationGround (c : Case) : Bool :=
  c.broughtByAGOrDA && c.forViolationOfChapter && c.underSubpoenaOrOrder && c.objectsSelfIncrimination

/-- True if the person is protected from prosecution or penalty for the transaction, matter or thing they testified or produced evidence about (P02). False means this section gives no such protection. -/
/- "No individual shall be prosecuted or subjected to any penalty for or on account of any
   transaction, matter, or thing concerning which he may so testify or produce evidence in any
   action or proceeding brought by the Attorney General or district attorney under this chapter."
   Reading: "so" points back to P01, i.e. testimony in obedience to subpoena or court order;
   voluntary testimony earns no immunity. The self-incrimination objection itself is not required. -/
def protectedFromProsecution (c : Case) : Bool :=
  c.isIndividual && c.didTestifyOrProduce && c.broughtByAGOrDA &&
  c.forViolationOfChapter && c.underSubpoenaOrOrder

#guard notExcusedOnIncriminationGround { broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true } == true
#guard notExcusedOnIncriminationGround { broughtByAGOrDA := false, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true } == false
#guard notExcusedOnIncriminationGround { broughtByAGOrDA := true, forViolationOfChapter := false, underSubpoenaOrOrder := true, objectsSelfIncrimination := true } == false
#guard notExcusedOnIncriminationGround { broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := false, objectsSelfIncrimination := true } == false
#guard protectedFromProsecution { broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, isIndividual := true, didTestifyOrProduce := true } == true
#guard protectedFromProsecution { broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := false, isIndividual := true, didTestifyOrProduce := true } == false
#guard protectedFromProsecution { broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, isIndividual := false, didTestifyOrProduce := true } == false
#guard protectedFromProsecution { broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, isIndividual := true, didTestifyOrProduce := false } == false
#guard protectedFromProsecution { broughtByAGOrDA := false, forViolationOfChapter := true, underSubpoenaOrOrder := true, isIndividual := true, didTestifyOrProduce := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all P01 conditions met (P01): AG/DA action for chapter violation, under subpoena, self-incrimination objection: no person shall be excused
#guard (notExcusedOnIncriminationGround {broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true} == true)

-- P01 not brought by AG or DA (P01): P01 covers only actions brought by the AG or a district attorney
#guard (notExcusedOnIncriminationGround {broughtByAGOrDA := false, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true} == false)

-- P01 not for violation of chapter (P01): P01 covers only actions for violation of this chapter
#guard (notExcusedOnIncriminationGround {broughtByAGOrDA := true, forViolationOfChapter := false, underSubpoenaOrOrder := true, objectsSelfIncrimination := true} == false)

-- P01 no subpoena or order (P01): P01 speaks of attendance/testimony in obedience to subpoena or court order
#guard (notExcusedOnIncriminationGround {broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := false, objectsSelfIncrimination := true} == false)

-- P01 applies to non-individual person (P01): P01 says 'no person'; individual status and whether they already testified do not matter
#guard (notExcusedOnIncriminationGround {broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := false, didTestifyOrProduce := false} == true)

-- immunity all conditions (P01 P02): individual testified in AG/DA proceeding under this chapter: not to be prosecuted
#guard (protectedFromProsecution {broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := true, didTestifyOrProduce := true} == true)

-- immunity not an individual (P02): P02 protects only individuals
#guard (protectedFromProsecution {broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := false, didTestifyOrProduce := true} == false)

-- immunity did not testify (P02): protection is for matters concerning which the individual testified or produced evidence
#guard (protectedFromProsecution {broughtByAGOrDA := true, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := true, didTestifyOrProduce := false} == false)

-- immunity not AG/DA (P02): P02 requires proceeding brought by AG or district attorney
#guard (protectedFromProsecution {broughtByAGOrDA := false, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := true, didTestifyOrProduce := true} == false)

-- immunity not under this chapter (P02): P02 requires proceeding under this chapter
#guard (protectedFromProsecution {broughtByAGOrDA := true, forViolationOfChapter := false, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := true, didTestifyOrProduce := true} == false)

-- immunity neither AG nor chapter (P02): both proceeding conditions fail
#guard (protectedFromProsecution {broughtByAGOrDA := false, forViolationOfChapter := false, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := true, didTestifyOrProduce := true} == false)

-- P01 individual who testified but not AG action (P01): P01 still requires AG/DA action
#guard (notExcusedOnIncriminationGround {broughtByAGOrDA := false, forViolationOfChapter := true, underSubpoenaOrOrder := true, objectsSelfIncrimination := true, isIndividual := true, didTestifyOrProduce := true} == false)

-- audit 1 case 0 (whole section): 'So' points back to P01's testimony 'in obedience to subpoena or under order of court'. P02 separately requires that the proceeding be brought by the AG or DA, so 'so' must add something more: compulsion. Voluntary testimony given without a subpoena or order therefore earns no immunity under this section.
#guard (protectedFromProsecution { broughtByAGOrDA := true, forViolationOfChapter := true, isIndividual := true, didTestifyOrProduce := true, underSubpoenaOrOrder := false } == false)

end CaliforniaLaw.BPC.S17087

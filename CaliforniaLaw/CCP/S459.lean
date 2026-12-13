/-!
# Code of Civil Procedure § 459

Status: **passed**

## The law

Stats. 1907, Ch. 372. In force from between 1907-01-01 and 1909-01-01 (exact day not in files).

**P01** In pleading a private statute, or an ordinance of a county or municipal corporation, or a right derived therefrom, it is sufficient to refer to such statute or ordinance by its title and the day of its passage.

**P02** In pleading the performance of conditions precedent under a statute or an ordinance of a county or municipal corporation, or of a right derived therefrom, it is not necessary to state the facts showing such performance, but it may be stated generally that the party duly performed all the conditions on his part required thereby; if such allegations be controverted the party pleading must establish on the trial the facts showing such performance.
-/

/-!
## Choices made where the text is open

- P01: "sufficient" is read as a safe harbour; a pleading that cites only the title is treated as insufficient under this section, though other pleading methods might be valid elsewhere.
- P01: "title and the day of its passage" read as both required ("and").
- P02: a pleading stating specific facts of performance is treated as sufficient too, though the text only says facts are "not necessary".
- Private statute, ordinance or derived right pleaded with only the title, only the day of passage, or neither: the section says title and day are "sufficient" but does not say anything less is insufficient (e.g. setting out the statute in full).
- Conditions precedent where the pleading states neither general performance nor the facts: the section does not itself say this is insufficient.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says title-and-day is 'sufficient', not that it is the only sufficient form; the code returns false whenever title and day are not both cited (e.g. if the statute is pleaded in full). The section does not say other forms are insufficient, so this is outside what the words decide rather than a contradiction.
- P02's trial-proof consequence (if allegations are controverted, the pleader must prove the facts of performance) is not modeled.
- P02 applies to conditions precedent under any statute (not only private ones); the model's 'conditionsPrecedent' kind does not distinguish, which is consistent.
-/

namespace CaliforniaLaw.CCP.S459

/-- What kind of thing is being pleaded. -/
inductive Pleaded where
  /-- A private statute (P01). -/
  | privateStatute
  /-- An ordinance of a county or municipal corporation (P01). -/
  | ordinance
  /-- A right derived from a private statute or ordinance (P01). -/
  | derivedRight
  /-- Performance of conditions precedent under a statute or ordinance, or a right derived from it (P02). -/
  | conditionsPrecedent
  deriving DecidableEq, Repr

/-- Facts about one allegation in a pleading. -/
structure Case where
  /-- What is being pleaded. -/
  kind : Pleaded := Pleaded.privateStatute
  /-- The pleading refers to the statute or ordinance by its title (P01). -/
  citesTitle : Bool := false
  /-- The pleading refers to the day of passage (P01). -/
  citesDayOfPassage : Bool := false
  /-- For conditions precedent: the pleading states generally that the party duly performed all conditions on their part (P02). -/
  statesPerformanceGenerally : Bool := false
  /-- For conditions precedent: the pleading states the specific facts showing performance (P02). -/
  statesPerformanceFacts : Bool := false
  deriving DecidableEq, Repr

/-- Whether the allegation is sufficient in form under this section (true = sufficient). Does not cover proof at trial. -/
-- "it is sufficient to refer to such statute or ordinance by its title and the day of its passage" (P01)
-- "it is not necessary to state the facts showing such performance, but it may be stated generally
-- that the party duly performed all the conditions on his part required thereby" (P02)
def pleadingSufficient (c : Case) : Bool :=
  match c.kind with
  | Pleaded.conditionsPrecedent => c.statesPerformanceGenerally || c.statesPerformanceFacts
  | _ => c.citesTitle && c.citesDayOfPassage

#guard pleadingSufficient { citesTitle := true, citesDayOfPassage := true } = true
#guard pleadingSufficient { citesTitle := true } = false
#guard pleadingSufficient { citesDayOfPassage := true } = false
#guard pleadingSufficient { kind := Pleaded.ordinance, citesTitle := true, citesDayOfPassage := true } = true
#guard pleadingSufficient { kind := Pleaded.derivedRight, citesTitle := true } = false
#guard pleadingSufficient { kind := Pleaded.conditionsPrecedent, statesPerformanceGenerally := true } = true
#guard pleadingSufficient { kind := Pleaded.conditionsPrecedent } = false
#guard pleadingSufficient { kind := Pleaded.conditionsPrecedent, statesPerformanceFacts := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private statute by title and day (P01): sufficient to refer by title and day of passage
#guard (pleadingSufficient {kind := Pleaded.privateStatute, citesTitle := true, citesDayOfPassage := true} == true)

-- ordinance by title and day (P01): same rule for county/municipal ordinance
#guard (pleadingSufficient {kind := Pleaded.ordinance, citesTitle := true, citesDayOfPassage := true} == true)

-- derived right by title and day (P01): same rule for right derived therefrom
#guard (pleadingSufficient {kind := Pleaded.derivedRight, citesTitle := true, citesDayOfPassage := true} == true)

-- private statute title, day and extra facts (P01): title and day suffice
#guard (pleadingSufficient {kind := Pleaded.privateStatute, citesTitle := true, citesDayOfPassage := true, statesPerformanceFacts := true} == true)

-- ordinance title, day, general performance (P01): title and day suffice
#guard (pleadingSufficient {kind := Pleaded.ordinance, citesTitle := true, citesDayOfPassage := true, statesPerformanceGenerally := true} == true)

-- derived right with everything (P01): title and day suffice
#guard (pleadingSufficient {kind := Pleaded.derivedRight, citesTitle := true, citesDayOfPassage := true, statesPerformanceGenerally := true, statesPerformanceFacts := true} == true)

-- conditions precedent stated generally (P02): may be stated generally; facts not necessary
#guard (pleadingSufficient {kind := Pleaded.conditionsPrecedent, statesPerformanceGenerally := true} == true)

-- conditions precedent facts stated (P02): stating facts is permitted, just not necessary
#guard (pleadingSufficient {kind := Pleaded.conditionsPrecedent, statesPerformanceFacts := true} == true)

-- conditions precedent both (P02): sufficient
#guard (pleadingSufficient {kind := Pleaded.conditionsPrecedent, statesPerformanceGenerally := true, statesPerformanceFacts := true} == true)

-- conditions precedent general plus title and day (P02): general statement suffices
#guard (pleadingSufficient {kind := Pleaded.conditionsPrecedent, citesTitle := true, citesDayOfPassage := true, statesPerformanceGenerally := true} == true)

-- conditions precedent facts plus title (P02): facts suffice
#guard (pleadingSufficient {kind := Pleaded.conditionsPrecedent, citesTitle := true, statesPerformanceFacts := true} == true)

-- conditions precedent general, no citation (P02): P02 imposes no citation requirement
#guard (decide (pleadingSufficient {kind := Pleaded.conditionsPrecedent, citesTitle := false, citesDayOfPassage := false, statesPerformanceGenerally := true} = true))

-- default kind title and day (P01): default kind is private statute
#guard (pleadingSufficient {citesTitle := true, citesDayOfPassage := true} == true)

end CaliforniaLaw.CCP.S459

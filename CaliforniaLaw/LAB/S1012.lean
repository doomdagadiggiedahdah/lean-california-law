/-!
# Labor Code § 1012

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 199. In force from 1984-01-01.

**P01** Any person engaged in the production, manufacture, or sale of any article of merchandise in this state, or any person engaged in the performance of any acts or services of a private, public, or quasi-public nature for profit, who willfully misrepresents or falsely states that members of trades unions, labor associations, or labor organizations were engaged or employed in the manufacture, production, or sale of such article or in the performance of such acts or services, is guilty of a misdemeanor punishable by a fine of not more than one thousand dollars ($1,000), or by imprisonment in the county jail for not more than 90 days, or both.
-/

namespace CaliforniaLaw.LAB.S1012

/-- Facts about a statement concerning union labor (LAB 1012). -/
structure Case where
  /-- The person is engaged in production, manufacture or sale of merchandise in this state (P01). -/
  engagedInMerchandiseInState : Bool := false
  /-- The person is engaged in performing acts or services of a private, public or quasi-public nature for profit (P01). -/
  engagedInServicesForProfit : Bool := false
  /-- The person stated that members of trades unions, labor associations or labor organizations were engaged or employed in making, producing or selling the article or performing the acts or services (P01). -/
  statedUnionMembersEmployed : Bool := false
  /-- That statement was false (P01). -/
  statementFalse : Bool := false
  /-- The person made the misrepresentation or false statement willfully (P01). -/
  willful : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is guilty of the misdemeanor (P01). Does NOT cover the sentence actually imposed. -/
/- "Any person engaged in the production, manufacture, or sale of any article of merchandise in this
   state, or any person engaged in the performance of any acts or services of a private, public, or
   quasi-public nature for profit, who willfully misrepresents or falsely states that members of
   trades unions ... were engaged or employed ... is guilty of a misdemeanor"
   Either kind of engagement suffices; the statement, its falsity and willfulness are all needed. -/
def isGuilty (c : Case) : Bool :=
  (c.engagedInMerchandiseInState || c.engagedInServicesForProfit)
    && c.statedUnionMembersEmployed && c.statementFalse && c.willful

/-- Maximum fine in cents (P01); 0 if not guilty. Does NOT cover imprisonment. -/
/- "a fine of not more than one thousand dollars ($1,000)" = 100000 cents. -/
def maxFineCents (c : Case) : Nat :=
  if isGuilty c then 100000 else 0

/-- Maximum county jail term in days (P01); 0 if not guilty. Does NOT cover fines. -/
/- "imprisonment in the county jail for not more than 90 days, or both." -/
def maxJailDays (c : Case) : Nat :=
  if isGuilty c then 90 else 0

#guard isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true }
#guard isGuilty { engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true }
#guard !isGuilty { statedUnionMembersEmployed := true, statementFalse := true, willful := true }
#guard !isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := false, statementFalse := true, willful := true }
#guard !isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := false, willful := true }
#guard !isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := false }
#guard maxFineCents { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 100000
#guard maxFineCents { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := false } == 0
#guard maxJailDays { engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 90
#guard maxJailDays {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- merchant willful false union claim guilty (P01): all elements met
#guard (isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == true)

-- service provider willful false union claim guilty (P01): services for profit covered
#guard (isGuilty { engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == true)

-- both kinds of business guilty (P01): either suffices
#guard (isGuilty { engagedInMerchandiseInState := true, engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == true)

-- neither business (P01): person must be engaged in listed business
#guard (isGuilty { statedUnionMembersEmployed := true, statementFalse := true, willful := true } == false)

-- not willful (P01): must be willful
#guard (isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := false } == false)

-- true statement (P01): must misrepresent or falsely state
#guard (isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := false, willful := true } == false)

-- no union statement (P01): statement must concern union members
#guard (isGuilty { engagedInMerchandiseInState := true, statedUnionMembersEmployed := false, statementFalse := true, willful := true } == false)

-- max fine when guilty (P01): not more than $1,000
#guard (maxFineCents { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 100000)

-- max jail when guilty (P01): not more than 90 days
#guard (maxJailDays { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 90)

-- max fine services guilty (P01): $1,000
#guard (maxFineCents { engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 100000)

-- max jail services guilty (P01): 90 days
#guard (maxJailDays { engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 90)

-- fine zero not willful (P01): not guilty
#guard (maxFineCents { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := false } == 0)

-- jail zero not willful (P01): not guilty
#guard (maxJailDays { engagedInMerchandiseInState := true, statedUnionMembersEmployed := true, statementFalse := true, willful := false } == 0)

-- fine zero no business (P01): not guilty
#guard (maxFineCents { statedUnionMembersEmployed := true, statementFalse := true, willful := true } == 0)

-- jail zero true statement (P01): not guilty
#guard (maxJailDays { engagedInServicesForProfit := true, statedUnionMembersEmployed := true, statementFalse := false, willful := true } == 0)

-- defaults (P01): nothing done
#guard (isGuilty {} == false && maxFineCents {} == 0 && maxJailDays {} == 0)

end CaliforniaLaw.LAB.S1012

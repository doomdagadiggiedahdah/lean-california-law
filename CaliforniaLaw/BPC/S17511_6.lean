/-!
# Business and Professions Code § 17511.6

Status: **passed**

## The law

Stats. 1985, Ch. 1009, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** Every telephonic seller shall file with the Attorney General, in the form prescribed by the Attorney General, an irrevocable consent appointing the Attorney General to act as the seller’s attorney to receive service of any lawful process in any noncriminal suit, action, or proceeding against the seller or the seller’s successor, executor, or administrator, which may arise under this article, when the agent designated pursuant to subdivision (o) of Section 17511.4 has resigned and has not been replaced or if the agent so designated cannot with reasonable diligence be found at the address designated pursuant to subdivision (o) of Section 17511.4 or if no
agent has been designated pursuant thereto.

**P02** When service is made upon the Attorney General in conformance with this section, it shall have the same force and validity as if served personally on the seller.

**P03** Service may be made by leaving a copy of the process in the office of the Attorney General, but it shall not be effective unless both of the following are done:

**P04** (a) When service is effected pursuant to this section, the plaintiff shall forthwith send by first-class mail a notice of the service and a copy of the process to the defendant or respondent at the last address on file with the department.

**P05** (b) The plaintiff’s affidavit of compliance with this section shall be filed in the case on or before the return date of the process, if any, or within such further time as the court allows.
-/

/-!
## Choices made where the text is open

- Whether service is ineffective when the seller never filed the consent (consentFiled false) is not stated; read as required, since the Attorney General's agency arises from the consent.
- "forthwith" (mailing) and "reasonable diligence" are left to a court; the model takes them from the header flags.
- Header has no fact for whether mailing went to the "last address on file with the department"; noticeMailed is assumed to include that.
- The header has no fact for who the defendant is (seller vs successor, executor, or administrator, and whether the seller is a telephonic seller); assumed.
- Seller never filed the consent (consentFiled false) but all other steps done: P01 makes filing a duty of the seller; the section does not say whether service through the Attorney General fails without the filed consent.
- Copy not left in the Attorney General's office (leftWithAttorneyGeneral false) but notice and affidavit done: P03 says service "may" be made by leaving a copy, so other ways of serving the Attorney General are not clearly excluded.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires that the seller actually filed the consent (consentFiled). P01 makes filing a duty, and P02 gives effect to service 'in conformance with this section'. The section does not say whether service on the AG works when a seller failed to file, so requiring the filing is a fair reading.
- The section does not say what happens when there is no return date and the court has not allowed extra time. affidavitFiledInTime takes in both timing options as one flag.
-/

namespace CaliforniaLaw.BPC.S17511_6

/-- Facts about service of process on a telephonic seller through the Attorney General (B&P 17511.6). -/
structure Case where
  /-- The suit is noncriminal and arises under this article (P01). -/
  noncriminalUnderArticle : Bool := true
  /-- The seller filed the irrevocable consent with the Attorney General (P01). -/
  consentFiled : Bool := true
  /-- No agent was designated under 17511.4(o) (P01). -/
  noAgentDesignated : Bool := false
  /-- The designated agent resigned and has not been replaced (P01). -/
  agentResignedNotReplaced : Bool := false
  /-- The designated agent cannot with reasonable diligence be found at the designated address (P01). -/
  agentNotFound : Bool := false
  /-- A copy of the process was left in the Attorney General's office (P03). -/
  leftWithAttorneyGeneral : Bool := false
  /-- The plaintiff forthwith sent notice and a copy of process by first-class mail to the defendant's last address on file with the department (P04). -/
  noticeMailed : Bool := false
  /-- The plaintiff's affidavit of compliance was filed on or before the return date, or within further time allowed by the court (P05). -/
  affidavitFiledInTime : Bool := false
  deriving DecidableEq, Repr

-- P01: "... when the agent designated ... has resigned and has not been replaced or if the agent so
-- designated cannot with reasonable diligence be found at the address designated ... or if no agent
-- has been designated". Any one of the three triggers.
def agentConditionMet (c : Case) : Bool :=
  c.agentResignedNotReplaced || c.agentNotFound || c.noAgentDesignated

/-- Whether service on the Attorney General is effective, with the same force as personal service on the seller (P02-P05). -/
-- P02: "When service is made upon the Attorney General in conformance with this section, it shall
-- have the same force and validity as if served personally on the seller."
-- P03: "Service may be made by leaving a copy of the process in the office of the Attorney General,
-- but it shall not be effective unless both of the following are done:" P04 (mail notice) and
-- P05 (affidavit filed in time). Both are required.
def serviceEffective (c : Case) : Bool :=
  c.noncriminalUnderArticle && c.consentFiled && agentConditionMet c
    && c.leftWithAttorneyGeneral && c.noticeMailed && c.affidavitFiledInTime

#guard serviceEffective { noAgentDesignated := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true } == true
#guard serviceEffective { agentResignedNotReplaced := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true } == true
#guard serviceEffective { agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true } == true
#guard serviceEffective { leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true } == false
#guard serviceEffective { agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := false, affidavitFiledInTime := true } == false
#guard serviceEffective { agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := false } == false
#guard serviceEffective { agentNotFound := true, leftWithAttorneyGeneral := false, noticeMailed := true, affidavitFiledInTime := true } == false
#guard serviceEffective { agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true, noncriminalUnderArticle := false } == false
#guard serviceEffective { agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true, consentFiled := false } == false
#guard serviceEffective {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no agent, all steps done (P01 P02 P03 P04 P05): trigger met, copy left, both (a) and (b) done
#guard (serviceEffective {noAgentDesignated := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == true)

-- agent resigned, all steps done (P01 P03 P04 P05): agent resigned and not replaced
#guard (serviceEffective {agentResignedNotReplaced := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == true)

-- agent not found, all steps done (P01 P03 P04 P05): agent cannot with reasonable diligence be found
#guard (serviceEffective {agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == true)

-- all three triggers, all steps (P01 P03 P04 P05): any trigger suffices
#guard (serviceEffective {noAgentDesignated := true, agentResignedNotReplaced := true, agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == true)

-- no trigger, all steps (P01): AG acts as attorney only when agent resigned, not found, or none designated
#guard (serviceEffective {leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == false)

-- no notice mailed (P03 P04): not effective unless both (a) and (b) done
#guard (serviceEffective {noAgentDesignated := true, leftWithAttorneyGeneral := true, noticeMailed := false, affidavitFiledInTime := true} == false)

-- no affidavit (P03 P05): affidavit required
#guard (serviceEffective {noAgentDesignated := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := false} == false)

-- neither notice nor affidavit (P03 P04 P05): both missing
#guard (serviceEffective {agentNotFound := true, leftWithAttorneyGeneral := true} == false)

-- resigned, no notice (P03 P04): notice required
#guard (serviceEffective {agentResignedNotReplaced := true, leftWithAttorneyGeneral := true, affidavitFiledInTime := true} == false)

-- not found, no affidavit (P03 P05): affidavit required
#guard (serviceEffective {agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true} == false)

-- criminal suit (P01): appointment covers only noncriminal suits arising under this article
#guard (serviceEffective {noncriminalUnderArticle := false, noAgentDesignated := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == false)

-- criminal, agent not found (P01): outside scope of appointment
#guard (serviceEffective {noncriminalUnderArticle := false, agentNotFound := true, leftWithAttorneyGeneral := true, noticeMailed := true, affidavitFiledInTime := true} == false)

-- default case (P01 P03): nothing done, no trigger
#guard (serviceEffective {} == false)

end CaliforniaLaw.BPC.S17511_6

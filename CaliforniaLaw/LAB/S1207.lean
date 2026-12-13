/-!
# Labor Code § 1207

Status: **passed**

## The law

Stats. 2021, Ch. 109, Sec. 1 (SB 657, 2021-22 session). In force from 2022-01-01.

**P01** In any instance in which an employer is required to physically post information, an employer may also distribute that information to employees by email with the document or documents attached.

**P02** Email distribution pursuant to this section shall not alter the employer’s obligation to physically display
the required posting.
-/

/-!
## Choices made where the text is open

- P01 permits email "with the document or documents attached". If an employer emails without attachments, this section does not clearly permit it. The header flag emailedWithAttachment is not used, because the function asks whether the employer may email as well.
- When physical posting is not required, I return false for both functions. The section only speaks to cases where posting is required; it does not forbid emailing otherwise.
- mayDistributeByEmail when the employer is not required to physically post: the section grants permission only where posting is required, but does not forbid emailing otherwise.
-/

/-!
## Points a checker marked as unclear or missing

- P01 permits email 'with the document or documents attached'. The code reports the permission without checking how the email was sent. That is a fair reading, since the function asks whether the employer may email, not whether a particular email complied.
-/

namespace CaliforniaLaw.LAB.S1207

/-- One employer posting obligation (LAB 1207). -/
structure Case where
  /-- P01: the employer is required by law to physically post the information. -/
  requiredToPostPhysically : Bool := true
  /-- P01: the employer also emails the information to employees with the documents attached. -/
  emailedWithAttachment : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer may distribute the information by email as well (P01). -/
/- P01: "In any instance in which an employer is required to physically post information, an employer
may also distribute that information to employees by email with the document or documents attached."
Reading: the permission exists whenever physical posting is required; whether the employer in fact
emailed (emailedWithAttachment) does not change what it is permitted to do. -/
def mayDistributeByEmail (c : Case) : Bool :=
  c.requiredToPostPhysically

/-- True if the employer must still physically display the posting (P02). Does not cover whether the posting is required by another law's terms. -/
/- P02: "Email distribution pursuant to this section shall not alter the employer's obligation to
physically display the required posting."
Reading: the physical duty stays whether or not the employer emails. -/
def mustStillPostPhysically (c : Case) : Bool :=
  c.requiredToPostPhysically

#guard mayDistributeByEmail {} == true
#guard mayDistributeByEmail { requiredToPostPhysically := false } == false
#guard mayDistributeByEmail { emailedWithAttachment := true } == true
#guard mayDistributeByEmail { requiredToPostPhysically := false, emailedWithAttachment := true } == false
#guard mustStillPostPhysically {} == true
#guard mustStillPostPhysically { emailedWithAttachment := true } == true
#guard mustStillPostPhysically { requiredToPostPhysically := false } == false
#guard mustStillPostPhysically { requiredToPostPhysically := false, emailedWithAttachment := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- required to post, not yet emailed: may email (P01): where required to post, employer may also email
#guard (mayDistributeByEmail {requiredToPostPhysically := true, emailedWithAttachment := false} == true)

-- required to post, emailed: may email (P01): where required to post, employer may also email
#guard (mayDistributeByEmail {requiredToPostPhysically := true, emailedWithAttachment := true} == true)

-- default case may email (P01): default is required to post
#guard (mayDistributeByEmail {} == true)

-- required, emailed: still must post (P02): email does not alter obligation to display
#guard (mustStillPostPhysically {requiredToPostPhysically := true, emailedWithAttachment := true} == true)

-- required, not emailed: must post (P02): posting obligation exists
#guard (mustStillPostPhysically {requiredToPostPhysically := true, emailedWithAttachment := false} == true)

-- default case must post (P02): required by default
#guard (mustStillPostPhysically {} == true)

-- not required, emailed: no posting duty (P01 P02): there is no obligation to leave unaltered
#guard (mustStillPostPhysically {requiredToPostPhysically := false, emailedWithAttachment := true} == false)

-- not required, not emailed: no posting duty (P02): no obligation exists
#guard (mustStillPostPhysically {requiredToPostPhysically := false, emailedWithAttachment := false} == false)

-- email does not change posting duty (P02): email distribution shall not alter the obligation
#guard (mustStillPostPhysically {emailedWithAttachment := true} == mustStillPostPhysically {emailedWithAttachment := false})

-- required and emailed: both true (P01 P02): may email and still must post
#guard ((mayDistributeByEmail {emailedWithAttachment := true} && mustStillPostPhysically {emailedWithAttachment := true}) == true)

-- emailed only is not a substitute (P02): email shall not alter obligation to physically display
#guard (decide (mustStillPostPhysically {requiredToPostPhysically := true, emailedWithAttachment := true} = true))

-- may email when required regardless of email flag (P01): permission depends only on posting requirement
#guard (mayDistributeByEmail {emailedWithAttachment := true} == mayDistributeByEmail {emailedWithAttachment := false})

end CaliforniaLaw.LAB.S1207

/-!
# Code of Civil Procedure § 391.7

Status: **passed**

## The law

Stats. 2011, Ch. 49, Sec. 1 (SB 731, 2011-12 session). In force from 2012-01-01.

**P01** (a) In addition to any other relief provided in this title, the court may, on its own motion or the motion of any party, enter a prefiling order which prohibits a vexatious litigant from filing any new litigation in the courts of this state in propria persona without first obtaining leave of the presiding justice or presiding judge of the court where the litigation is proposed to be filed.

**P02** Disobedience of
the order by a vexatious litigant may be punished as a contempt of court.

**P03** (b) The presiding justice or presiding judge shall permit the filing of that litigation only if it appears that the litigation has merit and has not been filed for the purposes of harassment or delay.

**P04** The presiding justice or presiding judge may condition the filing of the litigation upon the furnishing of security for the benefit of the defendants as provided in Section 391.3.

**P05** (c) The clerk may not file any litigation presented by a vexatious litigant subject to a prefiling order unless the vexatious litigant first obtains an order from the presiding justice or presiding judge permitting the filing.

**P06** If the clerk mistakenly files the litigation without the order, any party may file with the clerk and serve, or the presiding justice or presiding judge may direct the clerk to file and serve, on the plaintiff
and other parties a notice stating that the plaintiff is a vexatious litigant subject to a prefiling order as set forth in subdivision (a).

**P07** The filing of the notice shall automatically stay the litigation.

**P08** The litigation shall be automatically dismissed unless the plaintiff within 10 days of the filing of that notice obtains an order from the presiding justice or presiding judge permitting the filing of the litigation as set forth in subdivision (b).

**P09** If the presiding justice or presiding judge issues an order permitting the filing, the stay of the litigation shall remain in effect, and the defendants need not plead, until 10 days after the defendants are served with a copy of the order.

**P10** (d) For purposes of this section, “litigation” includes any petition, application, or motion other than a discovery motion, in a proceeding under the Family Code or Probate Code, for any order.

**P11** (e) The presiding justice or presiding judge of a court may designate a justice or judge of the same court to act on his or her behalf in exercising the authority and responsibilities provided under subdivisions (a) to (c), inclusive.

**P12** (f) The clerk of the court shall provide the Judicial Council a copy of any prefiling orders issued pursuant to subdivision (a).

**P13** The Judicial Council shall maintain a record of vexatious litigants subject to those prefiling orders and shall annually disseminate a list of those persons to the clerks of the courts of this state.
-/

/-!
## Choices made where the text is open

- The prefiling order in P01 covers only filings "in propria persona", but the clerk rule in P05 does not say so. Modelled (following the header): the clerk bar ignores inPropriaPersona. Should a represented plaintiff be exempt?
- Is the 10-day period in P08 met on day 10 itself? Modelled: yes (dismissal only after more than 10 days).
- Does P03 "only if" give a judge discretion to refuse even when merit and no harassment are shown? Modelled: may permit exactly when both hold.
- Does automatic dismissal need the clerk to have filed mistakenly (P06)? Modelled (per header): only a filed notice and the elapsed time matter.
- The stay (P07, P09), security (P04), designation (P11) and Judicial Council duties (P12, P13) are not modelled.
- Vexatious litigant subject to a prefiling order who is represented by counsel (not in propria persona): P01's order covers only in propria persona filings, but P05 bars the clerk from filing "any litigation presented by" such a litigant.
- Whether automatic dismissal requires the clerk to have mistakenly filed (clerkFiledWithoutOrder) when a notice is somehow filed otherwise.
-/

/-!
## Points a checker marked as unclear or missing

- clerkMayFile ignores inPropriaPersona. P05 literally bars the clerk from filing 'any litigation presented by a vexatious litigant subject to a prefiling order'. However, the order in P01 only reaches filings in propria persona. The code follows the literal text of P05, which is a fair reading.
- judgeMayPermit treats 'shall permit ... only if' as the full test. This is a fair reading.
- leaveObtainedWithin10Days is independent of daysSinceNotice. The code treats day 10 as still within 10 days and dismisses only from day 11, which is consistent with P08.
- there is no fact for whether the litigation is 'new' (P01), so a filing in an existing action cannot be distinguished.
- the stay (P07, P09), the pleading deadline 10 days after service of the order (P09), security under 391.3 (P04), contempt (P02) and the Judicial Council reporting (P12-P13) are not modeled.
-/

namespace CaliforniaLaw.CCP.S391_7

/-- Kind of proposed or filed litigation (P10). -/
inductive Kind where
  /-- An ordinary lawsuit. -/
  | ordinary
  /-- A petition, application or motion for an order in a Family Code or Probate Code proceeding, other than a discovery motion (counts as litigation, P10). -/
  | familyProbateRequest
  /-- A discovery motion in a Family Code or Probate Code proceeding (not litigation under P10). -/
  | familyProbateDiscoveryMotion
  deriving DecidableEq, Repr

/-- Litigation presented by a vexatious litigant who is subject to a prefiling order. -/
structure Case where
  /-- True if the plaintiff is a vexatious litigant subject to a prefiling order (P01, P05). -/
  subjectToPrefilingOrder : Bool := true
  /-- True if the plaintiff is acting in propria persona (P01). -/
  inPropriaPersona : Bool := true
  /-- Kind of litigation (P10). -/
  kind : Kind := Kind.ordinary
  /-- True if the presiding justice or judge (or designee, P11) has issued an order permitting this filing (P05). -/
  leaveGranted : Bool := false
  /-- True if it appears the litigation has merit (P03). -/
  hasMerit : Bool := false
  /-- True if it appears the litigation was filed for harassment or delay (P03). -/
  filedForHarassmentOrDelay : Bool := false
  /-- True if the clerk mistakenly filed the litigation without the order (P06). -/
  clerkFiledWithoutOrder : Bool := false
  /-- True if a notice that the plaintiff is a vexatious litigant under a prefiling order has been filed (P06, P07). -/
  noticeFiled : Bool := false
  /-- Days since the notice was filed (P08). -/
  daysSinceNotice : Nat := 0
  /-- True if the plaintiff obtained an order permitting the filing within 10 days of the notice (P08). -/
  leaveObtainedWithin10Days : Bool := false
  deriving DecidableEq, Repr

/-- May the clerk file the litigation? No if the plaintiff is subject to a prefiling order, it is litigation (P10), and no permitting order exists (P05). Otherwise yes as far as this section goes. -/
-- P05: "The clerk may not file any litigation presented by a vexatious litigant subject to a prefiling order unless the vexatious litigant first obtains an order from the presiding justice or presiding judge permitting the filing."
-- P10: "'litigation' includes any petition, application, or motion other than a discovery motion, in a proceeding under the Family Code or Probate Code, for any order."
-- Reading (per header): inPropriaPersona is not consulted; P05 does not mention it.
def clerkMayFile (c : Case) : Bool :=
  let isLitigation := c.kind != Kind.familyProbateDiscoveryMotion
  !(c.subjectToPrefilingOrder && isLitigation && !c.leaveGranted)

/-- May the presiding justice or judge permit the filing? Only if it appears the litigation has merit and was not filed for harassment or delay (P03). Security conditions under 391.3 are not covered. -/
-- P03: "shall permit the filing of that litigation only if it appears that the litigation has merit and has not been filed for the purposes of harassment or delay."
-- Reading: "only if" is treated as the full test (may permit exactly when both hold).
def judgeMayPermit (c : Case) : Bool :=
  c.hasMerit && !c.filedForHarassmentOrDelay

/-- Is the mistakenly filed litigation automatically dismissed? True if a notice was filed and more than 10 days have passed since it without the plaintiff obtaining a permitting order (P06 to P08). Does NOT cover the pleading deadline after an order. -/
-- P08: "The litigation shall be automatically dismissed unless the plaintiff within 10 days of the filing of that notice obtains an order from the presiding justice or presiding judge permitting the filing of the litigation"
-- Reading: day 10 is still within 10 days; dismissal only when more than 10 days have passed.
def automaticallyDismissed (c : Case) : Bool :=
  c.noticeFiled && decide (10 < c.daysSinceNotice) && !c.leaveObtainedWithin10Days

#guard clerkMayFile {} == false
#guard clerkMayFile { leaveGranted := true } == true
#guard clerkMayFile { kind := Kind.familyProbateRequest } == false
#guard clerkMayFile { kind := Kind.familyProbateDiscoveryMotion } == true
#guard clerkMayFile { subjectToPrefilingOrder := false } == true
#guard judgeMayPermit { hasMerit := true } == true
#guard judgeMayPermit { hasMerit := true, filedForHarassmentOrDelay := true } == false
#guard judgeMayPermit { hasMerit := false } == false
#guard automaticallyDismissed { noticeFiled := true, daysSinceNotice := 11 } == true
#guard automaticallyDismissed { noticeFiled := true, daysSinceNotice := 10 } == false
#guard automaticallyDismissed { noticeFiled := true, daysSinceNotice := 9 } == false
#guard automaticallyDismissed { noticeFiled := true, daysSinceNotice := 30, leaveObtainedWithin10Days := true } == false
#guard automaticallyDismissed { noticeFiled := false, daysSinceNotice := 30 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- subject to order, no leave (P05): clerk may not file without a permitting order
#guard (clerkMayFile {} == false)

-- subject to order, leave granted (P05): order permitting filing obtained
#guard (clerkMayFile { leaveGranted := true } == true)

-- not subject to prefiling order (P05): restriction applies only to those subject to an order
#guard (clerkMayFile { subjectToPrefilingOrder := false } == true)

-- family/probate request, no leave (P05 P10): such a petition counts as litigation
#guard (clerkMayFile { kind := Kind.familyProbateRequest } == false)

-- family/probate request, leave granted (P05 P10): permitting order obtained
#guard (clerkMayFile { kind := Kind.familyProbateRequest, leaveGranted := true } == true)

-- family/probate discovery motion, no leave (P10): discovery motion is not litigation
#guard (clerkMayFile { kind := Kind.familyProbateDiscoveryMotion } == true)

-- merit, no harassment (P03): both conditions met
#guard (judgeMayPermit { hasMerit := true } == true)

-- no merit (P03): only if it has merit
#guard (judgeMayPermit {} == false)

-- merit but harassment/delay (P03): must not be filed for harassment or delay
#guard (judgeMayPermit { hasMerit := true, filedForHarassmentOrDelay := true } == false)

-- no merit and harassment (P03): neither condition met
#guard (judgeMayPermit { filedForHarassmentOrDelay := true } == false)

-- notice, 11 days, no order (P08): 10 days passed without order
#guard (automaticallyDismissed { clerkFiledWithoutOrder := true, noticeFiled := true, daysSinceNotice := 11 } == true)

-- notice, exactly 10 days, no order (P08): still within 10 days
#guard (automaticallyDismissed { clerkFiledWithoutOrder := true, noticeFiled := true, daysSinceNotice := 10 } == false)

-- notice, 9 days, no order (P08): still within 10 days
#guard (automaticallyDismissed { clerkFiledWithoutOrder := true, noticeFiled := true, daysSinceNotice := 9 } == false)

-- notice, 30 days, order obtained in time (P08): order obtained within 10 days
#guard (automaticallyDismissed { clerkFiledWithoutOrder := true, noticeFiled := true, daysSinceNotice := 30, leaveObtainedWithin10Days := true } == false)

-- no notice filed, 30 days (P06 P08): 10 days run from filing of notice
#guard (automaticallyDismissed { clerkFiledWithoutOrder := true, daysSinceNotice := 30 } == false)

-- notice, 11 days, order within 10 (P08): order obtained within 10 days
#guard (automaticallyDismissed { clerkFiledWithoutOrder := true, noticeFiled := true, daysSinceNotice := 11, leaveObtainedWithin10Days := true } == false)

end CaliforniaLaw.CCP.S391_7

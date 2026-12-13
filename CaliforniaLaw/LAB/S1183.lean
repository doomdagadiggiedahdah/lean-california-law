/-!
# Labor Code § 1183

Status: **passed**

## The law

Stats. 1998, Ch. 150, Sec. 4 (AB 1307, 1997-98 session). In force from 1999-01-01.

**P01** (a) So far as practicable, the commission, by mail, shall send a copy of the order authorized by Section 1182 to each employer in the occupation or industry in question, and each employer shall post a copy of the order in the building in which employees affected by the order are employed.

**P02** The commission shall also send a copy of the order to each employer registering his or her name with the commission for that purpose, but failure to mail the order or notice of the order to any employer affected by the order shall not relieve the employer from the duty of complying with the order.

**P03** (b) The commission shall prepare a summary of the regulations contained in its orders.

**P04** The summary shall be printed on the first page of the document containing the full text of the order.

**P05** The summary shall include a brief description of the following subjects of the orders: minimum wage, hours and days of work, reporting time, pay records, cash shortages and breakage, uniforms and equipment, meals and lodging, meal and rest periods, and seats.

**P06** The summary shall also include information as to how to contact the field office of the Division of Labor Standards Enforcement, how to obtain a copy of the full text of the order and the statement as to the basis for the order, and any other information the commission deems necessary.

**P07** The commission, at its discretion, may prepare a separate summary for each order or any combination of orders, or it may incorporate the regulations of all its orders into a single summary.

**P08** (c) A finding by the commission that there has been publication of any action taken by the commission as required by Section 1182.1 is conclusive as to the obligation of an employer to comply with the order.

**P09** (d) Every employer who is subject to an order of the commission shall post a copy of the order and keep it posted in a conspicuous location frequented by employees during the hours of the workday.
-/

/-!
## Choices made where the text is open

- Subdivision (c): a commission finding of publication is "conclusive as to the obligation of an employer to comply with the order". Does that make an employer subject to the order, or only bar a defense that publication did not happen? I kept `subjectToOrder` as given and ignored the finding.
- Subdivision (a) says to post "in the building in which employees affected ... are employed"; (d) says "a conspicuous location frequented by employees". I use one posting test for both: posted, in a conspicuous location frequented by employees, and kept posted.
- "During the hours of the workday": I treat the keep-posted requirement as continuous, as the header does.
- "So far as practicable" in (a) limits the commission's mailing only, not the employer's posting duty.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — the requirement to post 'in the building in which employees affected by the order are employed' has no separate fact. It is presumably covered by postedConspicuousFrequentedLocation.
- P03-P07 (the commission's summary duties) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1183

/-- Facts about one employer and one order of the commission (Section 1182 order). -/
structure Case where
  /-- The employer is subject to an order of the commission (P09). -/
  subjectToOrder : Bool := false
  /-- The employer has posted a copy of the order (P01, P09). -/
  copyPosted : Bool := false
  /-- The copy is posted in a conspicuous location frequented by employees during the hours of the workday (P09). -/
  postedConspicuousFrequentedLocation : Bool := false
  /-- The copy is kept posted continuously, not only once (P09). -/
  keptPosted : Bool := false
  /-- The commission mailed the order or notice to this employer (P01, P02). -/
  commissionMailedOrder : Bool := false
  /-- The commission has found that publication of the action required by Section 1182.1 occurred (P08). -/
  commissionFoundPublication : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer is in compliance with the posting duty: true when the employer is subject to the order and has posted and kept posted a copy in a conspicuous location frequented by employees. Whether the commission mailed the order does not change this (P02). Not covered: other duties under the order, penalties. If not subject to the order, returns true (no duty). -/
-- (a) "each employer shall post a copy of the order in the building in which employees affected by the order are employed.
-- ... failure to mail the order or notice of the order to any employer affected by the order shall not relieve the employer
-- from the duty of complying with the order."
-- (d) "Every employer who is subject to an order of the commission shall post a copy of the order and keep it posted in a
-- conspicuous location frequented by employees during the hours of the workday."
-- Reading: mailing and the commission's publication finding (c) do not change the result; the finding is only conclusive
-- that the duty exists, and `subjectToOrder` is already given.
def postingDutySatisfied (c : Case) : Bool :=
  if c.subjectToOrder then
    c.copyPosted && c.postedConspicuousFrequentedLocation && c.keptPosted
  else true

-- Tests
def okCase : Case :=
  { subjectToOrder := true, copyPosted := true, postedConspicuousFrequentedLocation := true, keptPosted := true }

#guard postingDutySatisfied okCase == true
#guard postingDutySatisfied { okCase with copyPosted := false } == false
#guard postingDutySatisfied { okCase with postedConspicuousFrequentedLocation := false } == false
#guard postingDutySatisfied { okCase with keptPosted := false } == false
#guard postingDutySatisfied { okCase with commissionMailedOrder := false } == true
#guard postingDutySatisfied { okCase with commissionMailedOrder := true, copyPosted := false } == false
#guard postingDutySatisfied { copyPosted := false } == true
#guard postingDutySatisfied { okCase with subjectToOrder := false, copyPosted := false } == true
#guard postingDutySatisfied { okCase with commissionFoundPublication := true, keptPosted := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- subject, posted, conspicuous, kept (P09): duty met
#guard (postingDutySatisfied {subjectToOrder := true, copyPosted := true, postedConspicuousFrequentedLocation := true, keptPosted := true} == true)

-- subject, not posted (P09): shall post
#guard (postingDutySatisfied {subjectToOrder := true} == false)

-- subject, posted not conspicuous (P09): must be conspicuous frequented location
#guard (postingDutySatisfied {subjectToOrder := true, copyPosted := true, postedConspicuousFrequentedLocation := false, keptPosted := true} == false)

-- subject, posted once not kept (P09): must keep posted
#guard (postingDutySatisfied {subjectToOrder := true, copyPosted := true, postedConspicuousFrequentedLocation := true, keptPosted := false} == false)

-- not subject, nothing posted (P09): no duty
#guard (postingDutySatisfied {subjectToOrder := false} == true)

-- all defaults (P09): not subject
#guard (postingDutySatisfied {} == true)

-- not mailed, but posted properly (P02 P09): duty met
#guard (postingDutySatisfied {subjectToOrder := true, copyPosted := true, postedConspicuousFrequentedLocation := true, keptPosted := true, commissionMailedOrder := false} == true)

-- not mailed, not posted (P02 P09): failure to mail does not relieve duty
#guard (postingDutySatisfied {subjectToOrder := true, commissionMailedOrder := false} == false)

-- mailed, not posted (P09): not posted
#guard (postingDutySatisfied {subjectToOrder := true, commissionMailedOrder := true} == false)

-- publication found, not posted (P08 P09): not posted
#guard (postingDutySatisfied {subjectToOrder := true, commissionFoundPublication := true} == false)

-- everything true (P08 P09): duty met
#guard (postingDutySatisfied {subjectToOrder := true, copyPosted := true, postedConspicuousFrequentedLocation := true, keptPosted := true, commissionMailedOrder := true, commissionFoundPublication := true} == true)

-- not subject, partial posting (P09): no duty
#guard (postingDutySatisfied {subjectToOrder := false, copyPosted := true, keptPosted := false} == true)

-- subject, conspicuous and kept but copyPosted false (P09): no copy posted
#guard (postingDutySatisfied {subjectToOrder := true, copyPosted := false, postedConspicuousFrequentedLocation := true, keptPosted := true} == false)

end CaliforniaLaw.LAB.S1183

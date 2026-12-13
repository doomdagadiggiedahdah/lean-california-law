/-!
# Code of Civil Procedure § 417.20

Status: **passed**

## The law

Stats. 1972, Ch. 719. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** Proof that a summons was served on a person outside this state shall be made:

**P02** (a) If served in a manner specified in a statute of this state, as prescribed by Section 417.10, and if service is made by mail pursuant to Section 415.40, proof of service shall include evidence satisfactory to the court establishing actual delivery to the person to be served, by a signed return receipt or other evidence;

**P03** (b) In the manner prescribed by the court order pursuant to which the service is made;

**P04** (c) Subject to any additional requirements that may be imposed by the court in which the action is pending, in the manner prescribed by the law of the place where the person is served for proof of service in an action in its courts of general jurisdiction; or

**P05** (d) By the written admission of the party.

**P06** (e) If served by posting pursuant to Section 415.45, by the affidavit of the person who posted the premises, showing the time and place of posting, and an affidavit showing the time and place copies of the summons and of the complaint were mailed to the party to be served, if in fact mailed.
-/

/-!
## Choices made where the text is open

- Items (a) to (e) are read as alternatives, any one of which makes the proof sufficient. The text has "or" only before (d), and (e) is added after it, so (e) could instead be an extra requirement for posting service. Confirm.
- Under (c), the court's additional requirements are only a condition on the law-of-the-place route, as the text places them there.
- Posting service under Section 415.45 may also count as "a manner specified in a statute" under (a); the rules allow either route.
- "Evidence satisfactory to the court" of actual delivery is a court judgment; it is taken as the input proofShowsActualDelivery.
- Service not made outside the state: the section covers only service outside the state, so what the function should return then is not settled.
- Service by posting under 415.45 where the (e) affidavits are missing but another method ((a)-(d)) is met: it is unclear whether (e) is the only method for posting or just one more alternative.
- Mail service under 415.40 without delivery evidence but another method ((b)-(d)) is met: it is unclear whether the delivery requirement in (a) binds every proof of mail service.
- Proof follows a court order when service was not made under a court order.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns false when service was not outside the state. The section covers only out-of-state service, so 'not sufficient under this section' is a fair default.
-/

namespace CaliforniaLaw.CCP.S417_20

/-- Facts about proof of service of a summons (P01-P06). -/
structure Case where
  /-- The summons was served on a person outside this state (P01). -/
  servedOutsideState : Bool := false
  /-- Service itself was made in a manner specified in a California statute (P02). Says nothing about the form of the proof. -/
  servedInStatutoryManner : Bool := false
  /-- The proof of service was made as prescribed by Section 417.10 (P02). A fact about the proof, not the service. -/
  proofFollows417_10 : Bool := false
  /-- Service was made by mail under Section 415.40 (P02). -/
  servedByMail415_40 : Bool := false
  /-- The proof includes evidence satisfactory to the court of actual delivery to the person (signed return receipt or other evidence) (P02). -/
  proofShowsActualDelivery : Bool := false
  /-- Service was made under a court order (P03). -/
  servedUnderCourtOrder : Bool := false
  /-- Proof is made in the manner the court order prescribes (P03). -/
  proofFollowsCourtOrder : Bool := false
  /-- Proof is made in the manner the law of the place of service prescribes for proof of service in its courts of general jurisdiction (P04). -/
  proofFollowsLawOfPlace : Bool := false
  /-- Proof also meets any additional requirements imposed by the court where the action is pending; true if there are none (P04). -/
  meetsCourtAdditionalRequirements : Bool := true
  /-- The party has made a written admission of service (P05). -/
  writtenAdmissionByParty : Bool := false
  /-- Service was by posting under Section 415.45 (P06). -/
  servedByPosting : Bool := false
  /-- There is an affidavit of the person who posted, showing time and place of posting (P06). -/
  postingAffidavit : Bool := false
  /-- Copies of summons and complaint were in fact mailed to the party (P06). -/
  copiesMailed : Bool := false
  /-- There is an affidavit showing the time and place of that mailing (P06). -/
  mailingAffidavit : Bool := false
  deriving DecidableEq, Repr

/-- True if the proof of service made is sufficient under this section for service outside the state. Does not cover whether the service itself was valid. -/
-- "Proof that a summons was served on a person outside this state shall be made:
-- (a) If served in a manner specified in a statute of this state, as prescribed by Section
-- 417.10, and if service is made by mail pursuant to Section 415.40, proof of service shall
-- include evidence satisfactory to the court establishing actual delivery ...;
-- (b) In the manner prescribed by the court order pursuant to which the service is made;
-- (c) Subject to any additional requirements that may be imposed by the court ..., in the manner
-- prescribed by the law of the place where the person is served ...; or
-- (d) By the written admission of the party.
-- (e) If served by posting pursuant to Section 415.45, by the affidavit of the person who posted
-- the premises, showing the time and place of posting, and an affidavit showing the time and
-- place copies of the summons and of the complaint were mailed to the party to be served, if in
-- fact mailed."
-- Reading: (a) to (e) are alternatives; any one suffices. Not served outside the state -> false.
def proofSufficient (c : Case) : Bool :=
  let a := c.servedInStatutoryManner && c.proofFollows417_10
    && (!c.servedByMail415_40 || c.proofShowsActualDelivery)
  let b := c.servedUnderCourtOrder && c.proofFollowsCourtOrder
  let d := c.proofFollowsLawOfPlace && c.meetsCourtAdditionalRequirements
  let w := c.writtenAdmissionByParty
  let e := c.servedByPosting && c.postingAffidavit && (!c.copiesMailed || c.mailingAffidavit)
  c.servedOutsideState && (a || b || d || w || e)

#guard proofSufficient {} = false
#guard proofSufficient { servedOutsideState := true } = false
#guard proofSufficient { servedOutsideState := true, servedInStatutoryManner := true, proofFollows417_10 := true } = true
#guard proofSufficient { servedInStatutoryManner := true, proofFollows417_10 := true } = false
#guard proofSufficient { servedOutsideState := true, servedInStatutoryManner := true, proofFollows417_10 := true, servedByMail415_40 := true } = false
#guard proofSufficient { servedOutsideState := true, servedInStatutoryManner := true, proofFollows417_10 := true, servedByMail415_40 := true, proofShowsActualDelivery := true } = true
#guard proofSufficient { servedOutsideState := true, servedUnderCourtOrder := true, proofFollowsCourtOrder := true } = true
#guard proofSufficient { servedOutsideState := true, servedUnderCourtOrder := true } = false
#guard proofSufficient { servedOutsideState := true, proofFollowsLawOfPlace := true } = true
#guard proofSufficient { servedOutsideState := true, proofFollowsLawOfPlace := true, meetsCourtAdditionalRequirements := false } = false
#guard proofSufficient { servedOutsideState := true, writtenAdmissionByParty := true } = true
#guard proofSufficient { servedOutsideState := true, servedByPosting := true, postingAffidavit := true } = true
#guard proofSufficient { servedOutsideState := true, servedByPosting := true, postingAffidavit := true, copiesMailed := true } = false
#guard proofSufficient { servedOutsideState := true, servedByPosting := true, postingAffidavit := true, copiesMailed := true, mailingAffidavit := true } = true
#guard proofSufficient { servedOutsideState := true, servedByPosting := true, copiesMailed := true, mailingAffidavit := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- outside, no proof at all (P01): none of the methods met
#guard (proofSufficient {servedOutsideState := true} == false)

-- statutory service, proof per 417.10 (P02): (a) met
#guard (proofSufficient {servedOutsideState := true, servedInStatutoryManner := true, proofFollows417_10 := true} == true)

-- statutory service, proof not per 417.10 (P02): (a) needs proof as in 417.10; nothing else met
#guard (proofSufficient {servedOutsideState := true, servedInStatutoryManner := true} == false)

-- mail 415.40, no delivery evidence (P02): mail service proof must show actual delivery
#guard (proofSufficient {servedOutsideState := true, servedInStatutoryManner := true, proofFollows417_10 := true, servedByMail415_40 := true} == false)

-- mail 415.40, delivery shown (P02): (a) met with delivery evidence
#guard (proofSufficient {servedOutsideState := true, servedInStatutoryManner := true, proofFollows417_10 := true, servedByMail415_40 := true, proofShowsActualDelivery := true} == true)

-- court order, proof per order (P03): (b) met
#guard (proofSufficient {servedOutsideState := true, servedUnderCourtOrder := true, proofFollowsCourtOrder := true} == true)

-- court order, proof not per order (P03): (b) not met, nothing else
#guard (proofSufficient {servedOutsideState := true, servedUnderCourtOrder := true} == false)

-- law of place, no extra requirements (P04): (c) met
#guard (proofSufficient {servedOutsideState := true, proofFollowsLawOfPlace := true} == true)

-- law of place, court extra requirement unmet (P04): (c) is subject to court's additional requirements
#guard (proofSufficient {servedOutsideState := true, proofFollowsLawOfPlace := true, meetsCourtAdditionalRequirements := false} == false)

-- written admission (P05): (d) met
#guard (proofSufficient {servedOutsideState := true, writtenAdmissionByParty := true} == true)

-- posting, affidavit, not mailed (P06): mailing affidavit needed only if in fact mailed
#guard (proofSufficient {servedOutsideState := true, servedByPosting := true, postingAffidavit := true} == true)

-- posting, both affidavits, mailed (P06): (e) met
#guard (proofSufficient {servedOutsideState := true, servedByPosting := true, postingAffidavit := true, copiesMailed := true, mailingAffidavit := true} == true)

-- posting, mailed, no mailing affidavit (P06): mailing affidavit required when mailed; nothing else met
#guard (proofSufficient {servedOutsideState := true, servedByPosting := true, postingAffidavit := true, copiesMailed := true} == false)

-- posting, no posting affidavit (P06): posting affidavit required
#guard (proofSufficient {servedOutsideState := true, servedByPosting := true} == false)

-- posting, only mailing affidavit (P06): posting affidavit missing
#guard (proofSufficient {servedOutsideState := true, servedByPosting := true, copiesMailed := true, mailingAffidavit := true} == false)

-- statutory non-mail service plus law of place (P02 P04): (c) alone suffices
#guard (proofSufficient {servedOutsideState := true, servedInStatutoryManner := true, proofFollowsLawOfPlace := true} == true)

end CaliforniaLaw.CCP.S417_20

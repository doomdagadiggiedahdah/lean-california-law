/-!
# Code of Civil Procedure § 446

Status: **passed**

## The law

Stats. 1994, Ch. 1062, Sec. 5 (AB 3594, 1993-94 session). In force from 1999-01-01.

**P01** (a) Every pleading shall be subscribed by the party or his or her attorney.

**P02** When the state, any county thereof, city, school district, district, public agency, or public corporation, or any officer of the state, or of any county thereof, city, school district, district, public agency, or public corporation, in his or her official capacity, is plaintiff, the answer shall be verified, unless an admission of the truth of the complaint might subject the party to a criminal prosecution, or, unless a county thereof, city, school district, district,
public agency, or public corporation, or an officer of the state, or of any county, city, school district, district, public agency, or public corporation, in his or her official capacity, is defendant.

**P03** When the complaint is verified, the answer shall be verified.

**P04** In all cases of a verification of a pleading, the affidavit of the party shall state that the same is true of his own knowledge, except as to the matters which are therein stated on his or her information or belief, and as to those matters that he or she believes it to be true; and where a pleading is verified, it shall be by the affidavit of a party, unless the parties are absent from the county where the attorney has his or her office, or from some cause unable to verify it, or the facts are within the knowledge of his or her attorney or other person verifying the same.

**P05** When the pleading is verified by the attorney, or any other person except one of the parties, he or she shall set forth in the affidavit the reasons why it is not made by one of
the parties.

**P06** When a corporation is a party, the verification may be made by any officer thereof.

**P07** When the state, any county thereof, city, school district, district, public agency, or public corporation, or an officer of the state, or of any county thereof, city, school district, district, public agency, or public corporation, in his or her official capacity is plaintiff, the complaint need not be verified; and if the state, any county thereof, city, school district, district, public agency, or public corporation, or an officer of such state, county, city, school district, district, public agency, or public corporation, in his or her official capacity is defendant, its or his or her answer need not be verified.

**P08** When the verification is made by the attorney for the reason that the parties are absent from the county where he or she has his or her office, or from some other cause are unable to verify it, or when the
verification is made on behalf of a corporation or public agency by any officer thereof, the attorney’s or officer’s affidavit shall state that he or she has read the pleading and that he or she is informed and believes the matters therein to be true and on that ground alleges that the matters stated therein are true.

**P09** However, in those cases the pleadings shall not otherwise be considered as an affidavit or declaration establishing the facts therein alleged.

**P10** A person verifying a pleading need not swear to the truth or his or her belief in the truth of the matters stated therein but may, instead, assert the truth or his or her belief in the truth of those matters “under penalty of perjury.”

**P11** (b) This section shall become operative on January 1, 1999, unless a statute that becomes effective on or before this date extends or deletes the repeal date of Section 446, as amended by Assembly Bill 3594 of the
1993–94 Regular Session.
-/

/-!
## Choices made where the text is open

- P03 vs P07: if the complaint is verified and the defendant is a public entity, P03 says the answer shall be verified and P07 says it need not be. I let P07 win (not required). Is that right?
- P03 has no criminal-prosecution exception (only P02 does). I required verification when the complaint is verified even if admission might expose the defendant to prosecution.
- P05 "any other person except one of the parties": a corporate or agency officer (P06, P08) is not clearly a party. I treated an officer as not needing to state reasons. Is that right?
- P02: I read both "unless" clauses as exceptions to the public-plaintiff rule only, not to P03.
- P02 "the party" in the criminal-prosecution exception is taken to be the defendant.
- Header gap: no field says whether the pleading is a complaint or answer for the P05 rule; it is applied to whichever pleading is verified.
- Verified complaint against a public entity defendant: P03 says the answer shall be verified, P07 says a public defendant's answer need not be.
- Verified complaint where an admission might subject the defendant to criminal prosecution: the criminal exception is written only into the P02 rule for public plaintiffs, not into P03.
- Verification by an officer of a corporation or public agency party: whether the officer is "any other person except one of the parties" who must state reasons under P05, given P06 and P08 allow officer verification.
-/

/-!
## Points a checker marked as unclear or missing

- The criminal-prosecution exception in P02 is attached only to the rule for public-entity plaintiffs, not to P03. So the code requires a verified answer to a verified complaint even when admitting the complaint could expose the defendant to prosecution. That matches the literal text.
- P05 requires a non-party verifier to give reasons. The code treats a corporation's or public agency's officer as not needing to give reasons. That is fair given P06 and P08, which treat officer verification as a separate permitted mode.
- PartyKind.publicEntity merges the state with other public bodies. P02's defendant exception leaves out 'the state' but P07 covers it, so the result is the same.
- Subscription (P01), affidavit contents (P04, P08-P10), and the operative date (P11) are not modeled.
-/

namespace CaliforniaLaw.CCP.S446

/-- Kind of party (P02, P06, P07). -/
inductive PartyKind where
  /-- Ordinary private person. -/
  | privateParty
  /-- A corporation (not a public corporation) (P06). -/
  | corporation
  /-- The state, a county, city, school district, district, public agency or public corporation, or an officer of any of them acting in official capacity (P02, P07). -/
  | publicEntity
  deriving DecidableEq, Repr

/-- Who verified the pleading (P04, P05, P06, P08). -/
inductive Verifier where
  /-- A party to the action. -/
  | party
  /-- An officer of a corporation or public agency party. -/
  | officer
  /-- An attorney or any other non-party person. -/
  | attorneyOrOther
  deriving DecidableEq, Repr

/-- One civil action in which an answer is being filed. -/
structure Case where
  /-- Kind of the plaintiff (P02, P07). -/
  plaintiff : PartyKind := PartyKind.privateParty
  /-- Kind of the defendant (P02, P07). -/
  defendant : PartyKind := PartyKind.privateParty
  /-- The complaint is verified (P03). -/
  complaintVerified : Bool := false
  /-- An admission of the truth of the complaint might subject the defendant to criminal prosecution (P02). -/
  admissionMightSubjectToCriminalProsecution : Bool := false
  /-- Who verified (or would verify) the pleading in question (P04-P08). -/
  verifier : Verifier := Verifier.party
  deriving DecidableEq, Repr

/-- True if the answer must be verified, under P02, P03, P07. Whether a plaintiff's complaint must be verified is not covered. -/
-- Law P02: "When the state, any county ... is plaintiff, the answer shall be verified, unless an admission of the truth of the complaint might subject the party to a criminal prosecution, or, unless a county ... is defendant." (both "unless" attach to the public-plaintiff rule)
-- Law P03: "When the complaint is verified, the answer shall be verified."
-- Law P07: "if the state, any county ... is defendant, its or his or her answer need not be verified." (more specific; wins over P03)
def answerMustBeVerified (c : Case) : Bool :=
  if c.defendant == PartyKind.publicEntity then false
  else
    c.complaintVerified
      || (c.plaintiff == PartyKind.publicEntity && !c.admissionMightSubjectToCriminalProsecution)

/-- True if the verifying affidavit must set out the reasons the verification is not made by a party (P05). Does NOT cover the contents of the affidavit otherwise. -/
-- Law P05: "When the pleading is verified by the attorney, or any other person except one of the parties, he or she shall set forth in the affidavit the reasons why it is not made by one of the parties."
-- Law P06: "When a corporation is a party, the verification may be made by any officer thereof." (officer treated as verifying for the party: no reasons needed)
def affidavitMustStateReasonsNotParty (c : Case) : Bool :=
  c.verifier == Verifier.attorneyOrOther

#guard !(answerMustBeVerified {})
#guard answerMustBeVerified { complaintVerified := true }
#guard answerMustBeVerified { plaintiff := PartyKind.publicEntity }
#guard !(answerMustBeVerified { plaintiff := PartyKind.publicEntity, admissionMightSubjectToCriminalProsecution := true })
#guard !(answerMustBeVerified { plaintiff := PartyKind.publicEntity, defendant := PartyKind.publicEntity })
#guard !(answerMustBeVerified { defendant := PartyKind.publicEntity, complaintVerified := true })
#guard !(answerMustBeVerified { defendant := PartyKind.publicEntity })
#guard answerMustBeVerified { plaintiff := PartyKind.publicEntity, defendant := PartyKind.corporation }
#guard answerMustBeVerified { plaintiff := PartyKind.publicEntity, admissionMightSubjectToCriminalProsecution := true, complaintVerified := true }
#guard affidavitMustStateReasonsNotParty { verifier := Verifier.attorneyOrOther }
#guard !(affidavitMustStateReasonsNotParty { verifier := Verifier.party })
#guard !(affidavitMustStateReasonsNotParty { verifier := Verifier.officer })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private parties, unverified complaint (P02 P03): no rule requires verification
#guard (answerMustBeVerified {} == false)

-- private parties, verified complaint (P03): verified complaint requires verified answer
#guard (answerMustBeVerified { complaintVerified := true } == true)

-- corporation plaintiff, verified complaint (P03): verified complaint requires verified answer
#guard (answerMustBeVerified { plaintiff := PartyKind.corporation, complaintVerified := true } == true)

-- corporation plaintiff, unverified complaint (P03): corporation is not a public entity; complaint not verified
#guard (answerMustBeVerified { plaintiff := PartyKind.corporation } == false)

-- public plaintiff v private defendant, unverified complaint (P02 P07): public entity plaintiff: answer shall be verified
#guard (answerMustBeVerified { plaintiff := PartyKind.publicEntity } == true)

-- public plaintiff v corporation defendant (P02): corporation is not a public defendant
#guard (answerMustBeVerified { plaintiff := PartyKind.publicEntity, defendant := PartyKind.corporation } == true)

-- public plaintiff, admission might be criminal (P02): criminal-prosecution exception; complaint not verified
#guard (answerMustBeVerified { plaintiff := PartyKind.publicEntity, admissionMightSubjectToCriminalProsecution := true } == false)

-- public plaintiff v public defendant (P02 P07): exception where public entity is defendant
#guard (answerMustBeVerified { plaintiff := PartyKind.publicEntity, defendant := PartyKind.publicEntity } == false)

-- private plaintiff v public defendant, unverified (P07): public defendant's answer need not be verified
#guard (answerMustBeVerified { defendant := PartyKind.publicEntity } == false)

-- private parties, criminal risk, unverified complaint (P02 P03): no rule requires verification
#guard (answerMustBeVerified { admissionMightSubjectToCriminalProsecution := true } == false)

-- reasons: verified by party (P05): verified by a party
#guard (affidavitMustStateReasonsNotParty { verifier := Verifier.party } == false)

-- reasons: verified by attorney (P05): attorney or other non-party must state reasons
#guard (affidavitMustStateReasonsNotParty { verifier := Verifier.attorneyOrOther } == true)

-- reasons: attorney for corporate defendant (P05): attorney is not a party
#guard (affidavitMustStateReasonsNotParty { defendant := PartyKind.corporation, verifier := Verifier.attorneyOrOther } == true)

-- reasons: party, public plaintiff (P05): verified by a party
#guard (affidavitMustStateReasonsNotParty { plaintiff := PartyKind.publicEntity, verifier := Verifier.party } == false)

end CaliforniaLaw.CCP.S446

/-!
# Labor Code § 1151.2

Status: **passed**

## The law

Stats. 1980, Ch. 1282. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** (a) No person shall be excused from attending and testifying, or from producing books, records, correspondence, documents, or other evidence in obedience to the subpoena of the board, on the ground that the testimony or evidence required of him may tend to incriminate him or subject him to a penalty or forfeiture.

**P02** However, no individual shall be prosecuted or subjected to any penalty or forfeiture for or on account of any transaction, matter, or thing concerning which he is compelled, after having claimed his privilege against self-incrimination, to testify or produce evidence, except that such individual so testifying shall not be exempt from prosecution and punishment for perjury committed in so testifying.

**P03** (b) No individual shall be granted immunity pursuant to subdivision (a) unless, at least 10 calendar days prior thereto, the board has given written notice, by registered mail, to the district attorney of each county who may have reasonable grounds for objecting to such grant of immunity.

**P04** Such notice shall specify the subject matter of the inquiries to which the witness’ answers are to be immunized from use.

**P05** The board may not grant immunity in any case where it finds that a district attorney has reasonable grounds for objecting to such grant of immunity provided that the board may disregard objections that are not accompanied by the declaration of the district attorney that he or she is familiar with the notice and which sets forth the grounds for resisting such grant of immunity.
-/

/-!
## Choices made where the text is open

- The board "may disregard" objections lacking the DA's declaration. That is discretionary. I treated an objection without the declaration as disregarded, so it does not block immunity. Should the board's choice be an input instead?
- I treated the requirement that the notice "specify the subject matter" as a condition of valid notice, so immunity is not allowed without it. Is that intended?
- Notice must go to every DA "who may have reasonable grounds for objecting". I used the header's list of DAs as exactly that set. Who decides who belongs on the list?
- A notice that does not specify the subject matter of the inquiries (P04): the section requires it but does not say whether omitting it bars the grant.
- No district attorney who may have reasonable grounds for objecting (empty list): it is unclear whether notice to nobody satisfies P03.
-/

/-!
## Points a checker marked as unclear or missing

- an objection without the DA's declaration is treated as not blocking. Because P05 lets the board disregard such objections, granting is permitted, which fits a 'may grant' output.
- P04's requirement that the notice specify the subject matter is treated as a condition of valid notice. That is a fair reading.
- the requirements that the witness be compelled after claiming the privilege (P02) and the perjury carve-out are not modeled. mayGrantImmunity covers only the notice and objection conditions in (b).
-/

namespace CaliforniaLaw.LAB.S1151_2

/-- One district attorney of a county who may have reasonable grounds to object (P03-P05). -/
structure DA where
  /-- The board received written notice by registered mail given to this district attorney (P03). -/
  noticeGivenWrittenByRegisteredMail : Bool := false
  /-- Days between that notice and the proposed grant of immunity (P03). -/
  daysNoticeBeforeGrant : Nat := 0
  /-- The notice specified the subject matter of the inquiries whose answers would be immunized (P04). -/
  noticeSpecifiesSubject : Bool := false
  /-- The board finds this district attorney has reasonable grounds for objecting (P05). -/
  hasReasonableGrounds : Bool := false
  /-- The objection is accompanied by the DA's declaration of familiarity with the notice and the grounds for resisting (P05). -/
  objectionHasDeclaration : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a proposed grant of immunity to a witness before the board (P01-P05). -/
structure Case where
  /-- Every district attorney of each county who may have reasonable grounds for objecting (P03). -/
  das : List DA := []
  deriving DecidableEq, Repr

/- Helper for one district attorney.
   (b): "No individual shall be granted immunity ... unless, at least 10 calendar days prior
   thereto, the board has given written notice, by registered mail, to the district attorney of
   each county who may have reasonable grounds for objecting". "Such notice shall specify the
   subject matter of the inquiries..." (treated as a condition of valid notice).
   "The board may not grant immunity in any case where it finds that a district attorney has
   reasonable grounds for objecting ... provided that the board may disregard objections that are
   not accompanied by the declaration of the district attorney..." An objection without the
   declaration is treated as disregarded (does not block). -/
def daOk (d : DA) : Bool :=
  d.noticeGivenWrittenByRegisteredMail &&
  decide (d.daysNoticeBeforeGrant ≥ 10) &&
  d.noticeSpecifiesSubject &&
  !(d.hasReasonableGrounds && d.objectionHasDeclaration)

/-- Whether the board may grant the witness immunity (true = permitted). Requires notice
at least 10 calendar days earlier to each DA, and no DA with reasonable grounds whose
objection has the required declaration. Does NOT cover the scope of immunity. -/
def mayGrantImmunity (c : Case) : Bool := c.das.all daOk

def goodDA : DA :=
  { noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true }

#guard mayGrantImmunity {} == true
#guard mayGrantImmunity { das := [goodDA] } == true
#guard mayGrantImmunity { das := [{ goodDA with daysNoticeBeforeGrant := 9 }] } == false
#guard mayGrantImmunity { das := [{ goodDA with daysNoticeBeforeGrant := 11 }] } == true
#guard mayGrantImmunity { das := [{ goodDA with noticeGivenWrittenByRegisteredMail := false }] } == false
#guard mayGrantImmunity { das := [{ goodDA with noticeSpecifiesSubject := false }] } == false
#guard mayGrantImmunity { das := [{ goodDA with hasReasonableGrounds := true }] } == true
#guard mayGrantImmunity { das := [{ goodDA with hasReasonableGrounds := true, objectionHasDeclaration := true }] } == false
#guard mayGrantImmunity { das := [goodDA, { goodDA with daysNoticeBeforeGrant := 3 }] } == false
#guard mayGrantImmunity { das := [goodDA, goodDA] } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one DA, 10 days notice (P03): at least 10 calendar days
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true}]} == true)

-- one DA, 9 days notice (P03): under 10 days
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 9, noticeSpecifiesSubject := true}]} == false)

-- one DA, 11 days notice (P03): over 10 days
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 11, noticeSpecifiesSubject := true}]} == true)

-- no registered mail notice (P03): written notice by registered mail required
#guard (mayGrantImmunity {das := [{daysNoticeBeforeGrant := 30, noticeSpecifiesSubject := true}]} == false)

-- grounds with declaration (P05): board may not grant
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true, hasReasonableGrounds := true, objectionHasDeclaration := true}]} == false)

-- grounds without declaration (P05): board may disregard objection without declaration
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true, hasReasonableGrounds := true}]} == true)

-- declaration without grounds (P05): no reasonable grounds found
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true, objectionHasDeclaration := true}]} == true)

-- two DAs both noticed (P03): each DA noticed in time
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true}, {noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 15, noticeSpecifiesSubject := true}]} == true)

-- two DAs, second late (P03): each DA must get 10 days
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 10, noticeSpecifiesSubject := true}, {noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 9, noticeSpecifiesSubject := true}]} == false)

-- two DAs, second not noticed (P03): each DA must be noticed
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 12, noticeSpecifiesSubject := true}, {daysNoticeBeforeGrant := 12, noticeSpecifiesSubject := true}]} == false)

-- two DAs, second objects with declaration (P05): any DA with grounds and declaration bars grant
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 12, noticeSpecifiesSubject := true}, {noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 12, noticeSpecifiesSubject := true, hasReasonableGrounds := true, objectionHasDeclaration := true}]} == false)

-- late notice and grounds with declaration (P03 P05): both bars
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 5, noticeSpecifiesSubject := true, hasReasonableGrounds := true, objectionHasDeclaration := true}]} == false)

-- zero days (P03): under 10 days
#guard (mayGrantImmunity {das := [{noticeGivenWrittenByRegisteredMail := true, daysNoticeBeforeGrant := 0, noticeSpecifiesSubject := true}]} == false)

end CaliforniaLaw.LAB.S1151_2

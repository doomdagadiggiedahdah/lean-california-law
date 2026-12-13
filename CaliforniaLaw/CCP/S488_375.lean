/-!
# Code of Civil Procedure § 488.375

Status: **passed**

## The law

Stats. 2021, Ch. 124, Sec. 7 (AB 938, 2021-22 session). In force from 2022-01-01.

**P01** (a) Except as provided by Section 488.385, to attach equipment of a going business in the possession or under the control of the defendant, the levying officer shall file with the office of the Secretary of State a notice of attachment, in the form prescribed by the Secretary of State, which shall contain all of the following:

**P02** (1) The name and mailing address of the plaintiff.

**P03** (2) The name and last known mailing address of the defendant.

**P04** (3) The title of the court where the action is pending and the cause and number of the action.

**P05** (4) A description of the specific property attached.

**P06** (5) A statement that the plaintiff has acquired an attachment lien on the specified property of the defendant.

**P07** (b) Upon presentation of a notice of attachment under this section for filing, and tender of the filing fee to the office of the Secretary of State, the notice of attachment shall be filed, marked, and indexed in the same manner as a financing statement.

**P08** The fee for filing in the office of the Secretary of State is the same as the fee for filing a financing statement in the standard form.

**P09** (c) Upon the request of any person, the Secretary of State shall issue a certificate showing whether there is on file in that office on the date and hour stated therein any notice of attachment filed against the equipment of a particular person named in the
request.

**P10** If a notice of attachment is on file, the certificate shall state the date and hour of filing of each such notice and any notice affecting any such notice of attachment and the name and address of the plaintiff.

**P11** Upon request, the Secretary of State shall furnish a copy of any notice of attachment or notice affecting a notice of attachment.

**P12** The certificate shall be issued as part of a combined certificate pursuant to Section 9528 of the Commercial Code, and the fee for the certificate and copies shall be in accordance with that section.

**P13** (d) The fee for filing, indexing, and furnishing filing data for a notice of extension of attachment is the same as the fee for a continuation statement under Section 9525 of the Commercial Code.

**P14** The fee for filing, indexing, and furnishing filing data for a notice of release of attachment is the same as the fee for a statement of release under Section 9525 of the Commercial Code.

**P15** (e) If property subject to an attachment lien under this section becomes a fixture (as defined in paragraph (41) of subdivision (a) of Section 9102
of the Commercial Code), the attachment lien under this section is extinguished.
-/

/-!
## Choices made where the text is open

- Whether Section 488.385 applies and whether property is a fixture under Commercial Code 9102 are decided under those sections; the header takes each as one yes/no fact.
- "Equipment of a going business" is a judgment call reduced to one yes/no fact.
- The Secretary of State's filing, certificate and fee duties (P07-P14) are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- filing upon presentation and tender of fee (P07), fees (P08, P12-P14), and the Secretary of State certificate and copies (P09-P12) are not modelled.
- 'possession or under the control' and 'equipment of a going business' are folded into one Bool; no divergence results.
-/

namespace CaliforniaLaw.CCP.S488_375

/-- Facts about one attachment of equipment and its notice. -/
structure Case where
  /-- The property to be attached is equipment of a going business in the possession or under the control of the defendant (P01). -/
  equipmentOfGoingBusinessInDefendantControl : Bool := false
  /-- Section 488.385 provides otherwise for this attachment (P01 "except as provided"). This is a single yes/no left to that section. -/
  section488_385Applies : Bool := false
  /-- The notice states the plaintiff's name and mailing address (P02). -/
  hasPlaintiffNameAddress : Bool := false
  /-- The notice states the defendant's name and last known mailing address (P03). -/
  hasDefendantNameAddress : Bool := false
  /-- The notice states the court title, the cause, and the action number (P04). -/
  hasCourtCauseNumber : Bool := false
  /-- The notice describes the specific property attached (P05). -/
  hasPropertyDescription : Bool := false
  /-- The notice states the plaintiff has acquired an attachment lien on the specified property (P06). -/
  hasLienStatement : Bool := false
  /-- The property under the attachment lien has become a fixture as defined in Commercial Code 9102(a)(41); a single yes/no left to that section (P15). -/
  becameFixture : Bool := false
  deriving DecidableEq, Repr

/-- Whether the levying officer must file a notice of attachment with the Secretary of State (P01): equipment of a going business in the defendant's control and 488.385 does not apply. Does not cover fees. -/
/- "Except as provided by Section 488.385, to attach equipment of a going business in the possession or under the control of the defendant, the levying officer shall file with the office of the Secretary of State a notice of attachment" -/
def mustFileNotice (c : Case) : Bool :=
  c.equipmentOfGoingBusinessInDefendantControl && !c.section488_385Applies

/-- Whether the notice contains all five required items (P02-P06). -/
/- "which shall contain all of the following: (1) The name and mailing address of the plaintiff. (2) The name and last known mailing address of the defendant. (3) The title of the court ... and the cause and number of the action. (4) A description of the specific property attached. (5) A statement that the plaintiff has acquired an attachment lien on the specified property of the defendant." -/
def noticeContentComplete (c : Case) : Bool :=
  c.hasPlaintiffNameAddress && c.hasDefendantNameAddress && c.hasCourtCauseNumber
    && c.hasPropertyDescription && c.hasLienStatement

/-- Whether the attachment lien under this section is extinguished (P15): true if the property has become a fixture. -/
/- "If property subject to an attachment lien under this section becomes a fixture ..., the attachment lien under this section is extinguished." -/
def lienExtinguished (c : Case) : Bool :=
  c.becameFixture

#guard mustFileNotice { equipmentOfGoingBusinessInDefendantControl := true } = true
#guard mustFileNotice { equipmentOfGoingBusinessInDefendantControl := true, section488_385Applies := true } = false
#guard mustFileNotice { section488_385Applies := false } = false
#guard mustFileNotice {} = false
#guard noticeContentComplete { hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true } = true
#guard noticeContentComplete { hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true } = false
#guard noticeContentComplete { hasPlaintiffNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true } = false
#guard noticeContentComplete { hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasPropertyDescription := true, hasLienStatement := true } = false
#guard noticeContentComplete { hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasLienStatement := true } = false
#guard noticeContentComplete { hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true } = false
#guard noticeContentComplete {} = false
#guard lienExtinguished { becameFixture := true } = true
#guard lienExtinguished {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- equipment, 488.385 not applicable (P01): levying officer shall file notice
#guard (mustFileNotice {equipmentOfGoingBusinessInDefendantControl := true} == true)

-- equipment, 488.385 applies (P01): except as provided by 488.385
#guard (mustFileNotice {equipmentOfGoingBusinessInDefendantControl := true, section488_385Applies := true} == false)

-- not equipment (P01): P01 duty covers only equipment of a going business
#guard (mustFileNotice {equipmentOfGoingBusinessInDefendantControl := false} == false)

-- not equipment and 488.385 (P01): neither condition
#guard (mustFileNotice {section488_385Applies := true} == false)

-- all five items (P02 P03 P04 P05 P06): all required items present
#guard (noticeContentComplete {hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true} == true)

-- missing plaintiff (P02): plaintiff name and address required
#guard (noticeContentComplete {hasPlaintiffNameAddress := false, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true} == false)

-- missing defendant (P03): defendant name and address required
#guard (noticeContentComplete {hasPlaintiffNameAddress := true, hasDefendantNameAddress := false, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true} == false)

-- missing court info (P04): court title, cause and number required
#guard (noticeContentComplete {hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := false, hasPropertyDescription := true, hasLienStatement := true} == false)

-- missing property description (P05): description required
#guard (noticeContentComplete {hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := false, hasLienStatement := true} == false)

-- missing lien statement (P06): lien statement required
#guard (noticeContentComplete {hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := false} == false)

-- nothing included (P01): no items
#guard (noticeContentComplete {} == false)

-- became fixture (P15): lien extinguished when property becomes a fixture
#guard (lienExtinguished {becameFixture := true} == true)

-- not fixture (P15): no fixture, no extinguishment
#guard (lienExtinguished {becameFixture := false, equipmentOfGoingBusinessInDefendantControl := true} == false)

-- fixture with complete notice (P15): a complete notice does not prevent extinguishment
#guard (lienExtinguished {becameFixture := true, equipmentOfGoingBusinessInDefendantControl := true, hasPlaintiffNameAddress := true, hasDefendantNameAddress := true, hasCourtCauseNumber := true, hasPropertyDescription := true, hasLienStatement := true} == true)

end CaliforniaLaw.CCP.S488_375

/-!
# Code of Civil Procedure § 488.385

Status: **passed**

## The law

Stats. 2003, Ch. 719, Sec. 1 (SB 1055, 2003-04 session). In force from 2004-01-01.

**P01** (a) To attach a vehicle or vessel for which a certificate of ownership has been issued by the Department of Motor Vehicles, or a mobilehome or commercial coach for which a certificate of title has been issued by the Department of Housing and Community Development, which is equipment of a going business in the possession or under the control of the defendant, the levying officer shall file with the appropriate department a notice of attachment, in the form prescribed by the appropriate department, which shall contain all of the
following:

**P02** (1) The name and mailing address of the plaintiff.

**P03** (2) The name and last known mailing address of the defendant.

**P04** (3) The title of the court where the action is pending and the cause and number of the action.

**P05** (4) A description of the specific property attached.

**P06** (5) A statement that the plaintiff has acquired an attachment lien on the specific property of the defendant.

**P07** (b) Upon presentation of a notice of attachment, notice of extension, or notice of release under this section for filing and tender of the filing fee to the appropriate department, the notice shall be filed and indexed.

**P08** The fee for filing and indexing
the notice is fifteen dollars ($15).

**P09** (c) Upon the request of any person, the department shall issue its certificate showing whether there is on file in that department on the date and hour stated therein any notice of attachment filed against the property of a particular person named in the request.

**P10** If a notice of attachment is on file, the certificate shall state the date and hour of filing of each such notice of attachment and any notice affecting any such notice of attachment and the name and address of the plaintiff.

**P11** The fee for the certificate issued pursuant to this subdivision is fifteen dollars ($15).

**P12** Upon request, the department shall furnish a copy of any notice of attachment or notice affecting a notice of attachment for a fee of one dollar ($1) per page.

**P13** (d) If property subject to an attachment lien under this section becomes a fixture (as defined in paragraph (41) of
subdivision (a) of Section 9102 of the Commercial Code), the attachment lien under this section is extinguished.
-/

/-!
## Choices made where the text is open

- The header has no function for P13 (lien extinguished when the property becomes a fixture), although the Case has becameFixture. A function such as lienExtinguished may be missing from the header.
- The copy fee (P12) applies "upon request" with no fee-tender condition; I charge 100 cents per page whenever pages are requested.
- Whether a notice of attachment is still required once the property has become a fixture (P13 extinguishes the lien; header says noticeRequired ignores it, but the words do not settle it).
-/

/-!
## Points a checker marked as unclear or missing

- The required contents of the notice (P02-P06) are not modelled. Nor is the department's choice of form, the certificate contents (P10), or extinguishment of the lien when the property becomes a fixture (P13). becameFixture is a field, but no function reads it. noticeRequired ignoring it is consistent, because P13 extinguishes the lien, not the filing duty.
- titledProperty merges DMV and HCD property, so which department is 'appropriate' cannot be computed.
-/

namespace CaliforniaLaw.CCP.S488_385

/-- A notice-filing situation for attachment of titled equipment (P01-P13). -/
structure Case where
  /-- True if the property is a vehicle or vessel with a DMV certificate of ownership, or a mobilehome or commercial coach with an HCD certificate of title (P01). -/
  titledProperty : Bool := false
  /-- True if the property is equipment of a going business in the defendant's possession or control (P01). -/
  goingBusinessEquipmentInDefendantControl : Bool := false
  /-- True if a notice (attachment, extension or release) is presented to the department for filing with the filing fee tendered (P07). -/
  noticePresentedWithFee : Bool := false
  /-- True if someone requests a certificate of whether a notice of attachment is on file against a named person (P09). -/
  certificateRequested : Bool := false
  /-- Number of pages of copies of notices requested from the department (P12). 0 if no copy requested. -/
  copyPagesRequested : Nat := 0
  /-- True if the attached property has become a fixture under Commercial Code 9102(a)(41) (P13). -/
  becameFixture : Bool := false
  deriving DecidableEq, Repr

/-- Fee in cents the department charges for filing and indexing a notice presented with fee: 1500 if noticePresentedWithFee, else 0 (P07-P08). Does not cover whether the levying officer must file. -/
/- "The fee for filing and indexing the notice is fifteen dollars ($15)." -/
def filingFeeCents (c : Case) : Nat :=
  if c.noticePresentedWithFee then 1500 else 0

/-- Fee in cents for the certificate: 1500 if certificateRequested, else 0 (P09-P11). -/
/- "The fee for the certificate issued pursuant to this subdivision is fifteen dollars ($15)." -/
def certificateFeeCents (c : Case) : Nat :=
  if c.certificateRequested then 1500 else 0

/-- Fee in cents for copies: 100 per page requested (P12). -/
/- "...a fee of one dollar ($1) per page." -/
def copyFeeCents (c : Case) : Nat :=
  100 * c.copyPagesRequested

/-- 1 if the levying officer must file a notice of attachment (titledProperty and goingBusinessEquipmentInDefendantControl both true, P01), else 0. Does not cover the lien's survival after becoming a fixture. -/
/- "To attach a vehicle or vessel ... which is equipment of a going business in the possession or under the control of the defendant, the levying officer shall file with the appropriate department a notice of attachment ..." -/
def noticeRequired (c : Case) : Nat :=
  if c.titledProperty && c.goingBusinessEquipmentInDefendantControl then 1 else 0

#guard filingFeeCents { } == 0
#guard filingFeeCents { noticePresentedWithFee := true } == 1500
#guard certificateFeeCents { } == 0
#guard certificateFeeCents { certificateRequested := true } == 1500
#guard copyFeeCents { } == 0
#guard copyFeeCents { copyPagesRequested := 1 } == 100
#guard copyFeeCents { copyPagesRequested := 7 } == 700
#guard noticeRequired { } == 0
#guard noticeRequired { titledProperty := true } == 0
#guard noticeRequired { goingBusinessEquipmentInDefendantControl := true } == 0
#guard noticeRequired { titledProperty := true, goingBusinessEquipmentInDefendantControl := true } == 1
#guard noticeRequired { titledProperty := true, goingBusinessEquipmentInDefendantControl := true, becameFixture := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filing fee when presented (P07 P08): $15
#guard (filingFeeCents {noticePresentedWithFee := true} == 1500)

-- no filing fee when not presented (P07 P08): nothing filed
#guard (filingFeeCents {} == 0)

-- filing fee does not depend on titled property (P07 P08): $15
#guard (filingFeeCents {noticePresentedWithFee := true, titledProperty := true, goingBusinessEquipmentInDefendantControl := true} == 1500)

-- certificate fee when requested (P09 P11): $15
#guard (certificateFeeCents {certificateRequested := true} == 1500)

-- no certificate fee when not requested (P11): no certificate
#guard (certificateFeeCents {} == 0)

-- certificate fee unaffected by copies (P11 P12): $15
#guard (certificateFeeCents {certificateRequested := true, copyPagesRequested := 3} == 1500)

-- copy fee 0 pages (P12): no copies
#guard (copyFeeCents {} == 0)

-- copy fee 1 page (P12): $1 per page
#guard (copyFeeCents {copyPagesRequested := 1} == 100)

-- copy fee 3 pages with certificate (P12): 3 x $1
#guard (copyFeeCents {copyPagesRequested := 3, certificateRequested := true} == 300)

-- copy fee 250 pages (P12): 250 x $1 = $250
#guard (copyFeeCents {copyPagesRequested := 250} == 25000)

-- notice required: titled and business equipment (P01): both conditions
#guard (noticeRequired {titledProperty := true, goingBusinessEquipmentInDefendantControl := true} == 1)

-- titled only (P01): not going business equipment
#guard (noticeRequired {titledProperty := true} == 0)

-- equipment only (P01): no certificate of title/ownership
#guard (noticeRequired {goingBusinessEquipmentInDefendantControl := true} == 0)

-- neither (P01): neither
#guard (noticeRequired {} == 0)

-- notice required with fee presented (P01 P07): both P01 conditions
#guard (noticeRequired {titledProperty := true, goingBusinessEquipmentInDefendantControl := true, noticePresentedWithFee := true} == 1)

end CaliforniaLaw.CCP.S488_385

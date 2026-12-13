/-!
# Labor Code § 272

Status: **passed**

## The law

Stats. 1965, Ch. 329. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** Every person, agent, or officer thereof engaged in the businesses specified in Section 270, 270.5, 270.6, or 271, shall keep conspicuously posted upon the premises where persons are employed, a notice specifying the name and address of the bank or trust company where the required cash or readily salable securities are on deposit, or the name of the surety or sureties on the bond deposited pursuant to Section 270.5 or 270.6.

**P02** Failure to keep the notice conspicuously posted is prima facie evidence of a violation of Section 270, 270.5, 270.6, or 271.
-/

/-!
## Choices made where the text is open

- Which security method each section allows is not stated here. The rule follows the case's `method` field. A section 270 or 271 business that uses a bond is treated the same as any other bond user.
- A business with no `none` section is treated as outside the duty (notice requirement counts as met). The text only names the four sections.
- "Prima facie evidence" is modelled as a yes/no flag only. A notice that is posted but missing the bank, address or surety is not flagged, as the header says.
- A business under Section 270 or 271 holding its security as a bond: P01 only speaks of bonds deposited under 270.5 or 270.6, so what such a notice must name is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- The code matches the required notice content to the type of security: bank name and address for cash, sureties for a bond. The text joins the two with a bare 'or', but this pairing is the sensible reading.
- The text links bonds only to 270.5 and 270.6. The code accepts a sureties notice for any covered section when method = bond. Whether a 270 or 271 business can use a bond is not decided by this section.
-/

namespace CaliforniaLaw.LAB.S272

/-- Which wage-security section the business falls under (P01). -/
inductive BusinessSection where
  | s270
  | s270_5
  | s270_6
  | s271
  /-- Not engaged in a business under any of these sections. -/
  | none
  deriving DecidableEq, Repr

/-- How the wage security is held (P01). -/
inductive SecurityMethod where
  /-- Cash or readily salable securities on deposit at a bank or trust company. -/
  | cashOrSecurities
  /-- Bond deposited under Section 270.5 or 270.6. -/
  | bond
  deriving DecidableEq, Repr

/-- A business's wage-security notice (LAB 272). -/
structure Case where
  /-- P01: section the business is engaged under. -/
  business : BusinessSection := BusinessSection.none
  /-- P01: how the security is held. -/
  method : SecurityMethod := SecurityMethod.cashOrSecurities
  /-- P01/P02: a notice is conspicuously posted on the premises where persons are employed. -/
  noticeConspicuouslyPosted : Bool := false
  /-- P01: the notice gives the name and address of the bank or trust company holding the deposit. -/
  noticeNamesBankAndAddress : Bool := false
  /-- P01: the notice gives the name of the surety or sureties on the bond. -/
  noticeNamesSureties : Bool := false
  deriving DecidableEq, Repr

/- "Every person, agent, or officer thereof engaged in the businesses specified in Section 270, 270.5, 270.6, or 271" -/
def coveredBusiness (c : Case) : Bool :=
  match c.business with
  | BusinessSection.none => false
  | _ => true

/-- Whether the posting duty is fully met (P01): business is covered, notice is conspicuously posted, and names the bank and address (cash method) or the sureties (bond method). If not covered, true. -/
/- "shall keep conspicuously posted upon the premises where persons are employed, a notice specifying the name and address of the bank or trust company where the required cash or readily salable securities are on deposit, or the name of the surety or sureties on the bond"
   The "or" is read as following the method of security: bank and address for cash, sureties for a bond. -/
def noticeRequirementMet (c : Case) : Bool :=
  if coveredBusiness c then
    c.noticeConspicuouslyPosted &&
      (match c.method with
       | SecurityMethod.cashOrSecurities => c.noticeNamesBankAndAddress
       | SecurityMethod.bond => c.noticeNamesSureties)
  else true

/-- Whether the failure is prima facie evidence of a violation of the underlying section (P02): business is covered and the notice is not conspicuously posted. Does not cover missing content in a posted notice. -/
/- "Failure to keep the notice conspicuously posted is prima facie evidence of a violation of Section 270, 270.5, 270.6, or 271." -/
def primaFacieViolation (c : Case) : Bool :=
  coveredBusiness c && !c.noticeConspicuouslyPosted

#guard noticeRequirementMet { business := BusinessSection.s270, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := true } = true
#guard noticeRequirementMet { business := BusinessSection.s270, noticeConspicuouslyPosted := false, noticeNamesBankAndAddress := true } = false
#guard noticeRequirementMet { business := BusinessSection.s270, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := false } = false
#guard noticeRequirementMet { business := BusinessSection.s270_5, method := SecurityMethod.bond, noticeConspicuouslyPosted := true, noticeNamesSureties := true } = true
#guard noticeRequirementMet { business := BusinessSection.s270_6, method := SecurityMethod.bond, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := true } = false
#guard noticeRequirementMet {} = true
#guard primaFacieViolation { business := BusinessSection.s271 } = true
#guard primaFacieViolation { business := BusinessSection.s271, noticeConspicuouslyPosted := true } = false
#guard primaFacieViolation {} = false
#guard primaFacieViolation { business := BusinessSection.s270, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not covered, nothing posted: met (P01): duty only on businesses under 270, 270.5, 270.6, 271
#guard (noticeRequirementMet {} == true)

-- not covered: no prima facie (P02): not covered
#guard (primaFacieViolation {} == false)

-- 270 cash, posted, names bank (P01): posted with bank name and address
#guard (noticeRequirementMet {business := BusinessSection.s270, method := SecurityMethod.cashOrSecurities, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := true} == true)

-- 270 cash, posted, no bank (P01): notice must specify bank
#guard (noticeRequirementMet {business := BusinessSection.s270, method := SecurityMethod.cashOrSecurities, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := false} == false)

-- 270 cash, names bank, not posted (P01): must be conspicuously posted
#guard (noticeRequirementMet {business := BusinessSection.s270, noticeConspicuouslyPosted := false, noticeNamesBankAndAddress := true} == false)

-- 270 not posted: prima facie (P02): failure to post is prima facie evidence
#guard (primaFacieViolation {business := BusinessSection.s270, noticeConspicuouslyPosted := false} == true)

-- 271 cash, posted, names sureties only (P01): cash deposit requires bank name and address
#guard (noticeRequirementMet {business := BusinessSection.s271, method := SecurityMethod.cashOrSecurities, noticeConspicuouslyPosted := true, noticeNamesSureties := true, noticeNamesBankAndAddress := false} == false)

-- 270.5 bond, posted, names sureties (P01): bond: name of sureties
#guard (noticeRequirementMet {business := BusinessSection.s270_5, method := SecurityMethod.bond, noticeConspicuouslyPosted := true, noticeNamesSureties := true} == true)

-- 270.6 bond, posted, names bank not sureties (P01): bond notice must name sureties
#guard (noticeRequirementMet {business := BusinessSection.s270_6, method := SecurityMethod.bond, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := true, noticeNamesSureties := false} == false)

-- 270.6 bond not posted: prima facie (P02): not posted
#guard (primaFacieViolation {business := BusinessSection.s270_6, method := SecurityMethod.bond, noticeConspicuouslyPosted := false, noticeNamesSureties := true} == true)

-- 270.5 bond posted missing sureties: no prima facie (P02): P02 only covers failure to post
#guard (primaFacieViolation {business := BusinessSection.s270_5, method := SecurityMethod.bond, noticeConspicuouslyPosted := true, noticeNamesSureties := false} == false)

-- 271 posted: no prima facie (P02): posted
#guard (primaFacieViolation {business := BusinessSection.s271, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := true} == false)

-- 271 not posted: prima facie (P02): not posted
#guard (primaFacieViolation {business := BusinessSection.s271, noticeConspicuouslyPosted := false} == true)

-- 270.6 cash posted names bank (P01): cash deposit, bank named
#guard (noticeRequirementMet {business := BusinessSection.s270_6, method := SecurityMethod.cashOrSecurities, noticeConspicuouslyPosted := true, noticeNamesBankAndAddress := true} == true)

-- 270.5 bond names sureties but not posted (P01): must be posted
#guard (noticeRequirementMet {business := BusinessSection.s270_5, method := SecurityMethod.bond, noticeConspicuouslyPosted := false, noticeNamesSureties := true} == false)

-- not covered, not posted: no prima facie even with bond (P02): not covered
#guard (primaFacieViolation {business := BusinessSection.none, method := SecurityMethod.bond} == false)

end CaliforniaLaw.LAB.S272

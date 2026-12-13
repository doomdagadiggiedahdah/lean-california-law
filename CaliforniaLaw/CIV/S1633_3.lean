/-!
# Civil Code § 1633.3

Status: **passed**

## The law

Stats. 2023, Ch. 374, Sec. 5 (AB 1697, 2023-24 session). In force from 2024-01-01.

**P01** (a) Except as otherwise provided in subdivisions (b) and (c), this title applies to electronic records and electronic signatures relating to a transaction.

**P02** (b) This title does not apply to transactions subject to any of the following laws:

**P03** (1) A law governing the creation and execution of wills, codicils, or testamentary trusts.

**P04** (2) Division 1 (commencing with Section 1101) of the Uniform Commercial Code, except Sections 1206 and 1306.

**P05** (3) Divisions 3 (commencing with Section 3101), 4 (commencing with Section 4101), 5 (commencing with Section 5101), 8 (commencing with
Section 8101), 9 (commencing with Section 9101), and 11 (commencing with Section 11101) of the Uniform Commercial Code.

**P06** (4) A law that requires that specifically identifiable text or disclosures in a record or a portion of a record be separately signed, including initialed, from the record.

**P07** However, this paragraph does not apply to Section 1677 or 1678 of this code or Section 1298 of the Code of Civil Procedure.

**P08** (c) This title does not apply to any specific transaction described in Section 17511.5 of the Business and Professions Code, Section 798.14, 1133, or 1134 of, Section 1689.6, 1689.7, or 1689.13 of, Chapter 2.5 (commencing with Section 1695) of Title 5 of Part 2 of Division 3 of, Section 1720, 1785.15, 1789.14, 1789.16, or 1793.23 of, Chapter 1 (commencing with Section 1801) of Title 2 of Part 4 of Division 3 of, Section 1861.24, 1862.5, 1917.712, 1917.713, 1950.6, 1983,
2924b, 2924c, 2924f, 2924i, 2924j, 2924.3, or 2937 of, Article 1.5 (commencing with Section 2945) of Chapter 2 of Title 14 of Part 4 of Division 3 of, Section 2954.5 or 2963 of, Chapter 2b (commencing with Section 2981) or 2d (commencing with Section 2985.7) of Title 14 of Part 4 of Division 3 of, Section 3071.5 of, Part 5 (commencing with Section 4000) of Division 4 of, or Part 5.3 (commencing with Section 6500) of Division 4 of, this code, subdivision (b) of Section 18608 or Section 22328 of the Financial Code, Section 1358.15, 1365, 1368.01, 1368.1, 1371, or 18035.5 of the Health and Safety Code, Section 786 as it applies to individual and group disability policies, 10199.44, 10199.46, 10235.16, 10235.40, 11624.09, or 11624.1 of the Insurance Code, Section 779.1, 10010.1, or 16482 of the Public Utilities Code, or Section 9975 or 11738 of the Vehicle Code.

**P09** An electronic record may not be substituted for any notice that is required to be sent pursuant to Section 1162 of the Code of Civil Procedure.

**P10** This
subdivision does not prohibit the recordation of any document with a county recorder by electronic means.

**P11** (d) This title applies to an electronic record or electronic signature otherwise excluded from the application of this title under subdivision (b) when used for a transaction subject to a law other than those specified in subdivision (b).

**P12** (e) A transaction subject to this title is also subject to other applicable substantive law.

**P13** (f) The exclusion of a transaction from the application of this title under subdivision (b) or (c) shall be construed only to exclude the transaction from the application of this title, but shall not be construed to prohibit the transaction from being conducted by electronic means if the transaction may be conducted by electronic means under any other applicable law.

**P14** (g) Notwithstanding subdivisions (b) and (c), this title shall apply to electronic records and electronic signatures relating to transactions conducted by a person licensed, certified, or registered pursuant to the Alarm Company Act (Chapter 11.6 (commencing with Section 7590) of Division 3 of the Business and Professions Code) for purposes of activities authorized by Section 7599.54 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- (d): read as rescuing only (b) exclusions when the record is used for a transaction under some other law; it is not applied to (c) exclusions. Also unclear: whether (d) applies when the transaction is subject to both a (b) law and another law (read as yes, per the header field).
- (g): read as overriding both (b) and (c) for alarm company activity.
- P09: whether (g) "notwithstanding (b) and (c)" also overrides the CCP 1162 notice bar (which sits in (c)) is unclear; electronicNoticeAllowed ignores (g).
- P09 "may not be substituted" is read as a bar on electronic notices whether or not this title otherwise applies.
- P04: if a transaction is subject to UCC Division 1 and also to 1206 or 1306, it is read as not excluded by (b)(2).
- P06/P07: "this paragraph does not apply to" 1677, 1678 or CCP 1298 is read as: those separate-signature laws do not cause exclusion.
- P08: membership in the long list of subdivision (c) is a single input field; the list is not encoded.
- "Relating to a transaction" and "specific transaction described in" are left to the caller.
- A transaction subject to UCC Division 1 and also to Section 1206 or 1306: whether it stays excluded because it is still subject to other parts of Division 1.
- Whether the alarm-company rule (g), "notwithstanding (c)", also overrides the CCP 1162 notice bar in (c).
- Whether electronicNoticeAllowed is false for non-1162 notices when the title does not apply to the transaction at all.
-/

/-!
## Points a checker marked as unclear or missing

- P09 (no electronic substitute for a CCP 1162 notice) sits inside subdivision (c), and (g) applies 'notwithstanding (c)'. electronicNoticeAllowed ignores alarm-company activity. That is a fair reading, because (g) says the title applies but does not clearly lift the bar on substituting the notice.
- the (b)(4) exception uses one boolean for 'the separate-signature law is 1677/1678/1298'. If a transaction is subject to both an excepted law and another separate-signature law, the facts cannot express it.
- (c) is a single boolean, so the Insurance Code 786 limit to individual and group disability policies is left to whoever enters the facts.
-/

namespace CaliforniaLaw.CIV.S1633_3

/-- An electronic record or signature relating to a transaction (CIV 1633.3). -/
structure Case where
  /-- The record or signature is an electronic record or electronic signature relating to a transaction (P01). -/
  isElectronicRecordOrSignature : Bool := true
  /-- The transaction is subject to a law governing creation and execution of wills, codicils or testamentary trusts (P03). -/
  subjectToWillsLaw : Bool := false
  /-- The transaction is subject to UCC Division 1 (P04). -/
  subjectToUccDivision1 : Bool := false
  /-- The transaction is subject to UCC Section 1206 or 1306 (P04). -/
  subjectToUcc1206Or1306 : Bool := false
  /-- The transaction is subject to UCC Division 3, 4, 5, 8, 9 or 11 (P05). -/
  subjectToUccDivision3458911 : Bool := false
  /-- The transaction is subject to a law requiring specifically identifiable text or disclosures to be separately signed or initialed (P06). -/
  subjectToSeparateSignatureLaw : Bool := false
  /-- That separate-signature law is Civil Code Section 1677 or 1678 or Code of Civil Procedure Section 1298 (P07). -/
  separateSignatureLawIs1677_1678_1298 : Bool := false
  /-- The transaction is one of those described in the many listed sections in subdivision (c) (P08). -/
  transactionListedInSubdivisionC : Bool := false
  /-- The record or signature is used for a transaction (or part of one) that is subject to a law other than those specified in subdivision (b) (P11). -/
  usedForTransactionUnderOtherLaw : Bool := false
  /-- The person is licensed, certified or registered under the Alarm Company Act and the activity is authorized by BPC Section 7599.54 (P14). -/
  alarmCompanyActivity : Bool := false
  /-- The electronic record would substitute for a notice required to be sent under Code of Civil Procedure Section 1162 (P09). -/
  substitutesForCCP1162Notice : Bool := false
  deriving DecidableEq, Repr

/- "(b) This title does not apply to transactions subject to any of the following laws: (1) wills...;
(2) Division 1 ... of the Uniform Commercial Code, except Sections 1206 and 1306; (3) Divisions 3, 4, 5,
8, 9, and 11 ...; (4) A law that requires that specifically identifiable text or disclosures ... be
separately signed, including initialed, from the record. However, this paragraph does not apply to
Section 1677 or 1678 ... or Section 1298 of the Code of Civil Procedure." -/
/-- Helper: the transaction is excluded under subdivision (b). -/
def excludedByB (c : Case) : Bool :=
  c.subjectToWillsLaw
    || (c.subjectToUccDivision1 && !c.subjectToUcc1206Or1306)
    || c.subjectToUccDivision3458911
    || (c.subjectToSeparateSignatureLaw && !c.separateSignatureLawIs1677_1678_1298)

/- "(a) Except as otherwise provided in subdivisions (b) and (c), this title applies to electronic
records and electronic signatures relating to a transaction." "(c) This title does not apply to any
specific transaction described in [listed sections]". "(d) This title applies to an electronic record
or electronic signature otherwise excluded ... under subdivision (b) when used for a transaction subject
to a law other than those specified in subdivision (b)." (d) rescues only (b) exclusions, not (c).
"(g) Notwithstanding subdivisions (b) and (c), this title shall apply to ... [Alarm Company Act
activities]." -/
/-- True when this title applies to the electronic record or signature (P01, P02-P08, P11, P14). Exclusion from the title does not itself forbid doing the transaction electronically under other law (P13). -/
def titleApplies (c : Case) : Bool :=
  c.isElectronicRecordOrSignature &&
    (c.alarmCompanyActivity
      || (!c.transactionListedInSubdivisionC && (!excludedByB c || c.usedForTransactionUnderOtherLaw)))

/- "An electronic record may not be substituted for any notice that is required to be sent pursuant to
Section 1162 of the Code of Civil Procedure. This subdivision does not prohibit the recordation of any
document with a county recorder by electronic means." -/
/-- True when an electronic record may be used in place of the notice at issue. False if it would substitute for a CCP Section 1162 notice (P09); recording documents electronically with a county recorder is not barred (P10). -/
def electronicNoticeAllowed (c : Case) : Bool :=
  !c.substitutesForCCP1162Notice

#guard titleApplies {} = true
#guard titleApplies { isElectronicRecordOrSignature := false } = false
#guard titleApplies { subjectToWillsLaw := true } = false
#guard titleApplies { subjectToUccDivision1 := true } = false
#guard titleApplies { subjectToUccDivision1 := true, subjectToUcc1206Or1306 := true } = true
#guard titleApplies { subjectToUccDivision3458911 := true } = false
#guard titleApplies { subjectToSeparateSignatureLaw := true } = false
#guard titleApplies { subjectToSeparateSignatureLaw := true, separateSignatureLawIs1677_1678_1298 := true } = true
#guard titleApplies { transactionListedInSubdivisionC := true } = false
#guard titleApplies { subjectToWillsLaw := true, usedForTransactionUnderOtherLaw := true } = true
#guard titleApplies { transactionListedInSubdivisionC := true, usedForTransactionUnderOtherLaw := true } = false
#guard titleApplies { transactionListedInSubdivisionC := true, subjectToWillsLaw := true, alarmCompanyActivity := true } = true
#guard electronicNoticeAllowed {} = true
#guard electronicNoticeAllowed { substitutesForCCP1162Notice := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary electronic record (P01): applies to electronic records relating to a transaction
#guard (titleApplies {} == true)

-- not electronic (P01): only electronic records/signatures
#guard (titleApplies {isElectronicRecordOrSignature := false} == false)

-- wills law (P02 P03): wills excluded
#guard (titleApplies {subjectToWillsLaw := true} == false)

-- UCC Division 1 (P04): UCC Div 1 excluded
#guard (titleApplies {subjectToUccDivision1 := true} == false)

-- UCC Division 3/4/5/8/9/11 (P05): excluded
#guard (titleApplies {subjectToUccDivision3458911 := true} == false)

-- separate signature law (P06): excluded
#guard (titleApplies {subjectToSeparateSignatureLaw := true} == false)

-- separate signature law is 1677/1678/1298 (P06 P07): paragraph (4) does not apply
#guard (titleApplies {subjectToSeparateSignatureLaw := true, separateSignatureLawIs1677_1678_1298 := true} == true)

-- subdivision (c) transaction (P08): excluded by (c)
#guard (titleApplies {transactionListedInSubdivisionC := true} == false)

-- wills, but used under other law (P11): (d) restores application
#guard (titleApplies {subjectToWillsLaw := true, usedForTransactionUnderOtherLaw := true} == true)

-- UCC div 9, used under other law (P05 P11): (d)
#guard (titleApplies {subjectToUccDivision3458911 := true, usedForTransactionUnderOtherLaw := true} == true)

-- (c) transaction, used under other law (P08 P11): (d) reaches only (b) exclusions
#guard (titleApplies {transactionListedInSubdivisionC := true, usedForTransactionUnderOtherLaw := true} == false)

-- alarm company, wills (P14): notwithstanding (b)
#guard (titleApplies {alarmCompanyActivity := true, subjectToWillsLaw := true} == true)

-- alarm company, (c) transaction (P14): notwithstanding (c)
#guard (titleApplies {alarmCompanyActivity := true, transactionListedInSubdivisionC := true} == true)

-- alarm company, ordinary (P14): applies
#guard (titleApplies {alarmCompanyActivity := true} == true)

-- separate sig 1677 but also (c) (P07 P08): (c) still excludes
#guard (titleApplies {subjectToSeparateSignatureLaw := true, separateSignatureLawIs1677_1678_1298 := true, transactionListedInSubdivisionC := true} == false)

-- UCC div 1 and div 3 (P04 P05): excluded
#guard (titleApplies {subjectToUccDivision1 := true, subjectToUccDivision3458911 := true} == false)

-- notice not 1162 (P09): no bar
#guard (electronicNoticeAllowed {} == true)

-- CCP 1162 notice (P09): may not substitute
#guard (electronicNoticeAllowed {substitutesForCCP1162Notice := true} == false)

end CaliforniaLaw.CIV.S1633_3

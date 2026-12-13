/-!
# Commercial Code § 8202

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) Even against a purchaser for value and without notice, the terms of a certificated security include terms stated on the certificate and terms made part of the security by reference on the certificate to another instrument, indenture, or document or to a constitution, statute, ordinance, rule, regulation, order, or the like, to the extent the terms referred to do not conflict with terms stated on the certificate.

**P02** A reference under this subdivision does not of itself charge a purchaser for value with notice of a defect going to the validity of the security, even if the certificate expressly states that a person accepting it admits notice.

**P03** The terms of an uncertificated security include those stated in any instrument, indenture, or document or in a constitution, statute, ordinance, rule, regulation, order, or the like, pursuant to which the security is issued.

**P04** (b) The following rules apply if an issuer asserts that a security is not
valid:

**P05** (1) A security other than one issued by a government or governmental subdivision, agency, or instrumentality, even though issued with a defect going to its validity, is valid in the hands of a purchaser for value and without notice of the particular defect unless the defect involves a violation of a constitutional provision.

**P06** In that case, the security is valid in the hands of a purchaser for value and without notice of the defect, other than one who takes by original issue.

**P07** (2) Paragraph (1) applies to an issuer that is a government or governmental subdivision, agency, or instrumentality only if there has been substantial compliance with the legal requirements governing the issue or the issuer has received a substantial consideration for the issue as a whole or for the particular security and a stated purpose of the issue is one for which the issuer has power to borrow money or issue the security.

**P08** (c) Except as
otherwise provided in Section 8205, lack of genuineness of a certificated security is a complete defense, even against a purchaser for value and without notice.

**P09** (d) All other defenses of the issuer of a security, including nondelivery and conditional delivery of a certificated security, are ineffective against a purchaser for value who has taken the certificated security without notice of the particular defense.

**P10** (e) This section does not affect the right of a party to cancel a contract for a security “when, as and if issued” or “when distributed” in the event of a material change in the character of the security that is the subject of the contract or in the plan or arrangement pursuant to which the security is to be issued or distributed.

**P11** (f) If a security is held by a securities intermediary against whom an entitlement holder has a security entitlement with respect to the security, the issuer may not assert any defense
that the issuer could not assert if the entitlement holder held the security directly.
-/

/-!
## Choices made where the text is open

- P07: "substantial compliance ... or substantial consideration ... and a stated purpose ..." read as compliance OR (consideration AND purpose). Could also be (compliance OR consideration) AND purpose.
- P08: when Section 8205 applies, the effect is left to that section. Modelled as "defense not effective"; a person must decide what 8205 actually gives.
- P05/P06: "other than one who takes by original issue" is read as removing protection from original-issue takers, for government issuers too.
- P05: the constitutional-violation exception is applied to government issuers as well (via P07 "paragraph (1) applies").
- P08/P09: for uncertificated securities, (c) and (d) speak only of certificated securities. Modelled: those defenses stay effective (no protection). A person should confirm.
- P09: "all other defenses" is applied to every non-genuineness, non-validity defense; whether invalidity defenses that fall outside (b) protection can still be defeated by (d) is not decided.
- P02: notice is an input fact; the model never infers notice from a reference on the certificate. The "admits notice" statement is not modelled.
- P10 ((e), cancelling when-issued contracts) is not modelled, as the header says.
- Header: no field says whether the term referred to is itself in a document that conflicts only partly; conflict is a single yes/no.
- Government issuer with substantial compliance but no stated purpose within power: P07 can be read "compliance, or (consideration and purpose)" or "(compliance or consideration) and purpose".
- Lack of genuineness where Section 8205 provides otherwise: result depends on that other section.
- "Other" defenses for an uncertificated security: P09 speaks only of certificated securities.
- A term neither stated on the certificate nor incorporated by reference: "include" may not be exhaustive.
- Lack of genuineness asserted for an uncertificated security: P08 speaks only of certificated securities.
-/

/-!
## Points a checker marked as unclear or missing

- P07 'substantial compliance ... or ... substantial consideration ... and a stated purpose ...' has no commas; it can be read as compliance OR (consideration AND purpose), which the code uses, or as (compliance OR consideration) AND purpose. Under the second reading, issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialCompliance := true } would be true, not false.
- P08 'Except as otherwise provided in Section 8205': when section8205Applies is true, the code treats the lack-of-genuineness defense as ineffective. The section only says (c) no longer makes it a complete defense; the actual result belongs to Section 8205, which is not in this text.
- The section says nothing about lack of genuineness or other defenses for uncertificated securities ((c) and (d) cover certificated only). The code keeps those defenses effective, which is a fair default because the section gives no protection there.
- P02 (a reference on the certificate does not by itself give notice, even if the certificate says the acceptor admits notice) is not computed. It depends on the caller setting withoutNotice correctly.
- P10 (right to cancel a 'when, as and if issued' or 'when distributed' contract) is not modelled. P11 is handled only by the instruction to describe the entitlement holder as if holding directly; heldThroughIntermediary does not affect any result.
-/

namespace CaliforniaLaw.COM.S8202

/-- Kind of issuer defense being asserted (P04, P08, P09). -/
inductive DefenseKind where
  /-- The issuer asserts the security is not valid because of a defect going to its validity (P04, P05). -/
  | invalidityDefect
  /-- Lack of genuineness of a certificated security (P08). -/
  | lackOfGenuineness
  /-- Any other defense, including nondelivery and conditional delivery (P09). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one security, holder and issuer defense. -/
structure Case where
  /-- The security is certificated (true) or uncertificated (false) (P01, P03, P08, P09). -/
  certificated : Bool := true
  /-- The claimant holds only through a securities intermediary (is an entitlement holder). Then the purchaser facts below describe the entitlement holder as if holding directly (P11). -/
  heldThroughIntermediary : Bool := false
  /-- The kind of defense the issuer asserts. -/
  defense : DefenseKind := DefenseKind.other
  /-- The holder is a purchaser for value (P05, P08, P09). -/
  purchaserForValue : Bool := false
  /-- The holder took without notice of the particular defect or defense (P05, P09). -/
  withoutNotice : Bool := false
  /-- The holder took by original issue (P06). -/
  takesByOriginalIssue : Bool := false
  /-- The defect involves a violation of a constitutional provision (P05). -/
  defectViolatesConstitution : Bool := false
  /-- The issuer is a government or governmental subdivision, agency or instrumentality (P05, P07). -/
  issuerIsGovernment : Bool := false
  /-- Government issuer: there was substantial compliance with the legal requirements governing the issue (P07). -/
  substantialCompliance : Bool := false
  /-- Government issuer: the issuer received substantial consideration for the issue as a whole or for the particular security (P07). -/
  substantialConsideration : Bool := false
  /-- Government issuer: a stated purpose of the issue is one for which the issuer has power to borrow money or issue the security (P07). -/
  statedPurposeWithinPower : Bool := false
  /-- Section 8205 provides otherwise for lack of genuineness; a question left to that section (P08). -/
  section8205Applies : Bool := false
  /-- A term is stated on the certificate (P01). -/
  termStatedOnCertificate : Bool := false
  /-- The term is made part of the security by reference on the certificate to another instrument, indenture, document, constitution, statute, ordinance, rule, regulation, order or the like (P01). -/
  termIncorporatedByReference : Bool := false
  /-- The term conflicts with terms stated on the certificate (P01). -/
  termConflictsWithCertificate : Bool := false
  /-- Uncertificated security: the term is stated in an instrument, document, constitution, statute, rule, order or the like pursuant to which the security is issued (P03). -/
  termInIssuingInstrument : Bool := false
  deriving DecidableEq, Repr

/- (b)(2) "Paragraph (1) applies to an issuer that is a government ... only if there has been substantial compliance
   with the legal requirements governing the issue or the issuer has received a substantial consideration ... and a
   stated purpose of the issue is one for which the issuer has power to borrow money or issue the security."
   Plainest reading: compliance OR (consideration AND stated purpose). -/
def govtConditionMet (c : Case) : Bool :=
  c.substantialCompliance || (c.substantialConsideration && c.statedPurposeWithinPower)

/-- Holder is a purchaser for value without notice. -/
def protectedPurchaser (c : Case) : Bool :=
  c.purchaserForValue && c.withoutNotice

/- (b)(1) "A security other than one issued by a government ..., even though issued with a defect going to its
   validity, is valid in the hands of a purchaser for value and without notice of the particular defect unless the
   defect involves a violation of a constitutional provision. In that case, the security is valid in the hands of a
   purchaser for value and without notice of the defect, other than one who takes by original issue." -/
def validDespiteDefect (c : Case) : Bool :=
  protectedPurchaser c
    && (!c.issuerIsGovernment || govtConditionMet c)
    && (!c.defectViolatesConstitution || !c.takesByOriginalIssue)

/-- Whether the issuer's asserted defense defeats the holder's claim (true = the issuer's defense is effective, the security is not enforceable by the holder). Covers (b) to (d) and (f). Does not cover (e) (cancelling "when issued" contracts). -/
/- (b) invalidity: see validDespiteDefect.
   (c) "Except as otherwise provided in Section 8205, lack of genuineness of a certificated security is a complete
   defense, even against a purchaser for value and without notice."
   (d) "All other defenses ... including nondelivery and conditional delivery of a certificated security, are
   ineffective against a purchaser for value who has taken the certificated security without notice of the
   particular defense."
   (f) The issuer may not assert a defense it could not assert against the entitlement holder holding directly;
   the header describes the entitlement holder as a direct holder, so the same computation applies.
   Readings: (c) and (d) apply to certificated securities only; for an uncertificated security the section gives no
   protection under (c) or (d), so the defense stays effective. If 8205 applies, the (c) defense is not complete. -/
def issuerDefenseEffective (c : Case) : Bool :=
  match c.defense with
  | DefenseKind.invalidityDefect => !validDespiteDefect c
  | DefenseKind.lackOfGenuineness => if c.certificated then c.section8205Applies == false else true
  | DefenseKind.other => !(c.certificated && protectedPurchaser c)

/-- Whether the given term is part of the terms of the security. Covers (a) first sentence and (a) uncertificated sentence only; does not decide notice of defects (P02 says a reference alone does not charge a purchaser with notice). -/
/- (a) "the terms of a certificated security include terms stated on the certificate and terms made part of the
   security by reference on the certificate to another instrument ... to the extent the terms referred to do not
   conflict with terms stated on the certificate."
   "The terms of an uncertificated security include those stated in any instrument, indenture, or document ...
   pursuant to which the security is issued." -/
def termIsPartOfSecurity (c : Case) : Bool :=
  if c.certificated then
    c.termStatedOnCertificate || (c.termIncorporatedByReference && !c.termConflictsWithCertificate)
  else
    c.termInIssuingInstrument

#guard issuerDefenseEffective { defense := DefenseKind.other, purchaserForValue := true, withoutNotice := true } == false
#guard issuerDefenseEffective { defense := DefenseKind.other, purchaserForValue := true, withoutNotice := false } == true
#guard issuerDefenseEffective { defense := DefenseKind.other, purchaserForValue := false, withoutNotice := true } == true
#guard issuerDefenseEffective { certificated := false, defense := DefenseKind.other, purchaserForValue := true, withoutNotice := true } == true
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true } == false
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, takesByOriginalIssue := true } == false
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, takesByOriginalIssue := true, defectViolatesConstitution := true } == true
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, defectViolatesConstitution := true } == false
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := false } == true
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true } == true
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialCompliance := true } == false
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialConsideration := true } == true
#guard issuerDefenseEffective { defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialConsideration := true, statedPurposeWithinPower := true } == false
#guard issuerDefenseEffective { defense := DefenseKind.lackOfGenuineness, purchaserForValue := true, withoutNotice := true } == true
#guard issuerDefenseEffective { defense := DefenseKind.lackOfGenuineness, purchaserForValue := true, withoutNotice := true, section8205Applies := true } == false
#guard issuerDefenseEffective { heldThroughIntermediary := true, defense := DefenseKind.other, purchaserForValue := true, withoutNotice := true } == false
#guard termIsPartOfSecurity { termStatedOnCertificate := true } == true
#guard termIsPartOfSecurity { termIncorporatedByReference := true } == true
#guard termIsPartOfSecurity { termIncorporatedByReference := true, termConflictsWithCertificate := true } == false
#guard termIsPartOfSecurity { certificated := false, termInIssuingInstrument := true } == true
#guard termIsPartOfSecurity { certificated := false, termStatedOnCertificate := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nongov defect, PFV without notice (P04 P05): valid in hands of purchaser for value without notice
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true} == false)

-- nongov defect, PFV with notice (P05): protection needs no notice of the particular defect
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := false} == true)

-- nongov defect, not PFV (P05): protection needs purchaser for value
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := false, withoutNotice := true} == true)

-- constitutional defect, PFV no notice, not original issue (P05 P06): For a non-government issuer, a constitutional defect still leaves the security valid for a purchaser for value without notice who did not take by original issue, so the issuer's defense is ineffective.
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, defectViolatesConstitution := true, takesByOriginalIssue := false} == false)

-- constitutional defect, PFV no notice, original issue (P05 P06): original-issue taker excluded when defect is constitutional
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, defectViolatesConstitution := true, takesByOriginalIssue := true} == true)

-- nonconstitutional defect, original issue taker still protected (P05 P06): The original-issue exclusion in P06 applies only to constitutional defects. For a non-constitutional defect, a non-government security is valid even for an original-issue taker who is a purchaser for value without notice, so the defense is ineffective.
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, takesByOriginalIssue := true} == false)

-- gov issuer, compliance and stated purpose (P05 P07): (2) conditions met under either grouping, so (1) applies
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialCompliance := true, statedPurposeWithinPower := true} == false)

-- gov issuer, consideration and stated purpose (P05 P07): substantial consideration plus stated purpose within power
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialConsideration := true, statedPurposeWithinPower := true} == false)

-- gov issuer, no compliance no consideration (P07): (1) does not apply to government issuer without compliance or consideration
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, statedPurposeWithinPower := true} == true)

-- gov issuer, consideration but purpose not within power (P07): consideration branch also requires stated purpose within power
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialConsideration := true} == true)

-- gov issuer qualifies, constitutional defect, original issue (P06 P07): paragraph (1) applies including its original-issue exclusion
#guard (issuerDefenseEffective {defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true, issuerIsGovernment := true, substantialCompliance := true, substantialConsideration := true, statedPurposeWithinPower := true, defectViolatesConstitution := true, takesByOriginalIssue := true} == true)

-- lack of genuineness vs PFV without notice (P08): complete defense even against PFV without notice
#guard (issuerDefenseEffective {defense := DefenseKind.lackOfGenuineness, purchaserForValue := true, withoutNotice := true} == true)

-- other defense vs PFV without notice (P09): other defenses ineffective against PFV without notice
#guard (issuerDefenseEffective {defense := DefenseKind.other, purchaserForValue := true, withoutNotice := true} == false)

-- other defense vs PFV with notice (P09): only purchasers without notice are protected
#guard (issuerDefenseEffective {defense := DefenseKind.other, purchaserForValue := true, withoutNotice := false} == true)

-- other defense, through intermediary (P09 P11): issuer cannot assert defense it could not assert against direct holder
#guard (issuerDefenseEffective {heldThroughIntermediary := true, defense := DefenseKind.other, purchaserForValue := true, withoutNotice := true} == false)

-- intermediary, nongov defect, PFV without notice (P05 P11): same as direct holding
#guard (issuerDefenseEffective {heldThroughIntermediary := true, defense := DefenseKind.invalidityDefect, purchaserForValue := true, withoutNotice := true} == false)

-- term stated on certificate (P01): terms stated on the certificate
#guard (termIsPartOfSecurity {termStatedOnCertificate := true} == true)

-- term by reference, no conflict (P01): incorporated by reference to the extent no conflict
#guard (termIsPartOfSecurity {termIncorporatedByReference := true} == true)

-- term by reference, conflicting (P01): referred terms that conflict with the certificate are excluded
#guard (termIsPartOfSecurity {termIncorporatedByReference := true, termConflictsWithCertificate := true} == false)

-- uncertificated, term in issuing instrument (P03): uncertificated terms include those in the issuing instrument
#guard (termIsPartOfSecurity {certificated := false, termInIssuingInstrument := true} == true)

end CaliforniaLaw.COM.S8202

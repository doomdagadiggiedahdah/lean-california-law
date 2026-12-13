/-!
# Commercial Code § 8402

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) An issuer may require the following assurance that each necessary endorsement or each instruction is genuine and authorized:

**P02** (1) In all cases, a guaranty of the signature of the person making an endorsement or originating an instruction including, in the case of an instruction, reasonable assurance of identity.

**P03** (2) If the endorsement is made or the instruction is originated by an agent, appropriate assurance of actual authority to sign.

**P04** (3) If the endorsement is made or the instruction is originated by a fiduciary pursuant to paragraph (4) or (5) of Section 8107, appropriate evidence of appointment or incumbency.

**P05** (4) If there is more than one fiduciary, reasonable assurance that all who are required to sign have done so.

**P06** (5) If the endorsement is made or the instruction is originated by a person not covered by another
provision of this subdivision, assurance appropriate to the case corresponding as nearly as may be to the provisions of this subdivision.

**P07** (b) An issuer may elect to require reasonable assurance beyond that specified in this section.

**P08** (c) In this section:
(1) “Guaranty of the signature” means a guaranty signed by or on behalf of a person reasonably believed by the issuer to be responsible.

**P09** An issuer may adopt standards with respect to responsibility if they are not manifestly unreasonable.

**P10** (2) “Appropriate evidence of appointment or incumbency” means:

**P11** (A) In the case of a fiduciary appointed or qualified by a court, a certificate issued by or under the direction or supervision of the court or an officer thereof and dated within 60 days before the date of presentation for transfer.

**P12** (B) In any other case, a copy of a document showing the
appointment or a certificate issued by or on behalf of a person reasonably believed by an issuer to be responsible or, in the absence of that document or certificate, other evidence the issuer reasonably considers appropriate.
-/

/-!
## Choices made where the text is open

- P11: "dated within 60 days before the date of presentation" is read as including a certificate exactly 60 days old. Is day 60 inside or outside?
- P08/P09: whether a guarantor is "reasonably believed ... to be responsible", and whether the issuer's standards are "manifestly unreasonable", are not header facts and are not modelled. A person must decide them. The header lacks a fact for the guaranty itself.
- P12: the "reasonably believed responsible" and "reasonably considers appropriate" tests are taken as already settled in the two yes/no facts.
- P03: the header has no separate fact for the instruction versus endorsement identity assurance in (a)(1); only the signature guaranty is allowed "in all cases".
- P05: "more than one fiduciary" is read as fiduciariesRequired greater than 1; the text says "who are required to sign", so I use the required count, not the total number of fiduciaries.
- A non-court-appointed fiduciary offering only a court-issued certificate: whether it counts as "a certificate issued by ... a person reasonably believed ... responsible" is a judgment not captured by the fields.
-/

/-!
## Points a checker marked as unclear or missing

- P06 'not covered by another provision'. The code leaves this as a raw input, byOtherPerson, and does not work it out from byAgent, byFiduciary8107 or the fiduciary count. That is a fair choice, because (a)(1) arguably covers everyone. It does mean the facts can contradict each other, for example byAgent and byOtherPerson both true.
- P12 allows other evidence only 'in the absence of' the document or certificate. The code ORs the two. This changes no result: when the document or certificate is present, the answer is already true.
- issuerMayRequire does not check that the requested assurance is 'appropriate', 'reasonable' or 'as nearly as may be' (P03-P06). It treats each paragraph as permission for that kind of assurance. This is a fair simplification.
- P05 is triggered by 'more than one fiduciary', but the Case records only fiduciariesRequired (how many are required to sign). Take two co-fiduciaries where only one is required to sign. The words still let the issuer require assurance that all required signers have signed. The code can only test fiduciariesRequired > 1, so it says false.
- P11 'dated within 60 days before' presentation. certificateAgeDays is a Nat, so a certificate dated after the presentation date cannot be expressed. The code also cannot tell such a certificate apart from one dated on the day of presentation (age 0).
-/

namespace CaliforniaLaw.COM.S8402

/-- The kind of assurance an issuer asks for (P01-P07). -/
inductive Assurance where
  /-- P02 (a)(1): guaranty of signature (and, for an instruction, reasonable assurance of identity). -/
  | signatureGuaranty
  /-- P03 (a)(2): assurance of actual authority to sign, for an agent. -/
  | agentAuthority
  /-- P04 (a)(3): evidence of appointment or incumbency, for a fiduciary under Section 8107 (4) or (5). -/
  | fiduciaryEvidence
  /-- P05 (a)(4): assurance that all required fiduciaries signed, when there is more than one. -/
  | allFiduciariesSigned
  /-- P06 (a)(5): assurance appropriate to the case, for a person not covered by another paragraph. -/
  | otherAppropriate
  /-- P07 (b): reasonable assurance beyond that specified in the section. -/
  | beyondSection
  deriving DecidableEq, Repr

/-- Facts about an endorsement or instruction and the assurance requested. -/
structure Case where
  /-- The assurance the issuer wants to require. -/
  requested : Assurance := .signatureGuaranty
  /-- P03: the endorsement/instruction is made or originated by an agent. -/
  byAgent : Bool := false
  /-- P04: made or originated by a fiduciary under paragraph (4) or (5) of Section 8107. -/
  byFiduciary8107 : Bool := false
  /-- P05: number of fiduciaries who are required to sign (0 if none). -/
  fiduciariesRequired : Nat := 0
  /-- P06: made or originated by a person not covered by another provision of subdivision (a). -/
  byOtherPerson : Bool := false
  /-- P07: the extra assurance beyond the section is reasonable (a yes/no left to judgment). -/
  beyondIsReasonable : Bool := false
  /-- P10-P11: the fiduciary was appointed or qualified by a court. -/
  courtAppointed : Bool := false
  /-- P11: a certificate was issued by or under the direction or supervision of the court or a court officer. -/
  certificateFromCourt : Bool := false
  /-- P11: days from the certificate's date to the date of presentation for transfer. -/
  certificateAgeDays : Nat := 0
  /-- P12: for other fiduciaries, a copy of a document showing the appointment, or a certificate by a person the issuer reasonably believes responsible. -/
  hasAppointmentDocOrCertificate : Bool := false
  /-- P12: absent such document or certificate, other evidence the issuer reasonably considers appropriate. -/
  hasOtherReasonableEvidence : Bool := false
  deriving DecidableEq, Repr

/-- Whether the issuer may require the requested assurance. Signature guaranty: always. Agent authority: only if byAgent.
Fiduciary evidence: only if byFiduciary8107. All-fiduciaries: only if more than one fiduciary is required.
Other: only if byOtherPerson. Beyond: only if reasonable. Does NOT cover whether the assurance given is sufficient. -/
-- (a)(1) "In all cases, a guaranty of the signature ..."; (2) "If the endorsement is made or the
--     instruction is originated by an agent, appropriate assurance of actual authority to sign";
--     (3) "by a fiduciary pursuant to paragraph (4) or (5) of Section 8107, appropriate evidence of
--     appointment or incumbency"; (4) "If there is more than one fiduciary, reasonable assurance
--     that all who are required to sign have done so"; (5) "by a person not covered by another
--     provision of this subdivision, assurance appropriate to the case".
-- (b) "An issuer may elect to require reasonable assurance beyond that specified in this section."
--     Allowed only if reasonable.
def issuerMayRequire (c : Case) : Bool :=
  match c.requested with
  | Assurance.signatureGuaranty => true
  | Assurance.agentAuthority => c.byAgent
  | Assurance.fiduciaryEvidence => c.byFiduciary8107
  | Assurance.allFiduciariesSigned => decide (c.fiduciariesRequired > 1)
  | Assurance.otherAppropriate => c.byOtherPerson
  | Assurance.beyondSection => c.beyondIsReasonable

/-- Whether the evidence of appointment or incumbency offered is "appropriate" under subdivision (c)(2):
court-appointed: court certificate dated within 60 days before presentation; otherwise a document/certificate or other evidence reasonably considered appropriate. -/
-- (c)(2)(A) "In the case of a fiduciary appointed or qualified by a court, a certificate issued by or
--     under the direction or supervision of the court or an officer thereof and dated within 60 days
--     before the date of presentation for transfer." Day 60 is read as within (60 or fewer days).
-- (B) "In any other case, a copy of a document showing the appointment or a certificate issued by or
--     on behalf of a person reasonably believed by an issuer to be responsible or, in the absence of
--     that document or certificate, other evidence the issuer reasonably considers appropriate."
def evidenceIsAppropriate (c : Case) : Bool :=
  if c.courtAppointed then
    c.certificateFromCourt && decide (c.certificateAgeDays ≤ 60)
  else
    c.hasAppointmentDocOrCertificate || c.hasOtherReasonableEvidence

#guard issuerMayRequire {} == true
#guard issuerMayRequire { requested := Assurance.agentAuthority } == false
#guard issuerMayRequire { requested := Assurance.agentAuthority, byAgent := true } == true
#guard issuerMayRequire { requested := Assurance.fiduciaryEvidence } == false
#guard issuerMayRequire { requested := Assurance.fiduciaryEvidence, byFiduciary8107 := true } == true
#guard issuerMayRequire { requested := Assurance.allFiduciariesSigned, fiduciariesRequired := 1 } == false
#guard issuerMayRequire { requested := Assurance.allFiduciariesSigned, fiduciariesRequired := 2 } == true
#guard issuerMayRequire { requested := Assurance.allFiduciariesSigned, fiduciariesRequired := 0 } == false
#guard issuerMayRequire { requested := Assurance.otherAppropriate } == false
#guard issuerMayRequire { requested := Assurance.otherAppropriate, byOtherPerson := true } == true
#guard issuerMayRequire { requested := Assurance.beyondSection } == false
#guard issuerMayRequire { requested := Assurance.beyondSection, beyondIsReasonable := true } == true
#guard evidenceIsAppropriate { courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 60 } == true
#guard evidenceIsAppropriate { courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 61 } == false
#guard evidenceIsAppropriate { courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 59 } == true
#guard evidenceIsAppropriate { courtAppointed := true, certificateAgeDays := 10 } == false
#guard evidenceIsAppropriate { courtAppointed := true, hasAppointmentDocOrCertificate := true } == false
#guard evidenceIsAppropriate { hasAppointmentDocOrCertificate := true } == true
#guard evidenceIsAppropriate { hasOtherReasonableEvidence := true } == true
#guard evidenceIsAppropriate {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signature guaranty always (P02): in all cases
#guard (issuerMayRequire {requested := Assurance.signatureGuaranty} == true)

-- agent authority, by agent (P03): made by an agent
#guard (issuerMayRequire {requested := Assurance.agentAuthority, byAgent := true} == true)

-- agent authority, not by agent (P03): only if by agent
#guard (issuerMayRequire {requested := Assurance.agentAuthority} == false)

-- fiduciary evidence, fiduciary (P04): fiduciary under 8107(4)/(5)
#guard (issuerMayRequire {requested := Assurance.fiduciaryEvidence, byFiduciary8107 := true} == true)

-- fiduciary evidence, not fiduciary (P04): only for fiduciary
#guard (issuerMayRequire {requested := Assurance.fiduciaryEvidence, byAgent := true} == false)

-- all fiduciaries, two (P05): more than one fiduciary
#guard (issuerMayRequire {requested := Assurance.allFiduciariesSigned, byFiduciary8107 := true, fiduciariesRequired := 2} == true)

-- all fiduciaries, one (P05): one is not more than one
#guard (issuerMayRequire {requested := Assurance.allFiduciariesSigned, byFiduciary8107 := true, fiduciariesRequired := 1} == false)

-- all fiduciaries, none (P05): no fiduciary
#guard (issuerMayRequire {requested := Assurance.allFiduciariesSigned, fiduciariesRequired := 0} == false)

-- other appropriate, other person (P06): person not covered elsewhere
#guard (issuerMayRequire {requested := Assurance.otherAppropriate, byOtherPerson := true} == true)

-- other appropriate, not other person (P06): only for uncovered person
#guard (issuerMayRequire {requested := Assurance.otherAppropriate} == false)

-- beyond, reasonable (P07): reasonable assurance beyond the section
#guard (issuerMayRequire {requested := Assurance.beyondSection, beyondIsReasonable := true} == true)

-- beyond, unreasonable (P07): must be reasonable
#guard (issuerMayRequire {requested := Assurance.beyondSection} == false)

-- court cert 60 days old (P11): dated within 60 days
#guard (evidenceIsAppropriate {courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 60} == true)

-- court cert 59 days old (P11): within 60 days
#guard (evidenceIsAppropriate {courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 59} == true)

-- court cert 61 days old (P11): older than 60 days
#guard (evidenceIsAppropriate {courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 61} == false)

-- court cert same day (P11): within 60 days
#guard (evidenceIsAppropriate {courtAppointed := true, certificateFromCourt := true, certificateAgeDays := 0} == true)

-- court-appointed, no court cert (P11 P12): court-appointed needs court certificate; (B) is for other cases
#guard (evidenceIsAppropriate {courtAppointed := true, hasAppointmentDocOrCertificate := true, hasOtherReasonableEvidence := true} == false)

-- other fiduciary, document (P12): copy of appointment document
#guard (evidenceIsAppropriate {hasAppointmentDocOrCertificate := true} == true)

-- other fiduciary, other evidence (P12): absent document, other reasonable evidence
#guard (evidenceIsAppropriate {hasOtherReasonableEvidence := true} == true)

-- other fiduciary, nothing (P12): no evidence
#guard (evidenceIsAppropriate {} == false)

end CaliforniaLaw.COM.S8402

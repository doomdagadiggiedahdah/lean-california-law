/-!
# Commercial Code § 5110

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) If its presentation is honored, the beneficiary warrants:

**P02** (1) to the issuer, any other person to whom presentation is made, and the applicant that there is no fraud or forgery of the kind described in subdivision (a) of Section 5109; and

**P03** (2) to the applicant that the drawing does not violate any agreement between the applicant and beneficiary or any other agreement intended by them to be augmented by the letter of credit.

**P04** (b) The warranties in subdivision (a) are in addition to warranties arising under Division 3 (commencing with Section 3101), Division 4 (commencing with Section 4101), Division 7 (commencing with Section 7101), and Division 8 (commencing with Section 8101) because of the presentation or transfer of documents covered by any of those divisions.
-/

namespace CaliforniaLaw.COM.S5110

/-- Who is asserting a warranty claim against the beneficiary. -/
inductive Claimant where
  /-- The issuer (P02). -/
  | issuer
  /-- Another person to whom the presentation is made (P02). -/
  | otherPresentee
  /-- The applicant (P02, P03). -/
  | applicant
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a honored presentation under a letter of credit. -/
structure Case where
  /-- P01: the beneficiary's presentation was honored. -/
  presentationHonored : Bool := true
  /-- Who claims the warranty was breached. -/
  claimant : Claimant := Claimant.applicant
  /-- P02: there is fraud or forgery of the kind in Section 5109(a) (a required document forged or materially fraudulent, or honor would facilitate material fraud by the beneficiary). -/
  fraudOrForgeryOf5109aKind : Bool := false
  /-- P03: the drawing violates an agreement between applicant and beneficiary, or another agreement intended by them to be augmented by the letter of credit. -/
  drawingViolatesAgreement : Bool := false
  deriving DecidableEq, Repr

/-- True if the beneficiary's warranty of no fraud/forgery (P02) is breached as to this claimant: presentation honored, such fraud exists, and the claimant is the issuer, another presentee, or the applicant. -/
-- "If its presentation is honored, the beneficiary warrants: (1) to the issuer, any other person to
-- whom presentation is made, and the applicant that there is no fraud or forgery of the kind
-- described in subdivision (a) of Section 5109"
def fraudWarrantyBreached (c : Case) : Bool :=
  c.presentationHonored && c.fraudOrForgeryOf5109aKind
    && (c.claimant == Claimant.issuer || c.claimant == Claimant.otherPresentee
        || c.claimant == Claimant.applicant)

/-- True if the beneficiary's warranty that the drawing does not violate an agreement (P03) is breached as to this claimant: presentation honored, drawing violates agreement, and the claimant is the applicant. Does NOT cover warranties under other Divisions (P04). -/
-- "(2) to the applicant that the drawing does not violate any agreement between the applicant and
-- beneficiary or any other agreement intended by them to be augmented by the letter of credit."
def agreementWarrantyBreached (c : Case) : Bool :=
  c.presentationHonored && c.drawingViolatesAgreement && c.claimant == Claimant.applicant

#guard fraudWarrantyBreached { fraudOrForgeryOf5109aKind := true, claimant := Claimant.issuer } = true
#guard fraudWarrantyBreached { fraudOrForgeryOf5109aKind := true, claimant := Claimant.otherPresentee } = true
#guard fraudWarrantyBreached { fraudOrForgeryOf5109aKind := true, claimant := Claimant.applicant } = true
#guard fraudWarrantyBreached { fraudOrForgeryOf5109aKind := true, claimant := Claimant.other } = false
#guard fraudWarrantyBreached { fraudOrForgeryOf5109aKind := true, presentationHonored := false } = false
#guard fraudWarrantyBreached {} = false
#guard agreementWarrantyBreached { drawingViolatesAgreement := true } = true
#guard agreementWarrantyBreached { drawingViolatesAgreement := true, claimant := Claimant.issuer } = false
#guard agreementWarrantyBreached { drawingViolatesAgreement := true, presentationHonored := false } = false
#guard agreementWarrantyBreached {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fraud, issuer (P01 P02): warranty to the issuer
#guard (fraudWarrantyBreached {claimant := Claimant.issuer, fraudOrForgeryOf5109aKind := true} == true)

-- fraud, other presentee (P01 P02): warranty to any other person to whom presentation is made
#guard (fraudWarrantyBreached {claimant := Claimant.otherPresentee, fraudOrForgeryOf5109aKind := true} == true)

-- fraud, applicant (P01 P02): warranty to the applicant
#guard (fraudWarrantyBreached {claimant := Claimant.applicant, fraudOrForgeryOf5109aKind := true} == true)

-- fraud, other claimant (P02): not among the warrantees
#guard (fraudWarrantyBreached {claimant := Claimant.other, fraudOrForgeryOf5109aKind := true} == false)

-- fraud, not honored (P01): warranty arises only if presentation honored
#guard (fraudWarrantyBreached {presentationHonored := false, claimant := Claimant.issuer, fraudOrForgeryOf5109aKind := true} == false)

-- no fraud, issuer (P02): no fraud or forgery
#guard (fraudWarrantyBreached {claimant := Claimant.issuer} == false)

-- agreement violated, applicant (P01 P03): (a)(2) warranty runs to applicant
#guard (agreementWarrantyBreached {claimant := Claimant.applicant, drawingViolatesAgreement := true} == true)

-- agreement violated, issuer (P03): (a)(2) warranty only to applicant
#guard (agreementWarrantyBreached {claimant := Claimant.issuer, drawingViolatesAgreement := true} == false)

-- agreement violated, other presentee (P03): (a)(2) warranty only to applicant
#guard (agreementWarrantyBreached {claimant := Claimant.otherPresentee, drawingViolatesAgreement := true} == false)

-- agreement violated, other (P03): (a)(2) warranty only to applicant
#guard (agreementWarrantyBreached {claimant := Claimant.other, drawingViolatesAgreement := true} == false)

-- agreement violated, not honored (P01 P03): only if honored
#guard (agreementWarrantyBreached {presentationHonored := false, claimant := Claimant.applicant, drawingViolatesAgreement := true} == false)

-- no agreement violation but fraud, applicant (P02 P03): fraud does not breach the (a)(2) warranty
#guard (agreementWarrantyBreached {claimant := Claimant.applicant, fraudOrForgeryOf5109aKind := true} == false)

-- agreement violation only, fraud warranty (P02 P03): agreement violation does not breach the (a)(1) warranty
#guard (fraudWarrantyBreached {claimant := Claimant.applicant, drawingViolatesAgreement := true} == false)

-- both, applicant, fraud warranty (P02 P03): both warranties breached
#guard (fraudWarrantyBreached {claimant := Claimant.applicant, fraudOrForgeryOf5109aKind := true, drawingViolatesAgreement := true} == true)

-- both, applicant, agreement warranty (P02 P03): both warranties breached
#guard (agreementWarrantyBreached {claimant := Claimant.applicant, fraudOrForgeryOf5109aKind := true, drawingViolatesAgreement := true} == true)

end CaliforniaLaw.COM.S5110

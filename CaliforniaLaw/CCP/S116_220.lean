/-!
# Code of Civil Procedure § 116.220

Status: **passed**

## The law

Stats. 2023, Ch. 861, Sec. 5 (SB 71, 2023-24 session). In force from 2024-01-01.

**P01** (a) The small claims court has jurisdiction in the following actions:

**P02** (1) Except as provided in subdivisions (c), (e), and (f), for recovery of money, if the amount of the demand does not exceed six thousand two hundred fifty dollars ($6,250).

**P03** (2) Except as provided in subdivisions (c), (e), and (f), to enforce payment of delinquent unsecured personal property taxes in an amount not to exceed
six thousand two hundred fifty dollars ($6,250), if the legality of the tax is not contested by the defendant.

**P04** (3) To issue the writ of possession authorized by Sections 1861.5 and 1861.10 of the Civil Code if the amount of the demand does not exceed six thousand two hundred fifty dollars ($6,250).

**P05** (4) To confirm, correct, or vacate a fee arbitration award not exceeding
six thousand two hundred fifty dollars ($6,250) between an attorney and client that is binding or has become binding, or to conduct a hearing de novo between an attorney and client after nonbinding arbitration of a fee dispute involving no more than six thousand two hundred fifty dollars ($6,250) in controversy, pursuant to Article 13 (commencing with Section 6200) of Chapter 4 of Division 3 of the Business and Professions Code.

**P06** (5) For an injunction or other equitable relief only when a statute expressly authorizes a small claims court to award that relief.

**P07** (b) In any action seeking relief authorized by
paragraphs (1) to (4), inclusive, of subdivision (a), the court may grant equitable relief in the form of rescission, restitution, reformation, and specific performance, in lieu of, or in addition to, money damages.

**P08** The court may issue a conditional judgment.

**P09** The court shall retain jurisdiction until full payment and performance of any judgment or order.

**P10** (c) Notwithstanding subdivision (a), the small claims court has jurisdiction over a defendant guarantor as follows:

**P11** (1) For any action brought by a natural person against the Registrar of the Contractors State License Board as the defendant guarantor, the small claims jurisdictional limit stated in Section 116.221 shall
apply.

**P12** (2) For any action against a defendant guarantor that does not charge a fee for its guarantor or surety services, if the amount of the demand does not exceed three thousand one hundred twenty-five dollars ($3,125).

**P13** (3) For any action brought by a natural person against a defendant guarantor that charges a fee for its guarantor or surety services, if the amount of the demand does not exceed
eight thousand one hundred twenty-five dollars ($8,125).

**P14** (4) For any action brought by an entity other than a natural person against a defendant guarantor that charges a fee for its guarantor or surety services or against the Registrar of the Contractors State License Board as the defendant guarantor, if the amount of the demand does not exceed five thousand dollars ($5,000).

**P15** (d) In any case in which the lack of
jurisdiction is due solely to an excess in the amount of the demand, the excess may be waived, but any waiver is not operative until judgment.

**P16** (e) Notwithstanding subdivision (a), in any action filed by a plaintiff incarcerated in a Department of Corrections and Rehabilitation facility, the small claims court has jurisdiction over a defendant only if the plaintiff has alleged in the complaint that the plaintiff has exhausted the plaintiff’s administrative remedies against that department, including compliance with Sections 905.2 and 905.4 of the Government Code.

**P17** The final administrative adjudication or determination of the plaintiff’s administrative claim by the department may be attached to the complaint at the time of filing in lieu of that allegation.

**P18** (f) In any action governed by subdivision (e), if the plaintiff fails to provide proof of compliance with the requirements of
subdivision (e) at the time of trial, the judicial officer shall, at the plaintiff’s discretion, either dismiss the action or continue the action to give the plaintiff an opportunity to provide that proof.

**P19** (g) For purposes of this section, “department” includes an employee of a department against whom a claim has been filed under this chapter arising out of an employee’s duties as an employee of that department.
-/

/-!
## Choices made where the text is open

- Subdivision (e) speaks of exhaustion "against that department" and (g) extends "department" to its employees, but the list of facts has no fact saying the defendant is the department or an employee. this rule applies (e) to every incarcerated plaintiff. Please add such a fact to the header or confirm.
- Waiver of excess (d): "not operative until judgment" is read as: the excess is ignored only once judgment has been entered (judgmentEntered true). A court may read it differently.
- Equitable relief (a)(5): no amount limit is applied, and the guarantor limits of (c) are not applied to it. Please confirm.
- The guarantor limits in (c) are applied to every amount-based action type (money, tax, writ, fee arbitration) against such a defendant, because (c) says "notwithstanding subdivision (a)".
- Guarantor no-fee limit (c)(2) is applied whether the plaintiff is a natural person or an entity ("any action").
- A guarantor with a fee sued by a natural person has limit $8,125 even though the ordinary limit is $6,250; taken as written.
- (f) says the judicial officer dismisses or continues at the plaintiff's discretion; this is a trial procedure and is not modelled.
- Subdivision (b) (forms of equitable relief) is not modelled; it is not about jurisdiction.
- Excess waived but judgment not yet entered: whether the court has jurisdiction before the waiver becomes operative is not settled by "not operative until judgment".
- maxDemandCents for an equitable-relief action (P06): the section states no amount limit for it.
- Guarantor defendants in actions other than money recovery (tax, writ of possession, fee arbitration): whether the (c) guarantor limits or the (a) limits govern.
- Natural-person plaintiff against the Registrar when the 116.221 limit is below the general $6,250 limit or for non-money actions.
-/

/-!
## Points a checker marked as unclear or missing

- P16 says jurisdiction 'over a defendant' only if exhaustion against 'that department' is alleged; the model applies the requirement to every incarcerated plaintiff regardless of who the defendant is. Fair given no fact identifies the defendant as the department/its employee (P19).
- P15 'waiver is not operative until judgment' – the model grants jurisdiction on waived excess only once judgment is entered. A reading that the court may proceed pre-judgment on a waiver is also possible.
- P12 vs P14 – if the Registrar charges no fee, an entity's action against it could fall under both (c)(2) $3,125 and (c)(4) $5,000; the model uses $5,000 for entity v. Registrar.
- P11 the Section 116.221 limit is not in this file; the model takes it as the input limit116221Cents, defaulting to 0, so a natural-person v. Registrar case with default facts has no jurisdiction for any nonzero demand.
- P18 dismissal/continuance at plaintiff's discretion when proof of compliance is lacking at trial is not modeled (outside the jurisdiction Bool). P05 binding vs nonbinding fee arbitration distinction not modeled but both share the same $6,250 cap.
-/

namespace CaliforniaLaw.CCP.S116_220

/-- Kind of action brought in small claims court (P02-P06). -/
inductive ActionKind where
  /-- Recovery of money (P02). -/
  | moneyRecovery
  /-- Enforce payment of delinquent unsecured personal property taxes (P03). -/
  | personalPropertyTax
  /-- Writ of possession under Civil Code 1861.5 and 1861.10 (P04). -/
  | writOfPossession
  /-- Confirm, correct, vacate, or hold de novo hearing on attorney-client fee arbitration award (P05). -/
  | feeArbitration
  /-- Injunction or other equitable relief (P06). -/
  | equitableRelief
  deriving DecidableEq, Repr

/-- Type of defendant (P10-P14). -/
inductive DefendantKind where
  /-- Not a guarantor or surety. -/
  | ordinary
  /-- Guarantor that does not charge a fee for guarantor/surety services (P12). -/
  | guarantorNoFee
  /-- Guarantor that charges a fee for guarantor/surety services (P13, P14). -/
  | guarantorWithFee
  /-- Registrar of the Contractors State License Board as defendant guarantor (P11, P14). -/
  | registrar
  deriving DecidableEq, Repr

/-- Facts about a small claims action. -/
structure Case where
  /-- The kind of action (P02-P06). -/
  action : ActionKind := .moneyRecovery
  /-- Kind of defendant (P10-P14). -/
  defendant : DefendantKind := .ordinary
  /-- Amount of the demand (or fee award / tax) in cents (P02-P05). -/
  demandCents : Nat := 0
  /-- Plaintiff is a natural person (not an entity) (P11, P13, P14). -/
  plaintiffIsNaturalPerson : Bool := true
  /-- The small claims limit in cents stated in Section 116.221, a different section, used for natural-person actions against the Registrar (P11). -/
  limit116221Cents : Nat := 0
  /-- A statute expressly authorizes small claims court to award the injunction or equitable relief sought (P06). -/
  statuteAuthorizesEquitableRelief : Bool := false
  /-- For a tax action: defendant contests the legality of the tax (P03). -/
  taxLegalityContested : Bool := false
  /-- The excess over the limit has been waived (P15). Waiver is not operative until judgment. -/
  excessWaived : Bool := false
  /-- Judgment has been entered (relevant to whether a waiver is operative) (P15). -/
  judgmentEntered : Bool := false
  /-- Plaintiff is incarcerated in a Department of Corrections and Rehabilitation facility (P16). -/
  plaintiffIncarcerated : Bool := false
  /-- Plaintiff alleged exhaustion of administrative remedies in the complaint, or attached the department's final administrative determination (P16, P17). -/
  exhaustionAllegedOrAttached : Bool := false
  deriving DecidableEq, Repr

/- Helper: the amount limit in cents by defendant kind.
"(c) Notwithstanding subdivision (a), the small claims court has jurisdiction over a defendant
guarantor as follows: (1) For any action brought by a natural person against the Registrar of the
Contractors State License Board as the defendant guarantor, the small claims jurisdictional limit
stated in Section 116.221 shall apply. (2) For any action against a defendant guarantor that does not
charge a fee ... if the amount of the demand does not exceed ... ($3,125). (3) For any action brought
by a natural person against a defendant guarantor that charges a fee ... ($8,125). (4) For any action
brought by an entity other than a natural person against a defendant guarantor that charges a fee ...
or against the Registrar ... ($5,000)."
"(a)(1) ... if the amount of the demand does not exceed six thousand two hundred fifty dollars ($6,250)."
Reading: (c) limits are applied to every amount-based action type against such a defendant. -/
def limitCents (c : Case) : Nat :=
  match c.defendant with
  | .registrar => if c.plaintiffIsNaturalPerson then c.limit116221Cents else 500000
  | .guarantorNoFee => 312500
  | .guarantorWithFee => if c.plaintiffIsNaturalPerson then 812500 else 500000
  | .ordinary => 625000

/-- Whether the small claims court has jurisdiction over this action under this section, taking into account amount limits, guarantor limits, incarcerated-plaintiff rule and waiver of excess.
Does NOT cover venue, proof at trial, or relief available. -/
/- "(a) The small claims court has jurisdiction in the following actions: (1) ... recovery of money, if
the amount of the demand does not exceed ... ($6,250). (2) ... delinquent unsecured personal property
taxes ... if the legality of the tax is not contested by the defendant. (3) ... writ of possession ...
(4) ... fee arbitration award ... (5) For an injunction or other equitable relief only when a statute
expressly authorizes a small claims court to award that relief."
"(d) In any case in which the lack of jurisdiction is due solely to an excess in the amount of the
demand, the excess may be waived, but any waiver is not operative until judgment."
"(e) ... in any action filed by a plaintiff incarcerated in a Department of Corrections and
Rehabilitation facility, the small claims court has jurisdiction over a defendant only if the plaintiff
has alleged in the complaint that the plaintiff has exhausted the plaintiff's administrative remedies
... The final administrative adjudication ... may be attached to the complaint ... in lieu of that
allegation."
Readings: waiver counts only once judgment has been entered; (e) is applied to every incarcerated
plaintiff because the header has no fact on whether the defendant is the department; equitable relief
has no amount limit. -/
def hasJurisdiction (c : Case) : Bool :=
  let incarcOk := !c.plaintiffIncarcerated || c.exhaustionAllegedOrAttached
  let amountOk := decide (c.demandCents ≤ limitCents c) || (c.excessWaived && c.judgmentEntered)
  match c.action with
  | .moneyRecovery => amountOk && incarcOk
  | .personalPropertyTax => amountOk && !c.taxLegalityContested && incarcOk
  | .writOfPossession => amountOk && incarcOk
  | .feeArbitration => amountOk && incarcOk
  | .equitableRelief => c.statuteAuthorizesEquitableRelief && incarcOk

/-- The maximum demand in cents allowed for the action absent waiver (for Registrar actions by natural persons, the Section 116.221 limit given in the case).
Does NOT cover waiver of excess or the incarcerated-plaintiff rule. -/
/- See limitCents above. For equitable relief no amount limit applies; the returned value is then
unused by hasJurisdiction. -/
def maxDemandCents (c : Case) : Nat := limitCents c

#guard hasJurisdiction {}
#guard hasJurisdiction { demandCents := 625000 }
#guard !hasJurisdiction { demandCents := 625001 }
#guard hasJurisdiction { demandCents := 624999 }
#guard hasJurisdiction { demandCents := 625001, excessWaived := true, judgmentEntered := true }
#guard !hasJurisdiction { demandCents := 625001, excessWaived := true }
#guard hasJurisdiction { defendant := .guarantorNoFee, demandCents := 312500 }
#guard !hasJurisdiction { defendant := .guarantorNoFee, demandCents := 312501 }
#guard hasJurisdiction { defendant := .guarantorWithFee, demandCents := 812500 }
#guard !hasJurisdiction { defendant := .guarantorWithFee, demandCents := 812501 }
#guard hasJurisdiction { defendant := .guarantorWithFee, plaintiffIsNaturalPerson := false, demandCents := 500000 }
#guard !hasJurisdiction { defendant := .guarantorWithFee, plaintiffIsNaturalPerson := false, demandCents := 500001 }
#guard hasJurisdiction { defendant := .registrar, limit116221Cents := 1000000, demandCents := 1000000 }
#guard !hasJurisdiction { defendant := .registrar, limit116221Cents := 1000000, demandCents := 1000001 }
#guard !hasJurisdiction { defendant := .registrar, plaintiffIsNaturalPerson := false, demandCents := 500001 }
#guard !hasJurisdiction { action := .personalPropertyTax, taxLegalityContested := true }
#guard hasJurisdiction { action := .personalPropertyTax, demandCents := 625000 }
#guard !hasJurisdiction { action := .equitableRelief }
#guard hasJurisdiction { action := .equitableRelief, statuteAuthorizesEquitableRelief := true }
#guard !hasJurisdiction { plaintiffIncarcerated := true }
#guard hasJurisdiction { plaintiffIncarcerated := true, exhaustionAllegedOrAttached := true }
#guard maxDemandCents {} == 625000
#guard maxDemandCents { defendant := .guarantorNoFee } == 312500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- money at $6,250 (P01 P02): does not exceed $6,250
#guard (hasJurisdiction {demandCents := 625000} == true)

-- money at $6,249.99 (P02): under limit
#guard (hasJurisdiction {demandCents := 624999} == true)

-- money at $6,250.01 (P02): exceeds $6,250, no waiver
#guard (hasJurisdiction {demandCents := 625001} == false)

-- max for ordinary money action (P02): $6,250
#guard (maxDemandCents {} == 625000)

-- tax not contested at limit (P03): tax up to $6,250, legality not contested
#guard (hasJurisdiction {action := .personalPropertyTax, demandCents := 625000} == true)

-- tax legality contested (P03): only if legality not contested
#guard (hasJurisdiction {action := .personalPropertyTax, demandCents := 100000, taxLegalityContested := true} == false)

-- writ of possession over limit (P04): demand exceeds $6,250
#guard (hasJurisdiction {action := .writOfPossession, demandCents := 625001} == false)

-- fee arbitration at limit (P05): award not exceeding $6,250
#guard (hasJurisdiction {action := .feeArbitration, demandCents := 625000} == true)

-- equitable relief authorized by statute (P06): only when a statute expressly authorizes
#guard (hasJurisdiction {action := .equitableRelief, statuteAuthorizesEquitableRelief := true} == true)

-- equitable relief not authorized (P06): no statute authorizes
#guard (hasJurisdiction {action := .equitableRelief, statuteAuthorizesEquitableRelief := false} == false)

-- no-fee guarantor at $3,125 (P10 P12): does not exceed $3,125
#guard (hasJurisdiction {defendant := .guarantorNoFee, demandCents := 312500} == true)

-- no-fee guarantor at $3,125.01 (P10 P12): exceeds $3,125
#guard (hasJurisdiction {defendant := .guarantorNoFee, demandCents := 312501} == false)

-- fee guarantor, natural person, $8,125 (P10 P13): natural person against fee guarantor up to $8,125, notwithstanding (a)
#guard (hasJurisdiction {defendant := .guarantorWithFee, demandCents := 812500} == true)

-- fee guarantor, natural person, $8,125.01 (P13): exceeds $8,125
#guard (hasJurisdiction {defendant := .guarantorWithFee, demandCents := 812501} == false)

-- fee guarantor, entity, $5,000 (P14): entity limit $5,000
#guard (hasJurisdiction {defendant := .guarantorWithFee, plaintiffIsNaturalPerson := false, demandCents := 500000} == true)

-- fee guarantor, entity, $5,000.01 (P14): exceeds $5,000
#guard (hasJurisdiction {defendant := .guarantorWithFee, plaintiffIsNaturalPerson := false, demandCents := 500001} == false)

-- registrar, natural person, at 116.221 limit and one over (P11): Section 116.221 limit applies
#guard (hasJurisdiction {defendant := .registrar, limit116221Cents := 1250000, demandCents := 1250000} == true && hasJurisdiction {defendant := .registrar, limit116221Cents := 1250000, demandCents := 1250001} == false)

-- registrar, entity, over $5,000 (P14): entity against Registrar limited to $5,000
#guard (hasJurisdiction {defendant := .registrar, plaintiffIsNaturalPerson := false, limit116221Cents := 1250000, demandCents := 500001} == false)

-- max demands for guarantors (P11 P12 P13 P14): limits by guarantor type and plaintiff type
#guard (maxDemandCents {defendant := .registrar, limit116221Cents := 1250000} == 1250000 && maxDemandCents {defendant := .guarantorNoFee, plaintiffIsNaturalPerson := false} == 312500 && maxDemandCents {defendant := .guarantorWithFee} == 812500 && maxDemandCents {defendant := .guarantorWithFee, plaintiffIsNaturalPerson := false} == 500000 && maxDemandCents {defendant := .registrar, plaintiffIsNaturalPerson := false, limit116221Cents := 1250000} == 500000)

-- excess waived and judgment entered (P02 P15): lack of jurisdiction solely due to excess, waiver operative at judgment
#guard (hasJurisdiction {demandCents := 700000, excessWaived := true, judgmentEntered := true} == true)

-- incarcerated, no exhaustion alleged (P16): jurisdiction only if exhaustion alleged
#guard (hasJurisdiction {plaintiffIncarcerated := true, demandCents := 100000} == false)

-- incarcerated, exhaustion alleged or attached (P16 P17): allegation or attached determination satisfies (e)
#guard (hasJurisdiction {plaintiffIncarcerated := true, exhaustionAllegedOrAttached := true, demandCents := 100000} == true)

-- incarcerated without exhaustion, excess waived (P15 P16): lack of jurisdiction not solely due to excess
#guard (hasJurisdiction {plaintiffIncarcerated := true, demandCents := 700000, excessWaived := true, judgmentEntered := true} == false)

end CaliforniaLaw.CCP.S116_220

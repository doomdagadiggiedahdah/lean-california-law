/-!
# Code of Civil Procedure § 1179

Status: **passed**

## The law

Stats. 2002, Ch. 301, Sec. 4 (SB 1403, 2001-02 session). In force from 2003-01-01.

**P01** The court may relieve a tenant against a forfeiture of a lease or rental agreement, whether written or oral, and whether or not the tenancy has terminated, and restore him or her to his or her former estate or tenancy, in case of hardship, as provided in Section 1174.

**P02** The court has the discretion to relieve any person against forfeiture on its own motion.

**P03** An application for relief against forfeiture may be made at any time prior to restoration of the premises to the landlord.

**P04** The application may be made by a tenant or
subtenant, or a mortgagee of the term, or any person interested in the continuance of the term.

**P05** It must be made upon petition, setting forth the facts upon which the relief is sought, and be verified by the applicant.

**P06** Notice of the application, with a copy of the petition, must be served at least five days prior to the hearing on the plaintiff in the judgment, who may appear and contest the application.

**P07** Alternatively, a person appearing without an attorney may make the application orally, if the plaintiff either is present and has an opportunity to contest the application, or has been given ex parte notice of the hearing and the purpose of the oral application.

**P08** In no case shall the application or motion be granted except on condition that full payment of rent due, or full performance of conditions or covenants stipulated, so far as the same is practicable, be made.
-/

/-!
## Choices made where the text is open

- Own-motion relief (P02): I required hardship and the payment/performance condition, but did not require a petition, notice, or "before restoration" (P03 speaks of applications only). Please confirm.
- Does the hardship requirement in P01 ("as provided in Section 1174") apply to every applicant? I applied it to all.
- P04 lists "tenant or subtenant, mortgagee, any person interested"; the header's `other` is treated as no standing.
- P06 notice is "at least five days"; I treated 5 as enough. Whether days are counted calendar or court days is not stated.
- The oral route (P07) is allowed only "a person appearing without an attorney"; I did not also require the written petition then.
- P08 condition "so far as the same is practicable" leaves practicability to the court; I treat the header's conditionedOnPaymentOrPerformance fact as that decision.
- Court acting on its own motion without hardship shown: P02 grants own-motion discretion separately from P01's "in case of hardship".
- Court acting on its own motion after the premises are restored: P03's timing limit speaks only of an "application".
- Oral application by someone without an attorney who also filed a verified petition with too little notice: which route governs is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P02 gives the court discretion to relieve 'any person' on its own motion and does not mention hardship. The code still requires hardship (taken from P01's 'in case of hardship, as provided in Section 1174') for own-motion relief. Reading P02 as a variant of the P01 power is fair.
- The code does not apply the P03 timing limit (before restoration to the landlord) to the court's own motion, because P03 speaks only of an 'application'. That is a fair reading.
-/

namespace CaliforniaLaw.CCP.S1179

/-- Who is applying for relief. -/
inductive Applicant where
  /-- Tenant or subtenant. P04 -/
  | tenantOrSubtenant
  /-- Mortgagee of the term. P04 -/
  | mortgagee
  /-- Any other person interested in the continuance of the term. P04 -/
  | otherInterested
  /-- No application; the court acts on its own motion. P02 -/
  | courtOwnMotion
  /-- Some other person with no interest in the term. P04 -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a request for relief against forfeiture of a lease (CCP 1179). -/
structure Case where
  /-- Who is seeking relief. P02, P04 -/
  applicant : Applicant := Applicant.tenantOrSubtenant
  /-- The premises have already been restored to the landlord. P03 -/
  premisesRestored : Bool := false
  /-- Hardship is shown, as provided in Section 1174. P01 -/
  hardship : Bool := false
  /-- Made by written petition setting forth the facts and verified by the applicant. P05 -/
  verifiedPetition : Bool := false
  /-- Days before the hearing that notice with a copy of the petition was served on the plaintiff in the judgment. P06 -/
  noticeDaysBeforeHearing : Nat := 0
  /-- The applicant appears without an attorney and applies orally. P07 -/
  oralWithoutAttorney : Bool := false
  /-- For an oral application: the plaintiff is present with an opportunity to contest, or was given ex parte notice of the hearing and purpose. P07 -/
  plaintiffPresentOrExParteNotice : Bool := false
  /-- Full payment of rent due, or full performance of stipulated conditions or covenants so far as practicable, is made a condition of relief. P08 -/
  conditionedOnPaymentOrPerformance : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the application is in proper form. P05, P06: verified petition and notice at least five days before the hearing. P07: alternatively, an oral application by a person without an attorney, with the plaintiff present or given ex parte notice. -/
def properApplication (c : Case) : Bool :=
  (c.verifiedPetition && decide (c.noticeDaysBeforeHearing ≥ 5)) ||
  (c.oralWithoutAttorney && c.plaintiffPresentOrExParteNotice)

/-- True if relief against forfeiture is procedurally and legally available to be granted (the court still has discretion whether to grant it). It does NOT say the court will grant it. -/
/- P01: "The court may relieve a tenant against a forfeiture ... in case of hardship, as provided in Section 1174."
   P02: "The court has the discretion to relieve any person against forfeiture on its own motion."
   P03: "An application ... may be made at any time prior to restoration of the premises to the landlord."
   P04: "The application may be made by a tenant or subtenant, or a mortgagee of the term, or any person interested in the continuance of the term."
   P05-P07: petition, notice, or oral alternative.
   P08: "In no case shall the application or motion be granted except on condition that full payment of rent due, or full performance of conditions or covenants stipulated, so far as the same is practicable, be made." -/
def reliefMayBeGranted (c : Case) : Bool :=
  c.hardship && c.conditionedOnPaymentOrPerformance &&
    (match c.applicant with
     | Applicant.courtOwnMotion => true
     | Applicant.other => false
     | _ => !c.premisesRestored && properApplication c)

#guard reliefMayBeGranted { hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 5 } == true
#guard reliefMayBeGranted { hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 4 } == false
#guard reliefMayBeGranted { hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 6 } == true
#guard reliefMayBeGranted { hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, premisesRestored := true } == false
#guard reliefMayBeGranted { hardship := true, conditionedOnPaymentOrPerformance := true, oralWithoutAttorney := true, plaintiffPresentOrExParteNotice := true } == true
#guard reliefMayBeGranted { hardship := true, conditionedOnPaymentOrPerformance := true, oralWithoutAttorney := true } == false
#guard reliefMayBeGranted { hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5 } == false
#guard reliefMayBeGranted { conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 5 } == false
#guard reliefMayBeGranted { applicant := Applicant.other, hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 9 } == false
#guard reliefMayBeGranted { applicant := Applicant.courtOwnMotion, hardship := true, conditionedOnPaymentOrPerformance := true } == true
#guard reliefMayBeGranted { applicant := Applicant.mortgagee, hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 5 } == true
#guard reliefMayBeGranted { applicant := Applicant.otherInterested, hardship := true, conditionedOnPaymentOrPerformance := true, verifiedPetition := true, noticeDaysBeforeHearing := 5 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tenant, verified petition, notice 5 days (P01 P03 P04 P05 P06 P08): all requirements met; exactly at the five-day minimum
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == true)

-- notice 4 days (P06): needs at least five days' notice
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 4, conditionedOnPaymentOrPerformance := true} == false)

-- notice 6 days (P06): more than five days
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 6, conditionedOnPaymentOrPerformance := true} == true)

-- notice 0 days (P06): no notice, not oral route
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 0, conditionedOnPaymentOrPerformance := true} == false)

-- petition not verified (P05): must be made on verified petition (or oral alternative)
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, verifiedPetition := false, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == false)

-- no hardship (P01): relief is in case of hardship
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := false, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == false)

-- premises already restored (P03): application only before restoration to landlord
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, premisesRestored := true, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == false)

-- not conditioned on payment (P08): in no case granted without that condition
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := false} == false)

-- mortgagee (P04): mortgagee of the term may apply
#guard (reliefMayBeGranted {applicant := .mortgagee, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == true)

-- other interested person (P04): any person interested in continuance may apply
#guard (reliefMayBeGranted {applicant := .otherInterested, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == true)

-- uninterested person (P04): not among those who may apply
#guard (reliefMayBeGranted {applicant := .other, hardship := true, verifiedPetition := true, noticeDaysBeforeHearing := 5, conditionedOnPaymentOrPerformance := true} == false)

-- oral, plaintiff present or notified (P07): oral alternative needs no petition or five-day notice
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, oralWithoutAttorney := true, plaintiffPresentOrExParteNotice := true, conditionedOnPaymentOrPerformance := true} == true)

-- oral, plaintiff neither present nor notified (P07): oral route condition unmet and no petition
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, oralWithoutAttorney := true, plaintiffPresentOrExParteNotice := false, conditionedOnPaymentOrPerformance := true} == false)

-- oral, not conditioned (P07 P08): payment condition applies in every case
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, hardship := true, oralWithoutAttorney := true, plaintiffPresentOrExParteNotice := true, conditionedOnPaymentOrPerformance := false} == false)

-- oral, premises restored (P03 P07): too late to apply
#guard (reliefMayBeGranted {applicant := .tenantOrSubtenant, premisesRestored := true, hardship := true, oralWithoutAttorney := true, plaintiffPresentOrExParteNotice := true, conditionedOnPaymentOrPerformance := true} == false)

-- court own motion, no petition (P02 P08): court may relieve on its own motion; no application procedure needed
#guard (reliefMayBeGranted {applicant := .courtOwnMotion, hardship := true, conditionedOnPaymentOrPerformance := true} == true)

-- court own motion, not conditioned (P02 P08): 'application or motion' never granted without the condition
#guard (reliefMayBeGranted {applicant := .courtOwnMotion, hardship := true, conditionedOnPaymentOrPerformance := false} == false)

-- mortgagee oral (P04 P07): eligible applicant using the oral route
#guard (reliefMayBeGranted {applicant := .mortgagee, hardship := true, oralWithoutAttorney := true, plaintiffPresentOrExParteNotice := true, conditionedOnPaymentOrPerformance := true} == true)

end CaliforniaLaw.CCP.S1179

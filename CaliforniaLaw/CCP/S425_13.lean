/-!
# Code of Civil Procedure § 425.13

Status: **passed**

## The law

Stats. 1988, Ch. 1205, Sec. 1. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) In any action for damages arising out of the professional negligence of a health care provider, no claim for punitive damages shall be included in a complaint or other pleading unless the court enters an order allowing an amended pleading that includes a claim for punitive damages to be filed.

**P02** The court may allow the filing of an amended pleading claiming punitive damages on a motion by the party seeking the amended pleading and on the basis of the supporting and opposing affidavits presented that the plaintiff has established that there is a substantial probability that the plaintiff will prevail on the claim pursuant to
Section 3294 of the Civil Code.

**P03** The court shall not grant a motion allowing the filing of an amended pleading that includes a claim for punitive damages if the motion for such an order is not filed within two years after the complaint or initial pleading is filed or not less than nine months before the date the matter is first set for trial, whichever is earlier.

**P04** (b) For the purposes of this section, “health care provider” means any person licensed or certified pursuant to Division 2 (commencing with Section 500) of the Business and Professions Code, or licensed pursuant to the Osteopathic Initiative Act, or the Chiropractic Initiative Act, or licensed pursuant to Chapter 2.5 (commencing with Section 1440) of Division 2 of the Health and Safety Code; and any clinic, health dispensary, or health facility, licensed pursuant to Division 2 (commencing with Section 1200) of the Health and Safety Code. “Health care provider” includes the legal
representatives of a health care provider.
-/

/-!
## Choices made where the text is open

- P03: "within two years after" is read as allowing the motion up to and including the same calendar date two years later; "not less than nine months before" as allowing exactly nine months before the trial date.
- P03: when the date two years or nine months earlier does not exist (for example Feb 29, or Feb 30), I compare by year, month, day without adjusting, so the deadline acts as the end of that month. A court might choose differently.
- P03: if no trial date has been set, only the two-year limit applies.
- P03: "whichever is earlier" is read as the motion having to meet both limits.
- Covered action: I require both professionalNegligenceAction and defendantIsHealthCareProvider; the header folds legal representatives into the provider fact.
- P02: "may allow" is discretionary; courtMayGrantMotion says only whether the court is permitted to, not that it must.
- The in-force date is only known to be between 1988-01-01 and 1990-01-01; no rule depends on it.
- A motion filed exactly on the two-year anniversary of the complaint: whether "within two years after" includes the anniversary day is not settled by the words.
- Month-end dates for the nine-month and two-year limits (e.g. trial on May 31, or a complaint filed Feb 29) have no fixed rule in the section.
-/

/-!
## Points a checker marked as unclear or missing

- for end-of-month dates the code does not clamp, so 2 years after 2020-02-29 is treated as 2022-02-29. A motion on 2022-02-28 is timely and one on 2022-03-01 is not. Calendar conventions vary, but this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S425_13

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a punitive-damages pleading in a health care negligence action (CCP 425.13). -/
structure Case where
  /-- (a, P01) The action is for damages arising out of professional negligence of a health care provider. -/
  professionalNegligenceAction : Bool := false
  /-- (b, P04) Defendant is a person licensed or certified under BPC Division 2, the Osteopathic or Chiropractic Initiative Act, or HSC Chapter 2.5 of Division 2, or a clinic, health dispensary or facility licensed under HSC Division 2 (Section 1200 ff.), or the legal representative of such a provider. Folded into one fact because the section only defines it by licensure. -/
  defendantIsHealthCareProvider : Bool := false
  /-- (a, P01) The court has entered an order allowing an amended pleading with a punitive damages claim. -/
  courtOrderEntered : Bool := false
  /-- (a, P02) On affidavits, plaintiff established a substantial probability of prevailing on the Civil Code 3294 punitive claim. -/
  substantialProbabilityShown : Bool := false
  /-- (a, P03) Date the complaint or initial pleading was filed. -/
  complaintFiled : Date := {}
  /-- (a, P03) Date the motion for an amended pleading was filed. -/
  motionFiled : Date := {}
  /-- (a, P03) Date the matter is first set for trial, if set. -/
  firstTrialDate : Option Date := none
  deriving DecidableEq, Repr

-- Helper: a is on or before b (year, then month, then day).
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year && (decide (a.month < b.month)
        || (a.month == b.month && decide (a.day ≤ b.day))))

-- Helper: the date n months earlier, keeping the day number. No clamping to month length:
-- comparison is by (year, month, day), so a nonexistent day such as Feb 30 acts as end of Feb.
def monthsBefore (d : Date) (n : Nat) : Date :=
  let total := d.year * 12 + (d.month - 1)
  let t := total - n
  { year := t / 12, month := t % 12 + 1, day := d.day }

-- Helper: the motion is timely. P03: the court shall not grant "if the motion ... is not filed
-- within two years after the complaint or initial pleading is filed or not less than nine months
-- before the date the matter is first set for trial, whichever is earlier." So the motion must be
-- filed by the earlier of (complaint + 2 years) and (first trial date - 9 months): both must hold.
-- Exactly two years, or exactly nine months before, is allowed. No trial date: only the two-year limit.
def timely (c : Case) : Bool :=
  dateLe c.motionFiled { c.complaintFiled with year := c.complaintFiled.year + 2 }
    && (match c.firstTrialDate with
        | none => true
        | some t => dateLe c.motionFiled (monthsBefore t 9))

/-- Whether the court may grant the motion allowing an amended pleading with a punitive damages claim: the action is covered, the substantial-probability showing is made, and the motion is filed within two years after the initial pleading and not less than nine months before the first trial date (whichever is earlier). Does NOT cover the merits of the claim. -/
-- P02: "The court may allow the filing of an amended pleading claiming punitive damages on a
-- motion ... on the basis of the supporting and opposing affidavits ... that the plaintiff has
-- established that there is a substantial probability that the plaintiff will prevail on the claim
-- pursuant to Section 3294". P03: "shall not grant a motion ... if the motion ... is not filed
-- within two years ... or not less than nine months before ... trial, whichever is earlier."
def courtMayGrantMotion (c : Case) : Bool :=
  c.professionalNegligenceAction && c.defendantIsHealthCareProvider
    && c.substantialProbabilityShown && timely c

/-- Whether a punitive damages claim may currently be included in the pleading (covered action: only after a court order is entered; other actions are not restricted by this section). -/
-- P01: "In any action for damages arising out of the professional negligence of a health care
-- provider, no claim for punitive damages shall be included in a complaint or other pleading
-- unless the court enters an order allowing an amended pleading".
def punitiveClaimMayBeInPleading (c : Case) : Bool :=
  if c.professionalNegligenceAction && c.defendantIsHealthCareProvider then c.courtOrderEntered else true

def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

def covered : Case :=
  { professionalNegligenceAction := true, defendantIsHealthCareProvider := true,
    substantialProbabilityShown := true,
    complaintFiled := d 2020 1 15, motionFiled := d 2022 1 15 }

#guard courtMayGrantMotion covered = true
#guard courtMayGrantMotion { covered with motionFiled := d 2022 1 16 } = false
#guard courtMayGrantMotion { covered with motionFiled := d 2021 12 31 } = true
#guard courtMayGrantMotion { covered with substantialProbabilityShown := false } = false
#guard courtMayGrantMotion { covered with professionalNegligenceAction := false } = false
#guard courtMayGrantMotion { covered with defendantIsHealthCareProvider := false } = false
#guard courtMayGrantMotion { covered with motionFiled := d 2021 9 15, firstTrialDate := some (d 2022 6 15) } = true
#guard courtMayGrantMotion { covered with motionFiled := d 2021 9 16, firstTrialDate := some (d 2022 6 15) } = false
#guard courtMayGrantMotion { covered with motionFiled := d 2021 9 14, firstTrialDate := some (d 2022 6 15) } = true
#guard courtMayGrantMotion { covered with motionFiled := d 2022 1 15, firstTrialDate := some (d 2024 1 1) } = true
#guard courtMayGrantMotion { covered with motionFiled := d 2022 1 16, firstTrialDate := some (d 2024 1 1) } = false
#guard punitiveClaimMayBeInPleading covered = false
#guard punitiveClaimMayBeInPleading { covered with courtOrderEntered := true } = true
#guard punitiveClaimMayBeInPleading {} = true
#guard punitiveClaimMayBeInPleading { professionalNegligenceAction := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motion one year after complaint, no trial set (P01 P02 P03 P04): within two years, all showings made
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2021, month := 3, day := 10}} == true)

-- one day before two years (P03): within two years after complaint
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2022, month := 3, day := 9}} == true)

-- one day after two years (P03): more than two years after complaint
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2022, month := 3, day := 11}} == false)

-- exactly nine months before trial (P03): not less than nine months before trial; two-year limit 2023-06-01 is later
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2021, month := 6, day := 1}, motionFiled := {year := 2022, month := 3, day := 10}, firstTrialDate := some {year := 2022, month := 12, day := 10}} == true)

-- one day under nine months before trial (P03): less than nine months before trial
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2021, month := 6, day := 1}, motionFiled := {year := 2022, month := 3, day := 11}, firstTrialDate := some {year := 2022, month := 12, day := 10}} == false)

-- one day over nine months before trial (P03): more than nine months before trial
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2021, month := 6, day := 1}, motionFiled := {year := 2022, month := 3, day := 9}, firstTrialDate := some {year := 2022, month := 12, day := 10}} == true)

-- two-year limit is earlier and missed (P03): trial cutoff 2023-03-01 is later; two-year cutoff 2022-03-10 is earlier and missed
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2022, month := 3, day := 11}, firstTrialDate := some {year := 2023, month := 12, day := 1}} == false)

-- trial limit is earlier and missed (P03): within two years but less than nine months before trial (cutoff 2020-09-01)
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2020, month := 10, day := 1}, firstTrialDate := some {year := 2021, month := 6, day := 1}} == false)

-- no substantial probability (P02): showing required
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, substantialProbabilityShown := false, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2021, month := 3, day := 10}} == false)

-- not professional negligence action (P01): action not covered
#guard (courtMayGrantMotion {professionalNegligenceAction := false, defendantIsHealthCareProvider := true, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2021, month := 3, day := 10}} == false)

-- defendant not health care provider (P01 P04): action not covered
#guard (courtMayGrantMotion {professionalNegligenceAction := true, defendantIsHealthCareProvider := false, substantialProbabilityShown := true, complaintFiled := {year := 2020, month := 3, day := 10}, motionFiled := {year := 2021, month := 3, day := 10}} == false)

-- covered, order entered (P01): allowed after court order
#guard (punitiveClaimMayBeInPleading {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, courtOrderEntered := true} == true)

-- covered, no order (P01): no punitive claim unless court enters order
#guard (punitiveClaimMayBeInPleading {professionalNegligenceAction := true, defendantIsHealthCareProvider := true, courtOrderEntered := false} == false)

-- not professional negligence, no order (P01): section does not restrict other actions
#guard (punitiveClaimMayBeInPleading {professionalNegligenceAction := false, defendantIsHealthCareProvider := true, courtOrderEntered := false} == true)

-- defendant not provider, no order (P01 P04): not negligence of a health care provider
#guard (punitiveClaimMayBeInPleading {professionalNegligenceAction := true, defendantIsHealthCareProvider := false, courtOrderEntered := false} == true)

end CaliforniaLaw.CCP.S425_13

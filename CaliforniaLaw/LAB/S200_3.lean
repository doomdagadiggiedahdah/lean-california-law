/-!
# Labor Code § 200.3

Status: **passed**

## The law

Stats. 2020, Ch. 357, Sec. 7 (AB 3075, 2019-20 session). In force from 2021-01-01.

**P01** (a) A successor to a judgment debtor shall be liable for any wages, damages, and penalties owed to any of the judgment debtor’s former workforce pursuant to a final
judgment, after the time to appeal therefrom has expired and for which no appeal therefrom is pending.

**P02** Successorship is established upon meeting any of the following criteria:

**P03** (1) Uses substantially
the same facilities or substantially the same workforce to offer substantially the same services as the judgment debtor.

**P04** This factor does not apply to employers who maintain the same workforce pursuant to Chapter 4.5 (commencing with Section 1060) of Part 3.

**P05** (2) Has substantially the same owners or managers that control the labor relations as the
judgment debtor.

**P06** (3) Employs as a managing agent any person who directly controlled the wages, hours, or working conditions of the affected workforce of the judgment debtor.

**P07** The term managing agent has the same meaning as in subdivision (b) of Section 3294 of the Civil Code.

**P08** (4) Operates a business in the same industry and the business has an owner, partner, officer, or director who is an immediate family member of any owner, partner, officer, or director of the judgment debtor.

**P09** (b) This section shall not be construed to limit other means of establishing successor liability for wages, damages, and penalties.
-/

/-!
## Choices made where the text is open

- P03 reading: "substantially the same facilities or substantially the same workforce to offer substantially the same services" is read as (same facilities OR same workforce) AND same services. Please confirm services is required in both cases.
- P04: "employers who maintain the same workforce pursuant to Chapter 4.5" is read as the alleged successor, and as switching off criterion 1 only (criteria 2-4 still apply).
- P07: whether a person is a "managing agent" under Civil Code 3294(b) is a legal question; it is taken as the given yes/no field.
- P01: the successor is liable for the sum of wages, damages and penalties of each qualifying judgment. Interest and costs are not included. Please confirm.
- P01: a judgment counts only if it is final, the appeal time has expired, and no appeal is pending. All three are required, even though an expired appeal time normally rules out a pending appeal.
- P08: "immediate family member" is not defined in this section; it is taken as the given yes/no field. Criterion 4 needs the same industry AND a family relation.
- P09: liability by other means is not computed. liableAmountCents is 0 when only other means apply (otherMeansEstablished is ignored).
- P03 "substantially the same" for facilities, workforce, services and owners is a judgment call; it is treated as the given yes/no fields and no borderline situations are written.
- P07 "managing agent" depends on Civil Code 3294(b), not in this section; treated as the single yes/no field.
- P08 "immediate family member" is not defined in this section; treated as the given yes/no field.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'same facilities or same workforce to offer same services' could be read as 'same facilities' alone OR 'same workforce to offer same services'. The code uses (facilities OR workforce) AND same services, which is the more natural reading.
- P02 says successorship 'is established upon meeting' the criteria, but not 'only'. Together with P09, an entity found to be a successor by other means might still be liable under P01. The code returns 0 when otherMeansEstablished is true and none of the criteria are met (e.g. liableAmountCents {judgments := [{wagesCents := 100}], otherMeansEstablished := true} == 0). That is defensible because P09 only preserves other means and does not apply this section to them, so it is not listed as a counterexample.
- 'substantially the same', 'managing agent' (Civ. Code 3294(b)), 'immediate family member' and 'pursuant to Chapter 4.5' are each one yes/no input. The judgment calls behind them cannot be checked inside the model.
- there is no field confirming the judgment is against this judgment debtor, or that amounts have not already been paid. Fields are assumed to mean amounts still owed by the judgment debtor.
- P01's 'after the time to appeal ... has expired' is a timing condition. The model reduces it to a Bool at a single moment, with no dates.
-/

namespace CaliforniaLaw.LAB.S200_3

/-- One final-judgment debt of the judgment debtor to a member of its former workforce (P01). -/
structure Judgment where
  /-- Wages owed under the judgment, in cents (P01). -/
  wagesCents : Nat := 0
  /-- Damages owed under the judgment, in cents (P01). -/
  damagesCents : Nat := 0
  /-- Penalties owed under the judgment, in cents (P01). -/
  penaltiesCents : Nat := 0
  /-- True if the judgment is owed to someone in the judgment debtor's former workforce (P01). -/
  owedToFormerWorkforce : Bool := true
  /-- True if the judgment is final (P01). -/
  isFinal : Bool := true
  /-- True if the time to appeal the judgment has expired (P01). -/
  appealTimeExpired : Bool := true
  /-- True if an appeal from the judgment is currently pending (P01). -/
  appealPending : Bool := false
  deriving DecidableEq, Repr

/-- The facts about a successor and a judgment debtor. -/
structure Case where
  /-- All judgments against the judgment debtor that are owed to its former workforce (P01). -/
  judgments : List Judgment := []
  /-- Criterion 1: the alleged successor uses substantially the same facilities as the judgment debtor (P03). -/
  sameFacilities : Bool := false
  /-- Criterion 1: the alleged successor uses substantially the same workforce as the judgment debtor (P03). -/
  sameWorkforce : Bool := false
  /-- Criterion 1: the alleged successor offers substantially the same services as the judgment debtor (P03). -/
  sameServices : Bool := false
  /-- True if the employer maintains the same workforce pursuant to Chapter 4.5
  (commencing with Section 1060) of Part 3; this exempts criterion 1 only (P04). -/
  maintainsWorkforceUnderCh45 : Bool := false
  /-- Criterion 2: the alleged successor has substantially the same owners or managers
  controlling labor relations as the judgment debtor (P05). -/
  sameOwnersOrManagersControlLaborRelations : Bool := false
  /-- Criterion 3: the alleged successor employs a person as a managing agent
  (as defined in Civil Code 3294(b); a legal question treated here as one yes/no field)
  who directly controlled the wages, hours, or working conditions of the judgment debtor's
  affected workforce (P06, P07). -/
  employsManagingAgentWhoControlledWorkforce : Bool := false
  /-- Criterion 4: the alleged successor operates a business in the same industry as the judgment debtor (P08). -/
  sameIndustry : Bool := false
  /-- Criterion 4: an owner, partner, officer, or director of the alleged successor is an immediate
  family member of an owner, partner, officer, or director of the judgment debtor (P08). -/
  ownerOfficerFamilyRelation : Bool := false
  /-- True if successor liability is established by some other means outside this section (P09).
  Not decided by this section. -/
  otherMeansEstablished : Bool := false
  deriving DecidableEq, Repr

/-- Criterion 1.
"(1) Uses substantially the same facilities or substantially the same workforce to offer
substantially the same services as the judgment debtor."
"This factor does not apply to employers who maintain the same workforce pursuant to
Chapter 4.5 (commencing with Section 1060) of Part 3."
Reading: (same facilities OR same workforce) AND same services; the Chapter 4.5 exemption
switches off this criterion only. -/
def criterion1 (c : Case) : Bool :=
  (c.sameFacilities || c.sameWorkforce) && c.sameServices && !c.maintainsWorkforceUnderCh45

/-- Criterion 2.
"(2) Has substantially the same owners or managers that control the labor relations as the
judgment debtor." -/
def criterion2 (c : Case) : Bool :=
  c.sameOwnersOrManagersControlLaborRelations

/-- Criterion 3.
"(3) Employs as a managing agent any person who directly controlled the wages, hours, or
working conditions of the affected workforce of the judgment debtor."
Managing agent (P07) is taken as the given yes/no field. -/
def criterion3 (c : Case) : Bool :=
  c.employsManagingAgentWhoControlledWorkforce

/-- Criterion 4.
"(4) Operates a business in the same industry and the business has an owner, partner, officer,
or director who is an immediate family member of any owner, partner, officer, or director of
the judgment debtor." Both parts are required. -/
def criterion4 (c : Case) : Bool :=
  c.sameIndustry && c.ownerOfficerFamilyRelation

/-- Whether successorship is established under the criteria listed in this section (P02-P08):
true if any of criteria 1-4 is met, with criterion 1 not applying when the Chapter 4.5 exemption applies.
Does NOT cover other means of establishing successor liability (P09), and does not say whether any
judgment is yet collectible.
"Successorship is established upon meeting any of the following criteria". -/
def successorshipEstablished (c : Case) : Bool :=
  criterion1 c || criterion2 c || criterion3 c || criterion4 c

/-- A judgment counts if it is owed to the former workforce.
"...owed to any of the judgment debtor's former workforce pursuant to a final judgment, after
the time to appeal therefrom has expired and for which no appeal therefrom is pending."
All of: owed to former workforce, final, appeal time expired, no appeal pending. -/
def judgmentCounts (j : Judgment) : Bool :=
  j.owedToFormerWorkforce && j.isFinal && j.appealTimeExpired && !j.appealPending

/-- Wages + damages + penalties of one judgment, in cents. -/
def judgmentTotal (j : Judgment) : Nat :=
  j.wagesCents + j.damagesCents + j.penaltiesCents

/-- Total amount in cents of wages, damages, and penalties for which the successor is liable under
this section (P01): the sum over judgments owed to the former workforce that are final, whose appeal
time has expired and with no appeal pending, and only if successorship is established under
the section's criteria. Does NOT cover liability by other means (P09), interest, costs, or any other amounts.
"A successor to a judgment debtor shall be liable for any wages, damages, and penalties owed ..." -/
def liableAmountCents (c : Case) : Nat :=
  if successorshipEstablished c then
    (c.judgments.filter judgmentCounts).foldl (fun acc j => acc + judgmentTotal j) 0
  else 0

-- Tests
#guard successorshipEstablished {} == false
#guard successorshipEstablished { sameFacilities := true, sameServices := true } == true
#guard successorshipEstablished { sameWorkforce := true, sameServices := true } == true
#guard successorshipEstablished { sameFacilities := true } == false
#guard successorshipEstablished { sameFacilities := true, sameServices := true, maintainsWorkforceUnderCh45 := true } == false
#guard successorshipEstablished { sameFacilities := true, sameServices := true, maintainsWorkforceUnderCh45 := true, sameOwnersOrManagersControlLaborRelations := true } == true
#guard successorshipEstablished { sameIndustry := true } == false
#guard successorshipEstablished { sameIndustry := true, ownerOfficerFamilyRelation := true } == true
#guard liableAmountCents { judgments := [{ wagesCents := 100, damagesCents := 20, penaltiesCents := 3 }], sameOwnersOrManagersControlLaborRelations := true } == 123
#guard liableAmountCents { judgments := [{ wagesCents := 100 }] } == 0
#guard liableAmountCents { judgments := [{ wagesCents := 100, appealPending := true }], employsManagingAgentWhoControlledWorkforce := true } == 0
#guard liableAmountCents { judgments := [{ wagesCents := 100, appealTimeExpired := false }], employsManagingAgentWhoControlledWorkforce := true } == 0
#guard liableAmountCents { judgments := [{ wagesCents := 100, isFinal := false }], employsManagingAgentWhoControlledWorkforce := true } == 0
#guard liableAmountCents { judgments := [{ wagesCents := 100 }, { wagesCents := 50, owedToFormerWorkforce := false }, { penaltiesCents := 7 }], sameOwnersOrManagersControlLaborRelations := true } == 107
#guard liableAmountCents { judgments := [{ wagesCents := 100 }], otherMeansEstablished := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no criteria met (P02): none of criteria 1-4 met
#guard (successorshipEstablished ({} : Case) == false)

-- same facilities and same services (P02 P03): criterion 1 via facilities
#guard (successorshipEstablished ({ sameFacilities := true, sameServices := true } : Case) == true)

-- same workforce and same services (P02 P03): criterion 1 via workforce
#guard (successorshipEstablished ({ sameWorkforce := true, sameServices := true } : Case) == true)

-- facilities and workforce but different services (P03): criterion 1 requires offering substantially the same services
#guard (successorshipEstablished ({ sameFacilities := true, sameWorkforce := true } : Case) == false)

-- same services only (P03): criterion 1 also needs same facilities or same workforce
#guard (successorshipEstablished ({ sameServices := true } : Case) == false)

-- criterion 1 met but Ch 4.5 exemption (P03 P04): factor 1 does not apply to employers maintaining workforce under Ch 4.5
#guard (successorshipEstablished ({ sameFacilities := true, sameWorkforce := true, sameServices := true, maintainsWorkforceUnderCh45 := true } : Case) == false)

-- Ch 4.5 exemption does not block criterion 2 (P04 P05): exemption covers only factor 1; criterion 2 still met
#guard (successorshipEstablished ({ sameWorkforce := true, sameServices := true, maintainsWorkforceUnderCh45 := true, sameOwnersOrManagersControlLaborRelations := true } : Case) == true)

-- Ch 4.5 exemption does not block criterion 3 (P04 P06): exemption covers only factor 1
#guard (successorshipEstablished ({ maintainsWorkforceUnderCh45 := true, employsManagingAgentWhoControlledWorkforce := true } : Case) == true)

-- same owners or managers controlling labor relations (P02 P05): criterion 2 alone suffices
#guard (successorshipEstablished ({ sameOwnersOrManagersControlLaborRelations := true } : Case) == true)

-- managing agent who controlled workforce (P02 P06 P07): criterion 3 alone suffices
#guard (successorshipEstablished ({ employsManagingAgentWhoControlledWorkforce := true } : Case) == true)

-- same industry only (P08): criterion 4 also needs the family relation
#guard (successorshipEstablished ({ sameIndustry := true } : Case) == false)

-- family relation only (P08): criterion 4 also needs same industry
#guard (successorshipEstablished ({ ownerOfficerFamilyRelation := true } : Case) == false)

-- same industry and family relation (P02 P08): criterion 4 met
#guard (successorshipEstablished ({ sameIndustry := true, ownerOfficerFamilyRelation := true } : Case) == true)

-- other means only, not under this section's criteria (P09): other means are outside the listed criteria
#guard (successorshipEstablished ({ otherMeansEstablished := true } : Case) == false)

-- one eligible judgment, sum of all three amounts (P01 P05): 100000+50000+25000 = 175000 wages, damages and penalties
#guard (liableAmountCents ({ sameOwnersOrManagersControlLaborRelations := true, judgments := [{ wagesCents := 100000, damagesCents := 50000, penaltiesCents := 25000 }] } : Case) == 175000)

-- eligible judgment but no successorship (P01 P02): only a successor is liable
#guard (liableAmountCents ({ judgments := [{ wagesCents := 100000, damagesCents := 50000, penaltiesCents := 25000 }] } : Case) == 0)

-- appeal pending (P01): no liability while an appeal is pending
#guard (liableAmountCents ({ sameOwnersOrManagersControlLaborRelations := true, judgments := [{ wagesCents := 100000, appealPending := true }] } : Case) == 0)

-- appeal time not expired (P01): liability only after time to appeal has expired
#guard (liableAmountCents ({ sameOwnersOrManagersControlLaborRelations := true, judgments := [{ wagesCents := 100000, appealTimeExpired := false }] } : Case) == 0)

-- judgment not final (P01): only final judgments
#guard (liableAmountCents ({ sameOwnersOrManagersControlLaborRelations := true, judgments := [{ wagesCents := 100000, isFinal := false }] } : Case) == 0)

-- judgment not owed to former workforce (P01): only amounts owed to the judgment debtor's former workforce
#guard (liableAmountCents ({ sameOwnersOrManagersControlLaborRelations := true, judgments := [{ wagesCents := 100000, owedToFormerWorkforce := false }] } : Case) == 0)

-- mixed judgments, only eligible ones count (P01 P06): 1000 + 200 + 300 = 1500; pending and non-final excluded
#guard (liableAmountCents ({ employsManagingAgentWhoControlledWorkforce := true, judgments := [{ wagesCents := 1000 }, { wagesCents := 5000, appealPending := true }, { damagesCents := 200, penaltiesCents := 300 }, { penaltiesCents := 7000, isFinal := false }] } : Case) == 1500)

-- successor with no judgments (P01): nothing owed
#guard (liableAmountCents ({ sameIndustry := true, ownerOfficerFamilyRelation := true } : Case) == 0)

-- other means only, amount under this section (P01 P09): function covers only liability under this section's criteria
#guard (liableAmountCents ({ otherMeansEstablished := true, judgments := [{ wagesCents := 100000 }] } : Case) == 0)

-- Ch 4.5 exemption removes only route to liability (P01 P03 P04): criterion 1 does not apply, no other criterion met
#guard (liableAmountCents ({ sameFacilities := true, sameServices := true, maintainsWorkforceUnderCh45 := true, judgments := [{ wagesCents := 100000 }] } : Case) == 0)

end CaliforniaLaw.LAB.S200_3

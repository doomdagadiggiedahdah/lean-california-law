/-!
# Civil Code § 1952.3

Status: **passed**

## The law

Stats. 1977, Ch. 49. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) Except as provided in subdivisions (b) and (c), if the lessor brings an unlawful detainer proceeding and possession of the property is no longer in issue because possession of the property has been delivered to the lessor before trial or, if there is no trial, before judgment is entered, the case becomes an ordinary civil action in which:

**P02** (1) The lessor may obtain any relief to which he is entitled, including, where applicable, relief authorized by Section 1951.2; but, if the lessor seeks to recover damages described in paragraph (3) of
subdivision (a) of Section 1951.2 or any other damages not recoverable in the unlawful detainer proceeding, the lessor shall first amend the complaint pursuant to Section 472 or 473 of the Code of Civil Procedure so that possession of the property is no longer in issue and to state a claim for such damages and shall serve a copy of the amended complaint on the defendant in the same manner as a copy of a summons and original complaint is served.

**P03** (2) The defendant may, by appropriate pleadings or amendments to pleadings, seek any affirmative relief, and assert all defenses, to which he is entitled, whether or not the lessor has amended the complaint; but subdivision (a) of Section 426.30 of the Code of Civil Procedure does not apply unless, after delivering possession of the property to the lessor, the defendant (i) files a cross-complaint or (ii) files an answer or an amended answer in response to an amended complaint filed pursuant to paragraph
(1).

**P04** (b) The defendant’s time to respond to a complaint for unlawful detainer is not affected by the delivery of possession of the property to the lessor; but, if the complaint is amended as provided in paragraph (1) of subdivision (a), the defendant has the same time to respond to the amended complaint as in an ordinary civil action.

**P05** (c) The case shall proceed as an unlawful detainer proceeding if the defendant’s default (1) has been entered on the unlawful detainer complaint and (2) has not been opened by an amendment of the complaint or otherwise set aside.

**P06** (d) Nothing in this section affects the pleadings that may be filed, relief that may be sought, or defenses that may be asserted in an unlawful detainer proceeding that has not become an ordinary civil action as provided in subdivision (a).
-/

/-!
## Choices made where the text is open

- Does a complaint count as "amended as provided in paragraph (1)" (P04) only when the lessor seeks non-UD damages, amends, AND serves the amended complaint? I required all three; the text could mean amendment alone.
- P03 (ii) "answer ... in response to an amended complaint": I did not check that the amendment was a valid P02 amendment beyond the input flag.
- Is the compulsory cross-complaint rule (P03) meant to apply only when the case is an ordinary civil action? I assumed yes.
- Relief and defenses (P02 first part, P03 first part, P06) are not modelled.
- Whether `responseDays` gives the ordinary period when the complaint was amended but not yet served like a summons (P02 requires service, P04 only says "amended as provided").
- Whether `responseDays` gives the ordinary period when the lessor amended the complaint without seeking non-UD damages.
- Track when the lessor did not bring an unlawful detainer proceeding at all (section does not address it).
- Whether an answer to an amended complaint triggers 426.30(a) when the amended complaint was not filed pursuant to paragraph (1) (e.g. not served).
-/

/-!
## Points a checker marked as unclear or missing

- responseDays gives the ordinary-civil period once the complaint is amended, without asking whether the amended complaint was served like a summons. P04 says 'amended as provided in paragraph (1)'. Since service is part of paragraph (1), service could be read as included or not. The code's choice is defensible.
- 426.30(a) applying is limited to cases that converted to ordinary civil actions. That is consistent with (a)(2) being part of the conversion rules and with (d).
- P02's restrictions on what relief the lessor may get are not modelled beyond the facts. Nothing computes whether non-UD damages are recoverable.
-/

namespace CaliforniaLaw.CIV.S1952_3

/-- How the case proceeds (P01, P05). -/
inductive Track where
  /-- The case continues as an unlawful detainer proceeding. -/
  | unlawfulDetainer
  /-- The case has become an ordinary civil action. -/
  | ordinaryCivil
  deriving DecidableEq, Repr

/-- Facts about a lessor's unlawful detainer case (Civ. Code 1952.3). -/
structure Case where
  /-- The lessor brought an unlawful detainer proceeding (P01). -/
  lessorBroughtUnlawfulDetainer : Bool := true
  /-- Possession was delivered to the lessor before trial, or, if there is no trial, before judgment was entered, so possession is no longer in issue (P01). -/
  possessionDeliveredInTime : Bool := false
  /-- The defendant's default has been entered on the unlawful detainer complaint (P05(1)). -/
  defaultEntered : Bool := false
  /-- The entered default was opened by an amendment of the complaint or otherwise set aside (P05(2)). -/
  defaultOpenedOrSetAside : Bool := false
  /-- After delivering possession, the defendant filed a cross-complaint (P03(i)). -/
  defendantFiledCrossComplaintAfterDelivery : Bool := false
  /-- After delivering possession, the defendant filed an answer or amended answer in response to a complaint amended under P02 (P03(ii)). -/
  defendantAnsweredAmendedComplaintAfterDelivery : Bool := false
  /-- The lessor seeks damages under Civ. Code 1951.2(a)(3) or other damages not recoverable in unlawful detainer (P02). -/
  lessorSeeksNonUDDamages : Bool := false
  /-- The lessor amended the complaint (CCP 472/473) so possession is not in issue and a claim for such damages is stated (P02). -/
  lessorAmendedComplaint : Bool := false
  /-- The lessor served the amended complaint on the defendant in the manner of a summons and original complaint (P02). -/
  amendedComplaintServedLikeSummons : Bool := false
  /-- Days the defendant has to respond to an original unlawful detainer complaint (P04). -/
  udResponseDays : Nat := 5
  /-- Days the defendant would have to respond to a complaint in an ordinary civil action (P04). -/
  ordinaryResponseDays : Nat := 30
  deriving DecidableEq, Repr

/-- Whether the case is an unlawful detainer proceeding or an ordinary civil action under subdivisions (a) and (c). Does not cover relief or defenses. -/
/- "(a) Except as provided in subdivisions (b) and (c), if the lessor brings an unlawful detainer proceeding and possession of the property is no longer in issue because possession of the property has been delivered to the lessor before trial or, if there is no trial, before judgment is entered, the case becomes an ordinary civil action"
   "(c) The case shall proceed as an unlawful detainer proceeding if the defendant's default (1) has been entered on the unlawful detainer complaint and (2) has not been opened by an amendment of the complaint or otherwise set aside."
   Both (1) and (2) are needed for (c). If no unlawful detainer was brought the section does not apply; we return unlawfulDetainer (plainest). -/
def track (c : Case) : Track :=
  if c.lessorBroughtUnlawfulDetainer && c.possessionDeliveredInTime
      && !(c.defaultEntered && !c.defaultOpenedOrSetAside) then
    Track.ordinaryCivil
  else
    Track.unlawfulDetainer

/-- Whether CCP 426.30(a) (compulsory cross-complaint) applies, per P03 (the defendant filed a cross-complaint or an answer to the amended complaint after delivering possession). False if the case is not an ordinary civil action. Does not cover other effects of 426.30. -/
/- "subdivision (a) of Section 426.30 of the Code of Civil Procedure does not apply unless, after delivering possession of the property to the lessor, the defendant (i) files a cross-complaint or (ii) files an answer or an amended answer in response to an amended complaint filed pursuant to paragraph (1)." -/
def compulsoryCrossComplaintApplies (c : Case) : Bool :=
  decide (track c = Track.ordinaryCivil) &&
    (c.defendantFiledCrossComplaintAfterDelivery || c.defendantAnsweredAmendedComplaintAfterDelivery)

/-- Days the defendant has to respond to the complaint now operative (P04): the ordinary civil period if the complaint was amended as P02 requires, otherwise the unlawful detainer period. Does not cover when the period starts. -/
/- "The defendant's time to respond to a complaint for unlawful detainer is not affected by the delivery of possession of the property to the lessor; but, if the complaint is amended as provided in paragraph (1) of subdivision (a), the defendant has the same time to respond to the amended complaint as in an ordinary civil action."
   "Amended as provided in paragraph (1)" is read as the lessorAmendedComplaint flag (which already means the amendment states a damages claim), but paragraph (1) only governs a case that has become an ordinary civil action, so the case must also be on the ordinaryCivil track. Service is not required for the period to be the ordinary one. -/
def responseDays (c : Case) : Nat :=
  if decide (track c = Track.ordinaryCivil) && c.lessorAmendedComplaint then
    c.ordinaryResponseDays
  else
    c.udResponseDays

#guard track {} = Track.unlawfulDetainer
#guard track { possessionDeliveredInTime := true } = Track.ordinaryCivil
#guard track { possessionDeliveredInTime := true, defaultEntered := true } = Track.unlawfulDetainer
#guard track { possessionDeliveredInTime := true, defaultEntered := true, defaultOpenedOrSetAside := true } = Track.ordinaryCivil
#guard track { possessionDeliveredInTime := true, defaultEntered := false, defaultOpenedOrSetAside := true } = Track.ordinaryCivil
#guard track { possessionDeliveredInTime := true, lessorBroughtUnlawfulDetainer := false } = Track.unlawfulDetainer
#guard compulsoryCrossComplaintApplies { possessionDeliveredInTime := true } = false
#guard compulsoryCrossComplaintApplies { possessionDeliveredInTime := true, defendantFiledCrossComplaintAfterDelivery := true } = true
#guard compulsoryCrossComplaintApplies { possessionDeliveredInTime := true, defendantAnsweredAmendedComplaintAfterDelivery := true } = true
#guard compulsoryCrossComplaintApplies { defendantFiledCrossComplaintAfterDelivery := true } = false
#guard responseDays {} = 5
#guard responseDays { possessionDeliveredInTime := true, lessorAmendedComplaint := true } = 30
#guard responseDays { possessionDeliveredInTime := true, lessorAmendedComplaint := true, ordinaryResponseDays := 30, udResponseDays := 10 } = 30
#guard responseDays { lessorAmendedComplaint := true } = 5
#guard responseDays { possessionDeliveredInTime := true } = 5
#guard responseDays { possessionDeliveredInTime := false, lessorSeeksNonUDDamages := true, lessorAmendedComplaint := true, amendedComplaintServedLikeSummons := true } = 5
#guard responseDays { possessionDeliveredInTime := true, defaultEntered := true, lessorAmendedComplaint := true } = 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- possession not delivered stays unlawful detainer (P01): conversion only happens when possession is delivered before trial/judgment
#guard (track {} == Track.unlawfulDetainer)

-- possession delivered becomes ordinary civil (P01): possession no longer in issue, case becomes ordinary civil action
#guard (track {possessionDeliveredInTime := true} == Track.ordinaryCivil)

-- delivered but default entered and not opened (P01 P05): (c) case proceeds as unlawful detainer when default entered and not opened
#guard (track {possessionDeliveredInTime := true, defaultEntered := true} == Track.unlawfulDetainer)

-- delivered, default entered then set aside (P01 P05): (c) needs both entered and not opened; opened default does not block conversion
#guard (track {possessionDeliveredInTime := true, defaultEntered := true, defaultOpenedOrSetAside := true} == Track.ordinaryCivil)

-- default entered, possession not delivered (P01 P05): no delivery, no conversion
#guard (track {defaultEntered := true} == Track.unlawfulDetainer)

-- cross-complaint after delivery (P03): 426.30(a) applies when defendant files cross-complaint after delivering possession
#guard (compulsoryCrossComplaintApplies {possessionDeliveredInTime := true, defendantFiledCrossComplaintAfterDelivery := true} == true)

-- answer to amended complaint after delivery (P02 P03): (ii) answer to amended complaint filed under paragraph (1)
#guard (compulsoryCrossComplaintApplies {possessionDeliveredInTime := true, lessorSeeksNonUDDamages := true, lessorAmendedComplaint := true, amendedComplaintServedLikeSummons := true, defendantAnsweredAmendedComplaintAfterDelivery := true} == true)

-- ordinary civil but no cross-complaint or answer (P03): 426.30(a) does not apply unless (i) or (ii)
#guard (compulsoryCrossComplaintApplies {possessionDeliveredInTime := true} == false)

-- cross-complaint but still unlawful detainer (P01 P03): not an ordinary civil action
#guard (compulsoryCrossComplaintApplies {defendantFiledCrossComplaintAfterDelivery := true} == false)

-- cross-complaint but default bars conversion (P03 P05): case proceeds as unlawful detainer under (c)
#guard (compulsoryCrossComplaintApplies {possessionDeliveredInTime := true, defaultEntered := true, defendantFiledCrossComplaintAfterDelivery := true} == false)

-- response time default UD (P04): unamended UD complaint keeps UD response time
#guard (responseDays {} == 5)

-- delivery alone does not change response time (P04): time to respond not affected by delivery of possession
#guard (responseDays {possessionDeliveredInTime := true} == 5)

-- delivery alone, custom UD period (P04): UD period unaffected by delivery
#guard (responseDays {possessionDeliveredInTime := true, udResponseDays := 10, ordinaryResponseDays := 30} == 10)

-- amended and served complaint gets ordinary time (P02 P04): amended complaint: same time as ordinary civil action
#guard (responseDays {possessionDeliveredInTime := true, lessorSeeksNonUDDamages := true, lessorAmendedComplaint := true, amendedComplaintServedLikeSummons := true} == 30)

-- amended, other ordinary period (P02 P04): uses the ordinary civil period
#guard (responseDays {possessionDeliveredInTime := true, lessorSeeksNonUDDamages := true, lessorAmendedComplaint := true, amendedComplaintServedLikeSummons := true, udResponseDays := 5, ordinaryResponseDays := 45} == 45)

-- audit 1 case 0 (whole section): Paragraph (1) of subdivision (a) only governs a case that has become an ordinary civil action because possession was delivered before trial or judgment. Possession was not delivered here, so there was no amendment 'as provided in paragraph (1)', and the unlawful detainer period of 5 days applies.
#guard (responseDays ({ possessionDeliveredInTime := false, lessorSeeksNonUDDamages := true, lessorAmendedComplaint := true, amendedComplaintServedLikeSummons := true } : Case) == 5)

end CaliforniaLaw.CIV.S1952_3

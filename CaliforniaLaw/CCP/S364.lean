/-!
# Code of Civil Procedure § 364

Status: **passed**

## The law

Stats. 1975, 2 Ex. Sess., Ch. 2. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) No action based upon the health care provider’s professional negligence may be commenced unless the defendant has been given at least 90 days’ prior notice of the intention to commence the action.

**P02** (b) No particular form of notice is required, but it shall notify the defendant of the legal basis of the claim and the type of loss sustained, including with specificity the nature of the injuries suffered.

**P03** (c) The notice may be served in the manner prescribed in Chapter 5 (commencing with Section 1010) of Title 14 of Part
2.

**P04** (d) If the notice is served within 90 days of the expiration of the applicable statute of limitations, the time for the commencement of the action shall be extended 90 days from the service of the notice.

**P05** (e) The provisions of this section shall not be applicable with respect to any defendant whose name is unknown to the plaintiff at the time of filing the complaint and who is identified therein by a fictitious name, as provided in Section 474.

**P06** (f) For the purposes of this section:

**P07** (1) “Health care provider” means any person licensed or certified pursuant to Division 2 (commencing with Section 500) of the Business and Professions Code, or licensed pursuant to the Osteopathic Initiative Act, or the Chiropractic Initiative Act, or licensed pursuant to
Chapter 2.5 (commencing with Section 1440) of Division 2 of the Health and Safety Code; and any clinic, health dispensary, or health facility, licensed pursuant to Division 2 (commencing with Section 1200) of the Health and Safety Code. “Health care provider” includes the legal representatives of a health care provider;

**P08** (2) “Professional negligence” means negligent act or omission to act by a health care provider in the rendering of professional services, which act or omission is the proximate cause of a personal injury or wrongful death, provided that such services are within the scope of services for which the provider is licensed and which are not within any restriction imposed by the licensing agency or licensed hospital.
-/

/-!
## Choices made where the text is open

- P08: "provided that such services are within the scope of services for which the provider is licensed and which are not within any restriction ..." could mean the restriction clause is a separate condition or part of the scope condition. I required both: within scope AND not within a restriction.
- P04: "within 90 days of the expiration" is read to include exactly 90 days left. extensionDays follows the header: it needs only that a notice was served; it does not check that notice is required or that it has the right content. Should it?
- P01: "at least 90 days' prior notice" is read as 90 or more days between service and commencement.
- P02: a notice that lacks the required content is treated as no valid notice. The text does not say what the consequence is.
- P07: "includes the legal representatives of a health care provider" is taken as a yes/no input, without checking that the represented person is itself a provider.
- Notice served exactly 90 days before the statute of limitations expires: whether that is "within 90 days of the expiration".
- Whether the extension applies when no notice is required (e.g. fictitious defendant) or when no notice was served.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'extended 90 days from the service of the notice' could mean the deadline becomes service + 90 days, or that the existing deadline moves out by 90 days. The code only returns 90 and does not say what is extended.
- 'within 90 days of the expiration' is read as 90 or fewer days remaining. This is fair.
- In (d), 'extended 90 days from the service of the notice' could mean the deadline becomes service date + 90 days, or that the limitations period gets 90 extra days. The code returns a flat 90-day extension, a fair reading.
- The code counts 'within 90 days' of expiry as inclusive (≤ 90 days remaining), a fair reading.
- extensionDays returns 0 when noticeDaysBeforeCommencement is none. It uses that field as a proxy for whether notice was served, so served notice with no action yet commenced can't be represented.
- P07 health-care-provider status and the P05 fictitious-name exception are each single Bool inputs. The underlying sub-facts (name unknown at filing AND named fictitiously under 474) can't be checked separately.
-/

namespace CaliforniaLaw.CCP.S364

/-- One planned action against a defendant over professional services. -/
structure Case where
  /-- Defendant is licensed or certified under Business and Professions Code Division 2 (P07). -/
  licensedUnderBPCodeDivision2 : Bool := false
  /-- Defendant is licensed under the Osteopathic Initiative Act or the Chiropractic Initiative
      Act (P07). -/
  licensedUnderOsteopathicOrChiropracticAct : Bool := false
  /-- Defendant is licensed under Health and Safety Code Division 2, Chapter 2.5 (P07). -/
  licensedUnderHSCodeChapter2_5 : Bool := false
  /-- Defendant is a clinic, health dispensary or health facility licensed under Health and Safety
      Code Division 2 (P07). -/
  licensedClinicOrFacility : Bool := false
  /-- Defendant is the legal representative of a health care provider (P07). -/
  legalRepresentativeOfProvider : Bool := false
  /-- The claim is for a negligent act or omission in rendering professional services (P08). -/
  negligentActOrOmissionInProfessionalServices : Bool := false
  /-- That act or omission is the proximate cause of a personal injury or wrongful death (P08). -/
  proximateCauseOfInjuryOrDeath : Bool := false
  /-- The services were within the scope of services for which the provider is licensed (P08). -/
  servicesWithinLicenseScope : Bool := true
  /-- The services were within a restriction imposed by the licensing agency or licensed hospital (P08). -/
  servicesWithinImposedRestriction : Bool := false
  /-- The defendant's name was unknown to the plaintiff when the complaint was filed and is
      identified by a fictitious name under Section 474 (P05). -/
  defendantFictitiouslyNamed : Bool := false
  /-- Days between service of the notice of intention to sue and commencement of the action; none
      if no notice was served (P01). -/
  noticeDaysBeforeCommencement : Option Nat := none
  /-- The notice states the legal basis of the claim and the type of loss, including with
      specificity the injuries suffered (P02). No particular form is required. -/
  noticeStatesBasisAndInjuries : Bool := true
  /-- Days left before the applicable statute of limitations expires on the day the notice was
      served (0 if served on the last day) (P04). -/
  limitationDaysRemainingWhenNoticeServed : Nat := 365
  deriving DecidableEq, Repr

/- Helpers (not part of the header signatures). -/

/- (f)(1) "'Health care provider' means any person licensed or certified pursuant to Division 2 ... of the Business and
   Professions Code, or licensed pursuant to the Osteopathic Initiative Act, or the Chiropractic Initiative Act, or
   licensed pursuant to Chapter 2.5 ... of Division 2 of the Health and Safety Code; and any clinic, health dispensary, or
   health facility, licensed pursuant to Division 2 ... 'Health care provider' includes the legal representatives of a
   health care provider" -/
def isHealthCareProvider (c : Case) : Bool :=
  c.licensedUnderBPCodeDivision2 || c.licensedUnderOsteopathicOrChiropracticAct ||
  c.licensedUnderHSCodeChapter2_5 || c.licensedClinicOrFacility || c.legalRepresentativeOfProvider

/- (f)(2) "'Professional negligence' means negligent act or omission to act by a health care provider in the rendering of
   professional services, which act or omission is the proximate cause of a personal injury or wrongful death, provided
   that such services are within the scope of services for which the provider is licensed and which are not within any
   restriction imposed by the licensing agency or licensed hospital." -/
def isProfessionalNegligence (c : Case) : Bool :=
  c.negligentActOrOmissionInProfessionalServices && c.proximateCauseOfInjuryOrDeath &&
  c.servicesWithinLicenseScope && !c.servicesWithinImposedRestriction

/-- True if this section's prior-notice requirement applies to the action: the defendant is a
    health care provider, the claim is professional negligence, and the defendant is not a
    fictitiously named defendant (P01, P05-P08). -/
/- (a) "No action based upon the health care provider's professional negligence may be commenced unless the defendant has
   been given at least 90 days' prior notice of the intention to commence the action."
   (e) "The provisions of this section shall not be applicable with respect to any defendant whose name is unknown to the
   plaintiff at the time of filing the complaint and who is identified therein by a fictitious name, as provided in Section 474." -/
def noticeRequired (c : Case) : Bool :=
  isHealthCareProvider c && isProfessionalNegligence c && !c.defendantFictitiouslyNamed

/-- True if the action may be commenced as far as this section goes: either no notice is required,
    or at least 90 days' prior notice was given and it has the required content (P01, P02). It does
    NOT cover the statute of limitations itself. -/
/- (a) "...unless the defendant has been given at least 90 days' prior notice of the intention to commence the action."
   (b) "No particular form of notice is required, but it shall notify the defendant of the legal basis of the claim and
   the type of loss sustained, including with specificity the nature of the injuries suffered." -/
def noticeRequirementMet (c : Case) : Bool :=
  !noticeRequired c ||
  (match c.noticeDaysBeforeCommencement with
   | none => false
   | some d => decide (d ≥ 90) && c.noticeStatesBasisAndInjuries)

/-- Days (0 or 90) by which the time to commence the action is extended: 90 if notice was served
    within 90 days of the statute of limitations expiring, from service of the notice, else 0 (P04). -/
/- (d) "If the notice is served within 90 days of the expiration of the applicable statute of limitations, the time for
   the commencement of the action shall be extended 90 days from the service of the notice." -/
def extensionDays (c : Case) : Nat :=
  match c.noticeDaysBeforeCommencement with
  | none => 0
  | some _ =>
      if noticeRequired c && decide (c.limitationDaysRemainingWhenNoticeServed ≤ 90) then 90 else 0

/- Tests -/
def provider : Case :=
  { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true,
    proximateCauseOfInjuryOrDeath := true }

#guard noticeRequired provider
#guard !noticeRequired { provider with licensedUnderBPCodeDivision2 := false }
#guard !noticeRequired { provider with defendantFictitiouslyNamed := true }
#guard !noticeRequired { provider with servicesWithinImposedRestriction := true }
#guard !noticeRequired { provider with servicesWithinLicenseScope := false }
#guard !noticeRequired { provider with proximateCauseOfInjuryOrDeath := false }
#guard noticeRequired { provider with licensedUnderBPCodeDivision2 := false, legalRepresentativeOfProvider := true }
#guard noticeRequirementMet { provider with noticeDaysBeforeCommencement := some 90 }
#guard !noticeRequirementMet { provider with noticeDaysBeforeCommencement := some 89 }
#guard !noticeRequirementMet { provider with noticeDaysBeforeCommencement := none }
#guard !noticeRequirementMet { provider with noticeDaysBeforeCommencement := some 120, noticeStatesBasisAndInjuries := false }
#guard noticeRequirementMet { provider with defendantFictitiouslyNamed := true }
#guard noticeRequirementMet {}
#guard extensionDays { provider with noticeDaysBeforeCommencement := some 100, limitationDaysRemainingWhenNoticeServed := 90 } == 90
#guard extensionDays { provider with noticeDaysBeforeCommencement := some 100, limitationDaysRemainingWhenNoticeServed := 91 } == 0
#guard extensionDays { provider with noticeDaysBeforeCommencement := some 100, limitationDaysRemainingWhenNoticeServed := 0 } == 90
#guard extensionDays { provider with limitationDaysRemainingWhenNoticeServed := 10 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- licensed provider negligence (P01 P07 P08): health care provider professional negligence
#guard (noticeRequired { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true } == true)

-- legal representative (P07): includes legal representatives
#guard (noticeRequired { legalRepresentativeOfProvider := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true } == true)

-- clinic (P07): licensed clinic is provider
#guard (noticeRequired { licensedClinicOrFacility := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true } == true)

-- not a provider (P07): not licensed
#guard (noticeRequired { negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true } == false)

-- not proximate cause (P08): not professional negligence
#guard (noticeRequired { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := false } == false)

-- outside license scope (P08): must be within licensed scope
#guard (noticeRequired { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, servicesWithinLicenseScope := false } == false)

-- within restriction (P08): restricted services excluded
#guard (noticeRequired { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, servicesWithinImposedRestriction := true } == false)

-- fictitious defendant (P05): section not applicable
#guard (noticeRequired { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, defendantFictitiouslyNamed := true } == false)

-- notice 90 days (P01): at least 90 days
#guard (noticeRequirementMet { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 90 } == true)

-- notice 89 days (P01): under 90 days
#guard (noticeRequirementMet { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 89 } == false)

-- notice 91 days (P01): over 90 days
#guard (noticeRequirementMet { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 91 } == true)

-- no notice (P01): notice required
#guard (noticeRequirementMet { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := (none : Option Nat) } == false)

-- notice lacks content (P02): must state basis and injuries
#guard (noticeRequirementMet { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 100, noticeStatesBasisAndInjuries := false } == false)

-- not required, no notice (P01 P05): no notice required
#guard (noticeRequirementMet { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, defendantFictitiouslyNamed := true, noticeDaysBeforeCommencement := (none : Option Nat) } == true)

-- served 30 days before SOL (P04): within 90 days of expiration
#guard (extensionDays { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 90, limitationDaysRemainingWhenNoticeServed := 30 } == 90)

-- served last day (P04): within 90 days
#guard (extensionDays { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 90, limitationDaysRemainingWhenNoticeServed := 0 } == 90)

-- served 89 days before (P04): within 90 days
#guard (extensionDays { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 90, limitationDaysRemainingWhenNoticeServed := 89 } == 90)

-- served 91 days before (P04): not within 90 days
#guard (extensionDays { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 90, limitationDaysRemainingWhenNoticeServed := 91 } == 0)

-- served 365 days before (P04): not within 90 days
#guard (extensionDays { licensedUnderBPCodeDivision2 := true, negligentActOrOmissionInProfessionalServices := true, proximateCauseOfInjuryOrDeath := true, noticeDaysBeforeCommencement := some 90 } == 0)

-- audit 1 case 0 (whole section): Subdivision (e) makes the whole section, including the 90-day extension in (d), inapplicable to a fictitiously named defendant, so no extension applies.
#guard (extensionDays { provider with defendantFictitiouslyNamed := true, noticeDaysBeforeCommencement := some 100, limitationDaysRemainingWhenNoticeServed := 30 } == 0)

-- audit 1 case 1 (whole section): "The notice" in (d) is the notice required by (a), which exists only for professional-negligence actions against a health care provider. Here the defendant is not a provider and there is no professional negligence, so the section does not reach the case and gives no extension.
#guard (extensionDays { noticeDaysBeforeCommencement := some 100, limitationDaysRemainingWhenNoticeServed := 30 } == 0)

end CaliforniaLaw.CCP.S364

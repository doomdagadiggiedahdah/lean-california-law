/-!
# Code of Civil Procedure § 425.50

Status: **passed**

## The law

Stats. 2015, Ch. 755, Sec. 5 (AB 1521, 2015-16 session). In force from 2015-10-10.

**P01** (a) An allegation of a construction-related accessibility claim in a complaint, as defined in subdivision (a) of Section 55.52 of the Civil Code, shall state facts sufficient to allow a reasonable person to identify the basis of the violation or violations supporting the claim, including all of the following:

**P02** (1) A plain language
explanation of the specific access barrier or barriers the individual encountered, or by which the individual alleges he or she was deterred, with sufficient information about the location of the alleged barrier to enable a reasonable person to identify the access barrier.

**P03** (2) The way in which the barrier denied the individual full and equal use or access, or in which it deterred the individual, on each particular occasion.

**P04** (3) The date or dates of each particular occasion on which the claimant encountered the specific access barrier, or on which he or she was deterred.

**P05** (4) (A) Except in complaints that allege physical injury or damage to property, a complaint filed by or on behalf of a high-frequency litigant shall also state all of the following:

**P06** (i) Whether the complaint is filed by, or on behalf of, a high-frequency litigant.

**P07** (ii) In the case of a high-frequency litigant who is a plaintiff, the number of complaints alleging a construction-related accessibility claim that the high-frequency litigant has filed during the 12 months prior to filing the complaint.

**P08** (iii) In the case of a high-frequency litigant who is a plaintiff, the reason the individual was in the geographic area of the defendant’s business.

**P09** (iv) In the case of a high-frequency litigant who is a plaintiff, the reason why the individual desired to access the defendant’s business, including the specific commercial, business, personal, social, leisure, recreational, or other purpose.

**P10** (B) As used in this section “high-frequency litigant” has the same meaning as set forth in subdivision (b) of Section 425.55.

**P11** (b) (1) A complaint alleging a construction-related accessibility claim, as those terms are defined in subdivision (a) of Section 55.3 of the Civil Code, shall be verified by the plaintiff.

**P12** A complaint filed without verification shall be subject to a motion to strike.

**P13** (2) A complaint alleging a construction-related accessibility claim filed by, or on behalf of, a high-frequency litigant shall state in the caption “ACTION SUBJECT TO THE SUPPLEMENTAL FEE IN GOVERNMENT CODE SECTION 70616.5.”

**P14** (c) A complaint alleging a construction-related accessibility claim shall be signed by at least one attorney of record in the attorney’s individual name, or, if the party is
not represented by an attorney, shall be signed by the party.

**P15** By signing the complaint, the attorney or unrepresented party is certifying that, to the best of the person’s knowledge, information, and belief, formed after an inquiry reasonable under the circumstances, all of the following conditions are met:

**P16** (1) It is not being presented primarily for an improper purpose, such as to harass or to cause unnecessary delay or needless increase in the cost of litigation.

**P17** (2) The claims, defenses, and other legal contentions therein are warranted by existing law or by a nonfrivolous argument for the extension, modification, or reversal of existing law or the establishment of new law.

**P18** (3) The allegations and other factual contentions have evidentiary support or, if specifically so identified, are likely to have evidentiary
support after a reasonable opportunity for further investigation or discovery.

**P19** (4) The denials of factual contentions are warranted on the evidence or, if specifically so identified, are reasonably based on a lack of information or belief.

**P20** (d) A court may, after notice and a reasonable opportunity to respond, determine whether subdivision (c) has been violated and, if so, impose sanctions as provided in Section 128.7 for violations of subdivision (b) of Section 128.7.

**P21** (e) Nothing in this section shall limit the right of a plaintiff to amend a complaint under Section 472, or with leave of the court under Section 473.

**P22** However, an amended pleading alleging a construction-related accessibility claim shall be pled as required by subdivision (a).

**P23** (f) The
determination whether an attorney is a high-frequency litigant shall be made solely on the basis of the verified complaint and any other publicly available documents.

**P24** Notwithstanding any other law, no party to the proceeding may conduct discovery with respect to whether an attorney is a high-frequency litigant.

**P25** (g) This section shall become operative on January 1, 2013.
-/

/-!
## Choices made where the text is open

- The injury or property-damage exception ("Except in complaints that allege physical injury...") is written inside (a)(4)(A). I applied it only there, not to the caption rule in (b)(2). The text of (b)(2) has no such exception.
- Subdivision (a) uses the definition in Civil Code 55.52(a) and subdivision (b)(1) uses 55.3(a). They may differ. I used one header flag for both.
- Subdivision (a) says "including all of the following", so (a)(1) to (a)(3) are treated as required in every accessibility complaint. The header splits (a)(1) into one field covering both the barrier and its location.
- Statements (ii) to (iv) apply "in the case of a high-frequency litigant who is a plaintiff". For a complaint filed on behalf of a litigant who is not the plaintiff, I required only the (i) statement.
- The amended-pleading rule in P22 is applied by treating any complaint, original or amended, the same way.
- The "attorney of record" and "individual name" signing details are one header yes/no field.
- Whether meetsRequirements depends on verification: the header lists (a), (b)(2) and (c) but also says P01-P14, which includes P11.
- Complaint not alleging an accessibility claim (isAccessibilityClaim false): whether meetsRequirements is vacuously true and whether lack of verification matters.
- highFrequencyLitigantIsPlaintiff true while highFrequencyLitigant false: inconsistent facts.
-/

/-!
## Points a checker marked as unclear or missing

- P01 uses the Civil Code 55.52 definition of the claim and P11 uses the 55.3 definition. The model uses a single isAccessibilityClaim flag for both.
- Verification (P11) is not part of meetsRequirements. It is handled separately by subjectToMotionToStrike. So a complaint that is complete but unverified passes meetsRequirements. The docstring limits that function to (a), (b)(2) and the signature in (c), so this is a matter of scope, not a wrong answer.
- P15-P19 (certification), P20 (sanctions), P21-P22 (amendment), P23-P24 (how HFL status is determined, no discovery) and P25 (operative date of 1/1/2013) are not modeled. There is no filing-date fact, so a complaint filed before 2013 cannot be distinguished.
-/

namespace CaliforniaLaw.CCP.S425_50

structure Case where
  /-- True if the complaint alleges a construction-related accessibility claim (P01, P11). -/
  isAccessibilityClaim : Bool := true
  /-- True if the complaint was verified by the plaintiff (P11). -/
  verified : Bool := false
  /-- True if the complaint is filed by or on behalf of a high-frequency litigant (P05, P13). -/
  highFrequencyLitigant : Bool := false
  /-- True if the complaint alleges physical injury or damage to property (P05). -/
  allegesInjuryOrPropertyDamage : Bool := false
  /-- True if the plaintiff is the high-frequency litigant (not just a filer on behalf), which triggers the plaintiff-specific statements (P07-P09). -/
  highFrequencyLitigantIsPlaintiff : Bool := false
  /-- True if it explains the specific access barrier and its location in plain language (P02). -/
  statesBarrier : Bool := false
  /-- True if it states how the barrier denied or deterred full and equal access on each occasion (P03). -/
  statesHowDenied : Bool := false
  /-- True if it states the date of each occasion (P04). -/
  statesDates : Bool := false
  /-- True if it states whether filed by a high-frequency litigant (P06). -/
  statesHflStatus : Bool := false
  /-- True if it states the number of complaints filed in the prior 12 months (P07). -/
  statesPriorComplaintCount : Bool := false
  /-- True if it states why the individual was in the geographic area (P08). -/
  statesReasonInArea : Bool := false
  /-- True if it states why the individual desired to access the business (P09). -/
  statesReasonDesiredAccess : Bool := false
  /-- True if the caption states "ACTION SUBJECT TO THE SUPPLEMENTAL FEE IN GOVERNMENT CODE SECTION 70616.5." (P13). -/
  captionHasFeeNotice : Bool := false
  /-- True if signed by at least one attorney of record in the attorney's individual name, or by the party if unrepresented (P14). -/
  signedProperly : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the extra statements required of a high-frequency litigant's complaint. -/
-- "(4) (A) Except in complaints that allege physical injury or damage to property, a complaint filed by or on behalf of
-- a high-frequency litigant shall also state all of the following: (i) Whether the complaint is filed by, or on behalf
-- of, a high-frequency litigant. (ii)-(iv) In the case of a high-frequency litigant who is a plaintiff, [number of
-- complaints, reason in area, reason desired access]"
def hflStatementsOk (c : Case) : Bool :=
  if c.highFrequencyLitigant && !c.allegesInjuryOrPropertyDamage then
    c.statesHflStatus
      && (!c.highFrequencyLitigantIsPlaintiff
          || (c.statesPriorComplaintCount && c.statesReasonInArea && c.statesReasonDesiredAccess))
  else true

/-- True if the complaint satisfies the pleading content, caption and signature requirements of subdivisions (a), (b)(2) and (c)'s signing rule (P01-P14). Does NOT cover the certification's truth or sanctions. -/
-- "(a) An allegation of a construction-related accessibility claim in a complaint ... shall state facts sufficient ...,
-- including all of the following: (1) ... barrier ... (2) The way in which the barrier denied ... (3) The date or dates ..."
-- "(b)(2) A complaint ... filed by, or on behalf of, a high-frequency litigant shall state in the caption 'ACTION
-- SUBJECT TO THE SUPPLEMENTAL FEE IN GOVERNMENT CODE SECTION 70616.5.'" (the injury exception in (a)(4) is not repeated here)
-- "(c) A complaint ... shall be signed by at least one attorney of record ... or ... by the party."
-- A complaint that is not an accessibility claim is not subject to these rules, so true.
def meetsRequirements (c : Case) : Bool :=
  if !c.isAccessibilityClaim then true
  else c.statesBarrier && c.statesHowDenied && c.statesDates
        && hflStatementsOk c
        && (!c.highFrequencyLitigant || c.captionHasFeeNotice)
        && c.signedProperly

/-- True if the complaint is subject to a motion to strike because it was filed without verification (P11-P12). -/
-- "(b) (1) A complaint alleging a construction-related accessibility claim ... shall be verified by the plaintiff.
-- A complaint filed without verification shall be subject to a motion to strike."
def subjectToMotionToStrike (c : Case) : Bool :=
  c.isAccessibilityClaim && !c.verified

def completeCase : Case :=
  { statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true }

#guard meetsRequirements completeCase == true
#guard meetsRequirements {} == false
#guard meetsRequirements { isAccessibilityClaim := false } == true
#guard meetsRequirements { completeCase with statesDates := false } == false
#guard meetsRequirements { completeCase with statesBarrier := false } == false
#guard meetsRequirements { completeCase with statesHowDenied := false } == false
#guard meetsRequirements { completeCase with signedProperly := false } == false
#guard meetsRequirements { completeCase with highFrequencyLitigant := true } == false
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, statesHflStatus := true, captionHasFeeNotice := true } == true
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, statesHflStatus := true } == false
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, captionHasFeeNotice := true } == false
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, captionHasFeeNotice := true, statesPriorComplaintCount := true, statesReasonInArea := true, statesReasonDesiredAccess := true } == true
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, captionHasFeeNotice := true, statesPriorComplaintCount := true, statesReasonInArea := true } == false
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, allegesInjuryOrPropertyDamage := true, captionHasFeeNotice := true } == true
#guard meetsRequirements { completeCase with highFrequencyLitigant := true, allegesInjuryOrPropertyDamage := true } == false
#guard subjectToMotionToStrike {} == true
#guard subjectToMotionToStrike { verified := true } == false
#guard subjectToMotionToStrike { isAccessibilityClaim := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary complete complaint (P01 P02 P03 P04 P14): all (a) items and signature, not high-frequency
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true} == true)

-- missing barrier (P02): P02 required
#guard (meetsRequirements {verified := true, statesBarrier := false, statesHowDenied := true, statesDates := true, signedProperly := true} == false)

-- missing how denied (P03): P03 required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := false, statesDates := true, signedProperly := true} == false)

-- missing dates (P04): P04 required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := false, signedProperly := true} == false)

-- not signed (P14): must be signed
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := false} == false)

-- HFL plaintiff complete (P05 P06 P07 P08 P09 P13): all items and caption
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, statesPriorComplaintCount := true, statesReasonInArea := true, statesReasonDesiredAccess := true, captionHasFeeNotice := true} == true)

-- HFL plaintiff no caption (P13): caption required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, statesPriorComplaintCount := true, statesReasonInArea := true, statesReasonDesiredAccess := true, captionHasFeeNotice := false} == false)

-- HFL plaintiff no status statement (P06): P06 required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := false, statesPriorComplaintCount := true, statesReasonInArea := true, statesReasonDesiredAccess := true, captionHasFeeNotice := true} == false)

-- HFL plaintiff no prior count (P07): P07 required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, statesPriorComplaintCount := false, statesReasonInArea := true, statesReasonDesiredAccess := true, captionHasFeeNotice := true} == false)

-- HFL plaintiff no reason in area (P08): P08 required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, statesPriorComplaintCount := true, statesReasonInArea := false, statesReasonDesiredAccess := true, captionHasFeeNotice := true} == false)

-- HFL plaintiff no reason for access (P09): P09 required
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, statesHflStatus := true, statesPriorComplaintCount := true, statesReasonInArea := true, statesReasonDesiredAccess := false, captionHasFeeNotice := true} == false)

-- HFL on behalf, no plaintiff items (P06 P07 P13): P07-P09 only for HFL plaintiff
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := false, statesHflStatus := true, captionHasFeeNotice := true} == true)

-- HFL on behalf, no status statement (P06): P06 applies to any HFL complaint
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := false, statesHflStatus := false, captionHasFeeNotice := true} == false)

-- HFL injury, no (4) items, caption (P05 P13): injury complaints excepted from (a)(4)
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, allegesInjuryOrPropertyDamage := true, captionHasFeeNotice := true} == true)

-- HFL injury, all items, no caption (P05 P13): caption rule has no injury exception
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, highFrequencyLitigant := true, highFrequencyLitigantIsPlaintiff := true, allegesInjuryOrPropertyDamage := true, statesHflStatus := true, statesPriorComplaintCount := true, statesReasonInArea := true, statesReasonDesiredAccess := true, captionHasFeeNotice := false} == false)

-- HFL injury, missing dates (P04 P05): injury exception only covers (a)(4)
#guard (meetsRequirements {verified := true, statesBarrier := true, statesHowDenied := true, statesDates := false, signedProperly := true, highFrequencyLitigant := true, allegesInjuryOrPropertyDamage := true, captionHasFeeNotice := true} == false)

-- unverified accessibility complaint (P11 P12): filed without verification
#guard (subjectToMotionToStrike {isAccessibilityClaim := true, verified := false} == true)

-- verified accessibility complaint (P11 P12): verified
#guard (subjectToMotionToStrike {isAccessibilityClaim := true, verified := true} == false)

-- unverified HFL complaint fully pled (P11 P12): other contents don't cure lack of verification
#guard (subjectToMotionToStrike {isAccessibilityClaim := true, verified := false, highFrequencyLitigant := true, statesBarrier := true, statesHowDenied := true, statesDates := true, signedProperly := true, captionHasFeeNotice := true, statesHflStatus := true} == true)

end CaliforniaLaw.CCP.S425_50

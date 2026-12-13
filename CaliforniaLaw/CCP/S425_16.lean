/-!
# Code of Civil Procedure § 425.16

Status: **passed**

## The law

Stats. 2024, Ch. 444, Sec. 1 (SB 577, 2023-24 session). In force from 2025-01-01.

**P01** (a) The Legislature finds and declares that there has been a disturbing increase in lawsuits brought primarily to chill the valid exercise of the constitutional rights of freedom of speech and petition for the redress of grievances.

**P02** The Legislature finds and declares that it is in the public interest to encourage continued participation in matters of public significance, and that this participation should not be chilled through abuse of the judicial process.

**P03** To this end, this section shall be construed broadly.

**P04** (b) (1) A cause of action against a person arising from any act of that person in furtherance of the person’s right of petition or free speech under the United
States Constitution or the California Constitution in connection with a public issue shall be subject to a special motion to strike, unless the court determines that the plaintiff has established that there is a probability that the plaintiff will prevail on the claim.

**P05** (2) In making its determination, the court shall consider the pleadings, and supporting and opposing affidavits stating the facts upon which the liability or defense is based.

**P06** (3) If the court determines that the plaintiff has established a probability that the plaintiff will prevail on the claim, neither that determination nor the fact of that determination shall be admissible in evidence at any later stage of the case, or in any subsequent action, and no burden of proof or degree of proof otherwise applicable
shall be affected by that determination in any later stage of the case or in any subsequent proceeding.

**P07** (c) (1) Except as provided in paragraph (2), in any action subject to subdivision (b), a prevailing defendant on a special motion to strike shall be entitled to recover that defendant’s attorney’s fees and costs.

**P08** If the court finds that a special motion to strike is frivolous or is solely intended to cause unnecessary delay, the court shall award costs and reasonable attorney’s fees to a plaintiff prevailing on the motion, pursuant to Section 128.5.

**P09** (2) A defendant who prevails on a special motion to strike in an action subject to paragraph (1) shall not be entitled to attorney’s fees and costs if that cause of action is brought pursuant to Section 11130, 11130.3,
54960, or 54960.1 of the Government Code, or pursuant to Chapter 2 (commencing with Section 7923.100) of Part 4 of Division 10 of Title 1 of the Government Code.

**P10** Nothing in this paragraph shall be construed to prevent a prevailing defendant from recovering attorney’s fees and costs pursuant to Section 7923.115, 11130.5, or 54960.5 of the Government Code.

**P11** (d) This section shall not apply to any enforcement action brought in the name of the people of the State of California by the Attorney General, Insurance Commissioner, district attorney, or city attorney, acting as a public prosecutor.

**P12** (e) As used in this section, “act in furtherance of a person’s right of petition or free speech under the United States or California Constitution in connection with a public issue” includes: (1) any written
or oral statement or writing made before a legislative, executive, or judicial proceeding, or any other official proceeding authorized by law, (2) any written or oral statement or writing made in connection with an issue under consideration or review by a legislative, executive, or judicial body, or any other official proceeding authorized by law, (3) any written or oral statement or writing made in a place open to the public or a public forum in connection with an issue of public interest, or (4) any other conduct in furtherance of the exercise of the constitutional right of petition or the constitutional right of free speech in connection with a public issue or an issue of public interest.

**P13** (f) The special motion may be filed within 60 days of the service of the complaint or, in the court’s discretion, at any later time upon terms it deems
proper.

**P14** The motion shall be scheduled by the clerk of the court for a hearing not more than 30 days after the service of the motion unless the docket conditions of the court require a later hearing.

**P15** (g) All discovery proceedings in the action shall be stayed upon the filing of a notice of motion made pursuant to this section.

**P16** The stay of discovery shall remain in effect until notice of entry of the order ruling on the motion.

**P17** The court, on noticed motion and for good cause shown, may order that specified discovery be conducted notwithstanding this subdivision.

**P18** (h) For purposes of this section, “complaint” includes “cross-complaint” and “petition,” “plaintiff” includes “cross-complainant” and “petitioner,” and “defendant” includes “cross-defendant” and “respondent.”

**P19** (i) An order granting or denying a special motion to strike shall be appealable under Section 904.1.

**P20** (j) (1) Any party who files a special motion to strike pursuant to this section, and any party who files an opposition to a special motion to strike, shall, promptly upon so filing, transmit to the
Judicial Council, by email or facsimile, a copy of the endorsed, filed caption page of the motion or opposition, a copy of any related notice of appeal or petition for a writ, and a conformed copy of any order issued pursuant to this section, including any order granting or denying a special motion to strike, discovery, or fees.

**P21** (2) The Judicial Council shall maintain a public record of information transmitted pursuant to this subdivision for at least three years, and may store the information on microfilm or other appropriate electronic media.
-/

/-!
## Choices made where the text is open

- P08: I give the plaintiff fees whenever the motion does not succeed and the court finds it frivolous or delay-motivated. The text says "a plaintiff prevailing on the motion"; a motion that fails for a procedural reason (for example a late filing) is treated as one the plaintiff prevailed on.
- P09 only denies fees to a prevailing defendant on the listed Government Code claims; I return no award in that case. Fees under Government Code 7923.115, 11130.5 and 54960.5 are outside the model.
- P13: a motion filed after day 60 only succeeds if the court allowed the late filing; day 60 itself counts as on time. Whether a late-filed but court-allowed motion also counts for the P14 hearing time is not modelled.
- The header has no field for "the court determines" the act is in connection with a public issue; I use the single fact actInFurtheranceOfSpeechOrPetition.
- The motion is struck (succeeds) in my model only when all of: protected act, not a public-prosecutor enforcement action, plaintiff did not show a probability of prevailing, and timely or court-allowed.
- Frivolous motion in a public prosecutor enforcement action: P11 says the section does not apply, so whether P08 fees to plaintiff still follow is unclear.
- Motion found frivolous yet it succeeds: contradictory facts; outcome not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P13 governs filing time, not the merits. The code treats an untimely, unpermitted motion as failing, which is a fair reading. But together with the P08 branch it would then award fees to the plaintiff if the motion was frivolous, which P08 itself allows.
- audit 1 case 0: Reading 1: subdivision (d) takes the whole section, including the P08 fee provision, out of a public-prosecutor enforcement action, so no fee award arises under this section (claim true). Reading 2: P08, unlike P07, is not limited to 'any action subject to subdivision (b)'. A motion filed against an exempt prosecutor action is the classic frivolous motion, so the court 'shall award' fees to the prevailing plaintiff (claim false).
- P10 (a prevailing defendant can still recover fees under Gov. Code 7923.115, 11130.5 or 54960.5) is not modeled. The FeeAward type covers only awards under this section.
- P12 categories (1)-(4) are collapsed into one Bool. Categories (1) and (2) need no separate public-interest showing, and the facts cannot distinguish this.
- P05-P06 and P14-P21 (evidence considered, inadmissibility of the probability finding, hearing scheduling, discovery stay, definitions, appealability, Judicial Council reporting) are not modeled.
-/

namespace CaliforniaLaw.CCP.S425_16

/-- Who receives an award of attorney's fees and costs (CCP 425.16). -/
inductive FeeAward where
  /-- No award under this section. -/
  | none
  /-- P07: mandatory award to the prevailing defendant. -/
  | toDefendant
  /-- P08: award to a plaintiff prevailing on a frivolous or delay-motivated motion. -/
  | toPlaintiff
  deriving DecidableEq, Repr

/-- Facts about a special motion to strike (anti-SLAPP). -/
structure Case where
  /-- P04, P12: true if the cause of action arises from an act of the defendant in furtherance of the right of petition or free speech in connection with a public issue (including the four listed kinds). -/
  actInFurtheranceOfSpeechOrPetition : Bool := false
  /-- P11: true if the action is an enforcement action in the name of the people of California by the Attorney General, Insurance Commissioner, district attorney or city attorney acting as a public prosecutor. -/
  publicProsecutorEnforcement : Bool := false
  /-- P04: true if the court determines the plaintiff established a probability of prevailing on the claim. -/
  plaintiffShowedProbability : Bool := false
  /-- P13: days after service of the complaint on which the motion was filed. -/
  motionFiledDaysAfterService : Nat := 0
  /-- P13: true if the court exercised discretion to allow a later filing on proper terms. -/
  courtAllowedLateFiling : Bool := false
  /-- P08: true if the court finds the motion frivolous or solely intended to cause unnecessary delay. -/
  motionFrivolousOrDelay : Bool := false
  /-- P09: true if the cause of action is brought under Government Code 11130, 11130.3, 54960, 54960.1, or Chapter 2 (commencing with 7923.100) of Part 4 of Division 10 of Title 1. -/
  govCodeOpenMeetingOrRecordsClaim : Bool := false
  deriving DecidableEq, Repr

/-- Whether the special motion to strike succeeds, so the cause of action is struck (P04, P11, P13). Does not cover appeal. -/
/- P04: "A cause of action against a person arising from any act of that person in furtherance of the person's right of petition or free speech ... in connection with a public issue shall be subject to a special motion to strike, unless the court determines that the plaintiff has established that there is a probability that the plaintiff will prevail on the claim."
   P11: "This section shall not apply to any enforcement action brought in the name of the people of the State of California by the Attorney General, Insurance Commissioner, district attorney, or city attorney, acting as a public prosecutor."
   P13: "The special motion may be filed within 60 days of the service of the complaint or, in the court's discretion, at any later time upon terms it deems proper." -/
def motionSucceeds (c : Case) : Bool :=
  c.actInFurtheranceOfSpeechOrPetition && !c.publicProsecutorEnforcement && !c.plaintiffShowedProbability &&
    (decide (c.motionFiledDaysAfterService ≤ 60) || c.courtAllowedLateFiling)

/-- Who is awarded attorney's fees and costs under this section (P07-P10): the defendant if the motion succeeds, unless the claim is a listed Government Code claim; the plaintiff if the motion is denied as frivolous or for delay. Does not cover fees under Government Code 7923.115, 11130.5 or 54960.5. -/
/- P07: "Except as provided in paragraph (2), ... a prevailing defendant on a special motion to strike shall be entitled to recover that defendant's attorney's fees and costs. If the court finds that a special motion to strike is frivolous or is solely intended to cause unnecessary delay, the court shall award costs and reasonable attorney's fees to a plaintiff prevailing on the motion, pursuant to Section 128.5."
   P09: "A defendant who prevails on a special motion to strike ... shall not be entitled to attorney's fees and costs if that cause of action is brought pursuant to Section 11130, 11130.3, 54960, or 54960.1 of the Government Code, or ... Chapter 2 (commencing with Section 7923.100)..."
   Plaintiff prevails on the motion when the motion does not succeed. -/
def feeAward (c : Case) : FeeAward :=
  if motionSucceeds c then
    (if c.govCodeOpenMeetingOrRecordsClaim then FeeAward.none else FeeAward.toDefendant)
  else if c.motionFrivolousOrDelay then FeeAward.toPlaintiff
  else FeeAward.none

#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true } == true
#guard motionSucceeds {} == false
#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true } == false
#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true, publicProsecutorEnforcement := true } == false
#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 60 } == true
#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 61 } == false
#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 61, courtAllowedLateFiling := true } == true
#guard motionSucceeds { actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 59 } == true
#guard feeAward { actInFurtheranceOfSpeechOrPetition := true } == FeeAward.toDefendant
#guard feeAward { actInFurtheranceOfSpeechOrPetition := true, govCodeOpenMeetingOrRecordsClaim := true } == FeeAward.none
#guard feeAward { actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true, motionFrivolousOrDelay := true } == FeeAward.toPlaintiff
#guard feeAward { actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true } == FeeAward.none
#guard feeAward { actInFurtheranceOfSpeechOrPetition := true, motionFrivolousOrDelay := true } == FeeAward.toDefendant
#guard feeAward {} == FeeAward.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- protected act, no probability, day 30 (P04 P13): protected act, plaintiff failed, timely
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 30} == true)

-- filed day 60 (P13): within 60 days
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 60} == true)

-- filed day 59 (P13): within 60 days
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 59} == true)

-- filed day 61 no leave (P13): late without court leave
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 61} == false)

-- filed day 61 with leave (P13): court discretion allows later filing
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 61, courtAllowedLateFiling := true} == true)

-- plaintiff showed probability (P04): probability of prevailing defeats motion
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true, motionFiledDaysAfterService := 30} == false)

-- not protected act (P04): not subject to motion
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := false, motionFiledDaysAfterService := 30} == false)

-- public prosecutor action (P11): section does not apply
#guard (motionSucceeds {actInFurtheranceOfSpeechOrPetition := true, publicProsecutorEnforcement := true, motionFiledDaysAfterService := 30} == false)

-- fees to defendant (P07): prevailing defendant entitled to fees
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 30} == FeeAward.toDefendant)

-- fees to defendant late with leave (P07 P13): motion succeeds, defendant prevails
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 90, courtAllowedLateFiling := true} == FeeAward.toDefendant)

-- gov code claim, defendant wins (P09): no fees for listed Government Code claims
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 30, govCodeOpenMeetingOrRecordsClaim := true} == FeeAward.none)

-- frivolous motion denied (P08): frivolous motion, plaintiff prevails
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true, motionFiledDaysAfterService := 30, motionFrivolousOrDelay := true} == FeeAward.toPlaintiff)

-- frivolous, not protected act (P08): frivolous motion, plaintiff prevails
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := false, motionFiledDaysAfterService := 30, motionFrivolousOrDelay := true} == FeeAward.toPlaintiff)

-- denied not frivolous (P07 P08): no award
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true, motionFiledDaysAfterService := 30} == FeeAward.none)

-- late motion denied not frivolous (P13): motion fails, no frivolousness finding
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, motionFiledDaysAfterService := 61} == FeeAward.none)

-- gov code claim, frivolous denial (P08 P09): P09 limits only defendant fees
#guard (feeAward {actInFurtheranceOfSpeechOrPetition := true, plaintiffShowedProbability := true, motionFiledDaysAfterService := 30, motionFrivolousOrDelay := true, govCodeOpenMeetingOrRecordsClaim := true} == FeeAward.toPlaintiff)

end CaliforniaLaw.CCP.S425_16

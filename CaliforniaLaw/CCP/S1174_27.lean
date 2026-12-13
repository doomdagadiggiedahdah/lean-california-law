/-!
# Code of Civil Procedure § 1174.27

Status: **passed**

## The law

Stats. 2022, Ch. 558, Sec. 3 (SB 1017, 2021-22 session). In force from 2023-01-01.

**P01** (a) This section shall apply to an unlawful detainer proceeding in which all of the following are true:

**P02** (1) The proceeding involves a residential premises.

**P03** (2) The complaint includes a cause of action based on an act of abuse or violence against a tenant, a tenant’s immediate family member, or a tenant’s household member.

**P04** (3) A defendant has invoked paragraph (2) of subdivision (d) of Section 1161.3 as an affirmative defense to the cause of action described in paragraph (2).

**P05** (b) For the purposes of this section, the definitions in subdivision (a) of
Section 1161.3 apply.

**P06** (c) The court shall determine whether there is documentation evidencing abuse or violence against the tenant, the tenant’s immediate family member, or the tenant’s household member.

**P07** (d) If the court determines there is not documentation evidencing abuse or violence against the tenant, the court shall deny the affirmative defense.

**P08** (e) If the court determines that there is documentation evidencing abuse or violence against the tenant, the tenant’s immediate family member, or the tenant’s household member, and the court does not find the defendant raising the affirmative defense guilty of an unlawful detainer on any other grounds, then both of the following:

**P09** (1) The defendant raising the affirmative defense and any other occupant not
found guilty of an unlawful detainer shall not be guilty of an unlawful detainer and shall not be named in any judgment in favor of the landlord.

**P10** (2) The defendant raising the affirmative defense and any other occupant not found guilty of an unlawful detainer shall not be held liable to the landlord for any amount related to the unlawful detainer, including, but not limited to, holdover damages, court costs, lease termination fees, or attorney’s fees.

**P11** (f) (1) If the court makes the determination described in subdivision (e), upon a showing that any other defendant was the perpetrator of the abuse or violence on which the affirmative defense was based and is guilty of an unlawful detainer, the court shall do both of the following:

**P12** (A) Issue a partial eviction ordering the removal of the
perpetrator of abuse or violence and ordering that person be immediately removed and barred from the dwelling unit, but the court shall not order the tenancy terminated.

**P13** (B) Order the landlord to change the locks and to provide the remaining occupants with the new key.

**P14** (2) If a court issues a partial eviction order as described in subparagraph (A) of paragraph (1), then only a defendant found guilty of an unlawful detainer may be liable for holdover damages, court costs, lease termination fees, or attorney’s fees, as applicable.

**P15** (3) If the court makes the determination described in subdivision (e), the court may, upon a showing that any other defendant was the perpetrator of the abuse or violence on which the affirmative defense was based and is guilty of an unlawful detainer, do any of the following:

**P16** (A) Permanently bar the perpetrator of abuse or violence from entering any portion of the residential premises.

**P17** (B) Order as an express condition of the tenancy that the remaining occupants shall not give permission to or invite the perpetrator of abuse or violence to live in the dwelling unit.

**P18** (4) In exercising its discretion under this subdivision, the court shall take into account custody or visitation orders or arrangements and any other factor that may necessitate the temporary reentry of the perpetrator of abuse or violence.

**P19** (g) The Judicial Council shall develop a judgment form for use in a ruling pursuant to subdivision (e) or (f).

**P20** (h) Notwithstanding any other law, a determination
that a person is a perpetrator of abuse or violence under subdivision (e) or (f) shall not constitute a finding that the person is a perpetrator of abuse or violence for any other purposes and shall not be admissible as evidence that the person committed a crime or is a perpetrator of abuse or violence in any other proceeding, including, but not limited to, a civil action or proceeding, a criminal action or proceeding, and a proceeding involving a juvenile for a criminal offense.
-/

/-!
## Choices made where the text is open

- (f)(1) says "the determination described in subdivision (e)". Does that include the condition that the defendant is not guilty on other grounds, or only the documentation finding? I used the whole of (e) (both).
- If documentation exists but the defendant is guilty on other grounds, the section does not say what happens to the defense; I only report guiltyOnOtherGrounds.
- Whether the perpetrator must be a different defendant from the one raising the defense is taken from the header facts (perpetratorShown / perpetratorGuilty).
- Subdivision (a) says "all of the following" and the section also relies on definitions in Section 1161.3(a), which are not available here.
- Partial eviction where documentation is found but the defendant raising the defense is guilty on other grounds: it is unclear whether "the determination described in subdivision (e)" includes the not-guilty condition.
-/

/-!
## Points a checker marked as unclear or missing

- 'the determination described in subdivision (e)' is read as the full (e) condition: documentation found AND the raising defendant not guilty on other grounds. Reading it as only the documentation determination would also be defensible.
- The protections for 'any other occupant not found guilty' (P09/P10), the discretionary orders in (f)(3), and the (f)(2) liability limit are not modeled. The facts cover only the raising defendant and the mandatory (f)(1) orders.
-/

namespace CaliforniaLaw.CCP.S1174_27

/-- Result for the defendant who raised the affirmative defense. -/
inductive Outcome where
  /-- Section does not apply (a condition of subdivision (a) fails). -/
  | notApplicable
  /-- Court denies the affirmative defense (no documentation, subd. (d)). -/
  | defenseDenied
  /-- Defendant guilty of unlawful detainer on other grounds, so the protections of subd. (e) do not apply. -/
  | guiltyOnOtherGrounds
  /-- Defendant not guilty, not named in judgment, not liable for any amount (subd. (e)). -/
  | notGuiltyNotLiable
  deriving DecidableEq, Repr

/-- An unlawful detainer proceeding with a domestic-abuse affirmative defense. -/
structure Case where
  /-- True if the proceeding involves residential premises (P02). -/
  residential : Bool := true
  /-- True if the complaint includes a cause of action based on an act of abuse or violence against a tenant, immediate family member or household member (P03). -/
  complaintBasedOnAbuse : Bool := true
  /-- True if a defendant invoked Section 1161.3(d)(2) as an affirmative defense to that cause of action (P04). -/
  defenseInvoked : Bool := true
  /-- True if the court determines there is documentation evidencing the abuse or violence (P06-P08). -/
  documentationFound : Bool := false
  /-- True if the court finds the defendant raising the defense guilty of unlawful detainer on any other grounds (P08). -/
  guiltyOnOtherGrounds : Bool := false
  /-- True if there is a showing that another defendant was the perpetrator of the abuse on which the defense is based (P11). -/
  perpetratorShown : Bool := false
  /-- True if that perpetrator defendant is guilty of unlawful detainer (P11). -/
  perpetratorGuilty : Bool := false
  deriving DecidableEq, Repr

-- Helper. "This section shall apply to an unlawful detainer proceeding in which all of the
-- following are true: (1) residential premises; (2) complaint includes a cause of action based on
-- an act of abuse or violence ...; (3) A defendant has invoked paragraph (2) of subdivision (d) of
-- Section 1161.3 as an affirmative defense".
def applies (c : Case) : Bool :=
  c.residential && c.complaintBasedOnAbuse && c.defenseInvoked

/-- Outcome for the defendant raising the defense under subdivisions (d) and (e). Does NOT cover orders against the perpetrator. -/
-- (d) "If the court determines there is not documentation evidencing abuse or violence ..., the
-- court shall deny the affirmative defense."
-- (e) "If the court determines that there is documentation ... and the court does not find the
-- defendant raising the affirmative defense guilty of an unlawful detainer on any other grounds,
-- then ... shall not be guilty of an unlawful detainer and shall not be named in any judgment ...
-- shall not be held liable to the landlord for any amount related to the unlawful detainer".
-- If documentation exists but the defendant is guilty on other grounds, the section says nothing
-- more, so the protections of (e) simply do not apply.
def outcome (c : Case) : Outcome :=
  if !applies c then Outcome.notApplicable
  else if !c.documentationFound then Outcome.defenseDenied
  else if c.guiltyOnOtherGrounds then Outcome.guiltyOnOtherGrounds
  else Outcome.notGuiltyNotLiable

/-- Whether the court must issue a partial eviction order removing the perpetrator and barring them from the unit without terminating the tenancy, and order the landlord to change locks (subd. (f)(1), P11-P13). True means required. -/
-- (f)(1) "If the court makes the determination described in subdivision (e), upon a showing that
-- any other defendant was the perpetrator of the abuse or violence on which the affirmative
-- defense was based and is guilty of an unlawful detainer, the court shall ... (A) Issue a
-- partial eviction ... (B) Order the landlord to change the locks".
-- Plainest reading: "the determination described in (e)" is the whole (e) condition, i.e.
-- documentation found and defendant not guilty on other grounds.
def partialEvictionRequired (c : Case) : Bool :=
  outcome c == Outcome.notGuiltyNotLiable && c.perpetratorShown && c.perpetratorGuilty

#guard outcome {} = Outcome.defenseDenied
#guard outcome { documentationFound := true } = Outcome.notGuiltyNotLiable
#guard outcome { documentationFound := true, guiltyOnOtherGrounds := true } = Outcome.guiltyOnOtherGrounds
#guard outcome { residential := false, documentationFound := true } = Outcome.notApplicable
#guard outcome { complaintBasedOnAbuse := false } = Outcome.notApplicable
#guard outcome { defenseInvoked := false, documentationFound := true } = Outcome.notApplicable
#guard partialEvictionRequired { documentationFound := true, perpetratorShown := true, perpetratorGuilty := true } = true
#guard partialEvictionRequired { documentationFound := true, perpetratorShown := true } = false
#guard partialEvictionRequired { documentationFound := true, perpetratorGuilty := true } = false
#guard partialEvictionRequired { perpetratorShown := true, perpetratorGuilty := true } = false
#guard partialEvictionRequired { documentationFound := true, guiltyOnOtherGrounds := true, perpetratorShown := true, perpetratorGuilty := true } = false
#guard partialEvictionRequired { residential := false, documentationFound := true, perpetratorShown := true, perpetratorGuilty := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no documentation (P06 P07): court shall deny the defense
#guard (decide (outcome {} = Outcome.defenseDenied))

-- not residential (P01 P02): section applies only to residential premises
#guard (decide (outcome {residential := false} = Outcome.notApplicable))

-- complaint not based on abuse (P01 P03): condition (a)(2) fails
#guard (decide (outcome {complaintBasedOnAbuse := false} = Outcome.notApplicable))

-- defense not invoked (P01 P04): condition (a)(3) fails
#guard (decide (outcome {defenseInvoked := false} = Outcome.notApplicable))

-- not residential, documentation found (P01 P02): section does not apply
#guard (decide (outcome {residential := false, documentationFound := true} = Outcome.notApplicable))

-- documentation, not guilty otherwise (P08 P09 P10): subdivision (e) protections
#guard (decide (outcome {documentationFound := true} = Outcome.notGuiltyNotLiable))

-- documentation, guilty on other grounds (P08): (e) requires no finding of guilt on other grounds
#guard (decide (outcome {documentationFound := true, guiltyOnOtherGrounds := true} = Outcome.guiltyOnOtherGrounds))

-- no documentation, guilty on other grounds (P07): without documentation court shall deny the defense
#guard (decide (outcome {documentationFound := false, guiltyOnOtherGrounds := true} = Outcome.defenseDenied))

-- partial eviction required (P11 P12 P13): (e) determination plus showing that perpetrator is guilty
#guard (partialEvictionRequired {documentationFound := true, perpetratorShown := true, perpetratorGuilty := true} == true)

-- perpetrator not guilty (P11): perpetrator must be guilty of unlawful detainer
#guard (partialEvictionRequired {documentationFound := true, perpetratorShown := true, perpetratorGuilty := false} == false)

-- perpetrator not shown (P11): showing required
#guard (partialEvictionRequired {documentationFound := true, perpetratorShown := false, perpetratorGuilty := true} == false)

-- no documentation (P07 P11): no (e) determination
#guard (partialEvictionRequired {documentationFound := false, perpetratorShown := true, perpetratorGuilty := true} == false)

-- not residential (P01 P11): section does not apply
#guard (partialEvictionRequired {residential := false, documentationFound := true, perpetratorShown := true, perpetratorGuilty := true} == false)

-- defense not invoked (P04 P11): section does not apply
#guard (partialEvictionRequired {defenseInvoked := false, documentationFound := true, perpetratorShown := true, perpetratorGuilty := true} == false)

-- defaults (P11): no documentation, no perpetrator showing
#guard (partialEvictionRequired {} == false)

end CaliforniaLaw.CCP.S1174_27

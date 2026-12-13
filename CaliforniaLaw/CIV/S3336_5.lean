/-!
# Civil Code § 3336.5

Status: **passed**

## The law

Stats. 2012, Ch. 393, Sec. 2 (SB 1045, 2011-12 session). In force from 2013-01-01.

**P01** (a) (1) Any junk dealer or recycler who possesses a fire hydrant, fire department connection, including, but not limited to, brass fittings and parts, manhole cover or lid or part of that cover or lid, or backflow device or connection to that device or part of that device without a written certification from the agency or utility owning or previously owning the material shall be liable to the agency or utility for the wrongful possession
of that material as provided in subdivision (b).

**P02** (2) A written certification under this subdivision shall be on the agency’s or utility’s letterhead and shall certify both that the agency or utility has sold the material described or is offering the material for sale, salvage, or recycling, and that the person possessing the certification or identified in the certification is authorized to negotiate the sale of that material.

**P03** (b) Except as provided in subdivision (c), a junk dealer or recycler in violation of this section shall be liable to the agency or utility owning or previously owning the prohibited material as described in subdivision (a) for the actual damages incurred by the agency or utility, including the value of the material, the cost of replacing the material, labor costs, and the costs of repairing any damage caused by the removal of the material.

**P04** The court shall
also award exemplary damages of three times the actual damages incurred by the agency or utility, unless the court decides that extenuating circumstances do not justify awarding these exemplary damages.

**P05** (c) (1) A junk dealer or recycler who unknowingly takes possession of one or more of the materials described in subdivision (a) as part of a load of otherwise nonprohibited materials without the written certification described in subdivision (a) shall notify the appropriate law enforcement agency by the end of the next business day upon discovery of the prohibited materials.

**P06** Written confirmation of that notice shall relieve the junk dealer or recycler of liability to the agency or utility for the possession of those materials.

**P07** (2) The following definitions shall apply for purposes of this subdivision:

**P08** (A) “Appropriate law enforcement agency” means, in the case of any material described in subdivision (a) that is located within the territorial limits of an incorporated city, the police chief of the city or his or her designee, or, in the case of any material described in subdivision (a) that is located outside the territorial limits of an incorporated city, the sheriff of the county or his or her designee.

**P09** (B) “Written confirmation” means any confirmation received from the law enforcement agency as electronic mail, facsimile, or other written correspondence, including, but not limited to, a letter delivered in person or by certified mail.

**P10** (d) Nothing in this section is intended to create a basis for liability on the part of the junk dealers and recyclers to third parties for damages or injuries related to or arising from the theft of the materials described in this
section.
-/

/-!
## Choices made where the text is open

- (b) says exemplary damages are awarded "unless the court decides that extenuating circumstances do not justify awarding" them. Read literally this is a double negative. Read as the header does: no exemplary damages when extenuating circumstances justify not awarding them. Please confirm.
- Does relief under (c)(1) need the notice to have been on time, or does any written confirmation relieve? Read as needing unknowing possession, timely notice and confirmation.
- A certification that does not meet the P02 requirements is treated as no certification.
- "Written confirmation ... shall relieve" the dealer of liability for possession: read as removing all liability, including damages.
- A dealer holds a certification that does not meet P02's requirements (no letterhead, etc.): it is unclear whether that counts as being "without a written certification".
- An unknowing possessor notifies law enforcement late but still gets written confirmation: P06 says the confirmation "of that notice" relieves liability, and it is unclear whether a late notice qualifies.
- Written confirmation without a notice flag (`hasWrittenConfirmation` true, `notifiedLawEnforcementOnTime` false): these facts don't fit together.
-/

/-!
## Points a checker marked as unclear or missing

- relief under P06 is made to depend on the notice being timely (end of the next business day, P05). 'Written confirmation of that notice' can fairly be read as referring to the notice P05 requires, including its deadline.
- unknowing possession and 'part of a load of otherwise nonprohibited materials' are merged into one Bool (unknowingPossession). Notice to the correct agency (P08) is likewise merged into notifiedLawEnforcementOnTime. The inputs cannot express these parts separately.
- the P02 elements (letterhead, sold or offered for sale, authority to negotiate) are merged into one Bool, certificationMeetsRequirements.
-/

namespace CaliforniaLaw.CIV.S3336_5

/-- Facts about a junk dealer or recycler possessing regulated material (P01-P10). -/
structure Case where
  /-- The possessor is a junk dealer or recycler (P01). -/
  isJunkDealerOrRecycler : Bool := true
  /-- The possessed material is a fire hydrant, fire department connection (including brass fittings and parts), manhole cover or lid or part, or backflow device or connection or part (P01). -/
  isCoveredMaterial : Bool := true
  /-- The dealer holds a written certification from the owning or previous-owning agency or utility (P01). -/
  hasCertification : Bool := false
  /-- The certification is on the agency's or utility's letterhead, certifies the material was sold or offered for sale, salvage or recycling, and certifies the holder is authorized to negotiate the sale (P02). -/
  certificationMeetsRequirements : Bool := false
  /-- The dealer took possession unknowingly, as part of a load of otherwise nonprohibited materials (P05). -/
  unknowingPossession : Bool := false
  /-- The dealer notified the appropriate law enforcement agency (city police chief inside an incorporated city, otherwise county sheriff) by the end of the next business day after discovery (P05, P08). -/
  notifiedLawEnforcementOnTime : Bool := false
  /-- The dealer holds written confirmation of that notice from the law enforcement agency (P06, P09). -/
  hasWrittenConfirmation : Bool := false
  /-- Actual damages of the agency or utility in cents: value of material, replacement cost, labor, and repair of damage from removal (P03). -/
  actualDamagesCents : Nat := 0
  /-- The court decides extenuating circumstances justify not awarding exemplary damages (P04). -/
  extenuatingCircumstances : Bool := false
  deriving DecidableEq, Repr

/-- Whether the dealer is liable to the agency or utility for wrongful possession (P01, P05-P06). Does not cover liability to third parties, which the section excludes (P10). -/
-- "Any junk dealer or recycler who possesses [covered material] without a written certification from the agency or
-- utility ... shall be liable ... for the wrongful possession". A certification only counts if it meets P02.
-- "(c)(1) A junk dealer or recycler who unknowingly takes possession ... shall notify the appropriate law
-- enforcement agency by the end of the next business day upon discovery ... Written confirmation of that notice
-- shall relieve the junk dealer or recycler of liability". Relief needs: unknowing possession, timely notice, and
-- written confirmation.
def dealerLiable (c : Case) : Bool :=
  c.isJunkDealerOrRecycler && c.isCoveredMaterial &&
  !(c.hasCertification && c.certificationMeetsRequirements) &&
  !(c.unknowingPossession && c.notifiedLawEnforcementOnTime && c.hasWrittenConfirmation)

/-- Total amount in cents the dealer owes the agency or utility: actual damages plus exemplary damages of three times actual damages unless extenuating circumstances; 0 if not liable. -/
-- "(b) ... liable ... for the actual damages incurred ... The court shall also award exemplary damages of three
-- times the actual damages incurred by the agency or utility, unless the court decides that extenuating
-- circumstances do not justify awarding these exemplary damages."
-- Read (as the header does) as: no exemplary damages if extenuating circumstances justify not awarding them.
def totalDamagesCents (c : Case) : Nat :=
  if dealerLiable c then
    c.actualDamagesCents + (if c.extenuatingCircumstances then 0 else 3 * c.actualDamagesCents)
  else 0

#guard dealerLiable {} == true
#guard dealerLiable { hasCertification := true, certificationMeetsRequirements := true } == false
#guard dealerLiable { hasCertification := true } == true
#guard dealerLiable { certificationMeetsRequirements := true } == true
#guard dealerLiable { unknowingPossession := true, notifiedLawEnforcementOnTime := true, hasWrittenConfirmation := true } == false
#guard dealerLiable { unknowingPossession := true, notifiedLawEnforcementOnTime := true } == true
#guard dealerLiable { unknowingPossession := true, hasWrittenConfirmation := true } == true
#guard dealerLiable { notifiedLawEnforcementOnTime := true, hasWrittenConfirmation := true } == true
#guard dealerLiable { isCoveredMaterial := false } == false
#guard dealerLiable { isJunkDealerOrRecycler := false } == false
#guard totalDamagesCents { actualDamagesCents := 100 } == 400
#guard totalDamagesCents { actualDamagesCents := 100, extenuatingCircumstances := true } == 100
#guard totalDamagesCents { actualDamagesCents := 0 } == 0
#guard totalDamagesCents { actualDamagesCents := 100, hasCertification := true, certificationMeetsRequirements := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dealer with covered material, no certification (P01): possession without certification
#guard (dealerLiable {} == true)

-- valid certification (P01 P02): certification excuses possession
#guard (dealerLiable { hasCertification := true, certificationMeetsRequirements := true } == false)

-- not a junk dealer (P01): applies only to junk dealers or recyclers
#guard (dealerLiable { isJunkDealerOrRecycler := false } == false)

-- not covered material (P01): only the listed materials
#guard (dealerLiable { isCoveredMaterial := false } == false)

-- unknowing, notified, confirmed (P05 P06): written confirmation relieves liability
#guard (dealerLiable { unknowingPossession := true, notifiedLawEnforcementOnTime := true, hasWrittenConfirmation := true } == false)

-- unknowing, notified, no confirmation (P05 P06): relief comes from written confirmation
#guard (dealerLiable { unknowingPossession := true, notifiedLawEnforcementOnTime := true, hasWrittenConfirmation := false } == true)

-- unknowing, never notified (P01 P05): no notice, no relief
#guard (dealerLiable { unknowingPossession := true } == true)

-- knowing possession with notice and confirmation (P01 P05 P06): (c) relief is only for unknowing possession
#guard (dealerLiable { unknowingPossession := false, notifiedLawEnforcementOnTime := true, hasWrittenConfirmation := true } == true)

-- treble exemplary added (P03 P04): 10000 actual + 30000 exemplary
#guard (totalDamagesCents { actualDamagesCents := 10000 } == 40000)

-- extenuating circumstances (P03 P04): actual damages only
#guard (totalDamagesCents { actualDamagesCents := 10000, extenuatingCircumstances := true } == 10000)

-- odd amount (P03 P04): 12345 + 37035
#guard (totalDamagesCents { actualDamagesCents := 12345 } == 49380)

-- certified, no damages owed (P01 P03): not liable
#guard (totalDamagesCents { hasCertification := true, certificationMeetsRequirements := true, actualDamagesCents := 10000 } == 0)

-- relieved, no damages owed (P05 P06): relieved of liability
#guard (totalDamagesCents { unknowingPossession := true, notifiedLawEnforcementOnTime := true, hasWrittenConfirmation := true, actualDamagesCents := 5000 } == 0)

-- zero actual damages (P03 P04): three times zero is zero
#guard (totalDamagesCents { actualDamagesCents := 0 } == 0)

-- unknowing without confirmation pays treble (P03 P04 P05): still liable: 200 + 600
#guard (totalDamagesCents { unknowingPossession := true, notifiedLawEnforcementOnTime := true, actualDamagesCents := 200 } == 800)

-- not dealer, no damages (P01 P03): not liable
#guard (totalDamagesCents { isJunkDealerOrRecycler := false, actualDamagesCents := 7000 } == 0)

end CaliforniaLaw.CIV.S3336_5

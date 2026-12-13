/-!
# Civil Code § 1714.29

Status: **passed**

## The law

Stats. 2022, Ch. 586, Sec. 2 (AB 2260, 2021-22 session). In force from 2023-01-01.

**P01** (a) For purposes of this section, “trauma kit” means a first aid response kit that contains at least all of the following:

**P02** (1) One tourniquet endorsed by the Committee on Tactical Combat Casualty Care.

**P03** (2) One bleeding control bandage.

**P04** (3) One pair of nonlatex protective gloves and a marker.

**P05** (4) One pair of scissors.

**P06** (5) Instructional documents developed by the Stop the Bleed national awareness campaign of the United States Department
of Homeland Security or the American College of Surgeons Committee on Trauma, the American Red Cross, the Committee for Tactical Emergency Casualty Care, or any other partner of the United States Department of Defense.

**P07** (b) Medical materials and equipment similar to those described in paragraphs (1) to (4), inclusive, of subdivision (a) and any additional items that are approved by the medical director of the local emergency medical services agency may be included as supplements in addition to the items described in paragraphs (1) to (4), inclusive, of subdivision (a) if they adequately treat a traumatic injury and can be stored in a readily available kit.

**P08** (c) Subdivision (b) of Section 1799.102 of the Health and Safety Code, the “Good Samaritan Law,” applies to any lay
rescuer or person who, in good faith and not for compensation, renders emergency care or treatment by the use of a trauma kit at the scene of an emergency.

**P09** (d) A person who renders emergency care or treatment by the use of a trauma kit at the scene of an emergency and who receives compensation as a result of their employment by a property managing entity, a tenant of a building, or any other private or public employer, but is not compensated to provide emergency medical care, is not providing emergency medical care “for compensation” for purposes of Section 1799.102 of the Health and Safety Code.

**P10** (e) Section 1799.100 of the Health and Safety Code applies to a person or entity that voluntarily, and without expectation and receipt of compensation, does either of the
following:

**P11** (1) Provides training in the use of a trauma kit to provide emergency medical treatment to victims of trauma, including, but not limited to, training in the use of the trauma kit in emergency first care response to an active shooter.

**P12** (2) Certifies persons, other than physicians and surgeons, registered nurses, and licensed vocational nurses, who are trained in the use of a trauma kit to provide emergency medical treatment to victims of trauma.

**P13** (f) This section does not require a property manager or person
employed by a property managing entity to respond to an emergency with the use of trauma kits.
-/

/-!
## Points a checker marked as unclear or missing

- the Good Samaritan coverage (P08-P09), the training/certification coverage (P10-P12) and the no-duty rule (P13) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1714_29

/-- Contents of a first aid response kit (P01-P07). -/
structure Case where
  /-- Number of tourniquets in the kit that are endorsed by the Committee on Tactical Combat Casualty Care (P02). -/
  endorsedTourniquets : Nat := 0
  /-- Number of bleeding control bandages (P03). -/
  bleedingBandages : Nat := 0
  /-- Number of pairs of nonlatex protective gloves (P04). -/
  nonlatexGlovePairs : Nat := 0
  /-- Number of markers (P04). -/
  markers : Nat := 0
  /-- Number of pairs of scissors (P05). -/
  scissorsPairs : Nat := 0
  /-- Whether the kit has instructional documents developed by Stop the Bleed (DHS or American College of Surgeons Committee on Trauma), the American Red Cross, the Committee for Tactical Emergency Casualty Care, or another US Department of Defense partner (P06). -/
  hasInstructionalDocs : Bool := false
  /-- Whether the kit also has extra supplements (P07). Supplements never replace required items and do not stop a kit qualifying. -/
  hasSupplements : Bool := false
  deriving DecidableEq, Repr

/-- Whether the kit is a "trauma kit" under subdivision (a): it has at least every required item (P02-P06). Supplements (P07) do not substitute for required items. Does NOT cover Good Samaritan immunity (P08-P09). -/
/- "'trauma kit' means a first aid response kit that contains at least all of the following:
   (1) One tourniquet endorsed by the Committee on Tactical Combat Casualty Care.
   (2) One bleeding control bandage. (3) One pair of nonlatex protective gloves and a marker.
   (4) One pair of scissors. (5) Instructional documents ..."
   Every item is required (at least one each); supplements are ignored. -/
def isTraumaKit (c : Case) : Bool :=
  decide (c.endorsedTourniquets ≥ 1) &&
  decide (c.bleedingBandages ≥ 1) &&
  decide (c.nonlatexGlovePairs ≥ 1) &&
  decide (c.markers ≥ 1) &&
  decide (c.scissorsPairs ≥ 1) &&
  c.hasInstructionalDocs

def fullKit : Case :=
  { endorsedTourniquets := 1, bleedingBandages := 1, nonlatexGlovePairs := 1,
    markers := 1, scissorsPairs := 1, hasInstructionalDocs := true }

#guard isTraumaKit fullKit == true
#guard isTraumaKit { fullKit with endorsedTourniquets := 0 } == false
#guard isTraumaKit { fullKit with bleedingBandages := 0 } == false
#guard isTraumaKit { fullKit with nonlatexGlovePairs := 0 } == false
#guard isTraumaKit { fullKit with markers := 0 } == false
#guard isTraumaKit { fullKit with scissorsPairs := 0 } == false
#guard isTraumaKit { fullKit with hasInstructionalDocs := false } == false
#guard isTraumaKit { fullKit with endorsedTourniquets := 3, hasSupplements := true } == true
#guard isTraumaKit { hasSupplements := true } == false
#guard isTraumaKit {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete kit (P01 P02 P03 P04 P05 P06): has every required item
#guard (isTraumaKit {endorsedTourniquets := 1, bleedingBandages := 1, nonlatexGlovePairs := 1, markers := 1, scissorsPairs := 1, hasInstructionalDocs := true} == true)

-- no tourniquet (P02): missing endorsed tourniquet
#guard (isTraumaKit {bleedingBandages := 1, nonlatexGlovePairs := 1, markers := 1, scissorsPairs := 1, hasInstructionalDocs := true} == false)

-- no bandage (P03): missing bleeding control bandage
#guard (isTraumaKit {endorsedTourniquets := 1, nonlatexGlovePairs := 1, markers := 1, scissorsPairs := 1, hasInstructionalDocs := true} == false)

-- no gloves (P04): missing gloves
#guard (isTraumaKit {endorsedTourniquets := 1, bleedingBandages := 1, markers := 1, scissorsPairs := 1, hasInstructionalDocs := true} == false)

-- no marker (P04): missing marker
#guard (isTraumaKit {endorsedTourniquets := 1, bleedingBandages := 1, nonlatexGlovePairs := 1, scissorsPairs := 1, hasInstructionalDocs := true} == false)

-- no scissors (P05): missing scissors
#guard (isTraumaKit {endorsedTourniquets := 1, bleedingBandages := 1, nonlatexGlovePairs := 1, markers := 1, hasInstructionalDocs := true} == false)

-- no instructional docs (P06): missing instructional documents
#guard (isTraumaKit {endorsedTourniquets := 1, bleedingBandages := 1, nonlatexGlovePairs := 1, markers := 1, scissorsPairs := 1} == false)

-- more than one of each (P01): at least all required items
#guard (isTraumaKit {endorsedTourniquets := 2, bleedingBandages := 3, nonlatexGlovePairs := 2, markers := 2, scissorsPairs := 2, hasInstructionalDocs := true} == true)

-- complete with supplements (P07): supplements allowed in addition
#guard (isTraumaKit {endorsedTourniquets := 1, bleedingBandages := 1, nonlatexGlovePairs := 1, markers := 1, scissorsPairs := 1, hasInstructionalDocs := true, hasSupplements := true} == true)

-- supplements but no tourniquet (P02 P07): supplements are in addition, not substitutes
#guard (isTraumaKit {bleedingBandages := 1, nonlatexGlovePairs := 1, markers := 1, scissorsPairs := 1, hasInstructionalDocs := true, hasSupplements := true} == false)

-- empty kit (P01): nothing in kit
#guard (isTraumaKit {} == false)

-- only docs and supplements (P01 P07): missing physical items
#guard (isTraumaKit {hasInstructionalDocs := true, hasSupplements := true} == false)

end CaliforniaLaw.CIV.S1714_29

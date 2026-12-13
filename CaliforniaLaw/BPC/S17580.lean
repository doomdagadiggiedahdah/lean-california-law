/-!
# Business and Professions Code § 17580

Status: **passed**

## The law

Stats. 2025, Ch. 67, Sec. 15 (AB 1170, 2025-26 session). In force from 2026-01-01.

**P01** (a) A person who represents in advertising or on the label or container of a consumer good that the consumer good that it manufactures or distributes is not harmful to, or is beneficial to, the natural environment, through the use of such terms as “environmental choice,” “ecologically friendly,” “earth friendly,” “environmentally friendly,” “ecologically sound,” “environmentally sound,” “environmentally safe,” “ecologically safe,” “environmentally lite,” “green product,” or any other like term, or through the use of a chasing arrows symbol or by otherwise directing a consumer to recycle the consumer good, shall maintain in written form in its records all of the following information and documentation supporting the validity of the representation:

**P02** (1) The reasons the
person believes the representation to be true.

**P03** (2) Any significant adverse environmental impacts directly associated with the production, distribution, use, and disposal of the consumer good.

**P04** (3) Any measures that are taken by the person to reduce the environmental impacts directly associated with the production, distribution, and disposal of the consumer good.

**P05** (4) Violations of any federal, state, or local permits directly associated with the production or distribution of the consumer good.

**P06** (5) Whether, if applicable, the consumer good conforms with the uniform standards contained in the Federal Trade Commission Guidelines for Environmental Marketing Claims for the use of the terms “recycled,” “recyclable,” “biodegradable,” “photodegradable,” or “ozone
friendly.”

**P07** (6) If the person uses the term “recyclable,” uses a chasing arrows symbol, or otherwise directs a consumer to recycle the consumer good, whether the consumer good meets all of the criteria for statewide recyclability pursuant to subdivision (d) of Section 42355.51 of the Public Resources Code.

**P08** (b) Information and documentation maintained pursuant to this section shall be furnished to any member of the public upon request.

**P09** (c) For purposes of this section, a wholesaler or retailer who does not initiate a representation by advertising or by placing the representation on a package shall not be deemed to have made the representation.

**P10** (d) It is the intent of the Legislature that the information and documentation supporting the validity of the
representation maintained under this section shall be fully disclosed to the public, within the limits of all applicable laws.

**P11** (e) For purposes of this section, displaying a chasing arrows symbol or otherwise directing a consumer to recycle a consumer good shall not be considered misleading pursuant to Section 17580.5 or Section 42355.51 of the Public Resources Code if either of the following applies:

**P12** (1) The consumer good is required by any federal or California law or regulation to display a chasing arrows symbol, including, but not limited to, Section 103(b)(1) of the federal Mercury-Containing and Rechargeable Battery Management Act (42 U.S.C.

**P13** Sec. 14322(b)(1)) and Section 25215.65 of the Health and Safety Code.

**P14** (2) The consumer good is a beverage container subject to the California Beverage Container Recycling
and Litter Reduction Act (Division 12.1 (commencing with Section 14500) of the Public Resources Code).

**P15** (f) For purposes of this section, “chasing arrows symbol” means an equilateral triangle, formed by three arrows curved at their midpoints, depicting a clockwise path, with a short gap separating the apex of each arrow from the base of the adjacent arrow. “Chasing arrows symbol” also includes variants of that symbol that are likely to be interpreted by a consumer as an implication of recyclability, including, but not limited to, one or more arrows arranged in a circular pattern or around a globe.

**P16** (g) For purposes of this section, a direction to a consumer to properly dispose of or otherwise properly handle a consumer good at the end of its useful life shall not be considered “otherwise directing a consumer to recycle a consumer good” pursuant to subdivision (a) if both of the
following requirements are met:

**P17** (1) The consumer good is subject to any of the following programs:

**P18** (A) Chapter 20 (commencing with Section 42970) of Part 3 of Division 30 of the Public Resources Code relating to product stewardship for carpets.

**P19** (B) The Used Mattress Recovery and Recycling Act (Chapter 21 (commencing with Section 42985) of Part 3 of Division 30 of the Public Resources Code).

**P20** (C) The California Tire Recycling Act (Chapter 17 (commencing with Section 42860) of Part 3 of Division 30 of the Public Resources Code).

**P21** (D) The Electronic Waste Recycling Act of 2003 (Chapter 8.5 (commencing with Section 42460) of Part 3 of Division 30 of the Public Resources Code).

**P22** (E) Article 10.3 (commencing with Section 25214.9) of Chapter 6.5 of Division 20 of the Health and Safety Code relating to electronic waste.

**P23** (F) The Rechargeable Battery Recycling Act of 2006 (Chapter 8.4 (commencing with Section 42451) of Part 3 of Division 30 of the Public Resources Code).

**P24** (G) The Cell Phone Recycling Act of 2004 (Chapter 8.7 (commencing with Section 42490) of Part 3 of Division 30 of the Public Resources Code).

**P25** (H) The paint product recovery program established pursuant to Chapter 5 (commencing with Section 48700) of Part 7 of Division 30 of the Public Resources Code.

**P26** (I) The Mercury Thermostat Collection Act of 2001 (Article 10.2.2 (commencing with Section 25214.8.10) of
Chapter 6.5 of Division 20 of the Health and Safety Code).

**P27** (J) The Lead-Acid Battery Recycling Act of 2016 (Article 10.5 (commencing with Section 25215) of Chapter 6.5 of Division 20 of the Health and Safety Code).

**P28** (2) The direction to the consumer accurately instructs the consumer to dispose of the consumer good through participation in, and consistent with, one of the programs identified in paragraph (1) as that program applies to the consumer good.

**P29** (h) For purposes of this section, directing a consumer to compost or properly dispose of a consumer good through an organics recycling program shall not be considered “otherwise directing a consumer to recycle a consumer good” pursuant to subdivision (a).
-/

/-!
## Choices made where the text is open

- Does the duty arise from a chasing arrows symbol or a recycle direction alone, without any "environmental" term? I read P01 as yes (the "or through" wording); the header field makes_environmental_representation covers only the terms.
- A wholesaler or retailer who initiated the representation: I treat it as bound by the duty only if manufactures_or_distributes is also true, since P01 refers to a good "that it manufactures or distributes".
- The chasing arrows exemptions (P11 to P14) are taken to affect only "misleading" findings, not the record duty, as the header says.
- The header has no fact for whether a listed-program direction is a "proper disposal" direction separately from "subject to a listed program"; I used direction_is_proper_disposal, subject_to_listed_program and direction_accurate_per_program together (P16 to P28).
- P16/P28: a direction that accurately follows a listed program but is not framed as a "proper disposal/handling" direction (direction_is_proper_disposal false) — whether (g) still applies is unclear; left out.
- P01/P09: a manufacturer that is not a wholesaler or retailer with initiated_representation false — the section's "initiate" limitation addresses only wholesalers and retailers; left out.
- P09: a retailer who does not manufacture or distribute (manufactures_or_distributes false) but initiated a representation — left out.
-/

/-!
## Points a checker marked as unclear or missing

- Using the term 'recyclable' alone, with makes_environmental_representation false, gives no duty. Whether 'recyclable' is an 'other like term' under P01 is left to the caller through makes_environmental_representation, which is a fair split.
- The P11-P14 'not misleading' safe harbor and the P08 disclosure duty are not modeled by any function.
-/

namespace CaliforniaLaw.BPC.S17580

/-- Facts about one consumer good and the representations made about it (BPC 17580). -/
structure Case where
  /-- The person manufactures or distributes the consumer good (P01). -/
  manufactures_or_distributes : Bool := false
  /-- The person is a wholesaler or retailer (P09). -/
  is_wholesaler_or_retailer : Bool := false
  /-- The person itself initiated the representation by advertising or by placing it on the label, container or package (P09). False if it merely resold goods already carrying it. -/
  initiated_representation : Bool := false
  /-- Represents, in advertising or on the label/container, that the good is not harmful to or is beneficial to the natural environment, using terms such as "environmentally friendly", "green product" or like terms (P01). -/
  makes_environmental_representation : Bool := false
  /-- The good displays a chasing arrows symbol, including variants likely to be read as implying recyclability, such as arrows in a circle or around a globe (P01, P15). -/
  displays_chasing_arrows : Bool := false
  /-- Otherwise directs a consumer to recycle the good, before applying the exclusions in P16 to P29 (P01). -/
  directs_consumer_to_recycle : Bool := false
  /-- The good is required by federal or California law or regulation to display a chasing arrows symbol (P11, P12, P13). -/
  law_requires_chasing_arrows : Bool := false
  /-- The good is a beverage container subject to the California Beverage Container Recycling and Litter Reduction Act (P14). -/
  is_regulated_beverage_container : Bool := false
  /-- The good is subject to one of the listed programs: carpets, mattresses, tires, e-waste (both acts), rechargeable batteries, cell phones, paint, mercury thermostats, lead-acid batteries (P17 to P27). -/
  subject_to_listed_program : Bool := false
  /-- The direction accurately instructs the consumer to dispose of the good through participation in, and consistent with, that listed program (P28). -/
  direction_accurate_per_program : Bool := false
  /-- The direction is only to properly dispose of or handle the good at the end of its useful life (P16). -/
  direction_is_proper_disposal : Bool := false
  /-- The direction is to compost or properly dispose of the good through an organics recycling program (P29). -/
  direction_is_organics_recycling : Bool := false
  /-- The representation uses the term "recyclable" (P07). -/
  uses_term_recyclable : Bool := false
  /-- The representation uses one of the FTC-Guides terms "recycled", "recyclable", "biodegradable", "photodegradable" or "ozone friendly", so that the FTC conformity item applies (P06). -/
  uses_ftc_guide_term : Bool := false
  deriving DecidableEq, Repr

-- Helper. "a direction to a consumer to properly dispose of ... shall not be considered
-- 'otherwise directing a consumer to recycle' ... if both of the following requirements are
-- met: (1) subject to [a listed program]; (2) the direction accurately instructs ..." (P16-P28)
-- and "(h) directing a consumer to compost or properly dispose ... through an organics
-- recycling program shall not be considered 'otherwise directing a consumer to recycle'" (P29).
def effectiveDirection (c : Case) : Bool :=
  c.directs_consumer_to_recycle &&
    !(c.direction_is_proper_disposal && c.subject_to_listed_program && c.direction_accurate_per_program) &&
    !c.direction_is_organics_recycling

/-- Whether the person must keep written records supporting the representation (P01 with exclusions P09, P16, P28, P29).
True means the duty applies. It does NOT cover whether the representation is misleading under BPC 17580.5, and the exemptions in P11 to P14 only concern "misleading", not this duty. -/
-- "A person who represents in advertising or on the label or container of a consumer good
-- that the consumer good that it manufactures or distributes is not harmful to, or is
-- beneficial to, the natural environment, through the use of such terms as ... or through the
-- use of a chasing arrows symbol or by otherwise directing a consumer to recycle ... shall
-- maintain in written form in its records ..."
-- "(c) ... a wholesaler or retailer who does not initiate a representation by advertising or
-- by placing the representation on a package shall not be deemed to have made the representation."
def must_maintain_records (c : Case) : Bool :=
  c.manufactures_or_distributes &&
    !(c.is_wholesaler_or_retailer && !c.initiated_representation) &&
    (c.makes_environmental_representation || c.displays_chasing_arrows || effectiveDirection c)

/-- How many of the six categories of documentation (P02 to P07) the person must keep. Zero if no duty applies.
Items 1 to 4 always count when the duty applies. Item 5 counts if an FTC-Guides term is used. Item 6 counts if the term "recyclable" is used, or a chasing arrows symbol is displayed, or the consumer is directed to recycle (after the P16 to P29 exclusions).
It does NOT cover what the records say. -/
-- Items (1)-(4): reasons, adverse impacts, measures, permit violations.
-- (5) "Whether, if applicable, the consumer good conforms with the uniform standards ... FTC".
-- (6) "If the person uses the term 'recyclable,' uses a chasing arrows symbol, or otherwise
-- directs a consumer to recycle the consumer good, whether [it meets] criteria for statewide recyclability".
def required_record_categories (c : Case) : Nat :=
  if must_maintain_records c then
    4 + (if c.uses_ftc_guide_term then 1 else 0)
      + (if c.uses_term_recyclable || c.displays_chasing_arrows || effectiveDirection c then 1 else 0)
  else 0

#guard must_maintain_records ({ manufactures_or_distributes := true, makes_environmental_representation := true } : Case) = true
#guard must_maintain_records ({ makes_environmental_representation := true } : Case) = false
#guard must_maintain_records ({ manufactures_or_distributes := true, is_wholesaler_or_retailer := true, makes_environmental_representation := true } : Case) = false
#guard must_maintain_records ({ manufactures_or_distributes := true, is_wholesaler_or_retailer := true, initiated_representation := true, makes_environmental_representation := true } : Case) = true
#guard must_maintain_records ({ manufactures_or_distributes := true, displays_chasing_arrows := true } : Case) = true
#guard must_maintain_records ({ manufactures_or_distributes := true, directs_consumer_to_recycle := true, direction_is_proper_disposal := true, subject_to_listed_program := true, direction_accurate_per_program := true } : Case) = false
#guard must_maintain_records ({ manufactures_or_distributes := true, directs_consumer_to_recycle := true, direction_is_proper_disposal := true, subject_to_listed_program := true, direction_accurate_per_program := false } : Case) = true
#guard must_maintain_records ({ manufactures_or_distributes := true, directs_consumer_to_recycle := true, direction_is_organics_recycling := true } : Case) = false
#guard must_maintain_records ({ manufactures_or_distributes := true, displays_chasing_arrows := true, law_requires_chasing_arrows := true } : Case) = true
#guard required_record_categories ({ manufactures_or_distributes := true, makes_environmental_representation := true } : Case) = 4
#guard required_record_categories ({ manufactures_or_distributes := true, makes_environmental_representation := true, uses_ftc_guide_term := true } : Case) = 5
#guard required_record_categories ({ manufactures_or_distributes := true, makes_environmental_representation := true, uses_ftc_guide_term := true, uses_term_recyclable := true } : Case) = 6
#guard required_record_categories ({ manufactures_or_distributes := true, displays_chasing_arrows := true } : Case) = 5
#guard required_record_categories ({ is_wholesaler_or_retailer := true, manufactures_or_distributes := true, makes_environmental_representation := true, uses_term_recyclable := true } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- env term only (P01): environmental representation triggers duty
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true, makes_environmental_representation := true} == true)

-- env term only, categories (P01 P02 P03 P04 P05): items 1-4 only
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, makes_environmental_representation := true} == 4)

-- env term plus biodegradable (P01 P06): items 1-5
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, makes_environmental_representation := true, uses_ftc_guide_term := true} == 5)

-- chasing arrows only (P01 P07 P15): items 1-4 and 6
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, displays_chasing_arrows := true} == 5)

-- recyclable term with arrows (P01 P06 P07): all six
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, makes_environmental_representation := true, uses_term_recyclable := true, uses_ftc_guide_term := true, displays_chasing_arrows := true} == 6)

-- directs to recycle, no exclusion (P01 P07): duty, item 6 applies
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, directs_consumer_to_recycle := true} == 5)

-- program-accurate disposal direction (P01 P16 P17 P28): not 'otherwise directing to recycle'
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true, directs_consumer_to_recycle := true, direction_is_proper_disposal := true, subject_to_listed_program := true, direction_accurate_per_program := true} == false)

-- program-accurate disposal direction, categories (P16 P28): no duty
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, directs_consumer_to_recycle := true, direction_is_proper_disposal := true, subject_to_listed_program := true, direction_accurate_per_program := true} == 0)

-- disposal direction, inaccurate (P16 P28): both requirements of (g) needed
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true, directs_consumer_to_recycle := true, direction_is_proper_disposal := true, subject_to_listed_program := true, direction_accurate_per_program := false} == true)

-- disposal direction, no listed program (P16 P17): both requirements of (g) needed
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true, directs_consumer_to_recycle := true, direction_is_proper_disposal := true, subject_to_listed_program := false, direction_accurate_per_program := true} == true)

-- organics direction (P29): (h) excludes
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true, directs_consumer_to_recycle := true, direction_is_organics_recycling := true} == false)

-- env term plus organics direction (P01 P29 P07): duty via env term; item 6 not triggered
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, makes_environmental_representation := true, directs_consumer_to_recycle := true, direction_is_organics_recycling := true} == 4)

-- arrows plus excluded direction (P01 P07 P29): arrows trigger item 6
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, displays_chasing_arrows := true, directs_consumer_to_recycle := true, direction_is_organics_recycling := true} == 5)

-- retailer did not initiate (P09): not deemed to have made representation
#guard (must_maintain_records {manufactures_or_distributes := true, is_wholesaler_or_retailer := true, initiated_representation := false, makes_environmental_representation := true} == false)

-- retailer did not initiate, categories (P09): no duty
#guard (required_record_categories {manufactures_or_distributes := true, is_wholesaler_or_retailer := true, initiated_representation := false, displays_chasing_arrows := true, uses_ftc_guide_term := true} == 0)

-- retailer initiated (P01 P09): initiated, so made representation
#guard (must_maintain_records {manufactures_or_distributes := true, is_wholesaler_or_retailer := true, initiated_representation := true, makes_environmental_representation := true} == true)

-- no representation (P01): nothing triggers
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true} == false)

-- law requires arrows (P01 P11 P12): (e) concerns only 'misleading', not record duty
#guard (required_record_categories {manufactures_or_distributes := true, initiated_representation := true, displays_chasing_arrows := true, law_requires_chasing_arrows := true} == 5)

-- beverage container arrows (P01 P11 P14): (e) does not remove the duty
#guard (must_maintain_records {manufactures_or_distributes := true, initiated_representation := true, displays_chasing_arrows := true, is_regulated_beverage_container := true} == true)

-- does not make or distribute (P01): good must be one it manufactures or distributes
#guard (must_maintain_records {manufactures_or_distributes := false, initiated_representation := true, makes_environmental_representation := true} == false)

end CaliforniaLaw.BPC.S17580

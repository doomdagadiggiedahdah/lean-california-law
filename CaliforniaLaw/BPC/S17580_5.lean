/-!
# Business and Professions Code § 17580.5

Status: **passed**

## The law

Stats. 2021, Ch. 507, Sec. 2 (SB 343, 2021-22 session). In force from 2022-01-01.

**P01** (a) It is unlawful for a person to make an untruthful, deceptive, or misleading environmental marketing claim, whether explicit or implied.

**P02** For the purpose of this section, “environmental marketing claim” shall include any claim contained in the “Guides for the Use of Environmental Marketing Claims” published by the Federal Trade Commission.

**P03** (b) (1) It shall be a defense to any suit or complaint brought under this section that the person’s environmental marketing claims conform to the standards or are consistent with the examples contained in the “Guides for the Use of Environmental Marketing Claims” published by the Federal Trade Commission.

**P04** (2) Paragraph (1) does not apply to either of the following:

**P05** (A) Claims for violations of subdivision (d) of Section 18015 of the Public Resources Code.

**P06** (B) Claims for violations of paragraph (1) of subdivision (b) of Section 42355.51 of the Public Resources Code.
-/

/-!
## Choices made where the text is open

- Does "ftc_defense_available" mean only "the defense may be raised" (not excluded by P05/P06), or "the defense succeeds" (claim also conforms to the FTC Guides)? I chose the second: conforms and not excluded.
- Whether a claim in the FTC Guides that is itself not a "claim" in ordinary sense is covered is left to the court; modelled only as an input fact.
- P03: whether the defense counts as "available" when the claim does not actually conform to the FTC Guides (conforms_to_ftc_guides false, no PRC violation) is unclear — availability vs. success; left out.
- P05/P06: the "claims for violations" exclusion refers to the claim in the suit; whether a marketing claim violating those PRC provisions in a suit brought on other grounds loses the defense is not settled; only cases with the PRC flag and conformity together were used.
-/

/-!
## Points a checker marked as unclear or missing

- P03 refers to the person's 'claims' (plural) conforming; the code models one claim's conformity as one Bool, which is a fair reading.
- There is no combined 'liable after defense' function; a caller must combine claim_is_unlawful and ftc_defense_available.
-/

namespace CaliforniaLaw.BPC.S17580_5

/-- Facts about an environmental marketing claim (BPC 17580.5). -/
structure Case where
  /-- The person made an environmental marketing claim, including any claim in the FTC "Guides for the Use of Environmental Marketing Claims" (P01, P02). -/
  made_environmental_marketing_claim : Bool := false
  /-- The claim, explicit or implied, is untruthful, deceptive or misleading (P01). One yes/no question left to the court. -/
  claim_untruthful_deceptive_or_misleading : Bool := false
  /-- The claim conforms to the standards or is consistent with the examples in the FTC Guides (P03). -/
  conforms_to_ftc_guides : Bool := false
  /-- The claim is a violation of Public Resources Code 18015(d) (P05). -/
  violates_prc_18015_d : Bool := false
  /-- The claim is a violation of Public Resources Code 42355.51(b)(1) (P06). -/
  violates_prc_42355_51_b_1 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claim is unlawful under subdivision (a) before any defense (P01). It does NOT cover penalties. -/
-- "It is unlawful for a person to make an untruthful, deceptive, or misleading
-- environmental marketing claim, whether explicit or implied." P02 widens "environmental
-- marketing claim" to include FTC Guide claims; that is carried by the input fact.
def claim_is_unlawful (c : Case) : Bool :=
  c.made_environmental_marketing_claim && c.claim_untruthful_deceptive_or_misleading

/-- Whether the FTC Guides conformity defense is available in a suit or complaint under this section (P03, P04 to P06).
Not available for the two Public Resources Code claims. It does NOT say whether the claim is otherwise unlawful. -/
-- "It shall be a defense ... that the person's environmental marketing claims conform to
-- the standards or are consistent with the examples contained in the [FTC Guides]."
-- "Paragraph (1) does not apply to either of the following: (A) ... 18015 (d) ... (B) ... 42355.51 (b)(1)".
-- Reading chosen: defense holds when the claim conforms AND neither exclusion applies.
def ftc_defense_available (c : Case) : Bool :=
  c.conforms_to_ftc_guides && !(c.violates_prc_18015_d || c.violates_prc_42355_51_b_1)

#guard claim_is_unlawful ({ made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true } : Case) = true
#guard claim_is_unlawful ({ made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := false } : Case) = false
#guard claim_is_unlawful ({ made_environmental_marketing_claim := false, claim_untruthful_deceptive_or_misleading := true } : Case) = false
#guard claim_is_unlawful ({} : Case) = false
#guard ftc_defense_available ({ conforms_to_ftc_guides := true } : Case) = true
#guard ftc_defense_available ({ conforms_to_ftc_guides := false } : Case) = false
#guard ftc_defense_available ({ conforms_to_ftc_guides := true, violates_prc_18015_d := true } : Case) = false
#guard ftc_defense_available ({ conforms_to_ftc_guides := true, violates_prc_42355_51_b_1 := true } : Case) = false
#guard ftc_defense_available ({ conforms_to_ftc_guides := true, violates_prc_18015_d := true, violates_prc_42355_51_b_1 := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- misleading claim (P01): untruthful environmental marketing claim is unlawful
#guard (claim_is_unlawful {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true} == true)

-- truthful claim (P01): not untruthful/misleading
#guard (claim_is_unlawful {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := false} == false)

-- no claim made (P01): no environmental marketing claim
#guard (claim_is_unlawful {made_environmental_marketing_claim := false, claim_untruthful_deceptive_or_misleading := true} == false)

-- defaults unlawful (P01): nothing
#guard (claim_is_unlawful {} == false)

-- misleading but conforms to FTC (P01 P03): unlawfulness is before any defense
#guard (claim_is_unlawful {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true} == true)

-- misleading, violates 42355.51 (P01): still misleading claim
#guard (claim_is_unlawful {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, violates_prc_42355_51_b_1 := true} == true)

-- defense, conforms, no PRC (P03): conformity is a defense
#guard (ftc_defense_available {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true} == true)

-- defense, 18015(d) claim (P04 P05): (b)(1) does not apply to 18015(d) claims
#guard (ftc_defense_available {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true, violates_prc_18015_d := true} == false)

-- defense, 42355.51(b)(1) claim (P04 P06): (b)(1) does not apply
#guard (ftc_defense_available {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true, violates_prc_42355_51_b_1 := true} == false)

-- defense, both PRC claims (P04 P05 P06): neither allows defense
#guard (ftc_defense_available {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true, violates_prc_18015_d := true, violates_prc_42355_51_b_1 := true} == false)

-- unlawful and defense together (P01 P03): unlawful before defense, defense available
#guard (claim_is_unlawful {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true} && ftc_defense_available {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true})

-- 18015 claim, unlawful, no defense (P01 P05): unlawful and defense excluded
#guard (claim_is_unlawful {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true, violates_prc_18015_d := true} && !ftc_defense_available {made_environmental_marketing_claim := true, claim_untruthful_deceptive_or_misleading := true, conforms_to_ftc_guides := true, violates_prc_18015_d := true})

end CaliforniaLaw.BPC.S17580_5

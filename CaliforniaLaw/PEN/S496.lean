/-!
# Penal Code § 496

Status: **passed**

## The law

Amended November 4, 2014, by initiative Proposition 47, Sec. 9.. In force from between 2014-11-04 and 2014-12-24 (exact day not in files).

**P01** (a) Every person who buys or receives any property that has been stolen or that has been obtained in any manner constituting theft or extortion, knowing the property to be so stolen or obtained, or who conceals, sells, withholds, or aids in concealing, selling, or withholding any property from the owner, knowing the property to be so stolen or obtained, shall be punished by imprisonment in a county jail for not more than one year, or
imprisonment pursuant to subdivision (h) of Section 1170.

**P02** However, if the value of the property does not exceed nine hundred fifty dollars ($950), the offense shall be a misdemeanor, punishable only by imprisonment in a county jail not exceeding one year, if such person has no prior convictions for an offense specified in clause (iv) of subparagraph (C) of paragraph (2) of subdivision (e) of Section 667 or for an offense requiring registration pursuant to subdivision (c) of Section 290.

**P03** A principal in the actual theft of the property may be convicted pursuant to this section.

**P04** However, no person may be convicted both pursuant to this section and of the theft of the same property.

**P05** (b) Every swap meet vendor, as defined in Section 21661 of the Business and Professions Code, and every person whose principal business is dealing in, or collecting, merchandise or personal property, and every agent, employee,
or representative of that person, who buys or receives any property of a value in excess of nine hundred fifty dollars ($950) that has been stolen or obtained in any manner constituting theft or extortion, under circumstances that should cause the person, agent, employee, or representative to make reasonable inquiry to ascertain that the person from whom the property was bought or received had the legal right to sell or deliver it, without making a reasonable inquiry, shall be punished by imprisonment in a county jail for not more than one year, or imprisonment pursuant to subdivision (h) of Section 1170.

**P06** Every swap meet vendor, as defined in Section 21661 of the Business and Professions Code, and every person whose principal business is dealing in, or collecting, merchandise or personal property, and every agent, employee, or representative of that person, who buys or receives any property of a value of nine hundred fifty dollars ($950) or less that has been stolen
or obtained in any manner constituting theft or extortion, under circumstances that should cause the person, agent, employee, or representative to make reasonable inquiry to ascertain that the person from whom the property was bought or received had the legal right to sell or deliver it, without making a reasonable inquiry, shall be guilty of a misdemeanor.

**P07** (c) Any person who has been injured by a violation of subdivision (a) or (b) may bring an action for three times the amount of actual damages, if any, sustained by the plaintiff, costs of suit, and reasonable attorney’s fees.

**P08** (d) Notwithstanding Section 664, any attempt to commit any act prohibited by this section, except an offense specified in the accusatory pleading as a misdemeanor, is punishable by imprisonment in a county jail for not more than one year, or by imprisonment pursuant to subdivision (h) of Section
1170.
-/

/-!
## Choices made where the text is open

- Attempt under (d): which elements does an attempt need? I required stolen property and knowledge, but not that the property was actually handled.
- Attempt pleaded as a misdemeanor: (d) excludes it from its own penalty, but the text does not say what applies instead (Section 664 is outside this section). I classed it as misdemeanorOnly.
- If a person meets both (a) and (b), I took the heavier outcome. The text does not say how the two interact.
- (b) has no knowledge element and no prior-conviction carve-out; I applied it as written (over $950 is jail or 1170(h), $950 or less is a misdemeanor).
- P04 bars conviction under this section if the person is also convicted of theft of the same property. I returned noOffense in that case. It is unclear whether the bar affects only this section's conviction or also an attempt.
- Header: no fact says whether the prior conviction in (a) applies for an attempt, or whether treble damages are available for an attempt. I did not model either.
- An attempt (P08) involving property of $950 or less, with no disqualifying prior and not pleaded as a misdemeanor: P08 says any attempt is punishable by jail or 1170(h), but whether that overrides the misdemeanor-only rule of P02 for the completed offense is open to debate; it is also unclear how the other fields should be set for an attempt.
- An attempt that is pleaded as a misdemeanor: P08 does not say what punishment then applies.
- A dealer who also knew the property was stolen, with value of $950 or less and a disqualifying prior: (a) and (b) give different outcomes.
- Whether P04 (no double conviction with theft) also bars (b) convictions, or only (a).
-/

/-!
## Points a checker marked as unclear or missing

- under (d), the code treats an attempt as an offense only when the person knew the property was stolen. 'Any attempt to commit any act prohibited by this section' could literally include attempting the dealer offense in (b), which has no knowledge element. Requiring knowledge is a defensible reading, because an attempt needs intent.
- P04 (no double conviction) is modeled as noOffense whenever the person is also convicted of the theft. That is a fair simplification.
- an attempt where the property was not actually stolen (for example, a sting) but the person believed it was cannot be expressed, because the code requires propertyStolen and knew. That can change the answer for (d).
-/

namespace CaliforniaLaw.PEN.S496

/-- Facts about receiving or concealing stolen property (PEN 496). -/
structure Case where
  /-- Person bought, received, concealed, sold, withheld, or aided in concealing/selling/withholding property (P01). -/
  handledProperty : Bool := false
  /-- The property was stolen or obtained by theft or extortion (P01). -/
  propertyStolen : Bool := false
  /-- Person knew the property was stolen or so obtained (P01). -/
  knew : Bool := false
  /-- Value of the property in cents (P02, P05, P06). $950 is 95000. -/
  valueCents : Nat := 0
  /-- Person has a prior conviction for an offense in PC 667(e)(2)(C)(iv) or one requiring registration under PC 290(c) (P02). -/
  hasDisqualifyingPrior : Bool := false
  /-- Person is a swap meet vendor, or a person whose principal business is dealing in or collecting merchandise or personal property, or their agent, employee or representative (P05, P06). -/
  isDealerOrVendor : Bool := false
  /-- Circumstances should have caused a reasonable inquiry into the seller's legal right to sell (P05, P06). -/
  circumstancesRequireInquiry : Bool := false
  /-- The person made a reasonable inquiry (P05, P06). -/
  madeReasonableInquiry : Bool := false
  /-- The conduct was only an attempt (P08). -/
  isAttempt : Bool := false
  /-- The accusatory pleading specifies the offense as a misdemeanor (P08). -/
  pleadedAsMisdemeanor : Bool := false
  /-- The person is also convicted of the theft of the same property (P04). -/
  alsoConvictedOfTheftSameProperty : Bool := false
  /-- A victim's actual damages in cents, if any (P07). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Result of the criminal classification. -/
inductive Outcome where
  /-- Not an offense under this section, or a conviction is barred (P04). -/
  | noOffense
  /-- Misdemeanor, punishable only by county jail up to one year (P02, P06). -/
  | misdemeanorOnly
  /-- Punishable by county jail up to one year, or imprisonment under PC 1170(h) (P01, P05, P08). -/
  | jailOrFelony1170h
  deriving DecidableEq, Repr

-- Helper: subdivision (a) elements. "Every person who buys or receives any property that has been
-- stolen ..., knowing the property to be so stolen or obtained, or who conceals, sells, withholds,
-- or aids in concealing, selling, or withholding any property from the owner, knowing ..."
def aApplies (c : Case) : Bool :=
  c.handledProperty && c.propertyStolen && c.knew

-- Helper: subdivision (a) outcome. "if the value of the property does not exceed nine hundred
-- fifty dollars ($950), the offense shall be a misdemeanor, punishable only by imprisonment in a
-- county jail ..., if such person has no prior convictions for [listed offenses]". Both the value
-- condition and the no-prior condition must hold; otherwise county jail or 1170(h).
def aOutcome (c : Case) : Outcome :=
  if c.valueCents ≤ 95000 ∧ c.hasDisqualifyingPrior = false then Outcome.misdemeanorOnly
  else Outcome.jailOrFelony1170h

-- Helper: subdivision (b) elements. Dealer/vendor "who buys or receives any property ... that has
-- been stolen ..., under circumstances that should cause the person ... to make reasonable
-- inquiry ..., without making a reasonable inquiry". No knowledge element.
def bApplies (c : Case) : Bool :=
  c.handledProperty && c.propertyStolen && c.isDealerOrVendor
    && c.circumstancesRequireInquiry && !c.madeReasonableInquiry

-- Helper: subdivision (b) outcome. "value in excess of $950 ... imprisonment in a county jail for
-- not more than one year, or imprisonment pursuant to subdivision (h) of Section 1170";
-- "$950 or less ... shall be guilty of a misdemeanor".
def bOutcome (c : Case) : Outcome :=
  if c.valueCents > 95000 then Outcome.jailOrFelony1170h else Outcome.misdemeanorOnly

-- Helper: completed offense under (a) or (b); if both apply, the heavier outcome.
def fullOutcome (c : Case) : Outcome :=
  if aApplies c && aOutcome c == Outcome.jailOrFelony1170h then Outcome.jailOrFelony1170h
  else if bApplies c && bOutcome c == Outcome.jailOrFelony1170h then Outcome.jailOrFelony1170h
  else if aApplies c || bApplies c then Outcome.misdemeanorOnly
  else Outcome.noOffense

/-- Classification of the offense under subdivisions (a), (b) and (d). Does NOT cover civil damages. -/
-- "no person may be convicted both pursuant to this section and of the theft of the same
-- property." (P04) -> noOffense. A principal in the theft may otherwise be convicted (P03), so
-- nothing else bars them.
-- (d) "Notwithstanding Section 664, any attempt to commit any act prohibited by this section,
-- except an offense specified in the accusatory pleading as a misdemeanor, is punishable by
-- imprisonment in a county jail for not more than one year, or by imprisonment pursuant to
-- subdivision (h) of Section 1170." Reading (see the open points above): an attempt needs knowledge and
-- stolen property; if pleaded as a misdemeanor it is misdemeanorOnly, otherwise jailOrFelony1170h.
def classification (c : Case) : Outcome :=
  if c.alsoConvictedOfTheftSameProperty then Outcome.noOffense
  else if fullOutcome c != Outcome.noOffense then fullOutcome c
  else if c.isAttempt && c.propertyStolen && c.knew then
    (if c.pleadedAsMisdemeanor then Outcome.misdemeanorOnly else Outcome.jailOrFelony1170h)
  else Outcome.noOffense

/-- Amount in cents an injured person may recover as three times actual damages (P07), not counting costs and attorney's fees. Assume the person was injured by a violation of (a) or (b). -/
-- "may bring an action for three times the amount of actual damages, if any, sustained"
def treble_damages_cents (c : Case) : Nat :=
  3 * c.actualDamagesCents

#guard classification { handledProperty := true, propertyStolen := true, knew := true, valueCents := 95000 } == Outcome.misdemeanorOnly
#guard classification { handledProperty := true, propertyStolen := true, knew := true, valueCents := 95001 } == Outcome.jailOrFelony1170h
#guard classification { handledProperty := true, propertyStolen := true, knew := true, valueCents := 94999 } == Outcome.misdemeanorOnly
#guard classification { handledProperty := true, propertyStolen := true, knew := true, valueCents := 95000, hasDisqualifyingPrior := true } == Outcome.jailOrFelony1170h
#guard classification { handledProperty := true, propertyStolen := true, knew := false, valueCents := 1000 } == Outcome.noOffense
#guard classification { handledProperty := true, propertyStolen := true, knew := true, valueCents := 1000, alsoConvictedOfTheftSameProperty := true } == Outcome.noOffense
#guard classification { handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, valueCents := 95001 } == Outcome.jailOrFelony1170h
#guard classification { handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, valueCents := 95000 } == Outcome.misdemeanorOnly
#guard classification { handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, madeReasonableInquiry := true, valueCents := 95001 } == Outcome.noOffense
#guard classification { propertyStolen := true, knew := true, isAttempt := true, valueCents := 100 } == Outcome.jailOrFelony1170h
#guard classification { propertyStolen := true, knew := true, isAttempt := true, pleadedAsMisdemeanor := true, valueCents := 100 } == Outcome.misdemeanorOnly
#guard treble_damages_cents { actualDamagesCents := 100 } == 300
#guard treble_damages_cents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- knowing receipt, $950 exactly, no prior (P01 P02): value does not exceed $950 and no disqualifying prior
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 95000} == Outcome.misdemeanorOnly)

-- knowing receipt, $949.99 (P01 P02): under $950
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 94999} == Outcome.misdemeanorOnly)

-- knowing receipt, $950.01 (P01 P02): exceeds $950 so P01 punishment
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 95001} == Outcome.jailOrFelony1170h)

-- low value but disqualifying prior (P01 P02): misdemeanor-only rule requires no such prior
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 50000, hasDisqualifyingPrior := true} == Outcome.jailOrFelony1170h)

-- $950 with prior (P01 P02): prior removes the misdemeanor limit
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 95000, hasDisqualifyingPrior := true} == Outcome.jailOrFelony1170h)

-- did not know, not dealer (P01): (a) requires knowledge and (b) requires dealer
#guard (classification {handledProperty := true, propertyStolen := true, knew := false, valueCents := 200000} == Outcome.noOffense)

-- property not stolen (P01): property must be stolen or obtained by theft/extortion
#guard (classification {handledProperty := true, propertyStolen := false, knew := true, valueCents := 200000} == Outcome.noOffense)

-- also convicted of theft of same property (P01 P04): no person may be convicted both under this section and of the theft
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 200000, alsoConvictedOfTheftSameProperty := true} == Outcome.noOffense)

-- dealer, no inquiry, $950.01 (P05): value in excess of $950
#guard (classification {handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, valueCents := 95001} == Outcome.jailOrFelony1170h)

-- dealer, no inquiry, $950 exactly (P06): $950 or less is a misdemeanor
#guard (classification {handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, valueCents := 95000} == Outcome.misdemeanorOnly)

-- dealer, no inquiry, $949.99 (P06): $950 or less
#guard (classification {handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, valueCents := 94999} == Outcome.misdemeanorOnly)

-- dealer made reasonable inquiry (P05): offense requires failing to make a reasonable inquiry
#guard (classification {handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := true, madeReasonableInquiry := true, valueCents := 200000} == Outcome.noOffense)

-- dealer, circumstances did not call for inquiry (P05): needs circumstances that should cause inquiry
#guard (classification {handledProperty := true, propertyStolen := true, isDealerOrVendor := true, circumstancesRequireInquiry := false, valueCents := 200000} == Outcome.noOffense)

-- non-dealer, no inquiry, no knowledge (P05): (b) applies only to dealers and vendors
#guard (classification {handledProperty := true, propertyStolen := true, isDealerOrVendor := false, circumstancesRequireInquiry := true, valueCents := 200000} == Outcome.noOffense)

-- dealer, property not stolen (P05): property must be stolen
#guard (classification {handledProperty := true, propertyStolen := false, isDealerOrVendor := true, circumstancesRequireInquiry := true, valueCents := 200000} == Outcome.noOffense)

-- attempt, high value, not pleaded misdemeanor (P08): attempt punishable by jail or 1170(h)
#guard (classification {handledProperty := true, propertyStolen := true, knew := true, valueCents := 200000, isAttempt := true} == Outcome.jailOrFelony1170h)

-- nothing happened (P01): no act
#guard (classification {} == Outcome.noOffense)

-- treble damages (P07): 3 x 12345 = 37035
#guard (treble_damages_cents {actualDamagesCents := 12345} == 37035)

-- treble zero damages (P07): three times zero
#guard (treble_damages_cents {actualDamagesCents := 0} == 0)

-- treble $950 (P07): 3 x 95000 = 285000
#guard (treble_damages_cents {actualDamagesCents := 95000} == 285000)

end CaliforniaLaw.PEN.S496

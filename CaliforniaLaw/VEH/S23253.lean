/-!
# Vehicle Code § 23253

Status: **passed**

## The law

Stats. 1992, Ch. 1241, Sec. 24 (SB 1615, 1991-92 session). In force from 1993-01-01.

**P01** All persons in, or upon, any toll highway or vehicular crossing shall at all times comply with any lawful order, signal, or direction by voice or hand of any member of the California Highway Patrol or an employee of the Department of Transportation who is a peace officer.
-/

/-!
## Choices made where the text is open

- Does "by voice or hand" limit "order, signal, or direction" all together? I read it that way, so signals of another kind (whistle, light, writing) do not trigger the duty.
- Does "who is a peace officer" limit only the Caltrans employee? I read it that way, so every CHP member is covered.
- What makes an order "lawful" is left to a court. I use the header's orderLawful flag.
- Whether "by voice or hand" limits all of "order, signal, or direction" or only "direction": a lawful CHP signal of another kind (e.g. a light or written sign, Manner.other) on a toll highway may or may not be covered.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'order, signal, or direction by voice or hand' -- the code requires voice or hand for every kind, including a signal. A signal by other means (e.g. a light or flag) is then not covered. Reading 'by voice or hand' as qualifying all three nouns is a fair grammatical reading.
-/

namespace CaliforniaLaw.VEH.S23253

/-- Who gave an order. -/
inductive Giver where
  /-- A member of the California Highway Patrol. -/
  | chpMember
  /-- A Department of Transportation employee who is a peace officer. -/
  | caltransPeaceOfficer
  /-- A Department of Transportation employee who is not a peace officer. -/
  | caltransNonPeaceOfficer
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- How the order was given. -/
inductive Manner where
  /-- By voice. -/
  | voice
  /-- By hand. -/
  | hand
  /-- Any signal of another kind, or in writing. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one order given to a person. -/
structure Case where
  /-- P01: the person is in or upon a toll highway or vehicular crossing. -/
  onTollHighwayOrCrossing : Bool := false
  /-- P01: who gave the order. -/
  giver : Giver := Giver.other
  /-- P01: how the order was given. -/
  manner : Manner := Manner.other
  /-- P01: the order, signal or direction was lawful. -/
  orderLawful : Bool := true
  deriving DecidableEq, Repr

/-- True when the person was required by this section to comply with the order (P01). Does NOT cover penalties or whether the person actually complied. -/
-- "All persons in, or upon, any toll highway or vehicular crossing shall at all times comply with
-- any lawful order, signal, or direction by voice or hand of any member of the California Highway
-- Patrol or an employee of the Department of Transportation who is a peace officer."
-- Reading: "by voice or hand" applies to order, signal and direction alike (see the open points above).
-- "who is a peace officer" is read as limiting the Caltrans employee only, not CHP members.
def mustComply (c : Case) : Bool :=
  c.onTollHighwayOrCrossing && c.orderLawful &&
  (c.giver == Giver.chpMember || c.giver == Giver.caltransPeaceOfficer) &&
  (c.manner == Manner.voice || c.manner == Manner.hand)

#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.voice } = true
#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.hand } = true
#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.caltransPeaceOfficer, manner := Manner.hand } = true
#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.caltransNonPeaceOfficer, manner := Manner.voice } = false
#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.other, manner := Manner.voice } = false
#guard mustComply { onTollHighwayOrCrossing := false, giver := Giver.chpMember, manner := Manner.voice } = false
#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.voice, orderLawful := false } = false
#guard mustComply { onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CHP voice order on toll highway (P01): lawful order by voice from CHP member on toll highway
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.voice, orderLawful := true} == true)

-- CHP hand signal on crossing (P01): hand direction by CHP member, lawful by default
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.hand} == true)

-- Caltrans peace officer voice (P01): Caltrans employee who is a peace officer
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.caltransPeaceOfficer, manner := Manner.voice} == true)

-- Caltrans peace officer hand (P01): Caltrans employee who is a peace officer, by hand
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.caltransPeaceOfficer, manner := Manner.hand} == true)

-- Caltrans non-peace officer voice (P01): Caltrans employee must be a peace officer
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.caltransNonPeaceOfficer, manner := Manner.voice} == false)

-- Caltrans non-peace officer hand (P01): Caltrans employee must be a peace officer
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.caltransNonPeaceOfficer, manner := Manner.hand} == false)

-- Other giver voice (P01): only CHP or Caltrans peace officers
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.other, manner := Manner.voice} == false)

-- Other giver hand (P01): only CHP or Caltrans peace officers
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.other, manner := Manner.hand} == false)

-- CHP but not on toll highway (P01): section covers persons on toll highway or vehicular crossing
#guard (mustComply {onTollHighwayOrCrossing := false, giver := Giver.chpMember, manner := Manner.voice} == false)

-- Caltrans peace officer, not on toll highway (P01): place requirement not met
#guard (mustComply {onTollHighwayOrCrossing := false, giver := Giver.caltransPeaceOfficer, manner := Manner.hand} == false)

-- Unlawful CHP order (P01): only lawful orders
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.chpMember, manner := Manner.voice, orderLawful := false} == false)

-- Unlawful Caltrans peace officer order (P01): only lawful orders
#guard (mustComply {onTollHighwayOrCrossing := true, giver := Giver.caltransPeaceOfficer, manner := Manner.hand, orderLawful := false} == false)

-- All defaults (P01): not on toll highway, giver other
#guard (mustComply {} == false)

-- Unlawful, off highway, CHP (P01): two conditions fail
#guard (mustComply {onTollHighwayOrCrossing := false, giver := Giver.chpMember, manner := Manner.hand, orderLawful := false} == false)

end CaliforniaLaw.VEH.S23253

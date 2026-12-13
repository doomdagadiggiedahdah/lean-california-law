/-!
# Code of Civil Procedure § 1159

Status: **passed**

## The law

Stats. 2018, Ch. 92, Sec. 42 (SB 1289, 2017-18 session). In force from 2019-01-01.

**P01** (a) Every person is guilty of a forcible entry who either:

**P02** (1) By breaking open doors, windows, or other parts of a house, or by any kind of violence or circumstance of terror enters upon or into any real property.

**P03** (2) Who, after entering peaceably upon real property, turns out by force,
threats, or menacing conduct, the party in possession.

**P04** (b) For purposes of this section, “party in possession” means any person who hires real property and includes a boarder or lodger, except those persons whose occupancy is described in subdivision (b) of Section 1940 of the Civil Code.
-/

/-!
## Choices made where the text is open

- P04: Does the "except ... Civil Code 1940(b)" apply to both hirers and boarders/lodgers, or only to boarders/lodgers? I applied it to both.
- P02: "circumstance of terror" and "any kind of violence" are treated as plain yes/no facts; whether a given circumstance counts is for a court.
- P02: I did not require that the entry be against the possessor's will or that anyone be in possession; the text does not say so. Confirm.
- P03: The turned-out person must be a "party in possession" (P04); I used the occupant flags for that. Confirm this is intended.
- Header: no fact records whether the entry was unlawful or without consent, nor whether the 1940(b) lookup is made for the right occupancy. Not added; header unchanged.
- A person who hires the property (not a boarder or lodger) whose occupancy is described in Civ. Code 1940(b), turned out by force after peaceable entry: the "except those persons..." clause may apply to the whole definition (not a party in possession → not guilty) or only to the boarder/lodger inclusion (still a party in possession → guilty).
- Inconsistent inputs, e.g. `brokeOpen`/`violentEntry`/`terrorEntry` true while `entered` is false, or `turnedOutByForce`/`turnedOutByThreats`/`turnedOutByMenace` true while `turnedOut` is false: the section's words assume the act happened, so the result for these flag combinations is not fixed by the text.
- `enteredPeaceably` true together with `brokeOpen`/`violentEntry`/`terrorEntry` true (contradictory facts): (1) would seem to apply, but whether the facts can co-exist is not settled by the text.
- `entered` true with no breaking/violence/terror but `enteredPeaceably` false, followed by a forcible turning out: in fact such an entry seems peaceable, but the flag says otherwise; the outcome depends on which is trusted.
-/

/-!
## Points a checker marked as unclear or missing

- P04 — the exception 'except those persons whose occupancy is described in 1940(b)' could apply to hirers and boarders/lodgers, or only to boarders/lodgers. The code applies it to both, which is the more natural reading of the sentence.
- P04 — 'means any person who hires' is read as exhaustive, so a non-hiring occupier (e.g. an owner in possession) is not a 'party in possession'. The code follows this, and it matches the plain words.
- P04 — the contents of Civil Code 1940(b) are not in this section. They are modelled as a single Bool (occupancyInCivil1940b), so whether a given occupancy falls under 1940(b) has to be decided outside this model.
-/

namespace CaliforniaLaw.CCP.S1159

/-- Facts about one alleged forcible entry onto real property (CCP 1159). -/
structure Case where
  /-- P02: the person entered upon or into real property (any entry at all). -/
  entered : Bool := false
  /-- P02: the person entered by breaking open doors, windows, or other parts of a house. -/
  brokeOpen : Bool := false
  /-- P02: the person entered by any kind of violence (other than breaking open parts of a house). -/
  violentEntry : Bool := false
  /-- P02: the person entered by any circumstance of terror. -/
  terrorEntry : Bool := false
  /-- P03: the person first entered the real property peaceably (without breaking, violence or terror). -/
  enteredPeaceably : Bool := false
  /-- P03: the person turned the party in possession out of the property (ejected them). -/
  turnedOut : Bool := false
  /-- P03: the turning out was done by force. -/
  turnedOutByForce : Bool := false
  /-- P03: the turning out was done by threats. -/
  turnedOutByThreats : Bool := false
  /-- P03: the turning out was done by menacing conduct. -/
  turnedOutByMenace : Bool := false
  /-- P04: the person turned out (the occupant) hires the real property. -/
  occupantHires : Bool := false
  /-- P04: the occupant is a boarder or lodger. -/
  occupantBoarderOrLodger : Bool := false
  /-- P04: the occupant's occupancy is described in Civil Code section 1940(b). That
  subdivision is not in this section; treat as a single yes/no looked up elsewhere. -/
  occupancyInCivil1940b : Bool := false
  deriving DecidableEq, Repr

-- P04: "'party in possession' means any person who hires real property and includes a
-- boarder or lodger, except those persons whose occupancy is described in subdivision (b)
-- of Section 1940 of the Civil Code."
-- Plainest reading: the exception removes anyone (hirer or boarder/lodger) in 1940(b).
def partyInPossession (c : Case) : Bool :=
  (c.occupantHires || c.occupantBoarderOrLodger) && !c.occupancyInCivil1940b

-- P02: "By breaking open doors, windows, or other parts of a house, or by any kind of
-- violence or circumstance of terror enters upon or into any real property."
def enteredByForce (c : Case) : Bool :=
  c.entered && (c.brokeOpen || c.violentEntry || c.terrorEntry)

-- P03: "after entering peaceably upon real property, turns out by force, threats, or
-- menacing conduct, the party in possession."
def turnedOutAfterPeaceableEntry (c : Case) : Bool :=
  c.enteredPeaceably && c.turnedOut
    && (c.turnedOutByForce || c.turnedOutByThreats || c.turnedOutByMenace)
    && partyInPossession c

-- P01: "Every person is guilty of a forcible entry who either: (1) ... or (2) ..."
/-- True if, under CCP 1159(a), the person is guilty of forcible entry by either method:
(1) entering by breaking open, violence or terror, or (2) after peaceable entry, turning out
the party in possession (as defined in (b)) by force, threats or menacing conduct.
Does NOT cover any penalty, unlawful detainer remedies, or other sections. -/
def forcibleEntry (c : Case) : Bool :=
  enteredByForce c || turnedOutAfterPeaceableEntry c

-- Tests
#guard forcibleEntry {} == false
#guard forcibleEntry { entered := true, brokeOpen := true } == true
#guard forcibleEntry { entered := true, violentEntry := true } == true
#guard forcibleEntry { entered := true, terrorEntry := true } == true
#guard forcibleEntry { entered := true } == false
#guard forcibleEntry { brokeOpen := true } == false
#guard forcibleEntry { enteredPeaceably := true, turnedOut := true, turnedOutByForce := true, occupantHires := true } == true
#guard forcibleEntry { enteredPeaceably := true, turnedOut := true, turnedOutByThreats := true, occupantBoarderOrLodger := true } == true
#guard forcibleEntry { enteredPeaceably := true, turnedOut := true, turnedOutByMenace := true, occupantHires := true } == true
#guard forcibleEntry { enteredPeaceably := true, turnedOut := true, turnedOutByForce := true, occupantHires := true, occupancyInCivil1940b := true } == false
#guard forcibleEntry { enteredPeaceably := true, turnedOut := true, occupantHires := true } == false
#guard forcibleEntry { enteredPeaceably := true, turnedOut := true, turnedOutByForce := true } == false
#guard forcibleEntry { enteredPeaceably := true, turnedOutByForce := true, occupantHires := true } == false
#guard forcibleEntry { turnedOut := true, turnedOutByForce := true, occupantHires := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01 P02 P03): no entry and no turning out: neither (1) nor (2)
#guard (forcibleEntry {} == false)

-- entry by breaking open door (P01 P02): (1): breaking open doors of a house and entering
#guard (forcibleEntry {entered := true, brokeOpen := true} == true)

-- entry by violence (P01 P02): (1): any kind of violence
#guard (forcibleEntry {entered := true, violentEntry := true} == true)

-- entry by terror (P01 P02): (1): circumstance of terror
#guard (forcibleEntry {entered := true, terrorEntry := true} == true)

-- all three entry methods (P01 P02): (1) satisfied by any of the methods
#guard (forcibleEntry {entered := true, brokeOpen := true, violentEntry := true, terrorEntry := true} == true)

-- plain entry, no force, nobody turned out (P01 P02 P03): entering alone, without breaking, violence or terror, and no turning out, is neither (1) nor (2)
#guard (forcibleEntry {entered := true} == false)

-- peaceable entry only (P01 P03): (2) also requires turning out the party in possession
#guard (forcibleEntry {entered := true, enteredPeaceably := true} == false)

-- peaceable entry, tenant turned out by force (P01 P03 P04): (2): turns out by force a person who hires the property
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByForce := true, occupantHires := true} == true)

-- peaceable entry, tenant turned out by threats (P01 P03 P04): (2): threats suffice
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByThreats := true, occupantHires := true} == true)

-- peaceable entry, tenant turned out by menacing conduct (P01 P03 P04): (2): menacing conduct suffices
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByMenace := true, occupantHires := true} == true)

-- peaceable entry, tenant turned out without force/threats/menace (P01 P03 P04): (2) requires force, threats or menacing conduct
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, occupantHires := true} == false)

-- lodger turned out by force (P01 P03 P04): party in possession includes a boarder or lodger
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByForce := true, occupantBoarderOrLodger := true} == true)

-- lodger turned out by threats (P01 P03 P04): boarder/lodger is a party in possession; threats suffice
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByThreats := true, occupantBoarderOrLodger := true} == true)

-- lodger described in Civ 1940(b) turned out by force (P01 P03 P04): except persons whose occupancy is described in Civ 1940(b): not a party in possession
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByForce := true, occupantBoarderOrLodger := true, occupancyInCivil1940b := true} == false)

-- occupant neither hires nor boarder, turned out by force (P01 P03 P04): 'party in possession' means a person who hires, incl. boarder/lodger; this occupant is neither
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByForce := true} == false)

-- turned out by force without peaceable entry flag and no forcible entry (P01 P02 P03): (2) requires the person to have entered peaceably first; (1) requires breaking/violence/terror entry
#guard (forcibleEntry {turnedOut := true, turnedOutByForce := true, occupantHires := true} == false)

-- violent entry, occupant not a party in possession (P01 P02 P04): (1) does not depend on the party-in-possession definition
#guard (forcibleEntry {entered := true, violentEntry := true} == true)

-- breaking entry, occupant is 1940(b) lodger (P01 P02 P04): 1940(b) exception only narrows 'party in possession' used in (2); (1) is met regardless
#guard (forcibleEntry {entered := true, brokeOpen := true, occupantBoarderOrLodger := true, occupancyInCivil1940b := true} == true)

-- terror entry then turns out tenant by force (P01 P02 P03 P04): (1) met by terror entry
#guard (forcibleEntry {entered := true, terrorEntry := true, turnedOut := true, turnedOutByForce := true, occupantHires := true} == true)

-- tenant who is also a lodger, turned out by menace (P01 P03 P04): party in possession either way; menacing conduct suffices
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, turnedOutByMenace := true, occupantHires := true, occupantBoarderOrLodger := true} == true)

-- 1940(b) lodger turned out with no force (P01 P03 P04): fails both the force requirement and the party-in-possession definition
#guard (forcibleEntry {entered := true, enteredPeaceably := true, turnedOut := true, occupantBoarderOrLodger := true, occupancyInCivil1940b := true} == false)

end CaliforniaLaw.CCP.S1159

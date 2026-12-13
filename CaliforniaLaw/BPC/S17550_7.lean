/-!
# Business and Professions Code § 17550.7

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 2 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** “Participant in the Travel Consumer Restitution Fund” is a registered seller of travel with its principal place of business in California, who does business with persons located in California, or is a registered seller of travel that does business in California, from one or more locations in California, and that meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1.
-/

/-!
## Choices made where the text is open

- P01: does "meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1" apply to both alternatives or only the second? I applied it to the second only (as the header suggests).
- P01: does "registered" apply to the first alternative as well as the second? I applied it to both.
- P01: the section's first alternative says "who does business with persons located in California" - I read it as an additional condition together with the principal place of business, not an alternative to it.
- A registered seller with its principal place of business in California that does business with Californians but does not meet 17511.1(e)(16): the closing "and that meets the requirements of paragraph (16)" may apply to only the second alternative or to both.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — the code applies the 17511.1(e)(16) requirement only to the second alternative (business from California locations). Grammatically, 'and that meets' parallels 'that does business in California' inside the second alternative, so this is a fair reading. The other reading applies it to both alternatives; under that reading { registered := true, principalPlaceInCalifornia := true, businessWithPersonsInCalifornia := true } would not be a participant without meets17511_1_e16.
-/

namespace CaliforniaLaw.BPC.S17550_7

/-- Facts about one seller of travel (BPC 17550.7). -/
structure Case where
  /-- The seller is a registered seller of travel (P01). -/
  registered : Bool := false
  /-- Its principal place of business is in California (P01, first alternative). -/
  principalPlaceInCalifornia : Bool := false
  /-- It does business with persons located in California (P01, first alternative). -/
  businessWithPersonsInCalifornia : Bool := false
  /-- It does business in California from one or more locations in California (P01, second alternative). -/
  businessFromCaliforniaLocations : Bool := false
  /-- It meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1; decided elsewhere (P01, applied to the second alternative). -/
  meets17511_1_e16 : Bool := false
  deriving DecidableEq, Repr

/-- True if the seller is a "participant in the Travel Consumer Restitution Fund" (P01): registered and either (principal place in California and business with persons in California) or (business from California locations and meets 17511.1(e)(16)). -/
-- "a registered seller of travel with its principal place of business in California, who does business
-- with persons located in California, or is a registered seller of travel that does business in
-- California, from one or more locations in California, and that meets the requirements of paragraph
-- (16) of subdivision (e) of Section 17511.1."
-- Reading chosen (unclear): the 17511.1(e)(16) requirement attaches only to the second alternative.
def isParticipant (c : Case) : Bool :=
  c.registered &&
  ((c.principalPlaceInCalifornia && c.businessWithPersonsInCalifornia) ||
   (c.businessFromCaliforniaLocations && c.meets17511_1_e16))

-- Tests
#guard isParticipant { registered := true, principalPlaceInCalifornia := true, businessWithPersonsInCalifornia := true }
#guard !(isParticipant { registered := true, principalPlaceInCalifornia := true })
#guard !(isParticipant { registered := true, businessWithPersonsInCalifornia := true })
#guard isParticipant { registered := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := true }
#guard !(isParticipant { registered := true, businessFromCaliforniaLocations := true })
#guard !(isParticipant { registered := true, meets17511_1_e16 := true })
#guard !(isParticipant { principalPlaceInCalifornia := true, businessWithPersonsInCalifornia := true })
#guard !(isParticipant { businessFromCaliforniaLocations := true, meets17511_1_e16 := true })
#guard !(isParticipant {})

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all facts true (P01): both alternatives satisfied
#guard (isParticipant {registered := true, principalPlaceInCalifornia := true, businessWithPersonsInCalifornia := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := true} == true)

-- not registered, all else true (P01): both alternatives require a registered seller of travel
#guard (isParticipant {registered := false, principalPlaceInCalifornia := true, businessWithPersonsInCalifornia := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := true} == false)

-- second alternative with 17511.1 requirement (P01): registered, business from California locations, meets (e)(16)
#guard (isParticipant {registered := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := true} == true)

-- second alternative without 17511.1 requirement (P01): the second alternative requires meeting (e)(16)
#guard (isParticipant {registered := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := false} == false)

-- principal place only (P01): first alternative also needs business with persons in California; second not met
#guard (isParticipant {registered := true, principalPlaceInCalifornia := true} == false)

-- business with Californians only (P01): first alternative also needs principal place of business in California
#guard (isParticipant {registered := true, businessWithPersonsInCalifornia := true} == false)

-- meets 17511.1 only (P01): no business connection to California
#guard (isParticipant {registered := true, meets17511_1_e16 := true} == false)

-- first alternative and meets 17511.1 (P01): first alternative met, and (e)(16) met so any reading is satisfied
#guard (isParticipant {registered := true, principalPlaceInCalifornia := true, businessWithPersonsInCalifornia := true, meets17511_1_e16 := true} == true)

-- principal place, California locations, meets, no business with Californians (P01): second alternative met
#guard (isParticipant {registered := true, principalPlaceInCalifornia := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := true} == true)

-- not registered, second alternative facts (P01): must be a registered seller of travel
#guard (isParticipant {registered := false, businessFromCaliforniaLocations := true, meets17511_1_e16 := true} == false)

-- registered with nothing else (P01): neither alternative met
#guard (isParticipant {registered := true} == false)

-- nothing at all (P01): neither alternative met
#guard (isParticipant {} == false)

-- business with Californians, California locations, meets, no principal place (P01): second alternative met
#guard (isParticipant {registered := true, businessWithPersonsInCalifornia := true, businessFromCaliforniaLocations := true, meets17511_1_e16 := true} == true)

end CaliforniaLaw.BPC.S17550_7

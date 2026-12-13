/-!
# Civil Code § 1710.2

Status: **passed**

## The law

Stats. 2016, Ch. 548, Sec. 1 (AB 73, 2015-16 session). In force from 2016-09-24.

**P01** (a) (1) Subject to subdivision (d), an owner of real property or his or her agent, or any agent of a transferee of real property, is not required to disclose either of the following to the transferee, as these are not material facts that require disclosure:

**P02** (A) The occurrence of an occupant’s death upon the real
property or the manner of death where the death has occurred more than three years prior to the date the transferee offers to purchase, lease, or rent the real property.

**P03** (B) That an occupant of that property was living with human immunodeficiency virus (HIV) or died from AIDS-related complications.

**P04** (2) As used in this section:

**P05** (A) “Agent” includes any person licensed pursuant to Part 1 (commencing with Section 10000) of Division 4 of the Business and Professions Code.

**P06** (B) “Transferee” includes a purchaser, lessee, or renter of real property.

**P07** (3) No cause of action shall arise against an owner or his or her agent or any agent of a transferee for not disclosing facts pursuant to paragraph
(1).

**P08** (b) It is the intent of the Legislature to occupy the field of regulation of disclosure related to either of the following:

**P09** (1) Deaths occurring upon real property.

**P10** (2) The HIV-positive status of a prior occupant in situations affecting the transfer of real property or any estate or interest in real property.

**P11** (c) This section shall not be construed to alter the law relating to disclosure pertaining to any other physical or mental condition or disease, and this section shall not relieve any owner or agent of any obligation to disclose the physical condition of the premises.

**P12** (d) This section shall not be construed to immunize an owner or his or her agent from making an intentional
misrepresentation in response to a direct inquiry from a transferee or a prospective transferee of real property, concerning deaths on the real property.
-/

/-!
## Choices made where the text is open

- If the disclosing person is not an owner or agent, the section gives no protection. I return false for both functions when there is a death or an HIV/AIDS occupant. The text does not say this directly.
- Subdivision (d) ("subject to subdivision (d)") speaks only of deaths. I did not apply it to the HIV/AIDS rule. An AIDS-related death with a false answer to a direct inquiry about deaths could arguably be caught by both.
- "More than three years prior to the date the transferee offers" is counted by calendar date, so an offer on the third anniversary is not "more than". A 29 February death is treated as 29 February in the later year, which falls on 1 March when that year has no 29 February.
- "Intentional misrepresentation" and "direct inquiry" are taken as given by the header field.
- P07 (no cause of action) follows from the "not required" result and is not modelled separately.
- Death on Feb 29 with offer on Feb 28 or Mar 1 three years later: when "three years" ends is not fixed by the text.
- No death occurred but misrepresentedOnDirectDeathInquiry is true: whether the function should be false is not settled.
- Disclosing party not the owner or an agent (isOwnerOrAgent false): the section does not address them, so the result is not determined.
- Recent death from AIDS-related complications: whether P03 removes the duty to disclose the manner of death despite P02's three-year limit.
-/

/-!
## Points a checker marked as unclear or missing

- When a death happened three years or less before the offer, or when there was an intentional misrepresentation, deathDisclosureNotRequired returns false. The section never says disclosure IS required in those cases. It only withholds this exemption, or, under (d), the immunity. Reading false as 'this section does not excuse disclosure' is fair.
- (d) withholds immunity for the misrepresentation itself. The code instead makes the whole death exemption fail once a misrepresentation was made. Since (a) is expressly 'subject to (d)', this is a defensible reading.
- (d) names only 'an owner or his or her agent'. An agent of the transferee is in (a) but not in (d). With a single isOwnerOrAgent flag, the model cannot tell a transferee's agent who misrepresented apart from an owner's agent who did.
- P11 says the duty to disclose the physical condition of the premises, and other conditions or diseases, is unchanged. This is not modeled; it is excluded in the docstring.
-/

namespace CaliforniaLaw.CIV.S1710_2

/-- A calendar date. -/
structure Date where
  year : Nat := 2000
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

structure Case where
  /-- True if the disclosing party is the owner, the owner's agent, or an agent of the transferee of the real property (P01). -/
  isOwnerOrAgent : Bool := true
  /-- True if an occupant died upon the real property (P02). -/
  deathOccurred : Bool := false
  /-- Date of the occupant's death (P02). Ignored if no death occurred. -/
  deathDate : Date := {}
  /-- Date the transferee offers to purchase, lease or rent (P02). -/
  offerDate : Date := {}
  /-- True if an occupant was living with HIV or died from AIDS-related complications (P03). -/
  hivOrAidsOccupant : Bool := false
  /-- True if the owner or agent made an intentional misrepresentation in response to a direct inquiry from a transferee or prospective transferee concerning deaths on the property (P12). -/
  misrepresentedOnDirectDeathInquiry : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a is strictly earlier than b, by calendar date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- Helper: the death was more than three years before the offer date (same month and day three years later is NOT more than three years). -/
-- "where the death has occurred more than three years prior to the date the transferee offers to purchase, lease, or rent"
def deathMoreThanThreeYearsBefore (death offer : Date) : Bool :=
  dateLt { year := death.year + 3, month := death.month, day := death.day } offer

/-- True if the owner or agent is NOT required to disclose the occupant's death or its manner (P02, P12): the death was more than three years before the offer date (counted by calendar date), and no intentional misrepresentation was made in answer to a direct inquiry. Does NOT cover physical condition of the premises or other conditions (P11). If no death occurred, answer true. -/
-- "Subject to subdivision (d), an owner of real property or his or her agent, or any agent of a transferee ..., is not
-- required to disclose ... (A) The occurrence of an occupant's death upon the real property or the manner of death where
-- the death has occurred more than three years prior to the date the transferee offers ..."
-- "(d) This section shall not be construed to immunize an owner or his or her agent from making an intentional
-- misrepresentation in response to a direct inquiry ... concerning deaths on the real property."
-- Reading: someone who is not an owner or agent gets no relief from this section (false when a death occurred).
def deathDisclosureNotRequired (c : Case) : Bool :=
  if !c.deathOccurred then true
  else c.isOwnerOrAgent && !c.misrepresentedOnDirectDeathInquiry
        && deathMoreThanThreeYearsBefore c.deathDate c.offerDate

/-- True if the owner or agent is NOT required to disclose that an occupant had HIV or died of AIDS-related complications (P03). Applies only when such an occupant existed; otherwise true. -/
-- "(B) That an occupant of that property was living with human immunodeficiency virus (HIV) or died from AIDS-related complications."
-- Reading: subdivision (d) speaks only of deaths, so it does not change this rule; no time limit applies.
def hivDisclosureNotRequired (c : Case) : Bool :=
  if !c.hivOrAidsOccupant then true else c.isOwnerOrAgent

#guard deathDisclosureNotRequired {} == true
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2025, month := 1, day := 1 } } == true
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2023, month := 5, day := 10 } } == false
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2023, month := 5, day := 11 } } == true
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2023, month := 5, day := 9 } } == false
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2023, month := 6, day := 1 } } == true
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2023, month := 4, day := 30 } } == false
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2030, month := 1, day := 1 }, misrepresentedOnDirectDeathInquiry := true } == false
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 5, day := 10 }, offerDate := { year := 2030, month := 1, day := 1 }, isOwnerOrAgent := false } == false
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 2, day := 29 }, offerDate := { year := 2023, month := 3, day := 1 } } == true
#guard deathDisclosureNotRequired { deathOccurred := true, deathDate := { year := 2020, month := 2, day := 29 }, offerDate := { year := 2023, month := 2, day := 28 } } == false
#guard hivDisclosureNotRequired {} == true
#guard hivDisclosureNotRequired { hivOrAidsOccupant := true } == true
#guard hivDisclosureNotRequired { hivOrAidsOccupant := true, isOwnerOrAgent := false } == false
#guard hivDisclosureNotRequired { hivOrAidsOccupant := true, misrepresentedOnDirectDeathInquiry := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no death (P02): header: no death answers true
#guard (deathDisclosureNotRequired {deathOccurred := false} == true)

-- exactly three years (P02): must be more than three years
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2010, month := 5, day := 15}, offerDate := {year := 2013, month := 5, day := 15}} == false)

-- three years and one day (P02): more than three years
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2010, month := 5, day := 15}, offerDate := {year := 2013, month := 5, day := 16}} == true)

-- one day short of three years (P02): not more than three years
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2010, month := 5, day := 15}, offerDate := {year := 2013, month := 5, day := 14}} == false)

-- year boundary, exactly three years (P02): exactly three years is not more
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2010, month := 12, day := 31}, offerDate := {year := 2013, month := 12, day := 31}} == false)

-- year boundary, one day over (P02): more than three years
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2010, month := 12, day := 31}, offerDate := {year := 2014, month := 1, day := 1}} == true)

-- year diff three but earlier month (P02): less than three years
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2010, month := 6, day := 1}, offerDate := {year := 2013, month := 5, day := 31}} == false)

-- one year before (P02): recent death
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2012, month := 3, day := 1}, offerDate := {year := 2013, month := 3, day := 1}} == false)

-- same day (P02): not more than three years prior
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2013, month := 3, day := 1}, offerDate := {year := 2013, month := 3, day := 1}} == false)

-- death after offer (P02): not prior to the offer at all
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2014, month := 3, day := 1}, offerDate := {year := 2013, month := 3, day := 1}} == false)

-- leap day, clearly over (P02): more than three years under any count
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2012, month := 2, day := 29}, offerDate := {year := 2015, month := 3, day := 2}} == true)

-- leap day, clearly under (P02): less than three years under any count
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2012, month := 2, day := 29}, offerDate := {year := 2015, month := 2, day := 27}} == false)

-- old death with misrepresentation (P02 P12): no immunity for intentional misrepresentation on direct inquiry
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2000, month := 1, day := 1}, offerDate := {year := 2013, month := 1, day := 1}, misrepresentedOnDirectDeathInquiry := true} == false)

-- old death without misrepresentation (P02): more than three years
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2000, month := 1, day := 1}, offerDate := {year := 2013, month := 1, day := 1}} == true)

-- recent death with misrepresentation (P02 P12): recent anyway
#guard (deathDisclosureNotRequired {deathOccurred := true, deathDate := {year := 2012, month := 1, day := 1}, offerDate := {year := 2013, month := 1, day := 1}, misrepresentedOnDirectDeathInquiry := true} == false)

-- HIV occupant (P03): need not disclose HIV status
#guard (hivDisclosureNotRequired {hivOrAidsOccupant := true} == true)

-- no HIV occupant (P03): header: otherwise true
#guard (hivDisclosureNotRequired {hivOrAidsOccupant := false} == true)

-- HIV occupant, death misrepresentation (P03 P12): P12 only concerns deaths
#guard (hivDisclosureNotRequired {hivOrAidsOccupant := true, misrepresentedOnDirectDeathInquiry := true} == true)

-- HIV occupant, recent death on property (P03): P03 has no time limit
#guard (hivDisclosureNotRequired {hivOrAidsOccupant := true, deathOccurred := true, deathDate := {year := 2012, month := 6, day := 1}, offerDate := {year := 2013, month := 1, day := 1}} == true)

end CaliforniaLaw.CIV.S1710_2

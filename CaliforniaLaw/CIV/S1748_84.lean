/-!
# Civil Code § 1748.84

Status: **passed**

## The law

Stats. 2023, Ch. 718, Sec. 3 (SB 644, 2023-24 session). In force from 2024-01-01.

**P01** This chapter does not apply to a reservation that meets any of the following criteria:

**P02** (a) The reservation was made for a negotiated rate that was not advertised, or otherwise made available, for booking by the general public.

**P03** (b) The reservation is for a hotel accommodation or short-term rental reservation that was confirmed before July 1, 2024.

**P04** (c) The reservation is one in which the specific hotel or short-term rental is not disclosed to the consumer until after the booking is confirmed.
-/

/-!
## Choices made where the text is open

- Exclusion (c) speaks of "the specific hotel or short-term rental"; I applied it to every reservation, even when isHotelOrShortTermRental is false. Should it apply only to hotel or short-term-rental reservations?
- Exclusion (b) applies only when the reservation is a hotel or short-term rental, as written. Confirm that other reservation types are not excluded by date.
-/

/-!
## Points a checker marked as unclear or missing

- Exclusion (c) is applied even when isHotelOrShortTermRental is false. Its words name a 'hotel or short-term rental', so it seldom matters. The code's choice is fair.
- 'before July 1, 2024' is read strictly; a reservation confirmed on 2024-07-01 is covered by the chapter.
-/

namespace CaliforniaLaw.CIV.S1748_84

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 2024
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One reservation. -/
structure Case where
  /-- The reservation is for a hotel accommodation or a short-term rental (P03). -/
  isHotelOrShortTermRental : Bool := true
  /-- The reservation was made at a negotiated rate (P02). -/
  negotiatedRate : Bool := false
  /-- That rate was advertised or otherwise made available for booking by the general public (P02).
      Only meaningful when negotiatedRate is true. -/
  rateAdvertisedOrAvailableToPublic : Bool := false
  /-- Date the reservation was confirmed (P03). -/
  confirmationDate : Date := {}
  /-- The specific hotel or short-term rental was disclosed to the consumer before the booking was
      confirmed (P04). -/
  specificPropertyDisclosedBeforeConfirmation : Bool := true
  deriving DecidableEq, Repr

/-- True if none of the three exclusions in this section applies, so the chapter is not excluded for
    this reservation: (a) unadvertised negotiated rate, (b) hotel or short-term rental confirmed
    before July 1, 2024, (c) property undisclosed until after confirmation. It does NOT decide
    whether the rest of the chapter otherwise covers the reservation or what it requires. -/
/- P01: "This chapter does not apply to a reservation that meets any of the following criteria"
   (any one exclusion is enough, so the three are joined by "or").
   (a) "The reservation was made for a negotiated rate that was not advertised, or otherwise made
   available, for booking by the general public."
   (b) "The reservation is for a hotel accommodation or short-term rental reservation that was
   confirmed before July 1, 2024." (July 1, 2024 itself is NOT excluded.)
   (c) "the specific hotel or short-term rental is not disclosed to the consumer until after the
   booking is confirmed."
   Reading choice: (c) is applied whatever the isHotelOrShortTermRental flag says. -/
def chapterApplies (c : Case) : Bool :=
  let key (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day
  let excludedA : Bool := c.negotiatedRate && !c.rateAdvertisedOrAvailableToPublic
  let excludedB : Bool := c.isHotelOrShortTermRental && decide (key c.confirmationDate < 20240701)
  let excludedC : Bool := !c.specificPropertyDisclosedBeforeConfirmation
  !(excludedA || excludedB || excludedC)

#guard chapterApplies { confirmationDate := { year := 2024, month := 7, day := 1 } } = true
#guard chapterApplies { confirmationDate := { year := 2024, month := 6, day := 30 } } = false
#guard chapterApplies { confirmationDate := { year := 2024, month := 12, day := 31 } } = true
#guard chapterApplies { confirmationDate := { year := 2025 } } = true
#guard chapterApplies { confirmationDate := { year := 2025 }, negotiatedRate := true } = false
#guard chapterApplies { confirmationDate := { year := 2025 }, negotiatedRate := true, rateAdvertisedOrAvailableToPublic := true } = true
#guard chapterApplies { confirmationDate := { year := 2025 }, specificPropertyDisclosedBeforeConfirmation := false } = false
#guard chapterApplies { confirmationDate := { year := 2024, month := 6, day := 30 }, isHotelOrShortTermRental := false } = true
#guard chapterApplies { confirmationDate := { year := 2023, month := 12, day := 31 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- hotel confirmed July 1 2024 (P01 P03): not before July 1, 2024
#guard (chapterApplies {confirmationDate := ⟨2024, 7, 1⟩} == true)

-- hotel confirmed June 30 2024 (P03): before July 1, 2024
#guard (chapterApplies {confirmationDate := ⟨2024, 6, 30⟩} == false)

-- hotel confirmed July 2 2024 (P03): after the date
#guard (chapterApplies {confirmationDate := ⟨2024, 7, 2⟩} == true)

-- hotel confirmed Dec 31 2023 (P03): before July 1, 2024
#guard (chapterApplies {confirmationDate := ⟨2023, 12, 31⟩} == false)

-- hotel confirmed Jan 1 2025 (P03): after the date
#guard (chapterApplies {confirmationDate := ⟨2025, 1, 1⟩} == true)

-- hotel confirmed Jan 15 2024 (P03): before July 1, 2024 (later day number but earlier month)
#guard (chapterApplies {confirmationDate := ⟨2024, 1, 15⟩} == false)

-- unadvertised negotiated rate (P02): exclusion (a)
#guard (chapterApplies {confirmationDate := ⟨2024, 8, 1⟩, negotiatedRate := true, rateAdvertisedOrAvailableToPublic := false} == false)

-- negotiated rate available to public (P02): (a) needs the rate not to be public
#guard (chapterApplies {confirmationDate := ⟨2024, 8, 1⟩, negotiatedRate := true, rateAdvertisedOrAvailableToPublic := true} == true)

-- property not disclosed until after (P04): exclusion (c)
#guard (chapterApplies {confirmationDate := ⟨2024, 8, 1⟩, specificPropertyDisclosedBeforeConfirmation := false} == false)

-- non-hotel reservation confirmed before July 2024 (P03): (b) only covers hotel or short-term rental reservations
#guard (chapterApplies {isHotelOrShortTermRental := false, confirmationDate := ⟨2024, 6, 30⟩} == true)

-- all three exclusions (P02 P03 P04): any one excludes
#guard (chapterApplies {confirmationDate := ⟨2024, 1, 1⟩, negotiatedRate := true, rateAdvertisedOrAvailableToPublic := false, specificPropertyDisclosedBeforeConfirmation := false} == false)

-- public negotiated rate but confirmed early (P02 P03): (b) excludes
#guard (chapterApplies {confirmationDate := ⟨2024, 6, 1⟩, negotiatedRate := true, rateAdvertisedOrAvailableToPublic := true} == false)

-- not negotiated rate, later date, disclosed (P01): no exclusion
#guard (chapterApplies {confirmationDate := ⟨2024, 12, 1⟩, negotiatedRate := false} == true)

end CaliforniaLaw.CIV.S1748_84

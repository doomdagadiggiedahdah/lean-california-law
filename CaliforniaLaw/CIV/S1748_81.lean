/-!
# Civil Code § 1748.81

Status: **passed**

## The law

Stats. 2023, Ch. 718, Sec. 3 (SB 644, 2023-24 session). In force from 2024-01-01.

**P01** A hosting platform, hotel, third-party booking service, or short-term rental shall allow a reservation for a hotel accommodation or a short-term rental located in California to be canceled without penalty for at least 24 hours after the reservation is confirmed if the reservation is made 72 hours or more before the time of check-in.
-/

/-!
## Choices made where the text is open

- "at least 24 hours after the reservation is confirmed": I return 24 as the minimum window. If check-in occurs less than 24 hours after confirmation, the statute does not say whether the window is cut short.
- "72 hours or more before the time of check-in" is measured from when the reservation is made, per the header; the statute elsewhere refers to confirmation. Whether making and confirming differ is unclear.
- "Without penalty" is not defined; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- hoursBookedBeforeCheckIn is in whole hours, so a booking 71.5 hours ahead cannot be expressed. Any truncation of 72.x down to 72 is still correct.
-/

namespace CaliforniaLaw.CIV.S1748_81

/-- Facts about one reservation (P01). -/
structure Case where
  /-- The party is a hosting platform, hotel, third-party booking service, or short-term rental (P01). -/
  partyIsCovered : Bool := true
  /-- The reservation is for a hotel accommodation or short-term rental located in California (P01). -/
  locatedInCalifornia : Bool := true
  /-- Hours between the time the reservation was made and the time of check-in (P01). -/
  hoursBookedBeforeCheckIn : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum number of hours after the reservation is confirmed during which it must be cancelable without penalty (P01): 24 if the party is covered, the property is in California and the booking was made 72 or more hours before check-in; otherwise 0 (the section requires nothing). Unit: hours. -/
-- "shall allow a reservation for a hotel accommodation or a short-term rental located in
-- California to be canceled without penalty for at least 24 hours after the reservation is
-- confirmed if the reservation is made 72 hours or more before the time of check-in."
def freeCancellationHours (c : Case) : Nat :=
  if c.partyIsCovered && c.locatedInCalifornia && decide (c.hoursBookedBeforeCheckIn ≥ 72) then 24 else 0

#guard freeCancellationHours {} = 0
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 72 } = 24
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 71 } = 0
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 73 } = 24
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 1000 } = 24
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 72, partyIsCovered := false } = 0
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 72, locatedInCalifornia := false } = 0
#guard freeCancellationHours { hoursBookedBeforeCheckIn := 0, partyIsCovered := false, locatedInCalifornia := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 72 hours (P01): 72 hours or more
#guard (freeCancellationHours {hoursBookedBeforeCheckIn := 72} == 24)

-- 71 hours (P01): less than 72 hours
#guard (freeCancellationHours {hoursBookedBeforeCheckIn := 71} == 0)

-- 73 hours (P01): more than 72 hours
#guard (freeCancellationHours {hoursBookedBeforeCheckIn := 73} == 24)

-- booked a month ahead (P01): well over 72 hours
#guard (freeCancellationHours {hoursBookedBeforeCheckIn := 720} == 24)

-- booked same time as check-in (P01): under 72 hours
#guard (freeCancellationHours {hoursBookedBeforeCheckIn := 0} == 0)

-- 24 hours ahead (P01): under 72 hours
#guard (freeCancellationHours {hoursBookedBeforeCheckIn := 24} == 0)

-- party not covered (P01): only hosting platforms, hotels, booking services, short-term rentals
#guard (freeCancellationHours {partyIsCovered := false, hoursBookedBeforeCheckIn := 100} == 0)

-- outside California (P01): only accommodations located in California
#guard (freeCancellationHours {locatedInCalifornia := false, hoursBookedBeforeCheckIn := 100} == 0)

-- not covered and outside CA (P01): neither condition met
#guard (freeCancellationHours {partyIsCovered := false, locatedInCalifornia := false, hoursBookedBeforeCheckIn := 72} == 0)

-- outside CA at 72 (P01): not in California
#guard (freeCancellationHours {locatedInCalifornia := false, hoursBookedBeforeCheckIn := 72} == 0)

-- not covered at 71 (P01): not covered and under 72
#guard (freeCancellationHours {partyIsCovered := false, hoursBookedBeforeCheckIn := 71} == 0)

-- covered, CA, 1000 hours (P01): at least 24 hours
#guard (freeCancellationHours {partyIsCovered := true, locatedInCalifornia := true, hoursBookedBeforeCheckIn := 1000} == 24)

end CaliforniaLaw.CIV.S1748_81

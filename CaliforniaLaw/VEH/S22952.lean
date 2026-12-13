/-!
# Vehicle Code § 22952

Status: **passed**

## The law

Stats. 1968, Ch. 1192. In force from between 1968-01-01 and 1970-01-01 (exact day not in files).

**P01** Every person engaged in the operation of off-street parking facilities is guilty of a violation, who:

**P02** (a) Tows or removes or authorizes the towing and removal of any vehicle within 24 hours of the expiration of the period for which a particular fee is charged.

**P03** This subdivision shall not affect or limit any parking lot operator from charging parking fees in accordance with his posted schedule for the additional time such vehicle is parked.

**P04** (b) Tows or removes or authorizes the towing and removal of any vehicle when such parking facilities are held open for public use and there was no attendant on duty or other facilities permitting the patron to pay or remit the parking charges at the time such vehicle was first parked.

**P05** This subdivision shall not affect or limit any parking lot operator from charging parking fees in accordance with his posted schedule for the time such vehicle is parked.
-/

/-!
## Choices made where the text is open

- P02: "within 24 hours of the expiration" is ambiguous. I read it as at most 24 hours (1440 minutes) before or after expiry, inclusive. Alternatives: only after expiry (0 to 1440), or any time before expiry plus 24 hours after. A person should choose.
- P02 does not say whether exactly 24 hours counts as "within"; I count it as within.
- P04: the header merges "no attendant" and "no other facilities to pay" into one flag; the text says "no attendant on duty or other facilities", which I read as neither being available.
- P04 does not require a paid fee or any time limit, so any such tow from an unattended public facility is a violation.
- P03 and P05 (the operator's right to charge fees) are not modelled.
- Tow exactly 1440 minutes after expiry: whether "within 24 hours" includes the endpoint.
- Tow before expiration (negative minutes): "within 24 hours of the expiration" could include the time before it.
- Tow with no fee period (feeChargedForPeriod false) but minutesAfterExpiry within range: no expiration exists; not clearly covered.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'within 24 hours of the expiration'. The code counts tows up to 1440 minutes on either side of expiry, inclusive. The more natural purpose reading is the 24 hours after expiry. But the literal words cover a symmetric window, and the text gives no basis for a different exact boundary. A tow before expiry (for example 30 minutes before) is a violation under the code. Text-only analysis cannot decide this, so it is not a counterexample.
- whether exactly 24 hours (1440 minutes) is 'within'. The code includes it, which is a fair reading.
- P03 and P05 (the right to keep charging posted fees) are not modeled. They do not affect the violation answer.
-/

namespace CaliforniaLaw.VEH.S22952

/-- Facts about one tow from an off-street parking facility. -/
structure Case where
  /-- The person operates an off-street parking facility (P01). -/
  isOffStreetOperator : Bool := true
  /-- The operator towed or removed the vehicle, or authorized its towing and removal (P02, P04). -/
  towedOrAuthorized : Bool := true
  /-- The vehicle was parked for a particular fee covering a period (P02). -/
  feeChargedForPeriod : Bool := false
  /-- Minutes between the expiration of the paid period and the tow; negative if towed before expiration (P02). -/
  minutesAfterExpiry : Int := 0
  /-- The facility was held open for public use (P04). -/
  heldOpenForPublic : Bool := false
  /-- No attendant was on duty and no other facility permitted the patron to pay at the time the vehicle was first parked (P04). -/
  noAttendantOrPaymentMeans : Bool := false
  deriving DecidableEq, Repr

/-- True if the operator is guilty of a violation: towed within 24 hours (1440 minutes) of the expiration of the paid period (P02), or towed from a public-use facility that had no attendant or payment means when the vehicle was first parked (P04). Does NOT cover the operator's right to charge parking fees (P03, P05). -/
/- P01: "Every person engaged in the operation of off-street parking facilities is guilty of a violation, who:"
   P02: "(a) Tows or removes or authorizes the towing and removal of any vehicle within 24 hours of the expiration of the period for which a particular fee is charged."
   P04: "(b) Tows or removes or authorizes the towing and removal of any vehicle when such parking facilities are held open for public use and there was no attendant on duty or other facilities permitting the patron to pay or remit the parking charges at the time such vehicle was first parked."
   Reading: "within 24 hours of" is taken as a distance of at most 1440 minutes either side of expiry (inclusive); a tow before expiry but within 24 hours of it counts. -/
def isViolation (c : Case) : Bool :=
  c.isOffStreetOperator && c.towedOrAuthorized
  && ((c.feeChargedForPeriod
        && decide (-1440 ≤ c.minutesAfterExpiry) && decide (c.minutesAfterExpiry ≤ 1440))
      || (c.heldOpenForPublic && c.noAttendantOrPaymentMeans))

-- Tests
#guard isViolation {} = false
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := 0 } = true
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := 1440 } = true
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := 1441 } = false
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := -30 } = true
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := -1440 } = true
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := -1441 } = false
#guard isViolation { minutesAfterExpiry := 10 } = false
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := 10, towedOrAuthorized := false } = false
#guard isViolation { feeChargedForPeriod := true, minutesAfterExpiry := 10, isOffStreetOperator := false } = false
#guard isViolation { heldOpenForPublic := true, noAttendantOrPaymentMeans := true } = true
#guard isViolation { heldOpenForPublic := true } = false
#guard isViolation { noAttendantOrPaymentMeans := true } = false
#guard isViolation { heldOpenForPublic := true, noAttendantOrPaymentMeans := true, towedOrAuthorized := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- towed 1 hour after expiry (P01 P02): within 24 hours
#guard (isViolation ({ feeChargedForPeriod := true, minutesAfterExpiry := 60 } : Case) == true)

-- towed at expiry (P02): within 24 hours
#guard (isViolation ({ feeChargedForPeriod := true, minutesAfterExpiry := 0 } : Case) == true)

-- towed 1439 minutes after (P02): under 24 hours
#guard (isViolation ({ feeChargedForPeriod := true, minutesAfterExpiry := 1439 } : Case) == true)

-- towed 1441 minutes after (P02): beyond 24 hours
#guard (isViolation ({ feeChargedForPeriod := true, minutesAfterExpiry := 1441 } : Case) == false)

-- towed 2 days after (P02): beyond 24 hours
#guard (isViolation ({ feeChargedForPeriod := true, minutesAfterExpiry := 2880 } : Case) == false)

-- not an operator (P01): applies to off-street parking operators
#guard (isViolation ({ isOffStreetOperator := false, feeChargedForPeriod := true, minutesAfterExpiry := 60 } : Case) == false)

-- not towed (P02 P04): no tow
#guard (isViolation ({ towedOrAuthorized := false, feeChargedForPeriod := true, minutesAfterExpiry := 60, heldOpenForPublic := true, noAttendantOrPaymentMeans := true } : Case) == false)

-- public lot, no attendant (P04): (b)
#guard (isViolation ({ heldOpenForPublic := true, noAttendantOrPaymentMeans := true } : Case) == true)

-- public lot with attendant (P04): payment means available
#guard (isViolation ({ heldOpenForPublic := true } : Case) == false)

-- private lot, no attendant (P04): not held open for public use
#guard (isViolation ({ noAttendantOrPaymentMeans := true } : Case) == false)

-- late tow from public unattended lot (P02 P04): (b) applies independently
#guard (isViolation ({ feeChargedForPeriod := true, minutesAfterExpiry := 2880, heldOpenForPublic := true, noAttendantOrPaymentMeans := true } : Case) == true)

-- default tow facts (P02 P04): no fee period, not public unattended
#guard (isViolation ({} : Case) == false)

-- public unattended lot, not operator (P01 P04): applies to operators
#guard (isViolation ({ isOffStreetOperator := false, heldOpenForPublic := true, noAttendantOrPaymentMeans := true } : Case) == false)

end CaliforniaLaw.VEH.S22952

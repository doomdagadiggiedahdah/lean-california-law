/-!
# Vehicle Code § 23305

Status: **passed**

## The law

Stats. 2022, Ch. 969, Sec. 5 (AB 2594, 2021-22 session). In force from 2024-07-01.

**P01** (a) An issuing agency shall allow a driver of a rental vehicle to register the rental vehicle to a transponder or other electronic toll payment device account with the issuing agency prior to traveling on the issuing agency’s toll facility for the purpose of paying all tolls with a credit or debit card.

**P02** The issuing agency may require the use of a transponder for this purpose.

**P03** (b) The public entities operating or planning to implement a toll facility in this state shall cooperate to publish an internet website at which the public and rental car agencies can view and download, or that provides direct links to, information about how to open an account or acquire a transponder or other electronic toll payment device, for use of each issuing agency’s
toll facility.

**P04** The rental car agency shall provide the customer with a written or electronic notice, including the electronic link for the internet website.

**P05** The notice shall be separate from the rental contract and, if an electronic notice, emailed to the rental customer.

**P06** (c) This section shall become operative on July 1, 2024.
-/

/-!
## Choices made where the text is open

- The rental car agency's notice duty does not say when the notice must be given (before the rental? at booking?). The header has no timing fact, so I return true whenever the party is a rental car agency and the section is operative.
- The notice must include a link to the website the public entities must publish. If that website does not exist yet, the text does not say what happens. The header has no fact for it.
- "The issuing agency may require the use of a transponder": I read this as letting the agency refuse a driver who has no transponder. The text does not say what happens if the driver cannot easily get one.
- "Written or electronic notice ... separate from the rental contract": the P05 rule that an electronic notice must be emailed is not tracked, since the function only says whether the notice must be given.
-/

/-!
## Points a checker marked as unclear or missing

- P02 lets the agency 'require the use of a transponder'. The code reads this as letting the agency refuse a driver who has no transponder. That is a fair reading.
- the P05 form requirements (notice separate from the contract; electronic notice must be emailed) and the P03 website duty on public entities are not modeled. The model can't tell whether a particular notice complies.
-/

namespace CaliforniaLaw.VEH.S23305

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 7
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts for VEH 23305. -/
structure Case where
  /-- Date on which the question is asked; the section is operative from July 1, 2024 (P06). -/
  today : Date := {}
  /-- The toll facility's operator is an issuing agency (P01). -/
  isIssuingAgency : Bool := true
  /-- The person is the driver of a rental vehicle (P01). -/
  isRentalDriver : Bool := true
  /-- The driver asks to register the rental vehicle to a transponder or electronic toll account before traveling on the toll facility (P01). -/
  registersBeforeTravel : Bool := true
  /-- The purpose is paying all tolls with a credit or debit card (P01). -/
  forPayingAllTollsByCard : Bool := true
  /-- The issuing agency requires use of a transponder for this registration (P02). -/
  agencyRequiresTransponder : Bool := false
  /-- The driver has or offers a transponder for the registration (P02). -/
  driverHasTransponder : Bool := false
  /-- The party is a rental car agency renting the vehicle to a customer (P04). -/
  isRentalCarAgency : Bool := false
  deriving DecidableEq, Repr

/- Helper: "(c) This section shall become operative on July 1, 2024." True on or after that date. -/
def isOperative (c : Case) : Bool :=
  decide (c.today.year > 2024 ∨
    (c.today.year = 2024 ∧ (c.today.month > 7 ∨ (c.today.month = 7 ∧ c.today.day ≥ 1))))

/-- Whether the issuing agency must accept the driver's registration (true = must allow). False if the section is not yet operative, the conditions are not met, or the agency lawfully requires a transponder and the driver has none (P02). -/
/- "(a) An issuing agency shall allow a driver of a rental vehicle to register the rental vehicle to a
   transponder or other electronic toll payment device account with the issuing agency prior to traveling
   on the issuing agency's toll facility for the purpose of paying all tolls with a credit or debit card.
   The issuing agency may require the use of a transponder for this purpose." -/
def agencyMustAllowRegistration (c : Case) : Bool :=
  isOperative c && c.isIssuingAgency && c.isRentalDriver && c.registersBeforeTravel &&
    c.forPayingAllTollsByCard && !(c.agencyRequiresTransponder && !c.driverHasTransponder)

/-- Whether the rental car agency must give the customer a notice with the website link, separate from the rental contract and emailed if electronic (P04, P05). False before the operative date. -/
/- "The rental car agency shall provide the customer with a written or electronic notice, including the
   electronic link for the internet website. The notice shall be separate from the rental contract and,
   if an electronic notice, emailed to the rental customer." -/
def rentalAgencyMustGiveSeparateNotice (c : Case) : Bool :=
  isOperative c && c.isRentalCarAgency

#guard agencyMustAllowRegistration {} = true
#guard agencyMustAllowRegistration { today := { year := 2024, month := 6, day := 30 } } = false
#guard agencyMustAllowRegistration { today := { year := 2024, month := 7, day := 1 } } = true
#guard agencyMustAllowRegistration { today := { year := 2025, month := 1, day := 1 } } = true
#guard agencyMustAllowRegistration { today := { year := 2023, month := 12, day := 31 } } = false
#guard agencyMustAllowRegistration { agencyRequiresTransponder := true, driverHasTransponder := false } = false
#guard agencyMustAllowRegistration { agencyRequiresTransponder := true, driverHasTransponder := true } = true
#guard agencyMustAllowRegistration { isIssuingAgency := false } = false
#guard agencyMustAllowRegistration { forPayingAllTollsByCard := false } = false
#guard rentalAgencyMustGiveSeparateNotice { isRentalCarAgency := true } = true
#guard rentalAgencyMustGiveSeparateNotice {} = false
#guard rentalAgencyMustGiveSeparateNotice { isRentalCarAgency := true, today := { year := 2024, month := 6, day := 30 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- operative day, all conditions (P01 P06): July 1, 2024 operative
#guard (agencyMustAllowRegistration {} == true)

-- day before operative (P06): not yet operative
#guard (agencyMustAllowRegistration {today := {year := 2024, month := 6, day := 30}} == false)

-- day after operative (P06): operative
#guard (agencyMustAllowRegistration {today := {year := 2024, month := 7, day := 2}} == true)

-- December of prior year (P06): earlier year
#guard (agencyMustAllowRegistration {today := {year := 2023, month := 12, day := 31}} == false)

-- not issuing agency (P01): duty on issuing agency
#guard (agencyMustAllowRegistration {isIssuingAgency := false} == false)

-- not rental driver (P01): driver of rental vehicle
#guard (agencyMustAllowRegistration {isRentalDriver := false} == false)

-- not before travel (P01): prior to traveling
#guard (agencyMustAllowRegistration {registersBeforeTravel := false} == false)

-- not for card payment (P01): purpose of paying by card
#guard (agencyMustAllowRegistration {forPayingAllTollsByCard := false} == false)

-- transponder required, none (P02): may require transponder
#guard (agencyMustAllowRegistration {agencyRequiresTransponder := true, driverHasTransponder := false} == false)

-- transponder required, has one (P02): requirement met
#guard (agencyMustAllowRegistration {agencyRequiresTransponder := true, driverHasTransponder := true} == true)

-- notice by rental agency (P04 P05): must give notice
#guard (rentalAgencyMustGiveSeparateNotice {isRentalCarAgency := true} == true)

-- notice before operative (P04 P06): not yet operative
#guard (rentalAgencyMustGiveSeparateNotice {isRentalCarAgency := true, today := {year := 2024, month := 6, day := 30}} == false)

-- notice not rental agency (P04): duty on rental car agency
#guard (rentalAgencyMustGiveSeparateNotice {isRentalCarAgency := false} == false)

-- notice later date (P04 P06): operative
#guard (rentalAgencyMustGiveSeparateNotice {isRentalCarAgency := true, today := {year := 2025, month := 3, day := 15}} == true)

-- notice prior December (P06): earlier year
#guard (rentalAgencyMustGiveSeparateNotice {isRentalCarAgency := true, today := {year := 2023, month := 12, day := 31}} == false)

end CaliforniaLaw.VEH.S23305

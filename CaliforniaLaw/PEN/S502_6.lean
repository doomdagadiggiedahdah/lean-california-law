/-!
# Penal Code § 502.6

Status: **passed**

## The law

Stats. 2002, Ch. 861, Sec. 1 (SB 1259, 2001-02 session). In force from 2003-01-01.

**P01** (a) Any person who knowingly, willfully, and with the intent to defraud, possesses a scanning device, or who knowingly, willfully, and with intent to defraud, uses a scanning device to access, read, obtain, memorize or store, temporarily or permanently, information encoded on the magnetic strip or stripe of a payment card without the permission of the authorized user of the payment card is guilty of a misdemeanor, punishable by a term in a county jail not to exceed one year, or a fine of one thousand dollars ($1,000), or both the imprisonment
and fine.

**P02** (b) Any person who knowingly, willfully, and with the intent to defraud, possesses a reencoder, or who knowingly, willfully, and with intent to defraud, uses a reencoder to place encoded information on the magnetic strip or stripe of a payment card or any electronic medium that allows an authorized transaction to occur, without the permission of the authorized user of the payment card from which the information is being reencoded is guilty of a misdemeanor, punishable by a term in a county jail not to exceed one year, or a fine of one thousand dollars ($1,000), or both the imprisonment and fine.

**P03** (c) Any scanning device or reencoder described in subdivision (e) owned by the defendant and possessed or used in violation of subdivision (a) or (b) may be seized and be destroyed as contraband by the sheriff of the county in which the scanning device or reencoder was
seized.

**P04** (d) Any computer, computer system, computer network, or any software or data, owned by the defendant, which is used during the commission of any public offense described in this section or any computer, owned by the defendant, which is used as a repository for the storage of software or data illegally obtained in violation of this section shall be subject to forfeiture.

**P05** (e) As used in this section, the following definitions apply:

**P06** (1) “Scanning device” means a scanner, reader, or any other electronic device that is used to access, read, scan, obtain, memorize, or store, temporarily or permanently, information encoded on the magnetic strip or stripe of a payment card.

**P07** (2) “Reencoder” means an electronic device that places encoded information from
the magnetic strip or stripe of a payment card on to the magnetic strip or stripe of a different payment card.

**P08** (3) “Payment card” means a credit card, debit card, or any other card that is issued to an authorized user and that allows the user to obtain, purchase, or receive goods, services, money, or anything else of value.

**P09** (f) Nothing in this section shall preclude prosecution under any other provision of law.
-/

/-!
## Choices made where the text is open

- Does "without the permission of the authorized user" limit only the "uses" clause or also the "possesses" clause? I applied it to use only (possession with knowing, willful intent to defraud suffices).
- Subdivision (c) refers to devices "described in subdivision (e)"; (e) only has definitions. Probably it means the devices defined there. Seizure and destruction is not modelled.
- Forfeiture under (d): I assumed the two header flags already mean an offense/illegal data, so no separate check of isViolation is made. Should forfeiture also need a conviction?
- "One year" of jail is taken as 365 days.
- The maximum jail term as an exact number of days: "one year" could be 365 or 366. The cases above only check that it falls in that range.
- Whether the authorized user's permission, or the card not being a payment card, also defeats the possession offense (P01/P02 attach "without the permission" to the use clause).
- Whether a computer is forfeitable when no offense under the section is made out.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02: 'without the permission of the authorized user' is applied only to the use branch. That is the grammatical reading, and the code follows it.
- P01/P02: 'a fine of one thousand dollars' is modeled as a $1,000 maximum. The text states a fixed amount rather than a ceiling. For a max-fine function the result is the same.
- one year of jail is modeled as 365 days.
- 'without the permission of the authorized user' is attached only to the use limb; possession with the full mental state is an offense regardless of permission. This follows the grammar of P01/P02.
- 'a fine of one thousand dollars' is modeled as a maximum fine of $1,000; the text does not say 'not to exceed' for the fine.
-/

namespace CaliforniaLaw.PEN.S502_6

/-- Kind of device involved (P06, P07). -/
inductive DeviceKind where
  /-- A scanning device: an electronic device used to access, read, scan, obtain, memorize or store payment-card magnetic-strip data (P06). -/
  | scanningDevice
  /-- A reencoder: an electronic device that places encoded magnetic-strip information from one payment card onto a different payment card (P07). -/
  | reencoder
  /-- Anything else; not covered by subdivisions (a) or (b). -/
  | other
  deriving DecidableEq, Repr

/-- One situation of a defendant and a device (PEN 502.6). -/
structure Case where
  /-- Which kind of device the person possessed or used (P01, P02, P06, P07). -/
  device : DeviceKind := DeviceKind.other
  /-- The person possessed the device (P01, P02). -/
  possessed : Bool := false
  /-- The person used the device: for a scanning device, to access/read/obtain/memorize/store card strip data; for a reencoder, to place encoded information on a card strip or an electronic medium allowing an authorized transaction (P01, P02). -/
  used : Bool := false
  /-- The person acted knowingly (P01, P02). -/
  knowingly : Bool := false
  /-- The person acted willfully (P01, P02). -/
  willfully : Bool := false
  /-- The person acted with intent to defraud (P01, P02). -/
  intentToDefraud : Bool := false
  /-- The card involved is a "payment card": a credit, debit or other card issued to an authorized user that lets the user obtain goods, services, money or value (P08). -/
  cardIsPaymentCard : Bool := true
  /-- The authorized user of the payment card (for a reencoder, the card the information is taken from) gave permission (P01, P02). -/
  authorizedUserPermission : Bool := false
  /-- A computer, computer system/network, software or data owned by the defendant was used during commission of an offense under this section (P04). -/
  ownedComputerUsedInOffense : Bool := false
  /-- A computer owned by the defendant was used as a repository for software or data illegally obtained in violation of this section (P04). -/
  ownedComputerUsedAsRepository : Bool := false
  deriving DecidableEq, Repr

/-- Helper: knowing, willful and with intent to defraud (P01, P02). -/
def hasMensRea (c : Case) : Bool :=
  c.knowingly && c.willfully && c.intentToDefraud

/-- Helper: the device is a scanning device or a reencoder (P06, P07). -/
def deviceCovered (c : Case) : Bool :=
  match c.device with
  | DeviceKind.scanningDevice => true
  | DeviceKind.reencoder => true
  | DeviceKind.other => false

/-- Whether the person commits the offense of subdivision (a) or (b). Does NOT cover other laws (P09) or seizure of the device. -/
-- P01: "Any person who knowingly, willfully, and with the intent to defraud, possesses a scanning device, or who knowingly, willfully, and with intent to defraud, uses a scanning device to access, read, obtain, memorize or store ... information encoded on the magnetic strip or stripe of a payment card without the permission of the authorized user of the payment card is guilty of a misdemeanor"
-- P02: same for a reencoder, "without the permission of the authorized user of the payment card from which the information is being reencoded".
-- Reading: "without the permission" attaches to the using limb only; possession with the mental state is enough by itself.
def isViolation (c : Case) : Bool :=
  hasMensRea c && deviceCovered c
    && (c.possessed || (c.used && c.cardIsPaymentCard && !c.authorizedUserPermission))

/-- Maximum county jail term in days for the offense (0 if no offense). Does NOT say whether jail is actually imposed; the punishment may be jail, fine, or both (P01, P02). -/
-- "punishable by a term in a county jail not to exceed one year" (one year taken as 365 days)
def maxJailDays (c : Case) : Nat :=
  if isViolation c then 365 else 0

/-- Maximum fine in cents for the offense (0 if no offense). Does NOT cover other penalties or assessments (P01, P02). -/
-- "or a fine of one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 100000 else 0

/-- Whether the defendant's computer, system, network, software or data is subject to forfeiture under subdivision (d). Does NOT cover seizure/destruction of the scanning device or reencoder (P03). -/
-- P04: "Any computer, computer system, computer network, or any software or data, owned by the defendant, which is used during the commission of any public offense described in this section or any computer, owned by the defendant, which is used as a repository for the storage of software or data illegally obtained in violation of this section shall be subject to forfeiture."
-- Reading: either field alone suffices; the fields already state the link to an offense under this section.
def computerForfeitable (c : Case) : Bool :=
  c.ownedComputerUsedInOffense || c.ownedComputerUsedAsRepository

def fullIntent : Case :=
  { device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := true }

#guard isViolation fullIntent == true
#guard isViolation { fullIntent with knowingly := false } == false
#guard isViolation { fullIntent with willfully := false } == false
#guard isViolation { fullIntent with intentToDefraud := false } == false
#guard isViolation { fullIntent with device := DeviceKind.other } == false
#guard isViolation { fullIntent with device := DeviceKind.reencoder } == true
#guard isViolation { fullIntent with possessed := false } == false
#guard isViolation { fullIntent with possessed := false, used := true } == true
#guard isViolation { fullIntent with possessed := false, used := true, authorizedUserPermission := true } == false
#guard isViolation { fullIntent with possessed := false, used := true, cardIsPaymentCard := false } == false
#guard isViolation { fullIntent with authorizedUserPermission := true } == true
#guard isViolation { fullIntent with cardIsPaymentCard := false } == true
#guard maxJailDays fullIntent == 365
#guard maxJailDays { fullIntent with knowingly := false } == 0
#guard maxFineCents fullIntent == 100000
#guard maxFineCents {} == 0
#guard computerForfeitable {} == false
#guard computerForfeitable { ownedComputerUsedInOffense := true } == true
#guard computerForfeitable { ownedComputerUsedAsRepository := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- possess scanner with intent (P01): possession knowingly, willfully, with intent to defraud
#guard (isViolation {device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := true} == true)

-- use scanner without permission (P01): use without permission of authorized user
#guard (isViolation {device := DeviceKind.scanningDevice, used := true, knowingly := true, willfully := true, intentToDefraud := true} == true)

-- use scanner with permission, no possession (P01): use offense requires lack of permission
#guard (isViolation {device := DeviceKind.scanningDevice, used := true, knowingly := true, willfully := true, intentToDefraud := true, authorizedUserPermission := true} == false)

-- possess scanner without intent (P01): intent to defraud required
#guard (isViolation {device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := false} == false)

-- possess scanner not knowingly (P01): knowingly required
#guard (isViolation {device := DeviceKind.scanningDevice, possessed := true, knowingly := false, willfully := true, intentToDefraud := true} == false)

-- reencoder used without permission (P02): (b)
#guard (isViolation {device := DeviceKind.reencoder, used := true, knowingly := true, willfully := true, intentToDefraud := true} == true)

-- reencoder possessed, not willful (P02): willfully required
#guard (isViolation {device := DeviceKind.reencoder, possessed := true, knowingly := true, willfully := false, intentToDefraud := true} == false)

-- reencoder possessed with intent (P02): possession offense
#guard (isViolation {device := DeviceKind.reencoder, possessed := true, knowingly := true, willfully := true, intentToDefraud := true} == true)

-- other device (P01 P02): not a scanning device or reencoder
#guard (isViolation {device := DeviceKind.other, possessed := true, used := true, knowingly := true, willfully := true, intentToDefraud := true} == false)

-- scanner neither possessed nor used (P01): no act
#guard (isViolation {device := DeviceKind.scanningDevice, knowingly := true, willfully := true, intentToDefraud := true} == false)

-- max jail for offense is one year (P01): not to exceed one year (365 or 366 days)
#guard (decide (maxJailDays {device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := true} ≥ 365) && decide (maxJailDays {device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := true} ≤ 366))

-- max jail reencoder is one year (P02): one year
#guard (decide (maxJailDays {device := DeviceKind.reencoder, used := true, knowingly := true, willfully := true, intentToDefraud := true} ≥ 365) && decide (maxJailDays {device := DeviceKind.reencoder, used := true, knowingly := true, willfully := true, intentToDefraud := true} ≤ 366))

-- max jail no offense (P01): no offense
#guard (maxJailDays {device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := false} == 0)

-- max fine scanner (P01): $1,000
#guard (maxFineCents {device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := true} == 100000)

-- max fine reencoder (P02): $1,000
#guard (maxFineCents {device := DeviceKind.reencoder, used := true, knowingly := true, willfully := true, intentToDefraud := true} == 100000)

-- max fine no offense (P01): no offense
#guard (maxFineCents {device := DeviceKind.other, possessed := true, knowingly := true, willfully := true, intentToDefraud := true} == 0)

-- computer used in offense (P04): forfeiture
#guard (computerForfeitable {device := DeviceKind.scanningDevice, used := true, knowingly := true, willfully := true, intentToDefraud := true, ownedComputerUsedInOffense := true} == true)

-- computer used as repository (P04): repository of illegally obtained data
#guard (computerForfeitable {device := DeviceKind.reencoder, used := true, knowingly := true, willfully := true, intentToDefraud := true, ownedComputerUsedAsRepository := true} == true)

-- no computer involvement (P04): no qualifying use
#guard (computerForfeitable {device := DeviceKind.scanningDevice, used := true, knowingly := true, willfully := true, intentToDefraud := true} == false)

-- audit 1 case 0 (whole section): The possession offense needs only knowing, willful possession of a scanning device with intent to defraud. The payment-card and permission elements belong to the separate 'uses' offense, so the type of card involved does not matter here.
#guard (isViolation { device := DeviceKind.scanningDevice, possessed := true, knowingly := true, willfully := true, intentToDefraud := true, cardIsPaymentCard := false } == true)

end CaliforniaLaw.PEN.S502_6

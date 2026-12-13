/-!
# Penal Code § 502.7

Status: **passed**

## The law

Stats. 1993, Ch. 1014, Sec. 1 (AB 1656, 1993-94 session). In force from 1994-01-01.

**P01** (a) Any person who, knowingly, willfully, and with intent to defraud a person providing telephone or telegraph service, avoids or attempts to avoid, or aids, abets or causes another to avoid the lawful charge, in whole or in part, for telephone or telegraph service by any of the following means is guilty of a misdemeanor or a felony, except as provided in subdivision (g):

**P02** (1) By charging the service to an existing telephone number or credit card number without the authority of
the subscriber thereto or the lawful holder thereof.

**P03** (2) By charging the service to a nonexistent telephone number or credit card number, or to a number associated with telephone service which is suspended or terminated, or to a revoked or canceled (as distinguished from expired) credit card number, notice of the suspension, termination, revocation, or cancellation of the telephone service or credit card having been given to the subscriber thereto or the holder thereof.

**P04** (3) By use of a code, prearranged scheme, or other similar stratagem or device whereby the person, in effect, sends or receives information.

**P05** (4) By rearranging, tampering with, or making connection with telephone or telegraph facilities or equipment, whether physically, electrically, acoustically, inductively, or otherwise, or by using telephone or
telegraph service with knowledge or reason to believe that the rearrangement, tampering, or connection existed at the time of the use.

**P06** (5) By using any other deception, false pretense, trick, scheme, device, conspiracy, or means, including the fraudulent use of false, altered, or stolen identification.

**P07** (b) Any person who does either of the following is guilty of a misdemeanor or a felony, except as provided in subdivision (g):

**P08** (1) Makes, possesses, sells, gives, or otherwise transfers to another, or offers or advertises any instrument, apparatus, or device with intent to use it or with knowledge or reason to believe it is intended to be used to avoid any lawful telephone or telegraph toll charge or to conceal the existence or place of origin or destination of any telephone or telegraph message.

**P09** (2) Sells, gives, or otherwise transfers to another or offers, or advertises plans or instructions for making or assembling an instrument, apparatus, or device described in paragraph (1) of this subdivision with knowledge or reason to believe that they may be used to make or assemble the instrument, apparatus, or device.

**P10** (c) Any person who publishes the number or code of an existing, canceled, revoked, expired, or nonexistent credit card, or the numbering or coding which is employed in the issuance of credit cards, with the intent that it be used or with knowledge or reason to believe that it will be used to avoid the payment of any lawful telephone or telegraph toll charge is guilty of a misdemeanor.

**P11** Subdivision (g) shall not apply to this subdivision.

**P12** As used in this section, “publishes” means the communication of information to any one or more persons, either orally, in person or
by telephone, radio, or television, or electronic means, including, but not limited to, a bulletin board system, or in a writing of any kind, including without limitation a letter or memorandum, circular or handbill, newspaper, or magazine article, or book.

**P13** (d) Any person who is the issuee of a calling card, credit card, calling code, or any other means or device for the legal use of telecommunications services and who receives anything of value for knowingly allowing another person to use the means or device in order to fraudulently obtain telecommunications services is guilty of a misdemeanor or a felony, except as provided in subdivision (g).

**P14** (e) Subdivision (a) applies when the telephone or telegraph communication involved either originates or terminates, or both originates and terminates, in this state, or when the charges for service would have been billable, in normal
course, by a person providing telephone or telegraph service in this state, but for the fact that the charge for service was avoided, or attempted to be avoided, by one or more of the means set forth in subdivision (a).

**P15** (f) Jurisdiction of an offense under this section is in the jurisdictional territory where the telephone call or telegram involved in the offense originates or where it terminates, or the jurisdictional territory to which the bill for the service is sent or would have been sent but for the fact that the service was obtained or attempted to be obtained by one or more of the means set forth in subdivision (a).

**P16** (g) Theft of any telephone or telegraph services under this section by a person who has a prior misdemeanor or felony conviction for theft of services under this section within the past five years, is a felony.

**P17** (h) Any person or telephone company defrauded by any acts prohibited under this section shall be entitled to restitution for the entire amount of the charges avoided from any person or persons convicted under this section.

**P18** (i) Any instrument, apparatus, device, plans, instructions, or written publication described in subdivision (b) or (c) may be seized under warrant or incident to a lawful arrest, and, upon the conviction of a person for a violation of subdivision (a), (b), or (c), the instrument, apparatus, device, plans, instructions, or written publication may be destroyed as contraband by the sheriff of the county in which the person was convicted or turned over to the person providing telephone or telegraph service in the territory in which it was seized.

**P19** (j) Any computer, computer system, computer network, or any
software or data, owned by the defendant, which is used during the commission of any public offense described in this section or any computer, owned by the defendant, which is used as a repository for the storage of software or data illegally obtained in violation of this section shall be subject to forfeiture.
-/

/-!
## Choices made where the text is open

- (g) says "Theft of any telephone or telegraph services": does it raise only subdivision (a) to a felony, or also (b) and (d)? Modelled as raising (a), (b) and (d) (the header's grade note says so); (c) is excluded by P11.
- Do (b) offenses require knowing/willful/intent to defraud like (a)? Modelled: no, only the deviceIntendedForAvoidance fact. (d) requires knowingly only.
- Does forfeiture under (j) need a conviction? The text does not say; modelled as not needed.
- Must the "notice" in (a)(2) be shown for each kind of number? Taken as part of meansNonexistentOrCanceledNumber.
- The "past five years" for the prior conviction is a given fact; how it is counted is not decided here.
- Header fact possibly missing: californiaNexus is only checked for (a), per P14; (b), (c), (d) have no nexus rule in the text.
- Whether subdivisions (b), (c) and (d) also need the knowingly/willfully flags. The section doesn't say for (b) or (c), and for (d) it says only "knowingly". The cases above set both flags to true.
- Whether a computer is forfeitable when the person has not been convicted or no offense was made out.
-/

/-!
## Points a checker marked as unclear or missing

- P16 makes 'theft of any telephone or telegraph services under this section' by a repeat offender a felony. The code applies this to (b) device/plans offences and (d) issuee offences as well as (a). Making or possessing a device is arguably not 'theft of services', but (b) and (d) both say 'except as provided in subdivision (g)', so the code's reading is fair.
- for (d), the code requires both knowingly and issueeReceivedValueAllowingUse, even though the second field's description already includes 'knowingly'. This only matters for contradictory inputs.
- P15 jurisdiction and P18 seizure/destruction are not modelled.
- restitution (P17) is owed to 'any person or telephone company defrauded'. The model has no fact for whether there is a defrauded party, and returns the full avoided amount for any conviction.
-/

namespace CaliforniaLaw.PEN.S502_7

/-- Which kind of act is charged (P01, P07, P10, P13). -/
inductive Conduct where
  /-- Avoiding or attempting to avoid, or aiding/abetting/causing another to avoid, lawful telephone or telegraph charges, subdivision (a) (P01). -/
  | avoidCharges
  /-- Making, possessing, selling, transferring or offering a device, or selling/transferring/advertising plans or instructions for one, subdivision (b) (P07-P09). -/
  | deviceOrPlans
  /-- Publishing a credit card number or code, subdivision (c) (P10). -/
  | publishCardNumber
  /-- Issuee of a calling/credit card or code receiving value for allowing another to use it fraudulently, subdivision (d) (P13). -/
  | issueeAllowingUse
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Grade of the offense (P01, P10, P16). -/
inductive Grade where
  /-- No offense under this section. -/
  | noOffense
  /-- A misdemeanor only. -/
  | misdemeanor
  /-- Either a misdemeanor or a felony (a "wobbler"). -/
  | misdemeanorOrFelony
  /-- A felony. -/
  | felony
  deriving DecidableEq, Repr

/-- One person's act and its context (PEN 502.7). Money in cents. -/
structure Case where
  /-- Kind of act (P01, P07, P10, P13). -/
  conduct : Conduct := Conduct.other
  /-- Acted knowingly (P01, P13). -/
  knowingly : Bool := false
  /-- Acted willfully (P01, P13). -/
  willfully : Bool := false
  /-- Acted with intent to defraud a person providing telephone or telegraph service (P01). -/
  intentToDefraudProvider : Bool := false
  /-- Means (a)(1): charged service to an existing number/card without authority of the subscriber or holder (P02). -/
  meansUnauthorizedExistingNumber : Bool := false
  /-- Means (a)(2): charged to a nonexistent number, or one suspended, terminated, revoked or canceled (not merely expired) with notice given (P03). -/
  meansNonexistentOrCanceledNumber : Bool := false
  /-- Means (a)(3): code, prearranged scheme or similar stratagem (P04). -/
  meansCodeOrScheme : Bool := false
  /-- Means (a)(4): rearranging, tampering or connecting with facilities or equipment, or using service knowing of it (P05). -/
  meansTampering : Bool := false
  /-- Means (a)(5): any other deception, false pretense, trick, scheme, device, conspiracy or means (P06). -/
  meansOtherDeception : Bool := false
  /-- The call or telegram originates or terminates in this state, or charges would normally be billable by a provider in this state (P14). Applies to subdivision (a). -/
  californiaNexus : Bool := false
  /-- For (b): the act was with intent to use, or knowledge or reason to believe the device would be used, to avoid lawful toll charges or conceal origin/destination of a message; for plans, with knowledge or reason to believe they may be used to make the device (P08, P09). -/
  deviceIntendedForAvoidance : Bool := false
  /-- For (c): the person published the number/code (communicated to one or more persons) with intent or knowledge or reason to believe it would be used to avoid lawful toll charges (P10, P12). -/
  publishedWithIntentOrKnowledge : Bool := false
  /-- For (d): the person is the issuee of the card/code, received something of value, and knowingly allowed another to use it to fraudulently obtain telecommunications service (P13). -/
  issueeReceivedValueAllowingUse : Bool := false
  /-- The person has a prior misdemeanor or felony conviction for theft of services under this section within the past five years (P16). -/
  priorTheftOfServicesConvictionWithin5Years : Bool := false
  /-- Total charges avoided, in cents (P17). -/
  chargesAvoidedCents : Nat := 0
  /-- The person was convicted under this section (P17, P18). -/
  convicted : Bool := false
  /-- A computer, system, network, software or data owned by the defendant was used in the offense, or a computer owned by the defendant was used as a repository of illegally obtained software or data (P19). -/
  ownedComputerUsedInOffenseOrRepository : Bool := false
  deriving DecidableEq, Repr

/-- Helper: any one of the five means in (a)(1)-(a)(5) (P02-P06). -/
def anyMeans (c : Case) : Bool :=
  c.meansUnauthorizedExistingNumber || c.meansNonexistentOrCanceledNumber || c.meansCodeOrScheme ||
    c.meansTampering || c.meansOtherDeception

/-- Helper: the grade of a wobbler offense, made a felony by a prior conviction (P16). -/
def wobbler (c : Case) : Grade :=
  if c.priorTheftOfServicesConvictionWithin5Years then Grade.felony else Grade.misdemeanorOrFelony

/-- Grade of the offense for this act; a person with a prior theft-of-services conviction within five years commits a felony under (g) (not for subdivision (c), which is always a misdemeanor) (P01, P07, P10, P11, P13, P16). Does NOT cover jurisdiction/venue (P15). -/
-- P01: "Any person who, knowingly, willfully, and with intent to defraud a person providing
-- telephone or telegraph service, avoids or attempts to avoid ... the lawful charge ... by any of
-- the following means is guilty of a misdemeanor or a felony, except as provided in subdivision (g)".
-- P14: (a) applies when the communication originates or terminates in this state (or would be billable here).
-- P07-P09: (b) devices or plans, "misdemeanor or a felony, except as provided in subdivision (g)".
-- P10-P11: (c) publishing a card number "is guilty of a misdemeanor. Subdivision (g) shall not apply
-- to this subdivision."
-- P13: (d) issuee who "receives anything of value for knowingly allowing another person to use the
-- means or device in order to fraudulently obtain telecommunications services is guilty of a
-- misdemeanor or a felony, except as provided in subdivision (g)".
-- P16: "Theft of any telephone or telegraph services under this section by a person who has a prior
-- ... conviction for theft of services under this section within the past five years, is a felony."
-- Plainest reading: (g) raises (a), (b) and (d) to a felony (see the open points above).
def offenseGrade (c : Case) : Grade :=
  match c.conduct with
  | Conduct.avoidCharges =>
      if c.knowingly && c.willfully && c.intentToDefraudProvider && c.californiaNexus && anyMeans c
      then wobbler c else Grade.noOffense
  | Conduct.deviceOrPlans =>
      if c.deviceIntendedForAvoidance then wobbler c else Grade.noOffense
  | Conduct.publishCardNumber =>
      if c.publishedWithIntentOrKnowledge then Grade.misdemeanor else Grade.noOffense
  | Conduct.issueeAllowingUse =>
      if c.knowingly && c.issueeReceivedValueAllowingUse then wobbler c else Grade.noOffense
  | Conduct.other => Grade.noOffense

/-- Restitution in cents owed to the defrauded person or telephone company by a convicted person: the entire amount of charges avoided (0 if not convicted) (P17). -/
-- P17: "shall be entitled to restitution for the entire amount of the charges avoided from any
-- person or persons convicted under this section."
def restitutionOwedCents (c : Case) : Nat :=
  if c.convicted then c.chargesAvoidedCents else 0

/-- Whether the defendant's computer, system, network, software or data is subject to forfeiture (P19). Does NOT cover contraband seizure or destruction of devices (P18). -/
-- P19: "Any computer ... owned by the defendant, which is used during the commission of any public
-- offense described in this section ... shall be subject to forfeiture."
def computerForfeitable (c : Case) : Bool :=
  c.ownedComputerUsedInOffenseOrRepository

#guard (offenseGrade { conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, californiaNexus := true, meansCodeOrScheme := true }) == Grade.misdemeanorOrFelony
#guard (offenseGrade { conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, californiaNexus := true, meansCodeOrScheme := true, priorTheftOfServicesConvictionWithin5Years := true }) == Grade.felony
#guard (offenseGrade { conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, californiaNexus := true }) == Grade.noOffense
#guard (offenseGrade { conduct := Conduct.avoidCharges, knowingly := true, willfully := false, intentToDefraudProvider := true, californiaNexus := true, meansTampering := true }) == Grade.noOffense
#guard (offenseGrade { conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := false, californiaNexus := true, meansOtherDeception := true }) == Grade.noOffense
#guard (offenseGrade { conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, californiaNexus := false, meansOtherDeception := true }) == Grade.noOffense
#guard (offenseGrade { conduct := Conduct.deviceOrPlans, deviceIntendedForAvoidance := true }) == Grade.misdemeanorOrFelony
#guard (offenseGrade { conduct := Conduct.deviceOrPlans, deviceIntendedForAvoidance := true, priorTheftOfServicesConvictionWithin5Years := true }) == Grade.felony
#guard (offenseGrade { conduct := Conduct.deviceOrPlans }) == Grade.noOffense
#guard (offenseGrade { conduct := Conduct.publishCardNumber, publishedWithIntentOrKnowledge := true }) == Grade.misdemeanor
#guard (offenseGrade { conduct := Conduct.publishCardNumber, publishedWithIntentOrKnowledge := true, priorTheftOfServicesConvictionWithin5Years := true }) == Grade.misdemeanor
#guard (offenseGrade { conduct := Conduct.issueeAllowingUse, knowingly := true, issueeReceivedValueAllowingUse := true }) == Grade.misdemeanorOrFelony
#guard (offenseGrade { conduct := Conduct.issueeAllowingUse, knowingly := false, issueeReceivedValueAllowingUse := true }) == Grade.noOffense
#guard (offenseGrade {}) == Grade.noOffense
#guard (restitutionOwedCents { convicted := true, chargesAvoidedCents := 12345 }) == 12345
#guard (restitutionOwedCents { convicted := false, chargesAvoidedCents := 12345 }) == 0
#guard (computerForfeitable { ownedComputerUsedInOffenseOrRepository := true }) == true
#guard (computerForfeitable {}) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) tampering with all elements (P01 P05 P14): misdemeanor or felony
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, meansTampering := true, californiaNexus := true} == Grade.misdemeanorOrFelony)

-- (a) with prior within 5 years (P01 P16): (g) prior conviction makes it a felony
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, meansUnauthorizedExistingNumber := true, californiaNexus := true, priorTheftOfServicesConvictionWithin5Years := true} == Grade.felony)

-- (a) no intent to defraud (P01): intent to defraud required
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := false, meansTampering := true, californiaNexus := true} == Grade.noOffense)

-- (a) not knowingly (P01): knowingly required
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := false, willfully := true, intentToDefraudProvider := true, meansCodeOrScheme := true, californiaNexus := true} == Grade.noOffense)

-- (a) not willfully (P01): willfully required
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := false, intentToDefraudProvider := true, meansOtherDeception := true, californiaNexus := true} == Grade.noOffense)

-- (a) no listed means (P01): must be by one of the listed means
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, californiaNexus := true} == Grade.noOffense)

-- (a) no California nexus (P14): subdivision (a) applies only with the California connection
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, meansTampering := true, californiaNexus := false} == Grade.noOffense)

-- (a) canceled number means (P01 P03): means (a)(2)
#guard (offenseGrade {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, meansNonexistentOrCanceledNumber := true, californiaNexus := true} == Grade.misdemeanorOrFelony)

-- (b) device (P07 P08): (b) misdemeanor or felony
#guard (offenseGrade {conduct := Conduct.deviceOrPlans, knowingly := true, willfully := true, deviceIntendedForAvoidance := true} == Grade.misdemeanorOrFelony)

-- (b) device with prior (P07 P16): (b) is subject to (g)
#guard (offenseGrade {conduct := Conduct.deviceOrPlans, knowingly := true, willfully := true, deviceIntendedForAvoidance := true, priorTheftOfServicesConvictionWithin5Years := true} == Grade.felony)

-- (b) no intent or knowledge (P08): intent or knowledge element missing
#guard (offenseGrade {conduct := Conduct.deviceOrPlans, knowingly := true, willfully := true, deviceIntendedForAvoidance := false} == Grade.noOffense)

-- (c) publication (P10): (c) is a misdemeanor
#guard (offenseGrade {conduct := Conduct.publishCardNumber, knowingly := true, willfully := true, publishedWithIntentOrKnowledge := true} == Grade.misdemeanor)

-- (c) publication with prior (P10 P11): (g) does not apply to (c)
#guard (offenseGrade {conduct := Conduct.publishCardNumber, knowingly := true, willfully := true, publishedWithIntentOrKnowledge := true, priorTheftOfServicesConvictionWithin5Years := true} == Grade.misdemeanor)

-- (c) without intent (P10): intent/knowledge required
#guard (offenseGrade {conduct := Conduct.publishCardNumber, knowingly := true, willfully := true, publishedWithIntentOrKnowledge := false} == Grade.noOffense)

-- (d) issuee (P13): (d) misdemeanor or felony
#guard (offenseGrade {conduct := Conduct.issueeAllowingUse, knowingly := true, willfully := true, issueeReceivedValueAllowingUse := true} == Grade.misdemeanorOrFelony)

-- (d) issuee with prior (P13 P16): (g)
#guard (offenseGrade {conduct := Conduct.issueeAllowingUse, knowingly := true, willfully := true, issueeReceivedValueAllowingUse := true, priorTheftOfServicesConvictionWithin5Years := true} == Grade.felony)

-- (d) no value received (P13): elements missing
#guard (offenseGrade {conduct := Conduct.issueeAllowingUse, knowingly := true, willfully := true, issueeReceivedValueAllowingUse := false} == Grade.noOffense)

-- other conduct (P01): not covered
#guard (offenseGrade {conduct := Conduct.other, knowingly := true, willfully := true, intentToDefraudProvider := true, priorTheftOfServicesConvictionWithin5Years := true} == Grade.noOffense)

-- restitution when convicted (P17): entire amount of charges avoided
#guard (restitutionOwedCents {conduct := Conduct.avoidCharges, convicted := true, chargesAvoidedCents := 123456} == 123456)

-- restitution when not convicted (P17): only from persons convicted
#guard (restitutionOwedCents {conduct := Conduct.avoidCharges, convicted := false, chargesAvoidedCents := 123456} == 0)

-- restitution convicted, zero charges (P17): entire amount is 0
#guard (restitutionOwedCents {conduct := Conduct.avoidCharges, convicted := true, chargesAvoidedCents := 0} == 0)

-- computer used in offense (P19): subject to forfeiture
#guard (computerForfeitable {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, meansTampering := true, californiaNexus := true, convicted := true, ownedComputerUsedInOffenseOrRepository := true} == true)

-- computer not used (P19): no qualifying use
#guard (computerForfeitable {conduct := Conduct.avoidCharges, knowingly := true, willfully := true, intentToDefraudProvider := true, meansTampering := true, californiaNexus := true, convicted := true, ownedComputerUsedInOffenseOrRepository := false} == false)

end CaliforniaLaw.PEN.S502_7

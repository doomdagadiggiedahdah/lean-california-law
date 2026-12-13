/-!
# Civil Code § 1951.3

Status: **passed**

## The law

Stats. 2018, Ch. 104, Sec. 2 (AB 2847, 2017-18 session). In force from 2019-01-01.

**P01** (a) This section applies to real property other than commercial real property, as defined in subdivision (d) of Section 1954.26.

**P02** (b) Real property shall be deemed abandoned by the lessee, within the meaning of Section 1951.2, and the lease shall terminate if the lessor gives written notice of belief of abandonment as provided in this section and the
lessee fails to give the lessor written notice, prior to the date of termination specified in the lessor’s notice, stating that the lessee does not intend to abandon the real property and stating an address at which the lessee may be served by certified mail in any action for unlawful detainer of the real property.

**P03** (c) The lessor may give a notice of belief of abandonment to the lessee pursuant to this section only where the rent on the property has been due and unpaid for at least 14 consecutive days and the lessor reasonably believes that the lessee has abandoned the property.

**P04** The date of termination of the lease shall be specified in the lessor’s notice and shall be not less than 15 days after the notice is served personally or, if mailed, not less than 18 days after the notice is deposited in the mail.

**P05** (d) The lessor’s notice of belief of abandonment shall be personally
delivered to the lessee or sent by first-class mail, postage prepaid, to the lessee at the lessee’s last known address and, if there is reason to believe that the notice sent to that address will not be received by the lessee, also to any other address known to the lessor where the lessee may reasonably be expected to receive the notice.

**P06** (e) The notice of belief of abandonment shall be in substantially the following form:

**P07** Notice of Belief of Abandonment
|
To: (Name of lessee/tenant)
(Address of lessee/tenant)
|
This notice is given pursuant to Section 1951.3 of the Civil Code concerning the real property leased by you at ________ (state location of the property by address or other sufficient description).

**P08** The rent on this property has been due and unpaid for 14 consecutive days and the lessor/landlord believes that you have abandoned the property.

**P09** The real property will be deemed
abandoned within the meaning of Section 1951.2 of the Civil Code and your lease will terminate on ________ (here insert a date not less than 15 days after this notice is served personally or, if mailed, not less than 18 days after this notice is deposited in the mail) unless before that date the lessor/landlord receives at the address indicated below a written notice from you stating both of the following:

**P10** (1) Your intent not to abandon the real property.

**P11** (2) An address at which you may be served by certified mail in any action for unlawful detainer of the real property.

**P12** You are required to pay the rent due and unpaid on this real property as required by the lease, and your failure to do so can lead to a court proceeding against you.
|
Dated: _______ (Signature of lessor/landlord)
(Type or print name of lessor/landlord)
(Address to which lessee/tenant is to send notice)
|

**P13** (f) The real property shall not be deemed to be abandoned pursuant to this section if the lessee proves any of
the following:

**P14** (1) At the time the notice of belief of abandonment was given, the rent was not due and unpaid for 14 consecutive days.

**P15** (2) At the time the notice of belief of abandonment was given, it was not reasonable for the lessor to believe that the lessee had abandoned the real property.

**P16** The fact that the lessor knew that the lessee left personal property on the real property does not, of itself, justify a finding that the lessor did not reasonably believe that the lessee had abandoned the real property.

**P17** (3) Before the date specified in the lessor’s notice, the lessee gave written notice to the lessor stating the lessee’s intent not to abandon the real property and stating an address at which the lessee may be served by certified mail in any action for unlawful detainer of the real property.

**P18** (4) During the period beginning 14 days before the time the notice of belief of abandonment was given and ending on the date the lease would have terminated pursuant to the notice, the lessee paid to the lessor all or a portion of the rent due and unpaid on the real property.

**P19** (g) Nothing in this section precludes the lessor or the lessee from otherwise proving that the real property has been abandoned by the lessee within the meaning of Section 1951.2.

**P20** (h) Nothing in this section precludes the lessor from serving a notice requiring the lessee to pay rent or quit as provided in Sections 1161 and 1162 of the Code of Civil Procedure at any time permitted by those sections, or affects the time and manner of giving any other notice required or permitted by law.

**P21** The giving of the notice provided by this section does not
satisfy the requirements of Sections 1161 and 1162 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- The lessee's reply defeats the abandonment only if it states both intent not to abandon and a service address ("and" in the text). A reply with only one is treated as no reply.
- Rent unpaid "at least 14 consecutive days" and the 15/18 day minimums are read as inclusive (14 days and 15 days pass).
- The text has the lessee prove the defenses in (f); the rule just uses the facts and does not model who has the burden.
- The "mailed" 18-day rule is applied to first-class mail only; any other delivery method is treated as invalid.
- The header has no fact for whether the notice was in writing or named a termination date; I assume noticeGiven covers that.
- "Substantially in the form" (P06-P12) is left to the noticeInSubstantialForm fact; a court decides it.
- The (f)(4) payment window is taken as given by the single header fact.
- Whether the extra-address requirement applies when the notice is personally delivered and there is reason to believe mail would not be received.
-/

/-!
## Points a checker marked as unclear or missing

- P16 (knowing the lessee left personal property behind does not by itself defeat reasonable belief) is folded into the Bool lessorReasonablyBelieved.
- P02 requires the lessee's reply to be in writing and received at the lessor's address. lesseeStatedIntentNotToAbandon assumes it was written and timely.
- the additional-address requirement of P05 is applied only to mailed notices; the text attaches it to 'the notice sent to that address', so this is a fair reading.
- abandonment proven otherwise under 1951.2 (P19) and pay-or-quit notices (P20-P21) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1951_3

/-- How the lessor's notice was delivered (P04, P05). -/
inductive Delivery where
  /-- Personally delivered to the lessee. -/
  | personal
  /-- Sent by first-class mail, postage prepaid, to the lessee's last known address. -/
  | firstClassMail
  /-- Any other method. -/
  | other
  deriving DecidableEq, Repr

/-- One notice of belief of abandonment for non-commercial real property (Civ. Code 1951.3). -/
structure Case where
  /-- The property is commercial real property as defined in 1954.26(d); if so this section does not apply (P01). -/
  isCommercialProperty : Bool := false
  /-- The lessor gave a notice of belief of abandonment (P02). -/
  noticeGiven : Bool := true
  /-- Consecutive days rent had been due and unpaid when the notice was given (P03, P14). -/
  rentUnpaidDaysAtNotice : Nat := 0
  /-- The lessor reasonably believed the lessee had abandoned the property when the notice was given (P03, P15). -/
  lessorReasonablyBelieved : Bool := true
  /-- How the notice was delivered (P05). -/
  delivery : Delivery := Delivery.personal
  /-- Days from personal service, or from deposit in the mail, to the termination date specified in the notice (P04). -/
  daysToSpecifiedTermination : Nat := 0
  /-- There was reason to believe the notice sent to the last known address would not reach the lessee (P05). -/
  reasonToBelieveNotReceived : Bool := false
  /-- The notice was also sent to another known address where the lessee may reasonably be expected to receive it (P05). -/
  alsoSentToOtherAddress : Bool := false
  /-- The notice is in substantially the form in subdivision (e) (P06-P12). -/
  noticeInSubstantialForm : Bool := true
  /-- Before the termination date, the lessee gave written notice stating intent not to abandon (P02, P17). -/
  lesseeStatedIntentNotToAbandon : Bool := false
  /-- That written notice also stated an address for certified-mail service in an unlawful detainer action (P02, P17). -/
  lesseeGaveServiceAddress : Bool := false
  /-- From 14 days before the notice was given to the date the lease would have terminated under the notice, the lessee paid the lessor all or part of the unpaid rent (P18). -/
  lesseePaidRentInWindow : Bool := false
  deriving DecidableEq, Repr

/-- True if the lessor may give a notice of belief of abandonment: property not commercial, rent due and unpaid at least 14 consecutive days, and lessor reasonably believes the lessee abandoned it (P01, P03). -/
/- P01: "This section applies to real property other than commercial real property"
   P03: "The lessor may give a notice of belief of abandonment to the lessee pursuant to this section only where the rent on the property has been due and unpaid for at least 14 consecutive days and the lessor reasonably believes that the lessee has abandoned the property." -/
def lessorMayGiveNotice (c : Case) : Bool :=
  !c.isCommercialProperty && decide (c.rentUnpaidDaysAtNotice ≥ 14) && c.lessorReasonablyBelieved

/-- Fewest days allowed between service and the termination date in the notice: 15 if served personally, 18 if mailed (P04). For any other delivery method, answer 0 (not a delivery the section allows). Unit: days. -/
/- P04: "not less than 15 days after the notice is served personally or, if mailed, not less than 18 days after the notice is deposited in the mail." -/
def minDaysToTermination (c : Case) : Nat :=
  match c.delivery with
  | Delivery.personal => 15
  | Delivery.firstClassMail => 18
  | Delivery.other => 0

/-- True if, under this section, the property is deemed abandoned and the lease terminates: notice validly given (permitted, allowed delivery, termination date far enough out, substantially in form, extra address if required), the lessee did not give the intent-and-address written notice in time, and none of the lessee-proved defenses in (f) apply (rent not unpaid 14 days, no reasonable belief, lessee's notice, rent paid in window). Does not cover proof of abandonment otherwise under subdivision (g), or unlawful detainer. -/
/- P02: "Real property shall be deemed abandoned ... and the lease shall terminate if the lessor gives written notice of belief of abandonment as provided in this section and the lessee fails to give the lessor written notice, prior to the date of termination ..., stating that the lessee does not intend to abandon the real property and stating an address at which the lessee may be served by certified mail"
   P05: "personally delivered ... or sent by first-class mail ... and, if there is reason to believe that the notice sent to that address will not be received by the lessee, also to any other address known to the lessor"
   P13-P18: not abandoned if the lessee proves any of: rent not unpaid 14 days; no reasonable belief; lessee's timely notice; payment in the window.
   Plainest readings: the lessee's notice must state BOTH intent and address; the extra-address duty applies to mailed notices only (a personally delivered notice is received). -/
def deemedAbandoned (c : Case) : Bool :=
  lessorMayGiveNotice c && c.noticeGiven
    && (c.delivery != Delivery.other)
    && decide (c.daysToSpecifiedTermination ≥ minDaysToTermination c)
    && c.noticeInSubstantialForm
    && (c.delivery == Delivery.personal || !c.reasonToBelieveNotReceived || c.alsoSentToOtherAddress)
    && !(c.lesseeStatedIntentNotToAbandon && c.lesseeGaveServiceAddress)
    && !c.lesseePaidRentInWindow

def testBase : Case :=
  { rentUnpaidDaysAtNotice := 14, daysToSpecifiedTermination := 15 }

#guard lessorMayGiveNotice testBase == true
#guard lessorMayGiveNotice { testBase with rentUnpaidDaysAtNotice := 13 } == false
#guard lessorMayGiveNotice { testBase with rentUnpaidDaysAtNotice := 15 } == true
#guard lessorMayGiveNotice { testBase with isCommercialProperty := true } == false
#guard lessorMayGiveNotice { testBase with lessorReasonablyBelieved := false } == false
#guard minDaysToTermination testBase == 15
#guard minDaysToTermination { testBase with delivery := Delivery.firstClassMail } == 18
#guard minDaysToTermination { testBase with delivery := Delivery.other } == 0
#guard deemedAbandoned testBase == true
#guard deemedAbandoned { testBase with daysToSpecifiedTermination := 14 } == false
#guard deemedAbandoned { testBase with delivery := Delivery.firstClassMail } == false
#guard deemedAbandoned { testBase with delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 18 } == true
#guard deemedAbandoned { testBase with delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 17 } == false
#guard deemedAbandoned { testBase with delivery := Delivery.other, daysToSpecifiedTermination := 30 } == false
#guard deemedAbandoned { testBase with delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 18, reasonToBelieveNotReceived := true } == false
#guard deemedAbandoned { testBase with delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 18, reasonToBelieveNotReceived := true, alsoSentToOtherAddress := true } == true
#guard deemedAbandoned { testBase with lesseeStatedIntentNotToAbandon := true, lesseeGaveServiceAddress := true } == false
#guard deemedAbandoned { testBase with lesseeStatedIntentNotToAbandon := true } == true
#guard deemedAbandoned { testBase with lesseePaidRentInWindow := true } == false
#guard deemedAbandoned { testBase with noticeInSubstantialForm := false } == false
#guard deemedAbandoned { testBase with noticeGiven := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 14 days unpaid (P03): at least 14 consecutive days
#guard (lessorMayGiveNotice { rentUnpaidDaysAtNotice := 14 } == true)

-- 13 days unpaid (P03): under 14
#guard (lessorMayGiveNotice { rentUnpaidDaysAtNotice := 13 } == false)

-- 15 days unpaid (P03): over 14
#guard (lessorMayGiveNotice { rentUnpaidDaysAtNotice := 15 } == true)

-- commercial property (P01): section does not apply to commercial
#guard (lessorMayGiveNotice { isCommercialProperty := true, rentUnpaidDaysAtNotice := 30 } == false)

-- no reasonable belief (P03): belief required
#guard (lessorMayGiveNotice { rentUnpaidDaysAtNotice := 30, lessorReasonablyBelieved := false } == false)

-- min days personal (P04): 15 days personal service
#guard (minDaysToTermination { delivery := Delivery.personal } == 15)

-- min days mail (P04): 18 days if mailed
#guard (minDaysToTermination { delivery := Delivery.firstClassMail } == 18)

-- min days other (P04 P05): header: 0 for disallowed method
#guard (minDaysToTermination { delivery := Delivery.other } == 0)

-- valid personal 15 days (P02 P03 P04): all requirements met, no response
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 14, delivery := Delivery.personal, daysToSpecifiedTermination := 15 } == true)

-- personal 14 days (P04): less than 15 days
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 14, delivery := Delivery.personal, daysToSpecifiedTermination := 14 } == false)

-- mail 18 days (P04): 18 days after mailing
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 18 } == true)

-- mail 17 days (P04): less than 18 days when mailed
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 17 } == false)

-- other delivery (P05): not an allowed delivery
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.other, daysToSpecifiedTermination := 30 } == false)

-- rent unpaid 13 days (P03 P14): rent not unpaid 14 days
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 13, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- no reasonable belief (P15): defense (f)(2)
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, lessorReasonablyBelieved := false, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- lessee intent and address (P02 P17): lessee gave the required notice
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.personal, daysToSpecifiedTermination := 20, lesseeStatedIntentNotToAbandon := true, lesseeGaveServiceAddress := true } == false)

-- lessee intent but no address (P02 P17): notice must state both intent and address
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.personal, daysToSpecifiedTermination := 20, lesseeStatedIntentNotToAbandon := true, lesseeGaveServiceAddress := false } == true)

-- rent paid in window (P18): defense (f)(4)
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.personal, daysToSpecifiedTermination := 20, lesseePaidRentInWindow := true } == false)

-- commercial (P01): section does not apply
#guard (deemedAbandoned { isCommercialProperty := true, rentUnpaidDaysAtNotice := 20, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- not in form (P06): notice must be in substantially the form
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.personal, daysToSpecifiedTermination := 20, noticeInSubstantialForm := false } == false)

-- mail, reason not received, no other address (P05): must also send to other address
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 18, reasonToBelieveNotReceived := true, alsoSentToOtherAddress := false } == false)

-- mail, reason not received, also sent (P05): extra address requirement met
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 20, delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 18, reasonToBelieveNotReceived := true, alsoSentToOtherAddress := true } == true)

-- no notice given (P02): requires lessor's notice
#guard (deemedAbandoned { noticeGiven := false, rentUnpaidDaysAtNotice := 20, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- audit 1 case 0 (whole section): The extra-address duty applies to 'the notice sent to that address', which means the mailed notice to the last known address. It does not apply to personal delivery. The notice was personally delivered, rent had been unpaid for 14 days, and the termination date was 15 days out. No defense applies, so the property is deemed abandoned.
#guard (deemedAbandoned { rentUnpaidDaysAtNotice := 14, daysToSpecifiedTermination := 15, delivery := Delivery.personal, reasonToBelieveNotReceived := true, alsoSentToOtherAddress := false } == true)

end CaliforniaLaw.CIV.S1951_3

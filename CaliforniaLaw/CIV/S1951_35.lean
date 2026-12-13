/-!
# Civil Code § 1951.35

Status: **passed**

## The law

Stats. 2018, Ch. 104, Sec. 3 (AB 2847, 2017-18 session). In force from 2019-01-01.

**P01** (a) This section applies only to commercial real property, as defined in subdivision (d) of Section 1954.26.

**P02** (b) Commercial real property shall be deemed abandoned by the lessee within the meaning of Section 1951.2 and the lease shall terminate if the lessor gives written notice of belief of abandonment pursuant to subdivision (c) and, prior to the date of termination specified in the lessor’s notice of belief
of abandonment, the lessee fails to give the lessor written notice stating that the lessee does not intend to abandon the commercial real property and provides an address at which the lessee may be served by certified mail in an action for unlawful detainer of real property.

**P03** (c) The lessor may give notice of belief of abandonment pursuant to this section only if the rent on the property has been due and unpaid for at least the number of days required for the lessor to declare a rent default under the terms of the lease, but in no case less than three days, and the lessor reasonably believes that the lessee has abandoned the property.

**P04** The date of termination of the lease shall be specified in the notice and shall be not less than 15 days after the notice is served personally, sent to the lessee by an overnight courier service, or deposited in the mail.

**P05** (d) The lessor’s notice of
belief of abandonment shall be personally delivered to the lessee, sent by a recognized overnight carrier, or sent by first-class mail, postage prepaid, to the lessee at the lessee’s last known address, and, if there is reason to believe that the notice sent to that address will not be received by the lessee, also to any other address known to the lessor where the lessee may reasonably be expected to receive the notice.

**P06** (e) The notice of belief of abandonment shall be in substantially the following form:

**P07** Notice of Belief of Abandonment
|
To: (Name of lessee/tenant)
(Address of lessee/tenant)
|
This notice is given pursuant to Section 1951.35 of the Civil Code concerning the real property leased by you at ________ (state location of the property by address or other sufficient description).

**P08** The rent on this property has been due and unpaid for the number of days necessary to declare a rent default under your lease and the
lessor/landlord believes that you have abandoned the property.

**P09** The real property will be deemed abandoned within the meaning of Section 1951.2 of the Civil Code and your lease will terminate on ________ (here insert a date not less than 15 days after this notice is served personally, sent by overnight courier service, or deposited in the mail) unless before that date the lessor/landlord receives at the address below a written notice from you stating both of the following:

**P10** (1) Your intent not to abandon the real property.

**P11** (2) An address at which you may be served by certified mail in any action for unlawful detainer of the real property.

**P12** You are required to pay the rent due and unpaid on this real property as required by the lease, and your failure to do so can
lead to a court proceeding against you.
|
Dated: _______ (Signature of lessor/landlord)
(Type or print name of lessor/landlord)
(Address to which lessee/tenant is to send notice)
|

**P13** (f) The real property shall not be deemed to be abandoned pursuant to this section if the lessee provides any of the following:

**P14** (1) At the time the notice of belief of abandonment was given, the rent was not due and unpaid for the time period necessary to declare a rent default under the lessee’s lease.

**P15** (2) At the time the notice of belief of abandonment was given, it was not reasonable for the lessor to believe that the lessee had abandoned the real property.

**P16** The fact that the lessor knew that the lessee left personal property on the real property does not, by itself, justify a finding that the lessor did not believe that the lessee had abandoned the real property.

**P17** (3) Before the date specified in the lessor’s notice, the lessee gave written notice to the lessor stating the lessee’s intent not to
abandon the real property and provided an address at which the lessee may be served by certified mail in an action for unlawful detainer of real property.

**P18** (4) During the period beginning at the start of the applicable rent default period and ending on the date the lease would have terminated pursuant to the notice, the lessee paid to the lessor all or a portion of the rent due and unpaid on the real property.

**P19** (g) Nothing in this section precludes the lessor or the lessee from otherwise proving that the real property has been abandoned by the lessee within the meaning of Section 1951.2.

**P20** (h) Nothing in this section precludes the lessor from serving a notice requiring the lessee to pay rent or quit as provided in Section 1161 or 1162 of the Code of Civil Procedure at any time permitted by those sections, or affects the
time and manner of giving any other notice required or permitted by law.

**P21** Giving notice pursuant to this section does not satisfy the requirements of Section 1161 or 1162 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- "Substantially the following form" (P06-P12) is left to a court; it is a single supplied fact.
- "Reasonably believes" / "reasonable for the lessor to believe" (P03, P15) is left to a court; supplied as a fact.
- (f) says the property is not deemed abandoned "if the lessee provides" the facts. I treated them as simply true or false and did not model who has to prove them.
- The notice must go to a second address "if there is reason to believe" the first will not be received; I take that as a supplied fact.
- "Applicable rent default period" in (f)(4) is not defined; I used the supplied fact lesseePaidRentInWindow.
- P16 (personal property left behind is not alone enough to show lack of belief) is an evidence rule and is not modelled.
- Delivery by "other" methods is treated as invalid notice, because (d) lists only personal, overnight carrier and first-class mail. (P04 says "deposited in the mail" without saying first-class.)
- Header has no fact for whether the lessee's written notice was given before the termination date other than being included in the fact itself.
- minDaysToTermination for `Delivery.other` (15 per header, or 0 as a disallowed method).
- Whether the extra-address requirement applies to personal delivery or overnight courier when there is reason to believe the notice will not be received.
- Defense (f)(1) when the lease default period is under 3 days and rent is unpaid at least that period but fewer than 3 days: (f)(1) refers only to the lease's period, while (c) adds the 3-day floor.
-/

/-!
## Points a checker marked as unclear or missing

- P05's extra-address requirement is applied even when delivery is personal. One could read 'notice sent to that address' as concerning only carrier or mail delivery. The code's reading is a fair one.
- P14's defense (f)(1) refers only to the lease's default period, with no 3-day floor. The code folds it into the P03 test with the floor. Since a notice that fails P03 is not a notice 'pursuant to subdivision (c)' (P02), the result is the same.
- P16 (personal property left behind is not by itself proof that the lessor lacked the belief) and P19 (abandonment proved otherwise under 1951.2) cannot be expressed. Reasonableness of belief is a single input flag.
- the timing of the lessee's counter-notice and of receipt at the lessor's stated address (P09) collapses into flags. No dates are modeled.
-/

namespace CaliforniaLaw.CIV.S1951_35

/-- How the lessor's notice was sent (P04, P05). -/
inductive Delivery where
  /-- Personally delivered to the lessee. -/
  | personal
  /-- Sent by a recognized overnight carrier. -/
  | overnightCourier
  /-- Sent by first-class mail, postage prepaid. -/
  | firstClassMail
  /-- Any other method. -/
  | other
  deriving DecidableEq, Repr

/-- One notice of belief of abandonment for commercial real property (Civ. Code 1951.35). -/
structure Case where
  /-- The property is commercial real property as defined in 1954.26(d); this section applies only then (P01). -/
  isCommercialProperty : Bool := true
  /-- The lessor gave a notice of belief of abandonment (P02). -/
  noticeGiven : Bool := true
  /-- Days of unpaid rent the lease requires before the lessor may declare a rent default (P03). -/
  leaseRentDefaultDays : Nat := 0
  /-- Days rent had been due and unpaid when the notice was given (P03, P14). -/
  rentUnpaidDaysAtNotice : Nat := 0
  /-- The lessor reasonably believed the lessee had abandoned the property (P03, P15). -/
  lessorReasonablyBelieved : Bool := true
  /-- How the notice was sent (P05). -/
  delivery : Delivery := Delivery.personal
  /-- Days from personal service, sending by overnight courier, or mail deposit, to the termination date in the notice (P04). -/
  daysToSpecifiedTermination : Nat := 0
  /-- There was reason to believe the notice sent to the last known address would not reach the lessee (P05). -/
  reasonToBelieveNotReceived : Bool := false
  /-- The notice was also sent to another known address where the lessee may reasonably be expected to receive it (P05). -/
  alsoSentToOtherAddress : Bool := false
  /-- The notice is in substantially the form in subdivision (e) (P06-P12). -/
  noticeInSubstantialForm : Bool := true
  /-- Before the termination date, the lessee gave written notice that it does not intend to abandon (P02, P17). -/
  lesseeStatedIntentNotToAbandon : Bool := false
  /-- That notice gave an address for certified-mail service in an unlawful detainer action (P02, P17). -/
  lesseeGaveServiceAddress : Bool := false
  /-- From the start of the rent default period to the date the lease would have terminated under the notice, the lessee paid the lessor all or part of the unpaid rent (P18). -/
  lesseePaidRentInWindow : Bool := false
  deriving DecidableEq, Repr

/-- True if the lessor may give a notice of belief of abandonment: commercial property, rent unpaid at least the days needed to declare a default under the lease and never fewer than 3 days, and lessor reasonably believes the lessee abandoned (P01, P03). -/
/- "The lessor may give notice of belief of abandonment pursuant to this section only if the rent on the
   property has been due and unpaid for at least the number of days required for the lessor to declare a
   rent default under the terms of the lease, but in no case less than three days, and the lessor reasonably
   believes that the lessee has abandoned the property." Required days = greater of lease days and 3. -/
def lessorMayGiveNotice (c : Case) : Bool :=
  c.isCommercialProperty
    && decide (max c.leaseRentDefaultDays 3 ≤ c.rentUnpaidDaysAtNotice)
    && c.lessorReasonablyBelieved

/-- Fewest days allowed between service, sending by overnight courier, or mail deposit, and the termination date in the notice: 15 (P04). Unit: days. -/
/- "shall be not less than 15 days after the notice is served personally, sent to the lessee by an overnight
   courier service, or deposited in the mail." -/
def minDaysToTermination (c : Case) : Nat := 15

/-- True if, under this section, the property is deemed abandoned and the lease terminates: notice validly given (permitted, allowed delivery, termination date at least the minimum days out, substantially in form, extra address if required), the lessee did not give the intent-and-address written notice in time, and none of the defenses in (f) apply (rent not unpaid for default period, no reasonable belief, lessee's notice, rent paid in window). Does not cover proof of abandonment otherwise under (g), or unlawful detainer. -/
/- "deemed abandoned ... and the lease shall terminate if the lessor gives written notice ... and, prior to the
   date of termination ..., the lessee fails to give the lessor written notice stating that the lessee does
   not intend to abandon ... and provides an address ..." The lessee avoids the result only by giving BOTH
   the statement and the address. (f): not deemed abandoned if rent not unpaid long enough, belief not
   reasonable (both covered by lessorMayGiveNotice), lessee's notice, or lessee paid all or part of the rent
   in the window. Delivery: personal, overnight carrier or first-class mail only (P05); a second address is
   needed if there is reason to believe the first will not reach the lessee. -/
def deemedAbandoned (c : Case) : Bool :=
  c.isCommercialProperty && c.noticeGiven && lessorMayGiveNotice c
    && (match c.delivery with
        | Delivery.other => false
        | _ => true)
    && decide (minDaysToTermination c ≤ c.daysToSpecifiedTermination)
    && c.noticeInSubstantialForm
    && (!c.reasonToBelieveNotReceived || c.alsoSentToOtherAddress)
    && !(c.lesseeStatedIntentNotToAbandon && c.lesseeGaveServiceAddress)
    && !c.lesseePaidRentInWindow

def okAb : Case :=
  { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, daysToSpecifiedTermination := 15 }

#guard minDaysToTermination {} == 15
#guard deemedAbandoned okAb == true
#guard deemedAbandoned { okAb with daysToSpecifiedTermination := 14 } == false
#guard deemedAbandoned { okAb with daysToSpecifiedTermination := 16 } == true
#guard deemedAbandoned { okAb with rentUnpaidDaysAtNotice := 4 } == false
#guard lessorMayGiveNotice { leaseRentDefaultDays := 1, rentUnpaidDaysAtNotice := 2 } == false
#guard lessorMayGiveNotice { leaseRentDefaultDays := 1, rentUnpaidDaysAtNotice := 3 } == true
#guard lessorMayGiveNotice { leaseRentDefaultDays := 10, rentUnpaidDaysAtNotice := 9 } == false
#guard lessorMayGiveNotice { leaseRentDefaultDays := 10, rentUnpaidDaysAtNotice := 10, lessorReasonablyBelieved := false } == false
#guard deemedAbandoned { okAb with delivery := Delivery.other } == false
#guard deemedAbandoned { okAb with delivery := Delivery.firstClassMail } == true
#guard deemedAbandoned { okAb with reasonToBelieveNotReceived := true } == false
#guard deemedAbandoned { okAb with reasonToBelieveNotReceived := true, alsoSentToOtherAddress := true } == true
#guard deemedAbandoned { okAb with lesseeStatedIntentNotToAbandon := true } == true
#guard deemedAbandoned { okAb with lesseeStatedIntentNotToAbandon := true, lesseeGaveServiceAddress := true } == false
#guard deemedAbandoned { okAb with lesseePaidRentInWindow := true } == false
#guard deemedAbandoned { okAb with isCommercialProperty := false } == false
#guard deemedAbandoned { okAb with noticeInSubstantialForm := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lease 0, unpaid 3 (P03): floor of three days met
#guard (lessorMayGiveNotice { leaseRentDefaultDays := 0, rentUnpaidDaysAtNotice := 3 } == true)

-- lease 0, unpaid 2 (P03): never less than three days
#guard (lessorMayGiveNotice { leaseRentDefaultDays := 0, rentUnpaidDaysAtNotice := 2 } == false)

-- lease 10, unpaid 10 (P03): lease default period met
#guard (lessorMayGiveNotice { leaseRentDefaultDays := 10, rentUnpaidDaysAtNotice := 10 } == true)

-- lease 10, unpaid 9 (P03): short of lease period
#guard (lessorMayGiveNotice { leaseRentDefaultDays := 10, rentUnpaidDaysAtNotice := 9 } == false)

-- lease 10, unpaid 11 (P03): beyond lease period
#guard (lessorMayGiveNotice { leaseRentDefaultDays := 10, rentUnpaidDaysAtNotice := 11 } == true)

-- non-commercial (P01): applies only to commercial
#guard (lessorMayGiveNotice { isCommercialProperty := false, leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 30 } == false)

-- no belief (P03): reasonable belief required
#guard (lessorMayGiveNotice { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 30, lessorReasonablyBelieved := false } == false)

-- min days personal (P04): 15 days
#guard (minDaysToTermination { delivery := Delivery.personal } == 15)

-- min days courier (P04): 15 days
#guard (minDaysToTermination { delivery := Delivery.overnightCourier } == 15)

-- min days mail (P04): 15 days
#guard (minDaysToTermination { delivery := Delivery.firstClassMail } == 15)

-- valid personal 15 (P02 P03 P04): all requirements
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 15 } == true)

-- personal 14 (P04): less than 15 days
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 14 } == false)

-- mail 15 (P04): 15 days after deposit
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 15 } == true)

-- courier 15 (P04 P05): overnight carrier allowed
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.overnightCourier, daysToSpecifiedTermination := 15 } == true)

-- other delivery (P05): not an allowed method
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.other, daysToSpecifiedTermination := 30 } == false)

-- rent unpaid 2 days lease 0 (P03): below three-day floor
#guard (deemedAbandoned { leaseRentDefaultDays := 0, rentUnpaidDaysAtNotice := 2, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- rent short of lease period (P14): defense (f)(1)
#guard (deemedAbandoned { leaseRentDefaultDays := 10, rentUnpaidDaysAtNotice := 9, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- no reasonable belief (P15): defense (f)(2)
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, lessorReasonablyBelieved := false, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- lessee intent and address (P02 P17): lessee responded properly
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 20, lesseeStatedIntentNotToAbandon := true, lesseeGaveServiceAddress := true } == false)

-- lessee intent no address (P02 P17): address also required
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 20, lesseeStatedIntentNotToAbandon := true, lesseeGaveServiceAddress := false } == true)

-- rent paid in window (P18): defense (f)(4)
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 20, lesseePaidRentInWindow := true } == false)

-- non-commercial (P01): section does not apply
#guard (deemedAbandoned { isCommercialProperty := false, leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 20 } == false)

-- mail, reason not received, not also sent (P05): must also send to other address
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.firstClassMail, daysToSpecifiedTermination := 20, reasonToBelieveNotReceived := true, alsoSentToOtherAddress := false } == false)

-- not in form (P06): form required
#guard (deemedAbandoned { leaseRentDefaultDays := 5, rentUnpaidDaysAtNotice := 5, delivery := Delivery.personal, daysToSpecifiedTermination := 20, noticeInSubstantialForm := false } == false)

end CaliforniaLaw.CIV.S1951_35

/-!
# Code of Civil Procedure § 415.47

Status: **passed**

## The law

Stats. 1974, Ch. 332. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) Where the lessee has given the lessor written notice of the lessee’s intent not to abandon leased real property as provided in Section 1951.3 of the Civil Code, the summons in an action for unlawful detainer of the real property may be served on the lessee by certified mail, postage prepaid, addressed to the lessee at the address stated in the lessee’s notice of intent not to abandon if such summons is deposited in the mail within 60 days from the date the lessee’s notice of intent not to abandon is received by the lessor.

**P02** Service in this manner is deemed completed on the 10th day after such
mailing.

**P03** (b) Where the lessee has given the lessor written notice of the lessee’s intent not to abandon leased real property as provided in Section 1951.3 of the Civil Code, but failed to include in such notice an address at which the lessee may be served by certified mail in any action for unlawful detainer of the real property, the summons in an action for unlawful detainer of the real property may be served on the lessee by certified mail, postage prepaid, addressed to the lessee at (1) the same address or addresses to which the lessor’s notice of belief of abandonment was addressed if that notice was given by mail or (2) the address of the real property if the lessor’s notice of belief of abandonment was personally served on the lessee.

**P04** Service may not be made pursuant to this subdivision unless the summons is deposited in the mail within 60 days from the date the lessee’s notice of intent not to
abandon is received by the lessor.

**P05** Service in the manner authorized by this subdivision is deemed completed on the 10th day after such mailing.

**P06** (c) This section provides an alternative method of service on the lessee and does not preclude service in any other manner authorized by this chapter.
-/

/-!
## Choices made where the text is open

- "Within 60 days from the date the notice is received": I count day 60 as within time (60 or fewer days).
- Where the lessee's notice stated no address (P03), I require the summons to go to the address matching how the abandonment notice was delivered; the fields are independent, so I use only the one that applies.
- If the lessee's notice did state an address, I require the summons to go to that address and do not let the subdivision (b) addresses substitute.
- The summons must be sent by certified mail, postage prepaid; "certified mail" is taken as the only mailing mode.
- Header gap: no field for whether the lessee's notice was given in the manner or time Civil Code 1951.3 requires; I rely only on lesseeGaveNotice.
-/

/-!
## Points a checker marked as unclear or missing

- there is no fact for 'action is unlawful detainer of the real property'. The section applies only to such summonses, and the code assumes it.
- AbandonmentNoticeMethod has no option for 'lessor never gave a notice of belief of abandonment'. In that case neither (b)(1) nor (b)(2) applies. The code still gives the right answer as long as addressedToMailedAbandonmentNoticeAddress is left false.
-/

namespace CaliforniaLaw.CCP.S415_47

/-- How the lessor's notice of belief of abandonment was delivered (P03). -/
inductive AbandonmentNoticeMethod where
  /-- Given by mail (P03 (1)). -/
  | mailed
  /-- Personally served on the lessee (P03 (2)). -/
  | personallyServed
  deriving DecidableEq, Repr

/-- Facts about an attempt to serve an unlawful detainer summons by certified mail. -/
structure Case where
  /-- Lessee gave the lessor written notice of intent not to abandon under Civil Code 1951.3 (P01, P03). -/
  lesseeGaveNotice : Bool := false
  /-- That notice stated an address at which the lessee may be served by certified mail (P01, P03). -/
  noticeStatedAddress : Bool := false
  /-- How the lessor's notice of belief of abandonment was delivered (P03). -/
  abandonmentNoticeMethod : AbandonmentNoticeMethod := AbandonmentNoticeMethod.mailed
  /-- Summons was sent by certified mail, postage prepaid (P01, P03). -/
  certifiedMailPostagePrepaid : Bool := false
  /-- The summons was addressed to the address stated in the lessee's notice. Independent of the next two fields; set every one that is true, since the addresses may coincide (P01). -/
  addressedToNoticeStatedAddress : Bool := false
  /-- The summons was addressed to the same address or addresses to which the lessor's mailed notice of belief of abandonment was addressed (P03 (1)). Independent of the other address fields; true even if that is also the property address. -/
  addressedToMailedAbandonmentNoticeAddress : Bool := false
  /-- The summons was addressed to the address of the leased real property (P03 (2)). Independent of the other address fields; true even if that address equals another one. -/
  addressedToPropertyAddress : Bool := false
  /-- Whole days from the lessor's receipt of the lessee's notice of intent not to abandon to deposit of the summons in the mail (P01, P04). -/
  daysFromNoticeReceivedToMailing : Nat := 0
  deriving DecidableEq, Repr

-- (a) "Where the lessee has given the lessor written notice of intent not to abandon ...,
-- the summons ... may be served ... by certified mail, postage prepaid, addressed to the
-- lessee at the address stated in the lessee's notice ... if such summons is deposited in
-- the mail within 60 days from the date the lessee's notice ... is received by the lessor."
-- (b) If the notice gave no address: addressed to (1) the address(es) of the lessor's
-- mailed notice of belief of abandonment, or (2) the property address if that notice was
-- personally served; "may not be made ... unless deposited in the mail within 60 days".
/-- True if service by certified mail under this section is valid. Does NOT cover other methods of service, which remain available (P06). -/
def mailServiceAuthorized (c : Case) : Bool :=
  c.lesseeGaveNotice && c.certifiedMailPostagePrepaid
    && decide (c.daysFromNoticeReceivedToMailing ≤ 60)
    && (if c.noticeStatedAddress then
          c.addressedToNoticeStatedAddress
        else
          match c.abandonmentNoticeMethod with
          | AbandonmentNoticeMethod.mailed => c.addressedToMailedAbandonmentNoticeAddress
          | AbandonmentNoticeMethod.personallyServed => c.addressedToPropertyAddress)

-- "Service in this manner is deemed completed on the 10th day after such mailing."
/-- Days after the mailing on which valid service under this section is deemed completed; none if the service does not qualify under this section (P02, P05). -/
def daysUntilServiceComplete (c : Case) : Option Nat :=
  if mailServiceAuthorized c then some 10 else none

def goodA : Case :=
  { lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true,
    addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 30 }

def goodB : Case :=
  { lesseeGaveNotice := true, noticeStatedAddress := false, certifiedMailPostagePrepaid := true,
    abandonmentNoticeMethod := AbandonmentNoticeMethod.mailed,
    addressedToMailedAbandonmentNoticeAddress := true, daysFromNoticeReceivedToMailing := 30 }

#guard mailServiceAuthorized goodA == true
#guard mailServiceAuthorized { goodA with daysFromNoticeReceivedToMailing := 60 } == true
#guard mailServiceAuthorized { goodA with daysFromNoticeReceivedToMailing := 61 } == false
#guard mailServiceAuthorized { goodA with daysFromNoticeReceivedToMailing := 0 } == true
#guard mailServiceAuthorized { goodA with addressedToNoticeStatedAddress := false } == false
#guard mailServiceAuthorized { goodA with lesseeGaveNotice := false } == false
#guard mailServiceAuthorized { goodA with certifiedMailPostagePrepaid := false } == false
#guard mailServiceAuthorized goodB == true
#guard mailServiceAuthorized { goodB with addressedToMailedAbandonmentNoticeAddress := false, addressedToPropertyAddress := true } == false
#guard mailServiceAuthorized { goodB with abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed } == false
#guard mailServiceAuthorized { goodB with abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed, addressedToPropertyAddress := true } == true
#guard mailServiceAuthorized { goodB with daysFromNoticeReceivedToMailing := 61 } == false
#guard daysUntilServiceComplete goodA == some 10
#guard daysUntilServiceComplete goodB == some 10
#guard daysUntilServiceComplete ({} : Case) == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) stated address, day 30 (P01): all conditions of (a)
#guard (mailServiceAuthorized {lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 30} == true)

-- (a) day 60 (P01): within 60 days
#guard (mailServiceAuthorized {lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 60} == true)

-- (a) day 59 (P01): within 60 days
#guard (mailServiceAuthorized {lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 59} == true)

-- (a) day 61 (P01): beyond 60 days
#guard (mailServiceAuthorized {lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 61} == false)

-- (a) not certified (P01): certified mail required
#guard (mailServiceAuthorized {lesseeGaveNotice := true, noticeStatedAddress := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 30} == false)

-- no notice of intent (P01 P03): requires lessee notice of intent not to abandon
#guard (mailServiceAuthorized {certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, addressedToPropertyAddress := true, addressedToMailedAbandonmentNoticeAddress := true, daysFromNoticeReceivedToMailing := 30} == false)

-- (a) stated address but sent to property only (P01 P03): (b) only applies when no address given; (a) requires stated address
#guard (mailServiceAuthorized {lesseeGaveNotice := true, noticeStatedAddress := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed, certifiedMailPostagePrepaid := true, addressedToPropertyAddress := true, daysFromNoticeReceivedToMailing := 30} == false)

-- (b) mailed notice, same address, day 60 (P03 P04): (b)(1)
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.mailed, certifiedMailPostagePrepaid := true, addressedToMailedAbandonmentNoticeAddress := true, daysFromNoticeReceivedToMailing := 60} == true)

-- (b) mailed notice, day 0 (P03 P04): (b)(1), within 60 days
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.mailed, certifiedMailPostagePrepaid := true, addressedToMailedAbandonmentNoticeAddress := true, daysFromNoticeReceivedToMailing := 0} == true)

-- (b) mailed notice, day 61 (P04): after 60 days
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.mailed, certifiedMailPostagePrepaid := true, addressedToMailedAbandonmentNoticeAddress := true, daysFromNoticeReceivedToMailing := 61} == false)

-- (b) mailed notice, sent to property only (P03): property address only when notice was personally served
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.mailed, certifiedMailPostagePrepaid := true, addressedToPropertyAddress := true, daysFromNoticeReceivedToMailing := 30} == false)

-- (b) personally served, property address (P03): (b)(2)
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed, certifiedMailPostagePrepaid := true, addressedToPropertyAddress := true, daysFromNoticeReceivedToMailing := 30} == true)

-- (b) personally served, day 61 (P04): after 60 days
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed, certifiedMailPostagePrepaid := true, addressedToPropertyAddress := true, daysFromNoticeReceivedToMailing := 61} == false)

-- (b) not certified (P03): certified mail required
#guard (mailServiceAuthorized {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed, addressedToPropertyAddress := true, daysFromNoticeReceivedToMailing := 30} == false)

-- (a) completes day 10 (P02): 10th day after mailing
#guard (daysUntilServiceComplete {lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 60} == some 10)

-- (b) completes day 10 (P05): 10th day after mailing
#guard (daysUntilServiceComplete {lesseeGaveNotice := true, abandonmentNoticeMethod := AbandonmentNoticeMethod.personallyServed, certifiedMailPostagePrepaid := true, addressedToPropertyAddress := true, daysFromNoticeReceivedToMailing := 30} == some 10)

-- invalid service, no completion (P01 P02): not under this section
#guard (daysUntilServiceComplete {lesseeGaveNotice := true, noticeStatedAddress := true, certifiedMailPostagePrepaid := true, addressedToNoticeStatedAddress := true, daysFromNoticeReceivedToMailing := 61} == (none : Option Nat))

end CaliforniaLaw.CCP.S415_47

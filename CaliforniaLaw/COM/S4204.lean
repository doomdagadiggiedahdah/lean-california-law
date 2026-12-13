/-!
# Commercial Code § 4204

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 21 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A collecting bank shall send items by reasonably prompt method, taking into consideration relevant instructions, the nature of the item, the number of those items on hand, the cost of collection involved, and the method generally used by it or others to present those items.

**P02** (b) A collecting bank may send:

**P03** (1) An item directly to the payor bank.

**P04** (2) An item to a nonbank payor if authorized by its transferor.

**P05** (3) An item other than documentary drafts to a nonbank payor, if authorized by Federal Reserve regulation or operating circular, clearing house rule, or the like.

**P06** (c) Presentment may be made by a presenting bank at a place where the payor bank or other payor has requested that presentment be made.
-/

/-!
## Choices made where the text is open

- P06 says presentment "may be made" at a requested place; it does not say whether presentment elsewhere is forbidden. I treated only the requested place as permitted under this section. Please confirm.
- P01 "reasonably prompt" is a judgment supplied by the header as one yes/no.
- P02-P05 list what a bank "may" send; I read the list as exhaustive for the destinations in the header (payor bank, nonbank payor).
-/

/-!
## Points a checker marked as unclear or missing

- sendingPermitted also requires methodReasonablyPrompt. This joins the (a) duty to the (b) permissions, which is a fair combined reading.
- presentmentPlacePermitted returns false for any place the payor did not request. P06 only grants permission for requested places and is silent on others, so 'not permitted by this subdivision' is a fair reading.
-/

namespace CaliforniaLaw.COM.S4204

/-- Kind of party an item is sent to (P03-P05). -/
inductive Destination where
  /-- The payor bank (P03). -/
  | payorBank
  /-- A payor that is not a bank (P04, P05). -/
  | nonbankPayor
  deriving DecidableEq, Repr

/-- Facts about a collecting bank sending an item (P01-P06). -/
structure Case where
  /-- Where the item is sent (P03-P05). -/
  destination : Destination := Destination.payorBank
  /-- The item is a documentary draft (P05). -/
  isDocumentaryDraft : Bool := false
  /-- The transferor authorized sending to the nonbank payor (P04). -/
  authorizedByTransferor : Bool := false
  /-- Sending to a nonbank payor is authorized by Federal Reserve regulation or operating circular,
  clearing house rule, or the like (P05). -/
  authorizedByRegulationOrRule : Bool := false
  /-- The bank is sending by a reasonably prompt method, considering instructions, nature of item,
  number of items on hand, cost, and usual methods (P01). A judgment, one yes/no. -/
  methodReasonablyPrompt : Bool := true
  /-- The presenting bank presents at a place where the payor bank or other payor requested presentment (P06). -/
  presentedAtRequestedPlace : Bool := false
  deriving DecidableEq, Repr

/-- True if the collecting bank is permitted to send the item to that destination by a reasonably prompt
method (P01-P05). Does NOT cover presentment place. -/
-- (a) "A collecting bank shall send items by reasonably prompt method ..."
-- (b) "A collecting bank may send: (1) An item directly to the payor bank. (2) An item to a nonbank
-- payor if authorized by its transferor. (3) An item other than documentary drafts to a nonbank payor,
-- if authorized by Federal Reserve regulation or operating circular, clearing house rule, or the like."
-- Reading: permitted = prompt method AND destination allowed. Nonbank payor: transferor authorization
-- (any item) OR rule authorization (non-documentary-draft items only).
def sendingPermitted (c : Case) : Bool :=
  c.methodReasonablyPrompt
    && (match c.destination with
        | Destination.payorBank => true
        | Destination.nonbankPayor =>
            c.authorizedByTransferor
              || (!c.isDocumentaryDraft && c.authorizedByRegulationOrRule))

/-- True if presentment by a presenting bank at this place is permitted (P06). -/
-- "Presentment may be made by a presenting bank at a place where the payor bank or other payor has
-- requested that presentment be made."
-- Reading: permitted at a requested place; the text says nothing about other places, treated as not
-- permitted by this subdivision.
def presentmentPlacePermitted (c : Case) : Bool := c.presentedAtRequestedPlace

#guard sendingPermitted {} == true
#guard sendingPermitted { methodReasonablyPrompt := false } == false
#guard sendingPermitted { destination := Destination.nonbankPayor } == false
#guard sendingPermitted { destination := Destination.nonbankPayor, authorizedByTransferor := true } == true
#guard sendingPermitted { destination := Destination.nonbankPayor, authorizedByRegulationOrRule := true } == true
#guard sendingPermitted { destination := Destination.nonbankPayor, authorizedByRegulationOrRule := true, isDocumentaryDraft := true } == false
#guard sendingPermitted { destination := Destination.nonbankPayor, authorizedByTransferor := true, isDocumentaryDraft := true } == true
#guard sendingPermitted { destination := Destination.nonbankPayor, authorizedByTransferor := true, methodReasonablyPrompt := false } == false
#guard presentmentPlacePermitted {} == false
#guard presentmentPlacePermitted { presentedAtRequestedPlace := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- direct to payor bank, prompt (P01 P03): may send directly to payor bank
#guard (sendingPermitted {} == true)

-- payor bank, not prompt (P01 P03): must send by reasonably prompt method
#guard (sendingPermitted {methodReasonablyPrompt := false} == false)

-- nonbank payor, no authorization (P04 P05): nonbank payor only if authorized
#guard (sendingPermitted {destination := Destination.nonbankPayor} == false)

-- nonbank, transferor authorized (P04): authorized by its transferor
#guard (sendingPermitted {destination := Destination.nonbankPayor, authorizedByTransferor := true} == true)

-- nonbank, regulation, ordinary item (P05): authorized by Federal Reserve regulation or rule
#guard (sendingPermitted {destination := Destination.nonbankPayor, authorizedByRegulationOrRule := true} == true)

-- nonbank, regulation, documentary draft (P05): P05 excludes documentary drafts
#guard (sendingPermitted {destination := Destination.nonbankPayor, isDocumentaryDraft := true, authorizedByRegulationOrRule := true} == false)

-- nonbank, transferor, documentary draft (P04): P04 has no documentary-draft exclusion
#guard (sendingPermitted {destination := Destination.nonbankPayor, isDocumentaryDraft := true, authorizedByTransferor := true} == true)

-- nonbank, both authorizations, documentary (P04 P05): transferor authorization suffices
#guard (sendingPermitted {destination := Destination.nonbankPayor, isDocumentaryDraft := true, authorizedByTransferor := true, authorizedByRegulationOrRule := true} == true)

-- nonbank, transferor, not prompt (P01 P04): method not reasonably prompt
#guard (sendingPermitted {destination := Destination.nonbankPayor, authorizedByTransferor := true, methodReasonablyPrompt := false} == false)

-- payor bank, documentary draft (P03): any item directly to payor bank
#guard (sendingPermitted {destination := Destination.payorBank, isDocumentaryDraft := true} == true)

-- nonbank, regulation, not prompt (P01 P05): method not reasonably prompt
#guard (sendingPermitted {destination := Destination.nonbankPayor, authorizedByRegulationOrRule := true, methodReasonablyPrompt := false} == false)

-- nonbank, documentary, no authorization (P04 P05): no authorization
#guard (sendingPermitted {destination := Destination.nonbankPayor, isDocumentaryDraft := true} == false)

-- presentment at requested place (P06): place requested by payor
#guard (presentmentPlacePermitted {presentedAtRequestedPlace := true} == true)

-- presentment elsewhere (P06): P06 permits only the requested place
#guard (presentmentPlacePermitted {presentedAtRequestedPlace := false} == false)

-- presentment at requested place, nonbank payor (P06): applies to payor bank or other payor
#guard (presentmentPlacePermitted {destination := Destination.nonbankPayor, presentedAtRequestedPlace := true} == true)

end CaliforniaLaw.COM.S4204

/-!
# Commercial Code § 3205

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If an indorsement is made by the holder of an instrument, whether payable to an identified person or payable to bearer, and the indorsement identifies a person to whom it makes the instrument payable, it is a “special indorsement.” When specially indorsed, an instrument becomes payable to the identified person and may be negotiated only by the indorsement of that person.

**P02** The principles stated in Section 3110 apply to special indorsements.

**P03** (b) If an indorsement is made by the
holder of an instrument and it is not a special indorsement, it is a “blank indorsement.” When indorsed in blank, an instrument becomes payable to bearer and may be negotiated by transfer of possession alone until specially indorsed.

**P04** (c) The holder may convert a blank indorsement that consists only of a signature into a special indorsement by writing, above the signature of the indorser, words identifying the person to whom the instrument is made payable.

**P05** (d) “Anomalous indorsement” means an indorsement made by a person who is not the holder of the instrument.

**P06** An anomalous indorsement does not affect the manner in which the instrument may be negotiated.
-/

/-!
## Choices made where the text is open

- A conversion flag on an indorsement that is not a signature-only blank indorsement is ignored (P04 only allows converting those).
- A blank indorsement by the holder on an instrument that is currently payable to an identified person is treated as making it payable to bearer again (P03 "until specially indorsed" read as the latest holder indorsement controlling). Please confirm.
- Section 3110 (P02) is not modelled.
- A holder indorsement marked convertedToSpecial that does not consist only of a signature: P04 only permits converting signature-only blank indorsements.
-/

/-!
## Points a checker marked as unclear or missing

- P04 conversion is recorded as a flag on the converted indorsement itself and processed at that point in the chain. If a holder converts an earlier blank indorsement after later indorsements were added, the timing cannot be expressed. The code's chronological fold is a fair simplification.
- P02 (the principles of Section 3110 for identifying the person) is not modelled. Whether an indorsement 'identifies a person' is taken as the input flag identifiesPayee.
-/

namespace CaliforniaLaw.COM.S3205

/-- One indorsement written on the instrument. -/
structure Indorsement where
  /-- The indorser was the holder of the instrument when indorsing (P01, P05). False means anomalous indorsement. -/
  byHolder : Bool := true
  /-- The indorsement identifies a person to whom the instrument is made payable (P01). -/
  identifiesPayee : Bool := false
  /-- The indorsement consists only of a signature (P04). -/
  onlySignature : Bool := false
  /-- The holder later wrote, above the signature of a blank indorsement consisting only of a signature, words identifying the payee, converting it to special (P04). -/
  convertedToSpecial : Bool := false
  deriving DecidableEq, Repr

/-- An instrument and its indorsements. -/
structure Case where
  /-- The instrument is payable to bearer as issued, before any indorsement (P03). False means payable to an identified person. -/
  initiallyBearer : Bool := false
  /-- Indorsements in order made, oldest first (P01-P06). -/
  indorsements : List Indorsement := []
  deriving DecidableEq, Repr

/-- Helper: the bearer status after one more indorsement.
"(a) ... When specially indorsed, an instrument becomes payable to the identified person"
"(b) ... When indorsed in blank, an instrument becomes payable to bearer"
"(c) The holder may convert a blank indorsement that consists only of a signature into a special indorsement"
"An anomalous indorsement does not affect the manner in which the instrument may be negotiated." -/
def step (bearer : Bool) (i : Indorsement) : Bool :=
  if !i.byHolder then bearer
  else if i.identifiesPayee then false
  else if i.onlySignature && i.convertedToSpecial then false
  else true

/-- True if the instrument is now payable to bearer, i.e. it may be negotiated by transfer of possession alone. Indorsements by non-holders (anomalous) do not change this (P06). A special indorsement makes it payable to the identified person only; a blank indorsement makes it payable to bearer until specially indorsed. Does NOT cover Section 3110. -/
-- Indorsements are folded oldest first, starting from the issued form.
def negotiableByPossessionAlone (c : Case) : Bool :=
  c.indorsements.foldl step c.initiallyBearer

#guard negotiableByPossessionAlone {} == false
#guard negotiableByPossessionAlone { initiallyBearer := true } == true
#guard negotiableByPossessionAlone { initiallyBearer := true, indorsements := [{ identifiesPayee := true }] } == false
#guard negotiableByPossessionAlone { indorsements := [{ onlySignature := true }] } == true
#guard negotiableByPossessionAlone { indorsements := [{ onlySignature := true }, { identifiesPayee := true }] } == false
#guard negotiableByPossessionAlone { indorsements := [{ identifiesPayee := true }, { onlySignature := true }] } == true
#guard negotiableByPossessionAlone { initiallyBearer := true, indorsements := [{ byHolder := false, identifiesPayee := true }] } == true
#guard negotiableByPossessionAlone { initiallyBearer := false, indorsements := [{ byHolder := false, onlySignature := true }] } == false
#guard negotiableByPossessionAlone { indorsements := [{ onlySignature := true, convertedToSpecial := true }] } == false
#guard negotiableByPossessionAlone { indorsements := [{ identifiesPayee := true, onlySignature := false, convertedToSpecial := true }] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bearer, no indorsements (P03): payable to bearer as issued
#guard (negotiableByPossessionAlone {initiallyBearer := true, indorsements := []} == true)

-- order, no indorsements (P01): payable to identified person
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := []} == false)

-- order, blank by holder (P03): blank indorsement makes payable to bearer
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, identifiesPayee := false, onlySignature := true}]} == true)

-- bearer, special by holder (P01): special indorsement makes payable to identified person
#guard (negotiableByPossessionAlone {initiallyBearer := true, indorsements := [{byHolder := true, identifiesPayee := true}]} == false)

-- order, special by holder (P01): special indorsement
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, identifiesPayee := true}]} == false)

-- blank then special (P01 P03): bearer until specially indorsed
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, onlySignature := true}, {byHolder := true, identifiesPayee := true}]} == false)

-- special then blank (P01 P03): identified person indorses in blank
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, identifiesPayee := true}, {byHolder := true, onlySignature := true}]} == true)

-- blank converted to special (P04): conversion into special indorsement
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, onlySignature := true, convertedToSpecial := true}]} == false)

-- blank then anomalous special (P03 P05 P06): anomalous indorsement does not change negotiation
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, onlySignature := true}, {byHolder := false, identifiesPayee := true}]} == true)

-- special then anomalous blank (P01 P05 P06): anomalous indorsement does not make it bearer
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := true, identifiesPayee := true}, {byHolder := false, onlySignature := true}]} == false)

-- order, only anomalous blank (P05 P06): non-holder indorsement has no effect
#guard (negotiableByPossessionAlone {initiallyBearer := false, indorsements := [{byHolder := false, onlySignature := true}]} == false)

-- bearer, only anomalous special (P05 P06): non-holder indorsement has no effect
#guard (negotiableByPossessionAlone {initiallyBearer := true, indorsements := [{byHolder := false, identifiesPayee := true}]} == true)

-- bearer, blank by holder (P03): blank keeps it bearer
#guard (negotiableByPossessionAlone {initiallyBearer := true, indorsements := [{byHolder := true, onlySignature := true}]} == true)

-- special, blank, special (P01 P03): last effective indorsement special
#guard (negotiableByPossessionAlone {initiallyBearer := true, indorsements := [{byHolder := true, identifiesPayee := true}, {byHolder := true, onlySignature := true}, {byHolder := true, identifiesPayee := true}]} == false)

end CaliforniaLaw.COM.S3205

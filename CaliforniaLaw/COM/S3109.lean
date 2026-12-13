/-!
# Commercial Code § 3109

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A promise or order is payable to bearer if it is any of the following:

**P02** (1) States that it is payable to bearer or to the order of bearer or otherwise indicates that the person in possession of the promise or order is entitled to payment.

**P03** (2) Does not state a payee.

**P04** (3) States that it is payable to or to the order of cash or otherwise indicates that
it is not payable to an identified person.

**P05** (b) A promise or order that is not payable to bearer is payable to order if it is payable (1) to the order of an identified person or (2) to an identified person or order.

**P06** A promise or order that is payable to order is payable to the identified person.

**P07** (c) An instrument payable to bearer may become payable to an identified person if it is specially indorsed pursuant to subdivision (a) of Section 3205.

**P08** An instrument payable to an identified person may become payable to bearer if it is indorsed in blank pursuant to subdivision (b) of Section 3205.
-/

/-!
## Choices made where the text is open

- Whether an instrument "otherwise indicates" the possessor is entitled, or "is not payable to an identified person", is a judgment; the rule takes it as a given Bool.
- (a) lists the bearer conditions as "any of the following"; I read them as alternatives (OR), so one is enough.
- P06 (order paper is payable to the identified person) is not modelled; no output field for it.
-/

/-!
## Points a checker marked as unclear or missing

- P07–P08 (special indorsement turning a bearer instrument into one payable to an identified person; blank indorsement turning one payable to an identified person into bearer) are not modelled (disclaimed).
-/

namespace CaliforniaLaw.COM.S3109

/-- To whom an instrument is payable (P01-P06). -/
inductive PayableTo where
  /-- Payable to bearer (P01). -/
  | bearer
  /-- Payable to order, i.e. to the identified person (P05-P06). -/
  | order
  /-- Neither. -/
  | neither
  deriving DecidableEq, Repr

/-- A promise or order as issued, before any later indorsement. -/
structure Case where
  /-- P02: states it is payable to bearer or to the order of bearer, or otherwise indicates the possessor is entitled to payment. -/
  statesBearerOrPossessorEntitled : Bool := false
  /-- P03: states no payee. -/
  noPayeeStated : Bool := false
  /-- P04: states it is payable to or to the order of cash, or otherwise indicates it is not payable to an identified person. -/
  payableToCashOrUnidentified : Bool := false
  /-- P05(1): payable to the order of an identified person. -/
  toOrderOfIdentifiedPerson : Bool := false
  /-- P05(2): payable to an identified person or order. -/
  toIdentifiedPersonOrOrder : Bool := false
  deriving DecidableEq, Repr

/-- Whether the instrument is payable to bearer, to order, or neither as issued. Bearer takes precedence (P01, P05). Does not cover the effect of special indorsement or indorsement in blank (P07-P08). -/
/- P01: "A promise or order is payable to bearer if it is any of the following: (1) States that it is payable to bearer ... (2) Does not state a payee. (3) States that it is payable to or to the order of cash ..."
   P05: "A promise or order that is not payable to bearer is payable to order if it is payable (1) to the order of an identified person or (2) to an identified person or order."
   Any one bearer condition suffices (the list is "any of"); order applies only when not bearer. -/
def payableTo (c : Case) : PayableTo :=
  if c.statesBearerOrPossessorEntitled || c.noPayeeStated || c.payableToCashOrUnidentified then
    PayableTo.bearer
  else if c.toOrderOfIdentifiedPerson || c.toIdentifiedPersonOrOrder then
    PayableTo.order
  else
    PayableTo.neither

#guard payableTo ({} : Case) == PayableTo.neither
#guard payableTo ({ statesBearerOrPossessorEntitled := true } : Case) == PayableTo.bearer
#guard payableTo ({ noPayeeStated := true } : Case) == PayableTo.bearer
#guard payableTo ({ payableToCashOrUnidentified := true } : Case) == PayableTo.bearer
#guard payableTo ({ toOrderOfIdentifiedPerson := true } : Case) == PayableTo.order
#guard payableTo ({ toIdentifiedPersonOrOrder := true } : Case) == PayableTo.order
#guard payableTo ({ toOrderOfIdentifiedPerson := true, statesBearerOrPossessorEntitled := true } : Case) == PayableTo.bearer
#guard payableTo ({ toIdentifiedPersonOrOrder := true, payableToCashOrUnidentified := true } : Case) == PayableTo.bearer
#guard payableTo ({ toIdentifiedPersonOrOrder := true, toOrderOfIdentifiedPerson := true } : Case) == PayableTo.order
#guard payableTo ({ noPayeeStated := true, toOrderOfIdentifiedPerson := true } : Case) == PayableTo.bearer

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing stated about payee form (P01 P05): no bearer ground and no order language
#guard (decide (payableTo {} = PayableTo.neither))

-- states payable to bearer (P02): P02
#guard (decide (payableTo {statesBearerOrPossessorEntitled := true} = PayableTo.bearer))

-- no payee stated (P03): P03
#guard (decide (payableTo {noPayeeStated := true} = PayableTo.bearer))

-- payable to cash (P04): P04
#guard (decide (payableTo {payableToCashOrUnidentified := true} = PayableTo.bearer))

-- to the order of identified person (P05): P05(1)
#guard (decide (payableTo {toOrderOfIdentifiedPerson := true} = PayableTo.order))

-- to identified person or order (P05): P05(2)
#guard (decide (payableTo {toIdentifiedPersonOrOrder := true} = PayableTo.order))

-- both order forms (P05): either order form is enough
#guard (decide (payableTo {toOrderOfIdentifiedPerson := true, toIdentifiedPersonOrOrder := true} = PayableTo.order))

-- bearer language plus order of identified person (P02 P05): order status only for instruments not payable to bearer
#guard (decide (payableTo {statesBearerOrPossessorEntitled := true, toOrderOfIdentifiedPerson := true} = PayableTo.bearer))

-- cash plus identified person or order (P04 P05): bearer takes precedence
#guard (decide (payableTo {payableToCashOrUnidentified := true, toIdentifiedPersonOrOrder := true} = PayableTo.bearer))

-- no payee plus order of identified person (P03 P05): bearer takes precedence
#guard (decide (payableTo {noPayeeStated := true, toOrderOfIdentifiedPerson := true} = PayableTo.bearer))

-- all bearer grounds (P01 P02 P03 P04): any ground suffices
#guard (decide (payableTo {statesBearerOrPossessorEntitled := true, noPayeeStated := true, payableToCashOrUnidentified := true} = PayableTo.bearer))

-- everything true (P01 P05): bearer takes precedence
#guard (decide (payableTo {statesBearerOrPossessorEntitled := true, noPayeeStated := true, payableToCashOrUnidentified := true, toOrderOfIdentifiedPerson := true, toIdentifiedPersonOrOrder := true} = PayableTo.bearer))

end CaliforniaLaw.COM.S3109

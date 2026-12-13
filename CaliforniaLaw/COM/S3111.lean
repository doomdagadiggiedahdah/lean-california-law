/-!
# Commercial Code § 3111

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** Except as otherwise provided for items in Division 4 (commencing with Section 4101), an instrument is payable at the place of payment stated in the instrument.

**P02** If no place of payment is stated, an instrument is payable at the address of the drawee or maker stated in the instrument.

**P03** If no address is stated, the place of payment is the place of business of the drawee or maker.

**P04** If a drawee or maker has more than one place of business, the place of payment is any place of business of the drawee or maker chosen by the person entitled to enforce the instrument.

**P05** If the
drawee or maker has no place of business, the place of payment is the residence of the drawee or maker.
-/

/-!
## Choices made where the text is open

- P04: with several places of business I return all of them (the enforcer picks one); the choice itself is not modelled. Confirm.
- P01-P03: an empty-string stated place or address is treated as stated; confirm whether that should count as not stated.
- Order of multiple places of business in the result list.
-/

/-!
## Points a checker marked as unclear or missing

- With several places of business (P04), the code returns all of them, not the one the enforcer chooses. This is a fair representation of 'any ... chosen by the person entitled to enforce'.
- Division 4 items return an empty list. What Division 4 provides is outside this section.
-/

namespace CaliforniaLaw.COM.S3111

/-- Facts about one instrument's place of payment. Places are Strings. -/
structure Case where
  /-- The item is governed otherwise by Division 4 (commencing with Section 4101) (P01). -/
  division4Item : Bool := false
  /-- The place of payment stated in the instrument (P01). -/
  statedPlace : Option String := none
  /-- The address of the drawee or maker stated in the instrument (P02). -/
  statedAddress : Option String := none
  /-- The drawee's or maker's places of business (P03-P04). -/
  placesOfBusiness : List String := []
  /-- The residence of the drawee or maker (P05). -/
  residence : Option String := none
  deriving DecidableEq, Repr

/-- The places at which the instrument is payable (P01-P05): the stated place; else the stated address; else any place of business (the enforcer chooses one); else the residence. Empty list if Division 4 governs, or if none of these exist. -/
/- P01: "Except as otherwise provided for items in Division 4 ..., an instrument is payable at the place of payment stated in the instrument."
   P02: "If no place of payment is stated, an instrument is payable at the address of the drawee or maker stated in the instrument."
   P03: "If no address is stated, the place of payment is the place of business of the drawee or maker."
   P04: "If a drawee or maker has more than one place of business, the place of payment is any place of business ... chosen by the person entitled to enforce"
   P05: "If the drawee or maker has no place of business, the place of payment is the residence"
   Plainest reading: the list of all places of business is returned (any may be chosen). -/
def placesOfPayment (c : Case) : List String :=
  if c.division4Item then []
  else match c.statedPlace with
    | some p => [p]
    | none =>
      match c.statedAddress with
      | some a => [a]
      | none =>
        match c.placesOfBusiness with
        | [] => (match c.residence with
                 | some r => [r]
                 | none => [])
        | l => l

#guard placesOfPayment { statedPlace := some "A" } == ["A"]
#guard placesOfPayment { statedPlace := some "A", statedAddress := some "B" } == ["A"]
#guard placesOfPayment { statedAddress := some "B", placesOfBusiness := ["C"] } == ["B"]
#guard placesOfPayment { placesOfBusiness := ["C"], residence := some "R" } == ["C"]
#guard placesOfPayment { placesOfBusiness := ["C", "D"] } == ["C", "D"]
#guard placesOfPayment { residence := some "R" } == ["R"]
#guard placesOfPayment {} == []
#guard placesOfPayment { division4Item := true, statedPlace := some "A" } == []

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stated place (P01): payable at stated place
#guard (placesOfPayment {statedPlace := some "P"} == ["P"])

-- stated place beats address (P01 P02): stated place governs
#guard (placesOfPayment {statedPlace := some "P", statedAddress := some "A", placesOfBusiness := ["B1"], residence := some "R"} == ["P"])

-- address when no place (P02): address of drawee or maker
#guard (placesOfPayment {statedAddress := some "A"} == ["A"])

-- address beats business (P02 P03): business only if no address stated
#guard (placesOfPayment {statedAddress := some "A", placesOfBusiness := ["B1", "B2"]} == ["A"])

-- one place of business (P03): place of business
#guard (placesOfPayment {placesOfBusiness := ["B1"]} == ["B1"])

-- two places of business: B1 (P04): any place of business chosen by enforcer
#guard ((placesOfPayment {placesOfBusiness := ["B1", "B2"]}).contains "B1")

-- two places of business: B2 (P04): any place of business chosen by enforcer
#guard ((placesOfPayment {placesOfBusiness := ["B1", "B2"]}).contains "B2")

-- business beats residence (P03 P05): residence only if no place of business
#guard (placesOfPayment {placesOfBusiness := ["B1"], residence := some "R"} == ["B1"])

-- residence (P05): no place of business
#guard (placesOfPayment {residence := some "R"} == ["R"])

-- nothing (P05): none exists
#guard (placesOfPayment {} == ([] : List String))

-- division 4 item (P01): except as provided for items in Division 4
#guard (placesOfPayment {division4Item := true, statedPlace := some "P"} == ([] : List String))

-- division 4 item with business (P01): Division 4 governs
#guard (placesOfPayment {division4Item := true, placesOfBusiness := ["B1"], residence := some "R"} == ([] : List String))

end CaliforniaLaw.COM.S3111

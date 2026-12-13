/-!
# Commercial Code § 7208

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** If a blank in a negotiable tangible warehouse receipt has been filled in without authority, a good-faith purchaser for value and without notice of the lack of authority may treat the insertion as authorized.

**P02** Any other unauthorized alteration leaves any tangible or electronic warehouse receipt enforceable against the issuer according to its original tenor.
-/

/-!
## Choices made where the text is open

- Is a blank filled in without authority on a non-negotiable or electronic receipt an "other unauthorized alteration" (original tenor)? I said yes.
- If a blank is filled on a negotiable tangible receipt and the purchaser is not a good-faith purchaser for value without notice, is the receipt enforceable on its original tenor? The text does not say, so I returned notAddressed.
- A blank filled without authority where the purchaser lacks good faith, value, or has notice: unclear whether that counts as an "other unauthorized alteration" under P02 (original tenor) or is not addressed.
- A blank filled without authority in a non-negotiable tangible or an electronic receipt: P01 does not apply; unclear whether P02 ("any other unauthorized alteration") covers it.
-/

/-!
## Points a checker marked as unclear or missing

- suppose a blank in a negotiable tangible receipt is filled without authority and the purchaser lacks good faith, value, or lack of notice. The code returns notAddressed. P02 'any other unauthorized alteration' can be read as covering every case outside P01 (giving original tenor) or as covering only a different kind of alteration. The literal text supports the code's choice.
-/

namespace CaliforniaLaw.COM.S7208

/-- Form of the warehouse receipt (P01, P02). -/
inductive ReceiptKind where
  | negotiableTangible
  | nonNegotiableTangible
  | electronic
  deriving DecidableEq, Repr

/-- Kind of unauthorized change made to a warehouse receipt. -/
inductive Alteration where
  | none
  | blankFilledWithoutAuthority
  | otherUnauthorizedAlteration
  deriving DecidableEq, Repr

/-- Facts about an altered warehouse receipt. -/
structure Case where
  /-- P01/P02: form of the receipt. -/
  kind : ReceiptKind := ReceiptKind.negotiableTangible
  /-- P01/P02: the unauthorized alteration made. -/
  alteration : Alteration := Alteration.none
  /-- P01: the person relying is a purchaser in good faith. -/
  goodFaith : Bool := false
  /-- P01: the purchaser gave value. -/
  gaveValue : Bool := false
  /-- P01: the purchaser had notice of the lack of authority. -/
  hadNotice : Bool := false
  deriving DecidableEq, Repr

/-- Result: how the receipt is enforceable against the issuer. -/
inductive Enforce where
  /-- Enforceable as altered (the insertion is treated as authorized) (P01). -/
  | asCompleted
  /-- Enforceable according to its original tenor (P02). -/
  | originalTenor
  /-- The section does not say. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- How the receipt is enforceable against the issuer given the alteration and the purchaser. Does NOT cover other defenses or damages. -/
-- P01 "If a blank in a negotiable tangible warehouse receipt has been filled in without authority, a good-faith purchaser for value and without notice of the lack of authority may treat the insertion as authorized."
-- P02 "Any other unauthorized alteration leaves any tangible or electronic warehouse receipt enforceable against the issuer according to its original tenor."
-- Plainest reading: "other" means any unauthorized alteration that is not a blank filled in on a negotiable tangible receipt.
-- A blank filled on a negotiable tangible receipt where the purchaser does not qualify is not addressed.
def enforceability (c : Case) : Enforce :=
  match c.alteration with
  | Alteration.none => Enforce.notAddressed
  | Alteration.blankFilledWithoutAuthority =>
    if c.kind = ReceiptKind.negotiableTangible then
      if c.goodFaith && c.gaveValue && !c.hadNotice then Enforce.asCompleted else Enforce.notAddressed
    else Enforce.originalTenor
  | Alteration.otherUnauthorizedAlteration => Enforce.originalTenor

#guard enforceability {} = Enforce.notAddressed
#guard enforceability { alteration := Alteration.blankFilledWithoutAuthority, goodFaith := true, gaveValue := true } = Enforce.asCompleted
#guard enforceability { alteration := Alteration.blankFilledWithoutAuthority, goodFaith := true, gaveValue := true, hadNotice := true } = Enforce.notAddressed
#guard enforceability { alteration := Alteration.blankFilledWithoutAuthority, goodFaith := false, gaveValue := true } = Enforce.notAddressed
#guard enforceability { alteration := Alteration.blankFilledWithoutAuthority, goodFaith := true, gaveValue := false } = Enforce.notAddressed
#guard enforceability { alteration := Alteration.otherUnauthorizedAlteration, goodFaith := true, gaveValue := true } = Enforce.originalTenor
#guard enforceability { kind := ReceiptKind.electronic, alteration := Alteration.otherUnauthorizedAlteration } = Enforce.originalTenor
#guard enforceability { kind := ReceiptKind.nonNegotiableTangible, alteration := Alteration.blankFilledWithoutAuthority, goodFaith := true, gaveValue := true } = Enforce.originalTenor
#guard enforceability { kind := ReceiptKind.electronic, alteration := Alteration.none } = Enforce.notAddressed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- blank filled, protected purchaser (P01): good-faith purchaser for value without notice may treat insertion as authorized
#guard (decide (enforceability {kind := ReceiptKind.negotiableTangible, alteration := Alteration.blankFilledWithoutAuthority, goodFaith := true, gaveValue := true, hadNotice := false} = Enforce.asCompleted))

-- other alteration, negotiable tangible (P02): other unauthorized alteration: original tenor
#guard (decide (enforceability {kind := ReceiptKind.negotiableTangible, alteration := Alteration.otherUnauthorizedAlteration} = Enforce.originalTenor))

-- other alteration, non-negotiable tangible (P02): any tangible receipt
#guard (decide (enforceability {kind := ReceiptKind.nonNegotiableTangible, alteration := Alteration.otherUnauthorizedAlteration} = Enforce.originalTenor))

-- other alteration, electronic (P02): electronic receipts included
#guard (decide (enforceability {kind := ReceiptKind.electronic, alteration := Alteration.otherUnauthorizedAlteration} = Enforce.originalTenor))

-- other alteration, good-faith purchaser for value (P02): P01 protection is only for filled blanks
#guard (decide (enforceability {kind := ReceiptKind.negotiableTangible, alteration := Alteration.otherUnauthorizedAlteration, goodFaith := true, gaveValue := true, hadNotice := false} = Enforce.originalTenor))

-- other alteration, electronic, good-faith purchaser (P02): original tenor
#guard (decide (enforceability {kind := ReceiptKind.electronic, alteration := Alteration.otherUnauthorizedAlteration, goodFaith := true, gaveValue := true} = Enforce.originalTenor))

-- other alteration, purchaser with notice (P02): original tenor
#guard (decide (enforceability {kind := ReceiptKind.nonNegotiableTangible, alteration := Alteration.otherUnauthorizedAlteration, goodFaith := true, gaveValue := true, hadNotice := true} = Enforce.originalTenor))

-- other alteration, no value (P02): original tenor
#guard (decide (enforceability {kind := ReceiptKind.negotiableTangible, alteration := Alteration.otherUnauthorizedAlteration, goodFaith := true, gaveValue := false} = Enforce.originalTenor))

-- no alteration, negotiable tangible (P01 P02): section only covers unauthorized alterations
#guard (decide (enforceability {kind := ReceiptKind.negotiableTangible, alteration := Alteration.none} = Enforce.notAddressed))

-- no alteration, electronic (P01 P02): nothing altered
#guard (decide (enforceability {kind := ReceiptKind.electronic, alteration := Alteration.none, goodFaith := true, gaveValue := true} = Enforce.notAddressed))

-- no alteration, non-negotiable (P01 P02): nothing altered
#guard (decide (enforceability {kind := ReceiptKind.nonNegotiableTangible, alteration := Alteration.none} = Enforce.notAddressed))

-- other alteration, bad faith with notice (P02): original tenor regardless of holder
#guard (decide (enforceability {kind := ReceiptKind.electronic, alteration := Alteration.otherUnauthorizedAlteration, goodFaith := false, gaveValue := false, hadNotice := true} = Enforce.originalTenor))

end CaliforniaLaw.COM.S7208

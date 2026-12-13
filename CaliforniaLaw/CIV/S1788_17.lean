/-!
# Civil Code § 1788.17

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 11 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** Notwithstanding any other provision of this title, every debt collector collecting or attempting to collect a consumer debt shall comply with the provisions of Sections 1692b to 1692j, inclusive, of, and shall be subject to the remedies in Section 1692k of, Title 15 of the United States Code.

**P02** However, subsection (11) of Section 1692e and Section 1692g shall not apply to any person specified in paragraphs (A) and (B) of subsection (6) of Section 1692a of Title 15 of the United States Code or that person’s principal.

**P03** The references to federal codes in this section refer to those codes as they read January 1, 2001.
-/

/-!
## Choices made where the text is open

- P02 says "paragraphs (A) and (B)"; I read it as a person described in either (A) or (B), not both. Please confirm.
- P02's exemption for the "principal" is applied through the header field isPrincipalOfSuchPerson.
- The exception removes the duty to comply with 1692e(11) and 1692g; I assume it does not remove 1692k remedies for other violations.
- Whether the person is a "debt collector" under federal definitions (1692a(6)) versus the state definition is taken as the single header yes/no.
-/

/-!
## Points a checker marked as unclear or missing

- 'persons specified in paragraphs (A) and (B)' is read as a person described in either paragraph. That is a fair reading, because a single person would rarely fall under both.
-/

namespace CaliforniaLaw.CIV.S1788_17

/-- A provision of Title 15 of the United States Code (as it read January 1, 2001) asked about. -/
inductive Provision where
  /-- Section 1692b. -/
  | s1692b
  /-- Section 1692c. -/
  | s1692c
  /-- Section 1692d. -/
  | s1692d
  /-- Section 1692e other than subsection (11). -/
  | s1692eOther
  /-- Subsection (11) of Section 1692e. -/
  | s1692e11
  /-- Section 1692f. -/
  | s1692f
  /-- Section 1692g. -/
  | s1692g
  /-- Sections 1692h, 1692i, or 1692j. -/
  | s1692hij
  /-- Section 1692k (remedies). -/
  | s1692k
  /-- Any other provision of the federal title, including 1692 and 1692a. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one person and one federal provision (CIV 1788.17). -/
structure Case where
  /-- P01: the person is a debt collector collecting or attempting to collect a consumer debt. -/
  isDebtCollectorOfConsumerDebt : Bool := false
  /-- P01: the provision being asked about. -/
  provision : Provision := Provision.other
  /-- P02: the person is described in paragraph (A) of subsection (6) of 15 USC 1692a. -/
  describedIn1692a6A : Bool := false
  /-- P02: the person is described in paragraph (B) of subsection (6) of 15 USC 1692a. -/
  describedIn1692a6B : Bool := false
  /-- P02: the person is the principal of someone described in paragraph (A) or (B) of 1692a(6). -/
  isPrincipalOfSuchPerson : Bool := false
  deriving DecidableEq, Repr

/-- True if the person must comply with the asked-about provision under P01, or is subject to the remedies in 1692k, taking the P02 exceptions into account. Does not cover whether the conduct actually complies. -/
-- P01 "every debt collector collecting or attempting to collect a consumer debt shall comply with the
-- provisions of Sections 1692b to 1692j, inclusive, of, and shall be subject to the remedies in Section
-- 1692k of, Title 15 of the United States Code."
-- P02 "However, subsection (11) of Section 1692e and Section 1692g shall not apply to any person
-- specified in paragraphs (A) and (B) of subsection (6) of Section 1692a ... or that person's principal."
-- Reading: "(A) and (B)" means a person described in either one (see the open points above).
-- P03 (federal text as of January 1, 2001) is not modelled; the Provision type already fixes that.
def mustComply (c : Case) : Bool :=
  let exempt := c.describedIn1692a6A || c.describedIn1692a6B || c.isPrincipalOfSuchPerson
  c.isDebtCollectorOfConsumerDebt &&
    (match c.provision with
     | Provision.s1692b => true
     | Provision.s1692c => true
     | Provision.s1692d => true
     | Provision.s1692eOther => true
     | Provision.s1692e11 => !exempt
     | Provision.s1692f => true
     | Provision.s1692g => !exempt
     | Provision.s1692hij => true
     | Provision.s1692k => true
     | Provision.other => false)

#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692b } = true
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692k } = true
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692hij } = true
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.other } = false
#guard mustComply { provision := Provision.s1692c } = false
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g } = true
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g, describedIn1692a6A := true } = false
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g, describedIn1692a6B := true } = false
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g, isPrincipalOfSuchPerson := true } = false
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692e11, describedIn1692a6A := true } = false
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692e11 } = true
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692eOther, describedIn1692a6A := true } = true
#guard mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692f, isPrincipalOfSuchPerson := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1692b collector (P01): 1692b-1692j inclusive
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692b } == true)

-- 1692c collector (P01): within range
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692c } == true)

-- 1692d collector (P01): within range
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692d } == true)

-- 1692f collector (P01): within range
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692f } == true)

-- 1692hij collector (P01): j inclusive
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692hij } == true)

-- 1692k remedies (P01): subject to remedies
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692k } == true)

-- other provision (P01): outside 1692b-1692j and 1692k
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.other } == false)

-- not a collector (P01): applies to debt collectors collecting consumer debt
#guard (mustComply { provision := Provision.s1692c } == false)

-- 1692e11 ordinary collector (P01 P02): exception doesn't apply
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692e11 } == true)

-- 1692g ordinary collector (P01 P02): exception doesn't apply
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g } == true)

-- 1692e11 paragraph A person (P02): e(11) excluded
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692e11, describedIn1692a6A := true } == false)

-- 1692g paragraph B person (P02): 1692g excluded
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g, describedIn1692a6B := true } == false)

-- 1692g principal (P02): principal also excluded
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692g, isPrincipalOfSuchPerson := true } == false)

-- 1692e other, paragraph A person (P01 P02): only subsection 11 excluded
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692eOther, describedIn1692a6A := true } == true)

-- 1692k paragraph B person (P01 P02): remedies not excluded
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692k, describedIn1692a6B := true } == true)

-- 1692c principal (P01 P02): exception only for e(11) and g
#guard (mustComply { isDebtCollectorOfConsumerDebt := true, provision := Provision.s1692c, isPrincipalOfSuchPerson := true } == true)

end CaliforniaLaw.CIV.S1788_17

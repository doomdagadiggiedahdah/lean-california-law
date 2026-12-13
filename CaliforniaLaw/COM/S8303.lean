/-!
# Commercial Code § 8303

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 23 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) “Protected purchaser” means a purchaser of a certificated or uncertificated security, or of an interest therein, who does all of the following:

**P02** (1) Gives value.
(2) Does not have notice of any adverse claim to the security.

**P03** (3) Obtains control of the certificated or uncertificated security.

**P04** (b) A protected purchaser also acquires its interest in the security free of any adverse claim.
-/

/-!
## Choices made where the text is open

- The meanings of "gives value", "notice" and "control" are defined elsewhere; the header yes/no fields are used as given.
- The header has no field for the time at which notice is judged; I take hasNoticeOfAdverseClaim as the answer at the time of purchase.
-/

namespace CaliforniaLaw.COM.S8303

/-- Facts about one purchase of a security (COM 8303). -/
structure Case where
  /-- P01: the person is a purchaser of a certificated or uncertificated security, or of an interest in one. -/
  isPurchaser : Bool := false
  /-- P02: the purchaser gives value. -/
  givesValue : Bool := false
  /-- P02: the purchaser has notice of an adverse claim to the security. -/
  hasNoticeOfAdverseClaim : Bool := false
  /-- P03: the purchaser obtains control of the security. -/
  obtainsControl : Bool := false
  deriving DecidableEq, Repr

/-- True if the purchaser is a "protected purchaser" (P01 to P03): gives value, has no notice of an adverse claim, and obtains control. -/
-- (a) "'Protected purchaser' means a purchaser of a certificated or uncertificated security, or of an
-- interest therein, who does all of the following: (1) Gives value. (2) Does not have notice of any
-- adverse claim to the security. (3) Obtains control of the certificated or uncertificated security."
def isProtectedPurchaser (c : Case) : Bool :=
  c.isPurchaser && c.givesValue && !c.hasNoticeOfAdverseClaim && c.obtainsControl

/-- True if the purchaser acquires its interest free of any adverse claim (P04), which holds only for a protected purchaser. -/
-- (b) "A protected purchaser also acquires its interest in the security free of any adverse claim."
def takesFreeOfAdverseClaim (c : Case) : Bool :=
  isProtectedPurchaser c

#guard isProtectedPurchaser { isPurchaser := true, givesValue := true, obtainsControl := true } = true
#guard isProtectedPurchaser { isPurchaser := true, givesValue := true, obtainsControl := true, hasNoticeOfAdverseClaim := true } = false
#guard isProtectedPurchaser { isPurchaser := true, obtainsControl := true } = false
#guard isProtectedPurchaser { isPurchaser := true, givesValue := true } = false
#guard isProtectedPurchaser { givesValue := true, obtainsControl := true } = false
#guard isProtectedPurchaser {} = false
#guard takesFreeOfAdverseClaim { isPurchaser := true, givesValue := true, obtainsControl := true } = true
#guard takesFreeOfAdverseClaim { isPurchaser := true, givesValue := true, obtainsControl := true, hasNoticeOfAdverseClaim := true } = false
#guard takesFreeOfAdverseClaim { isPurchaser := true, givesValue := true } = false
#guard takesFreeOfAdverseClaim {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01 P02 P03): value, no notice, control
#guard (isProtectedPurchaser { isPurchaser := true, givesValue := true, obtainsControl := true } == true)

-- no value (P02): must give value
#guard (isProtectedPurchaser { isPurchaser := true, obtainsControl := true } == false)

-- has notice (P02): notice of adverse claim
#guard (isProtectedPurchaser { isPurchaser := true, givesValue := true, hasNoticeOfAdverseClaim := true, obtainsControl := true } == false)

-- no control (P03): must obtain control
#guard (isProtectedPurchaser { isPurchaser := true, givesValue := true } == false)

-- not purchaser (P01): must be a purchaser
#guard (isProtectedPurchaser { givesValue := true, obtainsControl := true } == false)

-- none (P01): nothing
#guard (isProtectedPurchaser {} == false)

-- free of adverse claim (P04): protected purchaser
#guard (takesFreeOfAdverseClaim { isPurchaser := true, givesValue := true, obtainsControl := true } == true)

-- free: notice (P04): not protected
#guard (takesFreeOfAdverseClaim { isPurchaser := true, givesValue := true, hasNoticeOfAdverseClaim := true, obtainsControl := true } == false)

-- free: no control (P04): not protected
#guard (takesFreeOfAdverseClaim { isPurchaser := true, givesValue := true } == false)

-- free: no value (P04): not protected
#guard (takesFreeOfAdverseClaim { isPurchaser := true, obtainsControl := true } == false)

-- free: not purchaser (P04): not protected
#guard (takesFreeOfAdverseClaim { givesValue := true, obtainsControl := true } == false)

-- notice and no value (P02): two failures
#guard (isProtectedPurchaser { isPurchaser := true, hasNoticeOfAdverseClaim := true, obtainsControl := true } == false)

end CaliforniaLaw.COM.S8303

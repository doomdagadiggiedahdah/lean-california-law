/-!
# Civil Code § 1748.5

Status: **passed**

## The law

Stats. 1996, Ch. 180, Sec. 2 (SB 1871, 1995-96 session). In force from 1997-01-01.

**P01** (a) A cardholder may request, not more frequently than once a year, that the card issuer inform the cardholder of the total amount of finance charges assessed on the account during the preceding calendar year and the card issuer shall provide that information to the cardholder within 30 days of receiving the request, without charge.

**P02** If the cardholder’s request for the information is made in writing, the card issuer shall provide the information in writing.

**P03** However, if the card issuer is required to
furnish the cardholder with a periodic billing or periodic statement of account or furnishes the billing or statement of account, the requested statement of finance charges may be furnished along with the periodic billing or periodic statement of account.

**P04** (b) This section shall not apply to card issuers or cardholders who issue or use credit cards in connection with a retail installment account, as defined by Section 1802.7.
-/

/-!
## Choices made where the text is open

- "not more frequently than once a year": calendar year or any 12-month period? I rely on the input flag priorRequestWithinYear.
- Does the duty to answer within 30 days depend on daysSinceRequest? I only state the deadline, not whether it was missed.
- Is a request made less than once a year, but by a cardholder without a prior request, always valid even if the account is closed? Not addressed.
- Whether a written request with a periodic statement must still be answered "in writing" separately, or the bundled statement satisfies P02 ("However" in P03 could qualify P02).
-/

/-!
## Points a checker marked as unclear or missing

- P03 lets the information go out with the periodic statement; the code keeps the 30-day deadline in that case as well, which is the plain reading since P03 does not extend it.
- the no-charge requirement (P01) is stated in a doc comment only and is not computed.
-/

namespace CaliforniaLaw.CIV.S1748_5

/-- Facts about a cardholder's request for finance-charge information (Civ. Code 1748.5). -/
structure Case where
  /-- Cardholder made a request for the total finance charges assessed on the account in the preceding calendar year (P01). -/
  requestMade : Bool := true
  /-- The request was made in writing (P02). -/
  requestInWriting : Bool := false
  /-- Cardholder already made such a request within the prior year, so this one is more frequent than once a year (P01). -/
  priorRequestWithinYear : Bool := false
  /-- The card is used in connection with a retail installment account as defined in Civ. Code 1802.7 (P04). -/
  retailInstallmentAccount : Bool := false
  /-- The issuer is required to furnish, or does furnish, a periodic billing or statement of account (P03). -/
  issuerFurnishesPeriodicStatement : Bool := false
  /-- Days elapsed since the issuer received the request (P01). -/
  daysSinceRequest : Nat := 0
  /-- Total finance charges assessed on the account in the preceding calendar year, in cents (P01). -/
  financeChargesLastYearCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the issuer must provide the finance charge information (P01, P04). Does not cover timing or format. -/
/- P01: "A cardholder may request, not more frequently than once a year, that the card issuer inform the cardholder of the total amount of finance charges ... and the card issuer shall provide that information"
   P04: "This section shall not apply to card issuers or cardholders who issue or use credit cards in connection with a retail installment account". -/
def mustProvide (c : Case) : Bool :=
  c.requestMade && !c.priorRequestWithinYear && !c.retailInstallmentAccount

/-- Whether the information must be given in writing (P02); false if not required to provide at all. -/
/- P02: "If the cardholder's request for the information is made in writing, the card issuer shall provide the information in writing." -/
def mustBeInWriting (c : Case) : Bool :=
  mustProvide c && c.requestInWriting

/-- Whether the issuer may send the statement together with the periodic billing statement (P03); false if no provision duty. -/
/- P03: "if the card issuer is required to furnish the cardholder with a periodic billing or periodic statement of account or furnishes the billing or statement of account, the requested statement of finance charges may be furnished along with the periodic billing" -/
def mayBundleWithPeriodicStatement (c : Case) : Bool :=
  mustProvide c && c.issuerFurnishesPeriodicStatement

/-- Days after receiving the request within which the issuer must provide the information (P01): 30 when required, 0 when not required. No charge may be made. -/
/- P01: "within 30 days of receiving the request, without charge." -/
def deadlineDays (c : Case) : Nat :=
  if mustProvide c then 30 else 0

#guard mustProvide ({} : Case) == true
#guard mustProvide ({ requestMade := false } : Case) == false
#guard mustProvide ({ priorRequestWithinYear := true } : Case) == false
#guard mustProvide ({ retailInstallmentAccount := true } : Case) == false
#guard mustBeInWriting ({ requestInWriting := true } : Case) == true
#guard mustBeInWriting ({} : Case) == false
#guard mustBeInWriting ({ requestInWriting := true, retailInstallmentAccount := true } : Case) == false
#guard mayBundleWithPeriodicStatement ({ issuerFurnishesPeriodicStatement := true } : Case) == true
#guard mayBundleWithPeriodicStatement ({} : Case) == false
#guard mayBundleWithPeriodicStatement ({ issuerFurnishesPeriodicStatement := true, priorRequestWithinYear := true } : Case) == false
#guard deadlineDays ({} : Case) == 30
#guard deadlineDays ({ retailInstallmentAccount := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic request (P01): cardholder may request once a year; issuer shall provide
#guard (mustProvide {} == true)

-- no request (P01): duty arises on request
#guard (mustProvide {requestMade := false} == false)

-- second request within a year (P01): not more frequently than once a year
#guard (mustProvide {priorRequestWithinYear := true} == false)

-- retail installment account (P04): section does not apply
#guard (mustProvide {retailInstallmentAccount := true} == false)

-- written request (P02): written request gets written answer
#guard (mustBeInWriting {requestInWriting := true} == true)

-- oral request (P02): only written requests require writing
#guard (mustBeInWriting {} == false)

-- written request, retail installment (P02 P04): section does not apply
#guard (mustBeInWriting {requestInWriting := true, retailInstallmentAccount := true} == false)

-- written request too frequent (P01 P02): no duty to provide
#guard (mustBeInWriting {requestInWriting := true, priorRequestWithinYear := true} == false)

-- bundle with periodic statement (P03): may be furnished along with periodic statement
#guard (mayBundleWithPeriodicStatement {issuerFurnishesPeriodicStatement := true} == true)

-- no periodic statement (P03): no periodic statement to bundle with
#guard (mayBundleWithPeriodicStatement {} == false)

-- bundle, written request (P02 P03): P03 applies regardless of request form
#guard (mayBundleWithPeriodicStatement {requestInWriting := true, issuerFurnishesPeriodicStatement := true} == true)

-- bundle but retail installment (P03 P04): no provision duty
#guard (mayBundleWithPeriodicStatement {issuerFurnishesPeriodicStatement := true, retailInstallmentAccount := true} == false)

-- deadline 30 days (P01): within 30 days of receiving request
#guard (deadlineDays {daysSinceRequest := 31} == 30)

-- deadline when not required (P01 P04): not required
#guard (deadlineDays {retailInstallmentAccount := true} == 0)

-- deadline when too frequent (P01): not required
#guard (deadlineDays {priorRequestWithinYear := true} == 0)

end CaliforniaLaw.CIV.S1748_5

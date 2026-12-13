/-!
# Civil Code § 1747.65

Status: **passed**

## The law

Stats. 1971, Ch. 1019. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) A card issuer shall not be liable for a billing error made by the retailer.

**P02** (b) A retailer shall not be liable for a billing error made by a card issuer.
-/

/-!
## Choices made where the text is open

- "Billing error" is not defined in this section; the header takes it as given.
- If the error was made by both the retailer and the card issuer, or by someone else, the section does not shield either party here. The header allows only one error maker, so a shared error cannot be shown.
- Neither rule says who is liable; the section only removes liability from the party that did not make the error.
-/

namespace CaliforniaLaw.CIV.S1747_65

/-- Who made the billing error. P01, P02 -/
inductive ErrorMaker where
  /-- The retailer made the error. -/
  | retailer
  /-- The card issuer made the error. -/
  | cardIssuer
  /-- Someone else, or unknown. -/
  | other
  deriving DecidableEq, Repr

/-- A billing error on a credit card account. -/
structure Case where
  /-- Who made the billing error. P01, P02 -/
  errorMadeBy : ErrorMaker := .other
  deriving DecidableEq, Repr

/-- Is the card issuer shielded from liability for this billing error by this section? true = the section says not liable; false = the section does not shield it (liability is not decided here). -/
/- P01: "A card issuer shall not be liable for a billing error made by the retailer." -/
def cardIssuerNotLiable (c : Case) : Bool :=
  match c.errorMadeBy with
  | ErrorMaker.retailer => true
  | _ => false

/-- Is the retailer shielded from liability for this billing error by this section? true = the section says not liable; false = the section does not shield it (liability is not decided here). -/
/- P02: "A retailer shall not be liable for a billing error made by a card issuer." -/
def retailerNotLiable (c : Case) : Bool :=
  match c.errorMadeBy with
  | ErrorMaker.cardIssuer => true
  | _ => false

#guard cardIssuerNotLiable { errorMadeBy := .retailer } == true
#guard cardIssuerNotLiable { errorMadeBy := .cardIssuer } == false
#guard cardIssuerNotLiable { errorMadeBy := .other } == false
#guard cardIssuerNotLiable {} == false
#guard retailerNotLiable { errorMadeBy := .cardIssuer } == true
#guard retailerNotLiable { errorMadeBy := .retailer } == false
#guard retailerNotLiable { errorMadeBy := .other } == false
#guard retailerNotLiable {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- retailer error, issuer shielded (P01): issuer not liable for retailer's error
#guard (cardIssuerNotLiable {errorMadeBy := ErrorMaker.retailer} == true)

-- retailer error, retailer not shielded (P02): section only shields retailer from issuer errors
#guard (retailerNotLiable {errorMadeBy := ErrorMaker.retailer} == false)

-- issuer error, retailer shielded (P02): retailer not liable for issuer's error
#guard (retailerNotLiable {errorMadeBy := ErrorMaker.cardIssuer} == true)

-- issuer error, issuer not shielded (P01): section only shields issuer from retailer errors
#guard (cardIssuerNotLiable {errorMadeBy := ErrorMaker.cardIssuer} == false)

-- other maker, issuer not shielded (P01): error not made by retailer
#guard (cardIssuerNotLiable {errorMadeBy := ErrorMaker.other} == false)

-- other maker, retailer not shielded (P02): error not made by issuer
#guard (retailerNotLiable {errorMadeBy := ErrorMaker.other} == false)

-- default case issuer (P01): default maker is other
#guard (cardIssuerNotLiable {} == false)

-- default case retailer (P02): default maker is other
#guard (retailerNotLiable {} == false)

-- retailer error: exactly one shielded (P01 P02): only issuer shielded
#guard ((cardIssuerNotLiable {errorMadeBy := ErrorMaker.retailer} && !retailerNotLiable {errorMadeBy := ErrorMaker.retailer}) == true)

-- issuer error: exactly one shielded (P01 P02): only retailer shielded
#guard ((retailerNotLiable {errorMadeBy := ErrorMaker.cardIssuer} && !cardIssuerNotLiable {errorMadeBy := ErrorMaker.cardIssuer}) == true)

-- other: neither shielded (P01 P02): neither subdivision applies
#guard ((cardIssuerNotLiable {errorMadeBy := ErrorMaker.other} || retailerNotLiable {errorMadeBy := ErrorMaker.other}) == false)

-- shield is never mutual (P01 P02): maker of error is not shielded
#guard ((cardIssuerNotLiable {errorMadeBy := ErrorMaker.retailer} && retailerNotLiable {errorMadeBy := ErrorMaker.retailer}) == false)

end CaliforniaLaw.CIV.S1747_65

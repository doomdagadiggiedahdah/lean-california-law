/-!
# Commercial Code § 7203

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** A party to or purchaser for value in good faith of a document of title, other than a bill of lading, that relies upon the description of the goods in the document may recover from the issuer damages caused by the nonreceipt or misdescription of the goods, except to the extent that:

**P02** (1) the document conspicuously indicates that the issuer does not know whether all or part of the goods in fact were received or conform to the description, such as a case in which the description is in terms of marks or labels or kind, quantity, or condition, or the receipt or description is qualified by “contents, condition, and quality unknown,” “said to contain,” or words of similar import, if the indication is true; or

**P03** (2) the party or purchaser otherwise has notice of the nonreceipt or
misdescription.
-/

/-!
## Choices made where the text is open

- "in good faith" in P01 may attach only to "purchaser for value" or to both "party" and "purchaser"; the header folds both into one flag (isPartyOrGoodFaithPurchaser), so I used it as given.
- "to the extent that" means the excluded amounts are subtracted; I rely on the header's disjoint portion fields and floor the result at 0.
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'in good faith' may modify only 'purchaser for value' or also 'party'. The code folds both into one isPartyOrGoodFaithPurchaser flag, which leaves the choice to the user. That is acceptable.
- 'except to the extent that' is modelled as subtracting the excluded portions of the damages, with the portions assumed disjoint and saturating at 0. That is a fair reading of a partial rather than total bar.
-/

namespace CaliforniaLaw.COM.S7203

/-- A claim against an issuer of a document of title, from COM 7203. -/
structure Case where
  /-- P01: the document is a bill of lading (excluded from this section). -/
  isBillOfLading : Bool := false
  /-- P01: claimant is a party to the document, or a purchaser for value in good faith. -/
  isPartyOrGoodFaithPurchaser : Bool := false
  /-- P01: claimant relied on the description of the goods in the document. -/
  reliedOnDescription : Bool := false
  /-- Total damages caused by the nonreceipt or misdescription of goods, in cents. -/
  damagesCents : Nat := 0
  /-- (1) P02: the document conspicuously indicates the issuer does not know whether goods were received or conform. -/
  conspicuousDisclaimer : Bool := false
  /-- (1) P02: that indication is true. -/
  disclaimerTrue : Bool := false
  /-- (1) P02: part of the damages in cents that falls within the disclaimed uncertainty. -/
  disclaimedPortionCents : Nat := 0
  /-- (2) P03: the claimant otherwise has notice of the nonreceipt or misdescription. -/
  hasNotice : Bool := false
  /-- (2) P03: part of the damages in cents covered by that notice; disjoint from disclaimedPortionCents. -/
  noticePortionCents : Nat := 0
  deriving DecidableEq, Repr

/-- Damages in cents the claimant may recover from the issuer: 0 if not eligible, otherwise total
damages minus the portions excluded by (1) and (2) (not below 0). Does not cover other remedies. -/
/- P01: "A party to or purchaser for value in good faith of a document of title, other than a bill
of lading, that relies upon the description of the goods in the document may recover from the issuer
damages caused by the nonreceipt or misdescription of the goods, except to the extent that:"
P02: "(1) the document conspicuously indicates that the issuer does not know whether all or part of
the goods in fact were received or conform to the description ... if the indication is true; or"
P03: "(2) the party or purchaser otherwise has notice of the nonreceipt or misdescription."
Reading: "if the indication is true" qualifies exception (1) only. Excluded portions are subtracted
(saturating at 0). -/
def recoverableCents (c : Case) : Nat :=
  if c.isBillOfLading || !c.isPartyOrGoodFaithPurchaser || !c.reliedOnDescription then 0
  else
    let d := if c.conspicuousDisclaimer && c.disclaimerTrue then c.disclaimedPortionCents else 0
    let n := if c.hasNotice then c.noticePortionCents else 0
    c.damagesCents - d - n

#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000 } == 1000
#guard recoverableCents { isBillOfLading := true, isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000 } == 0
#guard recoverableCents { isPartyOrGoodFaithPurchaser := false, reliedOnDescription := true, damagesCents := 1000 } == 0
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := false, damagesCents := 1000 } == 0
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 300 } == 700
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000, conspicuousDisclaimer := true, disclaimerTrue := false, disclaimedPortionCents := 300 } == 1000
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000, conspicuousDisclaimer := false, disclaimerTrue := true, disclaimedPortionCents := 300 } == 1000
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000, hasNotice := true, noticePortionCents := 400 } == 600
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 1000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 300, hasNotice := true, noticePortionCents := 400 } == 300
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 700, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 300, hasNotice := true, noticePortionCents := 400 } == 0
#guard recoverableCents { isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 500, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 300, hasNotice := true, noticePortionCents := 400 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- eligible, no exceptions (P01): full damages
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000} == 100000)

-- bill of lading (P01): bills of lading excluded
#guard (recoverableCents {isBillOfLading := true, isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000} == 0)

-- not party or good-faith purchaser (P01): claimant class required
#guard (recoverableCents {reliedOnDescription := true, damagesCents := 100000} == 0)

-- did not rely (P01): reliance required
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, damagesCents := 100000} == 0)

-- true conspicuous disclaimer (P02): 100000 - 30000
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 30000} == 70000)

-- conspicuous disclaimer not true (P02): exception only if the indication is true
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimedPortionCents := 30000} == 100000)

-- true but inconspicuous disclaimer (P02): must conspicuously indicate
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, disclaimerTrue := true, disclaimedPortionCents := 30000} == 100000)

-- notice portion (P03): 100000 - 20000
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, hasNotice := true, noticePortionCents := 20000} == 80000)

-- notice portion set but no notice (P03): no notice, no exclusion
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, noticePortionCents := 20000} == 100000)

-- both exceptions (P02 P03): 100000 - 30000 - 20000
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 30000, hasNotice := true, noticePortionCents := 20000} == 50000)

-- exclusions exactly equal damages (P02 P03): 100000 - 60000 - 40000 = 0
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 60000, hasNotice := true, noticePortionCents := 40000} == 0)

-- exclusions exceed damages (P02 P03): not below 0
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 60000, hasNotice := true, noticePortionCents := 50000} == 0)

-- exclusions one under damages (P02 P03): 100000 - 99999 = 1
#guard (recoverableCents {isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimedPortionCents := 60000, disclaimerTrue := true, hasNotice := true, noticePortionCents := 39999} == 1)

-- bill of lading with exceptions (P01 P02): section does not apply
#guard (recoverableCents {isBillOfLading := true, isPartyOrGoodFaithPurchaser := true, reliedOnDescription := true, damagesCents := 100000, conspicuousDisclaimer := true, disclaimerTrue := true, disclaimedPortionCents := 30000} == 0)

end CaliforniaLaw.COM.S7203

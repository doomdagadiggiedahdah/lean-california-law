/-!
# Labor Code § 1410.5

Status: **passed**

## The law

Stats. 2022, Ch. 752, Sec. 4 (AB 1601, 2021-22 session). In force from 2023-01-01.

**P01** (a) A violation of subdivision (a) of Section 1410 shall be enforced through the provisions and remedies contained in Article 1 (commencing with Section 1400), including, but not limited to, Sections 1402, 1403, 1404, 1406, and 1407.

**P02** (b) A call center employer that is found liable for failing to provide the notice required under this article shall not also be liable for violations for failing to provide notice under Section 1401 under the same facts.
-/

/-!
## Choices made where the text is open

- "Under the same facts" is a legal question; I take it as the given Bool sameFacts.
- The bar only works one way (liability under this article bars 1401 liability). If 1401 liability is found first, nothing here says what follows.
-/

namespace CaliforniaLaw.LAB.S1410_5

/-- Facts about a call center employer's notice liability. -/
structure Case where
  /-- P02: the employer was found liable for failing to provide the notice required under this article (Article 1.5, Section 1410). -/
  liableForNoticeFailureUnderArticle : Bool := false
  /-- P02: the Section 1401 notice claim rests on the same facts as the liability found under this article. -/
  sameFacts : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer is barred from also being held liable for failing to give notice under Section 1401 (P02). Does NOT cover remedies or enforcement under Section 1410(a) (P01). -/
-- "A call center employer that is found liable for failing to provide the notice required under this
-- article shall not also be liable for violations for failing to provide notice under Section 1401 under
-- the same facts." Both conditions must hold.
def barredFrom1401Liability (c : Case) : Bool :=
  c.liableForNoticeFailureUnderArticle && c.sameFacts

#guard barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true }
#guard !barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := false }
#guard !barredFrom1401Liability { liableForNoticeFailureUnderArticle := false, sameFacts := true }
#guard !barredFrom1401Liability {}
#guard !barredFrom1401Liability { sameFacts := true }
#guard !barredFrom1401Liability { liableForNoticeFailureUnderArticle := true }
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true }) == true
#guard (barredFrom1401Liability {}) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- liable under article, same facts (P02): found liable under this article, so not also liable under 1401 on the same facts
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true } == true)

-- liable under article, different facts (P02): bar only applies under the same facts
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := false } == false)

-- not liable under article, same facts (P02): bar requires being found liable under this article
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := false, sameFacts := true } == false)

-- neither condition (defaults) (P02): no liability found, no bar
#guard (barredFrom1401Liability {} == false)

-- both true, decide form (P02): both conditions of P02 met
#guard (decide (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true } = true))

-- only liability, decide form (P02): same facts missing
#guard (decide (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true } = false))

-- only same facts, decide form (P02): liability under article missing
#guard (decide (barredFrom1401Liability { sameFacts := true } = false))

-- both false explicit (P02): no condition met
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := false, sameFacts := false } == false)

-- negation of both-true (P02): bar applies when both met
#guard ((!barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true }) == false)

-- different facts differs from same facts (P02): same-facts condition is decisive when liable under article
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true } != barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := false })

-- liability flag decisive (P02): liability under article is decisive when facts are the same
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := true, sameFacts := true } != barredFrom1401Liability { liableForNoticeFailureUnderArticle := false, sameFacts := true })

-- no bar without liability regardless of facts (P02): without liability under this article the bar never applies
#guard (barredFrom1401Liability { liableForNoticeFailureUnderArticle := false, sameFacts := false } == barredFrom1401Liability { liableForNoticeFailureUnderArticle := false, sameFacts := true })

end CaliforniaLaw.LAB.S1410_5

/-!
# Business and Professions Code § 17024

Status: **passed**

## The law

Stats. 1959, Ch. 1638. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** “Article or product” includes any article, product, commodity, thing of value, service or output of a service trade.

**P02** Motion picture films when licensed for exhibition to motion picture houses are not articles or products under this chapter.

**P03** Nothing in this chapter applies:

**P04** (1) To any service, article or product for which rates are established under the jurisdiction of the Public Utilities Commission of this State and sold or furnished by any public utility corporation, or installation and repair services rendered in connection
with any services, articles or products.

**P05** (2) To any service, article or product sold or furnished by a publicly owned public utility and upon which the rates would have been established under the jurisdiction of the Public Utilities Commission of this State if such service, article or product had been sold or furnished by a public utility corporation, or installation and repair services rendered in connection with any services, articles or products.
-/

/-!
## Choices made where the text is open

- P04/P05: "or installation and repair services rendered in connection with any services, articles or products" could mean any such services, or only those tied to PUC-rated ones; modelled via the header facts as given.
- A motion picture film not licensed to motion picture houses (e.g. sold to consumers) is treated as an ordinary article; the text does not say so expressly.
-/

/-!
## Points a checker marked as unclear or missing

- in P04/P05 the clause 'installation and repair services rendered in connection with any services, articles or products' is folded into the utility flags, so it only covers installation/repair tied to the utility items. Read literally, 'any' could exclude every installation/repair service. The code's narrower reading is a fair one, and the facts cannot tell the two apart.
- one Bool each stands for the two P04 elements (PUC-established rates AND sold by a public utility corporation) and the two P05 elements. The model cannot express a case where only one element holds.
-/

namespace CaliforniaLaw.BPC.S17024

/-- Facts about a thing sold or furnished (BPC 17024). -/
structure Case where
  /-- P01: the thing is an article, product, commodity, thing of value, service or output of a service trade. -/
  isArticleOrProductKind : Bool := false
  /-- P02: the thing is a motion picture film licensed for exhibition to motion picture houses. -/
  isLicensedMotionPictureFilm : Bool := false
  /-- P04: the service, article or product has rates established under the jurisdiction of the California Public Utilities Commission and is sold or furnished by a public utility corporation, or is installation or repair service in connection with such. -/
  utilityCorpPucRegulated : Bool := false
  /-- P05: the service, article or product is sold or furnished by a publicly owned public utility and would have had rates established under PUC jurisdiction if sold by a public utility corporation, or is installation or repair service in connection with such. -/
  publiclyOwnedUtilityWouldBePucRated : Bool := false
  deriving DecidableEq, Repr

/-- True when the thing is an "article or product" to which the chapter applies: it is of the P01 kind, is not a licensed motion picture film (P02), and is not excluded by P04 or P05. Does NOT say whether the chapter's other requirements are met. -/
-- P01: "'Article or product' includes any article, product, commodity, thing of value, service or output of a service trade."
-- P02: "Motion picture films when licensed for exhibition to motion picture houses are not articles or products under this chapter."
-- P03/P04: "Nothing in this chapter applies: (1) To any service, article or product for which rates are established under the jurisdiction of the Public Utilities Commission ..."
-- P05: "(2) To any service, article or product sold or furnished by a publicly owned public utility and upon which the rates would have been established ..."
-- Plainest reading: kind AND not film AND not P04 exclusion AND not P05 exclusion.
def chapterApplies (c : Case) : Bool :=
  c.isArticleOrProductKind && !c.isLicensedMotionPictureFilm
    && !c.utilityCorpPucRegulated && !c.publiclyOwnedUtilityWouldBePucRated

#guard chapterApplies { isArticleOrProductKind := true } == true
#guard chapterApplies {} == false
#guard chapterApplies { isArticleOrProductKind := true, isLicensedMotionPictureFilm := true } == false
#guard chapterApplies { isArticleOrProductKind := true, utilityCorpPucRegulated := true } == false
#guard chapterApplies { isArticleOrProductKind := true, publiclyOwnedUtilityWouldBePucRated := true } == false
#guard chapterApplies { isArticleOrProductKind := true, utilityCorpPucRegulated := true, publiclyOwnedUtilityWouldBePucRated := true } == false
#guard chapterApplies { utilityCorpPucRegulated := true } == false
#guard chapterApplies { isLicensedMotionPictureFilm := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain article (P01): article or product, no exclusion
#guard (chapterApplies {isArticleOrProductKind := true} == true)

-- not an article kind (P01): not within P01 definition
#guard (chapterApplies {isArticleOrProductKind := false} == false)

-- licensed motion picture film (P01 P02): licensed films are not articles or products
#guard (chapterApplies {isArticleOrProductKind := true, isLicensedMotionPictureFilm := true} == false)

-- PUC-rated utility corporation (P03 P04): P04 exclusion
#guard (chapterApplies {isArticleOrProductKind := true, utilityCorpPucRegulated := true} == false)

-- publicly owned utility (P03 P05): P05 exclusion
#guard (chapterApplies {isArticleOrProductKind := true, publiclyOwnedUtilityWouldBePucRated := true} == false)

-- both utility exclusions (P04 P05): excluded
#guard (chapterApplies {isArticleOrProductKind := true, utilityCorpPucRegulated := true, publiclyOwnedUtilityWouldBePucRated := true} == false)

-- film and utility (P02 P04): excluded twice
#guard (chapterApplies {isArticleOrProductKind := true, isLicensedMotionPictureFilm := true, utilityCorpPucRegulated := true} == false)

-- film and public utility (P02 P05): excluded twice
#guard (chapterApplies {isArticleOrProductKind := true, isLicensedMotionPictureFilm := true, publiclyOwnedUtilityWouldBePucRated := true} == false)

-- all exclusions (P02 P04 P05): excluded
#guard (chapterApplies {isArticleOrProductKind := true, isLicensedMotionPictureFilm := true, utilityCorpPucRegulated := true, publiclyOwnedUtilityWouldBePucRated := true} == false)

-- not kind, film (P01 P02): not article kind and excluded
#guard (chapterApplies {isLicensedMotionPictureFilm := true} == false)

-- not kind, utility (P01 P04): not article kind
#guard (chapterApplies {utilityCorpPucRegulated := true} == false)

-- not kind, public utility (P01 P05): not article kind
#guard (chapterApplies {publiclyOwnedUtilityWouldBePucRated := true} == false)

-- empty case (P01): nothing is an article
#guard (chapterApplies {} == false)

end CaliforniaLaw.BPC.S17024

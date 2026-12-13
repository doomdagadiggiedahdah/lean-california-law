/-!
# Business and Professions Code § 17531.5

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 9 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** It is unlawful for any person, firm, or corporation, in any newspaper, magazine, circular, form letter, or any open publication, published, distributed, or circulated in the State of California, including over the Internet, or on any billboard, card, label, or other advertising medium, or by means of any other advertising device, to advertise, call attention to, or give publicity to the sale of any merchandise, which merchandise is surplus materials as defined in the federal Surplus Property Act of 1944 (50 U.S.C.

**P02** App. Sec. 1622 et seq.), unless there is
conspicuously displayed directly in connection with the name and description of that merchandise and each specified article, unit, or part thereof, a direct and unequivocal statement, phrase, or word which will clearly indicate that the merchandise or each article, unit, or part thereof so advertised is or consists of surplus materials as defined in the federal Surplus Property Act of 1944.
-/

/-!
## Choices made where the text is open

- "Conspicuously", "directly in connection with", "clearly" and "unequivocal" are left to a court; the model trusts the three Bool facts as given.
- Read "unless" as attaching to the whole prohibition, so a compliant statement needs all three statement facts (clear, conspicuous and connected, covering each article/unit/part).
-/

/-!
## Points a checker marked as unclear or missing

- 'published, distributed, or circulated in the State of California' is folded into inCoveredMedium. Whether that geographic qualifier also governs billboards, labels and other devices is left to the person who sets the field.
- 'direct and unequivocal' and 'clearly indicate' are merged into hasClearSurplusStatement, and 'conspicuously' and 'directly in connection with the name and description' are merged into one field. Merging the conjuncts this way does not change any answer.
-/

namespace CaliforniaLaw.BPC.S17531_5

/-- One advertisement for merchandise (BPC 17531.5). -/
structure Case where
  /-- Whether the advertisement appears in a newspaper, magazine, circular, form letter, open publication distributed or circulated in California (including over the Internet), or on a billboard, card, label, other advertising medium or device (P01). -/
  inCoveredMedium : Bool := false
  /-- Whether the advertisement advertises, calls attention to, or publicizes the sale of merchandise (P01). -/
  advertisesSale : Bool := false
  /-- Whether the merchandise is surplus materials as defined in the federal Surplus Property Act of 1944 (P01, P02). -/
  merchandiseIsSurplus : Bool := false
  /-- Whether the ad has a statement, phrase or word that clearly and unequivocally indicates the merchandise is or consists of surplus materials as so defined (P02). -/
  hasClearSurplusStatement : Bool := false
  /-- Whether that statement is conspicuously displayed directly in connection with the name and description of the merchandise (P02). -/
  statementConspicuousAndDirectlyConnected : Bool := false
  /-- Whether the statement covers the merchandise and each specified article, unit, or part advertised (P02). -/
  statementCoversEachArticleUnitPart : Bool := false
  deriving DecidableEq, Repr

/-- True if the advertisement is unlawful under this section. Does not cover penalties or other laws. -/
/- "It is unlawful ... in any newspaper, magazine, ... or by means of any other advertising device, to advertise, call attention to, or give publicity to the sale of any merchandise, which merchandise is surplus materials ..., unless there is conspicuously displayed directly in connection with the name and description of that merchandise and each specified article, unit, or part thereof, a direct and unequivocal statement, phrase, or word which will clearly indicate that the merchandise ... is or consists of surplus materials"
   The "unless" attaches to the whole prohibition: unlawful only if all three statement conditions are not all met. -/
def isUnlawful (c : Case) : Bool :=
  c.inCoveredMedium && c.advertisesSale && c.merchandiseIsSurplus &&
    !(c.hasClearSurplusStatement && c.statementConspicuousAndDirectlyConnected &&
      c.statementCoversEachArticleUnitPart)

#guard !isUnlawful {}
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true }
#guard !isUnlawful { inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := true }
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := false }
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := false, statementCoversEachArticleUnitPart := true }
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := false, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := true }
#guard !isUnlawful { inCoveredMedium := false, advertisesSale := true, merchandiseIsSurplus := true }
#guard !isUnlawful { inCoveredMedium := true, advertisesSale := false, merchandiseIsSurplus := true }
#guard !isUnlawful { inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- surplus ad with no statement (P01 P02): surplus merchandise advertised without any surplus statement
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true} == true)

-- surplus ad with full compliant statement (P01 P02): the unless clause is met
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := true} == false)

-- statement not conspicuous (P02): statement must be conspicuously displayed directly in connection with the name and description
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementCoversEachArticleUnitPart := true} == true)

-- statement does not cover each article (P02): statement must cover each specified article, unit, or part
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := true} == true)

-- no clear statement though placement ok (P02): needs a direct and unequivocal statement clearly indicating surplus
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := true} == true)

-- only clear statement, nothing else (P02): not conspicuous and not covering each article
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true} == true)

-- merchandise not surplus (P01): section only reaches surplus materials
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true} == false)

-- not in covered medium (P01): prohibition is of advertising in the listed media or devices
#guard (isUnlawful {advertisesSale := true, merchandiseIsSurplus := true} == false)

-- no advertising of a sale (P01): must advertise, call attention to, or publicize the sale
#guard (isUnlawful {inCoveredMedium := true, merchandiseIsSurplus := true} == false)

-- nothing true (P01): no element met
#guard (isUnlawful {} == false)

-- not surplus, all statement flags (P01 P02): not surplus merchandise
#guard (isUnlawful {inCoveredMedium := true, advertisesSale := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := true} == false)

-- no sale advertised, all statement flags (P01 P02): no advertising of a sale and statement complies anyway
#guard (isUnlawful {inCoveredMedium := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true, statementConspicuousAndDirectlyConnected := true, statementCoversEachArticleUnitPart := true} == false)

-- not in medium, no statement (P01): outside covered media
#guard (isUnlawful {advertisesSale := true, merchandiseIsSurplus := true, hasClearSurplusStatement := true} == false)

end CaliforniaLaw.BPC.S17531_5

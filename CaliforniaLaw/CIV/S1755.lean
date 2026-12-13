/-!
# Civil Code § 1755

Status: **passed**

## The law

Stats. 1970, Ch. 1550. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Nothing in this title shall apply to the owners or employees of any advertising medium, including, but not limited to, newspapers, magazines, broadcast stations, billboards and transit ads, by whom any advertisement in violation of this title is published or disseminated, unless it is established that such owners or employees had knowledge of the deceptive methods, acts or practices declared to be unlawful by Section 1770.
-/

/-!
## Choices made where the text is open

- The exemption protects only a person who is an owner/employee of an ad medium and published the ad; for anyone else I return true (title applies), since this section gives no exemption to them.
- "had knowledge" must be "established"; I treat the header fact as already meaning established.
- Owner or employee of an advertising medium who did not publish or disseminate the advertisement (with or without knowledge): the exemption is framed around those "by whom" the ad is published, so it is unclear whether the title "applies" to them for that ad at all.
-/

/-!
## Points a checker marked as unclear or missing

- The model does not distinguish knowledge merely of the advertisement from knowledge of the deceptive practices declared unlawful by 1770; the single Boolean is defined as the latter, which is correct.
-/

namespace CaliforniaLaw.CIV.S1755

/-- Facts about a person or entity and an advertisement. -/
structure Case where
  /-- Person is an owner or employee of an advertising medium (newspaper, magazine, broadcast station, billboard, transit ad, etc.) (P01). -/
  ownerOrEmployeeOfAdMedium : Bool := false
  /-- That person published or disseminated the advertisement in violation of the title (P01). -/
  publishedOrDisseminatedAd : Bool := false
  /-- It is established that the owner/employee had knowledge of the deceptive methods, acts or practices declared unlawful by Section 1770 (P01). -/
  hadKnowledgeOfDeception : Bool := false
  deriving DecidableEq, Repr

/-- Whether this title applies to the person for that advertisement (true = the title applies; false = the exemption protects them). Does not cover remedies. -/
-- "Nothing in this title shall apply to the owners or employees of any advertising medium ... by
-- whom any advertisement in violation of this title is published or disseminated, unless it is
-- established that such owners or employees had knowledge of the deceptive methods, acts or practices"
def titleApplies (c : Case) : Bool :=
  let exempt := c.ownerOrEmployeeOfAdMedium && c.publishedOrDisseminatedAd
  !exempt || c.hadKnowledgeOfDeception

#guard titleApplies {} = true
#guard titleApplies { ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true } = false
#guard titleApplies { ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := true } = true
#guard titleApplies { ownerOrEmployeeOfAdMedium := true } = true
#guard titleApplies { publishedOrDisseminatedAd := true } = true
#guard titleApplies { hadKnowledgeOfDeception := true } = true
#guard titleApplies { ownerOrEmployeeOfAdMedium := true, hadKnowledgeOfDeception := true } = true
#guard titleApplies { publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary person (P01): not an ad medium owner or employee; exemption does not reach
#guard (titleApplies {} == true)

-- non-medium publisher without knowledge (P01): exemption only for owners/employees of an advertising medium
#guard (titleApplies {publishedOrDisseminatedAd := true} == true)

-- non-medium publisher with knowledge (P01): no exemption
#guard (titleApplies {publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := true} == true)

-- non-medium, knowledge only (P01): no exemption
#guard (titleApplies {hadKnowledgeOfDeception := true} == true)

-- ad medium publisher without knowledge (P01): exemption applies
#guard (titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true} == false)

-- ad medium publisher with knowledge (P01): knowledge established removes exemption
#guard (titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := true} == true)

-- ad medium no knowledge, decide form (P01): exemption applies
#guard (decide (titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := false} = false))

-- ad medium with knowledge, decide form (P01): unless knowledge established
#guard (decide (titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := true} = true))

-- exempt and knowing differ (P01): knowledge is decisive for medium publishers
#guard (titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true} != titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true, hadKnowledgeOfDeception := true})

-- non-medium, all else false, negated (P01): title applies to non-medium persons
#guard (!(titleApplies {ownerOrEmployeeOfAdMedium := false}) == false)

-- medium vs non-medium without knowledge (P01): only medium owners/employees exempt
#guard (titleApplies {publishedOrDisseminatedAd := true} != titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true})

-- ad medium publisher without knowledge, negated (P01): exemption applies
#guard (!(titleApplies {ownerOrEmployeeOfAdMedium := true, publishedOrDisseminatedAd := true}) == true)

end CaliforniaLaw.CIV.S1755

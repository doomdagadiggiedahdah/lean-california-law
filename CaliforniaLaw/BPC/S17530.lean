/-!
# Business and Professions Code § 17530

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 7 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** It is unlawful for any person, firm, corporation, or association, or any employee or agent therefor, to make or disseminate any statement or assertion of fact in a newspaper, circular, circular or form letter, or other publication published or circulated, including over the Internet, in any language in this state, concerning the extent, location, ownership, title, or other characteristic, quality, or attribute of any real estate located in this state or elsewhere, which is known to be untrue and which is made or disseminated with the intention of misleading.

**P02** Nothing in this section shall be construed to hold the publisher of any newspaper, or any job printer, liable for any publication herein referred to unless the publisher or printer has an interest, either as owner or agent, in the real estate so advertised.
-/

/-!
## Choices made where the text is open

- "In this state" could attach to the circulation of the publication only, or also to the making of the statement; I treat it as the publication being published or circulated in California, with real estate anywhere.
- A publisher or printer who also authored the statement (not merely publishing it) is treated as an ordinary person; the header has no separate fact for that.
-/

/-!
## Points a checker marked as unclear or missing

- the P02 carve-out is modeled as a single flag, isPublisherOrPrinterOnly, described as covering newspaper publishers and job printers. Whether a non-newspaper Internet publisher falls under it is left to whoever sets the flag. The text covers only 'the publisher of any newspaper, or any job printer'.
-/

namespace CaliforniaLaw.BPC.S17530

/-- Facts about one statement about real estate (P01, P02). -/
structure Case where
  /-- The statement is a statement or assertion of fact (P01). -/
  isStatementOfFact : Bool := false
  /-- It was made or disseminated in a newspaper, circular, form letter or other publication, including over the Internet, published or circulated in California, in any language (P01). -/
  publishedOrCirculatedInCalifornia : Bool := false
  /-- It concerns the extent, location, ownership, title, or other characteristic, quality or attribute of real estate in California or elsewhere (P01). -/
  concernsRealEstateAttribute : Bool := false
  /-- The speaker knew the statement was untrue (P01). -/
  knownUntrue : Bool := false
  /-- It was made or disseminated with the intention of misleading (P01). -/
  intentToMislead : Bool := false
  /-- The person is a newspaper publisher or job printer merely publishing/printing it (P02). -/
  isPublisherOrPrinterOnly : Bool := false
  /-- That publisher or printer has an interest, as owner or agent, in the advertised real estate (P02). -/
  publisherHasInterestInRealEstate : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's making or disseminating the statement is unlawful under this section (P01), taking into account the publisher/printer protection (P02).
Does NOT cover penalties or remedies. -/
/- P01: "It is unlawful for any person ... to make or disseminate any statement or assertion of
   fact in a newspaper, circular ... or other publication published or circulated, including
   over the Internet, in any language in this state, concerning the extent, location, ownership,
   title, or other characteristic, quality, or attribute of any real estate located in this
   state or elsewhere, which is known to be untrue and which is made or disseminated with the
   intention of misleading." All elements must hold.
   P02: "Nothing in this section shall be construed to hold the publisher of any newspaper, or
   any job printer, liable for any publication herein referred to unless the publisher or
   printer has an interest, either as owner or agent, in the real estate so advertised."
   So a publisher/printer without such an interest is not liable. -/
def isUnlawful (c : Case) : Bool :=
  c.isStatementOfFact && c.publishedOrCirculatedInCalifornia && c.concernsRealEstateAttribute &&
    c.knownUntrue && c.intentToMislead &&
    !(c.isPublisherOrPrinterOnly && !c.publisherHasInterestInRealEstate)

#guard isUnlawful ({} : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true } : Case) == true
#guard isUnlawful ({ publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true } : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true } : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, knownUntrue := true, intentToMislead := true } : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, intentToMislead := true } : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true } : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true, isPublisherOrPrinterOnly := true } : Case) == false
#guard isUnlawful ({ isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true, isPublisherOrPrinterOnly := true, publisherHasInterestInRealEstate := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): every element of P01
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true} == true)

-- not a statement of fact (P01): must be statement of fact
#guard (isUnlawful {isStatementOfFact := false, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true} == false)

-- not published in California (P01): must be published or circulated in this state
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := false, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true} == false)

-- not about real estate (P01): must concern real estate
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := false, knownUntrue := true, intentToMislead := true} == false)

-- not known untrue (P01): must be known to be untrue
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := false, intentToMislead := true} == false)

-- no intent to mislead (P01): must intend to mislead
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := false} == false)

-- publisher only, no interest (P01 P02): P02 protects publisher/printer without interest
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true, isPublisherOrPrinterOnly := true} == false)

-- publisher with interest (P01 P02): P02 exception does not apply when publisher has interest
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true, isPublisherOrPrinterOnly := true, publisherHasInterestInRealEstate := true} == true)

-- publisher with interest, not known untrue (P01 P02): P01 elements still needed
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := false, intentToMislead := true, isPublisherOrPrinterOnly := true, publisherHasInterestInRealEstate := true} == false)

-- interest flag without being publisher (P01): ordinary maker liable
#guard (isUnlawful {isStatementOfFact := true, publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true, intentToMislead := true, publisherHasInterestInRealEstate := true} == true)

-- nothing (P01): no elements
#guard (isUnlawful {} == false)

-- known untrue but innocent purpose and not fact (P01): missing statement of fact and intent
#guard (isUnlawful {publishedOrCirculatedInCalifornia := true, concernsRealEstateAttribute := true, knownUntrue := true} == false)

end CaliforniaLaw.BPC.S17530

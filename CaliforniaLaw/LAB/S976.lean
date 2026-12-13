/-!
# Labor Code § 976

Status: **passed**

## The law

Stats. 1970, Ch. 243. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No person shall publish or cause to be published any advertisement, solicitation or communication in any newspaper, poster or letter, offering employment as a salesman, broker or agent, whether as an employee or independent contractor, which advertisement, solicitation or communication (a) is willfully designed to mislead any person as to compensation or commissions which may be earned; or (b) falsely represents the compensation or commissions which may be earned.

**P02** This section shall not be applicable to any publisher of a newspaper, magazine, or other publication, who publishes an advertisement, solicitation or communication in good faith, without knowledge of its false, deceptive or misleading character.
-/

/-!
## Choices made where the text is open

- Does the publisher exemption need both good faith and lack of knowledge? The rule requires both (the text lists them together).
-/

/-!
## Points a checker marked as unclear or missing

- The code requires a publisher to show both good faith and lack of knowledge for the P02 exemption. 'without knowledge' could instead be read as explaining what 'good faith' means. Requiring both is a fair reading.
-/

namespace CaliforniaLaw.LAB.S976

/-- Facts about one published employment advertisement. -/
structure Case where
  /-- The person published or caused publication in a newspaper, poster or letter (P01). -/
  publishedInNewspaperPosterOrLetter : Bool := true
  /-- It offers employment as a salesman, broker or agent, employee or independent contractor (P01). -/
  offersSalesBrokerAgentWork : Bool := true
  /-- It is willfully designed to mislead as to compensation or commissions that may be earned (P01(a)). -/
  willfullyDesignedToMislead : Bool := false
  /-- It falsely represents the compensation or commissions that may be earned (P01(b)). -/
  falselyRepresentsCompensation : Bool := false
  /-- The person is a publisher of a newspaper, magazine or other publication (P02). -/
  isPublisher : Bool := false
  /-- The publisher published in good faith (P02). -/
  publishedInGoodFaith : Bool := false
  /-- The publisher lacked knowledge of the false, deceptive or misleading character (P02). -/
  lackedKnowledgeOfFalsity : Bool := false
  deriving DecidableEq, Repr

-- Helper: the publisher exemption.
-- "This section shall not be applicable to any publisher of a newspaper, magazine, or other
-- publication, who publishes an advertisement, solicitation or communication in good faith,
-- without knowledge of its false, deceptive or misleading character."
-- Reading: the publisher must have both acted in good faith and lacked knowledge.
def publisherExempt (c : Case) : Bool :=
  c.isPublisher && c.publishedInGoodFaith && c.lackedKnowledgeOfFalsity

/-- Whether the person violated the prohibition (P01), considering the publisher exemption (P02). Does NOT cover penalties. -/
-- "No person shall publish or cause to be published any advertisement, solicitation or
-- communication in any newspaper, poster or letter, offering employment as a salesman, broker or
-- agent, whether as an employee or independent contractor, which ... (a) is willfully designed to
-- mislead any person as to compensation or commissions which may be earned; or (b) falsely
-- represents the compensation or commissions which may be earned."
-- (a) or (b) alone is enough; both publication and offer conditions are required.
def violatesProhibition (c : Case) : Bool :=
  c.publishedInNewspaperPosterOrLetter && c.offersSalesBrokerAgentWork
    && (c.willfullyDesignedToMislead || c.falselyRepresentsCompensation)
    && !publisherExempt c

#guard violatesProhibition { willfullyDesignedToMislead := true } = true
#guard violatesProhibition { falselyRepresentsCompensation := true } = true
#guard violatesProhibition {} = false
#guard violatesProhibition { willfullyDesignedToMislead := true, falselyRepresentsCompensation := true } = true
#guard violatesProhibition { falselyRepresentsCompensation := true, publishedInNewspaperPosterOrLetter := false } = false
#guard violatesProhibition { falselyRepresentsCompensation := true, offersSalesBrokerAgentWork := false } = false
#guard violatesProhibition { falselyRepresentsCompensation := true, isPublisher := true, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := true } = false
#guard violatesProhibition { falselyRepresentsCompensation := true, isPublisher := true, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := false } = true
#guard violatesProhibition { falselyRepresentsCompensation := true, isPublisher := true, publishedInGoodFaith := false, lackedKnowledgeOfFalsity := true } = true
#guard violatesProhibition { falselyRepresentsCompensation := true, isPublisher := false, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- honest ad (P01): neither (a) nor (b)
#guard (violatesProhibition {} == false)

-- willfully misleading (P01): (a)
#guard (violatesProhibition {willfullyDesignedToMislead := true} == true)

-- false representation (P01): (b)
#guard (violatesProhibition {falselyRepresentsCompensation := true} == true)

-- both (P01): (a) and (b)
#guard (violatesProhibition {willfullyDesignedToMislead := true, falselyRepresentsCompensation := true} == true)

-- not published (P01): must publish in newspaper, poster or letter
#guard (violatesProhibition {publishedInNewspaperPosterOrLetter := false, falselyRepresentsCompensation := true} == false)

-- not sales work (P01): only salesman, broker or agent
#guard (violatesProhibition {offersSalesBrokerAgentWork := false, falselyRepresentsCompensation := true} == false)

-- publisher good faith no knowledge (P02): publisher exemption
#guard (violatesProhibition {falselyRepresentsCompensation := true, isPublisher := true, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := true} == false)

-- publisher knew (P02): exemption needs lack of knowledge
#guard (violatesProhibition {falselyRepresentsCompensation := true, isPublisher := true, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := false} == true)

-- publisher bad faith (P02): exemption needs good faith
#guard (violatesProhibition {falselyRepresentsCompensation := true, isPublisher := true, publishedInGoodFaith := false, lackedKnowledgeOfFalsity := true} == true)

-- non-publisher good faith (P02): exemption only for publishers
#guard (violatesProhibition {falselyRepresentsCompensation := true, isPublisher := false, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := true} == true)

-- publisher exempt from misleading ad (P01 P02): publisher without knowledge of misleading character
#guard (violatesProhibition {willfullyDesignedToMislead := true, isPublisher := true, publishedInGoodFaith := true, lackedKnowledgeOfFalsity := true} == false)

-- publisher of honest ad (P01 P02): no false content
#guard (violatesProhibition {isPublisher := true} == false)

-- publisher neither condition (P02): no good faith, knowledge not lacking
#guard (violatesProhibition {willfullyDesignedToMislead := true, isPublisher := true} == true)

end CaliforniaLaw.LAB.S976

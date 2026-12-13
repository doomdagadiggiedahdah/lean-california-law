/-!
# Business and Professions Code § 17533.5

Status: **passed**

## The law

Stats. 1945, Ch. 1144. In force from between 1945-01-01 and 1947-01-01 (exact day not in files).

**P01** It shall be unlawful for any person, firm, corporation or association to sell or offer for sale any surplus materials as defined in the Federal Surplus Property Act of 1944, being Chapter 479, Public Laws United States 457, approved October 3, 1944, if such person, firm, corporation or association does business, carries on or trades under or in any way uses in dealing with the public, directly or indirectly, any name which by reason of the inclusion of a word or words such as “Army,” “Navy,” “United States,” “Federal,” “treasury,” “procurement,” “G.I.,” or any others which connote the United States Government or its armed forces or
any of its departments or agencies, has a tendency to lead the purchasing public to believe, contrary to fact, that the establishment at which such materials are offered for sale has some official relationship to the United States Government or that all of the articles sold or offered for sale are such surplus materials or that the articles there sold are of higher quality and lower prices than those elsewhere obtainable; provided, however, that this section shall not prohibit the continued use of a trade name by an establishment which for three years prior to the effective date of this section has continually used such word or words as its trade name or as a portion thereof.
-/

/-!
## Choices made where the text is open

- The three misleading effects (official relationship, all articles surplus, higher quality and lower prices) are read as alternatives; any one is enough.
- The proviso is read as a full exemption when the establishment used the name continuously for the three years before the effective date, even if the name still misleads. The effective date is not in the text, so the three-year fact is taken as given.
- The proviso says "continued use of a trade name"; the header has one fact for it and does not say whether it covers a changed or added name. Possible missing fact.
- "Surplus materials as defined in the Federal Surplus Property Act of 1944" is not in this section, so it is taken as the given fact sellsSurplusMaterials.
-/

/-!
## Points a checker marked as unclear or missing

- the proviso protects only 'continued use of a trade name'. The model cannot distinguish an establishment that adopted a new or different name using those words from one continuing its grandfathered trade name.
- 'contrary to fact' is folded into the mislead* flags, so the caller must set them false when the belief is true.
-/

namespace CaliforniaLaw.BPC.S17533_5

/-- Facts about one seller (BPC 17533.5). -/
structure Case where
  /-- Sells or offers for sale surplus materials as defined in the Federal Surplus Property Act of 1944 (P01). -/
  sellsSurplusMaterials : Bool := false
  /-- Uses in dealing with the public a name including a word like "Army", "Navy", "United States", "Federal", "treasury", "procurement", "G.I." or another word connoting the US government, armed forces or agencies (P01). -/
  nameConnotesGovernment : Bool := false
  /-- The name tends to lead the public to believe, contrary to fact, that the establishment has an official relationship to the US Government (P01). -/
  misleadsOfficialRelationship : Bool := false
  /-- The name tends to lead the public to believe, contrary to fact, that all articles sold are such surplus materials (P01). -/
  misleadsAllSurplus : Bool := false
  /-- The name tends to lead the public to believe, contrary to fact, that articles are of higher quality and lower prices than elsewhere (P01). -/
  misleadsQualityPrice : Bool := false
  /-- The establishment continually used the word or words as its trade name or part of it for the three years before the section's effective date (P01 proviso). -/
  continuousUseThreeYearsBefore : Bool := false
  deriving DecidableEq, Repr

/-- True if the sale or offer is unlawful under this section (P01). Does NOT cover penalties. -/
/- P01: "It shall be unlawful for any person, firm, corporation or association to sell or offer for sale any
surplus materials ... if such person ... uses in dealing with the public ... any name which by reason of the
inclusion of a word or words such as "Army," "Navy," ... which connote the United States Government ...
has a tendency to lead the purchasing public to believe, contrary to fact, that the establishment ... has some
official relationship to the United States Government or that all of the articles sold or offered for sale are
such surplus materials or that the articles there sold are of higher quality and lower prices ...; provided,
however, that this section shall not prohibit the continued use of a trade name by an establishment which for
three years prior to the effective date of this section has continually used such word or words ..."
Reading: the three misleading effects are alternatives ("or"); any one suffices. The proviso removes the
prohibition entirely when it applies. -/
def isUnlawful (c : Case) : Bool :=
  c.sellsSurplusMaterials && c.nameConnotesGovernment
    && (c.misleadsOfficialRelationship || c.misleadsAllSurplus || c.misleadsQualityPrice)
    && !c.continuousUseThreeYearsBefore

#guard isUnlawful { sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsOfficialRelationship := true } == true
#guard isUnlawful { sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsAllSurplus := true } == true
#guard isUnlawful { sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsQualityPrice := true } == true
#guard isUnlawful { sellsSurplusMaterials := true, nameConnotesGovernment := true } == false
#guard isUnlawful { nameConnotesGovernment := true, misleadsOfficialRelationship := true } == false
#guard isUnlawful { sellsSurplusMaterials := true, misleadsOfficialRelationship := true } == false
#guard isUnlawful { sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsOfficialRelationship := true, continuousUseThreeYearsBefore := true } == false
#guard isUnlawful {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- official relationship misled (P01): all elements
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsOfficialRelationship := true} == true)

-- all-surplus misled (P01): second kind of misleading belief
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsAllSurplus := true} == true)

-- quality/price misled (P01): third kind of misleading belief
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsQualityPrice := true} == true)

-- no misleading tendency (P01): must tend to mislead
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true} == false)

-- not selling surplus (P01): must sell surplus materials
#guard (isUnlawful {sellsSurplusMaterials := false, nameConnotesGovernment := true, misleadsOfficialRelationship := true} == false)

-- name doesn't connote government (P01): name must include such word
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := false, misleadsOfficialRelationship := true} == false)

-- three-year grandfather (P01): proviso protects continued use
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsOfficialRelationship := true, continuousUseThreeYearsBefore := true} == false)

-- grandfather with all three misleading (P01): proviso
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsOfficialRelationship := true, misleadsAllSurplus := true, misleadsQualityPrice := true, continuousUseThreeYearsBefore := true} == false)

-- all three misleading, no grandfather (P01): all elements
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsOfficialRelationship := true, misleadsAllSurplus := true, misleadsQualityPrice := true} == true)

-- defaults (P01): nothing present
#guard (isUnlawful {} == false)

-- grandfather, quality misled (P01): proviso
#guard (isUnlawful {sellsSurplusMaterials := true, nameConnotesGovernment := true, misleadsQualityPrice := true, continuousUseThreeYearsBefore := true} == false)

-- not selling, grandfather irrelevant (P01): no sale of surplus materials
#guard (isUnlawful {nameConnotesGovernment := true, misleadsAllSurplus := true} == false)

end CaliforniaLaw.BPC.S17533_5

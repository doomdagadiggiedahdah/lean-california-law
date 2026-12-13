/-!
# Commercial Code § 2515

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** In furtherance of the adjustment of any claim or dispute

**P02** (a) Either party on reasonable notification to the other and for the purpose of ascertaining the facts and preserving evidence has the right to inspect, test and sample the goods including such of them as may be in the possession or control of the other; and

**P03** (b) The parties may agree to a third party inspection or survey to determine the conformity or condition of the goods and may agree that the findings shall be binding upon them in any subsequent litigation or adjustment.
-/

/-!
## Choices made where the text is open

- P01 ("In furtherance of the adjustment of any claim or dispute") is read as a condition on both (a) and (b). It could be read as applying to (a) only.
- What counts as "reasonable notification" is left to a court; I take the header's boolean as given.
- Nothing in the text limits the right to inspect, test and sample (for example destructive testing); not modelled.
- Third-party findings agreed to be binding but the inspection is not in furtherance of adjusting a claim or dispute: the section is silent, and the parties' agreement could bind them anyway, so this is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'in furtherance of the adjustment of any claim or dispute' is applied as a condition to both (a) and (b); thirdPartyFindingsBinding therefore requires inFurtheranceOfAdjustment. Reasonable reading of the lead-in.
- P03 says the parties 'may agree' findings are binding; the code makes binding effect depend on both agreements, which matches the text. Whether a binding agreement made outside a pending claim counts is not addressed by the section.
-/

namespace CaliforniaLaw.COM.S2515

/-- Facts about a claim or dispute over goods (P01-P03). -/
structure Case where
  /-- The inspection is in furtherance of the adjustment of a claim or dispute (P01). -/
  inFurtheranceOfAdjustment : Bool := false
  /-- The party seeking to inspect is a party to the claim or dispute (P02). -/
  isParty : Bool := false
  /-- The party gave the other party reasonable notification (P02). -/
  reasonableNotice : Bool := false
  /-- The purpose is ascertaining the facts and preserving evidence (P02). -/
  purposeFactsAndEvidence : Bool := false
  /-- The parties agreed to a third party inspection or survey of the goods (P03). -/
  agreedThirdPartyInspection : Bool := false
  /-- The parties also agreed the third party's findings are binding in later litigation or adjustment (P03). -/
  agreedFindingsBinding : Bool := false
  deriving DecidableEq, Repr

/-- True if a party has the right to inspect, test and sample the goods, including goods in the
other party's possession or control (P02). Does NOT cover the third-party agreement. -/
/- "In furtherance of the adjustment of any claim or dispute (a) Either party on reasonable
notification to the other and for the purpose of ascertaining the facts and preserving evidence
has the right to inspect, test and sample the goods including such of them as may be in the
possession or control of the other" -/
def hasInspectionRight (c : Case) : Bool :=
  c.inFurtheranceOfAdjustment && c.isParty && c.reasonableNotice && c.purposeFactsAndEvidence

/-- True if the third party's findings bind the parties in later litigation or adjustment (P03).
Does NOT cover whether the findings are correct. -/
/- "(b) The parties may agree to a third party inspection or survey to determine the conformity or
condition of the goods and may agree that the findings shall be binding upon them in any
subsequent litigation or adjustment."
The lead-in P01 is read as governing (b) too. Binding only if both agreements exist. -/
def thirdPartyFindingsBinding (c : Case) : Bool :=
  c.inFurtheranceOfAdjustment && c.agreedThirdPartyInspection && c.agreedFindingsBinding

#guard hasInspectionRight { inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := true }
#guard !hasInspectionRight { inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := false, purposeFactsAndEvidence := true }
#guard !hasInspectionRight { inFurtheranceOfAdjustment := true, isParty := false, reasonableNotice := true, purposeFactsAndEvidence := true }
#guard !hasInspectionRight { inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := false }
#guard !hasInspectionRight { inFurtheranceOfAdjustment := false, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := true }
#guard !hasInspectionRight {}
#guard thirdPartyFindingsBinding { inFurtheranceOfAdjustment := true, agreedThirdPartyInspection := true, agreedFindingsBinding := true }
#guard !thirdPartyFindingsBinding { inFurtheranceOfAdjustment := true, agreedThirdPartyInspection := true, agreedFindingsBinding := false }
#guard !thirdPartyFindingsBinding { inFurtheranceOfAdjustment := true, agreedThirdPartyInspection := false, agreedFindingsBinding := true }
#guard !thirdPartyFindingsBinding { inFurtheranceOfAdjustment := false, agreedThirdPartyInspection := true, agreedFindingsBinding := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all inspection conditions met (P01 P02): party, reasonable notice, proper purpose, in furtherance of adjustment
#guard (hasInspectionRight {inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := true} == true)

-- no reasonable notice (P02): right is on reasonable notification
#guard (hasInspectionRight {inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := false, purposeFactsAndEvidence := true} == false)

-- wrong purpose (P02): must be for ascertaining facts and preserving evidence
#guard (hasInspectionRight {inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := false} == false)

-- not a party (P02): right belongs to either party
#guard (hasInspectionRight {inFurtheranceOfAdjustment := true, isParty := false, reasonableNotice := true, purposeFactsAndEvidence := true} == false)

-- not in furtherance of adjustment (P01 P02): the right is given in furtherance of the adjustment of a claim or dispute
#guard (hasInspectionRight {inFurtheranceOfAdjustment := false, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := true} == false)

-- nothing (P02): no condition met
#guard (hasInspectionRight {} == false)

-- third party agreement does not give inspection right without notice (P02 P03): P02 right still needs reasonable notice
#guard (hasInspectionRight {inFurtheranceOfAdjustment := true, isParty := true, purposeFactsAndEvidence := true, agreedThirdPartyInspection := true, agreedFindingsBinding := true} == false)

-- third party inspection agreed and binding agreed (P01 P03): parties may agree findings bind them
#guard (thirdPartyFindingsBinding {inFurtheranceOfAdjustment := true, agreedThirdPartyInspection := true, agreedFindingsBinding := true} == true)

-- third party inspection agreed but not binding (P03): binding only if parties agree to it
#guard (thirdPartyFindingsBinding {inFurtheranceOfAdjustment := true, agreedThirdPartyInspection := true, agreedFindingsBinding := false} == false)

-- binding agreed but no third party inspection (P03): no third party findings to bind
#guard (thirdPartyFindingsBinding {inFurtheranceOfAdjustment := true, agreedThirdPartyInspection := false, agreedFindingsBinding := true} == false)

-- nothing agreed (P03): no agreement
#guard (thirdPartyFindingsBinding {inFurtheranceOfAdjustment := true} == false)

-- inspection right facts do not make findings binding (P02 P03): binding effect needs agreement under (b)
#guard (thirdPartyFindingsBinding {inFurtheranceOfAdjustment := true, isParty := true, reasonableNotice := true, purposeFactsAndEvidence := true} == false)

-- binding does not need notice (P03): (b) has no notice requirement
#guard (thirdPartyFindingsBinding {inFurtheranceOfAdjustment := true, reasonableNotice := false, agreedThirdPartyInspection := true, agreedFindingsBinding := true} == true)

end CaliforniaLaw.COM.S2515

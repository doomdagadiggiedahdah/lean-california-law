/-!
# Civil Code § 1742.6

Status: **passed**

## The law

Stats. 1982, Ch. 1320, Sec. 4. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Any charitable organization which conducts a sale or auction of fine art multiples shall be exempt from the disclosure requirements of this title if it posts in a conspicuous place, at the site of the sale or auction, a disclaimer of any knowledge of the information specified in Section 1744, and includes such a disclaimer in a catalogue, if any, distributed by the organization with respect to the sale or auction of fine art multiples.

**P02** If a charitable organization uses or employs an art dealer to conduct a sale or auction of fine art multiples, the art dealer shall be subject to all disclosure requirements otherwise required of an art dealer under this
title.
-/

/-!
## Choices made where the text is open

- P01: "includes such a disclaimer in a catalogue, if any" is read as: no catalogue distributed means no catalogue requirement.
- P02: the art dealer stays subject to disclosure whether or not the organization itself is exempt; the dealer rule needs only a charitable organization that uses a dealer.
- orgExempt when the charity uses an art dealer to conduct the sale: P02 puts the dealer under the disclosure rules but does not say whether the organization keeps its own exemption.
- dealerSubjectToDisclosure when the organization is not charitable but uses an art dealer: P02 does not apply, but the dealer may be subject to the title anyway.
- catalogueHasDisclaimer true while catalogueDistributed false: these facts contradict each other.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes the art dealer subject to disclosure but does not say the charity loses its own exemption. The code leaves orgExempt unaffected by usesArtDealer, which is a fair reading.
- the Case has no field for whether the organization actually 'conducts a sale or auction of fine art multiples'. It is assumed.
-/

namespace CaliforniaLaw.CIV.S1742_6

/-- Facts about one sale or auction of fine art multiples. -/
structure Case where
  /-- The seller/conductor of the sale or auction is a charitable organization (P01). -/
  isCharitableOrg : Bool := false
  /-- The organization posted, in a conspicuous place at the site, a disclaimer of any knowledge of the information specified in Section 1744 (P01). -/
  postedDisclaimerAtSite : Bool := false
  /-- The organization distributed a catalogue for the sale or auction (P01). -/
  catalogueDistributed : Bool := false
  /-- The distributed catalogue includes such a disclaimer (P01). -/
  catalogueHasDisclaimer : Bool := false
  /-- The organization uses or employs an art dealer to conduct the sale or auction (P02). -/
  usesArtDealer : Bool := false
  deriving DecidableEq, Repr

/-- True if the charitable organization is exempt from this title's disclosure requirements (P01). Does NOT cover the art dealer. -/
/- P01: "Any charitable organization which conducts a sale or auction of fine art multiples shall be exempt ... if it posts in a conspicuous place, at the site of the sale or auction, a disclaimer ..., and includes such a disclaimer in a catalogue, if any, distributed by the organization".
   "if any": the catalogue condition applies only when a catalogue was distributed. -/
def orgExempt (c : Case) : Bool :=
  c.isCharitableOrg && c.postedDisclaimerAtSite
    && (!c.catalogueDistributed || c.catalogueHasDisclaimer)

/-- True if an art dealer used by the charitable organization remains subject to all disclosure requirements of the title (P02). -/
/- P02: "If a charitable organization uses or employs an art dealer to conduct a sale or auction of fine art multiples, the art dealer shall be subject to all disclosure requirements otherwise required of an art dealer". -/
def dealerSubjectToDisclosure (c : Case) : Bool :=
  c.isCharitableOrg && c.usesArtDealer

#guard orgExempt { isCharitableOrg := true, postedDisclaimerAtSite := true } == true
#guard orgExempt { isCharitableOrg := true, postedDisclaimerAtSite := false } == false
#guard orgExempt { isCharitableOrg := true, postedDisclaimerAtSite := true, catalogueDistributed := true } == false
#guard orgExempt { isCharitableOrg := true, postedDisclaimerAtSite := true, catalogueDistributed := true, catalogueHasDisclaimer := true } == true
#guard orgExempt { isCharitableOrg := false, postedDisclaimerAtSite := true } == false
#guard orgExempt { postedDisclaimerAtSite := true, catalogueHasDisclaimer := true } == false
#guard dealerSubjectToDisclosure { isCharitableOrg := true, usesArtDealer := true } == true
#guard dealerSubjectToDisclosure { isCharitableOrg := true, usesArtDealer := false } == false
#guard dealerSubjectToDisclosure { isCharitableOrg := false, usesArtDealer := true } == false
#guard dealerSubjectToDisclosure { isCharitableOrg := true, usesArtDealer := true, postedDisclaimerAtSite := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- charity, posted, no catalogue (P01): catalogue disclaimer needed only if a catalogue is distributed
#guard (orgExempt {isCharitableOrg := true, postedDisclaimerAtSite := true, catalogueDistributed := false} == true)

-- charity, posted, catalogue with disclaimer (P01): both disclaimers
#guard (orgExempt {isCharitableOrg := true, postedDisclaimerAtSite := true, catalogueDistributed := true, catalogueHasDisclaimer := true} == true)

-- charity, posted, catalogue without disclaimer (P01): catalogue must include disclaimer
#guard (orgExempt {isCharitableOrg := true, postedDisclaimerAtSite := true, catalogueDistributed := true, catalogueHasDisclaimer := false} == false)

-- charity, not posted, no catalogue (P01): posting required
#guard (orgExempt {isCharitableOrg := true, postedDisclaimerAtSite := false, catalogueDistributed := false} == false)

-- charity, not posted, catalogue with disclaimer (P01): posting required
#guard (orgExempt {isCharitableOrg := true, postedDisclaimerAtSite := false, catalogueDistributed := true, catalogueHasDisclaimer := true} == false)

-- not charity, all disclaimers (P01): exemption only for charitable organizations
#guard (orgExempt {isCharitableOrg := false, postedDisclaimerAtSite := true, catalogueDistributed := true, catalogueHasDisclaimer := true} == false)

-- not charity, posted, no catalogue (P01): not charitable
#guard (orgExempt {isCharitableOrg := false, postedDisclaimerAtSite := true} == false)

-- dealer used by charity (P02): dealer subject to all disclosure requirements
#guard (dealerSubjectToDisclosure {isCharitableOrg := true, usesArtDealer := true} == true)

-- dealer used by charity that posted disclaimers (P02): org's disclaimers do not relieve the dealer
#guard (dealerSubjectToDisclosure {isCharitableOrg := true, usesArtDealer := true, postedDisclaimerAtSite := true, catalogueDistributed := true, catalogueHasDisclaimer := true} == true)

-- charity uses no dealer (P02): no art dealer used
#guard (dealerSubjectToDisclosure {isCharitableOrg := true, usesArtDealer := false, postedDisclaimerAtSite := true} == false)

-- charity uses no dealer, no disclaimers (P02): no art dealer used
#guard (dealerSubjectToDisclosure {isCharitableOrg := true, usesArtDealer := false} == false)

-- dealer used, charity posted, no catalogue (P02): dealer still subject
#guard (dealerSubjectToDisclosure {isCharitableOrg := true, usesArtDealer := true, postedDisclaimerAtSite := true, catalogueDistributed := false} == true)

end CaliforniaLaw.CIV.S1742_6

/-!
# Business and Professions Code § 17530.1

Status: **passed**

## The law

Stats. 1979, Ch. 763. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) It shall be unlawful for a person to recommend to a prospective trustor any person to serve as trustee with knowledge or having reason to believe that the proposed trustee is insolvent or is about to become insolvent.

**P02** For purposes of this section, “insolvent” means a person who has ceased to pay that person’s debts as they become due or whose liabilities exceed that person’s assets.

**P03** (b) The provisions of this section shall not apply to any trustee named in any deed of trust or mortgage which secures a
note or evidence of indebtedness on real property when such trustee acts solely in that capacity.
-/

/-!
## Choices made where the text is open

- P01: "insolvent or about to become insolvent" is read as the P02 definition plus the separate about-to-become flag; P02 defines only "insolvent".
- P03: the exemption is read as needing both the real-property deed/mortgage naming and acting solely as trustee.
- P01: the exemption is applied to the trustee whatever the recommender knew.
- P01: "reason to believe" is read as sufficient without the trustee actually being insolvent (as the header says).
-/

/-!
## Points a checker marked as unclear or missing

- P03 says the section 'shall not apply to any trustee named in' a real-property deed of trust or mortgage. The code reads this as exempting recommendations of such a trustee. It could also be read as protecting such a trustee only when that trustee is the one recommending.
- The code reads 'with knowledge' as requiring the trustee to actually be insolvent or about to become insolvent, while 'reason to believe' needs no actual insolvency. That is a fair reading.
- 'To a prospective trustor' is folded into recommendedTrustee and is not checked on its own.
-/

namespace CaliforniaLaw.BPC.S17530_1

/-- Facts about a person recommending a trustee to a prospective trustor (P01-P03). -/
structure Case where
  /-- The person recommended a trustee to a prospective trustor (P01). -/
  recommendedTrustee : Bool := false
  /-- The recommender actually knew the proposed trustee was insolvent or about to become insolvent (P01). -/
  recommenderKnew : Bool := false
  /-- The recommender had reason to believe the proposed trustee was insolvent or about to become insolvent (P01). -/
  recommenderHadReasonToBelieve : Bool := false
  /-- The trustee has ceased to pay that person's debts as they become due (P02). -/
  trusteeCeasedPayingDebts : Bool := false
  /-- The trustee's liabilities exceed its assets (P02). -/
  trusteeLiabilitiesExceedAssets : Bool := false
  /-- The trustee is about to become insolvent (P01). -/
  trusteeAboutToBecomeInsolvent : Bool := false
  /-- The trustee is named in a deed of trust or mortgage securing a note or evidence of indebtedness on real property (P03). -/
  trusteeNamedInRealPropertyDeedOfTrustOrMortgage : Bool := false
  /-- That trustee acts solely in that capacity (P03). -/
  trusteeActsSolelyAsTrustee : Bool := false
  deriving DecidableEq, Repr

-- (P02) "'insolvent' means a person who has ceased to pay that person's debts as they
-- become due or whose liabilities exceed that person's assets."
def trusteeInsolvent (c : Case) : Bool :=
  c.trusteeCeasedPayingDebts || c.trusteeLiabilitiesExceedAssets

-- (P01) "insolvent or is about to become insolvent"
def trusteeInsolventOrAbout (c : Case) : Bool :=
  trusteeInsolvent c || c.trusteeAboutToBecomeInsolvent

-- (P03) "shall not apply to any trustee named in any deed of trust or mortgage which
-- secures a note ... on real property when such trustee acts solely in that capacity."
def exempt (c : Case) : Bool :=
  c.trusteeNamedInRealPropertyDeedOfTrustOrMortgage && c.trusteeActsSolelyAsTrustee

/-- Whether the recommendation is unlawful under (a): 1 = unlawful, 0 = not. "Knew" requires the trustee actually to be insolvent or about to become so; "reason to believe" does not. Does NOT cover penalties. -/
-- (P01) "It shall be unlawful for a person to recommend to a prospective trustor any
-- person to serve as trustee with knowledge or having reason to believe that the proposed
-- trustee is insolvent or is about to become insolvent."
def recommendationUnlawful (c : Case) : Nat :=
  if c.recommendedTrustee && !(exempt c) &&
      ((c.recommenderKnew && trusteeInsolventOrAbout c) || c.recommenderHadReasonToBelieve)
  then 1 else 0

#guard recommendationUnlawful ({} : Case) = 0
#guard recommendationUnlawful { recommendedTrustee := true, recommenderKnew := true, trusteeCeasedPayingDebts := true } = 1
#guard recommendationUnlawful { recommendedTrustee := true, recommenderKnew := true } = 0
#guard recommendationUnlawful { recommendedTrustee := true, recommenderHadReasonToBelieve := true } = 1
#guard recommendationUnlawful { recommenderHadReasonToBelieve := true } = 0
#guard recommendationUnlawful { recommendedTrustee := true, recommenderKnew := true, trusteeLiabilitiesExceedAssets := true } = 1
#guard recommendationUnlawful { recommendedTrustee := true, recommenderKnew := true, trusteeAboutToBecomeInsolvent := true } = 1
#guard recommendationUnlawful { recommendedTrustee := true, recommenderHadReasonToBelieve := true, trusteeNamedInRealPropertyDeedOfTrustOrMortgage := true, trusteeActsSolelyAsTrustee := true } = 0
#guard recommendationUnlawful { recommendedTrustee := true, recommenderHadReasonToBelieve := true, trusteeNamedInRealPropertyDeedOfTrustOrMortgage := true } = 1
#guard recommendationUnlawful { recommendedTrustee := true, recommenderHadReasonToBelieve := true, trusteeActsSolelyAsTrustee := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no recommendation
#guard (recommendationUnlawful {} == 0)

-- knew, trustee stopped paying debts (P01 P02): insolvent by ceasing to pay debts, with knowledge
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderKnew := true, trusteeCeasedPayingDebts := true} == 1)

-- knew, liabilities exceed assets (P01 P02): insolvent by balance sheet
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderKnew := true, trusteeLiabilitiesExceedAssets := true} == 1)

-- knew, about to become insolvent (P01): about to become insolvent is covered
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderKnew := true, trusteeAboutToBecomeInsolvent := true} == 1)

-- knew but trustee solvent (P01): knowledge needs the trustee to actually be insolvent or about to be
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderKnew := true} == 0)

-- reason to believe, trustee solvent (P01): having reason to believe suffices
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderHadReasonToBelieve := true} == 1)

-- reason to believe and insolvent (P01 P02): reason to believe
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderHadReasonToBelieve := true, trusteeLiabilitiesExceedAssets := true} == 1)

-- insolvent but no knowledge or reason (P01): mental element missing
#guard (recommendationUnlawful {recommendedTrustee := true, trusteeCeasedPayingDebts := true, trusteeLiabilitiesExceedAssets := true} == 0)

-- no recommendation (P01): no recommendation to a trustor
#guard (recommendationUnlawful {recommenderKnew := true, recommenderHadReasonToBelieve := true, trusteeCeasedPayingDebts := true} == 0)

-- deed of trust trustee acting solely (P01 P03): (b) exemption
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderKnew := true, trusteeCeasedPayingDebts := true, trusteeNamedInRealPropertyDeedOfTrustOrMortgage := true, trusteeActsSolelyAsTrustee := true} == 0)

-- deed of trust trustee not acting solely (P01 P03): exemption needs acting solely in that capacity
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderKnew := true, trusteeCeasedPayingDebts := true, trusteeNamedInRealPropertyDeedOfTrustOrMortgage := true} == 1)

-- acts solely but not named (P01 P03): exemption needs being named in a real property deed of trust or mortgage
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderHadReasonToBelieve := true, trusteeActsSolelyAsTrustee := true} == 1)

-- reason to believe, exempt trustee (P01 P03): (b) exemption
#guard (recommendationUnlawful {recommendedTrustee := true, recommenderHadReasonToBelieve := true, trusteeNamedInRealPropertyDeedOfTrustOrMortgage := true, trusteeActsSolelyAsTrustee := true} == 0)

end CaliforniaLaw.BPC.S17530_1

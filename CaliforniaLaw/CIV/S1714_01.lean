/-!
# Civil Code § 1714.01

Status: **passed**

## The law

Stats. 2001, Ch. 893, Sec. 1 (AB 25, 2001-02 session). In force from 2002-01-01.

**P01** (a) Domestic partners shall be entitled to recover damages for negligent infliction of emotional distress to the same extent that spouses are entitled to do so under California law.

**P02** (b) For the purpose of this section, “domestic partners” has the meaning provided in Section 297 of the Family Code.
-/

/-!
## Choices made where the text is open

- "To the same extent that spouses are entitled" is modelled as a yes/no copy of the spouse's entitlement; the extent (amount, limits) is not modelled.
- The Family Code 297 definition is outside this section and is one yes/no field.
-/

/-!
## Points a checker marked as unclear or missing

- 'To the same extent' (P01) also covers the amount and scope of damages. The code models only whether recovery is allowed, and its doc says so.
-/

namespace CaliforniaLaw.CIV.S1714_01

/-- Facts about a claim for negligent infliction of emotional distress (CIV 1714.01). -/
structure Case where
  /-- The claimant is a "domestic partner" as defined in Family Code Section 297 (P02). The section leaves that definition to the Family Code, so it is one yes/no field. -/
  isDomesticPartnerUnderFamilyCode297 : Bool := false
  /-- Under California law other than this section, a spouse in the claimant's position would be entitled to recover damages for negligent infliction of emotional distress (P01). -/
  spouseWouldBeEntitled : Bool := false
  deriving DecidableEq, Repr

/- (a) "Domestic partners shall be entitled to recover damages for negligent infliction of emotional
distress to the same extent that spouses are entitled to do so under California law."
(b) ""domestic partners" has the meaning provided in Section 297 of the Family Code." -/
/-- Whether the claimant is entitled to recover damages for negligent infliction of emotional distress under this section (P01): true only if the claimant is a domestic partner and a spouse in the same position would be entitled. Does NOT cover the amount of damages or other elements of the claim. -/
def domesticPartnerEntitled (c : Case) : Bool :=
  c.isDomesticPartnerUnderFamilyCode297 && c.spouseWouldBeEntitled

#guard domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := true } == true
#guard domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true } == false
#guard domesticPartnerEntitled { spouseWouldBeEntitled := true } == false
#guard domesticPartnerEntitled {} == false
#guard domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := false, spouseWouldBeEntitled := false } == false
#guard domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := false } == false
#guard domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := false, spouseWouldBeEntitled := true } == false
#guard domesticPartnerEntitled { spouseWouldBeEntitled := true, isDomesticPartnerUnderFamilyCode297 := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- partner, spouse would recover (P01 P02): same extent as spouses
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := true } == true)

-- partner, spouse would not recover (P01): only to the same extent as spouses
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true } == false)

-- not a partner, spouse would recover (P02): not a domestic partner under FC 297
#guard (domesticPartnerEntitled { spouseWouldBeEntitled := true } == false)

-- neither (P01 P02): neither condition
#guard (domesticPartnerEntitled {} == false)

-- explicit false partner (P02): not a partner
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := false, spouseWouldBeEntitled := true } == false)

-- explicit false spouse (P01): spouse would not recover
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := false } == false)

-- partner status flips result (P01 P02): true vs false
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := true } != domesticPartnerEntitled { spouseWouldBeEntitled := true })

-- spouse rule flips result (P01): true vs false
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := true } != domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true })

-- decide form, both true (P01 P02): entitled
#guard (decide (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true, spouseWouldBeEntitled := true } = true))

-- decide form, neither (P01 P02): not entitled
#guard (decide (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := false, spouseWouldBeEntitled := false } = false))

-- non-partner equals neither (P02): both false
#guard (domesticPartnerEntitled { spouseWouldBeEntitled := true } == domesticPartnerEntitled {})

-- partner without spouse rule equals neither (P01): both false
#guard (domesticPartnerEntitled { isDomesticPartnerUnderFamilyCode297 := true } == domesticPartnerEntitled {})

end CaliforniaLaw.CIV.S1714_01

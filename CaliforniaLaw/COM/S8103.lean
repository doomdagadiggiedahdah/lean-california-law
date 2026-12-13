/-!
# Commercial Code § 8103

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 20 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A share or similar equity interest issued by a corporation, business trust, joint stock company, or similar entity is a security.

**P02** (b) An “investment company security” is a security. “Investment company security” means a share or similar equity interest issued by an entity that is registered as an investment company under the federal investment company laws, an interest in a unit investment trust that is so registered, or a face-amount certificate issued by a face-amount certificate company that is so registered.

**P03** Investment company security does not include an insurance policy or endowment policy or annuity contract issued by an insurance company.

**P04** (c) An interest in a partnership or limited liability company is not a security unless it is dealt in or traded on securities exchanges or in securities markets, its terms expressly provide that it is a security governed by this division, or it is an investment company security.

**P05** However, an interest in a partnership or limited liability company is a financial asset if it is held in a securities account.

**P06** (d) A writing that is a security certificate is governed by this division and not by Division 3 (commencing with Section 3101), even though it also meets the requirements of that division.

**P07** However, a negotiable instrument governed by Division 3 (commencing with Section 3101) is a financial asset if it is held in a securities account.

**P08** (e) An option or similar obligation issued by a clearing corporation to its participants is not a security, but is a financial asset.

**P09** (f) A commodity contract, as defined in paragraph (15) of subdivision (a) of Section 9102, is not a security or a financial asset.

**P10** (g) A document of title is not a financial asset unless subparagraph (C) of paragraph (9) of subdivision (a) of Section 8102 applies.

**P11** (h) A controllable account, controllable electronic record, or controllable payment intangible is not a financial asset unless subparagraph (C) of paragraph (9) of subdivision (a) of Section 8102 applies.
-/

/-!
## Choices made where the text is open

- Is a security (P01, P02) also a financial asset? This section does not say; read yes via Section 8102(a)(9)(A), which is outside this section.
- Can an insurance product (P03) be a financial asset, for example by express agreement or by being held in a securities account? Read as no, since the header gives no fact for it.
- Document of title and controllable records: read as not securities, since the section only speaks of financial asset status.
- A security certificate (P06) is governed by this division rather than Division 3. Not modelled; the header already separates negotiable instruments that are not security certificates.
- Does a negotiable instrument that is also a security certificate count as a security? Read as no, because the header kind excludes security certificates.
- Header gap: no field says whether an insurance product or negotiable instrument is held under an express agreement under 8102(a)(9)(C). Only document of title and controllable records use that fact.
- Whether an insurance policy, endowment policy or annuity contract is a security or financial asset: P03 only says it is not an investment company security.
- Whether a negotiable instrument is a security, or a financial asset when not held in a securities account: the section does not say.
- Whether a document of title or controllable record is a security: the section speaks only to financial asset status.
- Whether a corporate share, investment company security, or LLC interest not held in a securities account is a financial asset: the section does not say.
- Kind "other": results depend on definitions in Section 8102 that are not in this section.
-/

/-!
## Points a checker marked as unclear or missing

- P03 — the section only says insurance policies, endowment policies and annuity contracts are not investment company securities. The code goes further and sets isSecurity and isFinancialAsset to false for insuranceProduct. The section does not require either answer, so this is a defensible default, not a contradiction.
- P04 — a partnership/LLC interest that is an investment company security has to be entered as Kind.investmentCompanySecurity, because partnershipOrLlcInterest has no ICS flag. Entered that way, the answer is correct.
- P06 — the rule that a security certificate is governed by Division 8 and not Division 3 is not modelled. It concerns which division governs, not whether the item is a security or financial asset, so no output changes.
-/

namespace CaliforniaLaw.COM.S8103

/-- What kind of thing the item is (COM 8103). -/
inductive Kind where
  /-- A share or similar equity interest issued by a corporation, business trust, joint stock company, or similar entity (P01). -/
  | corporateEquity
  /-- A share or equity interest in an entity registered as an investment company, an interest in a registered unit investment trust, or a face-amount certificate issued by a registered face-amount certificate company (P02). -/
  | investmentCompanySecurity
  /-- An insurance policy, endowment policy, or annuity contract issued by an insurance company (P03). -/
  | insuranceProduct
  /-- An interest in a partnership or limited liability company, not otherwise an investment company security (P04). -/
  | partnershipOrLlcInterest
  /-- A negotiable instrument governed by Division 3 that is not a security certificate (P07). -/
  | negotiableInstrument
  /-- An option or similar obligation issued by a clearing corporation to its participants (P08). -/
  | clearingCorporationOption
  /-- A commodity contract as defined in Section 9102(a)(15) (P09). -/
  | commodityContract
  /-- A document of title (P10). -/
  | documentOfTitle
  /-- A controllable account, controllable electronic record, or controllable payment intangible (P11). -/
  | controllableRecord
  /-- Anything else (P01-P11). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one item (COM 8103). -/
structure Case where
  /-- The kind of item. -/
  kind : Kind := Kind.other
  /-- The item is dealt in or traded on securities exchanges or securities markets (P04). -/
  tradedOnExchangesOrMarkets : Bool := false
  /-- The item's terms expressly provide that it is a security governed by this division (P04). -/
  termsSayGovernedSecurity : Bool := false
  /-- The item is held in a securities account (P05, P07). -/
  heldInSecuritiesAccount : Bool := false
  /-- The securities intermediary expressly agreed that the property is treated as a financial asset under Section 8102(a)(9)(C) (P10, P11). -/
  expressAgreementFinancialAsset : Bool := false
  /-- For kind other: the item meets the general definition of security in Section 8102(a)(15) (P01-P11). -/
  meetsGeneralSecurityDefinition : Bool := false
  /-- For kind other: the item meets the general definition of financial asset in Section 8102(a)(9)(A) or (B) (P01-P11). -/
  meetsGeneralFinancialAssetDefinition : Bool := false
  deriving DecidableEq, Repr

/-- True if the item is a security under this section. Does not cover other laws. -/
-- (a) "A share or similar equity interest issued by a corporation, business trust, joint
-- stock company, or similar entity is a security."
-- (b) "An 'investment company security' is a security." Insurance, endowment policies and
-- annuity contracts are not investment company securities (P03); read as not securities.
-- (c) "An interest in a partnership or limited liability company is not a security unless
-- it is dealt in or traded on securities exchanges or in securities markets, its terms
-- expressly provide that it is a security governed by this division, or it is an
-- investment company security." (The partnership kind excludes investment company securities.)
-- (d) a negotiable instrument that is not a security certificate: not a security.
-- (e) "An option or similar obligation issued by a clearing corporation to its participants
-- is not a security". (f) "A commodity contract ... is not a security".
-- Document of title and controllable records: the section does not make them securities; false.
def isSecurity (c : Case) : Bool :=
  match c.kind with
  | Kind.corporateEquity => true
  | Kind.investmentCompanySecurity => true
  | Kind.insuranceProduct => false
  | Kind.partnershipOrLlcInterest => c.tradedOnExchangesOrMarkets || c.termsSayGovernedSecurity
  | Kind.negotiableInstrument => false
  | Kind.clearingCorporationOption => false
  | Kind.commodityContract => false
  | Kind.documentOfTitle => false
  | Kind.controllableRecord => false
  | Kind.other => c.meetsGeneralSecurityDefinition

/-- True if the item is a financial asset under this section. Does not cover other laws. -/
-- (c) "an interest in a partnership or limited liability company is a financial asset if it
-- is held in a securities account." (d) "a negotiable instrument governed by Division 3 ...
-- is a financial asset if it is held in a securities account." (e) clearing corporation
-- option "is not a security, but is a financial asset." (f) "A commodity contract ... is not
-- a security or a financial asset." (g) "A document of title is not a financial asset unless
-- subparagraph (C) of paragraph (9) of subdivision (a) of Section 8102 applies." (h) same for
-- controllable records. Securities are read as financial assets (Section 8102(a)(9)(A)).
def isFinancialAsset (c : Case) : Bool :=
  match c.kind with
  | Kind.corporateEquity => isSecurity c
  | Kind.investmentCompanySecurity => isSecurity c
  | Kind.insuranceProduct => false
  | Kind.partnershipOrLlcInterest => isSecurity c || c.heldInSecuritiesAccount
  | Kind.negotiableInstrument => c.heldInSecuritiesAccount
  | Kind.clearingCorporationOption => true
  | Kind.commodityContract => false
  | Kind.documentOfTitle => c.expressAgreementFinancialAsset
  | Kind.controllableRecord => c.expressAgreementFinancialAsset
  | Kind.other => isSecurity c || c.meetsGeneralFinancialAssetDefinition

#guard isSecurity { kind := Kind.corporateEquity }
#guard isSecurity { kind := Kind.investmentCompanySecurity }
#guard !(isSecurity { kind := Kind.insuranceProduct })
#guard !(isSecurity { kind := Kind.partnershipOrLlcInterest })
#guard isSecurity { kind := Kind.partnershipOrLlcInterest, tradedOnExchangesOrMarkets := true }
#guard isSecurity { kind := Kind.partnershipOrLlcInterest, termsSayGovernedSecurity := true }
#guard !(isSecurity { kind := Kind.partnershipOrLlcInterest, heldInSecuritiesAccount := true })
#guard isFinancialAsset { kind := Kind.partnershipOrLlcInterest, heldInSecuritiesAccount := true }
#guard !(isFinancialAsset { kind := Kind.partnershipOrLlcInterest })
#guard isFinancialAsset { kind := Kind.negotiableInstrument, heldInSecuritiesAccount := true }
#guard !(isFinancialAsset { kind := Kind.negotiableInstrument })
#guard !(isSecurity { kind := Kind.clearingCorporationOption })
#guard isFinancialAsset { kind := Kind.clearingCorporationOption }
#guard !(isFinancialAsset { kind := Kind.commodityContract, heldInSecuritiesAccount := true, expressAgreementFinancialAsset := true })
#guard !(isFinancialAsset { kind := Kind.documentOfTitle })
#guard isFinancialAsset { kind := Kind.documentOfTitle, expressAgreementFinancialAsset := true }
#guard !(isFinancialAsset { kind := Kind.controllableRecord, heldInSecuritiesAccount := true })
#guard isFinancialAsset { kind := Kind.controllableRecord, expressAgreementFinancialAsset := true }
#guard isFinancialAsset { kind := Kind.corporateEquity }
#guard isSecurity { meetsGeneralSecurityDefinition := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- corporate share is a security (P01): a share issued by a corporation is a security
#guard (isSecurity {kind := Kind.corporateEquity} == true)

-- investment company security is a security (P02): an investment company security is a security
#guard (isSecurity {kind := Kind.investmentCompanySecurity} == true)

-- LLC interest, not traded, no terms (P04): not a security unless one of the listed conditions
#guard (isSecurity {kind := Kind.partnershipOrLlcInterest} == false)

-- LLC interest traded on exchanges (P04): dealt in or traded on securities exchanges or markets
#guard (isSecurity {kind := Kind.partnershipOrLlcInterest, tradedOnExchangesOrMarkets := true} == true)

-- LLC interest whose terms say it is a security (P04): terms expressly provide it is a security governed by this division
#guard (isSecurity {kind := Kind.partnershipOrLlcInterest, termsSayGovernedSecurity := true} == true)

-- LLC interest held in securities account: not a security (P04 P05): holding in an account makes it a financial asset, not a security
#guard (isSecurity {kind := Kind.partnershipOrLlcInterest, heldInSecuritiesAccount := true} == false)

-- LLC interest held in securities account: financial asset (P05): financial asset if held in a securities account
#guard (isFinancialAsset {kind := Kind.partnershipOrLlcInterest, heldInSecuritiesAccount := true} == true)

-- negotiable instrument held in securities account (P07): financial asset if held in a securities account
#guard (isFinancialAsset {kind := Kind.negotiableInstrument, heldInSecuritiesAccount := true} == true)

-- clearing corporation option: not a security (P08): is not a security
#guard (isSecurity {kind := Kind.clearingCorporationOption} == false)

-- clearing corporation option traded: still not a security (P08): P08 says it is not a security, without exception
#guard (isSecurity {kind := Kind.clearingCorporationOption, tradedOnExchangesOrMarkets := true, termsSayGovernedSecurity := true} == false)

-- clearing corporation option: financial asset (P08): is a financial asset
#guard (isFinancialAsset {kind := Kind.clearingCorporationOption} == true)

-- commodity contract: not a security (P09): not a security
#guard (isSecurity {kind := Kind.commodityContract, tradedOnExchangesOrMarkets := true} == false)

-- commodity contract in account with agreement: not a financial asset (P09): not a financial asset, without exception
#guard (isFinancialAsset {kind := Kind.commodityContract, heldInSecuritiesAccount := true, expressAgreementFinancialAsset := true} == false)

-- document of title, no agreement (P10): not a financial asset unless 8102(a)(9)(C) applies
#guard (isFinancialAsset {kind := Kind.documentOfTitle, heldInSecuritiesAccount := true} == false)

-- document of title with express agreement (P10): 8102(a)(9)(C) applies
#guard (isFinancialAsset {kind := Kind.documentOfTitle, expressAgreementFinancialAsset := true} == true)

-- controllable record, no agreement (P11): not a financial asset unless 8102(a)(9)(C) applies
#guard (isFinancialAsset {kind := Kind.controllableRecord, heldInSecuritiesAccount := true} == false)

-- controllable record with express agreement (P11): 8102(a)(9)(C) applies
#guard (isFinancialAsset {kind := Kind.controllableRecord, expressAgreementFinancialAsset := true} == true)

-- LLC interest traded and held: both (P04 P05): security because traded; financial asset because held in a securities account
#guard ((isSecurity {kind := Kind.partnershipOrLlcInterest, tradedOnExchangesOrMarkets := true, heldInSecuritiesAccount := true} && isFinancialAsset {kind := Kind.partnershipOrLlcInterest, tradedOnExchangesOrMarkets := true, heldInSecuritiesAccount := true}) == true)

end CaliforniaLaw.COM.S8103

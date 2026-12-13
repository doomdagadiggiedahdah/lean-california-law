/-!
# Code of Civil Procedure § 116.230

Status: **passed**

## The law

Stats. 2007, Ch. 738, Sec. 3 (AB 1248, 2007-08 session). In force from 2008-01-01.

**P01** (a) In a small claims case, the clerk of the court shall charge and collect only those fees authorized under this chapter.

**P02** (b) If the party filing a claim has filed 12 or fewer small claims in the state within the previous 12 months, the filing fee is the following:

**P03** (1) Thirty dollars ($30) if the amount of the
demand is one thousand five hundred dollars ($1,500) or less.

**P04** (2) Fifty dollars ($50) if the amount of the demand is more than one thousand five hundred dollars ($1,500) but less than or equal to five thousand dollars ($5,000).

**P05** (3) Seventy-five dollars ($75) if the amount of the demand is more than five thousand dollars ($5,000).

**P06** (c) If the party has filed more than 12 other small claims in the state within the previous 12 months, the filing fee is one hundred dollars ($100).

**P07** (d) (1) If, after having filed a claim and paid the required fee under paragraph (1) of subdivision (b), a party files an amended claim or amendment to a claim that raises the amount of the demand so that the filing fee under paragraph (2) of subdivision (b)
would be charged, the filing fee for the amended claim or amendment is twenty dollars ($20).

**P08** (2) If, after having filed a claim and paid the required fee under paragraph (2) of subdivision (b), a party files an amended claim or amendment to a claim that raises the amount of the demand so that the filing fee under paragraph (3) of subdivision (b) would be charged, the filing fee for the amended claim or amendment is twenty-five dollars ($25).

**P09** (3) If, after having filed a claim and paid the required fee under paragraph (1) of subdivision (b), a party files an amended claim or amendment to a claim that raises the amount of the demand so that the filing fee under paragraph (3) of subdivision (b) would be charged, the filing fee for the amended claim or amendment is forty-five dollars ($45).

**P10** (4) The additional fees paid
under this subdivision are due upon filing.

**P11** The court shall not reimburse a party if the party’s claim is amended to demand a lower amount that falls within the range for a filing fee lower than that originally paid.

**P12** (e) Each party filing a claim shall file a declaration with the claim stating whether that party has filed more than 12 other small claims in the state within the last 12 months.

**P13** (f) The clerk of the court shall deposit fees collected under this section into a bank account established for this purpose by the Administrative Office of the Courts and maintained under rules adopted by or trial court financial policies and procedures authorized by the Judicial Council under subdivision (a) of Section 77206 of the Government Code.

**P14** The deposits shall be made as required under Section 68085.1 of the Government Code and trial court financial policies and procedures authorized
by the Judicial Council.

**P15** (g) (1) The Administrative Office of the Courts shall distribute six dollars ($6) of each thirty-dollar ($30) fee, eight dollars ($8) of each fifty-dollar ($50) fee, ten dollars ($10) of each seventy-five-dollar ($75) fee, and fourteen dollars ($14) of each one hundred-dollar ($100) fee collected under subdivision (b) or (c) to a special account in the county in which the court is located to be used for the small claims advisory services described in Section 116.940, or, if the small claims advisory services are administered by the court, to the court.

**P16** The Administrative Office of the Courts shall also distribute two dollars ($2) of each seventy-five-dollar ($75) fee collected under subdivision (b) to the law library fund in the county in which the court is located.

**P17** (2) From the fees collected under subdivision (d), the Administrative
Office of the Courts shall distribute two dollars ($2) to the law library fund in the county in which the court is located, and three dollars ($3) to the small claims advisory services described in Section 116.940, or, if the small claims advisory services are administered by the court, to the court.

**P18** (3) Records of these moneys shall be available from the Administrative Office of the Courts for inspection by the public on request.

**P19** (4) Nothing in this section precludes the court or county from contracting with a third party to provide small claims advisory services as described in Section 116.940.

**P20** (h) The remainder of the fees collected under subdivisions (b), (c), and (d) shall be transmitted monthly to the Controller for deposit in the Trial Court Trust Fund.

**P21** (i) All money distributed under this section to be used for small claims advisory services shall be used only for providing those services as described in Section 116.940.

**P22** Nothing in this section shall preclude the county or the court from procuring other funding to comply with the requirements of Section 116.940.
-/

/-!
## Choices made where the text is open

- Does "12 or fewer small claims" in (b) count the claim being filed, while (c) says "more than 12 other"? The header reads both against the count of other claims; I followed that.
- The $2 law library share for a $75 fee: I treat it as separate from the $10 advisory share, with the rest going to the Trial Court Trust Fund.
- Amendment fee when the party's original fee was $100: the section is silent, so I charge 0 as the header says.
- Amendment raising the demand when the original filing was in the $30 tier and the new demand is in the same tier: no fee (not stated, read as no fee).
- Subdivision (b) says "12 or fewer small claims" while (c) says "more than 12 other small claims"; whether the claim being filed is counted in (b) is unclear. Tests rely on the header's reading of both against the count of other claims.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says '12 or fewer small claims' while P06 and P12 say 'more than 12 other small claims'. If P02 counted the current claim, a party with exactly 12 others would fall under neither. The code reads both against the count of other claims, which is a fair reading.
- The case holds only one amendment. The tier after an earlier amendment cannot be expressed, and neither can an amendment fee when the original fee was $100 (no fee is given under (d), so 0 is consistent).
-/

namespace CaliforniaLaw.CCP.S116_230

/-- Facts about one small claims filing (CCP 116.230). -/
structure Case where
  /-- Number of OTHER small claims (not counting this one) the filing party filed in California within the previous 12 months, as of this filing; for an original claim this is the declared count (P12). "12 or fewer" in (b) and "more than 12 other" in (c) are both read against this count. P02, P06 -/
  otherClaimsLast12Months : Nat := 0
  /-- Amount of the demand in cents (for an amendment, the new demand). P03-P05 -/
  demandCents : Nat := 0
  /-- None if this is an original claim. If this is an amended claim or amendment, the demand in cents on which the original filing fee was paid. Only a single amendment of an original claim is modeled; the fee is read from the original demand, not from earlier amendments. P07-P09 -/
  originalDemandCents : Option Nat := none
  /-- For an amendment: the original fee was paid under subdivision (b) (the party then had 12 or fewer other claims). False if the original fee was the $100 fee under (c); then subdivision (d) charges nothing. Ignored for original claims. P07-P09 -/
  originalFeePaidUnderB : Bool := true
  deriving DecidableEq, Repr

/-- Helper: fee tier of a demand in cents: 1 up to $1,500, 2 up to $5,000, else 3. -/
def feeTier (demand : Nat) : Nat :=
  if Nat.ble demand 150000 then 1 else if Nat.ble demand 500000 then 2 else 3

/-- Fee in cents due on this filing. Original claim: $30/$50/$75 by demand ($1,500 and $5,000 limits) if 12 or fewer other claims, $100 if more than 12. Amendment, only if originalFeePaidUnderB: $20 (original tier 1 to new tier 2), $25 (2 to 3), $45 (1 to 3). 0 if the amendment does not raise the tier, or the original fee was the $100 fee (no refund on lowering). -/
-- (b) "If the party filing a claim has filed 12 or fewer small claims ... the filing fee is:
-- (1) Thirty dollars ($30) if the amount of the demand is $1,500 or less. (2) Fifty dollars
-- ($50) if ... more than $1,500 but less than or equal to $5,000. (3) Seventy-five dollars
-- ($75) if ... more than $5,000."
-- (c) "If the party has filed more than 12 other small claims ... one hundred dollars ($100)."
-- (d) amendments raising the tier: $20 (1 to 2), $25 (2 to 3), $45 (1 to 3). "The court
-- shall not reimburse a party if the party's claim is amended to demand a lower amount ..."
def filingFeeCents (c : Case) : Nat :=
  match c.originalDemandCents with
  | none =>
    if Nat.ble c.otherClaimsLast12Months 12 then
      (match feeTier c.demandCents with
       | 1 => 3000
       | 2 => 5000
       | _ => 7500)
    else 10000
  | some o =>
    if c.originalFeePaidUnderB then
      (match feeTier o, feeTier c.demandCents with
       | 1, 2 => 2000
       | 2, 3 => 2500
       | 1, 3 => 4500
       | _, _ => 0)
    else 0

/-- Cents of the fee on this filing distributed to the small claims advisory services (P15, P17): 600/800/1000/1400 for original $30/$50/$75/$100 fees, 300 for a collected amendment fee. 0 when no fee is collected. -/
-- (g)(1) "six dollars ($6) of each thirty-dollar ($30) fee, eight dollars ($8) of each
-- fifty-dollar ($50) fee, ten dollars ($10) of each seventy-five-dollar ($75) fee, and
-- fourteen dollars ($14) of each one hundred-dollar ($100) fee ... for small claims
-- advisory services"; (g)(2) "three dollars ($3) to the small claims advisory services"
-- from fees collected under (d).
def advisoryShareCents (c : Case) : Nat :=
  match c.originalDemandCents with
  | none =>
    (match filingFeeCents c with
     | 3000 => 600
     | 5000 => 800
     | 7500 => 1000
     | 10000 => 1400
     | _ => 0)
  | some _ => if Nat.blt 0 (filingFeeCents c) then 300 else 0

/-- Cents of the fee on this filing distributed to the county law library fund: 200 for a $75 original fee and 200 for a collected amendment fee; 0 otherwise, including when no fee is collected. -/
-- (g)(1) "two dollars ($2) of each seventy-five-dollar ($75) fee ... to the law library
-- fund"; (g)(2) "two dollars ($2) to the law library fund" from fees under (d).
def lawLibraryShareCents (c : Case) : Nat :=
  match c.originalDemandCents with
  | none => if filingFeeCents c == 7500 then 200 else 0
  | some _ => if Nat.blt 0 (filingFeeCents c) then 200 else 0

/-- Cents remaining of the fee transmitted to the Controller for the Trial Court Trust Fund (P20): fee minus the two shares above; 0 when no fee is collected. -/
-- (h) "The remainder of the fees collected under subdivisions (b), (c), and (d) shall be
-- transmitted monthly to the Controller for deposit in the Trial Court Trust Fund."
def trialCourtTrustShareCents (c : Case) : Nat :=
  filingFeeCents c - advisoryShareCents c - lawLibraryShareCents c

#guard filingFeeCents { demandCents := 150000 } == 3000
#guard filingFeeCents { demandCents := 150001 } == 5000
#guard filingFeeCents { demandCents := 500000 } == 5000
#guard filingFeeCents { demandCents := 500001 } == 7500
#guard filingFeeCents { demandCents := 0 } == 3000
#guard filingFeeCents { demandCents := 100000, otherClaimsLast12Months := 12 } == 3000
#guard filingFeeCents { demandCents := 100000, otherClaimsLast12Months := 13 } == 10000
#guard filingFeeCents { demandCents := 900000, otherClaimsLast12Months := 13 } == 10000
#guard filingFeeCents { demandCents := 300000, originalDemandCents := some 100000 } == 2000
#guard filingFeeCents { demandCents := 600000, originalDemandCents := some 300000 } == 2500
#guard filingFeeCents { demandCents := 600000, originalDemandCents := some 100000 } == 4500
#guard filingFeeCents { demandCents := 150000, originalDemandCents := some 100000 } == 0
#guard filingFeeCents { demandCents := 100000, originalDemandCents := some 300000 } == 0
#guard filingFeeCents { demandCents := 600000, originalDemandCents := some 100000, originalFeePaidUnderB := false } == 0
#guard advisoryShareCents { demandCents := 100000 } == 600
#guard advisoryShareCents { demandCents := 300000 } == 800
#guard advisoryShareCents { demandCents := 600000 } == 1000
#guard advisoryShareCents { demandCents := 100000, otherClaimsLast12Months := 13 } == 1400
#guard advisoryShareCents { demandCents := 300000, originalDemandCents := some 100000 } == 300
#guard advisoryShareCents { demandCents := 100000, originalDemandCents := some 100000 } == 0
#guard lawLibraryShareCents { demandCents := 600000 } == 200
#guard lawLibraryShareCents { demandCents := 300000 } == 0
#guard lawLibraryShareCents { demandCents := 300000, originalDemandCents := some 100000 } == 200
#guard lawLibraryShareCents { demandCents := 100000, originalDemandCents := some 100000 } == 0
#guard trialCourtTrustShareCents { demandCents := 100000 } == 2400
#guard trialCourtTrustShareCents { demandCents := 300000 } == 4200
#guard trialCourtTrustShareCents { demandCents := 600000 } == 6300
#guard trialCourtTrustShareCents { demandCents := 100000, otherClaimsLast12Months := 13 } == 8600
#guard trialCourtTrustShareCents { demandCents := 300000, originalDemandCents := some 100000 } == 1500
#guard trialCourtTrustShareCents { demandCents := 100000, originalDemandCents := some 100000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 12 claims, $1,500 (P02 P03): $30 at or under $1,500
#guard (filingFeeCents {otherClaimsLast12Months := 12, demandCents := 150000} == 3000)

-- $1,500.01 (P04): more than $1,500
#guard (filingFeeCents {demandCents := 150001} == 5000)

-- $1,499.99 (P03): under $1,500
#guard (filingFeeCents {demandCents := 149999} == 3000)

-- $5,000 (P04): less than or equal to $5,000
#guard (filingFeeCents {demandCents := 500000} == 5000)

-- $5,000.01 (P05): more than $5,000
#guard (filingFeeCents {demandCents := 500001} == 7500)

-- 13 other claims (P06): more than 12 other claims
#guard (filingFeeCents {otherClaimsLast12Months := 13, demandCents := 100000} == 10000)

-- 11 other claims large (P02 P05): 12 or fewer
#guard (filingFeeCents {otherClaimsLast12Months := 11, demandCents := 600000} == 7500)

-- amend tier 1 to 2 (P07): $20
#guard (filingFeeCents {demandCents := 200000, originalDemandCents := some 100000} == 2000)

-- amend tier 2 to 3 (P08): $25
#guard (filingFeeCents {demandCents := 600000, originalDemandCents := some 200000} == 2500)

-- amend tier 1 to 3 (P09): $45
#guard (filingFeeCents {demandCents := 600000, originalDemandCents := some 100000} == 4500)

-- amend at boundary 1500 to 1500.01 (P07): crosses into tier 2
#guard (filingFeeCents {demandCents := 150001, originalDemandCents := some 150000} == 2000)

-- amend within tier (P07): no tier change
#guard (filingFeeCents {demandCents := 500000, originalDemandCents := some 200000} == 0)

-- amend lower (P11): no reimbursement, no fee
#guard (filingFeeCents {demandCents := 100000, originalDemandCents := some 600000} == 0)

-- amend after $100 fee (P06 P07): (d) applies only to fees paid under (b)
#guard (filingFeeCents {demandCents := 600000, originalDemandCents := some 100000, originalFeePaidUnderB := false} == 0)

-- advisory $30 (P15): 6 to advisory, remainder 24
#guard (advisoryShareCents {demandCents := 100000} == 600 && lawLibraryShareCents {demandCents := 100000} == 0 && trialCourtTrustShareCents {demandCents := 100000} == 2400)

-- shares $50 (P15 P20): 8 advisory, 42 remainder
#guard (advisoryShareCents {demandCents := 300000} == 800 && lawLibraryShareCents {demandCents := 300000} == 0 && trialCourtTrustShareCents {demandCents := 300000} == 4200)

-- shares $75 (P15 P16 P20): 10 advisory, 2 library, 63 remainder
#guard (advisoryShareCents {demandCents := 700000} == 1000 && lawLibraryShareCents {demandCents := 700000} == 200 && trialCourtTrustShareCents {demandCents := 700000} == 6300)

-- shares $100 (P15 P20): 14 advisory, 86 remainder
#guard (advisoryShareCents {otherClaimsLast12Months := 13, demandCents := 700000} == 1400 && lawLibraryShareCents {otherClaimsLast12Months := 13, demandCents := 700000} == 0 && trialCourtTrustShareCents {otherClaimsLast12Months := 13, demandCents := 700000} == 8600)

-- shares $20 amendment (P17 P20): 3 advisory, 2 library, 15 remainder
#guard (advisoryShareCents {demandCents := 200000, originalDemandCents := some 100000} == 300 && lawLibraryShareCents {demandCents := 200000, originalDemandCents := some 100000} == 200 && trialCourtTrustShareCents {demandCents := 200000, originalDemandCents := some 100000} == 1500)

-- shares $45 amendment (P17 P20): 3, 2, 40
#guard (advisoryShareCents {demandCents := 600000, originalDemandCents := some 100000} == 300 && lawLibraryShareCents {demandCents := 600000, originalDemandCents := some 100000} == 200 && trialCourtTrustShareCents {demandCents := 600000, originalDemandCents := some 100000} == 4000)

-- shares $25 amendment (P17 P20): 25 - 3 - 2 = 20
#guard (trialCourtTrustShareCents {demandCents := 600000, originalDemandCents := some 200000} == 2000)

-- no fee no shares (P11 P17): nothing collected
#guard (advisoryShareCents {demandCents := 100000, originalDemandCents := some 600000} == 0 && lawLibraryShareCents {demandCents := 100000, originalDemandCents := some 600000} == 0 && trialCourtTrustShareCents {demandCents := 100000, originalDemandCents := some 600000} == 0)

end CaliforniaLaw.CCP.S116_230

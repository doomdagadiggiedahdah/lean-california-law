/-!
# Business and Professions Code § 17760

Status: **passed**

## The law

Stats. 1997, Ch. 310, Sec. 2 (SB 170, 1997-98 session). In force from 1998-01-01.

**P01** The provisions of this chapter do not apply to nonprofit merchant organizations that guarantee redemption of trading stamps that are exclusively issued and redeemed by that organization or its members and where all of those members have jointly and severally assumed liability for all stamps so issued and where the redemption is from stock in trade of, or in cash from, any and all members of the organization.

**P02** The assumption of liability shall be evidenced by a written agreement between the organization and its members setting forth the joint and several liability of the organization and its members for redemption of trading stamps issued by the organization.
-/

/-!
## Choices made where the text is open

- P02: Is the written agreement a required condition of the exemption, or only a way of proving the assumption of liability? I treated it as a required condition (exemption lost without it).
- All P01 conditions met but no written agreement (P02): P02 says the assumption "shall be evidenced" by a written agreement, but does not say whether lacking it defeats the exemption.
-/

/-!
## Points a checker marked as unclear or missing

- P02's written-agreement requirement is treated as an extra condition of the exemption. The alternative is that it is only an evidentiary rule. The code's reading is fair.
-/

namespace CaliforniaLaw.BPC.S17760

/-- Facts about an organization issuing or guaranteeing trading stamps. -/
structure Case where
  /-- True if the organization is a nonprofit merchant organization (P01). -/
  isNonprofitMerchantOrganization : Bool := false
  /-- True if it guarantees redemption of trading stamps (P01). -/
  guaranteesRedemption : Bool := false
  /-- True if the stamps are exclusively issued and redeemed by the organization or its members (P01). -/
  stampsExclusivelyIssuedAndRedeemedByOrgOrMembers : Bool := false
  /-- True if all members have jointly and severally assumed liability for all stamps issued (P01). -/
  allMembersJointlySeverallyLiable : Bool := false
  /-- True if redemption is from stock in trade of, or in cash from, any and all members (P01). -/
  redemptionFromMembersStockOrCash : Bool := false
  /-- True if the assumption of liability is evidenced by a written agreement between the organization and members setting out the joint and several liability for redemption (P02). -/
  writtenAgreementEvidencesLiability : Bool := false
  deriving DecidableEq, Repr

/-- Whether this chapter applies to the organization (false when the exemption is met) (P01, P02). -/
/- "The provisions of this chapter do not apply to nonprofit merchant organizations that
guarantee redemption of trading stamps that are exclusively issued and redeemed by that
organization or its members and where all of those members have jointly and severally assumed
liability ... and where the redemption is from stock in trade of, or in cash from, any and all
members" and "The assumption of liability shall be evidenced by a written agreement".
Plainest reading: the written agreement is a further condition of the exemption (see the open points above). -/
def chapterApplies (c : Case) : Bool :=
  !(c.isNonprofitMerchantOrganization && c.guaranteesRedemption &&
    c.stampsExclusivelyIssuedAndRedeemedByOrgOrMembers &&
    c.allMembersJointlySeverallyLiable && c.redemptionFromMembersStockOrCash &&
    c.writtenAgreementEvidencesLiability)

#guard chapterApplies {} = true
def exemptCase : Case := { isNonprofitMerchantOrganization := true, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true }

#guard chapterApplies exemptCase = false
#guard chapterApplies { exemptCase with writtenAgreementEvidencesLiability := false } = true
#guard chapterApplies { exemptCase with isNonprofitMerchantOrganization := false } = true
#guard chapterApplies { exemptCase with guaranteesRedemption := false } = true
#guard chapterApplies { exemptCase with stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := false } = true
#guard chapterApplies { exemptCase with allMembersJointlySeverallyLiable := false } = true
#guard chapterApplies { exemptCase with redemptionFromMembersStockOrCash := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): exemption applies
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true} == false)

-- not nonprofit (P01): exemption only for nonprofit merchant organizations
#guard (chapterApplies {isNonprofitMerchantOrganization := false, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true} == true)

-- does not guarantee redemption (P01): must guarantee redemption
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := false, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true} == true)

-- stamps not exclusive (P01): stamps must be exclusively issued and redeemed by org or members
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := false, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true} == true)

-- not all members liable (P01): all members must have jointly and severally assumed liability
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := false, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true} == true)

-- redemption not from members (P01): redemption must be from members' stock or cash
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := false, writtenAgreementEvidencesLiability := true} == true)

-- nothing met (P01): no exemption
#guard (chapterApplies {} == true)

-- only written agreement (P01 P02): P01 conditions not met
#guard (chapterApplies {writtenAgreementEvidencesLiability := true} == true)

-- not nonprofit and not jointly liable (P01): two conditions fail
#guard (chapterApplies {isNonprofitMerchantOrganization := false, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := false, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := true} == true)

-- not exclusive and redemption elsewhere (P01): two conditions fail
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := true, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := false, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := false, writtenAgreementEvidencesLiability := true} == true)

-- no guarantee, no written agreement (P01 P02): guarantee of redemption missing
#guard (chapterApplies {isNonprofitMerchantOrganization := true, guaranteesRedemption := false, stampsExclusivelyIssuedAndRedeemedByOrgOrMembers := true, allMembersJointlySeverallyLiable := true, redemptionFromMembersStockOrCash := true, writtenAgreementEvidencesLiability := false} == true)

-- nonprofit only (P01): other P01 conditions not met
#guard (chapterApplies {isNonprofitMerchantOrganization := true} == true)

end CaliforniaLaw.BPC.S17760

/-!
# Code of Civil Procedure § 487.010

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 46. In force from 1983-07-01.

**P01** The following property of the defendant is subject to attachment:

**P02** (a) Where the defendant is a corporation, all corporate property for which a method of levy is provided by Article 2 (commencing with Section 488.300) of Chapter 8.

**P03** (b) Where the defendant is a partnership or other unincorporated association, all partnership or association property for which a method of levy is provided by Article 2 (commencing with Section 488.300) of Chapter 8.

**P04** (c) Where the
defendant is a natural person, all of the following property:

**P05** (1) Interests in real property except leasehold estates with unexpired terms of less than one year.

**P06** (2) Accounts receivable, chattel paper, and general intangibles arising out of the conduct by the defendant of a trade, business, or profession, except any such individual claim with a principal balance of less than one hundred fifty dollars ($150).

**P07** (3) Equipment.
(4) Farm products.

**P08** (5) Inventory.
(6) Final money judgments arising out of the conduct by the defendant of a trade, business, or profession.

**P09** (7) Money on the premises where a trade, business, or profession is conducted by the defendant and, except for the first one thousand dollars ($1,000), money located elsewhere than on such premises and deposit accounts, but, if the defendant has more than one deposit account or has at least one deposit account and money located elsewhere than on the premises where a trade, business, or profession is conducted by the defendant, the court, upon application of the plaintiff, may order that the writ of attachment be levied so that an aggregate amount of one thousand dollars ($1,000) in the form of such money and in such accounts remains free of levy.

**P10** (8) Negotiable documents of title.

**P11** (9) Instruments.
(10) Securities.

**P12** (11) Minerals or the like
(including oil and gas) to be extracted.

**P13** (d) In the case of a defendant described in subdivision (c), community property of a type described in subdivision (c) is subject to attachment if the community property would be subject to enforcement of the judgment obtained in the action in which the attachment is sought.

**P14** Unless the provision or context otherwise requires, if community property that is subject to attachment is sought to be attached:

**P15** (1) Any provision of this title that applies to the property of the defendant or to obligations owed to the defendant also applies to the community property interest of the spouse of the defendant and to obligations owed to either spouse that are community property.

**P16** (2) Any provision of this title that applies to property in the possession or under the control of the defendant
also applies to community property in the possession or under the control of the spouse of the defendant.
-/

/-!
## Choices made where the text is open

- Does subdivision (d) only limit a natural person's community property (attachable only if reachable by the judgment), or does it also make community property attachable in other cases? I took the first reading.
- Does "except for the first $1,000" in (c)(7) cover both money elsewhere and deposit accounts, or only money elsewhere? I followed the header, which covers both.
- The court's optional order to leave an aggregate $1,000 free of levy across several accounts is not modelled.
- P14-P16 (extending other provisions of the title to the spouse's community interest) are not modelled.
- Community property of a listed type that would NOT be subject to enforcement of the judgment (P13): the section says it is attachable "if" reachable, but does not expressly say it is not attachable otherwise.
- Community property of a type not listed in (c), or community property held by a corporation/partnership defendant: P13 only addresses natural-person defendants and listed types.
-/

/-!
## Points a checker marked as unclear or missing

- P09 — the code applies the $1,000 exclusion to each money-elsewhere/deposit-account item on its own (attachable only above 100000 cents). The text could also mean one $1,000 across all such money and accounts. The court's optional aggregate order supports the per-item reading, and the code says it leaves that order out.
- P05 — the leasehold term is counted in whole months, so a term between 11 and 12 months (e.g. 11.5) can't be entered exactly. Rounding it down to 11 gives the correct answer (excluded).
- P06/P08 — whether a receivable arises out of the defendant's trade/business/profession, and whether a judgment is final and business-related, are built into the PropertyKind choice. They are not separate facts, so a non-business receivable has to be entered as 'other'.
- P14-P16 (how provisions extend to the spouse's community interest and to property the spouse controls) are not modeled. They don't change whether property is attachable.
-/

namespace CaliforniaLaw.CCP.S487_010

/-- Type of defendant (P02-P04). -/
inductive DefendantType where
  /-- Corporation (P02). -/
  | corporation
  /-- Partnership or other unincorporated association (P03). -/
  | partnershipOrAssociation
  /-- Natural person (P04). -/
  | naturalPerson
  deriving DecidableEq, Repr

/-- Kind of property (P05-P12). -/
inductive PropertyKind where
  /-- Interest in real property (P05). -/
  | realProperty
  /-- Account receivable, chattel paper or general intangible from a trade, business or profession (P06). -/
  | receivableEtc
  /-- Equipment (P07). -/
  | equipment
  /-- Farm products (P07). -/
  | farmProducts
  /-- Inventory (P08). -/
  | inventory
  /-- Final money judgment from a trade, business or profession (P08). -/
  | businessJudgment
  /-- Money on the premises where the trade/business/profession is conducted (P09). -/
  | moneyOnBusinessPremises
  /-- Money located elsewhere, or deposit accounts (P09). -/
  | moneyElsewhereOrDeposit
  /-- Negotiable documents of title (P10). -/
  | negotiableDocument
  /-- Instruments (P11). -/
  | instrument
  /-- Securities (P11). -/
  | security
  /-- Minerals or the like (including oil and gas) to be extracted (P12). -/
  | minerals
  /-- Any other property. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one item of property of the defendant. -/
structure Case where
  /-- Defendant type. -/
  defendant : DefendantType := DefendantType.naturalPerson
  /-- Property kind. -/
  kind : PropertyKind := PropertyKind.other
  /-- For corporation/partnership: whether Article 2 (Section 488.300 ff.) of Chapter 8 provides a method of levy for the property (P02, P03). -/
  methodOfLevyProvided : Bool := false
  /-- For real property: it is a leasehold estate (P05). -/
  isLeasehold : Bool := false
  /-- For a leasehold: unexpired term in months (P05; under 12 months is excluded). -/
  leaseUnexpiredMonths : Nat := 0
  /-- For receivable etc.: principal balance of the individual claim, in cents (P06; under 15000 is excluded). -/
  claimPrincipalCents : Nat := 0
  /-- Amount of money/deposit accounts involved, in cents (P09). -/
  amountCents : Nat := 0
  /-- Whether the property is community property (P13). -/
  isCommunityProperty : Bool := false
  /-- For community property: whether it would be subject to enforcement of the judgment in the action (P13). -/
  communityReachableByJudgment : Bool := false
  deriving DecidableEq, Repr

/-- Whether the property is subject to attachment under this section (P01-P13). For money elsewhere than business premises and deposit accounts, true only to the extent above the first $1,000; this function says whether any part is attachable (amount over 100000 cents). Does NOT cover the court's optional order to leave $1,000 free across several accounts, or exemptions elsewhere. -/
-- P01: "The following property of the defendant is subject to attachment:"
-- P02/P03: "(a) Where the defendant is a corporation, all corporate property for which a method
--   of levy is provided by Article 2 ... (b) Where the defendant is a partnership or other
--   unincorporated association, all partnership or association property for which a method of
--   levy is provided by Article 2 ..."
-- P04-P12: "(c) Where the defendant is a natural person, all of the following property: (1) Interests
--   in real property except leasehold estates with unexpired terms of less than one year.
--   (2) Accounts receivable, chattel paper, and general intangibles ... except any such individual
--   claim with a principal balance of less than ... ($150). (3) Equipment. (4) Farm products.
--   (5) Inventory. (6) Final money judgments ... (7) Money on the premises ... and, except for the
--   first ... ($1,000), money located elsewhere ... and deposit accounts ... (8) Negotiable documents
--   of title. (9) Instruments. (10) Securities. (11) Minerals or the like ..."
-- P13: "(d) In the case of a defendant described in subdivision (c), community property of a type
--   described in subdivision (c) is subject to attachment if the community property would be subject
--   to enforcement of the judgment ..."
-- Reading chosen: (d) is a condition. A natural person's community property is attachable only if
-- it is reachable by the judgment. (d) does not touch corporations or partnerships.
-- Reading chosen: the "first $1,000" exception covers both money elsewhere and deposit accounts
-- (as the header says).
def subjectToAttachment (c : Case) : Bool :=
  match c.defendant with
  | DefendantType.corporation => c.methodOfLevyProvided
  | DefendantType.partnershipOrAssociation => c.methodOfLevyProvided
  | DefendantType.naturalPerson =>
    let typeOk : Bool :=
      match c.kind with
      | PropertyKind.realProperty =>
          !(c.isLeasehold && decide (c.leaseUnexpiredMonths < 12))
      | PropertyKind.receivableEtc => decide (c.claimPrincipalCents ≥ 15000)
      | PropertyKind.equipment => true
      | PropertyKind.farmProducts => true
      | PropertyKind.inventory => true
      | PropertyKind.businessJudgment => true
      | PropertyKind.moneyOnBusinessPremises => true
      | PropertyKind.moneyElsewhereOrDeposit => decide (c.amountCents > 100000)
      | PropertyKind.negotiableDocument => true
      | PropertyKind.instrument => true
      | PropertyKind.security => true
      | PropertyKind.minerals => true
      | PropertyKind.other => false
    typeOk && (!c.isCommunityProperty || c.communityReachableByJudgment)

#guard subjectToAttachment { defendant := DefendantType.corporation, methodOfLevyProvided := true } == true
#guard subjectToAttachment { defendant := DefendantType.corporation, methodOfLevyProvided := false } == false
#guard subjectToAttachment { defendant := DefendantType.partnershipOrAssociation, methodOfLevyProvided := true } == true
#guard subjectToAttachment { kind := PropertyKind.realProperty, isLeasehold := true, leaseUnexpiredMonths := 11 } == false
#guard subjectToAttachment { kind := PropertyKind.realProperty, isLeasehold := true, leaseUnexpiredMonths := 12 } == true
#guard subjectToAttachment { kind := PropertyKind.realProperty } == true
#guard subjectToAttachment { kind := PropertyKind.receivableEtc, claimPrincipalCents := 14999 } == false
#guard subjectToAttachment { kind := PropertyKind.receivableEtc, claimPrincipalCents := 15000 } == true
#guard subjectToAttachment { kind := PropertyKind.moneyElsewhereOrDeposit, amountCents := 100000 } == false
#guard subjectToAttachment { kind := PropertyKind.moneyElsewhereOrDeposit, amountCents := 100001 } == true
#guard subjectToAttachment { kind := PropertyKind.moneyOnBusinessPremises, amountCents := 100 } == true
#guard subjectToAttachment { kind := PropertyKind.equipment, isCommunityProperty := true, communityReachableByJudgment := false } == false
#guard subjectToAttachment { kind := PropertyKind.equipment, isCommunityProperty := true, communityReachableByJudgment := true } == true
#guard subjectToAttachment { kind := PropertyKind.other } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- corporation, levy method provided (P01 P02): all corporate property with a levy method
#guard (subjectToAttachment {defendant := DefendantType.corporation, kind := PropertyKind.equipment, methodOfLevyProvided := true} == true)

-- corporation, no levy method (P02): only property for which a levy method is provided
#guard (subjectToAttachment {defendant := DefendantType.corporation, kind := PropertyKind.equipment, methodOfLevyProvided := false} == false)

-- corporation, other kind, levy method (P02): all corporate property, kind list is only for natural persons
#guard (subjectToAttachment {defendant := DefendantType.corporation, kind := PropertyKind.other, methodOfLevyProvided := true} == true)

-- partnership, levy method provided (P03): all partnership property with a levy method
#guard (subjectToAttachment {defendant := DefendantType.partnershipOrAssociation, kind := PropertyKind.other, methodOfLevyProvided := true} == true)

-- partnership, no levy method (P03): levy method required
#guard (subjectToAttachment {defendant := DefendantType.partnershipOrAssociation, kind := PropertyKind.inventory, methodOfLevyProvided := false} == false)

-- person, real property not leasehold (P04 P05): interests in real property
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.realProperty} == true)

-- person, leasehold 11 months (P05): less than one year excluded
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.realProperty, isLeasehold := true, leaseUnexpiredMonths := 11} == false)

-- person, leasehold 12 months (P05): one year is not less than one year
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.realProperty, isLeasehold := true, leaseUnexpiredMonths := 12} == true)

-- person, leasehold 13 months (P05): over one year
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.realProperty, isLeasehold := true, leaseUnexpiredMonths := 13} == true)

-- receivable $149.99 (P06): under $150 excluded
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.receivableEtc, claimPrincipalCents := 14999} == false)

-- receivable $150.00 (P06): $150 is not less than $150
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.receivableEtc, claimPrincipalCents := 15000} == true)

-- receivable $150.01 (P06): over $150
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.receivableEtc, claimPrincipalCents := 15001} == true)

-- person, equipment and farm products (P07): listed (3) and (4)
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.equipment} && subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.farmProducts})

-- person, inventory and business judgment (P08): listed (5) and (6)
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.inventory} && subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.businessJudgment})

-- money on business premises $500 (P09): no $1,000 exception for money on premises
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.moneyOnBusinessPremises, amountCents := 50000} == true)

-- deposit $999.99 (P09): within first $1,000
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.moneyElsewhereOrDeposit, amountCents := 99999} == false)

-- deposit exactly $1,000 (P09): nothing above the first $1,000
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.moneyElsewhereOrDeposit, amountCents := 100000} == false)

-- deposit $1,000.01 (P09): one cent above first $1,000
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.moneyElsewhereOrDeposit, amountCents := 100001} == true)

-- documents of title, instruments, securities (P10 P11): listed (8)-(10)
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.negotiableDocument} && subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.instrument} && subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.security})

-- minerals to be extracted (P12): listed (11)
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.minerals} == true)

-- person, other property (P04): not in the list for natural persons
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.other} == false)

-- person, other property with levy method flag (P02 P04): levy-method rule is only for corporations/partnerships
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.other, methodOfLevyProvided := true} == false)

-- community equipment reachable (P13): community property of a listed type reachable by judgment
#guard (subjectToAttachment {defendant := DefendantType.naturalPerson, kind := PropertyKind.equipment, isCommunityProperty := true, communityReachableByJudgment := true} == true)

end CaliforniaLaw.CCP.S487_010

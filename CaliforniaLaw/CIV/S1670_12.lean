/-!
# Civil Code § 1670.12

Status: **passed**

## The law

Stats. 2023, Ch. 577, Sec. 2 (AB 1345, 2023-24 session). In force from 2024-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “Exclusive listing agreement” means any contract or agreement providing an exclusive right to list or sell residential real property, including:

**P03** (A) An exclusive agreement as described in Section 10018.15 or 10018.16 of the Business and Professions Code.

**P04** (B) A contract or agreement to enter into any such agreement or arrangement.

**P05** (2) “Single-family residential property” means one of the following:

**P06** (A) Real property
improved with one to four dwelling units.

**P07** (B) A unit in a residential stock cooperative, condominium, or planned unit development.

**P08** (C) A mobilehome or manufactured home when offered for sale or sold through a real estate licensee pursuant to Section 10131.6 of the Business and Professions Code.

**P09** (D) A qualified ownership interest in real property subject to an agreement providing the owner the right to occupy one to four dwelling units on that property.

**P10** (b) (1) It is unlawful for an exclusive listing agreement regarding single-family residential property to last longer than 24 months from the date the agreement was made.

**P11** This paragraph shall not apply to exclusive listing agreements entered into between a real estate broker and a
corporation, limited liability company, or partnership.

**P12** (2) No exclusive listing agreement shall renew automatically, and any renewal of an exclusive listing agreement shall be in writing and be dated and signed by all parties to the agreement.

**P13** It is unlawful for a renewal of an exclusive listing agreement subject to paragraph (1) to last longer than 12 months from the date the renewal was made.

**P14** (c) It is unlawful to present for recording or filing, or otherwise attempt to record or file, with a county recorder an exclusive listing agreement of any duration or any memoranda or notice of such an agreement.

**P15** (d) It is unlawful to enforce or attempt to enforce an exclusive listing agreement that is made, or that is presented for recording or filing with a county recorder, in violation of this section.

**P16** (e) (1) An exclusive listing agreement that is made, or that is presented for recording or filing with a county recorder, in violation of this section is void and unenforceable.

**P17** A homeowner who entered into any such agreement may retain any consideration received thereunder.

**P18** (2) A violation of this section constitutes a violation under Section 1770.

**P19** (3) Any person licensed pursuant to Division 4 (commencing with Section 10000) of the Business and Professions Code who violates any provision of this section shall be deemed to have violated that person’s licensing law.
-/

/-!
## Choices made where the text is open

- P12: does the ban on automatic renewal and the writing/signature rule for renewals apply to every exclusive listing, or only to single-family residential property and agreements not between a broker and an entity? I applied them to every exclusive listing.
- P13: "subject to paragraph (1)" is read as single-family property and not a broker-with-entity agreement. Please confirm.
- P11: "This paragraph" is read as covering only paragraph (1), not paragraph (2) or subdivision (c).
- Not modelled: the header has no field for who signed the renewal beyond the single yes/no flag, or for whether a renewal made by a broker with an entity is still subject to the writing rule. I applied the writing rule to all renewals.
-/

/-!
## Points a checker marked as unclear or missing

- violatesSection treats the no-auto-renewal and writing rules (P12) as applying to all exclusive listing agreements, including broker-entity ones and non-single-family ones. This matches the text, because P11 exempts only paragraph (1).
- termMonths is a whole number of months. A term of 24 months plus some days (over the limit) cannot be expressed, and neither can a renewal of 12 months plus days.
- P15 (enforcement attempts) and P16-P19 (voidness, retained consideration, Section 1770, licensing) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1670_12

/-- Kind of residential property (P05-P09). -/
inductive PropertyKind where
  /-- Real property improved with one to four dwelling units (P06). -/
  | oneToFourUnits
  /-- A unit in a residential stock cooperative, condominium or planned unit development (P07). -/
  | coopCondoPudUnit
  /-- A mobilehome or manufactured home offered/sold through a real estate licensee under BPC 10131.6 (P08). -/
  | mobilehomeViaLicensee
  /-- A qualified ownership interest in real property with a right to occupy one to four units (P09). -/
  | qualifiedOwnershipInterest
  /-- Anything else (not "single-family residential property"). -/
  | other
  deriving DecidableEq, Repr

/-- An exclusive listing agreement (or renewal) to examine. -/
structure Case where
  /-- It is an exclusive right to list or sell residential real property, including BPC 10018.15/10018.16 agreements and contracts to enter such agreements (P02-P04). -/
  isExclusiveListing : Bool := false
  /-- Kind of property (P05-P09). -/
  property : PropertyKind := PropertyKind.other
  /-- The agreement is between a real estate broker and a corporation, LLC or partnership (P11). -/
  brokerWithEntity : Bool := false
  /-- This is a renewal of an earlier agreement rather than an original one (P12-P13). -/
  isRenewal : Bool := false
  /-- The agreement renews automatically (P12). -/
  renewsAutomatically : Bool := false
  /-- For a renewal: it is in writing, dated and signed by all parties (P12). -/
  renewalWrittenDatedSigned : Bool := false
  /-- Length of the agreement or renewal in months from the date it was made (P10, P13). -/
  termMonths : Nat := 0
  /-- Someone presented for recording or filing, or attempted to record, the agreement or a memorandum/notice of it with a county recorder (P14). -/
  presentedForRecording : Bool := false
  deriving DecidableEq, Repr

-- "'Single-family residential property' means one of the following: (A) Real property improved
-- with one to four dwelling units. (B) A unit in a residential stock cooperative, condominium,
-- or planned unit development. (C) A mobilehome or manufactured home when offered for sale or
-- sold through a real estate licensee ... (D) A qualified ownership interest in real property ..."
def isSingleFamily (c : Case) : Bool :=
  match c.property with
  | PropertyKind.other => false
  | _ => true

/-- True if the agreement, renewal or recording attempt violates this section: term over 24 months (original) or 12 months (renewal) for single-family residential property unless broker-with-entity; automatic renewal; a renewal not in signed, dated writing; or recording attempt of any exclusive listing agreement (P10-P14). Does NOT cover enforcement attempts (P15), consequences (voidness, licensing; P16-P19). -/
-- "It is unlawful for an exclusive listing agreement regarding single-family residential
-- property to last longer than 24 months from the date the agreement was made. This paragraph
-- shall not apply to exclusive listing agreements entered into between a real estate broker and
-- a corporation, limited liability company, or partnership."
-- "No exclusive listing agreement shall renew automatically, and any renewal ... shall be in
-- writing and be dated and signed by all parties to the agreement. It is unlawful for a renewal
-- of an exclusive listing agreement subject to paragraph (1) to last longer than 12 months from
-- the date the renewal was made."
-- "It is unlawful to present for recording or filing ... with a county recorder an exclusive
-- listing agreement of any duration or any memoranda or notice of such an agreement."
-- Readings: the broker-with-entity exemption covers only paragraph (1) (the 24-month limit) and
-- the 12-month renewal limit ("subject to paragraph (1)"); the no-auto-renewal, writing and
-- recording rules apply to every exclusive listing regardless of property kind or parties.
def violatesSection (c : Case) : Bool :=
  c.isExclusiveListing &&
    ( (!c.isRenewal && isSingleFamily c && !c.brokerWithEntity && decide (c.termMonths > 24))
      || (c.isRenewal && isSingleFamily c && !c.brokerWithEntity && decide (c.termMonths > 12))
      || c.renewsAutomatically
      || (c.isRenewal && !c.renewalWrittenDatedSigned)
      || c.presentedForRecording )

#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 24 } = false
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 25 } = true
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 23 } = false
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.other, termMonths := 36 } = false
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.coopCondoPudUnit, brokerWithEntity := true, termMonths := 36 } = false
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 12 } = false
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 13 } = true
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := false, termMonths := 6 } = true
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.oneToFourUnits, renewsAutomatically := true, termMonths := 6 } = true
#guard violatesSection { isExclusiveListing := true, property := PropertyKind.other, presentedForRecording := true, termMonths := 1 } = true
#guard violatesSection { isExclusiveListing := false, property := PropertyKind.oneToFourUnits, presentedForRecording := true, termMonths := 60 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- original 24 months exactly (P10): not longer than 24 months
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 24} == false)

-- original 25 months (P10): longer than 24 months
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 25} == true)

-- original 23 months (P10): under 24 months
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 23} == false)

-- 25 months broker with entity (P10 P11): P11 exempts broker-corporation/LLC/partnership agreements from paragraph (1)
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 25, brokerWithEntity := true} == false)

-- 30 months not single-family (P05 P10): 24-month limit applies only to single-family residential property
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.other, termMonths := 30} == false)

-- condo unit 25 months (P07 P10): condo unit is single-family residential property
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.coopCondoPudUnit, termMonths := 25} == true)

-- mobilehome via licensee 25 months (P08 P10): mobilehome sold through licensee is single-family residential property
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.mobilehomeViaLicensee, termMonths := 25} == true)

-- qualified ownership interest 25 months (P09 P10): qualified ownership interest is single-family residential property
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.qualifiedOwnershipInterest, termMonths := 25} == true)

-- written renewal 12 months (P12 P13): renewal not longer than 12 months, in writing
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 12} == false)

-- written renewal 13 months (P13): renewal longer than 12 months
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 13} == true)

-- written renewal 11 months (P13): under 12 months
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 11} == false)

-- renewal 13 months broker with entity (P11 P13): 12-month limit applies only to renewals subject to paragraph (1), which excludes entity agreements
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 13, brokerWithEntity := true} == false)

-- renewal 13 months not single-family (P13): not subject to paragraph (1)
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.other, isRenewal := true, renewalWrittenDatedSigned := true, termMonths := 13} == false)

-- renewal not in writing (P12): renewal must be written, dated, signed by all
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := false, termMonths := 6} == true)

-- unwritten renewal broker with entity (P11 P12): P11 exempts only paragraph (1); writing requirement in paragraph (2) still applies
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, isRenewal := true, renewalWrittenDatedSigned := false, termMonths := 6, brokerWithEntity := true} == true)

-- automatic renewal (P12): no exclusive listing agreement shall renew automatically
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, renewsAutomatically := true, termMonths := 12} == true)

-- automatic renewal broker with entity (P11 P12): entity exemption covers only paragraph (1)
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, renewsAutomatically := true, termMonths := 12, brokerWithEntity := true} == true)

-- recording attempt short entity agreement (P14): recording any exclusive listing agreement of any duration is unlawful
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.oneToFourUnits, termMonths := 6, brokerWithEntity := true, presentedForRecording := true} == true)

-- recording attempt non single-family (P14): P14 covers an exclusive listing agreement of any duration, not limited to single-family
#guard (violatesSection {isExclusiveListing := true, property := PropertyKind.other, termMonths := 6, presentedForRecording := true} == true)

-- not an exclusive listing (P02 P10 P12 P14): section only regulates exclusive listing agreements
#guard (violatesSection {isExclusiveListing := false, property := PropertyKind.oneToFourUnits, termMonths := 30, renewsAutomatically := true, presentedForRecording := true} == false)

end CaliforniaLaw.CIV.S1670_12

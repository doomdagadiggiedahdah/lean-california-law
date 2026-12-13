/-!
# Civil Code § 1954.31

Status: **passed with doubts**

## The law

Stats. 1987, Ch. 824, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** A public entity may by enactment of a statute, charter or charter amendment, or ordinance, establish a requirement for notice relating to the termination of a lease of commercial real property due to the expiration of its term.

**P02** (a) The enactment shall contain provisions dealing with any or all of the following:

**P03** (1) The delivery of a negotiation notice by a tenant.

**P04** (2) A requirement for an owner to deliver an impasse
notice at any time after delivery of the negotiation notice, except that:

**P05** (A) The requirement shall be inapplicable unless the tenant has been required to deliver a negotiation notice not less than 270 days before the expiration of the lease, and has done so.

**P06** (B) The mandate for delivery of an impasse notice shall not occur earlier than 180 days before expiration of the lease.

**P07** (C) No impasse notice shall be required if the parties have executed a renewal or extension of the lease.

**P08** (D) Provision shall be made that the notice will include, in a form of type which will distinguish it from the body of the text of the balance of the notice, a disclosure reading, either:

**P09** (i) The giving of this
notice does not necessarily preclude further dialogue or negotiation on an extension or renewal of the lease if the parties choose to negotiate, but the delivery of this notice discharges all obligations of ____ (the owner) under provisions of ____ (the enactment) and Section 1954.31 of the Civil Code; or

**P10** (ii) By giving this notice ____ (the owner) declares that he or she does not intend to negotiate further on any extension or renewal of the lease.

**P11** (3) Establish that a bad faith failure to comply with the enactment is subject to a remedy for actual damages.

**P12** (4) Any remedy under the enactment or Section 1954.31 shall be available only by an action brought by the owner or the tenant.

**P13** (b) The enactment shall contain (or shall be deemed to contain), a
provision that:

**P14** (1) A tenant may not exercise any right pursuant to the enactment or this chapter, unless the tenant has performed the terms of the lease in such manner as would entitle the tenant to exercise any option he or she might possess under the lease.

**P15** (2) No right or cause of action accruing to a tenant pursuant to the enactment or this chapter, may be assigned other than to a person who is a lawful assignee of the lease, is in lawful possession of the premises under the lease, and is in compliance with paragraph (1).

**P16** (3) Nothing in the enactment or this chapter creates or imposes, nor shall be construed to create or impose, a duty to extend or renew, or to negotiate on an extension or renewal, of any lease; nor shall the delivery or receipt of any notice provided for by the enactment or by this chapter,
constitute a waiver of any rights to continued performance under the covenants under the lease or to actions for possession.

**P17** (4) The delivery of any notice pursuant to the enactment or this chapter shall create a rebuttable presumption affecting the burden of proof, that the notice has been properly given.

**P18** (c) No enactment shall provide, or be deemed to provide:

**P19** (1) For any extension of the term of any lease without the mutual, written consent of the owner and the tenant.

**P20** (2) For any requirement on either party to offer to extend or renew or to negotiate an extension or renewal of the lease.

**P21** (3) Bar any action brought to recover possession whether by ejectment, unlawful detainer, or other
lawful means.

**P22** (4) Any remedy under the enactment or this chapter, other than that which may be provided pursuant to paragraph (3) of subdivision (a).

**P23** (d) The provisions of any enactment adopted pursuant to this section shall not apply to:

**P24** (1) Any lease or rental agreement which is not in writing, which constitutes a tenancy at will, which is for a term of less than one year or for an unspecified term, which is a month-to-month tenancy or a tenancy at sufferance.

**P25** (2) Any lease, the term of which expires within 270 days after the effective date of the enactment.
-/

/-!
## Doubts

- Under (b)(1), which every enactment contains or is deemed to contain, a tenant may not exercise any right under the enactment unless they have performed the lease well enough to be entitled to exercise a lease option. No field records the tenant's lease performance, so impasseNoticeRequired cannot account for a defaulting tenant. For example: A tenant several months behind on rent delivers a timely negotiation notice 300 days before expiry. The enactment required it, there is no renewal, and 150 days remain. Under the section the tenant cannot exercise the right to an impasse notice, but the facts would report that the owner is required to deliver one.
-/

/-!
## Choices made where the text is open

- P25: "expires within 270 days after the effective date" read as inclusive, so a lease expiring exactly 270 days after is excluded. Please confirm.
- P24(1): the list is read as separate exclusions (any one excludes the lease), with "for a term of less than one year or for an unspecified term" as two items.
- P06: "not earlier than 180 days before expiration" read as allowed from day 180 onward (inclusive).
- P05(A): "not less than 270 days" read as inclusive; the header's single timely flag is used as given.
- Header may lack a fact for P14 (tenant's performance of lease terms), which is a condition on tenant rights but not on the two modelled outputs.
- Lease expiring exactly 270 days after the enactment's effective date: whether "within 270 days" includes day 270.
- Lease not of commercial real property / not ending by expiration of term (commercialLeaseExpiringByTerm false): P01 scope, but P23-P25 do not list it as an exclusion.
- Impasse notice at 0 days before expiration (on or after the expiration day).
-/

/-!
## Points a checker marked as unclear or missing

- P25 'expires within 270 days after the effective date'. The code treats exactly day 270 as within, and so excluded. That is a fair reading.
- the code does not model whether the enactment actually adopted the (a)(2) impasse requirement, the P08-P10 disclosure content (either (i) or (ii) is enough), the P11 bad-faith damages remedy, the P12 owner/tenant-only actions, P14 tenant performance as a precondition to exercising any right, P15 assignment limits, P17 presumption, or the P19-P22 prohibitions. In particular, P14 could block a tenant's right to the impasse notice when the tenant has not performed the lease, and no fact can express that.
-/

namespace CaliforniaLaw.CIV.S1954_31

/-- One commercial lease and the public-entity enactment (CIV 1954.31). -/
structure Case where
  /-- P01: the lease is of commercial real property terminating by expiration of its term. -/
  commercialLeaseExpiringByTerm : Bool := true
  /-- P24(1): the lease is in writing. -/
  inWriting : Bool := true
  /-- P24(1): the lease is a tenancy at will. -/
  tenancyAtWill : Bool := false
  /-- P24(1): the lease is for a term of less than one year. -/
  termUnderOneYear : Bool := false
  /-- P24(1): the lease has an unspecified term. -/
  unspecifiedTerm : Bool := false
  /-- P24(1): the lease is month-to-month. -/
  monthToMonth : Bool := false
  /-- P24(1): the tenancy is at sufferance. -/
  tenancyAtSufferance : Bool := false
  /-- P25(2): days from the enactment's effective date until the lease term expires. -/
  daysFromEnactmentEffectiveToExpiry : Nat := 0
  /-- P05(A): the enactment required the tenant to deliver a negotiation notice at least 270 days before expiration. -/
  tenantRequiredToGiveNegotiationNotice270 : Bool := false
  /-- P05(A): the tenant actually delivered the negotiation notice and did so at least 270 days before expiration. -/
  tenantDeliveredNegotiationNoticeTimely : Bool := false
  /-- P06: days remaining until lease expiration at the moment asked about. -/
  daysBeforeExpiration : Nat := 0
  /-- P07: parties have executed a renewal or extension of the lease. -/
  renewalOrExtensionExecuted : Bool := false
  deriving DecidableEq, Repr

/-- Whether an enactment adopted under this section applies to the lease (P23-P25). 1 = applies, 0 = does not. Does not cover whether any notice was given. -/
/- "(d) The provisions of any enactment adopted pursuant to this section shall not apply to:
   (1) Any lease or rental agreement which is not in writing, which constitutes a tenancy at will,
   which is for a term of less than one year or for an unspecified term, which is a month-to-month
   tenancy or a tenancy at sufferance.
   (2) Any lease, the term of which expires within 270 days after the effective date of the enactment."
   Reading: any one listed item excludes the lease. "within 270 days" taken as inclusive of day 270,
   so the enactment applies only when the days are more than 270. -/
def enactmentApplies (c : Case) : Nat :=
  if c.commercialLeaseExpiringByTerm
      && !(!c.inWriting || c.tenancyAtWill || c.termUnderOneYear || c.unspecifiedTerm
           || c.monthToMonth || c.tenancyAtSufferance)
      && decide (270 < c.daysFromEnactmentEffectiveToExpiry)
  then 1 else 0

/-- Whether an owner may be required by the enactment to deliver an impasse notice at the stated time (P04-P07, only if the enactment applies). 1 = yes, 0 = no. Does not cover the notice's content or remedies. -/
/- "(A) The requirement shall be inapplicable unless the tenant has been required to deliver a
   negotiation notice not less than 270 days before the expiration of the lease, and has done so.
   (B) The mandate for delivery of an impasse notice shall not occur earlier than 180 days before
   expiration of the lease. (C) No impasse notice shall be required if the parties have executed a
   renewal or extension of the lease." Day 180 exactly is allowed. -/
def impasseNoticeMandated (c : Case) : Nat :=
  if enactmentApplies c = 1
      && c.tenantRequiredToGiveNegotiationNotice270
      && c.tenantDeliveredNegotiationNoticeTimely
      && decide (c.daysBeforeExpiration ≤ 180)
      && !c.renewalOrExtensionExecuted
  then 1 else 0

def testBase : Case :=
  { daysFromEnactmentEffectiveToExpiry := 400
    tenantRequiredToGiveNegotiationNotice270 := true
    tenantDeliveredNegotiationNoticeTimely := true
    daysBeforeExpiration := 180 }

#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 271 } = 1
#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 270 } = 0
#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 269 } = 0
#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 400, tenancyAtWill := true } = 0
#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 400, inWriting := false } = 0
#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 400, monthToMonth := true } = 0
#guard enactmentApplies { daysFromEnactmentEffectiveToExpiry := 400, commercialLeaseExpiringByTerm := false } = 0
#guard impasseNoticeMandated testBase = 1
#guard impasseNoticeMandated { testBase with daysBeforeExpiration := 181 } = 0
#guard impasseNoticeMandated { testBase with daysBeforeExpiration := 179 } = 1
#guard impasseNoticeMandated { testBase with renewalOrExtensionExecuted := true } = 0
#guard impasseNoticeMandated { testBase with tenantDeliveredNegotiationNoticeTimely := false } = 0
#guard impasseNoticeMandated { testBase with tenantRequiredToGiveNegotiationNotice270 := false } = 0
#guard impasseNoticeMandated { testBase with daysFromEnactmentEffectiveToExpiry := 270 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- written long lease, expires far out (P23 P24 P25): no exclusion
#guard (enactmentApplies {daysFromEnactmentEffectiveToExpiry := 1000} == 1)

-- expires 269 days after effective (P25): within 270 days
#guard (enactmentApplies {daysFromEnactmentEffectiveToExpiry := 269} == 0)

-- expires 271 days after effective (P25): beyond 270 days
#guard (enactmentApplies {daysFromEnactmentEffectiveToExpiry := 271} == 1)

-- expires 10 days after effective (P25): within 270 days
#guard (enactmentApplies {daysFromEnactmentEffectiveToExpiry := 10} == 0)

-- not in writing (P24): not in writing
#guard (enactmentApplies {inWriting := false, daysFromEnactmentEffectiveToExpiry := 1000} == 0)

-- tenancy at will (P24): tenancy at will
#guard (enactmentApplies {tenancyAtWill := true, daysFromEnactmentEffectiveToExpiry := 1000} == 0)

-- term under one year (P24): term less than one year
#guard (enactmentApplies {termUnderOneYear := true, daysFromEnactmentEffectiveToExpiry := 1000} == 0)

-- unspecified term (P24): unspecified term
#guard (enactmentApplies {unspecifiedTerm := true, daysFromEnactmentEffectiveToExpiry := 1000} == 0)

-- month to month (P24): month-to-month
#guard (enactmentApplies {monthToMonth := true, daysFromEnactmentEffectiveToExpiry := 1000} == 0)

-- at sufferance (P24): tenancy at sufferance
#guard (enactmentApplies {tenancyAtSufferance := true, daysFromEnactmentEffectiveToExpiry := 1000} == 0)

-- impasse at exactly 180 days (P04 P05 P06): not earlier than 180 days
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 180} == 1)

-- impasse at 181 days (P06): earlier than 180 days before
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 181} == 0)

-- impasse at 179 days (P06): later than 180 days before
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 179} == 1)

-- impasse at 100 days (P06): all conditions met
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 100} == 1)

-- tenant not required to give 270-day notice (P05): requirement inapplicable unless tenant required
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := false, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 100} == 0)

-- tenant required but did not deliver timely (P05): and has done so
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := false, daysBeforeExpiration := 100} == 0)

-- renewal executed (P07): no impasse notice if renewal executed
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 100, renewalOrExtensionExecuted := true} == 0)

-- enactment does not apply: oral lease (P04 P24): enactment not applicable
#guard (impasseNoticeMandated {inWriting := false, daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 100} == 0)

-- enactment does not apply: expires within 270 days (P04 P25): enactment not applicable
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 200, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 100} == 0)

-- enactment does not apply: month-to-month (P04 P24): enactment not applicable
#guard (impasseNoticeMandated {monthToMonth := true, daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 100} == 0)

-- renewal and too early together (P06 P07): both bar it
#guard (impasseNoticeMandated {daysFromEnactmentEffectiveToExpiry := 1000, tenantRequiredToGiveNegotiationNotice270 := true, tenantDeliveredNegotiationNoticeTimely := true, daysBeforeExpiration := 200, renewalOrExtensionExecuted := true} == 0)

end CaliforniaLaw.CIV.S1954_31

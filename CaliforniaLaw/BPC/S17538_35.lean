/-!
# Business and Professions Code § 17538.35

Status: **passed**

## The law

Stats. 2002, Ch. 783, Sec. 1 (SB 772, 2001-02 session). In force from 2003-01-01.

**P01** (a) Unless otherwise permitted by law or contract, any provider of electronic mail service shall provide each customer with notice at least 30 days before permanently terminating the customer’s electronic mail address.

**P02** (b) No contract for electronic mail service may permit termination of service without cause with less than a 30-day notice.

**P03** For purposes of this subdivision, “termination of service without cause” means termination of service at the
unfettered discretion of the service provider without regard to any conduct of the customer that violates the service provider’s terms of service or acceptable use policy.

**P04** (c) For purposes of this section, “provider” shall mean the entity that controls the customer’s electronic mail address, and not the entity making the underlying network or access available to the provider or the customer.

**P05** (d) No provider shall be liable under this section solely for a failure to comply with this section in the event a customer’s electronic mail address is permanently terminated due to the action or inaction of an entity making the underlying network or access available to the provider or the customer.

**P06** (e) This section supersedes and preempts all rules, regulations, codes, statutes, or ordinances of all cities, counties, cities and
counties, municipalities, and other local agencies regarding notice of electronic mail termination by providers of electronic mail service.

**P07** (f) This section shall become inoperative on the date that a federal law or regulation is enacted that regulates notice requirements in the event of termination of electronic mail service.
-/

/-!
## Choices made where the text is open

- Does the "unless otherwise permitted by law or contract" in (a) override (b)? I read it as attaching to (a) only, so a without-cause termination with under 30 days' notice still violates (b) even if a contract permits it.
- Does (b) apply only to permanent termination? (b) says "termination of service", (a) says "permanently terminating the address". I did not limit (b) to permanent termination.
- Does the (d) protection ("solely for a failure to comply") also stop the notice from being a violation, or only stop liability? I treated it as no violation, as the header describes.
- (f) "inoperative on the date" a federal law is enacted: I treated the section as inoperative whenever the federal-law flag is true, with no date comparison, since the header has no dates.
- Termination without cause with under 30 days when "otherwise permitted by law or contract": P02 bars a contract from allowing it, but a law could; the single flag mixes law and contract, so left out.
- Termination without cause with under 30 days that is not a permanent termination of the address: P02 restricts contract terms; whether the provider "violates" by such notice is unclear, so left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 limits what a contract may permit. The code treats any actual termination without cause on fewer than 30 days' notice as a violation of this section, including a termination that is not permanent. That is a fair way to make (b) operative, but the words would also allow the reading that only the contract term is prohibited.
- The code treats P05's protection (no liability solely for non-compliance) as 'no violation'. P05 is also written for permanent termination of the address, while the code applies it to the (b) path too. A termination caused by a network entity can hardly be 'at the unfettered discretion of the service provider', though, so no consistent input shows a difference.
- 'permitted by law' and 'permitted by contract' share one input (otherwisePermittedByLawOrContract). P02 voids only contract terms that allow termination without cause on less than 30 days' notice. Other law that permits it would still lift P01. The code always finds a violation for a short-notice termination without cause, so a without-cause termination that other law permits cannot be told apart from one that only a contract permits.
- What the contract actually says (the notice it allows for termination without cause) is not an input, yet P02 governs contract terms rather than the provider's conduct.
-/

namespace CaliforniaLaw.BPC.S17538_35

/-- Facts about a customer's email address termination (P01-P07). -/
structure Case where
  /-- The party is the entity that controls the customer's email address, not one that only supplies the underlying network or access (P04). -/
  isProvider : Bool := true
  /-- Termination is permanent termination of the customer's email address (P01). -/
  permanentTermination : Bool := true
  /-- Other law or a contract permits termination without 30 days' notice (P01 "unless otherwise permitted by law or contract"). -/
  otherwisePermittedByLawOrContract : Bool := false
  /-- Termination is at the provider's unfettered discretion, without regard to any customer conduct violating the terms of service or acceptable use policy (P03). -/
  withoutCause : Bool := false
  /-- Days of notice the provider gave the customer before termination (P01, P02). -/
  noticeDaysGiven : Nat := 0
  /-- The termination was due to the action or inaction of an entity providing the underlying network or access (P05). -/
  causedByNetworkEntity : Bool := false
  /-- A federal law or regulation regulating email-termination notice has been enacted (P07). -/
  federalNoticeLawEnacted : Bool := false
  deriving DecidableEq, Repr

/- (a) "Unless otherwise permitted by law or contract, any provider of electronic mail service
   shall provide each customer with notice at least 30 days before permanently terminating the
   customer's electronic mail address."
   (b) "No contract for electronic mail service may permit termination of service without cause
   with less than a 30-day notice." (without cause: P03)
   (c) "provider" means the entity that controlling the address, not the network supplier.
   (d) "No provider shall be liable ... solely for a failure to comply ... in the event a
   customer's electronic mail address is permanently terminated due to the action or inaction of
   an entity making the underlying network or access available"
   (f) "This section shall become inoperative on the date that a federal law or regulation is
   enacted that regulates notice requirements"
   Reading: the "unless" in (a) attaches only to (a); (b) applies regardless of it. (b) is not
   limited to permanent termination. A non-provider is never in violation. -/
/-- True if the provider violated this section by giving too little notice, in days under P01 or P02. It is false if the section is inoperative (P07) or the provider has the P05 protection. It does NOT cover remedies or damages. -/
def providerViolatesNoticeRule (c : Case) : Bool :=
  if c.federalNoticeLawEnacted || !c.isProvider || c.causedByNetworkEntity then false
  else
    decide (c.noticeDaysGiven < 30) &&
      ((c.permanentTermination && !c.otherwisePermittedByLawOrContract) || c.withoutCause)

-- Tests
#guard providerViolatesNoticeRule {} = true
#guard providerViolatesNoticeRule { noticeDaysGiven := 29 } = true
#guard providerViolatesNoticeRule { noticeDaysGiven := 30 } = false
#guard providerViolatesNoticeRule { noticeDaysGiven := 31 } = false
#guard providerViolatesNoticeRule { otherwisePermittedByLawOrContract := true } = false
#guard providerViolatesNoticeRule { federalNoticeLawEnacted := true } = false
#guard providerViolatesNoticeRule { isProvider := false } = false
#guard providerViolatesNoticeRule { causedByNetworkEntity := true } = false
#guard providerViolatesNoticeRule { permanentTermination := false } = false
#guard providerViolatesNoticeRule { permanentTermination := false, withoutCause := true, noticeDaysGiven := 29 } = true
#guard providerViolatesNoticeRule { permanentTermination := false, withoutCause := true, noticeDaysGiven := 30 } = false
#guard providerViolatesNoticeRule { otherwisePermittedByLawOrContract := true, withoutCause := true, noticeDaysGiven := 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- permanent termination, no notice (P01): needs at least 30 days notice
#guard (providerViolatesNoticeRule {} == true)

-- 29 days notice (P01): one under 30
#guard (providerViolatesNoticeRule {noticeDaysGiven := 29} == true)

-- 30 days notice (P01): at least 30 days met
#guard (providerViolatesNoticeRule {noticeDaysGiven := 30} == false)

-- 31 days notice (P01): over 30
#guard (providerViolatesNoticeRule {noticeDaysGiven := 31} == false)

-- permitted by law or contract, for cause (P01): unless otherwise permitted by law or contract
#guard (providerViolatesNoticeRule {otherwisePermittedByLawOrContract := true} == false)

-- federal law enacted (P07): section inoperative
#guard (providerViolatesNoticeRule {federalNoticeLawEnacted := true} == false)

-- caused by network entity (P05): no liability when network entity caused termination
#guard (providerViolatesNoticeRule {causedByNetworkEntity := true} == false)

-- not the provider (P04): duty only on controlling entity
#guard (providerViolatesNoticeRule {isProvider := false} == false)

-- not permanent, for cause (P01): P01 covers permanent termination; P02 only without cause
#guard (providerViolatesNoticeRule {permanentTermination := false} == false)

-- without cause, 29 days (P01 P02 P03): less than 30 days
#guard (providerViolatesNoticeRule {withoutCause := true, noticeDaysGiven := 29} == true)

-- without cause, 30 days (P01 P02): 30-day notice given
#guard (providerViolatesNoticeRule {withoutCause := true, noticeDaysGiven := 30} == false)

-- federal law and network entity, 0 days (P05 P07): both bars
#guard (providerViolatesNoticeRule {federalNoticeLawEnacted := true, causedByNetworkEntity := true} == false)

-- federal law, 10 days without cause (P02 P07): section inoperative
#guard (providerViolatesNoticeRule {federalNoticeLawEnacted := true, withoutCause := true, noticeDaysGiven := 10} == false)

end CaliforniaLaw.BPC.S17538_35

/-!
# Penal Code § 498

Status: **passed**

## The law

Stats. 2009, 3 Ex. Sess., Ch. 28, Sec. 24 (SB 18, 2009-10 session, extra session 3). In force from 2010-01-25.

**P01** (a) The following definitions govern the construction of this section:

**P02** (1) “Person” means any individual, or any partnership, firm, association, corporation, limited liability company, or other legal entity.

**P03** (2) “Utility” means any electrical, gas, or water corporation as those terms are defined in the Public Utilities Code, and electrical,
gas, or water systems operated by any political subdivision.

**P04** (3) “Customer” means the person in whose name utility service is provided.

**P05** (4) “Utility service” means the provision of electricity, gas, water, or any other service provided by the utility for compensation.

**P06** (5) “Divert” means to change the intended course or path of electricity, gas, or water without the authorization or consent of the utility.

**P07** (6) “Tamper” means to rearrange, injure, alter, interfere with, or otherwise prevent from performing a normal or customary function.

**P08** (7) “Reconnection” means the reconnection of utility service by a customer or other person after service has been lawfully disconnected by the utility.

**P09** (b) Any person who, with intent to obtain for himself or herself utility services without paying the full lawful charge therefor, or with intent to enable another person to do so, or with intent to deprive any utility of any part of the full lawful charge for utility services it provides, commits, authorizes, solicits, aids, or abets any of the following shall be guilty of a misdemeanor:

**P10** (1) Diverts or causes to be diverted utility services, by any means.

**P11** (2) Prevents any utility meter, or other device used in determining the charge for utility services, from accurately performing its measuring function by tampering or by any other means.

**P12** (3) Tampers with any property owned by or used by the utility to provide utility services.

**P13** (4) Makes or causes to be made any connection with or reconnection with property owned or used by the utility to provide utility services without the authorization or consent of the utility.

**P14** (5) Uses or receives the direct benefit of all or a portion of utility services with knowledge or reason to believe that the diversion, tampering, or unauthorized connection existed at the time of that use, or that the use or receipt was otherwise without the authorization or consent of the utility.

**P15** (c) In any prosecution under this section, the presence of any of the following objects, circumstances, or conditions on premises controlled by the customer or by the person using or receiving the direct benefit of all or a portion of utility services obtained in violation of this section shall permit an inference that the customer or
person intended to and did violate this section:

**P16** (1) Any instrument, apparatus, or device primarily designed to be used to obtain utility services without paying the full lawful charge therefor.

**P17** (2) Any meter that has been altered, tampered with, or bypassed so as to cause no measurement or inaccurate measurement of utility services.

**P18** (d) If the value of all utility services obtained in violation of this section totals more than nine hundred fifty dollars ($950) or if the defendant has previously been convicted of an offense under this section or any former section which would be an offense under this section, or of an offense under the laws of another state or of the United States which would have been an offense under this section if committed in this state, then the violation is punishable by imprisonment in a
county jail for not more than one year, or in the state prison.

**P19** (e) This section shall not be construed to preclude the applicability of any other provision of the criminal law of this state.
-/

/-!
## Choices made where the text is open

- Does "commits, authorizes, solicits, aids, or abets" also apply to (b)(5) (uses or receives benefit)? I required commitsOrAids for all five acts.
- Does the prior-conviction condition in (d) alone raise punishment, or must the value also be considered? I read "or" as either suffices.
- "More than $950" is read as strictly above 95000 cents, summed across all services.
- The (c) inferences about devices/meters on the premises are not modelled (header has no such facts); a person may want them as evidence facts.
- (d) says "punishable" by jail up to a year or state prison; whether a court may also treat it as a misdemeanor or felony (wobbler) is left to a person.
- Whether a listed act (e.g. diverts = true) with commitsOrAids = false is an offense: the act fields may already describe the person's own commission, so the separate commitsOrAids flag may or may not be required.
- Whether the P15 inference (devices or altered meters on premises) should count as proof of intent or of the act; the header has no fields for it, so no situations are given.
-/

/-!
## Points a checker marked as unclear or missing

- P14 (use or receipt of benefit) is gated on commitsOrAids and on one of the three P09 intents. P09's text puts the intent and the commit/aid roles in front of every listed act, so this is a fair reading.
- P18 'more than $950' is applied as strictly greater than 95000 cents, so exactly $950 stays a misdemeanor. That matches the words. The prior-conviction prong is a single boolean that covers this section, former sections, and other-state/federal equivalents, which is consistent with P18.
- P15-P17 (the permissive inference of intent and violation from a bypass device or altered meter on premises controlled by the customer/user) is not modeled. The intent booleans are taken as already found, so the inference can't be expressed. Because the inference is only permissive, no required outcome changes.
- P02-P08 definitions (person, utility, customer, utility service, divert, tamper, reconnection) are folded into the act booleans. For example, a 'diversion' made with the utility's consent is not a diversion under P06, and the facts can't separate that out.
-/

namespace CaliforniaLaw.PEN.S498

/-- Result under PEN 498. -/
inductive Outcome where
  /-- Not guilty under this section. -/
  | noOffense
  /-- P09: misdemeanor (base). -/
  | misdemeanor
  /-- P18: punishable by county jail up to one year, or state prison. -/
  | jailUpToOneYearOrPrison
  deriving DecidableEq, Repr

/-- Facts about one defendant (PEN 498). -/
structure Case where
  /-- P09: intent to obtain utility services for self without paying the full lawful charge. -/
  intentObtainForSelf : Bool := false
  /-- P09: intent to enable another person to obtain utility services without paying the full charge. -/
  intentEnableAnother : Bool := false
  /-- P09: intent to deprive a utility of part of the full lawful charge. -/
  intentDeprive : Bool := false
  /-- P09: the person commits, authorizes, solicits, aids, or abets the act. -/
  commitsOrAids : Bool := false
  /-- P10: diverts or causes diversion of utility services. -/
  diverts : Bool := false
  /-- P11: prevents a meter or charge-measuring device from measuring accurately. -/
  preventsMeterAccuracy : Bool := false
  /-- P12: tampers with utility property. -/
  tampersWithProperty : Bool := false
  /-- P13: makes a connection or reconnection with utility property without the utility's consent. -/
  unauthorizedConnection : Bool := false
  /-- P14: uses or receives benefit of services with knowledge or reason to believe of diversion, tampering, unauthorized connection, or lack of consent. -/
  usesWithKnowledge : Bool := false
  /-- P18: value in cents of each utility service obtained in violation (summed together). -/
  serviceValuesCents : List Nat := []
  /-- P18: defendant previously convicted of this offense, a former section, or an equivalent out-of-state or federal offense. -/
  hasPriorConviction : Bool := false
  deriving DecidableEq, Repr

/-- Helper: total value of services in cents. -/
def totalValue (c : Case) : Nat := c.serviceValuesCents.foldl (· + ·) 0

/-- Helper: one of the three intents in (b). -/
def hasIntent (c : Case) : Bool :=
  c.intentObtainForSelf || c.intentEnableAnother || c.intentDeprive

/-- Helper: one of the five listed acts in (b)(1)-(5). -/
def hasAct (c : Case) : Bool :=
  c.diverts || c.preventsMeterAccuracy || c.tampersWithProperty ||
    c.unauthorizedConnection || c.usesWithKnowledge

/-- P09-P18: the punishment category. Intent must be one of the three intents together with one listed act. Does NOT cover other criminal laws (P19). -/
-- (b) "Any person who, with intent to obtain for himself or herself utility services without
-- paying the full lawful charge ..., or with intent to enable another person to do so, or with
-- intent to deprive any utility of any part of the full lawful charge ..., commits, authorizes,
-- solicits, aids, or abets any of the following shall be guilty of a misdemeanor"
-- (d) "If the value of all utility services obtained in violation of this section totals more
-- than nine hundred fifty dollars ($950) or if the defendant has previously been convicted ...
-- then the violation is punishable by imprisonment in a county jail for not more than one year,
-- or in the state prison."  Strictly more than 95000 cents; prior conviction alone suffices.
-- Reading: commitsOrAids is required for every act, including (b)(5) use.
def outcome (c : Case) : Outcome :=
  if hasIntent c && c.commitsOrAids && hasAct c then
    if decide (totalValue c > 95000) || c.hasPriorConviction then
      Outcome.jailUpToOneYearOrPrison
    else
      Outcome.misdemeanor
  else
    Outcome.noOffense

#guard outcome {} = Outcome.noOffense
#guard outcome { intentObtainForSelf := true, commitsOrAids := true, diverts := true } = Outcome.misdemeanor
#guard outcome { intentEnableAnother := true, commitsOrAids := true, tampersWithProperty := true } = Outcome.misdemeanor
#guard outcome { intentDeprive := true, commitsOrAids := true, usesWithKnowledge := true } = Outcome.misdemeanor
#guard outcome { commitsOrAids := true, diverts := true } = Outcome.noOffense
#guard outcome { intentDeprive := true, diverts := true } = Outcome.noOffense
#guard outcome { intentDeprive := true, commitsOrAids := true } = Outcome.noOffense
#guard outcome { intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [95000] } = Outcome.misdemeanor
#guard outcome { intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [95001] } = Outcome.jailUpToOneYearOrPrison
#guard outcome { intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [50000, 45000] } = Outcome.misdemeanor
#guard outcome { intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [50000, 45001] } = Outcome.jailUpToOneYearOrPrison
#guard outcome { intentObtainForSelf := true, commitsOrAids := true, diverts := true, hasPriorConviction := true } = Outcome.jailUpToOneYearOrPrison
#guard outcome { hasPriorConviction := true } = Outcome.noOffense

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P09): no intent, no act
#guard (outcome {} == Outcome.noOffense)

-- divert for self (P09 P10): intent plus diversion
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, diverts := true} == Outcome.misdemeanor)

-- meter for another (P09 P11): intent to enable another plus meter interference
#guard (outcome {intentEnableAnother := true, commitsOrAids := true, preventsMeterAccuracy := true} == Outcome.misdemeanor)

-- tamper deprive (P09 P12): intent to deprive plus tampering
#guard (outcome {intentDeprive := true, commitsOrAids := true, tampersWithProperty := true} == Outcome.misdemeanor)

-- unauthorized connection (P09 P13): connection without consent
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, unauthorizedConnection := true} == Outcome.misdemeanor)

-- use with knowledge (P09 P14): use with knowledge of diversion
#guard (outcome {intentDeprive := true, commitsOrAids := true, usesWithKnowledge := true} == Outcome.misdemeanor)

-- act without intent (P09): one of the three intents required
#guard (outcome {commitsOrAids := true, diverts := true} == Outcome.noOffense)

-- intent without act (P09): a listed act required
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true} == Outcome.noOffense)

-- value exactly 950 (P09 P10 P18): must be more than $950
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [95000]} == Outcome.misdemeanor)

-- value 950.01 (P09 P10 P18): more than $950
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [95001]} == Outcome.jailUpToOneYearOrPrison)

-- value 949.99 (P09 P10 P18): under $950
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [94999]} == Outcome.misdemeanor)

-- values summed over 950 (P09 P10 P18): all services total 950.01
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [50000, 45001]} == Outcome.jailUpToOneYearOrPrison)

-- values summed exactly 950 (P09 P10 P18): total 950.00 not more than 950
#guard (outcome {intentObtainForSelf := true, commitsOrAids := true, diverts := true, serviceValuesCents := [50000, 45000]} == Outcome.misdemeanor)

-- prior conviction low value (P09 P12 P18): prior conviction alone triggers (d)
#guard (outcome {intentDeprive := true, commitsOrAids := true, tampersWithProperty := true, hasPriorConviction := true, serviceValuesCents := [100]} == Outcome.jailUpToOneYearOrPrison)

-- prior and high value (P09 P13 P18): both triggers
#guard (outcome {intentEnableAnother := true, commitsOrAids := true, unauthorizedConnection := true, hasPriorConviction := true, serviceValuesCents := [200000]} == Outcome.jailUpToOneYearOrPrison)

-- prior but no offense (P09 P18): (d) applies only to a violation
#guard (outcome {hasPriorConviction := true, serviceValuesCents := [200000]} == Outcome.noOffense)

-- high value no intent (P09 P18): no intent so no violation
#guard (outcome {commitsOrAids := true, diverts := true, serviceValuesCents := [200000]} == Outcome.noOffense)

end CaliforniaLaw.PEN.S498

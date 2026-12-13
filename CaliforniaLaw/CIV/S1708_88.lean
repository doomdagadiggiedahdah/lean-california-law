/-!
# Civil Code § 1708.88

Status: **passed**

## The law

Stats. 2022, Ch. 504, Sec. 1 (SB 53, 2021-22 session). In force from 2023-01-01.

**P01** (a) A private cause of action lies against a person 18 years of age or older who knowingly sends an image, that the person knows or reasonably should know is unsolicited, by electronic means, depicting obscene material.

**P02** (b) For purposes of this section, the following terms have the following meanings:

**P03** (1) An “image” includes, but is not limited to, a moving visual image.

**P04** (2) “Obscene material” means material, including, but not limited to, images
depicting a person engaging in an act of sexual intercourse, sodomy, oral copulation, sexual penetration, or masturbation, or depicting the exposed genitals or anus of any person, taken as a whole, that to the average person, applying contemporary statewide standards, appeals to the prurient interest, that, taken as a whole, depicts or describes sexual conduct in a patently offensive way, and that, taken as a whole, lacks serious literary, artistic, political, or scientific value.

**P05** (3) An image is “unsolicited” if the recipient has not consented to or has expressly forbidden the receipt of the image.

**P06** (c) (1) A prevailing plaintiff who suffers harm as a result of receiving an image in violation of subdivision (a) may recover economic and noneconomic damages
proximately caused by the receipt of the image, including damages for emotional distress.

**P07** (2) A prevailing plaintiff who suffers harm as a result of receiving an image, the receipt of which had been expressly forbidden by the plaintiff, in violation of subdivision (a), may recover the following:

**P08** (A) Economic and noneconomic damages proximately caused by the receipt of the image, including damages for emotional distress.

**P09** (B) Upon request of the plaintiff at any time before the final judgment is rendered, the plaintiff may, in lieu of those damages specified in subparagraph (A), recover an award of statutory damages of a sum of not less than one thousand five hundred dollars ($1,500) but not more than thirty thousand
dollars ($30,000).

**P10** (C) Punitive damages.
(3) A prevailing plaintiff described in paragraph (1) or (2) may recover the following:

**P11** (A) Reasonable attorney’s fees and costs.

**P12** (B) Any other available relief, including injunctive relief.

**P13** (4) The remedies provided by this section are cumulative and shall not be construed as restricting a remedy that is available under any other law.

**P14** (d) This section does not apply to any of the following:

**P15** (1) An internet service provider, mobile
data provider, or operator of an online or mobile application, to the extent that the entity is transmitting, routing, or providing connections for electronic communications initiated by or at the direction of another person.

**P16** (2) Any service that transmits images or audiovisual works, including, without limitation, an on-demand, subscription, or advertising-supported service.

**P17** (3) A health care provider transmitting an image for a legitimate medical purpose.

**P18** (4) An individual who has not expressly opted-out of receiving sexually explicit images on the service in which the image is transmitted, where such an option is available.
-/

/-!
## Choices made where the text is open

- "Unsolicited" is "has not consented to or has expressly forbidden". I read it as not consented OR expressly forbidden. The header allows a recipient who both consented and forbade; I treat that as unsolicited.
- Subdivision (a) needs the sender to know or reasonably know the image is unsolicited. I also require that the image is in fact unsolicited, using the consent and forbade facts.
- (d)(4): I read it as exempting an individual when the service offers an opt-out and the recipient did not opt out. If no opt-out option exists, the exemption does not apply. Whether this fits an "individual" sender is left to the header fact optOutOptionAvailable.
- (d)(2) "any service that transmits images": I applied it only when the header says the sender is such a service. It is unclear whether it protects an individual who uses such a service.
- Statutory damages and punitive damages are available only in the "expressly forbidden" case, (c)(2). Under (c)(1) only actual damages are available. Statutory damages also need the plaintiff to prevail, have been harmed, and have requested them before judgment.
- Punitive damages: the text does not say whether they are available alongside an election of statutory damages. I assumed yes, since (C) is listed separately from (B).
- The obscene-material definition ("contemporary statewide standards", "average person") is left to the fact-finder. I used the single header fact.
- The header has no fact for the age of "18 years of age or older" being measured at the time of sending. I assume senderAge is the age at sending.
- Whether statutory damages count as "available" (nonzero min/max) when the plaintiff has not yet requested them before final judgment.
- Whether the cause of action lies when the recipient actually consented but the sender still "should have known" it was unsolicited (contradictory facts).
-/

/-!
## Points a checker marked as unclear or missing

- P18 — 'an individual who has not expressly opted-out' is read as the recipient; the code exempts whenever an opt-out option exists and the recipient didn't use it, even if the recipient expressly forbade receipt from the sender. That follows the words.
- P06 (c)(1) actual damages and P11/P12 fees/injunction are not modeled as outputs.
-/

namespace CaliforniaLaw.CIV.S1708_88

/-- Facts about one electronic image sent to one recipient and the resulting lawsuit (Civil Code 1708.88). -/
structure Case where
  /-- Age in years of the person who sent the image (P01: must be 18 or older). -/
  senderAge : Nat := 0
  /-- The sender knowingly sent the image (P01). -/
  sentKnowingly : Bool := false
  /-- The image was sent by electronic means; includes moving images (P01, P03). -/
  sentElectronically : Bool := false
  /-- The sender knew or reasonably should have known the image was unsolicited (P01). -/
  senderKnewOrShouldKnowUnsolicited : Bool := false
  /-- The image depicts obscene material as defined in P04 (sexual acts or exposed genitals/anus, and, taken as a whole, appeals to prurient interest per contemporary statewide standards, patently offensive, and lacking serious literary, artistic, political or scientific value). One yes/no for the whole definition. -/
  imageIsObscene : Bool := false
  /-- The recipient consented to receiving the image (P05). -/
  recipientConsented : Bool := false
  /-- The recipient expressly forbade receipt of the image (P05, P07). -/
  recipientExpresslyForbade : Bool := false
  /-- Sender is an internet service provider, mobile data provider or app operator, and is only transmitting, routing or connecting communications initiated by or at the direction of another person (P15). -/
  senderIsConduitProvider : Bool := false
  /-- Sender is a service that transmits images or audiovisual works, such as on-demand, subscription or ad-supported service (P16). -/
  senderIsImageTransmissionService : Bool := false
  /-- Sender is a health care provider transmitting the image for a legitimate medical purpose (P17). -/
  senderIsHealthProviderMedicalPurpose : Bool := false
  /-- The sender is an individual and the service on which the image was sent offers an option to opt out of sexually explicit images (P18). -/
  optOutOptionAvailable : Bool := false
  /-- The recipient expressly opted out of receiving sexually explicit images on that service (P18). -/
  recipientOptedOut : Bool := false
  /-- The plaintiff is a prevailing plaintiff (P06, P07). -/
  plaintiffPrevailing : Bool := false
  /-- The plaintiff suffered harm as a result of receiving the image (P06, P07). -/
  plaintiffSufferedHarm : Bool := false
  /-- The plaintiff requested statutory damages before final judgment was rendered (P09). -/
  statutoryDamagesRequestedBeforeJudgment : Bool := false
  deriving DecidableEq, Repr

/-- Unsolicited: recipient has not consented, or has expressly forbidden. -/
/- "An image is 'unsolicited' if the recipient has not consented to or has expressly forbidden the receipt
   of the image." Reading: not consented OR expressly forbidden. -/
def isUnsolicited (c : Case) : Bool :=
  !c.recipientConsented || c.recipientExpresslyForbade

/-- Any exemption in subdivision (d) applies. -/
/- "(d) This section does not apply to any of the following: (1) [conduit provider] (2) Any service that
   transmits images or audiovisual works ... (3) A health care provider transmitting an image for a
   legitimate medical purpose. (4) An individual who has not expressly opted-out of receiving sexually
   explicit images on the service ..., where such an option is available."
   Reading of (4): exempt when an opt-out option exists and the recipient did not use it. -/
def isExempt (c : Case) : Bool :=
  c.senderIsConduitProvider || c.senderIsImageTransmissionService
    || c.senderIsHealthProviderMedicalPurpose
    || (c.optOutOptionAvailable && !c.recipientOptedOut)

/-- Whether a private cause of action lies against the sender under subdivision (a), after the exemptions in (d). 1 = yes, 0 = no. Does not cover whether the plaintiff prevails or the amount of damages. -/
/- "A private cause of action lies against a person 18 years of age or older who knowingly sends an image,
   that the person knows or reasonably should know is unsolicited, by electronic means, depicting obscene
   material." -/
def causeOfActionLies (c : Case) : Nat :=
  if c.senderAge ≥ 18 && c.sentKnowingly && c.sentElectronically
      && c.senderKnewOrShouldKnowUnsolicited && isUnsolicited c && c.imageIsObscene
      && !isExempt c
  then 1 else 0

/-- Prevailing, harmed plaintiff whose cause of action lies and who expressly forbade receipt. -/
/- "(2) A prevailing plaintiff who suffers harm as a result of receiving an image, the receipt of which had
   been expressly forbidden by the plaintiff, in violation of subdivision (a)". -/
def forbiddenRecovery (c : Case) : Bool :=
  causeOfActionLies c == 1 && c.plaintiffPrevailing && c.plaintiffSufferedHarm
    && c.recipientExpresslyForbade

/-- Minimum statutory damages in cents that the prevailing, harmed plaintiff may elect in lieu of actual damages (P09); 0 if statutory damages are not available. Does not cover actual damages, fees or injunctions. -/
/- "Upon request of the plaintiff at any time before the final judgment is rendered, the plaintiff may, in
   lieu of those damages ..., recover an award of statutory damages of a sum of not less than one thousand
   five hundred dollars ($1,500) but not more than thirty thousand dollars ($30,000)." -/
def statutoryMinCents (c : Case) : Nat :=
  if forbiddenRecovery c && c.statutoryDamagesRequestedBeforeJudgment then 150000 else 0

/-- Maximum statutory damages in cents that may be elected (P09); 0 if statutory damages are not available. Does not cover actual damages, fees or injunctions. -/
def statutoryMaxCents (c : Case) : Nat :=
  if forbiddenRecovery c && c.statutoryDamagesRequestedBeforeJudgment then 3000000 else 0

/-- Whether punitive damages may be recovered (P10). 1 = yes, 0 = no. Does not cover the amount. -/
/- "(C) Punitive damages." listed under paragraph (2) (receipt expressly forbidden). -/
def punitiveAvailable (c : Case) : Nat :=
  if forbiddenRecovery c then 1 else 0

def baseCase : Case :=
  { senderAge := 18, sentKnowingly := true, sentElectronically := true,
    senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true }

def fullCase : Case :=
  { baseCase with recipientExpresslyForbade := true, plaintiffPrevailing := true, plaintiffSufferedHarm := true, statutoryDamagesRequestedBeforeJudgment := true }

#guard causeOfActionLies baseCase == 1
#guard causeOfActionLies { baseCase with senderAge := 17 } == 0
#guard causeOfActionLies { baseCase with senderAge := 19 } == 1
#guard causeOfActionLies { baseCase with sentKnowingly := false } == 0
#guard causeOfActionLies { baseCase with sentElectronically := false } == 0
#guard causeOfActionLies { baseCase with imageIsObscene := false } == 0
#guard causeOfActionLies { baseCase with senderKnewOrShouldKnowUnsolicited := false } == 0
#guard causeOfActionLies { baseCase with recipientConsented := true } == 0
#guard causeOfActionLies { baseCase with recipientConsented := true, recipientExpresslyForbade := true } == 1
#guard causeOfActionLies { baseCase with senderIsConduitProvider := true } == 0
#guard causeOfActionLies { baseCase with senderIsImageTransmissionService := true } == 0
#guard causeOfActionLies { baseCase with senderIsHealthProviderMedicalPurpose := true } == 0
#guard causeOfActionLies { baseCase with optOutOptionAvailable := true } == 0
#guard causeOfActionLies { baseCase with optOutOptionAvailable := true, recipientOptedOut := true } == 1
#guard statutoryMinCents fullCase == 150000
#guard statutoryMaxCents fullCase == 3000000
#guard statutoryMinCents { fullCase with statutoryDamagesRequestedBeforeJudgment := false } == 0
#guard statutoryMaxCents { fullCase with recipientExpresslyForbade := false } == 0
#guard statutoryMinCents { fullCase with plaintiffSufferedHarm := false } == 0
#guard punitiveAvailable fullCase == 1
#guard punitiveAvailable { fullCase with plaintiffPrevailing := false } == 0
#guard punitiveAvailable { fullCase with recipientExpresslyForbade := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sender exactly 18 (P01 P05): 18 years of age or older
#guard (causeOfActionLies {senderAge := 18, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true} == 1)

-- sender 17 (P01): under 18
#guard (causeOfActionLies {senderAge := 17, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true} == 0)

-- sender 19 (P01): over 18
#guard (causeOfActionLies {senderAge := 19, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true} == 1)

-- not knowingly sent (P01): must knowingly send
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := false, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true} == 0)

-- not electronic (P01): by electronic means
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := false, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true} == 0)

-- no knowledge unsolicited (P01): knows or should know unsolicited
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := false, imageIsObscene := true} == 0)

-- not obscene (P01 P04): must depict obscene material
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := false} == 0)

-- conduit provider (P14 P15): (d)(1)
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, senderIsConduitProvider := true} == 0)

-- image transmission service (P14 P16): (d)(2)
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, senderIsImageTransmissionService := true} == 0)

-- health care provider (P14 P17): (d)(3)
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, senderIsHealthProviderMedicalPurpose := true} == 0)

-- opt-out available, not used (P14 P18): (d)(4) recipient did not opt out where available
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, optOutOptionAvailable := true, recipientOptedOut := false} == 0)

-- opt-out available and used (P14 P18): (d)(4) not triggered
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, optOutOptionAvailable := true, recipientOptedOut := true} == 1)

-- forbidden but opt-out not used (P14 P18): (d)(4) still excludes
#guard (causeOfActionLies {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, optOutOptionAvailable := true} == 0)

-- statutory min, forbidden (P07 P09): not less than $1,500
#guard (statutoryMinCents {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := true, plaintiffSufferedHarm := true, statutoryDamagesRequestedBeforeJudgment := true} == 150000)

-- statutory max, forbidden (P07 P09): not more than $30,000
#guard (statutoryMaxCents {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := true, plaintiffSufferedHarm := true, statutoryDamagesRequestedBeforeJudgment := true} == 3000000)

-- statutory min, not forbidden (P06 P07): statutory damages only where receipt expressly forbidden
#guard (statutoryMinCents {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := false, plaintiffPrevailing := true, plaintiffSufferedHarm := true, statutoryDamagesRequestedBeforeJudgment := true} == 0)

-- statutory max, not prevailing (P07): prevailing plaintiff required
#guard (statutoryMaxCents {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := false, plaintiffSufferedHarm := true, statutoryDamagesRequestedBeforeJudgment := true} == 0)

-- statutory max, no harm (P07): must suffer harm
#guard (statutoryMaxCents {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := true, plaintiffSufferedHarm := false, statutoryDamagesRequestedBeforeJudgment := true} == 0)

-- statutory min, sender 17 (P01 P07): no violation of (a)
#guard (statutoryMinCents {senderAge := 17, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := true, plaintiffSufferedHarm := true, statutoryDamagesRequestedBeforeJudgment := true} == 0)

-- punitive, forbidden (P07 P10): (c)(2)(C)
#guard (punitiveAvailable {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := true, plaintiffSufferedHarm := true} == 1)

-- punitive, not forbidden (P06 P10): punitive only in (c)(2)
#guard (punitiveAvailable {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := false, plaintiffPrevailing := true, plaintiffSufferedHarm := true} == 0)

-- punitive, health provider exempt (P10 P17): section does not apply
#guard (punitiveAvailable {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, senderIsHealthProviderMedicalPurpose := true, plaintiffPrevailing := true, plaintiffSufferedHarm := true} == 0)

-- punitive, not prevailing (P07 P10): prevailing plaintiff required
#guard (punitiveAvailable {senderAge := 30, sentKnowingly := true, sentElectronically := true, senderKnewOrShouldKnowUnsolicited := true, imageIsObscene := true, recipientExpresslyForbade := true, plaintiffPrevailing := false, plaintiffSufferedHarm := true} == 0)

end CaliforniaLaw.CIV.S1708_88

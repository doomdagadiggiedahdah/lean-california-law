/-!
# Business and Professions Code § 17505.2

Status: **passed**

## The law

Stats. 1998, Ch. 485, Sec. 26 (AB 2803, 1997-98 session). In force from 1999-01-01.

**P01** (a) It is unlawful for a person to represent himself or herself as a recreation therapist, to represent the services he or she performs as recreation therapy, or to use terms set forth in subdivision (c) in connection with his or her services, name, or place of business, unless he or she meets all of the following requirements:

**P02** (1) Graduation from an accredited college or university with a minimum of a baccalaureate degree in recreation therapy or in recreation and leisure
studies with a specialization in recreation therapy.

**P03** Alternatively, a person who does not have one of the preceding degrees may qualify if he or she has a baccalaureate degree in a specialization acceptable for certification or eligible for certification by any accrediting body specified in paragraph (2).

**P04** (2) Current certification or eligibility for certification as a recreation therapist by the California Board of Recreation and Park Certification or by the National Council for Therapeutic Recreation Certification, Inc.

**P05** (b) No person shall represent himself or herself as a recreation therapist assistant, or represent the services he or she performs as being in any way related to recreation therapy, unless he or she at a minimum has current certification, or has eligibility for certification, by the California Board of Recreation and Park Certification or by the National Council
for Therapeutic Recreation Certification, Inc., as a recreation therapist assistant.

**P06** (c) A person who does not meet the requirements of subdivision (a) or (b) may not use any of the following words or abbreviations in connection with his or her services, name, or place of business:

**P07** (1) Recreation therapist registered.

**P08** (2) Recreation therapist certified.

**P09** (3) Certified therapeutic recreation specialist.

**P10** (4) Recreation therapist.

**P11** (5) Recreation therapist assistant registered.

**P12** (6) Certified therapeutic recreation assistant.

**P13** (7) RTR.
(8) RTC.
(9) CTRS.

**P14** (10) RT.
(11) RTAR.
(12) CTRA.

**P15** (d) For purposes of subdivision (c), the abbreviation RT shall not be construed to include rehabilitation therapist or respiratory therapist.

**P16** (e) Any person injured by a violation of this section may bring a civil action and may recover one thousand five hundred dollars ($1,500) for the first violation and two thousand five hundred dollars ($2,500) for each subsequent violation.

**P17** This is the sole remedy for a violation of this
section.
-/

/-!
## Choices made where the text is open

- Does a person meeting (a) (therapist) also satisfy (b) (assistant) for assistant titles? Assumed yes, per the header's reading.
- Does the P03 alternative degree still require P04 certification or eligibility? Assumed yes.
- Are damages cumulative ($1,500 plus $2,500 for each later violation) or only for the single violation sued on? Assumed cumulative over violations against that plaintiff.
- If a violation exists and the plaintiff is injured but the violation count is 0 (inconsistent facts), damages are 0.
- P01 and P05 (assistant, related-services claims) vs P06 (terms): P06 says a person not meeting (a) or (b) may not use terms. Assumed a person meeting only (b) may use the therapist titles too; this may be wrong.
- Is the P15 exception to be applied when the person also uses another listed term? Assumed the flag is true only when RT is the only term used.
- Representing as a recreation therapist assistant while meeting (a) but lacking assistant certification: whether (a) satisfies (b)'s "at a minimum" for the assistant title is not stated.
- Damages with a violation, an injured plaintiff, and violationsAgainstPlaintiff = 0: the count is inconsistent with a suit on a violation.
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes it unlawful to use any subdivision (c) term unless the person meets (a). P06 bars only people who meet neither (a) nor (b). The code follows P06 and lets a person who meets only (b) use any listed term. Taken literally, P01 would also bar such a person from assistant terms like CTRA, which makes (b) pointless. So this is a real conflict, and the code picked a defensible side.
- the code lets someone meeting (a) describe their services as related to recreation therapy (P05) under P05's 'at a minimum'. That is a fair reading.
- usesListedTerm does not say WHICH term is used. Under the reading 'therapist terms (RTR, RTC, CTRS, RT, Recreation therapist...) need (a); assistant terms (RTAR, CTRA...) need (a) or (b)', a person meeting only (b) who uses 'CTRS' would be violating. The facts can't express that.
-/

namespace CaliforniaLaw.BPC.S17505_2

/-- Facts about a person using recreation-therapy titles (BPC 17505.2). -/
structure Case where
  /-- P01: represents self as a recreation therapist, or represents their services as recreation therapy. -/
  representsAsTherapist : Bool := false
  /-- P05: represents self as a recreation therapist assistant. -/
  representsAsAssistant : Bool := false
  /-- P05: represents services as in any way related to recreation therapy. Reading: a person meeting (a) satisfies P05's "at a minimum" and is not violating by this. -/
  representsServicesRelatedToRT : Bool := false
  /-- P06: uses any listed word or abbreviation (RT, RTR, RTC, CTRS, RTAR, CTRA, "Recreation therapist", etc.) with services, name or place of business. -/
  usesListedTerm : Bool := false
  /-- P15: the only listed term used is "RT" and it means rehabilitation therapist or respiratory therapist. -/
  termIsRTForRehabOrRespiratory : Bool := false
  /-- P02: baccalaureate or higher from an accredited school in recreation therapy or in recreation and leisure studies with recreation therapy specialization. -/
  hasQualifyingDegree : Bool := false
  /-- P03: otherwise, a baccalaureate in a specialization acceptable or eligible for certification by an accrediting body in P04. -/
  hasAlternativeDegree : Bool := false
  /-- P04: current certification or eligibility as recreation therapist by CBRPC or NCTRC. -/
  certifiedOrEligibleTherapist : Bool := false
  /-- P05: current certification or eligibility as recreation therapist assistant by CBRPC or NCTRC. -/
  certifiedOrEligibleAssistant : Bool := false
  /-- P16: the plaintiff was injured by the conduct. -/
  plaintiffInjured : Bool := false
  /-- P16: number of violations committed against this plaintiff, including the one sued on (violations against other people do not count). -/
  violationsAgainstPlaintiff : Nat := 0
  deriving DecidableEq, Repr

/-- Meets subdivision (a): a qualifying degree (P02 or the P03 alternative) and certification or eligibility (P04). -/
/- P01 "unless he or she meets all of the following requirements" -/
def meetsA (c : Case) : Bool :=
  (c.hasQualifyingDegree || c.hasAlternativeDegree) && c.certifiedOrEligibleTherapist

/-- Meets subdivision (b): assistant certification or eligibility (P05). -/
/- P05 "unless he or she at a minimum has current certification, or has eligibility for certification ... as a recreation therapist assistant." -/
def meetsB (c : Case) : Bool :=
  c.certifiedOrEligibleAssistant

/-- True if the person violates the section. Reading: (a) is met by degree (P02 or P03) plus certification/eligibility (P04); using a listed term (P06) is unlawful only if neither (a) nor (b) is met; the "RT" exception of P15 applies. -/
/- P01 "It is unlawful ... to represent himself or herself as a recreation therapist ... unless he or she meets all of the following requirements"
   P05 "No person shall represent himself or herself as a recreation therapist assistant, or represent the services ... as being in any way related to recreation therapy, unless ..."
   P06 "A person who does not meet the requirements of subdivision (a) or (b) may not use any of the following words or abbreviations"
   P15 "the abbreviation RT shall not be construed to include rehabilitation therapist or respiratory therapist."
   Reading: representing as therapist needs (a) alone; assistant and related-services claims and listed terms are fine if (a) or (b) is met. -/
def isViolation (c : Case) : Bool :=
  (c.representsAsTherapist && !meetsA c) ||
  (c.representsAsAssistant && !(meetsA c || meetsB c)) ||
  (c.representsServicesRelatedToRT && !(meetsA c || meetsB c)) ||
  (c.usesListedTerm && !c.termIsRTForRehabOrRespiratory && !(meetsA c || meetsB c))

/-- Cents an injured person may recover in a civil action ($1,500 first violation, $2,500 each later, against that plaintiff; sole remedy); 0 if no violation or not injured. -/
/- P16 "may recover one thousand five hundred dollars ($1,500) for the first violation and two thousand five hundred dollars ($2,500) for each subsequent violation."
   Reading: total is cumulative over the violations against this plaintiff. -/
def damagesCents (c : Case) : Nat :=
  if isViolation c && c.plaintiffInjured && 0 < c.violationsAgainstPlaintiff then
    150000 + 250000 * (c.violationsAgainstPlaintiff - 1)
  else 0

#guard isViolation ({} : Case) == false
#guard isViolation ({ representsAsTherapist := true } : Case) == true
#guard isViolation ({ representsAsTherapist := true, hasQualifyingDegree := true, certifiedOrEligibleTherapist := true } : Case) == false
#guard isViolation ({ representsAsTherapist := true, hasAlternativeDegree := true, certifiedOrEligibleTherapist := true } : Case) == false
#guard isViolation ({ representsAsTherapist := true, hasQualifyingDegree := true } : Case) == true
#guard isViolation ({ representsAsTherapist := true, certifiedOrEligibleTherapist := true } : Case) == true
#guard isViolation ({ representsAsTherapist := true, certifiedOrEligibleAssistant := true } : Case) == true
#guard isViolation ({ representsAsAssistant := true } : Case) == true
#guard isViolation ({ representsAsAssistant := true, certifiedOrEligibleAssistant := true } : Case) == false
#guard isViolation ({ representsServicesRelatedToRT := true } : Case) == true
#guard isViolation ({ usesListedTerm := true } : Case) == true
#guard isViolation ({ usesListedTerm := true, termIsRTForRehabOrRespiratory := true } : Case) == false
#guard isViolation ({ usesListedTerm := true, certifiedOrEligibleAssistant := true } : Case) == false
#guard damagesCents ({ representsAsTherapist := true, plaintiffInjured := true, violationsAgainstPlaintiff := 1 } : Case) == 150000
#guard damagesCents ({ representsAsTherapist := true, plaintiffInjured := true, violationsAgainstPlaintiff := 2 } : Case) == 400000
#guard damagesCents ({ representsAsTherapist := true, plaintiffInjured := true, violationsAgainstPlaintiff := 3 } : Case) == 650000
#guard damagesCents ({ representsAsTherapist := true, violationsAgainstPlaintiff := 1 } : Case) == 0
#guard damagesCents ({ plaintiffInjured := true, violationsAgainstPlaintiff := 1 } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- does nothing (P01): no representation or term use
#guard (isViolation ({} : Case) == false)

-- therapist, unqualified (P01): no degree and no certification
#guard (isViolation ({representsAsTherapist := true} : Case) == true)

-- therapist, degree and certification (P01 P02 P04): meets all of (a)
#guard (isViolation ({representsAsTherapist := true, hasQualifyingDegree := true, certifiedOrEligibleTherapist := true} : Case) == false)

-- therapist, alternative degree and certification (P01 P03 P04): P03 alternative degree satisfies (1)
#guard (isViolation ({representsAsTherapist := true, hasAlternativeDegree := true, certifiedOrEligibleTherapist := true} : Case) == false)

-- therapist, degree but no certification (P01 P04): (2) not met
#guard (isViolation ({representsAsTherapist := true, hasQualifyingDegree := true} : Case) == true)

-- therapist, certification but no degree (P01 P02): (1) not met
#guard (isViolation ({representsAsTherapist := true, certifiedOrEligibleTherapist := true} : Case) == true)

-- therapist, only assistant certification (P01): (a) not met
#guard (isViolation ({representsAsTherapist := true, certifiedOrEligibleAssistant := true} : Case) == true)

-- assistant, assistant certified (P05): meets (b)
#guard (isViolation ({representsAsAssistant := true, certifiedOrEligibleAssistant := true} : Case) == false)

-- assistant, nothing (P05): no assistant certification
#guard (isViolation ({representsAsAssistant := true} : Case) == true)

-- services related to RT, meets (a) (P05): header reading: (a) satisfies 'at a minimum'
#guard (isViolation ({representsServicesRelatedToRT := true, hasQualifyingDegree := true, certifiedOrEligibleTherapist := true} : Case) == false)

-- services related to RT, assistant certified (P05): meets (b)
#guard (isViolation ({representsServicesRelatedToRT := true, certifiedOrEligibleAssistant := true} : Case) == false)

-- services related to RT, nothing (P05): no certification
#guard (isViolation ({representsServicesRelatedToRT := true} : Case) == true)

-- listed term, unqualified (P06): meets neither (a) nor (b)
#guard (isViolation ({usesListedTerm := true} : Case) == true)

-- RT meaning respiratory therapist (P06 P15): RT not construed to include respiratory/rehabilitation therapist
#guard (isViolation ({usesListedTerm := true, termIsRTForRehabOrRespiratory := true} : Case) == false)

-- listed term, assistant certified (P06): meets (b), so (c) does not bar
#guard (isViolation ({usesListedTerm := true, certifiedOrEligibleAssistant := true} : Case) == false)

-- listed term, meets (a) (P06): meets (a)
#guard (isViolation ({usesListedTerm := true, hasAlternativeDegree := true, certifiedOrEligibleTherapist := true} : Case) == false)

-- RT exception but also claims therapist (P01 P15): P15 only affects (c); (a) still violated
#guard (isViolation ({representsAsTherapist := true, usesListedTerm := true, termIsRTForRehabOrRespiratory := true} : Case) == true)

-- damages first violation (P16): $1,500
#guard (damagesCents ({representsAsTherapist := true, plaintiffInjured := true, violationsAgainstPlaintiff := 1} : Case) == 150000)

-- damages two violations (P16): $1,500 + $2,500 = $4,000
#guard (damagesCents ({representsAsTherapist := true, plaintiffInjured := true, violationsAgainstPlaintiff := 2} : Case) == 400000)

-- damages three violations (P16): $1,500 + 2 x $2,500 = $6,500
#guard (damagesCents ({usesListedTerm := true, plaintiffInjured := true, violationsAgainstPlaintiff := 3} : Case) == 650000)

-- not injured (P16): only injured persons recover
#guard (damagesCents ({representsAsTherapist := true, plaintiffInjured := false, violationsAgainstPlaintiff := 2} : Case) == 0)

-- injured but no violation (P16): no violation
#guard (damagesCents ({representsAsTherapist := true, hasQualifyingDegree := true, certifiedOrEligibleTherapist := true, plaintiffInjured := true, violationsAgainstPlaintiff := 1} : Case) == 0)

end CaliforniaLaw.BPC.S17505_2

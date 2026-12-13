/-!
# Civil Code § 1550.5

Status: **passed**

## The law

Stats. 2018, Ch. 92, Sec. 35 (SB 1289, 2017-18 session). In force from 2019-01-01.

**P01** (a) The Legislature finds and declares all of the following:

**P02** (1) The Compassionate Use Act of 1996, an initiative measure enacted by the approval of Proposition 215 at the November 5, 1996, statewide general election, authorized the use of marijuana for medical purposes in this state.

**P03** (2) The Legislature passed the Medical Cannabis Regulation and Safety Act, formerly Chapter 3.5 (commencing with Section 19300) of Division 8 of the Business and Professions Code, to regulate and license medical cannabis in the state.

**P04** (3) The Control, Regulate and Tax Adult Use of Marijuana Act (AUMA), an initiative measure enacted by the approval of Proposition 64 at the November 8, 2016, statewide general election, authorized the consumption of nonmedical marijuana by persons over 21 years of age and provided for the licensure and regulation of certain commercial nonmedical marijuana activities in this state.

**P05** (4) The Legislature passed the Medicinal and Adult-Use Cannabis Regulation and Safety Act (Division 10 (commencing with Section 26000) of the Business and Professions Code) to consolidate the licensure and regulation of certain commercial activities with
respect to medicinal cannabis and nonmedical marijuana, now known as adult-use cannabis.

**P06** (b) Notwithstanding any law, including, but not limited to, Sections 1550, 1667, and 1668 and federal law, commercial activity relating to medicinal cannabis or adult-use cannabis conducted in compliance with California law and any applicable local standards, requirements, and regulations shall be deemed to be all of the following:

**P07** (1) A lawful object of a contract.

**P08** (2) Not contrary to, an express provision of law, any policy of express law, or good morals.

**P09** (3) Not against public policy.
-/

/-!
## Choices made where the text is open

- "Any applicable local standards": if no local standards apply to the activity, I assume compliesWithLocalRules is true. Please confirm the intake sets it that way.
- The deeming applies "notwithstanding ... federal law"; I treat it as only a deeming for contract-law purposes under California law and model nothing about federal law.
- Where no local standards, requirements, or regulations apply at all, the section does not say how `compliesWithLocalRules` should be treated ("any applicable" suggests it is met trivially). This is left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'any applicable local standards' — where no local rules apply, compliesWithLocalRules has to be set to true by the user. The field does not encode this, but it is a fair input convention.
-/

namespace CaliforniaLaw.CIV.S1550_5

/-- A contract involving cannabis commercial activity (CIV 1550.5). -/
structure Case where
  /-- P06(b): the activity is commercial activity relating to medicinal cannabis or adult-use cannabis. -/
  cannabisCommercialActivity : Bool := false
  /-- P06(b): the activity is conducted in compliance with California law. -/
  compliesWithStateLaw : Bool := false
  /-- P06(b): the activity complies with applicable local standards, requirements, and regulations. -/
  compliesWithLocalRules : Bool := false
  deriving DecidableEq, Repr

/-- Whether the activity is deemed a lawful object of a contract, not contrary to express law, policy of express law or good morals, and not against public policy (P06-P09); all three deemings go together. Does NOT cover other contract elements or other grounds of invalidity. -/
/- P06: "Notwithstanding any law, including, but not limited to, Sections 1550, 1667, and 1668 and federal law, commercial activity relating to medicinal cannabis or adult-use cannabis conducted in compliance with California law and any applicable local standards, requirements, and regulations shall be deemed to be all of the following:"
   P07: "(1) A lawful object of a contract."
   P08: "(2) Not contrary to, an express provision of law, any policy of express law, or good morals."
   P09: "(3) Not against public policy."
   All three conditions (commercial activity, state law, local rules) must hold: "and". -/
def deemedLawfulObject (c : Case) : Bool :=
  c.cannabisCommercialActivity && c.compliesWithStateLaw && c.compliesWithLocalRules

#guard deemedLawfulObject { cannabisCommercialActivity := true, compliesWithStateLaw := true, compliesWithLocalRules := true } = true
#guard deemedLawfulObject { cannabisCommercialActivity := false, compliesWithStateLaw := true, compliesWithLocalRules := true } = false
#guard deemedLawfulObject { cannabisCommercialActivity := true, compliesWithStateLaw := false, compliesWithLocalRules := true } = false
#guard deemedLawfulObject { cannabisCommercialActivity := true, compliesWithStateLaw := true, compliesWithLocalRules := false } = false
#guard deemedLawfulObject {} = false
#guard deemedLawfulObject { compliesWithStateLaw := true, compliesWithLocalRules := true } = false
#guard deemedLawfulObject { cannabisCommercialActivity := true } = false
#guard deemedLawfulObject { cannabisCommercialActivity := true, compliesWithStateLaw := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compliant cannabis commerce (P06 P07 P08 P09): cannabis commercial activity complying with state law and local rules is deemed lawful
#guard (deemedLawfulObject {cannabisCommercialActivity := true, compliesWithStateLaw := true, compliesWithLocalRules := true} == true)

-- not cannabis activity (P06): the deeming covers only commercial activity relating to medicinal or adult-use cannabis
#guard (deemedLawfulObject {cannabisCommercialActivity := false, compliesWithStateLaw := true, compliesWithLocalRules := true} == false)

-- cannabis, breaks state law, follows local rules (P06): must be conducted in compliance with California law
#guard (deemedLawfulObject {cannabisCommercialActivity := true, compliesWithStateLaw := false, compliesWithLocalRules := true} == false)

-- cannabis, follows state law, breaks local rules (P06): must also comply with applicable local standards
#guard (deemedLawfulObject {cannabisCommercialActivity := true, compliesWithStateLaw := true, compliesWithLocalRules := false} == false)

-- cannabis, complies with nothing (P06): neither compliance condition is met
#guard (deemedLawfulObject {cannabisCommercialActivity := true, compliesWithStateLaw := false, compliesWithLocalRules := false} == false)

-- all false (P06): no cannabis activity and no compliance
#guard (deemedLawfulObject {} == false)

-- non-cannabis, state only (P06): not cannabis activity
#guard (deemedLawfulObject {compliesWithStateLaw := true} == false)

-- non-cannabis, local only (P06): not cannabis activity
#guard (deemedLawfulObject {compliesWithLocalRules := true} == false)

-- compliant cannabis (decide form) (P06 P07): all conditions met
#guard (decide (deemedLawfulObject {cannabisCommercialActivity := true, compliesWithStateLaw := true, compliesWithLocalRules := true} = true))

-- state-noncompliant (negation) (P06): state compliance missing
#guard (!deemedLawfulObject {cannabisCommercialActivity := true, compliesWithLocalRules := true})

-- local-noncompliant (negation) (P06): local compliance missing
#guard (!deemedLawfulObject {cannabisCommercialActivity := true, compliesWithStateLaw := true})

-- compliance without cannabis (decide form) (P06): section only deems cannabis commercial activity
#guard (decide (deemedLawfulObject {compliesWithStateLaw := true, compliesWithLocalRules := true} = false))

end CaliforniaLaw.CIV.S1550_5

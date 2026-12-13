/-!
# Commercial Code § 1302

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 30 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Except as otherwise provided in subdivision (b) or elsewhere in this code, the effect of provisions of this code may be varied by agreement.

**P02** (b) The obligations of good faith, diligence, reasonableness, and care prescribed by this code may not be disclaimed by agreement.

**P03** The parties, by agreement, may determine the standards by which the performance of those obligations is to be measured if those standards are not manifestly unreasonable.

**P04** Whenever this code requires an action to be taken within a reasonable time, a time that is not manifestly unreasonable may be fixed by agreement.

**P05** (c) The presence of certain provisions of this code of the phrase “unless otherwise agreed,” or words of similar import, does not imply that the effect of other provisions may not be varied
by agreement under this section.
-/

/-!
## Choices made where the text is open

- P03/P04: if another provision of this code forbids variation, does that also block setting standards or fixing a time? I applied codeOtherwiseForbidsVariation only to the plain "vary the effect" kind.
- P03 and P04 allow only standards or times "not manifestly unreasonable"; whether something is manifestly unreasonable is left to a court and comes in as a flag.
- A general variation of effect (P01) that is manifestly unreasonable: P03/P04's limit speaks only to standards and fixed times.
- Setting standards or fixing a time where another part of the code forbids variation: whether the "elsewhere in this code" exception overrides P03/P04.
-/

/-!
## Points a checker marked as unclear or missing

- For setStandards and fixTime the code ignores codeOtherwiseForbidsVariation. The P03/P04 permissions are specific grants in (b), so treating them as not subject to (a)'s 'elsewhere in this code' carve-out is a fair reading.
-/

namespace CaliforniaLaw.COM.S1302

/-- What the parties' agreement tries to do (P01-P04). -/
inductive AgreementKind where
  /-- Varies the effect of some provision of the code (P01). -/
  | varyEffect
  /-- Disclaims the obligations of good faith, diligence, reasonableness, or care (P02). -/
  | disclaimObligation
  /-- Sets standards for measuring performance of those obligations (P03). -/
  | setStandards
  /-- Fixes a time where the code requires action within a reasonable time (P04). -/
  | fixTime
  deriving DecidableEq, Repr

/-- Facts about an agreement under this code. -/
structure Case where
  /-- What the agreement does (P01-P04). -/
  kind : AgreementKind := .varyEffect
  /-- This code, outside this section, provides that the provision cannot be varied by agreement (P01). -/
  codeOtherwiseForbidsVariation : Bool := false
  /-- The provision lacks the phrase "unless otherwise agreed" or similar; this does not change the answer (P05). -/
  lacksUnlessOtherwiseAgreedPhrase : Bool := false
  /-- The standards set or time fixed are manifestly unreasonable (P03, P04). -/
  manifestlyUnreasonable : Bool := false
  deriving DecidableEq, Repr

/-- True when the agreement is effective as allowed by this section (P01-P05). Does NOT cover other validity grounds such as unconscionability. -/
-- P01: "Except as otherwise provided in subdivision (b) or elsewhere in this code, the effect of provisions of this code may be varied by agreement."
-- P02: "The obligations of good faith, diligence, reasonableness, and care ... may not be disclaimed by agreement."
-- P03: "may determine the standards ... if those standards are not manifestly unreasonable."
-- P04: "a time that is not manifestly unreasonable may be fixed by agreement."
-- P05: "The presence of ... 'unless otherwise agreed' ... does not imply that the effect of other provisions may not be varied" -> the lacksUnlessOtherwiseAgreedPhrase flag is ignored.
def agreementPermitted (c : Case) : Bool :=
  match c.kind with
  | .varyEffect => !c.codeOtherwiseForbidsVariation
  | .disclaimObligation => false
  | .setStandards => !c.manifestlyUnreasonable
  | .fixTime => !c.manifestlyUnreasonable

#guard agreementPermitted {}
#guard !agreementPermitted { codeOtherwiseForbidsVariation := true }
#guard agreementPermitted { lacksUnlessOtherwiseAgreedPhrase := true }
#guard !agreementPermitted { kind := .disclaimObligation }
#guard !agreementPermitted { kind := .disclaimObligation, manifestlyUnreasonable := false, codeOtherwiseForbidsVariation := false }
#guard agreementPermitted { kind := .setStandards }
#guard !agreementPermitted { kind := .setStandards, manifestlyUnreasonable := true }
#guard agreementPermitted { kind := .fixTime }
#guard !agreementPermitted { kind := .fixTime, manifestlyUnreasonable := true }
#guard agreementPermitted { kind := .setStandards, lacksUnlessOtherwiseAgreedPhrase := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vary effect (P01): effect may be varied
#guard (agreementPermitted {kind := AgreementKind.varyEffect} == true)

-- vary effect forbidden elsewhere (P01): except as provided elsewhere
#guard (agreementPermitted {kind := AgreementKind.varyEffect, codeOtherwiseForbidsVariation := true} == false)

-- vary effect lacking phrase (P01 P05): no negative implication
#guard (agreementPermitted {kind := AgreementKind.varyEffect, lacksUnlessOtherwiseAgreedPhrase := true} == true)

-- disclaim obligation (P02): may not be disclaimed
#guard (agreementPermitted {kind := AgreementKind.disclaimObligation} == false)

-- disclaim lacking phrase (P02 P05): may not be disclaimed
#guard (agreementPermitted {kind := AgreementKind.disclaimObligation, lacksUnlessOtherwiseAgreedPhrase := true} == false)

-- reasonable standards (P03): not manifestly unreasonable
#guard (agreementPermitted {kind := AgreementKind.setStandards} == true)

-- manifestly unreasonable standards (P03): manifestly unreasonable
#guard (agreementPermitted {kind := AgreementKind.setStandards, manifestlyUnreasonable := true} == false)

-- reasonable fixed time (P04): not manifestly unreasonable
#guard (agreementPermitted {kind := AgreementKind.fixTime} == true)

-- manifestly unreasonable time (P04): manifestly unreasonable
#guard (agreementPermitted {kind := AgreementKind.fixTime, manifestlyUnreasonable := true} == false)

-- fixed time lacking phrase (P04 P05): phrase absence irrelevant
#guard (agreementPermitted {kind := AgreementKind.fixTime, lacksUnlessOtherwiseAgreedPhrase := true} == true)

-- standards lacking phrase (P03 P05): phrase absence irrelevant
#guard (agreementPermitted {kind := AgreementKind.setStandards, lacksUnlessOtherwiseAgreedPhrase := true} == true)

-- disclaim not forbidden elsewhere (P02): (b) forbids regardless
#guard (agreementPermitted {kind := AgreementKind.disclaimObligation, codeOtherwiseForbidsVariation := false} == false)

end CaliforniaLaw.COM.S1302

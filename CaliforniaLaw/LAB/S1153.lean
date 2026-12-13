/-!
# Labor Code § 1153

Status: **passed with doubts**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** It shall be an unfair labor practice for an agricultural employer to do any of the following:

**P02** (a) To interfere with, restrain, or coerce agricultural employees in the exercise of the rights guaranteed in Section 1152.

**P03** (b) To dominate or interfere with the formation or administration of any labor organization or contribute financial or other support to it.

**P04** However, subject to such rules and regulations as may be made and published by the board pursuant to Section 1144, an agricultural employer shall not be prohibited from permitting agricultural employees to confer with him during working hours without loss of time or pay.

**P05** (c) By discrimination in regard to the hiring or tenure of employment, or any term or condition of employment, to encourage or discourage membership in any labor organization.

**P06** Nothing in this part, or in any other statute of this state, shall preclude an agricultural employer from making an agreement with a labor organization (not established, maintained, or assisted by any action defined in this section as an unfair labor practice) to require as a condition of employment, membership therein on or after the fifth day following the beginning of such employment, or the effective date of such agreement whichever is later, if such labor organization is the representative of the agricultural employees as provided in Section 1156 in the appropriate collective-bargaining unit covered by such agreement.

**P07** No employee who has been required to pay dues to a labor organization by virtue of his employment as an agricultural worker during any calendar month, shall be required to pay dues to another labor organization by virtue of similar employment during such month.

**P08** For purposes of this chapter, membership shall mean the satisfaction of all reasonable terms and conditions uniformly applicable to other members in good standing; provided, that such membership shall not be denied or terminated except in compliance with a constitution or bylaws which afford full and fair rights to speech, assembly, and equal voting and membership privileges for all members, and which contain adequate procedures to assure due process to members and applicants for membership.

**P09** (d) To discharge or otherwise discriminate against an agricultural employee because he has filed charges or given testimony under this part.

**P10** (e) To refuse to bargain collectively in good faith with labor organizations certified pursuant to the provisions of Chapter 5 (commencing with Section 1156) of this part.

**P11** (f) To recognize, bargain with, or sign a collective-bargaining agreement with any labor organization not certified pursuant to the provisions of this part.
-/

/-!
## Doubts

- The P06 proviso exists to shelter discrimination that enforces a valid union-security agreement, such as discharge for non-membership, from being a (c) violation. In the facts, the act is a single enum value, and the P06 and P08 fields apply only to the act 'unionSecurityAgreement'. A discharge that enforces a valid clause has to be entered as discriminateForMembership, and nothing can mark it as enforcement of a qualifying agreement. It would therefore come out as an unfair labor practice. For example: A certified union has an untainted agreement requiring membership from the 5th day. The employer discharges an employee who refused to join after day 5, and the employee's membership was handled under fair bylaws. The section says this is not a ULP under (c). The facts force act = discriminateForMembership, which gives ULP.
-/

/-!
## Choices made where the text is open

- P04: conferring during work hours outside the board's Section 1144 rules. I treated it as an unfair labor practice (falling under subdivision (b)). The text does not say so directly.
- P06: "Nothing in this part ... shall preclude" an agreement. I applied it only to the subdivision (c) discrimination act, not to every act. Should it cover other acts too?
- P07 and P08 (dues and the definition of membership) are not modelled. The header has no facts for them.
- Letting employees confer during working hours without loss of pay when not within board rules (e.g. the board made no rules): "subject to such rules" does not say whether the act is permitted or an unfair practice when there are no rules or the act falls outside them.
- A lawful union-security agreement counted against acts other than membership discrimination (e.g. dominate/support org, or dealing with an uncertified org): the facts do not fit together, and it is not clear how the P06 exception applies.
-/

/-!
## Points a checker marked as unclear or missing

- In P04, letting employees confer with pay is 'not prohibited', subject to board rules. The code makes conferring outside board rules an unfair labor practice in every case. The words only take away the safe harbor in that situation; the conduct still has to amount to (b) domination or support. The code's reading is arguable.
- The code applies the P06 union-security proviso only to (c) discrimination. That is a fair reading. The code also folds all of P06's conditions into one flag: the 5th day after the later of hire or effective date, representative under 1156, and not assisted by an unfair labor practice.
- No fact records whether the board has made any rules under 1144 at all. If it has made none, conferring should be unrestricted. With the default conferWithinBoardRules=false the code says this is an unfair labor practice, unless the user treats 'no rules' as being within the rules.
- P07 (no paying dues to two organizations in one month) and P08 (meaning of membership, due-process bylaws) are not modelled.
-/

namespace CaliforniaLaw.LAB.S1153

/-- The kind of act an agricultural employer did (P02-P11). -/
inductive Act where
  /-- P02: interfered with, restrained or coerced employees in exercising Section 1152 rights. -/
  | coerceRights
  /-- P03: dominated or interfered with forming/administering a labor organization, or gave it financial or other support. -/
  | dominateOrSupportOrg
  /-- P04: let employees confer with the employer during working hours without loss of time or pay. -/
  | conferDuringWork
  /-- P05: discriminated in hiring, tenure or terms of employment to encourage or discourage union membership. -/
  | discriminateForMembership
  /-- P09: discharged or discriminated against an employee for filing charges or giving testimony under this part. -/
  | retaliateForCharges
  /-- P10: refused to bargain in good faith with a labor organization certified under Chapter 5. -/
  | refuseToBargain
  /-- P11: recognized, bargained with, or signed a contract with a labor organization not certified under this part. -/
  | dealWithUncertifiedOrg
  /-- Any other act. -/
  | other
  deriving DecidableEq, Repr

/-- The facts of one employer act. -/
structure Case where
  /-- The act done (P02-P11). -/
  act : Act := Act.other
  /-- P04: the conferring act was within rules the board made and published under Section 1144. -/
  conferWithinBoardRules : Bool := false
  /-- P06: the act was a lawful union-security agreement: with a labor organization that is the Section 1156 representative of the appropriate unit and not established, maintained or assisted by an unfair labor practice, requiring membership only on or after the fifth day after employment began or the agreement's effective date, whichever is later. -/
  lawfulUnionSecurityAgreement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is an unfair labor practice by an agricultural employer under this section (P01-P11), counting the exceptions in P04 and P06. Does NOT cover remedies or procedure. -/
-- P02 (a): "To interfere with, restrain, or coerce agricultural employees in the exercise of the rights guaranteed in Section 1152."
-- P03 (b): "To dominate or interfere with the formation or administration of any labor organization or contribute financial or other support to it."
-- P04: "However, subject to such rules and regulations as may be made and published by the board pursuant to
-- Section 1144, an agricultural employer shall not be prohibited from permitting agricultural employees to confer
-- with him during working hours without loss of time or pay."
--   Reading chosen: conferring is not an unfair labor practice when within the board rules; outside them it is
--   treated as falling under (b) and so is one.
-- P05 (c): "By discrimination in regard to the hiring or tenure of employment ... to encourage or discourage membership in any labor organization."
-- P06: "Nothing in this part ... shall preclude an agricultural employer from making an agreement with a labor
-- organization ... to require as a condition of employment, membership therein on or after the fifth day ..."
--   Reading chosen: this exception attaches only to the (c) discrimination act.
-- P09 (d), P10 (e), P11 (f): discharge for charges/testimony; refusal to bargain with a certified organization;
-- recognizing/bargaining with an uncertified organization. Each is an unfair labor practice.
def isUnfairLaborPractice (c : Case) : Bool :=
  match c.act with
  | .coerceRights => true
  | .dominateOrSupportOrg => true
  | .conferDuringWork => !c.conferWithinBoardRules
  | .discriminateForMembership => !c.lawfulUnionSecurityAgreement
  | .retaliateForCharges => true
  | .refuseToBargain => true
  | .dealWithUncertifiedOrg => true
  | .other => false

#guard isUnfairLaborPractice { act := .coerceRights } == true
#guard isUnfairLaborPractice { act := .dominateOrSupportOrg } == true
#guard isUnfairLaborPractice { act := .conferDuringWork, conferWithinBoardRules := true } == false
#guard isUnfairLaborPractice { act := .conferDuringWork, conferWithinBoardRules := false } == true
#guard isUnfairLaborPractice { act := .discriminateForMembership } == true
#guard isUnfairLaborPractice { act := .discriminateForMembership, lawfulUnionSecurityAgreement := true } == false
#guard isUnfairLaborPractice { act := .retaliateForCharges } == true
#guard isUnfairLaborPractice { act := .refuseToBargain } == true
#guard isUnfairLaborPractice { act := .dealWithUncertifiedOrg } == true
#guard isUnfairLaborPractice { act := .dealWithUncertifiedOrg, lawfulUnionSecurityAgreement := true } == true
#guard isUnfairLaborPractice { act := .other } == false
#guard isUnfairLaborPractice {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- coerce rights (P01 P02): subdivision (a)
#guard (isUnfairLaborPractice { act := Act.coerceRights } == true)

-- dominate or support org (P01 P03): subdivision (b)
#guard (isUnfairLaborPractice { act := Act.dominateOrSupportOrg } == true)

-- discriminate for membership (P01 P05): subdivision (c)
#guard (isUnfairLaborPractice { act := Act.discriminateForMembership } == true)

-- retaliate for charges (P01 P09): subdivision (d)
#guard (isUnfairLaborPractice { act := Act.retaliateForCharges } == true)

-- refuse to bargain (P01 P10): subdivision (e)
#guard (isUnfairLaborPractice { act := Act.refuseToBargain } == true)

-- deal with uncertified org (P01 P11): subdivision (f)
#guard (isUnfairLaborPractice { act := Act.dealWithUncertifiedOrg } == true)

-- other act (P01): not listed
#guard (isUnfairLaborPractice { act := Act.other } == false)

-- default case (P01): default act is other
#guard (isUnfairLaborPractice {} == false)

-- confer during work within board rules (P04): employer not prohibited from permitting conferring without loss of time or pay
#guard (isUnfairLaborPractice { act := Act.conferDuringWork, conferWithinBoardRules := true } == false)

-- lawful union-security agreement (P05 P06): nothing precludes such an agreement
#guard (isUnfairLaborPractice { act := Act.discriminateForMembership, lawfulUnionSecurityAgreement := true } == false)

-- retaliate, board-rules flag irrelevant (P04 P09): P04 exception covers only conferring
#guard (isUnfairLaborPractice { act := Act.retaliateForCharges, conferWithinBoardRules := true } == true)

-- refuse to bargain, board-rules flag irrelevant (P04 P10): P04 exception covers only conferring
#guard (isUnfairLaborPractice { act := Act.refuseToBargain, conferWithinBoardRules := true } == true)

-- coerce, board-rules flag irrelevant (P02 P04): P04 exception covers only conferring
#guard (isUnfairLaborPractice { act := Act.coerceRights, conferWithinBoardRules := true } == true)

-- other act with lawful agreement flag (P06): not listed
#guard (isUnfairLaborPractice { act := Act.other, lawfulUnionSecurityAgreement := true } == false)

-- other act with board-rules flag (P04): not listed
#guard (isUnfairLaborPractice { act := Act.other, conferWithinBoardRules := true } == false)

end CaliforniaLaw.LAB.S1153

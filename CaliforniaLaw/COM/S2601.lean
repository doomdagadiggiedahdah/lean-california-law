/-!
# Commercial Code § 2601

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Subject to the provisions of this division on breach in installment contracts (Section 2612) and unless otherwise agreed under the sections on contractual limitations of remedy (Sections 2718 and 2719), if the goods or the tender of delivery fail in any respect to conform to the contract, the buyer may

**P02** (a) Reject the whole; or
(b) Accept the whole; or

**P03** (c) Accept any commercial unit or units and reject the rest.
-/

/-!
## Choices made where the text is open

- Does any agreed limitation of remedy remove all three options, or only the part it actually limits? Modelled as removing the section's grant entirely.
- Does "subject to ... Section 2612" remove the whole section for every installment contract, or only to the extent 2612 differs? Modelled as removing it entirely, since 2612 is not in the text.
- "Commercial unit" is not defined here; the header fact acceptedPartIsWholeCommercialUnits is taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- 'Subject to ... Section 2612' is modeled as taking installment contracts entirely out of this section (returns false = 'not given by this section'); the text only says the section is subject to 2612, whose content is not in the files, so treating it as decided elsewhere is a fair choice.
- 'unless otherwise agreed under Sections 2718 and 2719' is a single Bool that removes all three options; whether an agreement limits only some options cannot be expressed, but the content of 2718/2719 is outside the section.
-/

namespace CaliforniaLaw.COM.S2601

/-- Which option the buyer chooses (P02, P03). -/
inductive Choice where
  /-- Reject the whole (P02 (a)). -/
  | rejectWhole
  /-- Accept the whole (P02 (b)). -/
  | acceptWhole
  /-- Accept any commercial unit or units and reject the rest (P03 (c)). -/
  | acceptSomeRejectRest
  deriving DecidableEq, Repr

/-- Facts about a buyer facing a delivery of goods under a sales contract. -/
structure Case where
  /-- True if the goods or the tender of delivery fail to conform to the contract in any respect (P01). -/
  nonconforming : Bool := false
  /-- True if this is an installment contract, so that the division's rules on breach in installment contracts (Section 2612) govern instead (P01). -/
  installmentContract : Bool := false
  /-- True if the parties agreed otherwise through a contractual limitation of remedy under Section 2718 or 2719 (P01). -/
  limitationOfRemedyAgreed : Bool := false
  /-- The option the buyer wants to use (P02, P03). -/
  choice : Choice := .rejectWhole
  /-- Only meaningful for `acceptSomeRejectRest`: true if the part accepted consists of whole commercial units (P03). -/
  acceptedPartIsWholeCommercialUnits : Bool := true
  deriving DecidableEq, Repr

-- "Subject to the provisions of this division on breach in installment contracts (Section 2612) and
-- unless otherwise agreed under the sections on contractual limitations of remedy (Sections 2718 and
-- 2719), if the goods or the tender of delivery fail in any respect to conform to the contract, the
-- buyer may (a) Reject the whole; or (b) Accept the whole; or (c) Accept any commercial unit or units
-- and reject the rest."
-- Nonconformity is required; installment contracts and agreed limits take the section out.
-- Option (c) requires the accepted part to be whole commercial units.
/-- True if this section gives the buyer the right to use the chosen option. False means this section does not give it (including installment contracts and agreed limits, which are decided elsewhere); it does not mean the option is forbidden. Does NOT cover timing or notice of rejection or acceptance. -/
def buyerMayChoose (c : Case) : Bool :=
  c.nonconforming && !c.installmentContract && !c.limitationOfRemedyAgreed &&
    (match c.choice with
     | .rejectWhole => true
     | .acceptWhole => true
     | .acceptSomeRejectRest => c.acceptedPartIsWholeCommercialUnits)

#guard buyerMayChoose { nonconforming := true } = true
#guard buyerMayChoose { nonconforming := false } = false
#guard buyerMayChoose { nonconforming := true, choice := .acceptWhole } = true
#guard buyerMayChoose { nonconforming := true, choice := .acceptSomeRejectRest } = true
#guard buyerMayChoose { nonconforming := true, choice := .acceptSomeRejectRest, acceptedPartIsWholeCommercialUnits := false } = false
#guard buyerMayChoose { nonconforming := true, choice := .rejectWhole, acceptedPartIsWholeCommercialUnits := false } = true
#guard buyerMayChoose { nonconforming := true, installmentContract := true } = false
#guard buyerMayChoose { nonconforming := true, limitationOfRemedyAgreed := true } = false
#guard buyerMayChoose { nonconforming := false, choice := .acceptWhole } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nonconforming, reject whole (P01 P02): (a)
#guard (buyerMayChoose { nonconforming := true, choice := .rejectWhole } == true)

-- nonconforming, accept whole (P01 P02): (b)
#guard (buyerMayChoose { nonconforming := true, choice := .acceptWhole } == true)

-- nonconforming, accept units reject rest (P01 P03): (c)
#guard (buyerMayChoose { nonconforming := true, choice := .acceptSomeRejectRest, acceptedPartIsWholeCommercialUnits := true } == true)

-- partial acceptance not by commercial units (P03): (c) is by commercial unit or units
#guard (buyerMayChoose { nonconforming := true, choice := .acceptSomeRejectRest, acceptedPartIsWholeCommercialUnits := false } == false)

-- unit flag irrelevant to reject whole (P02): flag only for (c)
#guard (buyerMayChoose { nonconforming := true, choice := .rejectWhole, acceptedPartIsWholeCommercialUnits := false } == true)

-- conforming goods, reject whole (P01): section applies only to nonconforming goods
#guard (buyerMayChoose { nonconforming := false, choice := .rejectWhole } == false)

-- conforming goods, partial (P01): section applies only to nonconforming goods
#guard (buyerMayChoose { nonconforming := false, choice := .acceptSomeRejectRest } == false)

-- installment contract (P01): subject to Section 2612
#guard (buyerMayChoose { nonconforming := true, installmentContract := true, choice := .rejectWhole } == false)

-- agreed limitation of remedy (P01): unless otherwise agreed
#guard (buyerMayChoose { nonconforming := true, limitationOfRemedyAgreed := true, choice := .rejectWhole } == false)

-- installment and limitation, partial (P01): both exclusions
#guard (buyerMayChoose { nonconforming := true, installmentContract := true, limitationOfRemedyAgreed := true, choice := .acceptSomeRejectRest } == false)

-- limitation, accept whole (P01): unless otherwise agreed
#guard (buyerMayChoose { nonconforming := true, limitationOfRemedyAgreed := true, choice := .acceptWhole } == false)

-- installment, partial by units (P01 P03): subject to Section 2612
#guard (buyerMayChoose { nonconforming := true, installmentContract := true, choice := .acceptSomeRejectRest } == false)

end CaliforniaLaw.COM.S2601

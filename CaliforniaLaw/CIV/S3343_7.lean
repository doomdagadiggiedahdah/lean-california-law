/-!
# Civil Code § 3343.7

Status: **passed**

## The law

Stats. 1989, Ch. 1380, Sec. 2 (SB 930, 1989-90 session). In force from 1990-01-01.

**P01** An action may be brought against any nonprofit organization operated on a cooperative basis by and for independent retailers which wholesales goods and services primarily to its member retailers as described in paragraph (3) of subdivision (d) of Section 20001 of the Business and Professions Code or subdivision (c) of Section 31005 of the Corporations Code, for rescission of a membership contract entered into, or for any damages sustained, as a consequence of being fraudulently induced to join the organization.

**P02** For purposes of this section, “fraudulently induced” means the misrepresentation of a material fact, or the omission of a material fact,
including the failure of the organization to disclose all information required under subparagraph (H) of paragraph (3) of subdivision (d) of Section 20001 of the Business and Professions Code or paragraph (8) of subdivision (c) of Section 31005 of the Corporations Code, unless the defendant proves that the plaintiff knew the facts concerning the untruth or omission or that the defendant exercised reasonable care and did not know (or if the defendant had exercised reasonable care would not have known) of the untruth or omission.
-/

/-!
## Choices made where the text is open

- Header gap: no fact says the plaintiff actually joined the organization or entered a membership contract (the section covers rescission of a "membership contract entered into"). I did not model it.
- Does the "unless" defense (plaintiff knew, or defendant used reasonable care) apply to both misrepresentation and omission? I applied it to both.
- The "or" between the two defenses: I treat either one alone as enough to defeat the claim. The second defense ("exercised reasonable care and did not know") is one yes/no from the header.
- Does "fraudulently induced" require that the inducement caused the joining? I required the inducedToJoin fact, from "as a consequence of".
- Materiality is built into the misrepresentation and omission facts; whether a fact is material is a court question.
- Burden: the defenses are only effective if the defendant "proves" them, so the facts are about proof, not mere assertion.
-/

/-!
## Points a checker marked as unclear or missing

- the second defense (reasonable care and did not know / would not have known) is collapsed into one Bool; this matches the either-defense structure of P02.
- 'as a consequence of being fraudulently induced to join' is modeled as an inducedToJoin causation flag required for the action; fair reading.
-/

namespace CaliforniaLaw.CIV.S3343_7

/-- Facts about a claim by a person who joined a retailer cooperative. -/
structure Case where
  /-- P01: the defendant is a nonprofit organization. -/
  defendantNonprofit : Bool := false
  /-- P01: operated on a cooperative basis by and for independent retailers. -/
  operatedCooperativelyForIndependentRetailers : Bool := false
  /-- P01: wholesales goods and services primarily to its member retailers, as described in B&P Code 20001(d)(3) or Corp. Code 31005(c) (one yes/no for that cross-reference). -/
  wholesalesPrimarilyToMembersAsDescribed : Bool := false
  /-- P01: the plaintiff seeks rescission of the membership contract or damages. -/
  seeksRescissionOrDamages : Bool := false
  /-- P02: the organization misrepresented a material fact. -/
  misrepresentedMaterialFact : Bool := false
  /-- P02: the organization omitted a material fact (including failing to disclose information required under B&P 20001(d)(3)(H) or Corp. 31005(c)(8)). -/
  omittedMaterialFact : Bool := false
  /-- P02: the plaintiff was induced to join because of that misrepresentation or omission. -/
  inducedToJoin : Bool := false
  /-- P02: the defendant proves the plaintiff knew the facts about the untruth or omission. -/
  defendantProvesPlaintiffKnew : Bool := false
  /-- P02: the defendant proves it exercised reasonable care and did not know (and with reasonable care would not have known) of the untruth or omission (a court question, one yes/no). -/
  defendantProvesReasonableCareNoKnowledge : Bool := false
  deriving DecidableEq, Repr

-- Helper (not part of the header).
/- P02: "'fraudulently induced' means the misrepresentation of a material fact, or the omission of a
   material fact, ... unless the defendant proves that the plaintiff knew the facts concerning the
   untruth or omission or that the defendant exercised reasonable care and did not know (or if the
   defendant had exercised reasonable care would not have known) of the untruth or omission."
   The "unless" attaches to the whole definition; either defense defeats it. The plaintiff must have
   been induced to join (P01 "as a consequence of"). -/
def fraudulentlyInduced (c : Case) : Bool :=
  (c.misrepresentedMaterialFact || c.omittedMaterialFact) && c.inducedToJoin
    && !(c.defendantProvesPlaintiffKnew || c.defendantProvesReasonableCareNoKnowledge)

/-- Whether the plaintiff may bring an action under this section against the defendant (true = action available, with P02 defenses not established).
Does not cover who wins or the amount of damages. -/
/- P01: "An action may be brought against any nonprofit organization operated on a cooperative basis by and
   for independent retailers which wholesales goods and services primarily to its member retailers as
   described in ... for rescission of a membership contract entered into, or for any damages sustained,
   as a consequence of being fraudulently induced to join the organization." -/
def mayBringAction (c : Case) : Bool :=
  c.defendantNonprofit && c.operatedCooperativelyForIndependentRetailers
    && c.wholesalesPrimarilyToMembersAsDescribed && c.seeksRescissionOrDamages
    && fraudulentlyInduced c

def okCase : Case :=
  { defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true,
    wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true,
    misrepresentedMaterialFact := true, inducedToJoin := true }

#guard mayBringAction okCase == true
#guard mayBringAction { okCase with misrepresentedMaterialFact := false, omittedMaterialFact := true } == true
#guard mayBringAction { okCase with misrepresentedMaterialFact := false } == false
#guard mayBringAction { okCase with inducedToJoin := false } == false
#guard mayBringAction { okCase with defendantNonprofit := false } == false
#guard mayBringAction { okCase with operatedCooperativelyForIndependentRetailers := false } == false
#guard mayBringAction { okCase with wholesalesPrimarilyToMembersAsDescribed := false } == false
#guard mayBringAction { okCase with seeksRescissionOrDamages := false } == false
#guard mayBringAction { okCase with defendantProvesPlaintiffKnew := true } == false
#guard mayBringAction { okCase with defendantProvesReasonableCareNoKnowledge := true } == false
#guard mayBringAction { okCase with defendantProvesPlaintiffKnew := true, defendantProvesReasonableCareNoKnowledge := true } == false
#guard mayBringAction {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- misrepresentation all elements (P01 P02): fraudulently induced by misrepresentation
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := true} == true)

-- omission all elements (P01 P02): omission of material fact counts
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, omittedMaterialFact := true, inducedToJoin := true} == true)

-- both misrep and omission (P01 P02): either suffices
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, omittedMaterialFact := true, inducedToJoin := true} == true)

-- no misrep or omission (P01 P02): no fraudulent inducement
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, inducedToJoin := true} == false)

-- not nonprofit (P01): defendant must be nonprofit
#guard (mayBringAction {defendantNonprofit := false, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := true} == false)

-- not cooperative (P01): must be cooperative for independent retailers
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := false, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := true} == false)

-- not wholesaling to members (P01): must wholesale primarily to members as described
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := false, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := true} == false)

-- no rescission or damages sought (P01): action is for rescission or damages
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := false, misrepresentedMaterialFact := true, inducedToJoin := true} == false)

-- not induced to join (P01 P02): must be a consequence of being induced to join
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := false} == false)

-- plaintiff knew (P02): defense: plaintiff knew facts
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := true, defendantProvesPlaintiffKnew := true} == false)

-- reasonable care defense (P02): defense: reasonable care and no knowledge
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, omittedMaterialFact := true, inducedToJoin := true, defendantProvesReasonableCareNoKnowledge := true} == false)

-- both defenses (P02): either defense defeats
#guard (mayBringAction {defendantNonprofit := true, operatedCooperativelyForIndependentRetailers := true, wholesalesPrimarilyToMembersAsDescribed := true, seeksRescissionOrDamages := true, misrepresentedMaterialFact := true, inducedToJoin := true, defendantProvesPlaintiffKnew := true, defendantProvesReasonableCareNoKnowledge := true} == false)

-- nothing (P01): no elements
#guard (mayBringAction {} == false)

end CaliforniaLaw.CIV.S3343_7

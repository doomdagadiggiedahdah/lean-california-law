/-!
# Penal Code § 494

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** All the provisions of this Chapter apply where the property taken is an instrument for the payment of money, evidence of debt, public security, or passage ticket, completed and ready to be issued or delivered, although the same has never been issued or delivered by the makers thereof to any person as a purchaser or owner.
-/

/-!
## Choices made where the text is open

- "Completed and ready to be issued or delivered" could attach only to "passage ticket" or to all four listed kinds. I applied it to all four, as the header does.
- "Although the same has never been issued": the section says never-issued property is covered, but it does not say anything about property that was issued. I did not use `everIssuedOrDelivered`, so issued property is covered too if complete and ready. A person should confirm.
- A listed instrument, completed and ready, that HAS been issued or delivered: the section says the Chapter applies "although" never issued, which may mean it applies regardless of issuance, or the function may be meant to cover only the never-issued case (issued instruments being covered on other grounds).
-/

/-!
## Points a checker marked as unclear or missing

- The code applies 'completed and ready to be issued or delivered' to all four listed kinds, not only to 'passage ticket'. That is the natural reading.
-/

namespace CaliforniaLaw.PEN.S494

/-- Kind of property taken (P01). -/
inductive PropertyKind where
  /-- Instrument for the payment of money. -/
  | paymentInstrument
  /-- Evidence of debt. -/
  | evidenceOfDebt
  /-- Public security. -/
  | publicSecurity
  /-- Passage ticket. -/
  | passageTicket
  /-- Any other property. -/
  | other
  deriving DecidableEq, Repr

/-- Property taken. -/
structure Case where
  /-- Kind of property taken (P01). -/
  kind : PropertyKind := PropertyKind.other
  /-- The instrument is completed and ready to be issued or delivered (P01). -/
  completedAndReady : Bool := false
  /-- The makers ever issued or delivered it to a purchaser or owner (P01). -/
  everIssuedOrDelivered : Bool := false
  deriving DecidableEq, Repr

/-- True if this section makes the provisions of the Chapter apply to the property as an instrument, even though never issued: it is one of the listed kinds and completed and ready. Does NOT cover whether the Chapter applies to it on other grounds. -/
/- "All the provisions of this Chapter apply where the property taken is an instrument for
   the payment of money, evidence of debt, public security, or passage ticket, completed
   and ready to be issued or delivered, although the same has never been issued or
   delivered by the makers thereof to any person as a purchaser or owner."
   Plainest reading: "completed and ready" qualifies every listed kind. Whether it was ever
   issued does not matter. -/
def chapterAppliesByThisSection (c : Case) : Bool :=
  let listed := match c.kind with
    | PropertyKind.other => false
    | _ => true
  listed && c.completedAndReady

#guard chapterAppliesByThisSection { kind := PropertyKind.paymentInstrument, completedAndReady := true } == true
#guard chapterAppliesByThisSection { kind := PropertyKind.evidenceOfDebt, completedAndReady := true } == true
#guard chapterAppliesByThisSection { kind := PropertyKind.publicSecurity, completedAndReady := true } == true
#guard chapterAppliesByThisSection { kind := PropertyKind.passageTicket, completedAndReady := true } == true
#guard chapterAppliesByThisSection { kind := PropertyKind.passageTicket, completedAndReady := false } == false
#guard chapterAppliesByThisSection { kind := PropertyKind.other, completedAndReady := true } == false
#guard chapterAppliesByThisSection { kind := PropertyKind.paymentInstrument, completedAndReady := true, everIssuedOrDelivered := true } == true
#guard chapterAppliesByThisSection { kind := PropertyKind.publicSecurity, completedAndReady := true, everIssuedOrDelivered := false } == true
#guard chapterAppliesByThisSection { } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payment instrument completed, never issued (P01): listed kind, completed and ready, never issued
#guard (chapterAppliesByThisSection {kind := PropertyKind.paymentInstrument, completedAndReady := true, everIssuedOrDelivered := false} == true)

-- evidence of debt completed, never issued (P01): listed kind, completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.evidenceOfDebt, completedAndReady := true} == true)

-- public security completed, never issued (P01): listed kind, completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.publicSecurity, completedAndReady := true} == true)

-- passage ticket completed, never issued (P01): listed kind, completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.passageTicket, completedAndReady := true} == true)

-- payment instrument not completed (P01): must be completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.paymentInstrument, completedAndReady := false} == false)

-- evidence of debt not completed (P01): must be completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.evidenceOfDebt, completedAndReady := false} == false)

-- public security not completed (P01): must be completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.publicSecurity, completedAndReady := false} == false)

-- passage ticket not completed (P01): must be completed and ready
#guard (chapterAppliesByThisSection {kind := PropertyKind.passageTicket, completedAndReady := false} == false)

-- other property completed (P01): not a listed kind
#guard (chapterAppliesByThisSection {kind := PropertyKind.other, completedAndReady := true} == false)

-- other property not completed (P01): not a listed kind and not completed
#guard (chapterAppliesByThisSection {kind := PropertyKind.other, completedAndReady := false} == false)

-- all defaults (P01): other kind, not completed
#guard (chapterAppliesByThisSection {} == false)

-- passage ticket completed, explicitly never issued (P01): applies although never issued
#guard (chapterAppliesByThisSection {kind := PropertyKind.passageTicket, completedAndReady := true, everIssuedOrDelivered := false} == true)

end CaliforniaLaw.PEN.S494

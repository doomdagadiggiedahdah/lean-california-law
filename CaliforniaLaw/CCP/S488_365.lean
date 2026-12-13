/-!
# Code of Civil Procedure § 488.365

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** To attach goods in the possession of a bailee (as defined in Section 7102 of the Commercial Code) other than one who has issued a negotiable document of title therefor, the levying officer shall comply with Section 700.060.
-/

/-!
## Points a checker marked as unclear or missing

- No fact separates 'a negotiable document was issued for these goods' from one issued by someone other than the bailee. The single flag presumes it was issued by the bailee holding the goods.
-/

namespace CaliforniaLaw.CCP.S488_365

/-- Facts about attaching goods held by a bailee (CCP 488.365). -/
structure Case where
  /-- The goods are in the possession of a bailee (as defined in Commercial Code 7102; decided elsewhere, one yes/no) (P01). -/
  inBaileePossession : Bool := false
  /-- The bailee has issued a negotiable document of title for the goods (P01). -/
  negotiableDocumentIssued : Bool := false
  deriving DecidableEq, Repr

/-- Whether the levying officer must comply with Section 700.060 to attach the goods (P01). Does NOT cover what other procedure applies when this is false. -/
/- "To attach goods in the possession of a bailee ... other than one who has issued a negotiable document of title therefor, the levying officer shall comply with Section 700.060." -/
def mustComplyWith700060 (c : Case) : Bool :=
  c.inBaileePossession && !c.negotiableDocumentIssued

#guard mustComplyWith700060 { } == false
#guard mustComplyWith700060 { inBaileePossession := true } == true
#guard mustComplyWith700060 { inBaileePossession := true, negotiableDocumentIssued := true } == false
#guard mustComplyWith700060 { negotiableDocumentIssued := true } == false
#guard mustComplyWith700060 { inBaileePossession := false, negotiableDocumentIssued := false } == false
#guard mustComplyWith700060 { inBaileePossession := true, negotiableDocumentIssued := false } == true
#guard mustComplyWith700060 { inBaileePossession := true, negotiableDocumentIssued := true } == false
#guard mustComplyWith700060 { inBaileePossession := false, negotiableDocumentIssued := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bailee, no negotiable document (P01): bailee other than one that issued a negotiable document
#guard (mustComplyWith700060 {inBaileePossession := true, negotiableDocumentIssued := false} == true)

-- bailee, negotiable document issued (P01): excluded bailee
#guard (mustComplyWith700060 {inBaileePossession := true, negotiableDocumentIssued := true} == false)

-- not bailee, no document (P01): section only covers goods with a bailee
#guard (mustComplyWith700060 {inBaileePossession := false, negotiableDocumentIssued := false} == false)

-- not bailee, document (P01): not with a bailee and document issued
#guard (mustComplyWith700060 {inBaileePossession := false, negotiableDocumentIssued := true} == false)

-- defaults (P01): no bailee
#guard (mustComplyWith700060 {} == false)

-- bailee only via default doc (P01): no negotiable document by default
#guard (mustComplyWith700060 {inBaileePossession := true} == true)

-- document only (P01): not with a bailee
#guard (mustComplyWith700060 {negotiableDocumentIssued := true} == false)

-- bailee no doc, decide form (P01): same as first case, field order swapped
#guard (decide (mustComplyWith700060 {negotiableDocumentIssued := false, inBaileePossession := true} = true))

-- bailee with doc, negated (P01): negotiable document excludes
#guard (!(mustComplyWith700060 {negotiableDocumentIssued := true, inBaileePossession := true}))

-- bailee with vs without document differ (P01): the negotiable document is what flips the result
#guard (mustComplyWith700060 {inBaileePossession := true} != mustComplyWith700060 {inBaileePossession := true, negotiableDocumentIssued := true})

-- not bailee, decide form (P01): not with a bailee
#guard (decide (mustComplyWith700060 {inBaileePossession := false} = false))

-- not bailee with doc, decide form (P01): neither condition favourable
#guard (decide (mustComplyWith700060 {negotiableDocumentIssued := true, inBaileePossession := false} = false))

end CaliforniaLaw.CCP.S488_365

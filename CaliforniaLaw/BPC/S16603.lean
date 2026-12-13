/-!
# Business and Professions Code § 16603

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 49. In force from 1984-01-01.

**P01** Every person who, as a condition to a sale or consignment of any magazine, book, or other publication requires that the purchaser or consignee purchase or receive for sale any horror comic book, is guilty of a misdemeanor, punishable by imprisonment in the county jail not exceeding six months, or by fine not exceeding one thousand dollars ($1,000), or by both.

**P02** This section is not intended to prohibit an agreement requiring a person to purchase or accept on consignment a minimum number of copies of a single edition or issue of a magazine or of a particular book or other particular publication.

**P03** As used in this section “person” includes a corporation, partnership, or other association.

**P04** As used in this section “horror comic book” means any book or booklet in which an account of the commission or attempted commission of the crime of arson, assault with caustic chemicals, assault with a deadly weapon, burglary, kidnapping, mayhem, murder, rape, robbery, theft, or voluntary manslaughter is set forth by means of a series of five or more drawings or photographs in sequence, which are accompanied by either narrative writing or words represented as spoken by a pictured character, whether such narrative words appear in balloons, captions or on or immediately adjacent to the photograph or drawing.
-/

/-!
## Choices made where the text is open

- The section says imprisonment "or by fine ... or by both". Only the maximums are modelled, as the header says.
- The minimum-copies carve-out says "not intended to prohibit". I treat an agreement that is only a minimum-copies agreement as not a violation (header fact isMinimumCopiesAgreementOnly). If the requirement also covers a horror comic, the carve-out does not apply.
- "Sequence" of five or more drawings: whether the five must be consecutive or all about the same crime is not clear. I use the header's sequenceCount (5 or more is enough).
- "Book or booklet" in the definition versus "magazine" in the main rule: I rely on the header's itemIsBookOrBooklet, so a magazine-format comic is not covered unless the header marks it a book or booklet.
-/

/-!
## Points a checker marked as unclear or missing

- isMinimumCopiesAgreementOnly excludes a violation even when the item required is a horror comic. P02 says the section does not prohibit minimum-copies agreements for a single edition or particular publication. Whether that shields a required minimum of a *different* horror comic publication is ambiguous: the field says 'only requirement', and the caller decides.
- Option CrimeKind cannot represent a book that recounts several crimes, but isSome still gives the right answer.
-/

namespace CaliforniaLaw.BPC.S16603

/-- The crimes listed in the horror comic book definition (P04). -/
inductive CrimeKind where
  | arson
  | assaultWithCausticChemicals
  | assaultWithDeadlyWeapon
  | burglary
  | kidnapping
  | mayhem
  | murder
  | rape
  | robbery
  | theft
  | voluntaryManslaughter
  deriving DecidableEq, Repr

/-- Facts about a seller's requirement and the item required. -/
structure Case where
  /-- The sale or consignment is of a magazine, book, or other publication (P01). -/
  isSaleOrConsignmentOfPublication : Bool := false
  /-- The person required the purchaser or consignee to purchase or receive for sale the item, as a condition of the sale or consignment (P01). -/
  requiredAsCondition : Bool := false
  /-- The required item is a book or booklet (P04). -/
  itemIsBookOrBooklet : Bool := false
  /-- The crime whose commission or attempted commission is recounted in the item, if it is one of the listed crimes; none if not (P04). -/
  crimeShown : Option CrimeKind := none
  /-- Number of drawings or photographs in sequence that tell the account (P04). -/
  sequenceCount : Nat := 0
  /-- The sequence is accompanied by narrative writing or words represented as spoken by a pictured character (P04). -/
  hasNarrativeOrSpokenWords : Bool := false
  /-- The only requirement is an agreement to buy or take on consignment a minimum number of copies of a single edition or issue, or of a particular publication (P02). -/
  isMinimumCopiesAgreementOnly : Bool := false
  deriving DecidableEq, Repr

-- "'horror comic book' means any book or booklet in which an account of the commission or
-- attempted commission of the crime of arson, ... or voluntary manslaughter is set forth by means
-- of a series of five or more drawings or photographs in sequence, which are accompanied by either
-- narrative writing or words represented as spoken by a pictured character"
def isHorrorComic (c : Case) : Bool :=
  c.itemIsBookOrBooklet && c.crimeShown.isSome && c.sequenceCount ≥ 5 && c.hasNarrativeOrSpokenWords

/-- Whether the person is guilty of the misdemeanor of requiring purchase of a horror comic book as a condition of sale (P01, P02, P04). Person includes corporations, partnerships, associations (P03). -/
-- "Every person who, as a condition to a sale or consignment of any magazine, book, or other
-- publication requires that the purchaser or consignee purchase or receive for sale any horror
-- comic book, is guilty of a misdemeanor." (P02) "This section is not intended to prohibit an
-- agreement requiring a person to purchase or accept on consignment a minimum number of copies of
-- a single edition or issue ..." - an agreement that is only that is not a violation.
def violation (c : Case) : Bool :=
  c.isSaleOrConsignmentOfPublication && c.requiredAsCondition && isHorrorComic c
    && !c.isMinimumCopiesAgreementOnly

/-- Maximum fine in cents on conviction: 100000 if violation, else 0 (P01). -/
-- "fine not exceeding one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if violation c then 100000 else 0

/-- Maximum county jail term in months on conviction: 6 if violation, else 0 (P01). -/
-- "imprisonment in the county jail not exceeding six months"
def maxJailMonths (c : Case) : Nat :=
  if violation c then 6 else 0

def base : Case :=
  { isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true,
    crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true }

#guard violation {} == false
#guard violation base == true
#guard violation { base with sequenceCount := 4 } == false
#guard violation { base with sequenceCount := 6 } == true
#guard violation { base with crimeShown := none } == false
#guard violation { base with hasNarrativeOrSpokenWords := false } == false
#guard violation { base with itemIsBookOrBooklet := false } == false
#guard violation { base with requiredAsCondition := false } == false
#guard violation { base with isSaleOrConsignmentOfPublication := false } == false
#guard violation { base with isMinimumCopiesAgreementOnly := true } == false
#guard maxFineCents base == 100000
#guard maxJailMonths base == 6
#guard maxFineCents { base with sequenceCount := 4 } == 0
#guard maxJailMonths {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- five drawings murder (P01 P04): five or more drawings with words, listed crime
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == true)

-- four drawings (P04): fewer than five
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 4, hasNarrativeOrSpokenWords := true} == false)

-- six drawings (P04): more than five
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.robbery, sequenceCount := 6, hasNarrativeOrSpokenWords := true} == true)

-- no listed crime (P04): must recount a listed crime
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := none, sequenceCount := 10, hasNarrativeOrSpokenWords := true} == false)

-- not book or booklet (P04): definition requires a book or booklet
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := false, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == false)

-- no words (P04): must be accompanied by narrative or spoken words
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := false} == false)

-- not a condition (P01): must be required as condition
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := false, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == false)

-- not sale of publication (P01): must be condition to sale or consignment of a publication
#guard (violation {isSaleOrConsignmentOfPublication := false, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == false)

-- minimum copies agreement only (P02): not intended to prohibit minimum copies agreement
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true, isMinimumCopiesAgreementOnly := true} == false)

-- theft five drawings (P04): theft listed
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.theft, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == true)

-- voluntary manslaughter (P04): listed
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.voluntaryManslaughter, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == true)

-- arson five drawings (P04): listed
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.arson, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == true)

-- max fine on violation (P01): fine not exceeding $1,000
#guard (maxFineCents {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := true} == 100000)

-- max fine four drawings (P01 P04): no violation
#guard (maxFineCents {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 4, hasNarrativeOrSpokenWords := true} == 0)

-- max jail on violation (P01): not exceeding six months
#guard (maxJailMonths {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.kidnapping, sequenceCount := 7, hasNarrativeOrSpokenWords := true} == 6)

-- max jail no words (P01 P04): no violation
#guard (maxJailMonths {isSaleOrConsignmentOfPublication := true, requiredAsCondition := true, itemIsBookOrBooklet := true, crimeShown := some CrimeKind.murder, sequenceCount := 5, hasNarrativeOrSpokenWords := false} == 0)

-- default (P01): nothing
#guard (violation {} == false)

end CaliforniaLaw.BPC.S16603

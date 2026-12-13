/-!
# Civil Code § 1740

Status: **passed**

## The law

Stats. 1994, Ch. 1010, Sec. 33 (SB 2053, 1993-94 session). In force from 1995-01-01.

**P01** As used in this title:
(a) “Fine art multiple” or “multiple” for the purposes of this title means any fine print, photograph (positive or negative), sculpture cast, collage, or similar art object produced in more than one copy.

**P02** Pages or sheets taken from books and magazines and offered for sale or sold as art objects shall be included, but books and magazines shall be excluded.

**P03** (b) “Fine print” or “print” means a multiple produced
by, but not limited to, engraving, etching, woodcutting, lithography, and serigraphy, and means multiples produced or developed from photographic negatives, or any combination thereof.

**P04** (c) “Master” is used in lieu of and has the same meaning as a printing plate, stone, block, screen, photographic negative, or mold or other process as to a sculpture, which contains an image used to produce fine art objects in multiples.

**P05** (d) “Artist” means the person who created the image which is contained in, or constitutes, the master or conceived of, and approved the image which is contained in, or constitutes, the master.

**P06** (e) Whether a multiple is “signed” or “unsigned” as these terms are used in this title relating to prints and photographs, depends upon whether or not the multiple was autographed by the artist’s own hand, and
not by mechanical means, after the multiple was produced, irrespective of whether it was signed or unsigned in the plate.

**P07** (f) “Impression” means each individual fine art multiple made by printing, stamping, casting, or any other process.

**P08** (g) “Art dealer” means a person who is in the business of dealing, exclusively or nonexclusively, in the fine art multiples to which this title is applicable, or a person who by his or her occupation holds himself or herself out as having knowledge or skill peculiar to these works, or to whom that knowledge or skill may be attributed by his or her employment of an agent or other intermediary who by his or her occupation holds himself or herself out as having that knowledge or skill.

**P09** The term “art dealer” includes an auctioneer who sells these works at public auction, but excludes persons, not otherwise defined or treated as art dealers herein, who
are consignors or principals of auctioneers.

**P10** (h) “Limited edition” means fine art multiples produced from a master, all of which are the same image and bear numbers or other markings to denote the limited production thereof to a stated maximum number of multiples, or are otherwise held out as limited to a maximum number of multiples.

**P11** (i) “Proofs” means multiples which are the same as, and which are produced from the same master as, the multiples in a limited edition, but which, whether so designated or not, are set aside from and are in addition to the limited edition to which they relate.

**P12** (j) “Certificate of authenticity” means a written or printed description of the multiple which is to be sold, exchanged, or consigned by an art dealer.

**P13** Every certificate shall contain the following statement:
“This is to certify that all information and the statements contained herein are true and correct.”

**P14** (k) “Person” means an individual, partnership, corporation, limited liability company, association, or other entity, however organized.
-/

/-!
## Choices made where the text is open

- Must pages or sheets from books also be produced in more than one copy to count as fine art multiples? I assumed yes.
- If a person is both an auctioneer and a consignor or principal of an auctioneer, I treated them as an art dealer.
- Is the "in the business of dealing" test limited to fine art multiples covered by this title, as the text says? I took the header fact as already answering that.
- Whether pages or sheets taken from books offered as art are included even when not produced in more than one copy (P02 says "included" without restating the copy requirement).
- Whether a consignor or principal of an auctioneer who is also an auctioneer selling at public auction is an art dealer ("not otherwise defined or treated as art dealers herein").
-/

/-!
## Points a checker marked as unclear or missing

- P02 says pages or sheets offered as art 'shall be included' but does not say whether they also need the more-than-one-copy test from P01. The code applies that test to them as well, which is a fair reading.
- P03-P05 and P07-P14 (print, master, artist, impression, limited edition, proofs, certificate, person) are not modelled. The code defines only fine art multiple, art dealer and signed.
-/

namespace CaliforniaLaw.CIV.S1740

/-- Kinds of object (P01-P03). -/
inductive ObjectKind where
  /-- Fine print, photograph, sculpture cast, collage or similar art object (P01). -/
  | artObject
  /-- Pages or sheets taken from a book or magazine and offered or sold as art objects (P02). -/
  | pageOrSheetOfferedAsArt
  /-- A whole book or magazine (P02). -/
  | bookOrMagazine
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- An object, or a person, asked about under the definitions of Civil Code 1740. -/
structure Case where
  /-- What kind of object it is (P01, P02). -/
  kind : ObjectKind := ObjectKind.other
  /-- It was produced in more than one copy (P01). -/
  producedInMoreThanOneCopy : Bool := false
  /-- The person is in the business of dealing, exclusively or not, in fine art multiples (P08). -/
  inBusinessOfDealing : Bool := false
  /-- The person by occupation holds out as having knowledge or skill peculiar to these works (P08). -/
  holdsOutAsSkilled : Bool := false
  /-- The knowledge or skill is attributed to the person because they employ an agent or intermediary who holds out as having it (P08). -/
  skilledThroughAgent : Bool := false
  /-- The person is an auctioneer who sells these works at public auction (P09). -/
  isAuctioneerAtPublicAuction : Bool := false
  /-- The person is a consignor or principal of an auctioneer (P09). -/
  isConsignorOrPrincipalOfAuctioneer : Bool := false
  /-- The multiple was autographed by the artist's own hand, not mechanically, after it was produced (P06). Being signed in the plate does not count. -/
  autographedByArtistHandAfterProduction : Bool := false
  deriving DecidableEq, Repr

/-- True if the object is a "fine art multiple": an art object produced in more than one copy, including pages or sheets offered as art, excluding books and magazines (P01, P02). Does NOT cover other sections of the title. -/
-- "any fine print, photograph ..., sculpture cast, collage, or similar art object produced in more than one copy.
-- Pages or sheets taken from books and magazines and offered for sale or sold as art objects shall be included, but
-- books and magazines shall be excluded."
-- Reading: pages/sheets offered as art are art objects too; the more-than-one-copy test applies to both.
def isFineArtMultiple (c : Case) : Bool :=
  c.producedInMoreThanOneCopy &&
  (match c.kind with
   | ObjectKind.artObject => true
   | ObjectKind.pageOrSheetOfferedAsArt => true
   | ObjectKind.bookOrMagazine => false
   | ObjectKind.other => false)

/-- True if the person is an "art dealer" (P08, P09). A consignor or principal of an auctioneer is excluded unless otherwise an art dealer. -/
-- "a person who is in the business of dealing ... or a person who by his or her occupation holds himself or herself
-- out as having knowledge or skill peculiar to these works, or to whom that knowledge or skill may be attributed by
-- his or her employment of an agent ...". "includes an auctioneer who sells these works at public auction, but
-- excludes persons, not otherwise defined or treated as art dealers herein, who are consignors or principals".
-- Reading: any of the four grounds makes a dealer; being a consignor changes nothing since it only excludes
-- persons who are not otherwise dealers.
def isArtDealer (c : Case) : Bool :=
  c.inBusinessOfDealing || c.holdsOutAsSkilled || c.skilledThroughAgent || c.isAuctioneerAtPublicAuction

/-- True if the multiple counts as "signed" (P06); false means unsigned. -/
-- "depends upon whether or not the multiple was autographed by the artist's own hand, and not by mechanical means,
-- after the multiple was produced, irrespective of whether it was signed or unsigned in the plate."
def isSigned (c : Case) : Bool := c.autographedByArtistHandAfterProduction

#guard isFineArtMultiple { kind := ObjectKind.artObject, producedInMoreThanOneCopy := true } = true
#guard isFineArtMultiple { kind := ObjectKind.artObject, producedInMoreThanOneCopy := false } = false
#guard isFineArtMultiple { kind := ObjectKind.pageOrSheetOfferedAsArt, producedInMoreThanOneCopy := true } = true
#guard isFineArtMultiple { kind := ObjectKind.bookOrMagazine, producedInMoreThanOneCopy := true } = false
#guard isFineArtMultiple { kind := ObjectKind.other, producedInMoreThanOneCopy := true } = false
#guard isArtDealer { inBusinessOfDealing := true } = true
#guard isArtDealer { holdsOutAsSkilled := true } = true
#guard isArtDealer { skilledThroughAgent := true } = true
#guard isArtDealer { isAuctioneerAtPublicAuction := true } = true
#guard isArtDealer { isConsignorOrPrincipalOfAuctioneer := true } = false
#guard isArtDealer { isConsignorOrPrincipalOfAuctioneer := true, inBusinessOfDealing := true } = true
#guard isArtDealer {} = false
#guard isSigned { autographedByArtistHandAfterProduction := true } = true
#guard isSigned {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- art object, many copies (P01): art object produced in more than one copy
#guard (isFineArtMultiple {kind := ObjectKind.artObject, producedInMoreThanOneCopy := true} == true)

-- art object, one copy (P01): not produced in more than one copy
#guard (isFineArtMultiple {kind := ObjectKind.artObject} == false)

-- page offered as art, many copies (P02): pages sold as art are included
#guard (isFineArtMultiple {kind := ObjectKind.pageOrSheetOfferedAsArt, producedInMoreThanOneCopy := true} == true)

-- book, many copies (P02): books and magazines are excluded
#guard (isFineArtMultiple {kind := ObjectKind.bookOrMagazine, producedInMoreThanOneCopy := true} == false)

-- other object, many copies (P01): not an art object
#guard (isFineArtMultiple {kind := ObjectKind.other, producedInMoreThanOneCopy := true} == false)

-- dealer by business (P08): in the business of dealing in multiples
#guard (isArtDealer {inBusinessOfDealing := true} == true)

-- dealer by holding out (P08): holds out as having peculiar knowledge
#guard (isArtDealer {holdsOutAsSkilled := true} == true)

-- dealer through agent (P08): skill attributed through employed agent
#guard (isArtDealer {skilledThroughAgent := true} == true)

-- auctioneer (P09): auctioneer at public auction included
#guard (isArtDealer {isAuctioneerAtPublicAuction := true} == true)

-- consignor only (P09): consignors excluded if not otherwise dealers
#guard (isArtDealer {isConsignorOrPrincipalOfAuctioneer := true} == false)

-- consignor who is in business (P08 P09): otherwise defined as art dealer
#guard (isArtDealer {isConsignorOrPrincipalOfAuctioneer := true, inBusinessOfDealing := true} == true)

-- consignor who holds out (P08 P09): otherwise defined as art dealer
#guard (isArtDealer {isConsignorOrPrincipalOfAuctioneer := true, holdsOutAsSkilled := true} == true)

-- nobody (P08): no basis
#guard (isArtDealer {} == false)

-- signed by hand (P06): autographed by own hand after production
#guard (isSigned {autographedByArtistHandAfterProduction := true} == true)

-- not autographed (P06): unsigned, even if signed in plate
#guard (isSigned {} == false)

-- signed print that is multiple (P06): hand autograph after production
#guard (isSigned {kind := ObjectKind.artObject, producedInMoreThanOneCopy := true, autographedByArtistHandAfterProduction := true} == true)

end CaliforniaLaw.CIV.S1740

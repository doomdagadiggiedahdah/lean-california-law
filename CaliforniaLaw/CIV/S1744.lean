/-!
# Civil Code § 1744

Status: **passed**

## The law

Stats. 1988, Ch. 819, Sec. 3. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) Except as provided in subdivisions (c), (d), (e), and otherwise in this title, a certificate of authenticity containing the following informational details shall be required to be supplied in all transactions covered by subdivisions (a), (b), and (e) of Section 1742:

**P02** (1) The name of the artist.

**P03** (2) If the artist’s name appears on the multiple, a statement whether the multiple was signed by the artist.

**P04** If the multiple was not signed by the artist, a
statement of the source of the artist’s name on the multiple, such as whether the artist placed his signature on the multiple or on the master, whether his name was stamped or estate stamped on the multiple or on the master, or was from some other source or in some other manner placed on the multiple or on the master.

**P05** (3) A description of the medium or process, and where pertinent to photographic processes, the material used in producing the multiple, such as whether the multiple was produced through the etching, engraving, lithographic, serigraphic, or a particular method or material used in photographic developing processes.

**P06** If an established term, in accordance with the usage of the trade, cannot be employed accurately to describe the medium or process, a brief, clear description shall be made.

**P07** (4) If the multiple or the image on or in the master constitutes, as to prints and
photographs, a photomechanical or photographic type of reproduction, or as to sculptures a surmoulage or other form of reproduction of sculpture cases, of an image produced in a different medium, for a purpose other than the creation of the multiple being described, a statement of this information and the respective mediums.

**P08** (5) If paragraph (4) is applicable, and the multiple is not signed, a statement whether the artist authorized or approved in writing the multiple or the edition of which the multiple being described is one.

**P09** (6) If the purported artist was deceased at the time the master was made which produced the multiple, this shall be stated.

**P10** (7) If the multiple is a “posthumous” multiple, that is, if the master was created during the life of the artist but the multiple was produced after the artist’s death,
this shall be stated.

**P11** (8) If the multiple was made from a master which produced a prior limited edition, or from a master which constitutes or was made from a reproduction or surmoulage of a prior multiple or the master which produced the prior limited edition, this shall be stated as shall the total number of multiples, including proofs, of all other editions produced from that master.

**P12** (9) As to multiples produced after 1949, the year, or approximate year, the multiple was produced shall be stated.

**P13** As to multiples produced prior to 1950, state the year, approximate year or period when the master was made which produced the multiple and when the particular multiple being described was produced.

**P14** The requirements of this subdivision shall be satisfied when the year stated is approximately accurate.

**P15** (10) Whether the
edition is being offered as a limited edition, and if so: (i) the authorized maximum number of signed or numbered impressions, or both, in the edition; (ii) the authorized maximum number of unsigned or unnumbered impressions, or both, in the edition; (iii) the authorized maximum number of artist’s, publisher’s or other proofs, if any, outside of the regular edition; and (iv) the total size of the edition.

**P16** (11) Whether or not the master has been destroyed, effaced, altered, defaced, or canceled after the current edition.

**P17** (b) If the multiple is part of a limited edition, and was printed after January 1, 1983, the statement of the size of the limited edition, as stated pursuant to paragraph (10) of subdivision (a) of Section 1744 shall also constitute an express warranty that no additional multiples of the same image, including proofs, have been produced in this or in any other
limited edition.

**P18** (c) If the multiple was produced in the period from 1950 to the effective date of this section, the information required to be supplied need not include the information required by paragraphs (5) and (8) of subdivision (a).

**P19** (d) If the multiple was produced in the period from 1900 to 1949, the information required to be supplied need only consist of the information required by paragraphs (1), (2), (3), and (9) of subdivision (a).

**P20** (e) If the multiple was produced before the year 1900, the information to be supplied need only consist of the information required by paragraphs (1), (3), and (9) of subdivision (a).
-/

/-!
## Choices made where the text is open

- The effective date of this section is not in the files (between 1988-01-01 and 1990-01-01). I assumed 1 January 1989 (`effectiveYear := 1989`), so multiples produced in 1950-1988 drop items (5) and (8) and those produced in 1989 or later do not. Please give the real date; the header only has a year, so a mid-year date cannot be modelled.
- Item (10) says to state "whether the edition is being offered as a limited edition". I count it as one required statement in every case, as the header says.
- In P17, "printed after January 1, 1983" is taken from the header field limitedEditionPrintedAfter1983 (which also covers being part of a limited edition). Whether January 1, 1983 itself counts is not decided here.
- P01 requires the certificate for transactions under 1742(a), (b), (e); I assume the header's Case only describes such transactions.
- (c) refers to "paragraphs (5) and (8)"; I assume nothing else is dropped for 1950 to the effective date.
- Multiples produced in 1988, 1989 or 1990: the section's effective date is only known to be between 1988-01-01 and 1990-01-01, so whether subdivision (c) (dropping (5) and (8)) applies is unknown.
- Warranty flag set while the multiple is not offered as a limited edition (or produced before 1983): facts conflict, so left out.
-/

/-!
## Points a checker marked as unclear or missing

- The section's effective date is not in the files (between 1988 and 1990). The code assumes year 1989, so multiples produced 1950-1988 fall under (c) and those from 1989 on need items (5) and (8). A different effective date would move this boundary.
- Production date is a year only, so the exact boundary at the effective date and P17's 'after January 1, 1983' cannot be expressed. P17 is collapsed into one input Bool.
- Whether the transaction is covered by 1742(a), (b), (e) and the 'otherwise in this title' exceptions (P01) are not modeled. Coverage is assumed.
- The output is a count of required items, not their content. The P04 source-of-name statement, the P06 description rule and the P13 dual-year requirement are folded into their parent items.
-/

namespace CaliforniaLaw.CIV.S1744

/-- A multiple (print, photograph, sculpture cast etc.) sold in a transaction covered by Civil Code 1742(a), (b), (e). -/
structure Case where
  /-- Year the multiple was produced (P12, P18-P20). -/
  yearProduced : Nat := 1990
  /-- Artist's name appears on the multiple (P03). -/
  artistNameAppears : Bool := false
  /-- Multiple (or its master image) is a photomechanical/photographic reproduction, or surmoulage or other reproduction of an image produced in a different medium for another purpose (P07). -/
  isReproductionOfOtherMedium : Bool := false
  /-- Multiple is not signed by the artist (P08). -/
  notSigned : Bool := false
  /-- Artist was deceased when the master was made (P09). -/
  artistDeceasedWhenMasterMade : Bool := false
  /-- Posthumous multiple: master made during artist's life, multiple produced after death (P10). -/
  posthumous : Bool := false
  /-- Made from a master that produced a prior limited edition, or from a reproduction or surmoulage of a prior multiple or such master (P11). -/
  fromPriorEditionMaster : Bool := false
  /-- Multiple is offered as a limited edition (P15). -/
  offeredAsLimitedEdition : Bool := false
  /-- Multiple is part of a limited edition and was printed after January 1, 1983 (P17). -/
  limitedEditionPrintedAfter1983 : Bool := false
  deriving DecidableEq, Repr

/-- Helper: Bool to 0/1. -/
def b2n (b : Bool) : Nat := if b then 1 else 0

/- The effective date of this section is not in the files (somewhere between 1988-01-01 and
   1990-01-01). ASSUMPTION: it falls at the start of 1989, so a multiple produced in a year before
   1989 is in the "1950 to the effective date" period of (c). Listed in the open points above. -/
def effectiveYear : Nat := 1989

/-- Number of numbered informational paragraphs of subdivision (a) (of the 11 listed paragraphs (1)-(11)) that the certificate of authenticity must contain, per (a) and the reductions in (c), (d), (e). Paragraph (2) counts only when the artist's name appears; (4) only when a reproduction; (5) only when (4) applies and not signed; (6), (7), (8) only when their condition holds; (10) always counts as a required statement (whether limited edition); (11) always counts. Does NOT cover warranty effects (b). Year 1950 up to the effective date: (5) and (8) dropped; 1900-1949: only (1),(2),(3),(9); before 1900: only (1),(3),(9). -/
/- P01: "a certificate of authenticity containing the following informational details shall be
   required".  Always: (1) name, (3) medium, (9) year, (10) edition statement, (11) master status.
   Conditional: (2) name appears; (4) reproduction; (5) "If paragraph (4) is applicable, and the
   multiple is not signed"; (6) deceased; (7) posthumous; (8) prior edition master.
   (c) "produced in the period from 1950 to the effective date ... need not include ... (5) and (8)".
   (d) "from 1900 to 1949 ... only ... (1), (2), (3), and (9)".
   (e) "before the year 1900 ... only ... (1), (3), and (9)". -/
def requiredItemCount (c : Case) : Nat :=
  let i2 := b2n c.artistNameAppears
  let i4 := b2n c.isReproductionOfOtherMedium
  let i5 := b2n (c.isReproductionOfOtherMedium && c.notSigned)
  let i6 := b2n c.artistDeceasedWhenMasterMade
  let i7 := b2n c.posthumous
  let i8 := b2n c.fromPriorEditionMaster
  if c.yearProduced < 1900 then 3
  else if c.yearProduced < 1950 then 3 + i2
  else if c.yearProduced < effectiveYear then 5 + i2 + i4 + i6 + i7
  else 5 + i2 + i4 + i5 + i6 + i7 + i8

/-- Whether the limited edition size statement also constitutes an express warranty that no additional multiples of the same image, including proofs, exist (1 = yes, 0 = no) (P17). -/
/- P17: "If the multiple is part of a limited edition, and was printed after January 1, 1983, the
   statement of the size of the limited edition ... shall also constitute an express warranty". -/
def sizeStatementIsWarranty (c : Case) : Nat :=
  b2n c.limitedEditionPrintedAfter1983

#guard requiredItemCount { yearProduced := 1899 } = 3
#guard requiredItemCount { yearProduced := 1899, artistNameAppears := true, isReproductionOfOtherMedium := true } = 3
#guard requiredItemCount { yearProduced := 1900 } = 3
#guard requiredItemCount { yearProduced := 1900, artistNameAppears := true } = 4
#guard requiredItemCount { yearProduced := 1949, artistNameAppears := true, posthumous := true } = 4
#guard requiredItemCount { yearProduced := 1950 } = 5
#guard requiredItemCount { yearProduced := 1988, isReproductionOfOtherMedium := true, notSigned := true, fromPriorEditionMaster := true } = 6
#guard requiredItemCount { yearProduced := 1989, isReproductionOfOtherMedium := true, notSigned := true, fromPriorEditionMaster := true } = 8
#guard requiredItemCount {} = 5
#guard requiredItemCount { artistNameAppears := true, isReproductionOfOtherMedium := true, notSigned := false } = 7
#guard requiredItemCount { notSigned := true } = 5
#guard sizeStatementIsWarranty { limitedEditionPrintedAfter1983 := true } = 1
#guard sizeStatementIsWarranty { offeredAsLimitedEdition := true } = 0
#guard sizeStatementIsWarranty {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1995 minimal (P01 P02 P05 P12 P15 P16): (1),(3),(9),(10),(11)
#guard (requiredItemCount {yearProduced := 1995} == 5)

-- 1995 name appears (P03): adds (2)
#guard (requiredItemCount {yearProduced := 1995, artistNameAppears := true} == 6)

-- 1995 reproduction signed (P07): adds (4); (5) needs unsigned
#guard (requiredItemCount {yearProduced := 1995, isReproductionOfOtherMedium := true} == 6)

-- 1995 unsigned not reproduction (P08): (5) only if (4) applies
#guard (requiredItemCount {yearProduced := 1995, notSigned := true} == 5)

-- 1995 reproduction unsigned (P07 P08): adds (4) and (5)
#guard (requiredItemCount {yearProduced := 1995, isReproductionOfOtherMedium := true, notSigned := true} == 7)

-- 1995 deceased (P09): adds (6)
#guard (requiredItemCount {yearProduced := 1995, artistDeceasedWhenMasterMade := true} == 6)

-- 1995 posthumous (P10): adds (7)
#guard (requiredItemCount {yearProduced := 1995, posthumous := true} == 6)

-- 1995 prior edition master (P11): adds (8)
#guard (requiredItemCount {yearProduced := 1995, fromPriorEditionMaster := true} == 6)

-- 1995 many conditions (P01-P16): 5 base + (2),(4),(5),(6),(8)
#guard (requiredItemCount {yearProduced := 1995, artistNameAppears := true, isReproductionOfOtherMedium := true, notSigned := true, artistDeceasedWhenMasterMade := true, fromPriorEditionMaster := true, offeredAsLimitedEdition := true} == 10)

-- 1987 many conditions (P18): (c): (5),(8) dropped; 5 base + (2),(4),(7)
#guard (requiredItemCount {yearProduced := 1987, artistNameAppears := true, isReproductionOfOtherMedium := true, notSigned := true, posthumous := true, fromPriorEditionMaster := true} == 8)

-- 1950 many conditions (P18): 1950 starts period (c)
#guard (requiredItemCount {yearProduced := 1950, artistNameAppears := true, isReproductionOfOtherMedium := true, notSigned := true, posthumous := true, fromPriorEditionMaster := true} == 8)

-- 1950 minimal (P18): (1),(3),(9),(10),(11)
#guard (requiredItemCount {yearProduced := 1950} == 5)

-- 1987 prior edition master only (P18): (8) dropped in period (c)
#guard (requiredItemCount {yearProduced := 1987, fromPriorEditionMaster := true} == 5)

-- 1949 many conditions (P19): (d): only (1),(2),(3),(9)
#guard (requiredItemCount {yearProduced := 1949, artistNameAppears := true, isReproductionOfOtherMedium := true, notSigned := true, posthumous := true, fromPriorEditionMaster := true} == 4)

-- 1949 no name (P19): (2) needs name appearing
#guard (requiredItemCount {yearProduced := 1949, isReproductionOfOtherMedium := true, notSigned := true, posthumous := true} == 3)

-- 1900 name appears (P19): 1900 in period (d)
#guard (requiredItemCount {yearProduced := 1900, artistNameAppears := true} == 4)

-- 1899 many conditions (P20): (e): only (1),(3),(9)
#guard (requiredItemCount {yearProduced := 1899, artistNameAppears := true, isReproductionOfOtherMedium := true, notSigned := true, posthumous := true, fromPriorEditionMaster := true} == 3)

-- warranty when LE printed after 1983 (P17): (b)
#guard (sizeStatementIsWarranty {yearProduced := 1995, offeredAsLimitedEdition := true, limitedEditionPrintedAfter1983 := true} == 1)

-- no warranty otherwise (P17): condition of (b) not met
#guard (sizeStatementIsWarranty {yearProduced := 1995, offeredAsLimitedEdition := true, limitedEditionPrintedAfter1983 := false} == 0)

-- no warranty default (P17): not a limited edition printed after 1983
#guard (sizeStatementIsWarranty {} == 0)

end CaliforniaLaw.CIV.S1744

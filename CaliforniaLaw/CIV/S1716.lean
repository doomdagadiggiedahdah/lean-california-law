/-!
# Civil Code § 1716

Status: **passed**

## The law

Stats. 1996, Ch. 397, Sec. 1 (SB 1530, 1995-96 session). In force from 1997-01-01.

**P01** (a) It is unlawful for a person to solicit payment of money by another by means of a written statement or invoice, or any writing that reasonably could be considered a bill, invoice, or statement of account due, but is in fact a solicitation for an order, unless the solicitation conforms to subdivisions (b) to (f), inclusive.

**P02** (b) A solicitation described in subdivision (a) shall bear on its face either the disclaimer prescribed by subparagraph (A) of paragraph (2) of subsection

**P03** (d) of Section 3001 of Title 39 of the United States Code or the following notice:
“THIS IS NOT A BILL.

**P04** THIS IS A SOLICITATION. YOU ARE UNDER NO OBLIGATION TO PAY THE AMOUNT STATED ABOVE UNLESS YOU ACCEPT THIS OFFER.”
The statutory disclaimer or the alternative notice shall be displayed in conspicuous boldface capital letters of a color prominently contrasting with the background against which they appear, including all other print on the face of the solicitation and shall be at least as large, bold, and conspicuous as any other print on the face of the solicitation but no smaller than 30-point type.

**P05** (c) The notice or disclaimer required by this section shall be displayed conspicuously apart from other print on the page and immediately below each portion of the solicitation that reasonably could be construed to specify a monetary amount due and payable by the
recipient.

**P06** The notice or disclaimer shall not be preceded, followed, or surrounded by words, symbols, or other matter that reduces its conspicuousness or that introduces, modifies, qualifies, or explains the required text, such as “legal notice required by law.”

**P07** (d) The notice or disclaimer may not, by folding or any other device, be rendered unintelligible or less prominent than any other information on the face of the solicitation.

**P08** (e) If a solicitation consists of more than one page or if any page is designed to be separated into portions, such as by tearing along a perforated line, the notice or disclaimer shall be displayed in its entirety on the face of each page or portion of a page that reasonably might be considered a bill, invoice, or statement of account due as required by subdivisions (b) and (c).

**P09** (f) For
the purposes of this section, “color” includes black and “color prominently contrasting” excludes any color, or any intensity of an otherwise included color, that does not permit legible reproduction by ordinary office photocopying equipment used under normal operating conditions, and that is not at least as vivid as any other color on the face of the solicitation.

**P10** (g) Any person damaged by noncompliance with this section, in addition to other remedies, is entitled to damages in an amount equal to three times the sum solicited.

**P11** (h) Any person who violates this section shall be liable for a civil penalty not to exceed ten thousand dollars ($10,000) for each violation, which shall be assessed and recovered in a civil action brought in the name of the people of the State of California by the Attorney General or by any district attorney, county counsel, or city attorney in any court
of competent jurisdiction.

**P12** If the action is brought by the Attorney General, one-half of the penalty collected shall be paid to the treasurer of the county in which the judgment was entered and one-half to the State Treasurer.

**P13** If brought by a district attorney or county counsel, the entire amount of the penalty collected shall be paid to the treasurer of the county in which the judgment was entered.

**P14** If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid to the treasurer of the county and one-half to the city.

**P15** (i) A violation of this section is a misdemeanor punishable by imprisonment in a county jail not exceeding six months, by a fine not exceeding two thousand five hundred dollars ($2,500), or by both that fine and imprisonment.
-/

/-!
## Choices made where the text is open

- P09: "does not permit legible reproduction ..., and that is not at least as vivid ..." could exclude a color only if it fails both tests, or if it fails either. I required both tests to pass (a color failing either does not contrast prominently). Please confirm.
- P08 vs P05: "seventh"-style wording differences aside, "page" in P05 and "face" in P08 are treated as the same face; please confirm.
- P11: whether a violation is a design or each copy is left to `eachCopyIsAViolation`; the law does not say.
- P10: damages are counted only for solicitations that are unlawful under P01 and sent on or after 1997-01-01, and only for recipients marked damaged; "the sum solicited" is read as the sum solicited from that recipient.
- A face with no amount part and not looking like a bill, in a multi-face solicitation, needs no notice, but any notice it does show must still be compliant (my reading of "each display judged separately").
- The list of facts has no field for whether a notice is on the "face" versus the back of a page; I assumed all listed displays are on the face.
- P09: a color that photocopies legibly but is less vivid than another color on the face (or the reverse). The "and" in P09 can be read as excluding a color only when it fails both tests, or when it fails either one.
- A single-face solicitation whose only notice is not shown in its entirety: P08's "in its entirety" applies by its words only to multi-page or separable solicitations, though a cut-off notice arguably is not "the notice" required by P02-P03.
- A multi-portion solicitation where a portion that does not look like a bill still has an amount part: whether its notice must also meet P08's "in its entirety" requirement.
- Damages (P10) to a damaged recipient of a solicitation that is not bill-like (outside P01) but lacks a notice: whether that is "noncompliance with this section".
- Whether "three times the sum solicited" (P10) is reduced by any amount the recipient actually paid or recovered under "other remedies".
- A solicitation with an empty list of portions (no face at all).
-/

/-!
## Points a checker marked as unclear or missing

- P09 says 'color prominently contrasting' excludes a color 'that does not permit legible reproduction by ordinary office photocopying ... and that is not at least as vivid as any other color'. Read literally, the 'and' joins two conditions, so a color is excluded only if it fails both tests. The code requires the color to pass both (photocopiesLegibly && atLeastAsVividAsOtherColors). Requiring both is a fair reading of what the clause is for, so this is not a counterexample.
- The code fails a page when any extra display of the wording on it falls short (for example a second, smaller copy of the notice that sits under no amount). The section only regulates 'the notice or disclaimer required'. Treating every copy as subject to P04-P07 is defensible, and P06/P07 support it.
- The section does not define what 'each violation' is in P11 (one per design or one per copy sent). The code leaves this to a case flag, eachCopyIsAViolation. With the flag set and an empty recipients list, unlawful is true but violationCount is 0, so the maximum penalty is $0.
- P09 'excludes any color ... that does not permit legible reproduction ..., and that is not at least as vivid as any other color'. Read literally, the two 'that' clauses are joined by 'and', so a color would be excluded only if it fails BOTH tests. goodDisplay excludes a color that fails EITHER one (it needs photocopiesLegibly && atLeastAsVividAsOtherColors). That is the stricter reading and a fair one given P04's purpose, but under the literal reading, goodDisplay {testGood with atLeastAsVividAsOtherColors := false} would be true.
- portionOk rejects a face that has a compliant notice plus an extra non-compliant copy of the wording (for example a second, smaller copy). The section says how 'the' notice must be shown, and does not say whether an extra copy breaks the rule. The extra copy could also count as 'other matter' or 'other print' under P04/P06, so rejecting it is a fair reading.
- P11 does not say whether a 'violation' is one design or each copy sent. The code leaves the choice to Case.eachCopyIsAViolation. If eachCopyIsAViolation is true and an unlawful solicitation has no recipients, it counts 0 violations, but if the flag is false it counts 1.
- P10 gives damages to 'any person damaged by noncompliance'. The code gives damages only to listed recipients (Recipient.damaged). A damaged person who did not receive a copy (for example a related payer) cannot be expressed, and neither can the 'other remedies' that are added to damages.
- P01 says 'a written statement or invoice, OR any writing that reasonably could be considered a bill'. The code merges these into one billLikeWriting flag. This only matters if the inputs are filled in correctly, but a plain 'written statement' that does not look like a bill has no separate field.
- P12-P15 (how the penalty is split, which prosecutor brings the action, and the misdemeanor jail term and $2,500 fine) are not modelled at all. They are out of scope for the definitions, not wrong.
-/

namespace CaliforniaLaw.CIV.S1716

/-- Which prescribed wording appears in a display (P02-P04). -/
inductive NoticeWording where
  /-- No required wording appears (neither the federal disclaimer nor the notice). -/
  | none
  /-- The disclaimer prescribed by 39 U.S.C. 3001(d)(2)(A), reproduced as that law prescribes (P02, P03). -/
  | federalDisclaimer
  /-- The California notice: "THIS IS NOT A BILL. THIS IS A SOLICITATION. YOU ARE UNDER NO OBLIGATION TO PAY THE AMOUNT STATED ABOVE UNLESS YOU ACCEPT THIS OFFER." in full (P03, P04). -/
  | californiaNotice
  deriving DecidableEq, Repr

/-- One display of the notice or disclaimer on a face. A face may carry several displays, and each is
judged separately: every display must meet all of P04-P07 and P09. -/
structure Display where
  /-- Which prescribed wording this display shows (P02-P04). -/
  wording : NoticeWording := NoticeWording.none
  /-- True if the whole wording is displayed in its entirety, not cut off or split across portions (P08). -/
  wordingInEntirety : Bool := false
  /-- True if the wording is in boldface capital letters (P04). -/
  boldCapitals : Bool := false
  /-- True if the wording's color (black counts as a color) contrasts prominently with the background
  and with all other print on the face (P04). -/
  contrastsWithBackgroundAndOtherPrint : Bool := false
  /-- True if the wording's color permits legible reproduction by ordinary office photocopying
  equipment under normal operating conditions (P09). -/
  photocopiesLegibly : Bool := false
  /-- True if the wording's color is at least as vivid as any other color on the face of the
  solicitation (P09). Kept separate from `photocopiesLegibly`: P09's "and" is left to the rule writer. -/
  atLeastAsVividAsOtherColors : Bool := false
  /-- True if the wording is at least as large, bold, and conspicuous as any other print on the
  face (P04). -/
  atLeastAsProminentAsOtherPrint : Bool := false
  /-- Type size of the wording in points (P04: no smaller than 30). -/
  pointSize : Nat := 0
  /-- True if the wording is displayed conspicuously apart from other print on the page (P05). -/
  apartFromOtherPrint : Bool := false
  /-- True if words, symbols, or other matter precede, follow, or surround the wording and reduce its
  conspicuousness or introduce, modify, qualify, or explain it, such as "legal notice required by
  law" (P06). -/
  surroundedByOtherMatter : Bool := false
  /-- True if, by folding or any other device, the wording is rendered unintelligible or less
  prominent than other information on the face (P07). -/
  renderedUnintelligibleOrLessProminent : Bool := false
  deriving DecidableEq, Repr

/-- One place on a face that reasonably could be construed to specify a monetary amount due and
payable by the recipient (P05). -/
structure AmountPart where
  /-- The display immediately below this part, or none if no notice is immediately below it (P05). -/
  noticeImmediatelyBelow : Option Display := none
  deriving DecidableEq, Repr

/-- One page of a solicitation, or one portion of a page designed to be separated (for example
by tearing along a perforation) (P08). Each is judged on its own face. -/
structure Portion where
  /-- True if this page or portion reasonably might be considered a bill, invoice, or statement of
  account due (P08). It matters only when the solicitation has more than one entry in `portions`:
  then the notice requirements are required on each portion where this is true. When `portions`
  has exactly one entry, that entry is the face of the solicitation and the notice is required
  whatever this field says. Independently of this field, every entry in `amountParts` of every
  portion needs a compliant notice immediately below it (P05). -/
  looksLikeBill : Bool := false
  /-- The parts of this face that reasonably could be construed to specify a monetary amount due
  and payable by the recipient (P05). Each one's display (if any) is in the part itself. -/
  amountParts : List AmountPart := []
  /-- Displays of the notice on this face that are NOT immediately below an amount part (for example
  a notice on a face that states no amount). Do not list here a display that is already in
  `amountParts`. -/
  otherDisplays : List Display := []
  deriving DecidableEq, Repr

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1997. -/
  year : Nat := 1997
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One person to whom a copy of a solicitation was sent. -/
structure Recipient where
  /-- The sum this copy solicits from this recipient, in cents (P10). Copies of one design may
  differ in amount. -/
  sumSolicitedCents : Nat := 0
  /-- True if this recipient was damaged by noncompliance with this section (P10). If true, this
  recipient is entitled to three times the sum solicited from them. -/
  damaged : Bool := false
  deriving DecidableEq, Repr

/-- One distinct solicitation document (one design or text), mailed to any number of recipients. The
section does not say whether a "violation" is the design or each copy; see
`Case.eachCopyIsAViolation`. -/
structure Solicitation where
  /-- Date the solicitation was sent. The section is in force from 1997-01-01 (header); a solicitation
  sent before that date is outside the section: not unlawful, no violation, no damages, no penalty. -/
  sentOn : Date := {}
  /-- True if it solicits payment of money by another by a written statement, invoice, or writing
  that reasonably could be considered a bill, invoice, or statement of account due (P01). -/
  billLikeWriting : Bool := false
  /-- True if the writing is in fact a solicitation for an order (P01). -/
  inFactSolicitationForOrder : Bool := false
  /-- Every page, and every separable portion of a page, of the solicitation (P08). The same for every
  copy. -/
  portions : List Portion := []
  /-- One entry for each copy sent, to each recipient (P01, P10, P11). -/
  recipients : List Recipient := []
  deriving DecidableEq, Repr

/-- The situation: all solicitations by one person. -/
structure Case where
  /-- The solicitations sent by the person whose conduct is asked about (P11). -/
  solicitations : List Solicitation := []
  /-- True if each copy sent to each recipient counts as a separate violation for P11 (so the
  number of violations of a noncompliant solicitation is its number of `recipients`). False if each
  noncompliant solicitation (design) is one violation, however many copies. The section leaves this
  open; whoever builds the case decides it. -/
  eachCopyIsAViolation : Bool := false
  deriving DecidableEq, Repr

/-- True if the date is on or after 1997-01-01, when the section came into force (header). -/
def onOrAfterStart (d : Date) : Bool :=
  decide (1997 < d.year) ||
  (d.year == 1997 && (decide (1 < d.month) || (d.month == 1 && decide (1 ≤ d.day))))

/-- P02, P03, P04, P05, P06, P07, P08, P09: one display is acceptable.
P02/P03: "(b) ... shall bear on its face either the disclaimer prescribed by subparagraph (A) of
paragraph (2) of subsection (d) of Section 3001 of Title 39 of the United States Code or the following
notice: 'THIS IS NOT A BILL. THIS IS A SOLICITATION. YOU ARE UNDER NO OBLIGATION ...'" -> wording is
one of the two, not `none`.
P04: "displayed in conspicuous boldface capital letters of a color prominently contrasting with the
background ..., including all other print on the face ... and shall be at least as large, bold, and
conspicuous as any other print on the face of the solicitation but no smaller than 30-point type."
-> 30 points is allowed (no smaller than 30).
P05: "displayed conspicuously apart from other print on the page".
P06: "shall not be preceded, followed, or surrounded by words, symbols, or other matter that reduces its
conspicuousness or that introduces, modifies, qualifies, or explains the required text".
P07: "may not, by folding or any other device, be rendered unintelligible or less prominent than any
other information on the face".
P08: "shall be displayed in its entirety".
P09: "'color prominently contrasting' excludes any color, or any intensity of an otherwise included
color, that does not permit legible reproduction by ordinary office photocopying equipment ..., and
that is not at least as vivid as any other color on the face of the solicitation."
READING CHOSEN (unclear): the "and" is read as requiring BOTH photocopying legibility and at least as
vivid; a color failing either one does not prominently contrast. Listed in the open points above. -/
def goodDisplay (d : Display) : Bool :=
  d.wording != NoticeWording.none &&
  d.wordingInEntirety &&
  d.boldCapitals &&
  d.contrastsWithBackgroundAndOtherPrint &&
  d.photocopiesLegibly &&
  d.atLeastAsVividAsOtherColors &&
  d.atLeastAsProminentAsOtherPrint &&
  decide (30 ≤ d.pointSize) &&
  d.apartFromOtherPrint &&
  !d.surroundedByOtherMatter &&
  !d.renderedUnintelligibleOrLessProminent

/-- All displays on a face: those below amount parts and the others. -/
def displaysOf (p : Portion) : List Display :=
  p.amountParts.filterMap (fun a => a.noticeImmediatelyBelow) ++ p.otherDisplays

/-- P08: "If a solicitation consists of more than one page or if any page is designed to be separated
into portions ... the notice or disclaimer shall be displayed in its entirety on the face of each page
or portion of a page that reasonably might be considered a bill, invoice, or statement of account due".
A single face always needs the notice (header); with several, only those that look like a bill. -/
def portionRequired (n : Nat) (p : Portion) : Bool :=
  n == 1 || p.looksLikeBill

/-- P05: "immediately below each portion of the solicitation that reasonably could be construed to
specify a monetary amount due and payable by the recipient" -> every amount part has a good display
immediately below it. P08: a required face has at least one good display. Every display that shows
some wording must be good (header: each display is judged separately). -/
def portionOk (n : Nat) (p : Portion) : Bool :=
  p.amountParts.all (fun a =>
    match a.noticeImmediatelyBelow with
    | some d => goodDisplay d
    | none => false) &&
  (displaysOf p).all (fun d => d.wording == NoticeWording.none || goodDisplay d) &&
  (!(portionRequired n p) || (displaysOf p).any goodDisplay)

/-- P02: "A solicitation described in subdivision (a) shall bear on its face either the disclaimer ...
or the following notice". This is a positive duty: the solicitation must show at least one good
display somewhere. P08 ("as required by subdivisions (b) and (c)") adds per-face duties to this and
does not replace it, so a solicitation with no faces listed, or with faces but no display at all,
does not conform.
P01: a solicitation conforms to (b) to (f) if it bears a good display and every face is ok. -/
def conforms (s : Solicitation) : Bool :=
  s.portions.any (fun p => (displaysOf p).any goodDisplay) &&
  s.portions.all (portionOk s.portions.length)

/-- P01: "It is unlawful for a person to solicit payment of money by another by means of a written
statement or invoice, or any writing that reasonably could be considered a bill, invoice, or statement
of account due, but is in fact a solicitation for an order, unless the solicitation conforms to
subdivisions (b) to (f), inclusive." Only solicitations sent from 1997-01-01. -/
def solicitationUnlawful (s : Solicitation) : Bool :=
  onOrAfterStart s.sentOn && s.billLikeWriting && s.inFactSolicitationForOrder && !(conforms s)

/-- True if the person acted unlawfully under P01 (only solicitations sent on or after 1997-01-01
count): at least one solicitation is bill-like and in fact a solicitation for an order, and does not
conform to subdivisions (b) to (f). Does NOT cover remedies or amounts. -/
def unlawful (c : Case) : Bool := c.solicitations.any solicitationUnlawful

/-- Number of violations: each unlawful solicitation counts one, or, when
`eachCopyIsAViolation` is true, one for each of its recipients. Does NOT cover amounts of money. -/
-- P11: "liable for a civil penalty not to exceed ten thousand dollars ($10,000) for each violation".
def violationCount (c : Case) : Nat :=
  (c.solicitations.filter solicitationUnlawful).foldl
    (fun acc s => acc + (if c.eachCopyIsAViolation then s.recipients.length else 1)) 0

/-- Greatest total civil penalty, in cents, that may be assessed (P11): $10,000 per violation, in an
action by the Attorney General or a local prosecutor. Does NOT cover damages to a person, the
criminal fine, or how any penalty is split between governments. -/
def maxCivilPenaltyCents (c : Case) : Nat := 1000000 * violationCount c

/-- Total damages, in cents, to which damaged persons are entitled (P10): for each unlawful
solicitation sent on or after 1997-01-01, for each damaged recipient, three times the sum solicited
from that recipient, summed. Does NOT cover "other remedies", civil penalties, or criminal fines. -/
-- P10: "Any person damaged by noncompliance with this section ... is entitled to damages in an amount
-- equal to three times the sum solicited."
def damagesCents (c : Case) : Nat :=
  (c.solicitations.filter solicitationUnlawful).foldl
    (fun acc s => acc + (s.recipients.filter (fun r => r.damaged)).foldl
      (fun a r => a + 3 * r.sumSolicitedCents) 0) 0

/-! Tests -/

def testGood : Display :=
  { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true,
    contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true,
    atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true,
    pointSize := 30, apartFromOtherPrint := true }

def testSol (ds : Option Display) : Solicitation :=
  { billLikeWriting := true, inFactSolicitationForOrder := true,
    portions := [{ amountParts := [{ noticeImmediatelyBelow := ds }] }],
    recipients := [{ sumSolicitedCents := 1000, damaged := true }, { sumSolicitedCents := 500 }] }

-- exactly 30 points is fine
#guard goodDisplay testGood
-- 29 points is too small
#guard !goodDisplay { testGood with pointSize := 29 }
-- 31 points is fine
#guard goodDisplay { testGood with pointSize := 31 }
-- extra matter around the notice
#guard !goodDisplay { testGood with surroundedByOtherMatter := true }
-- federal disclaimer is accepted
#guard goodDisplay { testGood with wording := NoticeWording.federalDisclaimer }
-- compliant solicitation is lawful
#guard !unlawful { solicitations := [testSol (some testGood)] }
-- missing notice is unlawful
#guard unlawful { solicitations := [testSol none] }
-- sent one day before the section: not unlawful
#guard !unlawful { solicitations := [{ testSol none with sentOn := { year := 1996, month := 12, day := 31 } }] }
-- sent on the first day: unlawful
#guard unlawful { solicitations := [{ testSol none with sentOn := { year := 1997, month := 1, day := 1 } }] }
-- one violation per design, or per copy
#guard violationCount { solicitations := [testSol none] } == 1
#guard violationCount { solicitations := [testSol none], eachCopyIsAViolation := true } == 2
#guard maxCivilPenaltyCents { solicitations := [testSol none], eachCopyIsAViolation := true } == 2000000
-- damages: three times the damaged recipient's sum only
#guard damagesCents { solicitations := [testSol none] } == 3000
-- not a bill-like writing: no damages
#guard damagesCents { solicitations := [{ testSol none with billLikeWriting := false }] } == 0
-- two faces: a face that is not a bill needs no notice, a bill face does
#guard !unlawful { solicitations := [{ testSol none with portions := [{ otherDisplays := [testGood], looksLikeBill := true }, {}] }] }
#guard unlawful { solicitations := [{ testSol none with portions := [{ looksLikeBill := true }, {}] }] }
-- no faces listed: no notice borne, so unlawful
#guard unlawful { solicitations := [{ billLikeWriting := true, inFactSolicitationForOrder := true }] }
-- several faces, none flagged as a bill, no display anywhere: unlawful
#guard unlawful { solicitations := [{ billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{}, {}] }] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compliant notice at exactly 30 point and at 31 point (P01 P02 P03 P04 P05): every requirement met; no smaller than 30-point type
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some d }] }] }] } == false && unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with pointSize := 31 } }] }] }] } == false)

-- 29 point is too small (P01 P04): no smaller than 30-point type
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with pointSize := 29 } }] }] }] } == true)

-- federal disclaimer is an accepted alternative (P02 P03 P04): either the federal disclaimer or the notice
#guard (let d : Display := { wording := NoticeWording.federalDisclaimer, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some d }] }] }] } == false)

-- display with no required wording (P02): must bear disclaimer or notice
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with wording := NoticeWording.none } }] }] }] } == true)

-- not boldface capitals (P04): conspicuous boldface capital letters
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with boldCapitals := false } }] }] }] } == true)

-- color does not contrast (P04): color prominently contrasting with background and other print
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with contrastsWithBackgroundAndOtherPrint := false } }] }] }] } == true)

-- color neither photocopies legibly nor is as vivid (P04 P09): a color failing both P09 tests is excluded under either reading
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with photocopiesLegibly := false, atLeastAsVividAsOtherColors := false } }] }] }] } == true)

-- not as large, bold, conspicuous as other print (P04): at least as large, bold, and conspicuous as any other print, even when over 30 point
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with atLeastAsProminentAsOtherPrint := false, pointSize := 40 } }] }] }] } == true)

-- not apart from other print (P05): displayed conspicuously apart from other print
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with apartFromOtherPrint := false } }] }] }] } == true)

-- surrounded by qualifying matter (P06): shall not be preceded, followed, or surrounded by such matter
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with surroundedByOtherMatter := true } }] }] }] } == true)

-- rendered less prominent by folding (P07): may not by folding or other device be rendered less prominent
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some { d with renderedUnintelligibleOrLessProminent := true } }] }] }] } == true)

-- amount part without notice below it, notice elsewhere (P05): immediately below each portion that could be construed to specify an amount due
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := none }], otherDisplays := [d] }] }] } == true)

-- single face with no amount, compliant notice (P02 P05): bears the notice on its face; no amount part needs one below it
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ otherDisplays := [d] }] }] } == false)

-- single face, no notice at all, looksLikeBill false (P01 P02): shall bear on its face the disclaimer or notice
#guard (let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ looksLikeBill := false }] }] } == true)

-- two pages, bill-like page has notice, other page none (P08): notice needed only on each page that might be considered a bill
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ looksLikeBill := true, otherDisplays := [d] }, { looksLikeBill := false }] }] } == false)

-- two bill-like pages, second has no notice (P08): displayed on the face of each page that might be considered a bill
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ looksLikeBill := true, otherDisplays := [d] }, { looksLikeBill := true }] }] } == true)

-- two portions, bill-like portion notice cut off (P08): displayed in its entirety on each bill-like portion
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ looksLikeBill := true, otherDisplays := [{ d with wordingInEntirety := false }] }, { looksLikeBill := false, otherDisplays := [d] }] }] } == true)

-- two amount parts, one notice qualified (P05 P06): below each amount portion, and each notice must not be qualified
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, recipients := [{ sumSolicitedCents := 1000 }] }; unlawful { solicitations := [{ s with portions := [{ amountParts := [{ noticeImmediatelyBelow := some d }, { noticeImmediatelyBelow := some { d with surroundedByOtherMatter := true } }] }] }] } == true)

-- not bill-like, or a genuine bill: outside the section (P01): unlawful only if bill-like and in fact a solicitation for an order
#guard (let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{ looksLikeBill := true, amountParts := [{ noticeImmediatelyBelow := none }] }], recipients := [{ sumSolicitedCents := 1000, damaged := true }] }; unlawful { solicitations := [{ s with billLikeWriting := false }] } == false && unlawful { solicitations := [{ s with inFactSolicitationForOrder := false }] } == false && unlawful { solicitations := [s] } == true)

-- sent 1996-12-31, before the section (P01 P10): in force from 1997-01-01
#guard (let s : Solicitation := { sentOn := { year := 1996, month := 12, day := 31 }, billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{ looksLikeBill := true }], recipients := [{ sumSolicitedCents := 1000, damaged := true }] }; unlawful { solicitations := [s] } == false && damagesCents { solicitations := [s] } == 0 && violationCount { solicitations := [s] } == 0)

-- sent 1997-01-01, first day in force (P01 P10): in force from 1997-01-01; three times 1000 cents
#guard (let s : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{ looksLikeBill := true }], recipients := [{ sumSolicitedCents := 1000, damaged := true }] }; unlawful { solicitations := [s] } == true && damagesCents { solicitations := [s] } == 3000)

-- violations per design: count and penalty (P11): one unlawful design; $10,000 = 1,000,000 cents per violation
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let bad : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{ looksLikeBill := true }], recipients := [{ sumSolicitedCents := 5000, damaged := true }, { sumSolicitedCents := 2000 }, { sumSolicitedCents := 100, damaged := true }] }; let good : Solicitation := { bad with portions := [{ otherDisplays := [d] }], recipients := [{ sumSolicitedCents := 700, damaged := true }, { sumSolicitedCents := 800 }] }; let old : Solicitation := { bad with sentOn := { year := 1996, month := 12, day := 31 }, recipients := [{ sumSolicitedCents := 900, damaged := true }, {}, {}, {}] }; let c : Case := { solicitations := [bad, good, old], eachCopyIsAViolation := false }; violationCount c == 1 && maxCivilPenaltyCents c == 1000000)

-- violations per copy: count and penalty (P11): 3 copies of the unlawful design; 3 x 1,000,000 cents
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let bad : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{ looksLikeBill := true }], recipients := [{ sumSolicitedCents := 5000, damaged := true }, { sumSolicitedCents := 2000 }, { sumSolicitedCents := 100, damaged := true }] }; let good : Solicitation := { bad with portions := [{ otherDisplays := [d] }], recipients := [{ sumSolicitedCents := 700, damaged := true }, { sumSolicitedCents := 800 }] }; let old : Solicitation := { bad with sentOn := { year := 1996, month := 12, day := 31 }, recipients := [{ sumSolicitedCents := 900, damaged := true }, {}, {}, {}] }; let c : Case := { solicitations := [bad, good, old], eachCopyIsAViolation := true }; violationCount c == 3 && maxCivilPenaltyCents c == 3000000)

-- treble damages only for damaged recipients of unlawful solicitations (P10): 3 x (5000 + 100) = 15300; compliant and pre-1997 copies give nothing
#guard (let d : Display := { wording := NoticeWording.californiaNotice, wordingInEntirety := true, boldCapitals := true, contrastsWithBackgroundAndOtherPrint := true, photocopiesLegibly := true, atLeastAsVividAsOtherColors := true, atLeastAsProminentAsOtherPrint := true, pointSize := 30, apartFromOtherPrint := true }; let bad : Solicitation := { sentOn := { year := 1997, month := 1, day := 1 }, billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{ looksLikeBill := true }], recipients := [{ sumSolicitedCents := 5000, damaged := true }, { sumSolicitedCents := 2000 }, { sumSolicitedCents := 100, damaged := true }] }; let good : Solicitation := { bad with portions := [{ otherDisplays := [d] }], recipients := [{ sumSolicitedCents := 700, damaged := true }, { sumSolicitedCents := 800 }] }; let old : Solicitation := { bad with sentOn := { year := 1996, month := 12, day := 31 }, recipients := [{ sumSolicitedCents := 900, damaged := true }, {}, {}, {}] }; damagesCents { solicitations := [bad, good, old], eachCopyIsAViolation := true } == 15300 && unlawful { solicitations := [bad, good, old] } == true)

-- audit 1 case 0 (whole section): The writing is bill-like and in fact a solicitation for an order, so it falls under (a), and it is dated on the in-force date. It shows no notice or disclaimer anywhere. The other side would say that with no pages listed, the per-page duties are met because there is nothing to check. But (b) is a positive duty to bear the notice, and an empty list does not meet it, so the solicitation does not conform and is unlawful.
#guard (unlawful { solicitations := [{ billLikeWriting := true, inFactSolicitationForOrder := true }] })

-- audit 1 case 1 (whole section): The other side would say that in a multi-page solicitation, (e) puts the notice only on pages that might be considered a bill, and none are flagged here, so nothing is required. But (e) adds to (b) and (c) ('as required by subdivisions (b) and (c)') and does not replace them. A solicitation covered by (a) must still bear the notice on its face, and this one has no display at all, so it does not conform and is unlawful.
#guard (unlawful { solicitations := [{ billLikeWriting := true, inFactSolicitationForOrder := true, portions := [{}, {}] }] })

end CaliforniaLaw.CIV.S1716

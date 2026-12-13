/-!
# Code of Civil Procedure § 339

Status: **passed**

## The law

Stats. 1996, Ch. 872, Sec. 11 (AB 3472, 1995-96 session). In force from 1997-01-01.

**P01** Within two years: 1. An action upon a contract, obligation or liability not founded upon an instrument of writing, except as provided in Section 2725 of the Commercial Code or subdivision 2 of Section 337 of this code; or an action founded upon a contract, obligation or liability, evidenced by a certificate, or abstract or guaranty of title of real property, or by a policy of title insurance; provided, that the cause of action upon a contract, obligation or liability evidenced by a certificate, or abstract or guaranty of title of real
property or policy of title insurance shall not be deemed to have accrued until the discovery of the loss or damage suffered by the aggrieved party thereunder.
2.

**P02** An action against a sheriff or coroner upon a liability incurred by the doing of an act in an official capacity and in virtue of office, or by the omission of an official duty including the nonpayment of money collected in the enforcement of a judgment.
3.

**P03** An action based upon the rescission of a contract not in writing.

**P04** The time begins to run from the date upon which the facts that entitle the aggrieved party to rescind occurred.

**P05** Where the ground for rescission is fraud or mistake, the time does not begin to run until the discovery by the aggrieved party of the facts constituting the fraud or mistake.
-/

/-!
## Choices made where the text is open

- "Two years" from a 29 February date: I used 28 February two years later. Should it be 1 March?
- Where a discovery date applies (title instruments, fraud or mistake), I start the clock at the later of the accrual date and the discovery date. The text only says accrual or running is delayed "until" discovery.
- Fraud or mistake with no discovery date given: I return none (no deadline computable), not the accrual-based date.
- P01 "except as provided in Section 2725 of the Commercial Code or subdivision 2 of Section 337" is taken only from the flag excludedByOtherSection; those sections are not in the source.
- Accrual on February 29: two years later is February 28 or March 1.
- excludedByOtherSection set for a kind other than unwrittenContract (e.g. sheriff, title instrument): the statute's exception reaches only the first clause, but the header says excluded actions give none.
-/

/-!
## Points a checker marked as unclear or missing

- two years after February 29 is taken as February 28; March 1 would also be a defensible reading.
- for title instruments and fraud/mistake rescission, the clock starts at the later of the accrual date and the discovery date. The words say only 'until discovery'; taking the later date is a fair reading.
-/

namespace CaliforniaLaw.CCP.S339

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1997. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The kind of action within the two-year rule (CCP 339). -/
inductive ActionKind where
  /-- P01: action on a contract, obligation or liability not founded on a written instrument. -/
  | unwrittenContract
  /-- P01: action on a contract, obligation or liability evidenced by a certificate, abstract or guaranty of title of real property, or a policy of title insurance. -/
  | titleInstrument
  /-- P02: action against a sheriff or coroner on a liability from an official act or omission of official duty. -/
  | sheriffOrCoroner
  /-- P03: action based on rescission of a contract not in writing. -/
  | rescissionUnwrittenContract
  /-- Any other action (not covered by this section). -/
  | other
  deriving DecidableEq, Repr

/-- The ground for rescission. -/
inductive RescissionGround where
  /-- P05: fraud. -/
  | fraud
  /-- P05: mistake. -/
  | mistake
  /-- P04: any other ground. -/
  | otherGround
  deriving DecidableEq, Repr

/-- Facts about one action (CCP 339). -/
structure Case where
  /-- The kind of action. -/
  kind : ActionKind := ActionKind.other
  /-- P01: the action is excepted because it falls under Commercial Code 2725 or CCP 337 subdivision 2 (only for unwrittenContract). -/
  excludedByOtherSection : Bool := false
  /-- Date the cause of action accrued (P01, P02) or date the facts entitling the party to rescind occurred (P04). -/
  accrualDate : Date := {}
  /-- P01: date the aggrieved party discovered the loss or damage (title instrument actions: accrual is delayed until this). -/
  lossDiscoveryDate : Option Date := none
  /-- P05: ground for rescission, for rescission actions. -/
  ground : RescissionGround := RescissionGround.otherGround
  /-- P05: date the aggrieved party discovered the facts constituting the fraud or mistake. -/
  fraudOrMistakeDiscoveryDate : Option Date := none
  deriving DecidableEq, Repr

/-- The last date to file within the two-year period (the date two years after the clock starts), per P01-P05. None if this section sets no two-year period for the action (kind other, or excluded by another section), or if the needed discovery date is missing. Does NOT cover tolling or other limitation rules. -/
/- Law (P01): "Within two years: 1. An action upon a contract, obligation or liability not founded upon an
   instrument of writing, except as provided in Section 2725 of the Commercial Code or subdivision 2 of
   Section 337 ...; or an action founded upon a contract ... evidenced by a certificate, or abstract or
   guaranty of title of real property, or by a policy of title insurance; provided, that the cause of
   action ... shall not be deemed to have accrued until the discovery of the loss or damage."
   (P02) "An action against a sheriff or coroner upon a liability incurred by the doing of an act in an
   official capacity ..."
   (P03) "An action based upon the rescission of a contract not in writing."
   (P04) "The time begins to run from the date upon which the facts that entitle the aggrieved party to
   rescind occurred."
   (P05) "Where the ground for rescission is fraud or mistake, the time does not begin to run until the
   discovery by the aggrieved party of the facts constituting the fraud or mistake."
   Reading: where a discovery date applies, the clock starts at the later of the accrual date and the
   discovery date. Two years after 29 February is taken as 28 February. -/
def filingDeadline (c : Case) : Option Date :=
  match c.kind with
  | ActionKind.unwrittenContract =>
      (if c.excludedByOtherSection then none else some (plus2 c.accrualDate))
  | ActionKind.titleInstrument =>
      (match c.lossDiscoveryDate with
       | none => none
       | some d => some (plus2 (later c.accrualDate d)))
  | ActionKind.sheriffOrCoroner => some (plus2 c.accrualDate)
  | ActionKind.rescissionUnwrittenContract =>
      (match c.ground with
       | RescissionGround.otherGround => some (plus2 c.accrualDate)
       | _ =>
         (match c.fraudOrMistakeDiscoveryDate with
          | none => none
          | some d => some (plus2 (later c.accrualDate d))))
  | ActionKind.other => none
where
  later (a b : Date) : Date :=
    if decide (a.year < b.year) ||
        (a.year == b.year && (decide (a.month < b.month) ||
          (a.month == b.month && decide (a.day ≤ b.day)))) then b else a
  plus2 (d : Date) : Date :=
    if d.month == 2 && d.day == 29 then { year := d.year + 2, month := 2, day := 28 }
    else { d with year := d.year + 2 }

-- Tests
#guard filingDeadline { kind := ActionKind.unwrittenContract, accrualDate := { year := 2000, month := 3, day := 1 } } == some ({ year := 2002, month := 3, day := 1 } : Date)
#guard filingDeadline { kind := ActionKind.unwrittenContract, excludedByOtherSection := true } == none
#guard filingDeadline { kind := ActionKind.other } == none
#guard filingDeadline { kind := ActionKind.sheriffOrCoroner, accrualDate := { year := 1999, month := 12, day := 31 } } == some ({ year := 2001, month := 12, day := 31 } : Date)
#guard filingDeadline { kind := ActionKind.sheriffOrCoroner, accrualDate := { year := 2000, month := 2, day := 29 } } == some ({ year := 2002, month := 2, day := 28 } : Date)
#guard filingDeadline { kind := ActionKind.titleInstrument, accrualDate := { year := 2000, month := 1, day := 1 } } == none
#guard filingDeadline { kind := ActionKind.titleInstrument, accrualDate := { year := 2000, month := 1, day := 1 }, lossDiscoveryDate := some { year := 2003, month := 6, day := 15 } } == some ({ year := 2005, month := 6, day := 15 } : Date)
#guard filingDeadline { kind := ActionKind.titleInstrument, accrualDate := { year := 2000, month := 1, day := 1 }, lossDiscoveryDate := some { year := 2000, month := 1, day := 1 } } == some ({ year := 2002, month := 1, day := 1 } : Date)
#guard filingDeadline { kind := ActionKind.rescissionUnwrittenContract, accrualDate := { year := 2001, month := 5, day := 5 } } == some ({ year := 2003, month := 5, day := 5 } : Date)
#guard filingDeadline { kind := ActionKind.rescissionUnwrittenContract, ground := RescissionGround.fraud, accrualDate := { year := 2001, month := 5, day := 5 } } == none
#guard filingDeadline { kind := ActionKind.rescissionUnwrittenContract, ground := RescissionGround.mistake, accrualDate := { year := 2001, month := 5, day := 5 }, fraudOrMistakeDiscoveryDate := some { year := 2002, month := 1, day := 10 } } == some ({ year := 2004, month := 1, day := 10 } : Date)
#guard filingDeadline { kind := ActionKind.rescissionUnwrittenContract, ground := RescissionGround.otherGround, accrualDate := { year := 2001, month := 5, day := 5 }, fraudOrMistakeDiscoveryDate := some { year := 2002, month := 1, day := 10 } } == some ({ year := 2003, month := 5, day := 5 } : Date)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- oral contract (P01): two years from accrual
#guard (filingDeadline {kind := ActionKind.unwrittenContract, accrualDate := ⟨2000, 3, 15⟩} == (some ⟨2002, 3, 15⟩ : Option Date))

-- oral contract excluded (P01): Commercial Code 2725 / 337(2) exception
#guard (filingDeadline {kind := ActionKind.unwrittenContract, excludedByOtherSection := true, accrualDate := ⟨2000, 3, 15⟩} == (none : Option Date))

-- oral contract ignores loss discovery (P01): discovery rule only for title instruments
#guard (filingDeadline {kind := ActionKind.unwrittenContract, accrualDate := ⟨2000, 3, 15⟩, lossDiscoveryDate := some ⟨2001, 1, 1⟩} == (some ⟨2002, 3, 15⟩ : Option Date))

-- title insurance, discovered later (P01): accrues on discovery of loss
#guard (filingDeadline {kind := ActionKind.titleInstrument, accrualDate := ⟨2000, 1, 1⟩, lossDiscoveryDate := some ⟨2005, 6, 10⟩} == (some ⟨2007, 6, 10⟩ : Option Date))

-- title insurance, no discovery (P01): not accrued until discovery
#guard (filingDeadline {kind := ActionKind.titleInstrument, accrualDate := ⟨2000, 1, 1⟩} == (none : Option Date))

-- sheriff (P02): two years
#guard (filingDeadline {kind := ActionKind.sheriffOrCoroner, accrualDate := ⟨2010, 8, 20⟩} == (some ⟨2012, 8, 20⟩ : Option Date))

-- rescission other ground (P03 P04): runs from date facts occurred
#guard (filingDeadline {kind := ActionKind.rescissionUnwrittenContract, accrualDate := ⟨2003, 4, 1⟩} == (some ⟨2005, 4, 1⟩ : Option Date))

-- rescission other ground with discovery date (P04 P05): delay only for fraud or mistake
#guard (filingDeadline {kind := ActionKind.rescissionUnwrittenContract, accrualDate := ⟨2003, 4, 1⟩, ground := RescissionGround.otherGround, fraudOrMistakeDiscoveryDate := some ⟨2004, 1, 1⟩} == (some ⟨2005, 4, 1⟩ : Option Date))

-- rescission fraud (P05): runs from discovery of fraud
#guard (filingDeadline {kind := ActionKind.rescissionUnwrittenContract, accrualDate := ⟨2003, 4, 1⟩, ground := RescissionGround.fraud, fraudOrMistakeDiscoveryDate := some ⟨2004, 9, 30⟩} == (some ⟨2006, 9, 30⟩ : Option Date))

-- rescission mistake (P05): runs from discovery of mistake
#guard (filingDeadline {kind := ActionKind.rescissionUnwrittenContract, accrualDate := ⟨2005, 2, 1⟩, ground := RescissionGround.mistake, fraudOrMistakeDiscoveryDate := some ⟨2007, 1, 15⟩} == (some ⟨2009, 1, 15⟩ : Option Date))

-- rescission fraud not discovered (P05): time not begun to run
#guard (filingDeadline {kind := ActionKind.rescissionUnwrittenContract, accrualDate := ⟨2003, 4, 1⟩, ground := RescissionGround.fraud} == (none : Option Date))

-- other action (P01): not covered
#guard (filingDeadline {kind := ActionKind.other, accrualDate := ⟨2003, 4, 1⟩} == (none : Option Date))

-- oral contract Dec 31 (P01): two years
#guard (filingDeadline {kind := ActionKind.unwrittenContract, accrualDate := ⟨2019, 12, 31⟩} == (some ⟨2021, 12, 31⟩ : Option Date))

end CaliforniaLaw.CCP.S339

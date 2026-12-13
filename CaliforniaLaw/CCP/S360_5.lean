/-!
# Code of Civil Procedure § 360.5

Status: **passed**

## The law

Stats. 1953, Ch. 655. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** No waiver shall bar a defense to any action that the action was not commenced within the time limited by this title unless the waiver is in writing and signed by the person obligated.

**P02** No waiver executed prior to the expiration of the time limited for the commencement of the action by this title shall be effective for a period exceeding four years from the date of expiration of the time limited for commencement of the action by this title and no waiver executed after the expiration of such time shall be effective for a period exceeding four years from the date thereof, but any such waiver may be renewed for a further period of not exceeding four years from the expiration
of the immediately preceding waiver.

**P03** Such waivers may be made successively.

**P04** The provisions of this section shall not be applicable to any acknowledgment, promise or any form of waiver which is in writing and signed by the person obligated and given to any county to secure repayment of indigent aid or the repayment of moneys fraudulently or illegally obtained from the county.
-/

/-!
## Choices made where the text is open

- A waiver executed exactly on the expiry date: both branches give the same end date, so I did not decide whether that is "prior to" or "after" expiry.
- Four years from 29 February landing in a non-leap year: I used 28 February. A person should confirm.
- For a renewal I use the preceding waiver's expiry plus four years, whatever the execution date. Whether a renewal may be made before the earlier waiver expires is not stated.
- The county exception (P04) is checked before the writing rule; the header flag already includes "in writing and signed", so an unsigned county waiver is treated as ordinary (noEffect).
- "The time limited by this title" is supplied as a fact (limitationExpiry); the title's own periods are outside this section.
- A waiver executed on the very day the limitation period expires is neither clearly "prior to" nor "after" the expiration.
- A county waiver flag set while the waiver is not in writing or not signed: P04 only covers written, signed instruments, so the result (noEffect vs sectionInapplicable) is unclear.
- A renewal executed after the preceding waiver had already expired (lapsed) — whether it is still a "renewal" measured from the preceding expiry or a fresh post-expiry waiver.
- A start date of Feb 29 where four years later is not a leap year (e.g. 2096-02-29 → 2100): the section does not say which day the period ends.
-/

/-!
## Points a checker marked as unclear or missing

- P04 requires the county waiver to be in writing and signed. The code checks only givenToCountyForAidOrFraudRepayment and ignores inWriting/signedByObligor, so {givenToCountyForAidOrFraudRepayment := true} with inWriting = false gives sectionInapplicable, when an unwritten waiver to a county should fall under P01 (noEffect). The flag's documentation already includes 'in writing, signed', so those inputs contradict each other. With consistent inputs the result is correct, but the redundancy is fragile.
- P02 renewal. A waiver given after the preceding waiver has already lapsed, and after the limitation period has expired, is capped by the code at 4 years from the preceding waiver's expiry. If it were treated as a fresh waiver executed after expiration, the cap would be 4 years from its own date, which is later. The text does not settle whether such a waiver is a 'renewal'.
- execution exactly on the expiry date is neither 'prior to' nor 'after'. The code gives plus4(expiry) either way, which is consistent.
-/

namespace CaliforniaLaw.CCP.S360_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one waiver of a limitations defense (CCP 360.5). -/
structure Case where
  /-- The waiver is in writing (P01). -/
  inWriting : Bool := false
  /-- The writing is signed by the person obligated (P01). -/
  signedByObligor : Bool := false
  /-- The date the waiver was executed (P02). -/
  executionDate : Date := {}
  /-- The date the time limited by this title for commencing the action expires (P02). -/
  limitationExpiry : Date := {}
  /-- If this waiver renews an earlier waiver, the date the immediately preceding waiver expires; none if it is not a renewal (P02, P03). -/
  precedingWaiverExpiry : Option Date := none
  /-- The waiver, acknowledgment or promise is in writing, signed by the obligor, and given to a county to secure repayment of indigent aid or of money fraudulently or illegally obtained from the county (P04). -/
  givenToCountyForAidOrFraudRepayment : Bool := false
  deriving DecidableEq, Repr

/-- Result: how long a waiver is effective under this section. -/
inductive WaiverEffect where
  /-- The waiver does not bar the defense of lateness because it is not written and signed (P01). -/
  | noEffect
  /-- This section does not apply (county exception, P04); no limit comes from this section. -/
  | sectionInapplicable
  /-- Effective at most until this date (4 years after: the limitation expiry if executed before it, the execution date if executed after it, or the preceding waiver's expiry if a renewal) (P02, P03). -/
  | effectiveUntil (latest : Date)
  deriving DecidableEq, Repr

/-- The latest date the waiver is effective under this section. Does NOT cover whether the underlying action is otherwise barred. -/
/- "No waiver shall bar a defense ... unless the waiver is in writing and signed by the person obligated."
   "No waiver executed prior to the expiration of the time limited ... shall be effective for a period
   exceeding four years from the date of expiration ... and no waiver executed after the expiration of such
   time shall be effective for a period exceeding four years from the date thereof, but any such waiver may
   be renewed for a further period of not exceeding four years from the expiration of the immediately
   preceding waiver." "Such waivers may be made successively."
   "The provisions of this section shall not be applicable to any acknowledgment, promise or any form of
   waiver which is in writing and signed ... and given to any county ..."
   Readings: the county exception is checked first. Executed exactly on the expiry date gives the same
   result either way. Four years after 29 Feb in a non-leap year is taken as 28 Feb. -/
def waiverEffect (c : Case) : WaiverEffect :=
  if c.givenToCountyForAidOrFraudRepayment then WaiverEffect.sectionInapplicable
  else if !(c.inWriting && c.signedByObligor) then WaiverEffect.noEffect
  else
    match c.precedingWaiverExpiry with
    | some d => WaiverEffect.effectiveUntil (plus4 d)
    | none =>
      if dateLt c.executionDate c.limitationExpiry
      then WaiverEffect.effectiveUntil (plus4 c.limitationExpiry)
      else WaiverEffect.effectiveUntil (plus4 c.executionDate)
where
  plus4 (d : Date) : Date :=
    let y := d.year + 4
    let leap := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0
    if d.month == 2 && d.day == 29 && !leap then { d with year := y, day := 28 }
    else { d with year := y }
  dateLt (a b : Date) : Bool :=
    a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day < b.day)))

#guard waiverEffect { signedByObligor := true } == WaiverEffect.noEffect
#guard waiverEffect { inWriting := true } == WaiverEffect.noEffect
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2020, 1, 1⟩, limitationExpiry := ⟨2021, 6, 15⟩ } == WaiverEffect.effectiveUntil ⟨2025, 6, 15⟩
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2021, 6, 14⟩, limitationExpiry := ⟨2021, 6, 15⟩ } == WaiverEffect.effectiveUntil ⟨2025, 6, 15⟩
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2021, 6, 15⟩, limitationExpiry := ⟨2021, 6, 15⟩ } == WaiverEffect.effectiveUntil ⟨2025, 6, 15⟩
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2021, 6, 16⟩, limitationExpiry := ⟨2021, 6, 15⟩ } == WaiverEffect.effectiveUntil ⟨2025, 6, 16⟩
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2024, 1, 1⟩, limitationExpiry := ⟨2021, 6, 15⟩, precedingWaiverExpiry := some ⟨2025, 6, 15⟩ } == WaiverEffect.effectiveUntil ⟨2029, 6, 15⟩
#guard waiverEffect { inWriting := true, signedByObligor := true, givenToCountyForAidOrFraudRepayment := true } == WaiverEffect.sectionInapplicable
#guard waiverEffect { givenToCountyForAidOrFraudRepayment := true } == WaiverEffect.sectionInapplicable
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2030, 1, 1⟩, limitationExpiry := ⟨2024, 2, 29⟩ } == WaiverEffect.effectiveUntil ⟨2034, 1, 1⟩
#guard waiverEffect { inWriting := true, signedByObligor := true, executionDate := ⟨2020, 1, 1⟩, limitationExpiry := ⟨2096, 2, 29⟩ } == WaiverEffect.effectiveUntil ⟨2100, 2, 28⟩

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- oral waiver (P01): must be in writing and signed
#guard (waiverEffect {inWriting := false, signedByObligor := false, executionDate := {year := 2020, month := 3, day := 15}, limitationExpiry := {year := 2021, month := 6, day := 30}} == WaiverEffect.noEffect)

-- written but unsigned (P01): must be signed by person obligated
#guard (waiverEffect {inWriting := true, signedByObligor := false, executionDate := {year := 2020, month := 3, day := 15}, limitationExpiry := {year := 2021, month := 6, day := 30}} == WaiverEffect.noEffect)

-- executed before expiry (P01 P02): 4 years from expiry of limitation period
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2020, month := 3, day := 15}, limitationExpiry := {year := 2021, month := 6, day := 30}} == WaiverEffect.effectiveUntil ({year := 2025, month := 6, day := 30} : Date))

-- executed one day before expiry (P02): prior to expiration: 4 years from expiry
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2021, month := 6, day := 29}, limitationExpiry := {year := 2021, month := 6, day := 30}} == WaiverEffect.effectiveUntil ({year := 2025, month := 6, day := 30} : Date))

-- executed one day after expiry (P02): after expiration: 4 years from date of waiver
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2021, month := 7, day := 1}, limitationExpiry := {year := 2021, month := 6, day := 30}} == WaiverEffect.effectiveUntil ({year := 2025, month := 7, day := 1} : Date))

-- executed well after expiry (P02): 4 years from date thereof
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2022, month := 1, day := 10}, limitationExpiry := {year := 2021, month := 6, day := 30}} == WaiverEffect.effectiveUntil ({year := 2026, month := 1, day := 10} : Date))

-- leap day expiry (P02): 2024 is a leap year, 4 years later
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2019, month := 1, day := 1}, limitationExpiry := {year := 2020, month := 2, day := 29}} == WaiverEffect.effectiveUntil ({year := 2024, month := 2, day := 29} : Date))

-- renewal (P02 P03): renewal up to 4 years from expiry of preceding waiver
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2025, month := 5, day := 1}, limitationExpiry := {year := 2021, month := 6, day := 30}, precedingWaiverExpiry := some ({year := 2025, month := 6, day := 30} : Date)} == WaiverEffect.effectiveUntil ({year := 2029, month := 6, day := 30} : Date))

-- second successive renewal (P02 P03): waivers may be made successively
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2029, month := 6, day := 1}, limitationExpiry := {year := 2021, month := 6, day := 30}, precedingWaiverExpiry := some ({year := 2029, month := 6, day := 30} : Date)} == WaiverEffect.effectiveUntil ({year := 2033, month := 6, day := 30} : Date))

-- unsigned renewal (P01 P02): P01 applies to any waiver
#guard (waiverEffect {inWriting := true, signedByObligor := false, executionDate := {year := 2025, month := 5, day := 1}, limitationExpiry := {year := 2021, month := 6, day := 30}, precedingWaiverExpiry := some ({year := 2025, month := 6, day := 30} : Date)} == WaiverEffect.noEffect)

-- county aid waiver (P04): section not applicable to county waivers
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2020, month := 3, day := 15}, limitationExpiry := {year := 2021, month := 6, day := 30}, givenToCountyForAidOrFraudRepayment := true} == WaiverEffect.sectionInapplicable)

-- county waiver executed after expiry (P04): no four-year limit applies
#guard (waiverEffect {inWriting := true, signedByObligor := true, executionDate := {year := 2030, month := 1, day := 1}, limitationExpiry := {year := 2021, month := 6, day := 30}, givenToCountyForAidOrFraudRepayment := true} == WaiverEffect.sectionInapplicable)

end CaliforniaLaw.CCP.S360_5

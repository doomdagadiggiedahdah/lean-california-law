/-!
# Business and Professions Code § 17550.195

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 5 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) The Attorney General shall immediately suspend the registration of a seller of travel who has been convicted of a felony offense pursuant to Section 17550.19.

**P02** (b) A person who has been convicted of a felony offense pursuant to Section 17550.19 is prohibited, for a period of seven years commencing on the date of his or her conviction, from registering as a seller of travel and from participating in the Travel Consumer Restitution Fund.
-/

/-!
## Choices made where the text is open

- Does "seven years commencing on the date of conviction" include the conviction day as day one (so the bar ends the day before the seventh anniversary), or does it end on the anniversary? I used the former.
- For a conviction on Feb 29, which day does the seven-year period end? I compared dates as plain year/month/day.
- Does a conviction that is later reversed, or an appeal pending, still count as "convicted"? Not modelled.
- On the exact 7th anniversary of the conviction (e.g. conviction 2010-03-15, asked 2017-03-15): whether the seven-year period ends at the end of the day before or includes the anniversary day.
- Conviction on February 29 and the anniversary falling in a non-leap year.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the 7th anniversary day itself is inside the bar. The code excludes it, a fair reading of 'seven years commencing on' the conviction date.
- 'Immediately' (timing of the suspension) and how long the suspension lasts are not expressible.
-/

namespace CaliforniaLaw.BPC.S17550_195

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Facts about one person who may be a seller of travel (BPC 17550.195). -/
structure Case where
  /-- P01, P02: the person has been convicted of a felony offense pursuant to Section 17550.19. -/
  convictedFelony17550_19 : Bool := false
  /-- P02: date of that conviction (ignored when there is no such conviction). -/
  convictionDate : Date := { year := 0, month := 1, day := 1 }
  /-- P01: the person currently holds a seller of travel registration. -/
  currentlyRegistered : Bool := false
  /-- The date on which the question is asked (the date to be tested). -/
  asOf : Date := { year := 0, month := 1, day := 1 }
  deriving DecidableEq, Repr

/-- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (decide (a.year = b.year) &&
    (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day < b.day))))

/-- P01: true if the Attorney General must immediately suspend the person's registration
(registered and convicted of the felony). Does NOT cover how long the suspension lasts or
any other ground for suspension. -/
-- "The Attorney General shall immediately suspend the registration of a seller of travel who has
-- been convicted of a felony offense pursuant to Section 17550.19."
def mustSuspendRegistration (c : Case) : Bool :=
  c.currentlyRegistered && c.convictedFelony17550_19

/-- P02: true if on date `asOf` the person is prohibited from registering as a seller of travel
and from participating in the Travel Consumer Restitution Fund. The seven-year period begins on
the conviction date. Does NOT cover other reasons a person may be barred. -/
-- "prohibited, for a period of seven years commencing on the date of his or her conviction"
-- Reading: the conviction day is day one; the bar covers conviction date up to but excluding the
-- seventh anniversary. (Feb 29 convictions: anniversary compared as a plain tuple.)
def isBarred (c : Case) : Bool :=
  c.convictedFelony17550_19 &&
  !(dateLt c.asOf c.convictionDate) &&
  dateLt c.asOf { year := c.convictionDate.year + 7, month := c.convictionDate.month,
                  day := c.convictionDate.day }

#guard mustSuspendRegistration { convictedFelony17550_19 := true, currentlyRegistered := true } = true
#guard mustSuspendRegistration { convictedFelony17550_19 := true, currentlyRegistered := false } = false
#guard mustSuspendRegistration { convictedFelony17550_19 := false, currentlyRegistered := true } = false
#guard isBarred { convictedFelony17550_19 := true, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2010,5,1⟩ } = true
#guard isBarred { convictedFelony17550_19 := true, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2010,4,30⟩ } = false
#guard isBarred { convictedFelony17550_19 := true, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2017,4,30⟩ } = true
#guard isBarred { convictedFelony17550_19 := true, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2017,5,1⟩ } = false
#guard isBarred { convictedFelony17550_19 := true, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2018,1,1⟩ } = false
#guard isBarred { convictedFelony17550_19 := false, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2011,1,1⟩ } = false
#guard isBarred { convictedFelony17550_19 := true, convictionDate := ⟨2010,5,1⟩, asOf := ⟨2013,1,1⟩ } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registered and convicted: suspend (P01): AG shall immediately suspend registration of a seller of travel convicted of the felony
#guard (mustSuspendRegistration {convictedFelony17550_19 := true, currentlyRegistered := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2010, 3, 20⟩} == true)

-- registered, not convicted: no suspension (P01): suspension requires a 17550.19 felony conviction
#guard (mustSuspendRegistration {convictedFelony17550_19 := false, currentlyRegistered := true} == false)

-- convicted, not registered: nothing to suspend (P01): only a registration can be suspended; function defined as registered and convicted
#guard (mustSuspendRegistration {convictedFelony17550_19 := true, currentlyRegistered := false, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2010, 3, 20⟩} == false)

-- neither (P01): no conviction, no registration
#guard (mustSuspendRegistration {} == false)

-- registered and convicted long ago: still suspend (P01): P01 has no time limit
#guard (mustSuspendRegistration {convictedFelony17550_19 := true, currentlyRegistered := true, convictionDate := ⟨2000, 1, 1⟩, asOf := ⟨2020, 1, 1⟩} == true)

-- not convicted: not barred (P02): bar applies only to persons convicted of the felony
#guard (isBarred {convictedFelony17550_19 := false, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2012, 1, 1⟩} == false)

-- on conviction date: barred (P02): period commences on the date of conviction
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2010, 3, 15⟩} == true)

-- day after conviction: barred (P02): within seven years
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2010, 3, 16⟩} == true)

-- three years in: barred (P02): within seven years
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2013, 8, 1⟩} == true)

-- two days before 7th anniversary: barred (P02): still within seven years of 2010-03-15
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2017, 3, 13⟩} == true)

-- day before 7th anniversary: barred (P02): last day of seven years counted from 2010-03-15 under any counting
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2017, 3, 14⟩} == true)

-- day after 7th anniversary: not barred (P02): seven years have elapsed
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2017, 3, 16⟩} == false)

-- eight years after: not barred (P02): beyond seven years
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2018, 3, 15⟩} == false)

-- month earlier in 7th year: barred (P02): month compares before anniversary month
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2017, 2, 28⟩} == true)

-- month later in 7th anniversary year: not barred (P02): past seven years; checks month compare
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2017, 4, 1⟩} == false)

-- before conviction date: not barred (P02): period commences on the conviction date
#guard (isBarred {convictedFelony17550_19 := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2010, 3, 14⟩} == false)

-- barred regardless of registration (P02): bar does not depend on registration status
#guard (isBarred {convictedFelony17550_19 := true, currentlyRegistered := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2011, 3, 15⟩} == true)

-- suspend and barred together (P01 P02): both consequences follow the conviction
#guard (mustSuspendRegistration {convictedFelony17550_19 := true, currentlyRegistered := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2012, 1, 1⟩} && isBarred {convictedFelony17550_19 := true, currentlyRegistered := true, convictionDate := ⟨2010, 3, 15⟩, asOf := ⟨2012, 1, 1⟩})

end CaliforniaLaw.BPC.S17550_195

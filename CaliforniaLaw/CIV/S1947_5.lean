/-!
# Civil Code § 1947.5

Status: **passed**

## The law

Stats. 2016, 2 Ex. Sess., Ch. 7, Sec. 8 (SB 5, 2015-16 session, extra session 2). In force from 2016-06-09.

**P01** (a) A landlord of a residential dwelling unit, as defined in Section 1940, or his or her agent, may prohibit the smoking of a cigarette, as defined in Section 104556 of the Health and Safety Code, or other tobacco product on the property or in any building or portion of the building, including any dwelling unit, other interior or exterior area, or the premises on which it is located, in accordance with this article.

**P02** (b) (1) Every lease or rental agreement entered into on or after January 1, 2012, for a residential dwelling unit on property on any portion of which the landlord has prohibited the smoking of cigarettes or other tobacco products pursuant to this article shall include a provision that specifies the areas on the property where smoking is prohibited, if the lessee has not previously occupied the dwelling unit.

**P03** (2) For a lease or rental agreement entered into before January 1, 2012, a prohibition against the smoking of cigarettes or other tobacco products in any portion of the property in which smoking was previously permitted shall constitute a change of the terms of tenancy, requiring adequate notice in writing, to be provided in the manner prescribed in Section 827.

**P04** (c) A landlord who exercises the
authority provided in subdivision (a) to prohibit smoking shall be subject to federal, state, and local requirements governing changes to the terms of a lease or rental agreement for tenants with leases or rental agreements that are in existence at the time that the policy limiting or prohibiting smoking is adopted.

**P05** (d) This section shall not be construed to preempt any local ordinance in effect on or before January 1, 2012, or any provision of a local ordinance in effect on or after January 1, 2012, that restricts the smoking of cigarettes or other tobacco products.

**P06** (e) A limitation or prohibition of the use of any tobacco product shall not affect any other term or condition of the tenancy, nor shall this section be construed to require statutory authority to establish or enforce any other lawful term or condition of the tenancy.

**P07** (f) For purposes of this section, “smoking” has the same meaning as in subdivision (c) of Section 22950.5 of the Business and Professions Code.

**P08** (g) For purposes of this section, “tobacco product” means a product or device as defined in subdivision (d) of Section 22950.5 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- A lease dated on or after 2012-01-01 where the lessee previously occupied the unit: P02 requires no area provision, and P03 covers only pre-2012 leases. I left both false; whether some other notice is needed is not decided here (P04 points to other law).
- A lease dated on or after 2012-01-01 where the landlord adds a prohibition later: not covered by P02 or P03; I return false for both.
- P02 applies "if the lessee has not previously occupied the dwelling unit"; I read this as applying only to the new-lease rule, not to P03.
- "Smoking" and "tobacco product" (P07, P08) are defined in the Business and Professions Code, not in this section; I rely on the header flag.
- P03 says "adequate notice in writing" per Section 827; adequacy is not modelled, only whether notice is required.
- Written notice where the landlord has not (yet) adopted any prohibition (landlordProhibitsSmokingOnSomePortion false) but smoking was previously permitted: the flag's role for P03 is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (other federal, state, and local lease-change requirements for existing tenants), P05 (no preemption of local ordinances), and P06 (other tenancy terms unaffected) are not modeled.
- the Date type accepts invalid dates such as month 13 or day 0. dateKey still orders them, but the results are meaningless.
-/

namespace CaliforniaLaw.CIV.S1947_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- One residential tenancy and a landlord's smoking prohibition. -/
structure Case where
  /-- The party acting is a landlord of a residential dwelling unit (Civil Code 1940) or the landlord's agent (P01). -/
  isResidentialLandlordOrAgent : Bool := true
  /-- The thing to be prohibited is smoking of a cigarette or other tobacco product (P01, P07, P08). -/
  isCigaretteOrTobaccoProduct : Bool := true
  /-- The landlord has prohibited smoking on some portion of the property (P02). -/
  landlordProhibitsSmokingOnSomePortion : Bool := false
  /-- Date the lease or rental agreement was entered into (P02, P03). -/
  leaseDate : Date := { year := 2020, month := 1, day := 1 }
  /-- The lessee has previously occupied the dwelling unit (P02). -/
  lesseeHasPreviouslyOccupied : Bool := false
  /-- Smoking was previously permitted in the portion now prohibited (P03). -/
  smokingPreviouslyPermittedInPortion : Bool := false
  deriving DecidableEq, Repr

-- Helpers: comparable date key, and the cutoff 2012-01-01.
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day
def onOrAfter2012 (d : Date) : Bool := decide (20120101 ≤ dateKey d)
def mkDate (y m d : Nat) : Date := { year := y, month := m, day := d }

/-- Whether the landlord may prohibit smoking of tobacco on the property under this section (P01). Does NOT cover local ordinances or lease-change rules. -/
-- "A landlord of a residential dwelling unit ... or his or her agent, may prohibit the smoking of a cigarette ...
-- or other tobacco product on the property or in any building or portion of the building ..."
-- (f)/(g): "smoking" and "tobacco product" are defined elsewhere; the header flag carries them.
def mayProhibitSmoking (c : Case) : Bool :=
  c.isResidentialLandlordOrAgent && c.isCigaretteOrTobaccoProduct

/-- Whether the lease must include a provision specifying the areas where smoking is prohibited (P02). -/
-- "Every lease or rental agreement entered into on or after January 1, 2012, for a residential dwelling unit on
-- property on any portion of which the landlord has prohibited the smoking ... shall include a provision that
-- specifies the areas on the property where smoking is prohibited, if the lessee has not previously occupied the dwelling unit."
def leaseMustSpecifyAreas (c : Case) : Bool :=
  mayProhibitSmoking c && c.landlordProhibitsSmokingOnSomePortion && onOrAfter2012 c.leaseDate
    && !c.lesseeHasPreviouslyOccupied

/-- Whether the prohibition is a change of terms needing adequate written notice under Civil Code 827 (P03). Does NOT cover other rules for changing existing leases (P04). -/
-- "For a lease or rental agreement entered into before January 1, 2012, a prohibition against the smoking ... in any
-- portion of the property in which smoking was previously permitted shall constitute a change of the terms of
-- tenancy, requiring adequate notice in writing ..."
def writtenNoticeRequired (c : Case) : Bool :=
  mayProhibitSmoking c && c.landlordProhibitsSmokingOnSomePortion && !onOrAfter2012 c.leaseDate
    && c.smokingPreviouslyPermittedInPortion

#guard mayProhibitSmoking {} = true
#guard mayProhibitSmoking { isResidentialLandlordOrAgent := false } = false
#guard mayProhibitSmoking { isCigaretteOrTobaccoProduct := false } = false
#guard leaseMustSpecifyAreas { landlordProhibitsSmokingOnSomePortion := true } = true
#guard leaseMustSpecifyAreas { landlordProhibitsSmokingOnSomePortion := true, leaseDate := mkDate 2012 1 1 } = true
#guard leaseMustSpecifyAreas { landlordProhibitsSmokingOnSomePortion := true, leaseDate := mkDate 2011 12 31 } = false
#guard leaseMustSpecifyAreas { landlordProhibitsSmokingOnSomePortion := true, lesseeHasPreviouslyOccupied := true } = false
#guard leaseMustSpecifyAreas {} = false
#guard writtenNoticeRequired { landlordProhibitsSmokingOnSomePortion := true, leaseDate := mkDate 2011 12 31, smokingPreviouslyPermittedInPortion := true } = true
#guard writtenNoticeRequired { landlordProhibitsSmokingOnSomePortion := true, leaseDate := mkDate 2012 1 1, smokingPreviouslyPermittedInPortion := true } = false
#guard writtenNoticeRequired { landlordProhibitsSmokingOnSomePortion := true, leaseDate := mkDate 2011 12 31 } = false
#guard writtenNoticeRequired { leaseDate := mkDate 2011 12 31, smokingPreviouslyPermittedInPortion := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- landlord may prohibit tobacco smoking (P01): residential landlord, cigarette or tobacco
#guard (mayProhibitSmoking {} == true)

-- not a residential landlord (P01): authority is given to residential landlords or agents
#guard (mayProhibitSmoking {isResidentialLandlordOrAgent := false} == false)

-- not tobacco (P01): section covers cigarettes and tobacco products
#guard (mayProhibitSmoking {isCigaretteOrTobaccoProduct := false} == false)

-- lease on 2012-01-01 must specify (P02): entered on or after January 1, 2012
#guard (leaseMustSpecifyAreas {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2012, month := 1, day := 1}} == true)

-- lease 2012-01-02 must specify (P02): after January 1, 2012
#guard (leaseMustSpecifyAreas {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2012, month := 1, day := 2}} == true)

-- lease 2011-12-31 need not specify (P02): before January 1, 2012
#guard (leaseMustSpecifyAreas {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2011, month := 12, day := 31}} == false)

-- lessee previously occupied (P02): only if lessee has not previously occupied
#guard (leaseMustSpecifyAreas {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2020, month := 1, day := 1}, lesseeHasPreviouslyOccupied := true} == false)

-- no prohibition on property (P02): only for property where landlord prohibited smoking
#guard (leaseMustSpecifyAreas {landlordProhibitsSmokingOnSomePortion := false, leaseDate := {year := 2020, month := 1, day := 1}} == false)

-- pre-2012 lease, previously permitted: notice (P03): change of terms requiring written notice
#guard (writtenNoticeRequired {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2011, month := 12, day := 31}, smokingPreviouslyPermittedInPortion := true} == true)

-- lease on 2012-01-01: no P03 notice (P03): P03 covers only leases before January 1, 2012
#guard (writtenNoticeRequired {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2012, month := 1, day := 1}, smokingPreviouslyPermittedInPortion := true} == false)

-- pre-2012 lease, smoking not previously permitted (P03): only for portions where smoking was previously permitted
#guard (writtenNoticeRequired {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 2005, month := 6, day := 1}, smokingPreviouslyPermittedInPortion := false} == false)

-- old lease 1999, previously permitted (P03): before 2012 and previously permitted
#guard (writtenNoticeRequired {landlordProhibitsSmokingOnSomePortion := true, leaseDate := {year := 1999, month := 3, day := 10}, smokingPreviouslyPermittedInPortion := true} == true)

end CaliforniaLaw.CIV.S1947_5

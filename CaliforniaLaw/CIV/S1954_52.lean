/-!
# Civil Code § 1954.52

Status: **passed**

## The law

Stats. 2004, Ch. 568, Sec. 4 (SB 1145, 2003-04 session). In force from 2005-01-01.

**P01** (a) Notwithstanding any other provision of law, an owner of residential real property may establish the initial and all subsequent rental rates for a dwelling or a unit about which any of the following is true:

**P02** (1) It has a certificate of occupancy issued after February 1, 1995.

**P03** (2) It has already been exempt from the residential rent control ordinance of a public entity on or before February 1, 1995,
pursuant to a local exemption for newly constructed units.

**P04** (3) (A) It is alienable separate from the title to any other dwelling unit or is a subdivided interest in a subdivision, as specified in subdivision (b), (d), or (f) of Section 11004.5 of the Business and Professions Code.

**P05** (B) This paragraph does not apply to either of the following:

**P06** (i) A dwelling or unit where the preceding tenancy has been terminated by the owner by notice pursuant to Section 1946.1 or has been terminated upon a change in the terms of the tenancy noticed pursuant to Section 827.

**P07** (ii) A condominium dwelling or unit that has not been sold separately by the subdivider to a bona fide purchaser for value.

**P08** The initial rent amount of the unit for purposes of
this chapter shall be the lawful rent in effect on May 7, 2001, unless the rent amount is governed by a different provision of this chapter.

**P09** However, if a condominium dwelling or unit meets the criteria of paragraph (1) or (2) of subdivision (a), or if all the dwellings or units except one have been sold separately by the subdivider to bona fide purchasers for value, and the subdivider has occupied that remaining unsold condominium dwelling or unit as his or her principal residence for at least one year after the subdivision occurred, then subparagraph (A) of paragraph (3) shall apply to that unsold condominium dwelling or unit.

**P10** (C) Where a dwelling or unit in which the initial or subsequent rental rates are controlled by an ordinance or charter provision in effect on January 1, 1995, the following shall apply:

**P11** (i) An owner of real property as described in this paragraph may
establish the initial and all subsequent rental rates for all existing and new tenancies in effect on or after January 1, 1999, if the tenancy in effect on or after January 1, 1999, was created between January 1, 1996, and December 31, 1998.

**P12** (ii) Commencing on January 1, 1999, an owner of real property as described in this paragraph may establish the initial and all subsequent rental rates for all new tenancies if the previous tenancy was in effect on December 31, 1995.

**P13** (iii) The initial rental rate for a dwelling or unit as described in this paragraph in which the initial rental rate is controlled by an ordinance or charter provision in effect on January 1, 1995, may not, until January 1, 1999, exceed the amount calculated pursuant to subdivision (c) of Section 1954.53.

**P14** An owner of residential real property as described in this paragraph may, until January 1, 1999, establish the
initial rental rate for a dwelling or unit only where the tenant has voluntarily vacated, abandoned, or been evicted pursuant to paragraph (2) of Section 1161 of the Code of Civil Procedure.

**P15** (b) Subdivision (a) does not apply where the owner has otherwise agreed by contract with a public entity in consideration for a direct financial contribution or any other forms of assistance specified in Chapter 4.3 (commencing with Section 65915) of Division 1 of Title 7 of the Government Code.

**P16** (c) Nothing in this section shall be construed to affect the authority of a public entity that may otherwise exist to regulate or monitor the basis for eviction.

**P17** (d) This section does not apply to any dwelling or unit that contains serious health, safety, fire, or building code violations, excluding those caused by disasters for which a
citation has been issued by the appropriate governmental agency and which has remained unabated for six months or longer preceding the vacancy.
-/

/-!
## Choices made where the text is open

- The condominium proviso (P09) says subparagraph (A) "shall apply" to the unsold condo. I read it as lifting only exception (ii) (condo not sold separately). Exception (i) (preceding tenancy ended by owner notice) still applies. Should the proviso lift (i) too?
- The proviso's first limb (condo meeting (a)(1) or (2)) is read as applying only to an unsold condo. For other units (1) and (2) already qualify on their own.
- (C)(i) reads "tenancy in effect on or after January 1, 1999, created between January 1, 1996 and December 31, 1998". I apply (C)(i) and (ii) only to rent settings on or after January 1, 1999. Before then only the P14 "vacated/abandoned/evicted" condition applies. Is that right?
- For a rent-controlled (a)(3) unit on or after 1999, neither (i) nor (ii) covers a tenancy created after 1998 whose previous tenancy was not in effect on Dec 31, 1995. I treat that as NOT allowed under (a)(3).
- I read "as described in this paragraph" so that (C) limits only the (a)(3) route, not (a)(1) or (a)(2).
- P08 sets the initial rent as the lawful rent on May 7, 2001. I did not model rent amounts.
- Subdivision (d) is applied to the whole section. "Six months or longer" is taken as at least 6 months, with the months counted before the vacancy.
- initialRentCapApplies does not depend on subdivisions (b) or (d); if (a) is switched off by those, the cap is moot.
- Header gap: no fact says whether the vacancy happened or which tenancy the date refers to for (d), and no field marks whether a unit is a "dwelling" in (a)(3)(C) beyond the given flags. I rely on the header as given.
- It is unclear whether subparagraph (3)(C) (P10-P14) further limits the paragraph (3)(A) right for rent-controlled units, or gives a separate right. So rent-controlled cases under (C)(i)/(C)(ii), and the "only where the tenant voluntarily vacated" rule before 1999, are left out.
- It is unclear whether (C) and the 1999 cap also reach rent-controlled units that are not separately alienable ("as described in this paragraph").
- The exact boundary on January 1, 1999 ("until January 1, 1999" in P13/P14 versus "commencing on January 1, 1999" in P12) is not tested for the cap.
- It is unclear whether the subdivision (d) violation exclusion needs an actual vacancy, and how "six months" counts partial months.
- It is unclear whether the cap still "applies" when (b) or (d) takes the unit out of the section, or when the tenant did not vacate.
-/

/-!
## Points a checker marked as unclear or missing

- The P09 condo proviso lifts exclusion (ii) only. The code still applies exclusion (i), owner-notice termination (P06), to an unsold condo that qualifies under the proviso. The words do not settle this.
- The rent-control conditions in (C) (P10-P14) are applied only through paragraph (3), not to units that qualify under (1) or (2). (C) sits inside paragraph (3), so this is a fair reading.
- In P17, the code requires the violation to have stayed unabated for at least 6 months. It does not check separately that the citation itself came before the vacancy.
- P11 lets the owner set rents for 'all existing and new tenancies' once the tenancy in effect on or after Jan 1, 1999 was created between 1996 and 1998. Take a new tenancy created in 2000 that follows a 1997 tenancy which was in effect on Jan 1, 1999. The facts hold only one creation date (currentTenancyCreated) and cannot record the earlier tenancy, so the code answers false where the words allow it.
- The P08 initial rent amount (lawful rent on May 7, 2001) is not modelled.
-/

namespace CaliforniaLaw.CIV.S1954_52

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1995. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one dwelling or unit and the owner's attempt to set rent (CIV 1954.52). -/
structure Case where
  /-- Date the owner is setting the rent (the new tenancy/rate takes effect). P11-P14 -/
  rentSettingDate : Date := {}
  /-- Date the certificate of occupancy was issued, if any. P02 -/
  certificateOfOccupancyDate : Option Date := none
  /-- True if the unit was already exempt on or before Feb 1, 1995 from a public entity's rent control ordinance under a local exemption for newly constructed units. P03 -/
  localNewConstructionExemptBy1995 : Bool := false
  /-- True if the unit is alienable separate from title to any other unit, or is a subdivided interest per B&P Code 11004.5(b), (d) or (f). P04 -/
  separatelyAlienableOrSubdividedInterest : Bool := false
  /-- True if the preceding tenancy was terminated by owner notice under Section 1946.1 or upon a change in terms noticed under Section 827. P06 -/
  precedingTenancyTerminatedByOwnerNotice : Bool := false
  /-- True if the unit is a condominium. P07 -/
  isCondominium : Bool := false
  /-- True if the condominium unit has not been sold separately by the subdivider to a bona fide purchaser for value. P07 -/
  condoNotSoldSeparatelyToBonaFidePurchaser : Bool := false
  /-- True if all units except this condominium unit were sold separately by the subdivider to bona fide purchasers, and the subdivider occupied this unit as principal residence for at least one year after the subdivision. P09 -/
  subdividerOccupiedLastUnsoldCondoOneYear : Bool := false
  /-- True if initial or subsequent rents were controlled by an ordinance or charter provision in effect on January 1, 1995. P10 -/
  rentControlledByOrdinanceJan1995 : Bool := false
  /-- Date the current tenancy was created (relevant for P11). -/
  currentTenancyCreated : Date := {}
  /-- True if the previous tenancy was in effect on December 31, 1995. P12 -/
  previousTenancyInEffectDec311995 : Bool := false
  /-- True if the tenant voluntarily vacated, abandoned, or was evicted under CCP 1161(2). P14 -/
  tenantVacatedAbandonedOrEvictedFor1161 : Bool := false
  /-- True if the owner agreed by contract with a public entity in consideration of a direct financial contribution or other assistance under Gov Code Chapter 4.3 (65915 et seq.). P15 -/
  contractWithPublicEntityForAssistance : Bool := false
  /-- True if the unit contains serious health, safety, fire or building code violations, not caused by disaster, for which a citation was issued by the governmental agency. P17 -/
  seriousCitedViolationNotDisaster : Bool := false
  /-- Months the cited violation remained unabated preceding the vacancy. P17 -/
  violationUnabatedMonths : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: date as a comparable number (yyyymmdd). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: build a date. -/
def mkDate (y m d : Nat) : Date := { year := y, month := m, day := d }

/- P02: "(1) It has a certificate of occupancy issued after February 1, 1995." (strictly after) -/
def meetsPara1 (c : Case) : Bool :=
  match c.certificateOfOccupancyDate with
  | some d => decide (19950201 < dateKey d)
  | none => false

/- P03: "(2) It has already been exempt from the residential rent control ordinance ... on or before February 1, 1995, pursuant to a local exemption for newly constructed units." -/
def meetsPara2 (c : Case) : Bool :=
  c.localNewConstructionExemptBy1995

/- P07: "(ii) A condominium dwelling or unit that has not been sold separately by the subdivider to a bona fide purchaser for value." -/
def unsoldCondo (c : Case) : Bool :=
  c.isCondominium && c.condoNotSoldSeparatelyToBonaFidePurchaser

/- P09: "However, if a condominium dwelling or unit meets the criteria of paragraph (1) or (2) of subdivision (a), or if all the dwellings or units except one have been sold separately ... and the subdivider has occupied that remaining unsold condominium ... for at least one year ..., then subparagraph (A) of paragraph (3) shall apply to that unsold condominium dwelling or unit."
   Reading: the proviso lifts exception (ii) (and makes (A) apply). Exception (i) is still applied (ambiguous; see questions). -/
def condoProviso (c : Case) : Bool :=
  unsoldCondo c && (meetsPara1 c || meetsPara2 c || c.subdividerOccupiedLastUnsoldCondoOneYear)

/- P04: "(3) (A) It is alienable separate from the title to any other dwelling unit or is a subdivided interest in a subdivision, as specified in subdivision (b), (d), or (f) of Section 11004.5 ..." -/
def para3A (c : Case) : Bool :=
  c.separatelyAlienableOrSubdividedInterest || condoProviso c

/- P05-P07: "(B) This paragraph does not apply to either of the following: (i) A dwelling or unit where the preceding tenancy has been terminated by the owner by notice pursuant to Section 1946.1 or has been terminated upon a change in the terms of the tenancy noticed pursuant to Section 827. (ii) A condominium dwelling or unit that has not been sold separately ..." -/
def para3Excluded (c : Case) : Bool :=
  c.precedingTenancyTerminatedByOwnerNotice || (unsoldCondo c && !condoProviso c)

/-- Helper: the rent-setting date is before January 1, 1999. -/
def beforeJan1999 (c : Case) : Bool :=
  decide (dateKey c.rentSettingDate < 19990101)

/- P10-P14: "(C) Where a dwelling or unit in which the initial or subsequent rental rates are controlled by an ordinance or charter provision in effect on January 1, 1995, the following shall apply: (i) An owner ... may establish the initial and all subsequent rental rates ... on or after January 1, 1999, if the tenancy in effect on or after January 1, 1999, was created between January 1, 1996, and December 31, 1998. (ii) Commencing on January 1, 1999, an owner ... may establish ... for all new tenancies if the previous tenancy was in effect on December 31, 1995. (iii) ... An owner ... may, until January 1, 1999, establish the initial rental rate for a dwelling or unit only where the tenant has voluntarily vacated, abandoned, or been evicted pursuant to paragraph (2) of Section 1161 ..."
   Not rent controlled: no extra condition. Controlled: before 1999 need vacated/abandoned/evicted; from 1999 need (i) or (ii). -/
def controlledCondition (c : Case) : Bool :=
  if c.rentControlledByOrdinanceJan1995 then
    if beforeJan1999 c then c.tenantVacatedAbandonedOrEvictedFor1161
    else
      (decide (19960101 ≤ dateKey c.currentTenancyCreated) && decide (dateKey c.currentTenancyCreated ≤ 19981231))
        || c.previousTenancyInEffectDec311995
  else true

/- P17: "(d) This section does not apply to any dwelling or unit that contains serious health, safety, fire, or building code violations, excluding those caused by disasters for which a citation has been issued ... and which has remained unabated for six months or longer preceding the vacancy." -/
def violationBar (c : Case) : Bool :=
  c.seriousCitedViolationNotDisaster && decide (6 ≤ c.violationUnabatedMonths)

/-- Whether the owner may establish the initial and all subsequent rental rates for the unit
under this section at the rent-setting date. Does NOT cover the rent amount, eviction rules,
or other sections. -/
/- P01: "(a) Notwithstanding any other provision of law, an owner of residential real property may establish the initial and all subsequent rental rates for a dwelling or unit about which any of the following is true:" (1), (2) or (3).
   P15: "(b) Subdivision (a) does not apply where the owner has otherwise agreed by contract with a public entity in consideration for a direct financial contribution or any other forms of assistance ..."
   P17: subdivision (d) bar above. -/
def ownerMayEstablishRates (c : Case) : Bool :=
  !c.contractWithPublicEntityForAssistance
  && !violationBar c
  && (meetsPara1 c || meetsPara2 c
      || (para3A c && !para3Excluded c && controlledCondition c))

/-- Whether, for a unit in subdivision (a)(3)(C) (rent controlled Jan 1, 1995), the initial rental
rate is capped until January 1, 1999 by the amount under Section 1954.53(c). Does NOT compute the cap. -/
/- P13: "(iii) The initial rental rate for a dwelling or unit as described in this paragraph in which the initial rental rate is controlled by an ordinance or charter provision in effect on January 1, 1995, may not, until January 1, 1999, exceed the amount calculated pursuant to subdivision (c) of Section 1954.53." -/
def initialRentCapApplies (c : Case) : Bool :=
  para3A c && !para3Excluded c && c.rentControlledByOrdinanceJan1995 && beforeJan1999 c

#guard ownerMayEstablishRates { certificateOfOccupancyDate := some (mkDate 1995 2 2) } = true
#guard ownerMayEstablishRates { certificateOfOccupancyDate := some (mkDate 1995 2 1) } = false
#guard ownerMayEstablishRates {} = false
#guard ownerMayEstablishRates { localNewConstructionExemptBy1995 := true } = true
#guard ownerMayEstablishRates { certificateOfOccupancyDate := some (mkDate 2000 1 1), contractWithPublicEntityForAssistance := true } = false
#guard ownerMayEstablishRates { certificateOfOccupancyDate := some (mkDate 2000 1 1), seriousCitedViolationNotDisaster := true, violationUnabatedMonths := 6 } = false
#guard ownerMayEstablishRates { certificateOfOccupancyDate := some (mkDate 2000 1 1), seriousCitedViolationNotDisaster := true, violationUnabatedMonths := 5 } = true
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true } = true
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, precedingTenancyTerminatedByOwnerNotice := true } = false
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, isCondominium := true, condoNotSoldSeparatelyToBonaFidePurchaser := true } = false
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, isCondominium := true, condoNotSoldSeparatelyToBonaFidePurchaser := true, subdividerOccupiedLastUnsoldCondoOneYear := true } = true
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1998 12 31 } = false
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1998 12 31, tenantVacatedAbandonedOrEvictedFor1161 := true } = true
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1999 1 1, currentTenancyCreated := mkDate 1996 1 1 } = true
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1999 1 1, currentTenancyCreated := mkDate 1995 12 31 } = false
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1999 1 1, currentTenancyCreated := mkDate 1999 1 1 } = false
#guard ownerMayEstablishRates { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1999 1 1, currentTenancyCreated := mkDate 1999 1 1, previousTenancyInEffectDec311995 := true } = true
#guard initialRentCapApplies { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1998 12 31 } = true
#guard initialRentCapApplies { separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1999 1 1 } = false
#guard initialRentCapApplies { separatelyAlienableOrSubdividedInterest := true, rentSettingDate := mkDate 1998 12 31 } = false
#guard initialRentCapApplies { rentControlledByOrdinanceJan1995 := true, rentSettingDate := mkDate 1998 12 31 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CO one day after Feb 1 1995 (P01 P02): certificate of occupancy issued after February 1, 1995
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 1995, month := 2, day := 2}} == true)

-- CO exactly Feb 1 1995 (P01 P02): not issued after Feb 1 1995 and no other ground applies
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 1995, month := 2, day := 1}} == false)

-- CO Jan 31 1995 (P01 P02): before the cutoff; no other ground
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 1995, month := 1, day := 31}} == false)

-- CO in 2003 (P01 P02): CO well after Feb 1 1995
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}} == true)

-- local new-construction exemption by 1995 (P01 P03): paragraph (2)
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, localNewConstructionExemptBy1995 := true} == true)

-- no ground at all (P01): none of paragraphs (1)-(3) is true
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}} == false)

-- new CO but public-entity assistance contract (P02 P15): subdivision (a) does not apply where owner contracted with a public entity for assistance
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}, contractWithPublicEntityForAssistance := true} == false)

-- cited violation unabated exactly 6 months (P02 P17): six months or longer: section does not apply
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}, seriousCitedViolationNotDisaster := true, violationUnabatedMonths := 6} == false)

-- cited violation unabated 5 months (P02 P17): under six months, exclusion not triggered
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}, seriousCitedViolationNotDisaster := true, violationUnabatedMonths := 5} == true)

-- cited violation unabated 7 months (P02 P17): over six months
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}, seriousCitedViolationNotDisaster := true, violationUnabatedMonths := 7} == false)

-- no qualifying violation, long months (P02 P17): exclusion requires serious cited non-disaster violation
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}, seriousCitedViolationNotDisaster := false, violationUnabatedMonths := 12} == true)

-- separately alienable unit, not rent controlled (P01 P04): paragraph (3)(A)
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, separatelyAlienableOrSubdividedInterest := true} == true)

-- separately alienable but owner-notice termination (P04 P05 P06): (3)(B)(i) excludes; no other ground
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, separatelyAlienableOrSubdividedInterest := true, precedingTenancyTerminatedByOwnerNotice := true} == false)

-- unsold condo (P04 P05 P07): (3)(B)(ii) excludes condo not sold separately
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, separatelyAlienableOrSubdividedInterest := true, isCondominium := true, condoNotSoldSeparatelyToBonaFidePurchaser := true} == false)

-- unsold condo occupied by subdivider one year (P04 P07 P09): P09 makes (3)(A) apply to that unsold condo
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, separatelyAlienableOrSubdividedInterest := true, isCondominium := true, condoNotSoldSeparatelyToBonaFidePurchaser := true, subdividerOccupiedLastUnsoldCondoOneYear := true} == true)

-- unsold condo with local new-construction exemption (P03 P07 P09): meets paragraph (2); also P09 restores (3)(A)
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, separatelyAlienableOrSubdividedInterest := true, isCondominium := true, condoNotSoldSeparatelyToBonaFidePurchaser := true, localNewConstructionExemptBy1995 := true} == true)

-- new CO despite owner-notice termination (P02 P05 P06): (3)(B) only limits paragraph (3); paragraph (1) still applies
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, certificateOfOccupancyDate := some {year := 2003, month := 5, day := 10}, precedingTenancyTerminatedByOwnerNotice := true} == true)

-- separately alienable plus assistance contract (P04 P15): subdivision (b) removes subdivision (a)
#guard (ownerMayEstablishRates {rentSettingDate := {year := 2005, month := 6, day := 1}, separatelyAlienableOrSubdividedInterest := true, contractWithPublicEntityForAssistance := true} == false)

-- cap applies mid-1998 (P10 P13): controlled unit, before January 1, 1999
#guard (initialRentCapApplies {rentSettingDate := {year := 1998, month := 6, day := 15}, separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, currentTenancyCreated := {year := 1998, month := 6, day := 15}, tenantVacatedAbandonedOrEvictedFor1161 := true} == true)

-- cap applies Dec 31 1998 (P10 P13): last day before January 1, 1999
#guard (initialRentCapApplies {rentSettingDate := {year := 1998, month := 12, day := 31}, separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, currentTenancyCreated := {year := 1998, month := 12, day := 31}, tenantVacatedAbandonedOrEvictedFor1161 := true} == true)

-- cap gone Jan 2 1999 (P10 P13): cap only until January 1, 1999
#guard (initialRentCapApplies {rentSettingDate := {year := 1999, month := 1, day := 2}, separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := true, currentTenancyCreated := {year := 1999, month := 1, day := 2}, tenantVacatedAbandonedOrEvictedFor1161 := true} == false)

-- no cap for uncontrolled unit (P10 P13): cap is only for units whose initial rent was controlled by an ordinance in effect Jan 1 1995
#guard (initialRentCapApplies {rentSettingDate := {year := 1998, month := 6, day := 15}, separatelyAlienableOrSubdividedInterest := true, rentControlledByOrdinanceJan1995 := false, currentTenancyCreated := {year := 1998, month := 6, day := 15}, tenantVacatedAbandonedOrEvictedFor1161 := true} == false)

end CaliforniaLaw.CIV.S1954_52

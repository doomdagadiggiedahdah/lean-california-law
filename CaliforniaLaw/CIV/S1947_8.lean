/-!
# Civil Code § 1947.8

Status: **passed**

## The law

Stats. 2021, Ch. 615, Sec. 51 (AB 474, 2021-22 session). In force from 2023-01-01.

**P01** (a) If an ordinance or charter controls or establishes a system of controls on the price at which residential rental units may be offered for rent or lease and requires the registration of rents, the ordinance or charter, or any regulation adopted pursuant thereto, shall provide for the establishment and certification of permissible rent levels for the registered rental units, and any changes thereafter to those rent levels, by the local agency as provided in this section.

**P02** (b) If the ordinance, charter, or regulation is in effect on January 1, 1987, the ordinance, charter, or regulation shall provide for the establishment and certification of permissible rent levels on or before January
1, 1988, including completion of all appeals and administrative proceedings connected therewith.

**P03** After July 1, 1990, no local agency may maintain any action to recover excess rent against any property owner who has registered the unit with the local agency within the time limits set forth in this section if the initial certification of permissible rent levels affecting that particular property has not been completed, unless the delay is willfully and intentionally caused by the property owner or is a result of court proceedings or further administrative proceedings ordered by a court.

**P04** If the ordinance, charter, or regulation is adopted on or after January 1, 1987, the ordinance, charter, or regulation shall provide for the establishment and certification of permissible rent levels within one year after it is adopted, including completion of all appeals and administrative proceedings connected therewith.

**P05** Upon the request of the landlord or the tenant, the local agency shall provide the landlord and the tenant with a certificate or other documentation reflecting the permissible rent levels of the rental unit.

**P06** A landlord may request a certificate of permissible rent levels for rental units that have a base rent established, but are vacant and not exempt from registration under this section.

**P07** The landlord or the tenant may appeal the determination of the permissible rent levels reflected in the certificate.

**P08** The permissible rent levels reflected in the certificate or other documentation shall, in the absence of intentional misrepresentation or fraud, be binding and conclusive upon the local agency unless the determination of the permissible rent levels is being appealed.

**P09** (c) After the establishment and certification of permissible rent levels
under subdivision (b), the local agency shall, upon the request of the landlord or the tenant, provide the landlord and the tenant with a certificate of the permissible rent levels of the rental unit.

**P10** The certificate shall be issued within five business days from the date of request by the landlord or the tenant.

**P11** The permissible rent levels reflected in the certificate shall, in the absence of intentional misrepresentation or fraud, be binding and conclusive upon the local agency unless the determination of the permissible rent levels is being appealed.

**P12** The landlord or the tenant may appeal the determination of the permissible rent levels reflected in the certificate.

**P13** Any appeal of a determination of permissible rent levels as reflected in the certificate, other than an appeal made pursuant to subdivision (b), shall be filed with the local agency within 15 days from issuance of the certificate.

**P14** The local agency
shall notify, in writing, the landlord and the tenant of its decision within 60 days following the filing of the appeal.

**P15** (d) The local agency may charge the person to whom a certificate is issued a fee in the amount necessary to cover the reasonable costs incurred by the local agency in issuing the certificate.

**P16** (e) The absence of a certification of permissible rent levels shall not impair, restrict, abridge, or otherwise interfere with either of the following:

**P17** (1) A judicial or administrative hearing.

**P18** (2) Any matter in connection with a conveyance of an interest in property.

**P19** (f) The
record of permissible rent levels is a public record for purposes of the California Public Records Act (Division 10 (commencing with Section 7920.000) of Title 1 of the Government Code).

**P20** (g) Any notice specifying the rents applicable to residential rental units that is given by an owner to a public entity or tenant in order to comply with Chapter 12.75 (commencing with Section 7060) of Division 7 of Title 1 of the Government Code shall not be considered a registration of rents for purposes of this section.

**P21** (h) “Local agency,” as used in this section, means the public entity responsible for the implementation of the ordinance, charter, or regulation.

**P22** (i) Nothing in this section shall be construed:

**P23** (1) To grant to any public entity any power that it does not possess independent of this section to control or establish a system of control on the price at which accommodations may be offered for rent or lease, or to diminish any power of this type that the public entity may possess, except as specifically provided in this section.

**P24** (2) On and after January 1, 2016, to apply to tenancies commencing on or after January 1, 1999, for which the owner of residential property may establish the initial rent under Chapter 2.7 (commencing with Section 1954.50).

**P25** However, for a tenancy that commenced on or after January 1, 1999, if a property owner has provided the local agency with the tenancy’s initial rent in compliance with that agency’s registration requirements in a writing
signed under penalty of perjury, there shall be a rebuttable presumption that the statement of the initial rent is correct.
-/

/-!
## Choices made where the text is open

- The bar on excess-rent actions after July 1, 1990 sits in the paragraph for ordinances in effect on January 1, 1987. Does it apply only to those, or to ordinances adopted later too? The rule does not limit it, because the header description does not.
- "After July 1, 1990": the rule requires the action date to be strictly later than that day.
- One year after adoption: for an adoption date of February 29 the rule just adds one to the year, which gives an invalid date in non-leap years. A person should decide the rule for that date.
- (i)(2): the rule treats the section as not applying when the tenancy is under Chapter 2.7 and the as-of date is on or after January 1, 2016. It applies this to all four functions. Should it also apply to certificates already issued before 2016?
- Header gap: no fact for the unit being exempt from registration, for the agency's 60-day decision period, or for the 5-business-day issue time. Those pieces are not modelled.
- Is the certificate binding only on the local agency (as the text says) and not on the landlord or tenant? The rule follows the text.
- What appealTimely returns for an appeal made under subdivision (b): the 15-day limit does not apply to it, so "timely" vs false is not set by the words.
- Ordinance both in effect on Jan 1 1987 and adopted on Jan 1 1987: P02 and P04 both apply with different deadlines.
- Ordinance adopted before Jan 1 1987 but not in effect on that date: neither P02 nor P04 literally applies.
- Adoption on February 29: what date is "one year after".
- Whether certificationDeadline or certificateBindingOnAgency is none/false for a Chapter 2.7 tenancy on or after Jan 1 2016 (P24 excludes tenancies, while the deadline concerns the ordinance).
- Whether the bar applies when controlsPriceAndRequiresRegistration is false but the owner is said to have registered.
-/

/-!
## Points a checker marked as unclear or missing

- appealTimely returns false for an appeal under subdivision (b). The 15-day limit just does not govern such appeals, so false here means 'not this rule', not 'late'.
- The (i)(2) Costa-Hawkins carve-out is tested against asOfDate rather than actionDate.
- P13 - appealTimely returns false for an appeal under subdivision (b); the 15-day limit does not apply to such appeals, but the function is scoped by its doc to non-(b) appeals, so this is a definitional choice rather than a misstatement.
- P02/P04 overlap for an ordinance adopted on 1987-01-01 and in effect that day; both rules yield 1988-01-01, so no difference.
- an ordinance adopted before 1987-01-01 but not in effect on that date fits neither P02 nor P04; code returns none, which the text supports.
-/

namespace CaliforniaLaw.CIV.S1947_8

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a local rent control system and one rental unit. -/
structure Case where
  /-- An ordinance or charter controls rental prices of residential units AND requires registration of rents. (P01) -/
  controlsPriceAndRequiresRegistration : Bool := true
  /-- Date the ordinance, charter, or regulation was adopted. (P02, P04) -/
  adoptionDate : Date := {}
  /-- It was in effect on January 1, 1987 (so subdivision (b) first rule applies). (P02) -/
  inEffectJan1987 : Bool := false
  /-- The owner registered the unit with the local agency within the time limits of this section. A notice given only to comply with Gov. Code Chapter 12.75 does not count as registration. (P03, P20) -/
  ownerRegisteredUnitInTime : Bool := false
  /-- Initial certification of permissible rent levels for the property has been completed. (P03) -/
  initialCertificationCompleted : Bool := false
  /-- The delay was willfully and intentionally caused by the owner. (P03) -/
  delayWillfullyCausedByOwner : Bool := false
  /-- The delay resulted from court proceedings or further administrative proceedings ordered by a court. (P03) -/
  delayFromCourtOrdered : Bool := false
  /-- Date the local agency's action to recover excess rent would be maintained. (P03) -/
  actionDate : Date := {}
  /-- The tenancy began on or after January 1, 1999 and the owner may set initial rent under Chapter 2.7 (Section 1954.50). (P24) -/
  tenancyUnderChapter2_7 : Bool := false
  /-- Date of the question being asked (relevant to the January 1, 2016 rule). (P24) -/
  asOfDate : Date := {}
  /-- A certificate of permissible rent levels exists. (P08, P11) -/
  certificateIssued : Bool := false
  /-- The agency's determination of the rent levels is currently being appealed. (P08, P11) -/
  determinationBeingAppealed : Bool := false
  /-- There was intentional misrepresentation or fraud. (P08, P11) -/
  intentionalMisrepresentationOrFraud : Bool := false
  /-- The appeal is one made under subdivision (b) (the initial certification). (P13) -/
  appealIsUnderSubdivisionB : Bool := false
  /-- Days from issuance of the certificate to filing of the appeal. (P13) -/
  daysFromIssuanceToAppealFiling : Nat := 0
  deriving DecidableEq, Repr

/-- a is strictly before b. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year
      && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- 1990-07-01. -/
def jul1990 : Date := { year := 1990, month := 7, day := 1 }

/-- 2016-01-01. -/
def jan2016 : Date := { year := 2016, month := 1, day := 1 }

/- "(a) If an ordinance or charter controls or establishes a system of controls on the price at which residential rental units may be offered for rent or lease and requires the registration of rents, ..." "(i) Nothing in this section shall be construed: ... (2) On and after January 1, 2016, to apply to tenancies commencing on or after January 1, 1999, for which the owner of residential property may establish the initial rent under Chapter 2.7" -/
def sectionApplies1947 (c : Case) : Bool :=
  c.controlsPriceAndRequiresRegistration
  && !(!dateLt c.asOfDate jan2016 && c.tenancyUnderChapter2_7)

/-- True if the section bars the local agency from maintaining an action to recover excess rent (after July 1, 1990, initial certification incomplete, owner registered in time, no owner-willful or court-caused delay, and the section applies). Does NOT cover other defenses. -/
/- "After July 1, 1990, no local agency may maintain any action to recover excess rent against any property owner who has registered the unit with the local agency within the time limits set forth in this section if the initial certification of permissible rent levels affecting that particular property has not been completed, unless the delay is willfully and intentionally caused by the property owner or is a result of court proceedings or further administrative proceedings ordered by a court." -/
def agencyBarredFromExcessRentAction (c : Case) : Bool :=
  sectionApplies1947 c && dateLt jul1990 c.actionDate
  && c.ownerRegisteredUnitInTime && !c.initialCertificationCompleted
  && !c.delayWillfullyCausedByOwner && !c.delayFromCourtOrdered

/-- True if the certificate's rent levels are binding and conclusive on the local agency. Does NOT cover the tenant or landlord. -/
/- "The permissible rent levels reflected in the certificate or other documentation shall, in the absence of intentional misrepresentation or fraud, be binding and conclusive upon the local agency unless the determination of the permissible rent levels is being appealed." -/
def certificateBindingOnAgency (c : Case) : Bool :=
  sectionApplies1947 c && c.certificateIssued
  && !c.determinationBeingAppealed && !c.intentionalMisrepresentationOrFraud

/-- The date by which initial certification of permissible rent levels must be established, including appeals: Jan 1, 1988 if in effect on Jan 1, 1987; one year after adoption otherwise. None if the section does not apply. -/
/- "If the ordinance, charter, or regulation is in effect on January 1, 1987, ... on or before January 1, 1988 ... If ... adopted on or after January 1, 1987, ... within one year after it is adopted, including completion of all appeals and administrative proceedings" -/
def certificationDeadline (c : Case) : Option Date :=
  if !sectionApplies1947 c then none
  else if c.inEffectJan1987 then some { year := 1988, month := 1, day := 1 }
  else if dateLt c.adoptionDate { year := 1987, month := 1, day := 1 } then none
  else some { year := c.adoptionDate.year + 1, month := c.adoptionDate.month, day := c.adoptionDate.day }

/-- True if a non-subdivision-(b) appeal of a certificate was filed within the 15-day limit. Does NOT cover the agency's 60-day decision period. -/
/- "Any appeal of a determination of permissible rent levels as reflected in the certificate, other than an appeal made pursuant to subdivision (b), shall be filed with the local agency within 15 days from issuance of the certificate." -/
def appealTimely (c : Case) : Bool :=
  sectionApplies1947 c && !c.appealIsUnderSubdivisionB
  && decide (c.daysFromIssuanceToAppealFiling ≤ 15)

#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1990, month := 7, day := 2 } } == true
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1990, month := 7, day := 1 } } == false
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1991, month := 1, day := 1 }, initialCertificationCompleted := true } == false
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := false, actionDate := { year := 1991, month := 1, day := 1 } } == false
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1991, month := 1, day := 1 }, delayWillfullyCausedByOwner := true } == false
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1991, month := 1, day := 1 }, delayFromCourtOrdered := true } == false
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1991, month := 1, day := 1 }, tenancyUnderChapter2_7 := true, asOfDate := { year := 2016, month := 1, day := 1 } } == false
#guard agencyBarredFromExcessRentAction { ownerRegisteredUnitInTime := true, actionDate := { year := 1991, month := 1, day := 1 }, tenancyUnderChapter2_7 := true, asOfDate := { year := 2015, month := 12, day := 31 } } == true
#guard certificateBindingOnAgency { certificateIssued := true } == true
#guard certificateBindingOnAgency { certificateIssued := true, determinationBeingAppealed := true } == false
#guard certificateBindingOnAgency { certificateIssued := true, intentionalMisrepresentationOrFraud := true } == false
#guard certificateBindingOnAgency { certificateIssued := false } == false
#guard certificationDeadline { inEffectJan1987 := true } == some ({ year := 1988, month := 1, day := 1 } : Date)
#guard certificationDeadline { adoptionDate := { year := 1989, month := 3, day := 5 } } == some ({ year := 1990, month := 3, day := 5 } : Date)
#guard certificationDeadline { controlsPriceAndRequiresRegistration := false } == (none : Option Date)
#guard certificationDeadline { adoptionDate := { year := 1985, month := 6, day := 1 } } == (none : Option Date)
#guard certificationDeadline { adoptionDate := { year := 1987, month := 1, day := 1 } } == some ({ year := 1988, month := 1, day := 1 } : Date)
#guard appealTimely { daysFromIssuanceToAppealFiling := 0 } == true
#guard appealTimely { daysFromIssuanceToAppealFiling := 14 } == true
#guard appealTimely { daysFromIssuanceToAppealFiling := 15 } == true
#guard appealTimely { daysFromIssuanceToAppealFiling := 16 } == false
#guard appealTimely { daysFromIssuanceToAppealFiling := 5, appealIsUnderSubdivisionB := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- barred: basic (P03): after July 1 1990, registered, certification incomplete, no excuse
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2000, month := 1, day := 1}, ownerRegisteredUnitInTime := true} == true)

-- action on July 1 1990 (P03): bar applies only after July 1 1990
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 1990, month := 7, day := 1}, ownerRegisteredUnitInTime := true} == false)

-- action on July 2 1990 (P03): first day after July 1 1990
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 1990, month := 7, day := 2}, ownerRegisteredUnitInTime := true} == true)

-- action on June 30 1990 (P03): before July 1 1990
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 1990, month := 6, day := 30}, ownerRegisteredUnitInTime := true} == false)

-- certification completed (P03): bar only while certification incomplete
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2000, month := 1, day := 1}, ownerRegisteredUnitInTime := true, initialCertificationCompleted := true} == false)

-- owner did not register (P03): bar protects only owners who registered in time
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2000, month := 1, day := 1}, ownerRegisteredUnitInTime := false} == false)

-- owner willfully delayed (P03): exception for owner-caused delay
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2000, month := 1, day := 1}, ownerRegisteredUnitInTime := true, delayWillfullyCausedByOwner := true} == false)

-- court-caused delay (P03): exception for court proceedings
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2000, month := 1, day := 1}, ownerRegisteredUnitInTime := true, delayFromCourtOrdered := true} == false)

-- Chapter 2.7 tenancy on Jan 1 2016 (P03 P24): on and after Jan 1 2016 section does not apply to such tenancies
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2016, month := 1, day := 1}, ownerRegisteredUnitInTime := true, tenancyUnderChapter2_7 := true, asOfDate := {year := 2016, month := 1, day := 1}} == false)

-- Chapter 2.7 tenancy on Dec 31 2015 (P03 P24): before 2016 the exclusion does not yet apply
#guard (agencyBarredFromExcessRentAction {actionDate := {year := 2015, month := 12, day := 31}, ownerRegisteredUnitInTime := true, tenancyUnderChapter2_7 := true, asOfDate := {year := 2015, month := 12, day := 31}} == true)

-- certificate binding (P08 P11): no fraud and no appeal
#guard (certificateBindingOnAgency {certificateIssued := true} == true)

-- no certificate (P08 P11): nothing to be binding
#guard (certificateBindingOnAgency {certificateIssued := false} == false)

-- certificate with fraud (P08 P11): binding only absent fraud
#guard (certificateBindingOnAgency {certificateIssued := true, intentionalMisrepresentationOrFraud := true} == false)

-- certificate under appeal (P08 P11): not binding while appealed
#guard (certificateBindingOnAgency {certificateIssued := true, determinationBeingAppealed := true} == false)

-- deadline for 1987 ordinance (P02): on or before January 1 1988
#guard (certificationDeadline {inEffectJan1987 := true} == some ({year := 1988, month := 1, day := 1} : Date))

-- deadline for later ordinance (P04): one year after adoption
#guard (certificationDeadline {adoptionDate := {year := 1990, month := 3, day := 15}} == some ({year := 1991, month := 3, day := 15} : Date))

-- deadline adopted Jan 2 1987 (P04): adopted after Jan 1 1987, one year later
#guard (certificationDeadline {adoptionDate := {year := 1987, month := 1, day := 2}} == some ({year := 1988, month := 1, day := 2} : Date))

-- no price control: no deadline (P01 P02): section applies only to controls requiring rent registration
#guard (certificationDeadline {controlsPriceAndRequiresRegistration := false, inEffectJan1987 := true} == (none : Option Date))

-- appeal on day 15 (P13): An appeal filed 15 days after issuance is filed within 15 days; the limit includes the 15th day. The appeal is not under subdivision (b) (default false), so the 15-day rule applies, and a day count from issuance assumes a certificate was issued even though the certificateIssued flag defaults to false.
#guard (appealTimely {daysFromIssuanceToAppealFiling := 15} == true)

-- appeal on day 16 (P13): beyond 15 days
#guard (appealTimely {daysFromIssuanceToAppealFiling := 16} == false)

-- appeal on day 14 (P13): Day 14 is plainly inside the 15-day period. This is a non-subdivision-(b) appeal, and the day count from issuance assumes a certificate was issued.
#guard (appealTimely {daysFromIssuanceToAppealFiling := 14} == true)

-- appeal same day (P13): An appeal filed on the day the certificate is issued is within 15 days of issuance. Nothing in the section sets a minimum waiting period before an appeal can be filed.
#guard (appealTimely {daysFromIssuanceToAppealFiling := 0} == true)

-- audit 1 case 0 (whole section): The ordinance was adopted in 1985, so the after-adoption rule does not apply, and the facts say it was not in effect on January 1, 1987, so the 1988 deadline does not apply either. Neither deadline rule in subdivision (b) covers this case, so the section gives no deadline.
#guard (certificationDeadline { adoptionDate := { year := 1985, month := 6, day := 1 } } == none)

end CaliforniaLaw.CIV.S1947_8

/-!
# Code of Civil Procedure § 1162

Status: **passed**

## The law

Stats. 2010, Ch. 144, Sec. 1 (AB 1263, 2009-10 session). In force from 2011-01-01.

**P01** (a) Except as provided in subdivision (b), the notices required by Sections 1161 and 1161a may be served by any of the following methods:

**P02** (1) By delivering a copy to the tenant personally.

**P03** (2) If he or she is absent from his or her place of residence, and from his or her usual place of business, by leaving a copy with some person of
suitable age and discretion at either place, and sending a copy through the mail addressed to the tenant at his or her place of residence.

**P04** (3) If such place of residence and business cannot be ascertained, or a person of suitable age or discretion there can not be found, then by affixing a copy in a conspicuous place on the property, and also delivering a copy to a person there residing, if such person can be found; and also sending a copy through the mail addressed to the tenant at the place where the property is situated.

**P05** Service upon a subtenant may be made in the same manner.

**P06** (b) The notices required by Section 1161 may be served upon a commercial tenant by any of the following methods:

**P07** (1) By delivering a copy to the tenant personally.

**P08** (2) If he or
she is absent from the commercial rental property, by leaving a copy with some person of suitable age and discretion at the property, and sending a copy through the mail addressed to the tenant at the address where the property is situated.

**P09** (3) If, at the time of attempted service, a person of suitable age or discretion is not found at the rental property through the exercise of reasonable diligence, then by affixing a copy in a conspicuous place on the property, and also sending a copy through the mail addressed to the tenant at the address where the property is situated.

**P10** Service upon a subtenant may be made in the same manner.

**P11** (c) For purposes of subdivision (b), “commercial tenant” means a person or entity that hires any real property in this state that is not a dwelling unit, as defined in subdivision (c) of Section 1940 of the Civil Code, or a mobilehome, as defined in
Section 798.3 of the Civil Code.
-/

/-!
## Choices made where the text is open

- P04: "a person of suitable age or discretion" (or) in (a)(3) versus "suitable age and discretion" in (a)(2) - worded differently; read the same, with no separate fact for it.
- P04: "also delivering a copy to a person there residing, if such person can be found" is read as required only when such a person can be found.
- P04: the header has no field saying whether a copy is first affixed only after attempting delivery; order of steps is not modelled.
- P03: "at either place" and "place of residence" mail address for non-commercial is supplied via the single mailedToRequiredAddress field.
- P09: "through the exercise of reasonable diligence" is supplied as one yes/no fact (suitablePersonNotFound).
- P01/P06: a commercial tenant served with a Section 1161a notice uses the subdivision (a) methods (subdivision (b) names only Section 1161).
- P03/P08: the header's tenantAbsent is not checked against the other facts; no separate rule for a person left present.
- Commercial post-and-mail (P09) where only one of mailedToRequiredAddress / mailedToPropertyAddress is set: the header assigns the property-address mailing to different flags for (a) and (b).
-/

/-!
## Points a checker marked as unclear or missing

- for a commercial 1161 notice the code makes the (a) methods unavailable, reading 'Except as provided in subdivision (b)' as exclusive. (b) says 'may be served', so an argument exists that (a) remains open. Both readings are fair.
- (b)(3) requires a 'reasonable diligence' search 'at the time of attempted service'. This is folded into suitablePersonNotFound, which is shared with (a)(3).
- mailedToRequiredAddress means different addresses in (a)(2) and (b). One fact cannot record mailing to both addresses separately, but within each branch it is used consistently.
-/

namespace CaliforniaLaw.CCP.S1162

/-- Which notice is being served. -/
inductive Notice where
  /-- Notice required by Section 1161. -/
  | s1161
  /-- Notice required by Section 1161a. -/
  | s1161a
  deriving DecidableEq, Repr

/-- Kind of property hired (P11). -/
inductive Property where
  /-- A dwelling unit as defined in Civil Code 1940(c). -/
  | dwellingUnit
  /-- A mobilehome as defined in Civil Code 798.3. -/
  | mobilehome
  /-- Any other real property in the state (the tenant is then a commercial tenant). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about how a notice was served (CCP 1162). -/
structure Case where
  /-- P01, P06: which notice is served. -/
  notice : Notice := Notice.s1161
  /-- P11: kind of property hired. -/
  property : Property := Property.dwellingUnit
  /-- P05, P10: service is on a subtenant (same methods apply; no effect on answer). -/
  servedOnSubtenant : Bool := false
  /-- P02, P07: a copy was delivered to the tenant personally. -/
  deliveredPersonally : Bool := false
  /-- P03, P08: tenant is absent from residence and usual place of business (non-commercial) / from the commercial property (commercial). -/
  tenantAbsent : Bool := false
  /-- P03, P08: a copy was left with a person of suitable age and discretion at the residence or business (non-commercial) / at the property (commercial). -/
  leftWithSuitablePerson : Bool := false
  /-- P03: a copy was mailed to the tenant at the residence (non-commercial); P08, P09: mailed to the tenant at the address of the rental property (commercial). -/
  mailedToRequiredAddress : Bool := false
  /-- P04: residence and business cannot be ascertained. -/
  residenceAndBusinessUnascertainable : Bool := false
  /-- P04: a person of suitable age or discretion could not be found there (non-commercial); P09: not found at the property through reasonable diligence (commercial). -/
  suitablePersonNotFound : Bool := false
  /-- P04, P09: a copy was affixed in a conspicuous place on the property. -/
  affixedOnProperty : Bool := false
  /-- P04: a person residing there can be found. -/
  residentFound : Bool := false
  /-- P04: a copy was delivered to a person residing there. -/
  deliveredToResident : Bool := false
  /-- P04: a copy was mailed to the tenant at the address where the property is situated. -/
  mailedToPropertyAddress : Bool := false
  deriving DecidableEq, Repr

/-- Whether the service done is a valid method under this section (P01-P11). Commercial tenant methods (P06-P10) apply only to Section 1161 notices on a commercial tenant; otherwise subdivision (a) methods apply.
It does NOT cover notice contents, timing, or any other validity of the notice. -/
/- (a)(1) "By delivering a copy to the tenant personally."
   (a)(2) "If he or she is absent from his or her place of residence, and from his or her usual place of business, by leaving a copy with some person of suitable age and discretion at either place, and sending a copy through the mail addressed to the tenant at his or her place of residence."
   (a)(3) "If such place of residence and business cannot be ascertained, or a person of suitable age or discretion there can not be found, then by affixing a copy in a conspicuous place on the property, and also delivering a copy to a person there residing, if such person can be found; and also sending a copy through the mail addressed to the tenant at the place where the property is situated."
   (b) commercial tenant, Section 1161 only: (1) personally; (2) absent from the property, copy left with suitable person at the property and mailed; (3) suitable person not found through reasonable diligence, then affixed and mailed.
   (c) "commercial tenant" = hires real property that is not a dwelling unit or a mobilehome.
   Choice: in (a)(3) the delivery to a resident is required only if a resident can be found. -/
def serviceValid (c : Case) : Bool :=
  let commercial : Bool :=
    (match c.notice with
     | Notice.s1161 => (match c.property with
                        | Property.other => true
                        | _ => false)
     | Notice.s1161a => false)
  if commercial then
    c.deliveredPersonally
      || (c.tenantAbsent && c.leftWithSuitablePerson && c.mailedToRequiredAddress)
      || (c.suitablePersonNotFound && c.affixedOnProperty && c.mailedToRequiredAddress)
  else
    c.deliveredPersonally
      || (c.tenantAbsent && c.leftWithSuitablePerson && c.mailedToRequiredAddress)
      || ((c.residenceAndBusinessUnascertainable || c.suitablePersonNotFound)
          && c.affixedOnProperty
          && (!c.residentFound || c.deliveredToResident)
          && c.mailedToPropertyAddress)

#guard serviceValid { deliveredPersonally := true } == true
#guard serviceValid {} == false
#guard serviceValid { tenantAbsent := true, leftWithSuitablePerson := true, mailedToRequiredAddress := true } == true
#guard serviceValid { tenantAbsent := true, leftWithSuitablePerson := true } == false
#guard serviceValid { residenceAndBusinessUnascertainable := true, affixedOnProperty := true, mailedToPropertyAddress := true } == true
#guard serviceValid { residenceAndBusinessUnascertainable := true, affixedOnProperty := true, mailedToPropertyAddress := true, residentFound := true } == false
#guard serviceValid { residenceAndBusinessUnascertainable := true, affixedOnProperty := true, mailedToPropertyAddress := true, residentFound := true, deliveredToResident := true } == true
#guard serviceValid { property := Property.other, suitablePersonNotFound := true, affixedOnProperty := true, mailedToRequiredAddress := true } == true
#guard serviceValid { property := Property.other, suitablePersonNotFound := true, affixedOnProperty := true, mailedToPropertyAddress := true } == false
#guard serviceValid { property := Property.other, notice := Notice.s1161a, suitablePersonNotFound := true, affixedOnProperty := true, mailedToRequiredAddress := true } == false
#guard serviceValid { property := Property.mobilehome, suitablePersonNotFound := true, affixedOnProperty := true, mailedToRequiredAddress := true } == false
#guard serviceValid { property := Property.other, residenceAndBusinessUnascertainable := true, affixedOnProperty := true, mailedToPropertyAddress := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal delivery residential (P01 P02): (a)(1)
#guard (serviceValid {deliveredPersonally := true} == true)

-- nothing done (P01): no method used
#guard (serviceValid {} == false)

-- personal delivery to subtenant (P02 P05): same manner for subtenant
#guard (serviceValid {servedOnSubtenant := true, deliveredPersonally := true} == true)

-- substituted service residential (P03): (a)(2) absent, left, mailed
#guard (serviceValid {tenantAbsent := true, leftWithSuitablePerson := true, mailedToRequiredAddress := true} == true)

-- substituted without mailing (P03): (a)(2) requires mailing
#guard (serviceValid {tenantAbsent := true, leftWithSuitablePerson := true} == false)

-- substituted while tenant not absent (P03): (a)(2) requires absence
#guard (serviceValid {tenantAbsent := false, leftWithSuitablePerson := true, mailedToRequiredAddress := true} == false)

-- post and mail, no resident found (P04): (a)(3); resident delivery only if found
#guard (serviceValid {suitablePersonNotFound := true, affixedOnProperty := true, residentFound := false, mailedToPropertyAddress := true} == true)

-- post and mail, unascertainable (P04): (a)(3) with resident delivery
#guard (serviceValid {residenceAndBusinessUnascertainable := true, affixedOnProperty := true, residentFound := true, deliveredToResident := true, mailedToPropertyAddress := true} == true)

-- post and mail, resident found but not given copy (P04): (a)(3) requires delivery to resident if found
#guard (serviceValid {suitablePersonNotFound := true, affixedOnProperty := true, residentFound := true, deliveredToResident := false, mailedToPropertyAddress := true} == false)

-- post and mail without trigger (P04): (a)(3) needs unascertainable place or no suitable person
#guard (serviceValid {affixedOnProperty := true, mailedToPropertyAddress := true} == false)

-- post without mailing (P04): (a)(3) requires mailing
#guard (serviceValid {suitablePersonNotFound := true, affixedOnProperty := true} == false)

-- commercial personal delivery (P06 P07 P11): (b)(1)
#guard (serviceValid {notice := Notice.s1161, property := Property.other, deliveredPersonally := true} == true)

-- commercial substituted service (P08 P11): (b)(2)
#guard (serviceValid {notice := Notice.s1161, property := Property.other, tenantAbsent := true, leftWithSuitablePerson := true, mailedToRequiredAddress := true} == true)

-- commercial substituted not absent (P08): (b)(2) requires absence
#guard (serviceValid {notice := Notice.s1161, property := Property.other, tenantAbsent := false, leftWithSuitablePerson := true, mailedToRequiredAddress := true} == false)

-- commercial post and mail ignores resident (P09 P11): (b)(3) has no resident-delivery requirement
#guard (serviceValid {notice := Notice.s1161, property := Property.other, suitablePersonNotFound := true, affixedOnProperty := true, residentFound := true, deliveredToResident := false, mailedToRequiredAddress := true, mailedToPropertyAddress := true} == true)

-- 1161a on non-dwelling uses (a) (P01 P04 P06): (b) only for 1161 notices; (a)(3) needs resident delivery
#guard (serviceValid {notice := Notice.s1161a, property := Property.other, suitablePersonNotFound := true, affixedOnProperty := true, residentFound := true, deliveredToResident := false, mailedToRequiredAddress := true, mailedToPropertyAddress := true} == false)

-- dwelling unit uses (a) (P04 P11): dwelling unit tenant is not commercial
#guard (serviceValid {notice := Notice.s1161, property := Property.dwellingUnit, suitablePersonNotFound := true, affixedOnProperty := true, residentFound := true, deliveredToResident := false, mailedToRequiredAddress := true, mailedToPropertyAddress := true} == false)

-- mobilehome uses (a) (P04 P11): mobilehome tenant is not commercial
#guard (serviceValid {notice := Notice.s1161, property := Property.mobilehome, suitablePersonNotFound := true, affixedOnProperty := true, residentFound := true, deliveredToResident := false, mailedToRequiredAddress := true, mailedToPropertyAddress := true} == false)

-- commercial post without diligence failure (P09): (b)(3) needs no suitable person found
#guard (serviceValid {notice := Notice.s1161, property := Property.other, affixedOnProperty := true, mailedToRequiredAddress := true, mailedToPropertyAddress := true} == false)

-- commercial post without mail (P09): (b)(3) requires mailing
#guard (serviceValid {notice := Notice.s1161, property := Property.other, suitablePersonNotFound := true, affixedOnProperty := true} == false)

end CaliforniaLaw.CCP.S1162

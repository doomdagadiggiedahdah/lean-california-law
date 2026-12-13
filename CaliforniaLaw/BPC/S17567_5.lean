/-!
# Business and Professions Code § 17567.5

Status: **passed**

## The law

Stats. 1967, Ch. 741. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** The governing body of any city, county, or city and county may, pursuant to reasonable exercise of the police power, enact ordinances imposing regulations equal to or greater than those imposed by this article.
-/

/-!
## Choices made where the text is open

- Whether an ordinance is a "reasonable exercise of the police power" is for a court; I took it as a given yes/no fact.
- A false result only means this section gives no authority; other law might still allow the ordinance.
- "Equal to or greater than" is a comparison of the ordinance with this article; the header gives one yes/no for it and I did not check how regulations are compared.
-/

namespace CaliforniaLaw.BPC.S17567_5

/-- Kind of local governing body (P01). -/
inductive Body where
  /-- Governing body of a city. -/
  | city
  /-- Governing body of a county. -/
  | county
  /-- Governing body of a city and county. -/
  | cityAndCounty
  /-- Any other body (special district, etc.). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed local ordinance (P01). -/
structure Case where
  /-- Kind of body enacting the ordinance (P01). -/
  body : Body := Body.city
  /-- The ordinance imposes regulations equal to or greater than those of this article (P01). -/
  equalOrGreater : Bool := true
  /-- Enacting it is a reasonable exercise of the police power (P01); a court question, one yes/no. -/
  reasonablePolicePower : Bool := true
  deriving DecidableEq, Repr

/-- True if the body may enact the ordinance under this section (P01). Does NOT cover whether other law permits or forbids it. -/
/- P01: "The governing body of any city, county, or city and county may, pursuant to reasonable exercise of the
   police power, enact ordinances imposing regulations equal to or greater than those imposed by this article."
   All three conditions must hold. "Reasonable exercise" is a court question, taken from the header field. -/
def mayEnactOrdinance (c : Case) : Bool :=
  (match c.body with
   | Body.city => true
   | Body.county => true
   | Body.cityAndCounty => true
   | Body.other => false)
  && c.equalOrGreater && c.reasonablePolicePower

#guard mayEnactOrdinance {} = true
#guard mayEnactOrdinance { body := Body.county } = true
#guard mayEnactOrdinance { body := Body.cityAndCounty } = true
#guard mayEnactOrdinance { body := Body.other } = false
#guard mayEnactOrdinance { equalOrGreater := false } = false
#guard mayEnactOrdinance { reasonablePolicePower := false } = false
#guard mayEnactOrdinance { body := Body.other, equalOrGreater := false, reasonablePolicePower := false } = false
#guard mayEnactOrdinance { body := Body.county, equalOrGreater := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- city all yes (P01): city may enact
#guard (mayEnactOrdinance {body := Body.city, equalOrGreater := true, reasonablePolicePower := true} == true)

-- county all yes (P01): county may enact
#guard (mayEnactOrdinance {body := Body.county, equalOrGreater := true, reasonablePolicePower := true} == true)

-- city and county all yes (P01): city and county may enact
#guard (mayEnactOrdinance {body := Body.cityAndCounty, equalOrGreater := true, reasonablePolicePower := true} == true)

-- other body (P01): only city, county, city and county
#guard (mayEnactOrdinance {body := Body.other, equalOrGreater := true, reasonablePolicePower := true} == false)

-- city lesser regulation (P01): must be equal to or greater
#guard (mayEnactOrdinance {body := Body.city, equalOrGreater := false, reasonablePolicePower := true} == false)

-- city unreasonable (P01): must be reasonable exercise of police power
#guard (mayEnactOrdinance {body := Body.city, equalOrGreater := true, reasonablePolicePower := false} == false)

-- city both fail (P01): both conditions fail
#guard (mayEnactOrdinance {body := Body.city, equalOrGreater := false, reasonablePolicePower := false} == false)

-- county lesser (P01): must be equal or greater
#guard (mayEnactOrdinance {body := Body.county, equalOrGreater := false, reasonablePolicePower := true} == false)

-- county unreasonable (P01): reasonable police power required
#guard (mayEnactOrdinance {body := Body.county, equalOrGreater := true, reasonablePolicePower := false} == false)

-- city and county lesser (P01): must be equal or greater
#guard (mayEnactOrdinance {body := Body.cityAndCounty, equalOrGreater := false, reasonablePolicePower := true} == false)

-- city and county unreasonable (P01): reasonable police power required
#guard (mayEnactOrdinance {body := Body.cityAndCounty, equalOrGreater := true, reasonablePolicePower := false} == false)

-- other lesser (P01): wrong body
#guard (mayEnactOrdinance {body := Body.other, equalOrGreater := false, reasonablePolicePower := true} == false)

-- other unreasonable (P01): wrong body
#guard (mayEnactOrdinance {body := Body.other, equalOrGreater := true, reasonablePolicePower := false} == false)

-- defaults (P01): city, equal or greater, reasonable
#guard (mayEnactOrdinance {} == true)

end CaliforniaLaw.BPC.S17567_5

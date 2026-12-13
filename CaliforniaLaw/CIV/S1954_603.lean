/-!
# Civil Code § 1954.603

Status: **passed**

## The law

Stats. 2016, Ch. 599, Sec. 3 (AB 551, 2015-16 session). In force from 2017-01-01.

**P01** On and after July 1, 2017, prior to creating a new tenancy for a dwelling unit, a landlord shall provide a written notice to the prospective tenant as provided in this section.

**P02** This notice shall be provided to all other tenants by January 1, 2018.

**P03** The notice shall be in at least 10-point type and shall include, but is not limited to, the following:

**P04** (a) General information about bed bug identification, behavior and biology,
the importance of cooperation for prevention and treatment, and the importance of and for prompt written reporting of suspected infestations to the landlord.

**P05** The information shall be in substantially the following form:

**P06** Information about Bed Bugs
Bed bug Appearance:

**P07** Bed bugs have six legs. Adult bed bugs have flat bodies about 1 4 of an inch in length.

**P08** Their color can vary from red and brown to copper colored.

**P09** Young bed bugs are very small.

**P10** Their bodies are about 1 16 of an inch in length.

**P11** They have almost no color.

**P12** When a bed bug feeds, its body swells, may lengthen, and becomes bright red, sometimes making it appear to be a different insect.

**P13** Bed bugs do not fly. They can either crawl
or be carried from place to place on objects, people, or animals.

**P14** Bed bugs can be hard to find and identify because they are tiny and try to stay hidden.

**P15** Life Cycle and Reproduction:

**P16** An average bed bug lives for about 10 months.

**P17** Female bed bugs lay one to five eggs per day.

**P18** Bed bugs grow to full adulthood in about 21 days.

**P19** Bed bugs can survive for months without feeding.

**P20** Bed bug Bites: Because bed bugs usually feed at night, most people are bitten in their sleep and do not realize they were bitten.

**P21** A person’s reaction to insect bites is an immune response and so varies from person to person.

**P22** Sometimes the red welts caused by the bites will not be noticed until many days after a person was bitten, if at all.

**P23** Common signs and symptoms of a possible bed bug infestation:
• Small red to reddish brown
fecal spots on mattresses, box springs, bed frames, mattresses, linens, upholstery, or walls.
• Molted bed bug skins, white, sticky eggs, or empty eggshells.
• Very heavily infested areas may have a characteristically sweet odor.
• Red, itchy bite marks, especially on the legs, arms, and other body parts exposed while sleeping.

**P24** However, some people do not show bed bug lesions on their bodies even though bed bugs may have fed on them.

**P25** For more information, see the Internet Web sites of the United States Environmental Protection Agency and the National Pest Management Association.

**P26** (b) The procedure to report suspected infestations to the landlord.
-/

/-!
## Choices made where the text is open

- For existing tenants, the header has no "as of" date. I read the duty as always existing (deadline January 1, 2018), so noticeRequired is true for them.
- "On and after July 1, 2017" could refer to the date the notice is given or the date the tenancy is created. I used the tenancy creation date, as the header suggests.
- The notice content (P04 to P26) is not modelled, including what "substantially the following form" allows.
- For an "existing" tenant whose tenancy was created on or after July 1, 2017, or after January 1, 2018, it is unclear whether the P02 requirement applies in the same way. They should already have received the notice under P01. These cases are left out.
- The minimum type size for a case where no notice is required is left untested.
-/

/-!
## Points a checker marked as unclear or missing

- A prospective tenant whose tenancy is created before 2017-07-01 gets noticeRequired = false. P01 does not cover them, but once their tenancy exists they are among 'all other tenants' who must get the notice by 2018-01-01 (P02). The code expects that person to be entered as Recipient.existing, which returns true. That is a fair way to model it, but the 'prospective' label alone does not show the P02 duty.
- The deadlines are not modeled. Nothing checks that the P01 notice comes before the tenancy is created or that the P02 notice is given by 2018-01-01. noticeRequired only says whether a duty exists.
- Nothing models whether the notice is in writing (P01) or what it must contain: (a) the general bed bug information in substantially the stated form (P04-P25) and (b) the reporting procedure (P26). Only the minimum 10-point type size (P03) is encoded.
- Dates are not checked for validity (for example month 13). dateKey ordering is only correct for real calendar dates.
-/

namespace CaliforniaLaw.CIV.S1954_603

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who the notice recipient is. -/
inductive Recipient where
  /-- A prospective tenant, before a new tenancy is created. P01 -/
  | prospective
  /-- An existing tenant (all other tenants). P02 -/
  | existing
  deriving DecidableEq, Repr

/-- Facts for CIV 1954.603. -/
structure Case where
  /-- Which kind of tenant is being given the bed bug notice. P01, P02 -/
  recipient : Recipient := Recipient.prospective
  /-- Date on which the new tenancy would be created (for prospective tenants). P01 -/
  tenancyCreationDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: date as a comparable number. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Whether the landlord must, as of the relevant date, provide the written bed bug notice to this recipient: prospective tenants before creating a new tenancy on or after July 1, 2017; existing tenants by January 1, 2018. Does NOT cover the notice content. -/
/- P01: "On and after July 1, 2017, prior to creating a new tenancy for a dwelling unit, a landlord shall provide a written notice to the prospective tenant"
   P02: "This notice shall be provided to all other tenants by January 1, 2018."
   Existing tenants: the duty exists (deadline Jan 1, 2018), so true. -/
def noticeRequired (c : Case) : Bool :=
  match c.recipient with
  | Recipient.prospective => decide (20170701 ≤ dateKey c.tenancyCreationDate)
  | Recipient.existing => true

/-- Minimum type size in points of the notice. -/
/- P03: "The notice shall be in at least 10-point type" -/
def minTypePoints (c : Case) : Nat :=
  10

#guard noticeRequired { recipient := Recipient.prospective, tenancyCreationDate := { year := 2017, month := 7, day := 1 } } = true
#guard noticeRequired { recipient := Recipient.prospective, tenancyCreationDate := { year := 2017, month := 6, day := 30 } } = false
#guard noticeRequired { recipient := Recipient.prospective, tenancyCreationDate := { year := 2017, month := 7, day := 2 } } = true
#guard noticeRequired { recipient := Recipient.prospective, tenancyCreationDate := { year := 2020, month := 1, day := 1 } } = true
#guard noticeRequired { recipient := Recipient.prospective } = false
#guard noticeRequired { recipient := Recipient.existing } = true
#guard noticeRequired { recipient := Recipient.existing, tenancyCreationDate := { year := 2017, month := 1, day := 1 } } = true
#guard minTypePoints {} = 10
#guard minTypePoints { recipient := Recipient.existing } = 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prospective, tenancy July 1 2017 (P01): on and after July 1, 2017
#guard (noticeRequired {recipient := Recipient.prospective, tenancyCreationDate := {year := 2017, month := 7, day := 1}} == true)

-- prospective, tenancy June 30 2017 (P01): before July 1, 2017
#guard (noticeRequired {recipient := Recipient.prospective, tenancyCreationDate := {year := 2017, month := 6, day := 30}} == false)

-- prospective, tenancy July 2 2017 (P01): after July 1, 2017
#guard (noticeRequired {recipient := Recipient.prospective, tenancyCreationDate := {year := 2017, month := 7, day := 2}} == true)

-- prospective, tenancy 2020 (P01): after July 1, 2017
#guard (noticeRequired {recipient := Recipient.prospective, tenancyCreationDate := {year := 2020, month := 1, day := 15}} == true)

-- prospective, tenancy end of 2016 (P01): before July 1, 2017
#guard (noticeRequired {recipient := Recipient.prospective, tenancyCreationDate := {year := 2016, month := 12, day := 31}} == false)

-- existing tenant from 2016 (P02): all other tenants must get it by January 1, 2018
#guard (noticeRequired {recipient := Recipient.existing, tenancyCreationDate := {year := 2016, month := 5, day := 1}} == true)

-- existing tenant from early 2017 (P02): existing tenants must get it by Jan 1 2018
#guard (noticeRequired {recipient := Recipient.existing, tenancyCreationDate := {year := 2017, month := 3, day := 1}} == true)

-- type size default (P03): at least 10-point type
#guard (minTypePoints {} == 10)

-- type size existing (P03): at least 10-point type
#guard (minTypePoints {recipient := Recipient.existing, tenancyCreationDate := {year := 2016, month := 5, day := 1}} == 10)

-- type size prospective 2020 (P03): at least 10-point type
#guard (minTypePoints {recipient := Recipient.prospective, tenancyCreationDate := {year := 2020, month := 1, day := 15}} == 10)

-- type size prospective 2017 (P03): at least 10-point type
#guard (minTypePoints {recipient := Recipient.prospective, tenancyCreationDate := {year := 2017, month := 7, day := 1}} == 10)

-- type size (decide form) (P03): at least 10-point type
#guard (decide (minTypePoints {recipient := Recipient.existing, tenancyCreationDate := {year := 2015, month := 1, day := 1}} = 10))

end CaliforniaLaw.CIV.S1954_603

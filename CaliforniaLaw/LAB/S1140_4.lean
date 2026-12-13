/-!
# Labor Code § 1140.4

Status: **passed**

## The law

Stats. 1994, Ch. 1010, Sec. 181 (SB 2053, 1993-94 session). In force from 1995-01-01.

**P01** As used in this part:
(a) The term “agriculture” includes farming in all its branches, and, among other things, includes the cultivation and tillage of the soil, dairying, the production, cultivation, growing, and harvesting of any agricultural or horticultural commodities (including commodities defined as agricultural commodities in Section 1141j(g) of Title 12 of the United States Code), the raising of livestock, bees, furbearing animals, or poultry, and any practices (including any forestry or lumbering operations) performed by a farmer or on a farm as an incident to or in conjunction with such farming operations, including preparation for market and delivery to storage or to market or to carriers for transportation to market.

**P02** (b) The term “agricultural employee” or “employee” shall mean one engaged in agriculture, as such term is defined in subdivision (a).

**P03** However, nothing in this subdivision shall be construed to include any person other than those employees excluded from the coverage of the National Labor Relations Act, as amended, as agricultural employees, pursuant to Section 2(3) of the Labor Management Relations Act (Section 152(3), Title 29, United States Code), and Section 3(f) of the Fair Labor Standards Act (Section 203(f), Title 29, United States Code).

**P04** Further, nothing in this part shall apply, or be construed to apply, to any employee who performs work to be done at the site of the construction, alteration, painting, or repair of a building, structure, or other work (as these terms have been construed under Section 8(e) of the Labor Management Relations Act, 29 U.S.C.

**P05** Sec. 158(e)) or logging or timber-clearing operations in initial preparation of land for farming, or who does land leveling or only land surveying for any of the above.

**P06** As used in this subdivision, “land leveling” shall include only major land moving operations changing the contour of the land, but shall not include annual or seasonal tillage or preparation of land for cultivation.

**P07** (c) The term “agricultural employer” shall be liberally construed to include any person acting directly or indirectly in the interest of an employer in relation to an agricultural employee, any individual grower, corporate grower, cooperative grower, harvesting association, hiring association, land management group, any association of persons or cooperatives engaged in agriculture, and shall include any person who owns or leases or manages land used for agricultural purposes, but shall exclude any person supplying agricultural workers to an employer, any farm labor contractor as defined by Section 1682, and any person functioning in the capacity of a labor contractor.

**P08** The employer engaging such labor contractor or person shall be deemed the employer for all purposes under this part.

**P09** (d) The term “person” shall mean one or more individuals, corporations, partnerships, limited liability companies, associations, legal representatives, trustees in bankruptcy, receivers, or any other legal entity, employer, or labor organization having an interest in the outcome of a proceeding under this part.

**P10** (e) The term “representatives” includes any individual or labor organization.

**P11** (f) The term “labor organization” means any organization of any kind, or any agency or employee representation committee or plan, in which employees participate and which exists, in whole or in part, for the purpose of dealing with employers concerning grievances, labor disputes, wages, rates of pay, hours of employment, or conditions of work for agricultural employees.

**P12** (g) The term “unfair labor practice” means any unfair labor practice specified in Chapter 4 (commencing with Section 1153) of this part.

**P13** (h) The term “labor dispute” includes any controversy concerning terms, tenure, or conditions of employment, or concerning the association or representation of persons in negotiating, fixing, maintaining, changing, or seeking to arrange terms or conditions of employment, regardless of whether the disputants stand in the proximate relation of employer and employee.

**P14** (i) The term “board” means Agricultural Labor Relations Board.

**P15** (j) The term “supervisor” means any individual having the authority, in the interest of the employer, to hire, transfer, suspend, lay off, recall, promote, discharge, assign, reward, or discipline other employees, or the responsibility to direct them, or to adjust their grievances, or effectively to recommend such action, if, in connection with the foregoing, the exercise of such authority is not of a merely routine or clerical nature, but requires the use of independent judgment.
-/

/-!
## Choices made where the text is open

- P03: read as requiring BOTH engagement in agriculture (P02) AND being an agricultural employee excluded from NLRA coverage; confirm this narrowing.
- P05: "for any of the above" is read as attaching to both land leveling and surveying and to the construction/logging work; the exclusion applies only when the leveling or surveying is for that work.
- P05: "only land surveying" is read as the worker doing nothing but surveying; the header flag is used as given.
- P07: "liberally construed" is left to courts; I use the plain reading that any listed category qualifies, subject to the exclusions.
- P07: a landowner or grower who also supplies workers or acts as labor contractor is treated as not an employer (exclusion wins over "shall include").
- P07: "acting directly or indirectly in the interest of an employer" is treated as sufficient by itself.
- P15: the header has "has authority OR responsibility to direct, adjust grievances or effectively recommend"; all are folded into one flag, and all three of authority, interest of employer and independent judgment are required.
-/

/-!
## Points a checker marked as unclear or missing

- In P04-P05, 'for any of the above' is read as applying only to land leveling and land surveying, not to construction or logging. That is a fair grammatical reading.
- The labor-contractor exclusions in P07 override even the 'acts in the interest of an employer' inclusion. That matches 'but shall exclude'.
- The definitions in P09-P14 (person, representatives, labor organization, unfair labor practice, labor dispute, board) and the P08 deemed-employer rule are not modeled.
-/

namespace CaliforniaLaw.LAB.S1140_4

/-- Facts about a worker, a possible employer, or a possible supervisor (P01-P15). -/
structure Case where
  /-- The worker is engaged in agriculture: farming in any branch, tillage, dairying, growing/harvesting agricultural commodities, raising livestock, bees, furbearing animals or poultry, or practices incident to farming performed by a farmer or on a farm, including preparation for market and delivery to storage, market or carriers (P01, P02). -/
  engagedInAgriculture : Bool := false
  /-- The worker is an employee excluded from National Labor Relations Act coverage as an agricultural employee under LMRA Section 2(3) and FLSA Section 3(f); one yes/no left to those laws (P03). -/
  excludedFromNLRAAsAgricultural : Bool := false
  /-- The worker performs work at the site of construction, alteration, painting or repair of a building, structure or other work (P04). -/
  worksAtConstructionSite : Bool := false
  /-- The worker does logging or timber-clearing operations in initial preparation of land for farming (P04). -/
  loggingOrTimberClearingForFarmland : Bool := false
  /-- The worker does land leveling, meaning only major land moving operations that change the contour of the land, not annual or seasonal tillage or preparation for cultivation (P05, P06). -/
  doesMajorLandLeveling : Bool := false
  /-- The worker does only land surveying (P05). -/
  doesOnlyLandSurveying : Bool := false
  /-- The leveling or surveying is for the construction or logging work above (P05, "any of the above"). -/
  levelingOrSurveyingIsForExcludedWork : Bool := false
  /-- The person acts directly or indirectly in the interest of an employer in relation to an agricultural employee (P07). -/
  actsInInterestOfEmployerRegardingAgEmployee : Bool := false
  /-- The person is an individual, corporate or cooperative grower, harvesting association, hiring association, land management group, or association of persons or cooperatives engaged in agriculture (P07). -/
  isGrowerOrAgriculturalAssociation : Bool := false
  /-- The person owns, leases or manages land used for agricultural purposes (P07). -/
  ownsLeasesOrManagesAgLand : Bool := false
  /-- The person supplies agricultural workers to an employer (P07). -/
  suppliesWorkersToEmployer : Bool := false
  /-- The person is a farm labor contractor as defined by Section 1682; one yes/no left to that section (P07). -/
  isFarmLaborContractorSec1682 : Bool := false
  /-- The person functions in the capacity of a labor contractor (P07). -/
  functionsAsLaborContractor : Bool := false
  /-- The individual has authority, in the interest of the employer, to hire, transfer, suspend, lay off, recall, promote, discharge, assign, reward or discipline other employees, or responsibility to direct them, adjust their grievances, or effectively recommend such action (P15). -/
  hasSupervisoryAuthorityOrResponsibility : Bool := false
  /-- The authority is exercised in the interest of the employer (P15). -/
  exercisedInInterestOfEmployer : Bool := false
  /-- Exercising the authority is not merely routine or clerical but requires independent judgment (P15). -/
  requiresIndependentJudgment : Bool := false
  deriving DecidableEq, Repr

-- (P04/P05) "nothing in this part shall apply ... to any employee who performs work to be
-- done at the site of the construction, alteration, painting, or repair of a building,
-- structure, or other work ... or logging or timber-clearing operations in initial
-- preparation of land for farming, or who does land leveling or only land surveying for
-- any of the above."  (P06) land leveling means only major land moving (already in the flag).
def excludedWork (c : Case) : Bool :=
  c.worksAtConstructionSite || c.loggingOrTimberClearingForFarmland ||
    ((c.doesMajorLandLeveling || c.doesOnlyLandSurveying) && c.levelingOrSurveyingIsForExcludedWork)

/-- Whether the worker is an "agricultural employee" under (b): 1 = yes, 0 = no. Includes the exclusions for construction, logging/timber-clearing, land leveling and surveying. Does NOT cover other coverage questions. -/
-- (P02) "'agricultural employee' ... shall mean one engaged in agriculture"
-- (P03) "nothing in this subdivision shall be construed to include any person other than
-- those employees excluded from the coverage of the National Labor Relations Act ... as
-- agricultural employees" -- so the NLRA-agricultural flag is also required.
def isAgriculturalEmployee (c : Case) : Nat :=
  if c.engagedInAgriculture && c.excludedFromNLRAAsAgricultural && !(excludedWork c) then 1 else 0

/-- Whether the person is an "agricultural employer" under (c): 1 = yes, 0 = no. Labor contractors and suppliers of agricultural workers are excluded (the employer engaging them is the employer instead). Does NOT say who that other employer is. -/
-- (P07) "shall be liberally construed to include any person acting directly or indirectly
-- in the interest of an employer in relation to an agricultural employee, any individual
-- grower, ... and shall include any person who owns or leases or manages land used for
-- agricultural purposes, but shall exclude any person supplying agricultural workers to an
-- employer, any farm labor contractor as defined by Section 1682, and any person
-- functioning in the capacity of a labor contractor."
def isAgriculturalEmployer (c : Case) : Nat :=
  if (c.actsInInterestOfEmployerRegardingAgEmployee || c.isGrowerOrAgriculturalAssociation ||
        c.ownsLeasesOrManagesAgLand) &&
      !(c.suppliesWorkersToEmployer || c.isFarmLaborContractorSec1682 || c.functionsAsLaborContractor)
  then 1 else 0

/-- Whether the individual is a "supervisor" under (j): 1 = yes, 0 = no. -/
-- (P15) "any individual having the authority, in the interest of the employer, to hire, ...
-- if ... the exercise of such authority is not of a merely routine or clerical nature, but
-- requires the use of independent judgment."
def isSupervisor (c : Case) : Nat :=
  if c.hasSupervisoryAuthorityOrResponsibility && c.exercisedInInterestOfEmployer &&
      c.requiresIndependentJudgment then 1 else 0

#guard isAgriculturalEmployee ({} : Case) = 0
#guard isAgriculturalEmployee { engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true } = 1
#guard isAgriculturalEmployee { engagedInAgriculture := true } = 0
#guard isAgriculturalEmployee { excludedFromNLRAAsAgricultural := true } = 0
#guard isAgriculturalEmployee { engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, worksAtConstructionSite := true } = 0
#guard isAgriculturalEmployee { engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, loggingOrTimberClearingForFarmland := true } = 0
#guard isAgriculturalEmployee { engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, doesMajorLandLeveling := true, levelingOrSurveyingIsForExcludedWork := true } = 0
#guard isAgriculturalEmployee { engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, doesOnlyLandSurveying := true } = 1
#guard isAgriculturalEmployer { isGrowerOrAgriculturalAssociation := true } = 1
#guard isAgriculturalEmployer { ownsLeasesOrManagesAgLand := true, functionsAsLaborContractor := true } = 0
#guard isAgriculturalEmployer { actsInInterestOfEmployerRegardingAgEmployee := true, suppliesWorkersToEmployer := true } = 0
#guard isAgriculturalEmployer { isFarmLaborContractorSec1682 := true } = 0
#guard isAgriculturalEmployer ({} : Case) = 0
#guard isSupervisor { hasSupervisoryAuthorityOrResponsibility := true, exercisedInInterestOfEmployer := true, requiresIndependentJudgment := true } = 1
#guard isSupervisor { hasSupervisoryAuthorityOrResponsibility := true, exercisedInInterestOfEmployer := true } = 0
#guard isSupervisor { exercisedInInterestOfEmployer := true, requiresIndependentJudgment := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- farm worker excluded from NLRA (P02 P03): engaged in agriculture and within NLRA ag exclusion
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true} == 1)

-- farm worker not NLRA-excluded (P03): only NLRA-excluded employees are included
#guard (isAgriculturalEmployee {engagedInAgriculture := true} == 0)

-- NLRA-excluded but not in agriculture (P02): must be engaged in agriculture
#guard (isAgriculturalEmployee {excludedFromNLRAAsAgricultural := true} == 0)

-- construction site worker (P04): construction exclusion
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, worksAtConstructionSite := true} == 0)

-- logging for farmland (P04 P05): logging/timber-clearing exclusion
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, loggingOrTimberClearingForFarmland := true} == 0)

-- major land leveling for excluded work (P05 P06): land leveling for any of the above is excluded
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, doesMajorLandLeveling := true, levelingOrSurveyingIsForExcludedWork := true} == 0)

-- only land surveying for excluded work (P05): surveying for any of the above excluded
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, doesOnlyLandSurveying := true, levelingOrSurveyingIsForExcludedWork := true} == 0)

-- land leveling not for excluded work (P05): exclusion only for leveling for the listed works
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, doesMajorLandLeveling := true} == 1)

-- surveying not for excluded work (P05): exclusion only for surveying for the listed works
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, doesOnlyLandSurveying := true} == 1)

-- for-excluded flag without leveling or surveying (P05): no leveling or surveying done
#guard (isAgriculturalEmployee {engagedInAgriculture := true, excludedFromNLRAAsAgricultural := true, levelingOrSurveyingIsForExcludedWork := true} == 1)

-- grower (P07): growers included
#guard (isAgriculturalEmployer {isGrowerOrAgriculturalAssociation := true} == 1)

-- landowner of ag land (P07): owns/leases/manages ag land
#guard (isAgriculturalEmployer {ownsLeasesOrManagesAgLand := true} == 1)

-- acts in interest of employer (P07): acting in interest of employer
#guard (isAgriculturalEmployer {actsInInterestOfEmployerRegardingAgEmployee := true} == 1)

-- nobody (P07): no qualifying role
#guard (isAgriculturalEmployer {} == 0)

-- landowner who supplies workers (P07): suppliers of ag workers excluded
#guard (isAgriculturalEmployer {ownsLeasesOrManagesAgLand := true, suppliesWorkersToEmployer := true} == 0)

-- grower who is FLC (P07): farm labor contractor excluded
#guard (isAgriculturalEmployer {isGrowerOrAgriculturalAssociation := true, isFarmLaborContractorSec1682 := true} == 0)

-- acts for employer as labor contractor (P07): person functioning as labor contractor excluded
#guard (isAgriculturalEmployer {actsInInterestOfEmployerRegardingAgEmployee := true, functionsAsLaborContractor := true} == 0)

-- supervisor all elements (P15): all elements met
#guard (isSupervisor {hasSupervisoryAuthorityOrResponsibility := true, exercisedInInterestOfEmployer := true, requiresIndependentJudgment := true} == 1)

-- routine authority (P15): merely routine or clerical
#guard (isSupervisor {hasSupervisoryAuthorityOrResponsibility := true, exercisedInInterestOfEmployer := true} == 0)

-- authority not in employer interest (P15): must be in the interest of the employer
#guard (isSupervisor {hasSupervisoryAuthorityOrResponsibility := true, requiresIndependentJudgment := true} == 0)

-- no authority (P15): no listed authority
#guard (isSupervisor {exercisedInInterestOfEmployer := true, requiresIndependentJudgment := true} == 0)

end CaliforniaLaw.LAB.S1140_4

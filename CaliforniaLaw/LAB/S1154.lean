/-!
# Labor Code § 1154

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** It shall be an unfair labor practice for a labor organization or its agents to do any of the following:

**P02** (a) To restrain or coerce:

**P03** (1) Agricultural employees in the exercise of the rights guaranteed in Section 1152.

**P04** This paragraph shall not impair the right of a labor organization to prescribe its own rules with respect to the acquisition or retention of membership therein.

**P05** (2) An agricultural employer in the selection of his representatives for the purposes of collective bargaining or the adjustment of grievances.

**P06** (b) To cause or attempt to cause an agricultural employer to discriminate against an employee in violation of subdivision (c) of Section 1153, or to discriminate against an employee with respect to whom membership in such organization has been denied or terminated for reasons other than failure to satisfy the membership requirements specified in subdivision (c) of Section 1153.

**P07** (c) To refuse to bargain collectively in good faith with an agricultural employer, provided it is the representative of his employees subject to the provisions of Chapter 5 (commencing with Section 1156) of this part.

**P08** (d) To do either of the following: (i) To engage in, or to induce or encourage any individual employed by any person to engage in, a strike or a refusal in the course of his employment to use, manufacture, process, transport, or otherwise handle or work on any goods, articles, materials, or commodities, or to perform any services; or (ii) to threaten, coerce, or restrain any person; where in either case (i) or (ii) an object thereof is any of the following:

**P09** (1) Forcing or requiring any employer or self-employed person to join any labor or employer organization or to enter into any agreement which is prohibited by Section 1154.5.

**P10** (2) Forcing or requiring any person to cease using, selling, transporting, or otherwise dealing in the products of any other producer, processor, or manufacturer, or to cease doing business with any other person, or forcing or requiring any other employer to recognize or bargain with a labor organization as the representative of his employees unless such labor organization has been certified as the representative of such employees.

**P11** Nothing contained in this paragraph shall be construed to make unlawful, where not otherwise unlawful, any primary strike or primary picketing.

**P12** (3) Forcing or requiring any employer to recognize or bargain with a particular labor organization as the representative of his agricultural employees if another labor organization has been certified as the representative of such employees under the provisions of Chapter 5 (commencing with Section 1156) of this part.

**P13** (4) Forcing or requiring any employer to assign particular work to employees in a particular labor organization or in a particular trade, craft, or class, unless such employer is failing to conform to an order or certification of the board determining the bargaining representative for employees performing such work.

**P14** Nothing contained in this subdivision (d) shall be construed to prohibit publicity, including picketing for the purpose of truthfully advising the public, including consumers, that a product or products or ingredients thereof are produced by an agricultural employer with whom the labor organization has a primary dispute and are distributed by another employer, as long as such publicity does not have an effect of inducing any individual employed by any person other than the primary employer in the course of his employment to refuse to pick up, deliver, or transport any goods, or not to perform any services at the establishment of the employer engaged in such distribution, and as long as such publicity does not have the effect of requesting the public to cease patronizing such other employer.

**P15** However, publicity which includes picketing and has the effect of requesting the public to cease patronizing such other employer, shall be permitted only if the labor organization is currently certified as the representative of the primary employer’s employees.

**P16** Further, publicity other than picketing, but including peaceful distribution of literature which has the effect of requesting the public to cease patronizing such other employer, shall be permitted only if the labor organization has not lost an election for the primary employer’s employees within the preceding 12-month period, and no other labor organization is currently certified as the representative of the primary employer’s employees.

**P17** Nothing contained in this subdivision (d) shall be construed to prohibit publicity, including picketing, which may not be prohibited under the United States Constitution or the California Constitution.

**P18** Nor shall anything in this subdivision (d) be construed to apply or be applicable to any labor organization in its representation of workers who are not agricultural employees.

**P19** Any such labor organization shall continue to be governed in its intrastate activities for nonagricultural workers by Section 923 and applicable judicial precedents.

**P20** (e) To require of employees covered by an agreement authorized under subdivision (c) of Section 1153 the payment, as a condition precedent to becoming a member of such organization, of a fee in an amount which the board finds excessive or discriminatory under all circumstances.

**P21** In making such a finding, the board shall consider, among other relevant factors, the practices and customs of labor organizations in the agriculture industry and the wages currently paid to the employees affected.

**P22** (f) To cause or attempt to cause an agricultural employer to pay or deliver, or agree to pay or deliver, any money or other thing of value, in the nature of an exaction, for services which are not performed or not to be performed.

**P23** (g) To picket or cause to be picketed, or threaten to picket or cause to be picketed, any employer where an object thereof is either forcing or requiring an employer to recognize or bargain with a labor organization as the representative of his employees, or forcing or requiring the employees of an employer to accept or select such labor organization as their collective-bargaining representative, unless such labor organization is currently certified as the representative of such employees, in any of the following cases:

**P24** (1) Where the employer has lawfully recognized in accordance with this part any other labor organization and a question concerning representation may not appropriately be raised under Section 1156.3.

**P25** (2) Where within the preceding 12 months a valid election under Chapter 5 (commencing with Section 1156) of this part has been conducted.

**P26** Nothing in this subdivision shall be construed to prohibit any picketing or other publicity for the purpose of truthfully advising the public (including consumers) that an employer does not employ members of, or have a contract with, a labor organization, unless an effect of such picketing is to induce any individual employed by any other person in the course of his employment, not to pick up, deliver, or transport any goods or not to perform any services.

**P27** Nothing in this subdivision (g) shall be construed to permit any act which would otherwise be an unfair labor practice under this section.

**P28** (h) To picket or cause to be picketed, or threaten to picket or cause to be picketed, any employer where an object thereof is either forcing or requiring an employer to recognize or bargain with the labor organization as a representative of his employees unless such labor organization is currently certified as the collective-bargaining representative of such employees.

**P29** (i) Nothing contained in this section shall be construed to make unlawful a refusal by any person to enter upon the premises of any agricultural employer, other than his own employer, if the employees of such employer are engaged in a strike ratified or approved by a representative of such employees whom such employer is required to recognize under this part.
-/

/-!
## Choices made where the text is open

- P17 (constitutional protection) is worded for "this subdivision (d)" only. I did not let the constitutionallyProtected flag excuse picketing under (g) or (h). Should it?
- P26 proviso says "Nothing in this subdivision" (i.e. (g)). I applied it only to (g); subdivision (h) still applies to advisory picketing whose object is forcing recognition (P27 supports this). Please confirm.
- (g) as written has an object of forcing employer recognition, which (h) already prohibits without the (g)(1)/(g)(2) cases; so (g) adds something only for the employees-accept object. This overlap is in the text; I implemented both as written.
- P24 "a question concerning representation may not appropriately be raised under Section 1156.3" is taken as part of the single header flag otherUnionLawfullyRecognized.
- P16 requires "has not lost an election ... within the preceding 12-month period, and no other labor organization is currently certified"; I read "and" as both required, and did not require the union itself to be certified.
- P14-P16: I treated publicity that is untruthful or induces others' employees to refuse as not protected by the proviso (so not permitted by it).
- Constitutionally protected picketing under (g)/(h): P17 speaks only of subdivision (d), but constitutional protection may override regardless.
- Picketing with an employee-acceptance object that is also "only truthful advisory" without inducement under (g)(1)/(2): whether the P26 proviso covers picketing that also has a recognition object.
- Publicity that is not truthful about the primary product: whether it is "not permitted" or simply outside the proviso.
- Picketing requesting the public cease patronizing, by a certified union, that also induces employees to refuse: whether P15's permission overrides the P14 inducement limit.
-/

/-!
## Points a checker marked as unclear or missing

- P17 (constitutional protection) is worded for subdivision (d). The code does not apply it to (g)/(h), and PicketCase.constitutionallyProtected is unused. That is consistent with the text's scope. publicityPermitted also lacks a constitutional-protection input; this is disclosed in its docstring.
- only subdivisions (g), (h) and the (d) consumer-publicity proviso (P14-P16) are modeled. Subdivisions (a), (b), (c), (e), (f), the (d) objects P09-P13 with P11, P17 and P18, and (i) P29 cannot be expressed. picketingIsUnfair is scoped to (g)/(h) by its docstring.
-/

namespace CaliforniaLaw.LAB.S1154

/-- Facts about union picketing for recognition (P23-P28). -/
structure PicketCase where
  /-- The union picketed, caused picketing, or threatened to picket an employer (P23, P28). -/
  picketedOrThreatened : Bool := false
  /-- An object is forcing or requiring the employer to recognize or bargain with the union (P23, P28). -/
  objectEmployerRecognition : Bool := false
  /-- An object is forcing the employees to accept or select the union as representative (P23). -/
  objectEmployeesAccept : Bool := false
  /-- The union is currently certified as representative of the employees (P23, P28). -/
  currentlyCertified : Bool := false
  /-- The employer lawfully recognized another union and a question of representation may not
  appropriately be raised under Section 1156.3 (P24). -/
  otherUnionLawfullyRecognized : Bool := false
  /-- A valid election under Chapter 5 was conducted within the preceding 12 months (P25). -/
  validElectionWithin12Months : Bool := false
  /-- The picketing or publicity only truthfully advises the public that the employer does not employ
  members of or have a contract with the union (P26). -/
  onlyTruthfulAdvisory : Bool := false
  /-- An effect of the picketing is to induce employees of another person not to pick up, deliver,
  transport goods or perform services (P26). -/
  inducesOthersEmployeesToRefuse : Bool := false
  /-- The picketing is protected by the US or California Constitution (P17). -/
  constitutionallyProtected : Bool := false
  deriving DecidableEq, Repr

/-- Facts about publicity against a distributor of a primary employer's product (P14-P16). -/
structure PublicityCase where
  /-- The publicity is picketing (true) or other publicity such as literature distribution (false) (P15, P16). -/
  isPicketing : Bool := false
  /-- It truthfully advises the public that a product is produced by an agricultural employer with whom
  the union has a primary dispute and is distributed by another employer (P14). -/
  truthfulAboutPrimaryProduct : Bool := true
  /-- It has the effect of inducing individuals employed by others than the primary employer to refuse
  to pick up, deliver, transport goods or perform services (P14). -/
  inducesEmployeesToRefuse : Bool := false
  /-- It has the effect of requesting the public to cease patronizing the other (distributing) employer (P14-P16). -/
  requestsPublicCeasePatronizing : Bool := false
  /-- The union is currently certified for the primary employer's employees (P15). -/
  unionCurrentlyCertified : Bool := false
  /-- The union lost an election for the primary employer's employees within the preceding 12 months (P16). -/
  lostElectionWithin12Months : Bool := false
  /-- Another union is currently certified for the primary employer's employees (P16). -/
  otherUnionCertified : Bool := false
  deriving DecidableEq, Repr

/-- Helper: subdivision (h) applies: picketing with an object of forcing employer recognition, by a
union not currently certified. -/
-- (h) "To picket or cause to be picketed, or threaten to picket or cause to be picketed, any employer
-- where an object thereof is either forcing or requiring an employer to recognize or bargain with the
-- labor organization as a representative of his employees unless such labor organization is currently
-- certified as the collective-bargaining representative of such employees."
def subdivisionHApplies (c : PicketCase) : Bool :=
  c.picketedOrThreatened && c.objectEmployerRecognition && !c.currentlyCertified

/-- Helper: subdivision (g) applies. -/
-- (g) "To picket ... where an object thereof is either forcing or requiring an employer to recognize or
-- bargain ..., or forcing or requiring the employees ... to accept or select such labor organization ...,
-- unless such labor organization is currently certified ..., in any of the following cases: (1) [other
-- union lawfully recognized and no question of representation] (2) [valid election within preceding
-- 12 months]."
-- Proviso (P26): "Nothing in this subdivision shall be construed to prohibit any picketing or other
-- publicity for the purpose of truthfully advising the public ... unless an effect of such picketing is
-- to induce any individual employed by any other person ... not to pick up, deliver, or transport any
-- goods or not to perform any services."
-- P27: nothing in (g) permits an act otherwise an unfair labor practice -- so the proviso only removes
-- (g) itself; (h) is evaluated separately and is not relieved by the proviso.
def subdivisionGApplies (c : PicketCase) : Bool :=
  c.picketedOrThreatened
    && (c.objectEmployerRecognition || c.objectEmployeesAccept)
    && !c.currentlyCertified
    && (c.otherUnionLawfullyRecognized || c.validElectionWithin12Months)
    && !(c.onlyTruthfulAdvisory && !c.inducesOthersEmployeesToRefuse)

/-- True if the picketing is an unfair labor practice under subdivisions (g) or (h). Does NOT cover
other subdivisions. -/
-- Unfair if (g) applies OR (h) applies. Constitutional protection (P17) is worded for subdivision (d)
-- only, so it is not applied here (see the open points above).
def picketingIsUnfair (c : PicketCase) : Bool :=
  subdivisionGApplies c || subdivisionHApplies c

/-- True if the publicity is permitted (not prohibited) under the subdivision (d) publicity proviso
(P14-P16). Does NOT cover constitutional protection. -/
-- P14 "Nothing contained in this subdivision (d) shall be construed to prohibit publicity, including
-- picketing for the purpose of truthfully advising the public ... that a product ... [is] produced by an
-- agricultural employer with whom the labor organization has a primary dispute and [is] distributed by
-- another employer, as long as such publicity does not have an effect of inducing any individual employed
-- by any person other than the primary employer ... to refuse to pick up, deliver, or transport any goods,
-- or not to perform any services ..., and as long as such publicity does not have the effect of requesting
-- the public to cease patronizing such other employer."
-- P15 "publicity which includes picketing and has the effect of requesting the public to cease patronizing
-- such other employer, shall be permitted only if the labor organization is currently certified ..."
-- P16 "publicity other than picketing, but including peaceful distribution of literature which has the
-- effect of requesting the public to cease patronizing such other employer, shall be permitted only if the
-- labor organization has not lost an election ... within the preceding 12-month period, and no other labor
-- organization is currently certified ..."
-- Reading: truthful and no inducement are always needed; a cease-patronizing request is then allowed only
-- under the P15 (picketing) or P16 (other publicity) condition.
def publicityPermitted (c : PublicityCase) : Bool :=
  c.truthfulAboutPrimaryProduct
    && !c.inducesEmployeesToRefuse
    && (!c.requestsPublicCeasePatronizing
        || (if c.isPicketing
            then c.unionCurrentlyCertified
            else (!c.lostElectionWithin12Months && !c.otherUnionCertified)))

#guard picketingIsUnfair {} == false
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployerRecognition := true } == true
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployerRecognition := true, currentlyCertified := true } == false
#guard picketingIsUnfair { objectEmployerRecognition := true } == false
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployeesAccept := true } == false
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployeesAccept := true, otherUnionLawfullyRecognized := true } == true
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployeesAccept := true, validElectionWithin12Months := true } == true
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployeesAccept := true, validElectionWithin12Months := true, currentlyCertified := true } == false
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployeesAccept := true, validElectionWithin12Months := true, onlyTruthfulAdvisory := true } == false
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployeesAccept := true, validElectionWithin12Months := true, onlyTruthfulAdvisory := true, inducesOthersEmployeesToRefuse := true } == true
#guard picketingIsUnfair { picketedOrThreatened := true, objectEmployerRecognition := true, onlyTruthfulAdvisory := true } == true
#guard publicityPermitted {} == true
#guard publicityPermitted { truthfulAboutPrimaryProduct := false } == false
#guard publicityPermitted { inducesEmployeesToRefuse := true } == false
#guard publicityPermitted { isPicketing := true, requestsPublicCeasePatronizing := true } == false
#guard publicityPermitted { isPicketing := true, requestsPublicCeasePatronizing := true, unionCurrentlyCertified := true } == true
#guard publicityPermitted { requestsPublicCeasePatronizing := true } == true
#guard publicityPermitted { requestsPublicCeasePatronizing := true, lostElectionWithin12Months := true } == false
#guard publicityPermitted { requestsPublicCeasePatronizing := true, otherUnionCertified := true } == false
#guard publicityPermitted { isPicketing := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- recognition picketing, uncertified (P28): subdivision (h)
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployerRecognition := true} == true)

-- recognition picketing, certified (P28): certified union excepted
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployerRecognition := true, currentlyCertified := true} == false)

-- no picketing (P23 P28): requires picketing or threat
#guard (picketingIsUnfair {objectEmployerRecognition := true} == false)

-- picketing without listed object (P23 P28): no recognition object
#guard (picketingIsUnfair {picketedOrThreatened := true} == false)

-- employee-acceptance object, no (g) case (P23): (g) needs case (1) or (2); (h) needs employer recognition object
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployeesAccept := true} == false)

-- employee-acceptance, other union recognized (P23 P24): (g)(1)
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployeesAccept := true, otherUnionLawfullyRecognized := true} == true)

-- employee-acceptance, recent election (P23 P25): (g)(2)
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployeesAccept := true, validElectionWithin12Months := true} == true)

-- employee-acceptance, recent election, certified (P23 P25): certified union excepted
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployeesAccept := true, validElectionWithin12Months := true, currentlyCertified := true} == false)

-- recognition, certified, other union recognized (P23 P24 P28): both (g) and (h) except a certified union
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployerRecognition := true, currentlyCertified := true, otherUnionLawfullyRecognized := true} == false)

-- recognition, uncertified, truthful advisory: (h) has no proviso (P26 P28): P26 proviso is limited to subdivision (g); (h) still applies
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployerRecognition := true, onlyTruthfulAdvisory := true, validElectionWithin12Months := true} == true)

-- acceptance, other union, advisory but inducing (P23 P24 P26): proviso lost when picketing induces others' employees to refuse
#guard (picketingIsUnfair {picketedOrThreatened := true, objectEmployeesAccept := true, otherUnionLawfullyRecognized := true, onlyTruthfulAdvisory := true, inducesOthersEmployeesToRefuse := true} == true)

-- publicity default truthful (P14): truthful product publicity with no inducement or cease-patronizing effect
#guard (publicityPermitted {} == true)

-- publicity inducing employees (P14): inducement removes protection
#guard (publicityPermitted {inducesEmployeesToRefuse := true} == false)

-- picketing, no cease request (P14): P14 includes picketing
#guard (publicityPermitted {isPicketing := true} == true)

-- picketing cease, uncertified (P15): only if currently certified
#guard (publicityPermitted {isPicketing := true, requestsPublicCeasePatronizing := true} == false)

-- picketing cease, certified (P15): P15 permits for certified union
#guard (publicityPermitted {isPicketing := true, requestsPublicCeasePatronizing := true, unionCurrentlyCertified := true} == true)

-- literature cease, no lost election, no other union (P16): P16 conditions met
#guard (publicityPermitted {requestsPublicCeasePatronizing := true} == true)

-- literature cease, lost election (P16): lost election within 12 months
#guard (publicityPermitted {requestsPublicCeasePatronizing := true, lostElectionWithin12Months := true} == false)

-- literature cease, other union certified (P16): another union certified
#guard (publicityPermitted {requestsPublicCeasePatronizing := true, otherUnionCertified := true} == false)

-- literature cease, union certified (P16): P16 conditions met; certification not required
#guard (publicityPermitted {requestsPublicCeasePatronizing := true, unionCurrentlyCertified := true} == true)

-- literature no cease, lost election (P14 P16): P16 limits only cease-patronizing publicity
#guard (publicityPermitted {lostElectionWithin12Months := true} == true)

-- picketing no cease, other union certified (P14 P15): P15 limits only cease-patronizing picketing
#guard (publicityPermitted {isPicketing := true, otherUnionCertified := true} == true)

end CaliforniaLaw.LAB.S1154

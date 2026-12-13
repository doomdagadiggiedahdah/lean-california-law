/-!
# Business and Professions Code § 17550.21

Status: **passed**

## The law

Stats. 2016, Ch. 517, Sec. 3 (AB 2106, 2015-16 session). In force from 2017-01-01.

**P01** Each filing pursuant to Section 17550.20 shall contain the following information:

**P02** (a) The name or names of the seller of travel, including the name under which the seller of travel is doing or intends to do business, if different from the name of the seller of travel.

**P03** (b) The seller of travel’s business form and place of organization and, if operating under a fictitious business name, the location where the fictitious name has been registered.

**P04** If the seller of travel does business in California from one or more locations in this state but does not maintain its principal place of business in this state, the
seller of travel shall state whether it meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1.

**P05** (c) The complete street address or addresses of all locations from which the seller of travel will be conducting business, including, but not limited to, locations at which telephone calls will be received from, or made to, passengers or other sellers of travel.

**P06** The statement shall designate which location is the principal place of business.

**P07** (d) The complete business and residential addresses and telephone numbers, the driver’s license number and state of issuance or equivalent personal identification, the social security number, and the date of birth of each owner and principal of the seller of travel. “Owner” means a person who owns or controls 10 percent or
more of the equity of, or otherwise has claim to 10 percent or more of the net income of, a seller of travel. “Principal” means an owner, an officer of a corporation, a general partner of a partnership, or a sole proprietor of a sole proprietorship.

**P08** (e) A statement as to whether the seller of travel, any owner, or principal, or any other seller of travel owned or managed by any owner or principal of the seller of travel, or the seller of travel itself has had entered against that person or entity any judgment, including a stipulated judgment, order, made a plea of nolo contendere, or been convicted of any criminal violation.

**P09** The statement shall identify the person, the court or administrative agency rendering the judgment, order, or conviction, the docket number of the matter, and the date of the judgment, order, or conviction; where the
judgment, order, or record of conviction is filed; and the nature of the case or judgment.

**P10** This subdivision does not require disclosure of marital dissolution, child support, or child custody proceedings.

**P11** (f) A copy of the travel certificates, if any, that are or will be sold, marketed, or distributed to any person or entity by the seller of travel.

**P12** (g) The seller of travel shall file with the Attorney General a signed and dated statement providing the following:

**P13** (1) The account number of each trust account required by this article.

**P14** (2) The name and address of each financial institution at which the seller of travel maintains a trust account required by this
article.

**P15** (3) Any registration number issued to the seller of travel by the Airline Reporting Corporation or the International Association of Travel Agents Network.

**P16** (4) A consent form consenting to the Attorney General, a district attorney, or their representatives obtaining directly from the Airlines Reporting Corporation, International Association of Travel Agents Network, a seller of transportation, provider of transportation, provider of travel services, and any financial institution where passenger funds have been deposited, any information related to an investigation of a seller of travel’s compliance with this section.

**P17** The consent form shall be provided by the Attorney General.

**P18** If a bond is maintained in lieu of the trust account, a copy of that bond shall be filed with the
Attorney General.

**P19** (h) A statement signed by each owner and principal granting permission to the office of the Attorney General to obtain from any financial institution or credit union at which any trust account required by Section 17550.15 is maintained, information relating to that trust account, as set forth in paragraph (2) of subdivision (f) of Section 17550.15.

**P20** (i) The name, address, and telephone number of each person described in subdivision (g) of Section 17550.20 with whom the seller of travel contracts.

**P21** (j) The name, address, and telephone number of the sole member or the sole shareholder of a limited liability company or “S” corporation described in subdivision (g) of Section 17550.20 with which the seller of travel contracts.

**P22** (k) If at the time of registration renewal, no change has occurred to the information provided in the last filed complete registration statement and the permission described in subdivision (h) has not expired, the seller of travel may, instead of filing a registration statement containing the information required by subdivisions (a) to (j), inclusive, file a statement attesting to the continued accuracy of the information in the last filed complete
registration statement.

**P23** The attestation shall be in a form specified by the Attorney General and verified as described in subdivision (l).

**P24** (l) The information required by this section shall be verified by a declaration signed and dated by each owner and principal of the seller of travel, or in the case of a registered seller of travel that does business in California, from one or more locations in California, and that meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1, by a duly authorized officer of the corporation, under penalty of perjury pursuant to the laws of the State of California.

**P25** The declaration shall specify the date and location of signing.

**P26** Upon reregistration by a previously registered seller of travel, the information required by this section may be verified by the chief executive officer of a
corporation, managing partner of a partnership, or manager of a limited liability company.

**P27** (m) The file number
assigned by the Secretary of State or the Franchise Tax Board to the seller of travel.
-/

/-!
## Choices made where the text is open

- (l) "each owner and principal": I counted each person who is an owner or principal once, since owners are principals by definition. Is that right?
- (l) The officer-verification case: I read the clause as replacing the per-person declarations with one declaration by a duly authorized officer when the seller meets the 17511.1(e)(16) requirement. Could it be read as adding to them?
- (P26) On reregistration, the chief executive officer, managing partner or manager "may" verify. I took this as an alternative that gives 1 declaration, chosen by the filer (the header flag). Does this alternative apply to the attestation in (k) too? I did not model that separately.
- Are the declarations in (l) needed for the attestation-only filing in (k)? P23 says the attestation is verified as in (l). I used the same count for both.
- I assumed `people` lists every person who might be an owner or principal. Persons who own through other entities, or "any other seller of travel owned or managed" by them, are not modelled. The header has no field for this.
- The header has no field for whether the seller is a corporation, partnership or sole proprietorship. A principal who is an officer of a corporation is taken from the person's flags.
- (k) "Renewal" and "no change" are given as facts. Who decides whether a change has occurred?
- Content requirements (a)-(j), (m) are not modelled because the header has no facts for them.
- Whether "owns or controls 10 percent or more of the equity" can be met by combining equity and net-income percentages below 10 each (e.g. 6% and 6%); not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P22 attestation replaces only (a)-(j). Nothing in the code shows that (m) is still required, but no function decides that.
- P24 officer-verification route is for a 'registered' seller that is a corporation ('officer of the corporation'). The single flag meetsSection17511_1Requirement cannot express a non-registered or non-corporate seller, which would still need one declaration from each owner and principal.
- P26 lets the CEO, managing partner or LLC manager verify. The flag verifiedByChiefOfficerOnReregistration combines 'is a reregistration' with the filer's choice, so the code does not check whether the seller was previously registered.
- the content requirements P02-P21 and P27 (names, addresses, judgments with the P10 family-law carve-out, trust accounts, bond, consent form, file number) are not modelled.
-/

namespace CaliforniaLaw.BPC.S17550_21

/-- One person connected to the seller of travel (P07). -/
structure Person where
  /-- Percent of the seller's equity the person owns or controls (P07). -/
  equityPercent : Nat := 0
  /-- Percent of the seller's net income the person has a claim to (P07). -/
  netIncomePercent : Nat := 0
  /-- The person is an officer of a corporation that is the seller (P07). -/
  isCorporateOfficer : Bool := false
  /-- The person is a general partner of a partnership that is the seller (P07). -/
  isGeneralPartner : Bool := false
  /-- The person is the sole proprietor of a sole proprietorship that is the seller (P07). -/
  isSoleProprietor : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a seller of travel's registration filing (P01-P27). -/
structure Case where
  /-- All persons who could be owners or principals of the seller (P07). An owner has 10 percent or more
  of equity or of net income; a principal is an owner, corporate officer, general partner or sole
  proprietor. -/
  people : List Person := []
  /-- The seller does business in California from locations in this state, and meets the requirements of
  paragraph (16) of subdivision (e) of Section 17511.1 (P24). -/
  meetsSection17511_1Requirement : Bool := false
  /-- The filing is a renewal of registration (P22). -/
  isRenewal : Bool := false
  /-- No change has occurred to the information in the last filed complete registration statement (P22). -/
  noChangeSinceLastCompleteStatement : Bool := false
  /-- The permission described in subdivision (h) has not expired (P22). -/
  permissionNotExpired : Bool := false
  /-- This is a reregistration by a previously registered seller, and the filer chooses to verify with
  the chief executive officer of a corporation, managing partner of a partnership, or manager of a
  limited liability company (P26). -/
  verifiedByChiefOfficerOnReregistration : Bool := false
  deriving DecidableEq, Repr

/-- "(k) If at the time of registration renewal, no change has occurred to the information provided in
the last filed complete registration statement and the permission described in subdivision (h) has not
expired, the seller of travel may, instead of filing a registration statement ..., file a statement
attesting to the continued accuracy ..." All three conditions are required ("and"). -/
def mayFileAttestationOnly (c : Case) : Bool :=
  c.isRenewal && c.noChangeSinceLastCompleteStatement && c.permissionNotExpired

/-- "'Owner' means a person who owns or controls 10 percent or more of the equity of, or otherwise has
claim to 10 percent or more of the net income of, a seller of travel." (P07) -/
def isOwner (p : Person) : Bool :=
  p.equityPercent ≥ 10 || p.netIncomePercent ≥ 10

/-- "'Principal' means an owner, an officer of a corporation, a general partner of a partnership, or a
sole proprietor of a sole proprietorship." (P07) -/
def isPrincipal (p : Person) : Bool :=
  isOwner p || p.isCorporateOfficer || p.isGeneralPartner || p.isSoleProprietor

/-- "(l) ... verified by a declaration signed and dated by each owner and principal of the seller of
travel, or in the case of a registered seller of travel that does business in California, from one or
more locations in California, and that meets the requirements of paragraph (16) ..., by a duly authorized
officer of the corporation ... Upon reregistration ..., the information ... may be verified by the chief
executive officer of a corporation, managing partner ..., or manager of a limited liability company."
Reading: 1 declaration in the officer or chief-officer cases; otherwise one per owner or principal
(owners are principals, so "owner or principal" = principal). -/
def declarationsRequired (c : Case) : Nat :=
  if c.meetsSection17511_1Requirement || c.verifiedByChiefOfficerOnReregistration then 1
  else (c.people.filter isPrincipal).length

-- Tests
#guard mayFileAttestationOnly { isRenewal := true, noChangeSinceLastCompleteStatement := true, permissionNotExpired := true }
#guard !mayFileAttestationOnly { isRenewal := false, noChangeSinceLastCompleteStatement := true, permissionNotExpired := true }
#guard !mayFileAttestationOnly { isRenewal := true, noChangeSinceLastCompleteStatement := false, permissionNotExpired := true }
#guard !mayFileAttestationOnly { isRenewal := true, noChangeSinceLastCompleteStatement := true, permissionNotExpired := false }
#guard isOwner { equityPercent := 10 }
#guard !isOwner { equityPercent := 9, netIncomePercent := 9 }
#guard isOwner { netIncomePercent := 10 }
#guard !isPrincipal { equityPercent := 9 }
#guard isPrincipal { isGeneralPartner := true }
#guard declarationsRequired { people := [{ equityPercent := 10 }, { equityPercent := 9 }, { isCorporateOfficer := true }] } == 2
#guard declarationsRequired { people := [{ equityPercent := 10 }, { isSoleProprietor := true }], meetsSection17511_1Requirement := true } == 1
#guard declarationsRequired { people := [{ equityPercent := 10 }, { isSoleProprietor := true }], verifiedByChiefOfficerOnReregistration := true } == 1
#guard declarationsRequired { people := [] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- renewal, no change, permission live (P22): all three conditions met
#guard (mayFileAttestationOnly {isRenewal := true, noChangeSinceLastCompleteStatement := true, permissionNotExpired := true} == true)

-- not a renewal (P22): only at time of registration renewal
#guard (mayFileAttestationOnly {noChangeSinceLastCompleteStatement := true, permissionNotExpired := true} == false)

-- information changed (P22): a change occurred
#guard (mayFileAttestationOnly {isRenewal := true, permissionNotExpired := true} == false)

-- permission expired (P22): subdivision (h) permission expired
#guard (mayFileAttestationOnly {isRenewal := true, noChangeSinceLastCompleteStatement := true} == false)

-- nothing (P22): no condition met
#guard (mayFileAttestationOnly {} == false)

-- owner at exactly 10% equity (P07 P24): 10 percent or more is an owner
#guard (declarationsRequired {people := [{equityPercent := 10}]} == 1)

-- 9% equity only (P07 P24): below 10 percent and no principal role
#guard (declarationsRequired {people := [{equityPercent := 9}]} == 0)

-- 11% equity (P07 P24): owner
#guard (declarationsRequired {people := [{equityPercent := 11}]} == 1)

-- 9% equity but 10% net income (P07 P24): otherwise has claim to 10 percent or more of net income
#guard (declarationsRequired {people := [{equityPercent := 9, netIncomePercent := 10}]} == 1)

-- 9% net income only (P07 P24): not owner, not principal
#guard (declarationsRequired {people := [{netIncomePercent := 9}]} == 0)

-- officer with no equity (P07 P24): officer is a principal
#guard (declarationsRequired {people := [{isCorporateOfficer := true}]} == 1)

-- owner who is also officer counted once (P07 P24): one declaration by each person who is owner or principal
#guard (declarationsRequired {people := [{equityPercent := 50, isCorporateOfficer := true}]} == 1)

-- general partner, sole proprietor, 5% holder (P07 P24): general partner and sole proprietor are principals; 5% holder is neither
#guard (declarationsRequired {people := [{isGeneralPartner := true}, {isSoleProprietor := true}, {equityPercent := 5}]} == 2)

-- three principals (P07 P24): two owners and an officer
#guard (declarationsRequired {people := [{equityPercent := 30}, {netIncomePercent := 15}, {isCorporateOfficer := true}]} == 3)

-- meets 17511.1 requirement (P24): a duly authorized officer verifies
#guard (declarationsRequired {people := [{equityPercent := 30}, {netIncomePercent := 15}, {isCorporateOfficer := true}], meetsSection17511_1Requirement := true} == 1)

-- reregistration verified by chief officer (P26): may be verified by the CEO / managing partner / manager
#guard (declarationsRequired {people := [{equityPercent := 30}, {netIncomePercent := 15}, {isCorporateOfficer := true}], verifiedByChiefOfficerOnReregistration := true} == 1)

-- no people (P24): one for each owner and principal; none listed
#guard (declarationsRequired {} == 0)

end CaliforniaLaw.BPC.S17550_21

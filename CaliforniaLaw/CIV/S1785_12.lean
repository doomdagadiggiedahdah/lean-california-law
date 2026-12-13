/-!
# Civil Code § 1785.12

Status: **passed**

## The law

Stats. 2024, Ch. 846, Sec. 2 (AB 2935, 2023-24 session). In force from 2025-01-01.

**P01** (a) Notwithstanding the provisions of Section 1785.11, a consumer credit reporting agency may furnish to a governmental agency a consumer’s name, address, former address, places of employment, or former places of employment.

**P02** (b) If a request received pursuant to subdivision (a) of Section 10618.6 of the Welfare and Institutions Code indicates that the protected consumer who has been placed in a foster care setting has a consumer credit history, any information that appears on the protected consumer’s credit report shall be promptly blocked and not reported, in the same manner set forth in subdivision (k) of Section 1785.16 as if the agency had received a police report pursuant to Section 530.5 of the Penal Code.

**P03** The credit reporting agency shall also comply with
subdivisions (k) and (l) of Section 1785.16, regarding the protected consumer who has been placed in a foster care setting.
-/

/-!
## Choices made where the text is open

- Does P01 permit furnishing only the listed items, or may the agency also furnish them as part of a larger report? I read it as permitting each listed item on its own.
- "Any information that appears on the protected consumer's credit report shall be promptly blocked": "promptly" has no number of days, so no timing is modelled.
- The block in P02 needs a request under WIC 10618.6(a) that indicates both foster care placement and a credit history; I required all three facts.
-/

/-!
## Points a checker marked as unclear or missing

- The duties under P03 (comply with 1785.16(k) and (l)) and the 'promptly' and 'in the same manner as 1785.16(k)' parts of P02 are not modelled. The code models only whether blocking is required.
-/

namespace CaliforniaLaw.CIV.S1785_12

/-- A kind of consumer information (P01). -/
inductive InfoKind where
  /-- Consumer's name (P01). -/
  | name
  /-- Current address (P01). -/
  | address
  /-- Former address (P01). -/
  | formerAddress
  /-- Current place of employment (P01). -/
  | placeOfEmployment
  /-- Former place of employment (P01). -/
  | formerPlaceOfEmployment
  /-- Any other information in the consumer's file (not listed in P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a consumer credit reporting agency's request (P01-P03). -/
structure Case where
  /-- The requester is a governmental agency (P01). -/
  requesterIsGovernmentalAgency : Bool := false
  /-- The kind of information requested (P01). -/
  infoRequested : InfoKind := InfoKind.other
  /-- The request was received under Welfare and Institutions Code Section 10618.6(a) (P02). -/
  requestUnderWIC10618_6a : Bool := false
  /-- The request indicates the protected consumer has been placed in a foster care setting (P02). -/
  protectedConsumerInFosterCare : Bool := false
  /-- The request indicates the protected consumer has a consumer credit history (P02). -/
  indicatesCreditHistory : Bool := false
  deriving DecidableEq, Repr

/- (a) "Notwithstanding the provisions of Section 1785.11, a consumer credit reporting agency may
   furnish to a governmental agency a consumer's name, address, former address, places of
   employment, or former places of employment."
   Reading: "or" is a list; each listed kind may be furnished on its own. -/
/-- True if the agency may furnish the requested information to the requester under P01, despite Section 1785.11. It does NOT cover other permitted disclosures. -/
def mayFurnishToGovernment (c : Case) : Bool :=
  c.requesterIsGovernmentalAgency &&
    (match c.infoRequested with
     | InfoKind.other => false
     | _ => true)

/- (b) "If a request received pursuant to subdivision (a) of Section 10618.6 of the Welfare and
   Institutions Code indicates that the protected consumer who has been placed in a foster care
   setting has a consumer credit history, any information that appears on the protected
   consumer's credit report shall be promptly blocked and not reported" -/
/-- True if the information on the protected consumer's credit report must be promptly blocked and not reported under P02. It does NOT cover the duties under Section 1785.16(k) and (l) that P03 adds. -/
def mustBlockReport (c : Case) : Bool :=
  c.requestUnderWIC10618_6a && c.protectedConsumerInFosterCare && c.indicatesCreditHistory

-- Tests
#guard mayFurnishToGovernment {} = false
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := true } = false
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := true, infoRequested := InfoKind.name } = true
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := true, infoRequested := InfoKind.address } = true
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := true, infoRequested := InfoKind.formerAddress } = true
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := true, infoRequested := InfoKind.placeOfEmployment } = true
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := true, infoRequested := InfoKind.formerPlaceOfEmployment } = true
#guard mayFurnishToGovernment { requesterIsGovernmentalAgency := false, infoRequested := InfoKind.name } = false
#guard mustBlockReport {} = false
#guard mustBlockReport { requestUnderWIC10618_6a := true, protectedConsumerInFosterCare := true,indicatesCreditHistory := true } = true
#guard mustBlockReport { requestUnderWIC10618_6a := true, protectedConsumerInFosterCare := true } = false
#guard mustBlockReport { requestUnderWIC10618_6a := true, indicatesCreditHistory := true } = false
#guard mustBlockReport { protectedConsumerInFosterCare := true, indicatesCreditHistory := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- government asks for name (P01): name is listed
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.name} == true)

-- government asks for address (P01): address listed
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.address} == true)

-- government asks for former address (P01): former address listed
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.formerAddress} == true)

-- government asks for employer (P01): places of employment listed
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.placeOfEmployment} == true)

-- government asks for former employer (P01): former places of employment listed
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.formerPlaceOfEmployment} == true)

-- government asks for other info (P01): not in list
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.other} == false)

-- non-government asks for name (P01): only to a governmental agency
#guard (mayFurnishToGovernment {requesterIsGovernmentalAgency := false, infoRequested := InfoKind.name} == false)

-- foster care request with credit history (P02): all conditions met; must block
#guard (mustBlockReport {requestUnderWIC10618_6a := true, protectedConsumerInFosterCare := true, indicatesCreditHistory := true} == true)

-- no credit history indicated (P02): needs credit history
#guard (mustBlockReport {requestUnderWIC10618_6a := true, protectedConsumerInFosterCare := true, indicatesCreditHistory := false} == false)

-- not under WIC 10618.6(a) (P02): must be such a request
#guard (mustBlockReport {requestUnderWIC10618_6a := false, protectedConsumerInFosterCare := true, indicatesCreditHistory := true} == false)

-- not in foster care (P02): foster care placement required
#guard (mustBlockReport {requestUnderWIC10618_6a := true, protectedConsumerInFosterCare := false, indicatesCreditHistory := true} == false)

-- government name request, no foster facts (P01 P02): P01 request does not trigger blocking
#guard (mustBlockReport {requesterIsGovernmentalAgency := true, infoRequested := InfoKind.name} == false)

-- nothing set (P01 P02): not government, other info
#guard (mayFurnishToGovernment {} == false)

end CaliforniaLaw.CIV.S1785_12

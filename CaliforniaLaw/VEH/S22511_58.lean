/-!
# Vehicle Code § 22511.58

Status: **passed**

## The law

Stats. 1996, Ch. 1033, Sec. 2 (SB 1498, 1995-96 session). In force from 1997-01-01.

**P01** (a) Upon a request to the department by a local public law enforcement agency or local agency responsible for the administration or enforcement of parking regulations, the department shall make available to the requesting agency any information contained in a physician’s certificate submitted to the department as part of the application for a disabled person’s parking privileges, substantiating the disability of a person applying for or who has been issued a parking placard pursuant to Section 22511.55.

**P02** The department shall not provide the
information specified in this subdivision to any private or other third-party parking citation processing agency.

**P03** (b) Local authorities may establish a review board or panel, which shall include a qualified physician or medical authority, for purposes of reviewing information contained in the applications for special parking privileges and the certification of qualifying disabilities for persons residing within the jurisdiction of the local authority.

**P04** Any findings or determinations by a review board or panel under this section indicating that an application or certification is fraudulent or lacks proper certification may be transmitted to the department or other appropriate authorities for further review and investigation.
-/

/-!
## Choices made where the text is open

- P02 bars giving the information to a private or other third-party citation processor. Does that bar still apply when a local agency has hired the processor and the request comes through it? I treat the requester as whoever actually asks.
- The header has no field for whether the request actually came "to the department". I treat that as true.
- Subdivision (b), local review boards, is not modelled. It is permissive and the header excludes it.
-/

/-!
## Points a checker marked as unclear or missing

- Whether a request was actually made is not a separate field; the requester's identity implies it.
- Subdivision (b) is not modeled: the optional local review board, which must include a qualified physician or medical authority, and the permissive transmission of its findings under P04. It does not affect mustProvide.
-/

namespace CaliforniaLaw.VEH.S22511_58

/-- Who is asking the department for information (P01, P02). -/
inductive Requester where
  /-- A local public law enforcement agency (P01). -/
  | localLawEnforcement
  /-- A local agency responsible for administering or enforcing parking regulations (P01). -/
  | localParkingAgency
  /-- A private or other third-party parking citation processing agency (P02). -/
  | privateCitationProcessor
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- A request to the department for disabled parking information (P01, P02). -/
structure Case where
  /-- Who is requesting (P01, P02). -/
  requester : Requester := Requester.other
  /-- The information sought is contained in a physician's certificate submitted to the
  department with an application for disabled person's parking privileges, substantiating
  the disability of a person who applied for or was issued a placard under Section 22511.55 (P01). -/
  isPhysicianCertificateInfo : Bool := false
  deriving DecidableEq, Repr

/-- Whether the department shall make the requested information available to the requester
(P01, P02). True only for a local law enforcement or local parking agency asking for
physician-certificate information; false for private citation processors and others.
Does NOT cover local review boards (subdivision (b)) or other information. -/
/- "Upon a request to the department by a local public law enforcement agency or local agency
responsible for the administration or enforcement of parking regulations, the department shall
make available to the requesting agency any information contained in a physician's
certificate ... The department shall not provide the information specified in this subdivision
to any private or other third-party parking citation processing agency." -/
def mustProvide (c : Case) : Bool :=
  c.isPhysicianCertificateInfo &&
    (match c.requester with
     | Requester.localLawEnforcement => true
     | Requester.localParkingAgency => true
     | Requester.privateCitationProcessor => false
     | Requester.other => false)

#guard mustProvide { requester := Requester.localLawEnforcement, isPhysicianCertificateInfo := true } == true
#guard mustProvide { requester := Requester.localParkingAgency, isPhysicianCertificateInfo := true } == true
#guard mustProvide { requester := Requester.privateCitationProcessor, isPhysicianCertificateInfo := true } == false
#guard mustProvide { requester := Requester.other, isPhysicianCertificateInfo := true } == false
#guard mustProvide { requester := Requester.localLawEnforcement, isPhysicianCertificateInfo := false } == false
#guard mustProvide { requester := Requester.localParkingAgency, isPhysicianCertificateInfo := false } == false
#guard mustProvide { requester := Requester.privateCitationProcessor, isPhysicianCertificateInfo := false } == false
#guard mustProvide {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- law enforcement, certificate info (P01): local law enforcement agency request
#guard (mustProvide {requester := Requester.localLawEnforcement, isPhysicianCertificateInfo := true} == true)

-- parking agency, certificate info (P01): local parking agency request
#guard (mustProvide {requester := Requester.localParkingAgency, isPhysicianCertificateInfo := true} == true)

-- private processor, certificate info (P02): shall not provide to private processors
#guard (mustProvide {requester := Requester.privateCitationProcessor, isPhysicianCertificateInfo := true} == false)

-- other requester, certificate info (P01): not a listed requester
#guard (mustProvide {requester := Requester.other, isPhysicianCertificateInfo := true} == false)

-- law enforcement, other info (P01): only physician certificate info
#guard (mustProvide {requester := Requester.localLawEnforcement, isPhysicianCertificateInfo := false} == false)

-- parking agency, other info (P01): only physician certificate info
#guard (mustProvide {requester := Requester.localParkingAgency, isPhysicianCertificateInfo := false} == false)

-- private processor, other info (P01 P02): neither
#guard (mustProvide {requester := Requester.privateCitationProcessor, isPhysicianCertificateInfo := false} == false)

-- other, other info (P01): neither
#guard (mustProvide {requester := Requester.other, isPhysicianCertificateInfo := false} == false)

-- default (P01): other requester, no certificate info
#guard (mustProvide {} == false)

-- decide law enforcement (P01): listed requester
#guard (decide (mustProvide {requester := Requester.localLawEnforcement, isPhysicianCertificateInfo := true} = true))

-- decide private processor (P02): barred
#guard (decide (mustProvide {requester := Requester.privateCitationProcessor, isPhysicianCertificateInfo := true} = false))

-- parking vs private differ (P01 P02): local agency yes, private processor no
#guard (mustProvide {requester := Requester.localParkingAgency, isPhysicianCertificateInfo := true} != mustProvide {requester := Requester.privateCitationProcessor, isPhysicianCertificateInfo := true})

end CaliforniaLaw.VEH.S22511_58

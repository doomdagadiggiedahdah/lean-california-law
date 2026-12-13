/-!
# Code of Civil Procedure § 488.425

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** If a vehicle or vessel is attached and a certificate of ownership has been issued by the Department of Motor Vehicles for the vehicle or vessel and the certificate of ownership is still in effect, or if a mobilehome or commercial coach is attached and a certificate of title has been issued by the Department of Housing and Community Development for the mobilehome or commercial coach and the certificate of title is still in effect, the levying officer shall comply with Section 700.090.
-/

/-!
## Points a checker marked as unclear or missing

- No fact records whether the property was actually attached. The model assumes attachment, so it would answer true for property that was never attached.
-/

namespace CaliforniaLaw.CCP.S488_425

/-- Kind of property attached. -/
inductive PropKind where
  /-- A vehicle (P01). -/
  | vehicle
  /-- A vessel (P01). -/
  | vessel
  /-- A mobilehome (P01). -/
  | mobilehome
  /-- A commercial coach (P01). -/
  | commercialCoach
  /-- Any other property. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an attachment. -/
structure Case where
  /-- Kind of property attached (P01). -/
  kind : PropKind := .other
  /-- A DMV certificate of ownership has been issued for the vehicle or vessel (P01). -/
  dmvCertIssued : Bool := false
  /-- That DMV certificate is still in effect (P01). -/
  dmvCertInEffect : Bool := false
  /-- An HCD certificate of title has been issued for the mobilehome or commercial coach (P01). -/
  hcdTitleIssued : Bool := false
  /-- That HCD certificate of title is still in effect (P01). -/
  hcdTitleInEffect : Bool := false
  deriving DecidableEq, Repr

/-- True if the levying officer must comply with Section 700.090 under this section.
False means this section does not require it (other sections might). -/
-- "If a vehicle or vessel is attached and a certificate of ownership has been issued by the Department of
-- Motor Vehicles ... and the certificate of ownership is still in effect, or if a mobilehome or commercial
-- coach is attached and a certificate of title has been issued by the Department of Housing and Community
-- Development ... and the certificate of title is still in effect, the levying officer shall comply with Section 700.090."
def mustComplyWith700090 (c : Case) : Bool :=
  ((c.kind == .vehicle || c.kind == .vessel) && c.dmvCertIssued && c.dmvCertInEffect) ||
  ((c.kind == .mobilehome || c.kind == .commercialCoach) && c.hcdTitleIssued && c.hcdTitleInEffect)

#guard mustComplyWith700090 { kind := .vehicle, dmvCertIssued := true, dmvCertInEffect := true } = true
#guard mustComplyWith700090 { kind := .vessel, dmvCertIssued := true, dmvCertInEffect := true } = true
#guard mustComplyWith700090 { kind := .vehicle, dmvCertIssued := true, dmvCertInEffect := false } = false
#guard mustComplyWith700090 { kind := .vehicle, dmvCertIssued := false, dmvCertInEffect := true } = false
#guard mustComplyWith700090 { kind := .mobilehome, hcdTitleIssued := true, hcdTitleInEffect := true } = true
#guard mustComplyWith700090 { kind := .commercialCoach, hcdTitleIssued := true, hcdTitleInEffect := true } = true
#guard mustComplyWith700090 { kind := .mobilehome, hcdTitleIssued := true, hcdTitleInEffect := false } = false
#guard mustComplyWith700090 { kind := .vehicle, hcdTitleIssued := true, hcdTitleInEffect := true } = false
#guard mustComplyWith700090 { kind := .mobilehome, dmvCertIssued := true, dmvCertInEffect := true } = false
#guard mustComplyWith700090 { kind := .other, dmvCertIssued := true, dmvCertInEffect := true, hcdTitleIssued := true, hcdTitleInEffect := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vehicle with DMV cert in effect (P01): vehicle, certificate issued and in effect
#guard (mustComplyWith700090 {kind := PropKind.vehicle, dmvCertIssued := true, dmvCertInEffect := true} == true)

-- vessel with DMV cert in effect (P01): vessel, certificate issued and in effect
#guard (mustComplyWith700090 {kind := PropKind.vessel, dmvCertIssued := true, dmvCertInEffect := true} == true)

-- vehicle cert no longer in effect (P01): certificate must still be in effect
#guard (mustComplyWith700090 {kind := PropKind.vehicle, dmvCertIssued := true, dmvCertInEffect := false} == false)

-- vessel no cert issued (P01): no certificate issued
#guard (mustComplyWith700090 {kind := PropKind.vessel} == false)

-- vehicle with only HCD title (P01): vehicle needs DMV certificate
#guard (mustComplyWith700090 {kind := PropKind.vehicle, hcdTitleIssued := true, hcdTitleInEffect := true} == false)

-- mobilehome with HCD title in effect (P01): mobilehome title issued and in effect
#guard (mustComplyWith700090 {kind := PropKind.mobilehome, hcdTitleIssued := true, hcdTitleInEffect := true} == true)

-- commercial coach with HCD title in effect (P01): commercial coach title issued and in effect
#guard (mustComplyWith700090 {kind := PropKind.commercialCoach, hcdTitleIssued := true, hcdTitleInEffect := true} == true)

-- mobilehome title not in effect (P01): title must still be in effect
#guard (mustComplyWith700090 {kind := PropKind.mobilehome, hcdTitleIssued := true, hcdTitleInEffect := false} == false)

-- commercial coach no title (P01): no title issued
#guard (mustComplyWith700090 {kind := PropKind.commercialCoach} == false)

-- mobilehome with only DMV cert (P01): mobilehome needs HCD title
#guard (mustComplyWith700090 {kind := PropKind.mobilehome, dmvCertIssued := true, dmvCertInEffect := true} == false)

-- other property with everything (P01): not a listed kind of property
#guard (mustComplyWith700090 {kind := PropKind.other, dmvCertIssued := true, dmvCertInEffect := true, hcdTitleIssued := true, hcdTitleInEffect := true} == false)

-- vessel with both documents (P01): DMV condition met
#guard (mustComplyWith700090 {kind := PropKind.vessel, dmvCertIssued := true, dmvCertInEffect := true, hcdTitleIssued := true, hcdTitleInEffect := true} == true)

-- commercial coach DMV cert only (P01): HCD title not in effect
#guard (mustComplyWith700090 {kind := PropKind.commercialCoach, dmvCertIssued := true, dmvCertInEffect := true, hcdTitleIssued := true, hcdTitleInEffect := false} == false)

end CaliforniaLaw.CCP.S488_425

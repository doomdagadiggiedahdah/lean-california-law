/-!
# Code of Civil Procedure § 415.46

Status: **passed**

## The law

Stats. 2014, Ch. 913, Sec. 7 (AB 2747, 2013-14 session). In force from 2015-01-01.

**P01** (a) In addition to the service of a summons and complaint in an action for unlawful detainer upon a tenant and subtenant, if any, as prescribed by this article, a prejudgment claim of right to possession may also be served on any person who appears to be or who may claim to have occupied the premises at the time of the filing of the action.

**P02** Service upon occupants shall be made
pursuant to subdivision (c) by serving a copy of a prejudgment claim of right to possession, as specified in subdivision (f), attached to a copy of the summons and complaint at the same time service is made upon the tenant and subtenant, if any.

**P03** (b) Service of the prejudgment claim of right to possession in this manner shall be effected by a marshal, sheriff, or registered process server.

**P04** (c) (1) When serving the summons and complaint upon a tenant and subtenant, if any, the marshal, sheriff, or registered process server shall make a reasonably diligent effort to ascertain whether there are other adult occupants of the premises who are not named in the summons and complaint by inquiring of the person or persons who are being personally served, or any person of suitable age and discretion who appears to reside upon the premises, whether there are other
occupants of the premises.

**P05** (2) If the identity of such an occupant is disclosed to the officer or process server and the occupant is present at the premises, the officer or process server shall serve that occupant with a copy of the prejudgment claim of right to possession attached to a copy of the summons and complaint.

**P06** If personal service cannot be made upon that occupant at that time, service may be effected by leaving a copy of a prejudgment claim of right to possession attached to a copy of the summons and complaint addressed to that occupant with a person of suitable age and discretion at the premises, affixing the same so that it is not readily removable in a conspicuous place on the premises in a manner most likely to give actual notice to that occupant, and sending the same addressed to that occupant by first-class mail.

**P07** (3) In addition to the service on an identified
occupant, or if no occupant is disclosed to the officer or process server, or if substituted service is made upon the tenant and subtenant, if any, the officer or process server shall serve a prejudgment claim of right to possession for all other persons who may claim to occupy the premises at the time of the filing of the action by leaving a copy of a prejudgment claim of right to possession attached to a copy of the summons and complaint at the premises at the same time service is made upon the tenant and subtenant, if any, affixing the same so that it is not readily removable in a conspicuous place on the premises so that it is likely to give actual notice to an occupant, and sending the same addressed to “all occupants in care of the named tenant” to the premises by first-class mail.

**P08** (4) The person serving process shall state the date of service on the prejudgment claim of right to possession form.

**P09** However, the absence of the date of
service on the prejudgment claim of right to possession does not invalidate the claim.

**P10** (d) Proof of service under this section shall be filed with the court and shall include a statement that service was made pursuant to this section.

**P11** Service on occupants in accordance with this section shall not alter or affect service upon the tenant or subtenant, if any.

**P12** (e) (1) If an owner or his or her agent has directed and obtained service of a prejudgment claim of right to possession in accordance with this section, no occupant of the premises, whether or not that occupant is named in the judgment for possession, may object to the enforcement of that judgment as prescribed in Section 1174.3.

**P13** (2) In any action for unlawful detainer resulting from a foreclosure sale of a rental housing unit pursuant to
Section 1161a, paragraph (1) shall not limit the right of any tenant or subtenant of the property to file a prejudgment claim of right of possession pursuant to subdivision (a) of Section 1174.25 at any time before judgment, or to object to enforcement of a judgment for possession as prescribed in Section 1174.3, regardless of whether the tenant or subtenant was served with a prejudgment claim of right to possession.

**P14** (f) The prejudgment claim of right to possession shall be made on the following form:
* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
NOTICE OF INCOMPLETE TEXT:

**P15** The Prejudgment Claim of
Right to Possession form appears in the published chaptered
bill.

**P16** See Sec. 7, Chapter 913 (pp. 73–76), Statutes of 2014.
* * * * * * * * * * * * * * * * * * * * * * * * *
* * * * * * * * * *
-/

/-!
## Choices made where the text is open

- (d) says proof of service "shall be filed" with a statement but not what a failure does. I did not make it affect serviceValid or barredFromObjecting. Please decide whether it should.
- (c)(3) all-occupants posting and mailing is required in every case, even when an identified occupant was served ("in addition to the service on an identified occupant, or if no occupant is disclosed"). I treat it as always required.
- P01: I did not require occupantAtFiling in serviceValid, because the header's description of the output does not list it.
- (e)(1) bars "no occupant"; I apply the bar to anyone except a tenant or subtenant in a foreclosure-sale action. A tenant or subtenant who is not in a foreclosure action is barred like any occupant.
- (e)(1) needs service "in accordance with this section"; I use serviceValid for that, so a missing date does not stop the bar, but a failure to file proof does not either.
- The form text in (f) is not in the file; nothing is modelled for it.
- Effect on validity or on the P12 bar of failing to file proof of service (P10); the section does not say.
- Whether occupantAtFiling = false affects validity of service; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P10 — the code does not treat failure to file proof of service as making service not 'in accordance with this section' for the P12 bar; the text does not say, so this is a fair reading.
- P12 bars 'any occupant of the premises'; the code applies the bar regardless of the occupantAtFiling fact. An occupant who arrived after filing is still literally an 'occupant', so ignoring that field is defensible.
- An occupant disclosed but not present at the premises (P05 requires both) — the section does not say how such a person is served beyond P07; the facts merge disclosure and presence into one Bool.
- P13 also preserves a foreclosure tenant's right to file a prejudgment claim under 1174.25 before judgment; not modeled.
-/

namespace CaliforniaLaw.CCP.S415_46

/-- Who carried out service (P03). -/
inductive Server where
  /-- A marshal. -/
  | marshal
  /-- A sheriff. -/
  | sheriff
  /-- A registered process server. -/
  | registeredProcessServer
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Service of a prejudgment claim of right to possession on occupants in an unlawful detainer (CCP 415.46). -/
structure Case where
  /-- P03: who served the claim. -/
  server : Server := Server.sheriff
  /-- P02: the claim was served attached to the summons and complaint, at the same time as service on the tenant/subtenant. -/
  servedWithSummonsAtSameTime : Bool := true
  /-- P01: the person appears to be or may claim to have occupied the premises at filing. -/
  occupantAtFiling : Bool := true
  /-- P04 (c)(1): the server made a reasonably diligent effort to find other adult occupants by asking the persons served or a suitable person on the premises. -/
  diligentInquiryMade : Bool := true
  /-- P05 (c)(2): an unnamed occupant's identity was disclosed to the server and that occupant was present at the premises. -/
  identifiedOccupantDisclosedAndPresent : Bool := false
  /-- P05-P06 (c)(2): that identified occupant was served personally, or else by leaving a copy with a person of suitable age and discretion, affixing it conspicuously and not readily removable, and first-class mailing it to that occupant. True if not applicable. -/
  identifiedOccupantServedProperly : Bool := true
  /-- P07 (c)(3): a copy for all other persons was left attached to the summons and complaint at the premises, affixed conspicuously so as not readily removable, and mailed first class to "all occupants in care of the named tenant", at the same time as service on the tenant/subtenant. -/
  allOccupantsCopyPostedAndMailed : Bool := true
  /-- P08-P09: the server stated the date of service on the form. A missing date does not invalidate. -/
  dateStated : Bool := true
  /-- P10 (d): proof of service was filed with the court including a statement that service was made under this section. The section does not say what a failure to file does. -/
  proofOfServiceFiledWithStatement : Bool := true
  /-- P12: an owner or the owner's agent directed and obtained service of a prejudgment claim of right to possession (whether or not done correctly; correctness is carried by the fields above). -/
  ownerDirectedAndObtainedService : Bool := false
  /-- P13: the action results from a foreclosure sale of a rental housing unit under Section 1161a. -/
  foreclosureSaleAction : Bool := false
  /-- P13: the person is a tenant or subtenant of the property. -/
  isTenantOrSubtenant : Bool := false
  deriving DecidableEq, Repr

/-- Whether the service was effected in accordance with this section (true = yes): server a marshal, sheriff or registered process server (P03), served with summons and complaint at the same time (P02), inquiry made (P04), identified occupant served properly if any (P05-P06), and all-occupants copy posted and mailed (P07). A missing date alone does not invalidate (P09). Does not decide the effect of failing to file proof (P10). -/
/- "Service of the prejudgment claim of right to possession in this manner shall be effected by a marshal, sheriff, or registered process server."; served "attached to a copy of the summons and complaint at the same time service is made upon the tenant and subtenant"; "the absence of the date of service on the prejudgment claim of right to possession does not invalidate the claim." -/
def serviceValid (c : Case) : Bool :=
  (c.server == Server.marshal || c.server == Server.sheriff
    || c.server == Server.registeredProcessServer)
  && c.servedWithSummonsAtSameTime
  && c.diligentInquiryMade
  && (!c.identifiedOccupantDisclosedAndPresent || c.identifiedOccupantServedProperly)
  && c.allOccupantsCopyPostedAndMailed

/-- Whether this person is barred from objecting to enforcement of the possession judgment under Section 1174.3 by P12-P13 (true = barred): the owner or agent directed and obtained service in accordance with this section, except a tenant or subtenant in a foreclosure-sale action under P13 is never barred by it. Does not cover other grounds. -/
/- "If an owner or his or her agent has directed and obtained service of a prejudgment claim of right to possession in accordance with this section, no occupant of the premises ... may object to the enforcement of that judgment as prescribed in Section 1174.3." and (e)(2): in a foreclosure-sale action paragraph (1) "shall not limit the right of any tenant or subtenant ... to object to enforcement of a judgment for possession ..., regardless of whether the tenant or subtenant was served" -/
def barredFromObjecting (c : Case) : Bool :=
  c.ownerDirectedAndObtainedService && serviceValid c
    && !(c.foreclosureSaleAction && c.isTenantOrSubtenant)

-- Tests
#guard serviceValid {} == true
#guard serviceValid { server := Server.other } == false
#guard serviceValid { server := Server.marshal } == true
#guard serviceValid { server := Server.registeredProcessServer } == true
#guard serviceValid { servedWithSummonsAtSameTime := false } == false
#guard serviceValid { diligentInquiryMade := false } == false
#guard serviceValid { allOccupantsCopyPostedAndMailed := false } == false
#guard serviceValid { identifiedOccupantDisclosedAndPresent := true, identifiedOccupantServedProperly := false } == false
#guard serviceValid { identifiedOccupantDisclosedAndPresent := true, identifiedOccupantServedProperly := true } == true
#guard serviceValid { dateStated := false } == true
#guard serviceValid { proofOfServiceFiledWithStatement := false } == true
#guard barredFromObjecting { ownerDirectedAndObtainedService := true } == true
#guard barredFromObjecting { ownerDirectedAndObtainedService := false } == false
#guard barredFromObjecting { ownerDirectedAndObtainedService := true, server := Server.other } == false
#guard barredFromObjecting { ownerDirectedAndObtainedService := true, foreclosureSaleAction := true, isTenantOrSubtenant := true } == false
#guard barredFromObjecting { ownerDirectedAndObtainedService := true, foreclosureSaleAction := true, isTenantOrSubtenant := false } == true
#guard barredFromObjecting { ownerDirectedAndObtainedService := true, foreclosureSaleAction := false, isTenantOrSubtenant := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sheriff proper service (P02 P03 P04 P07): all steps done by sheriff
#guard (serviceValid {} == true)

-- marshal (P03): marshal allowed
#guard (serviceValid { server := Server.marshal } == true)

-- registered process server (P03): allowed
#guard (serviceValid { server := Server.registeredProcessServer } == true)

-- other server (P03): not marshal, sheriff, or RPS
#guard (serviceValid { server := Server.other } == false)

-- not served with summons at same time (P02): must be attached and simultaneous
#guard (serviceValid { servedWithSummonsAtSameTime := false } == false)

-- no inquiry (P04): shall make diligent effort
#guard (serviceValid { diligentInquiryMade := false } == false)

-- identified occupant not served (P05 P06): shall serve that occupant
#guard (serviceValid { identifiedOccupantDisclosedAndPresent := true, identifiedOccupantServedProperly := false } == false)

-- identified occupant served (P05 P06): served
#guard (serviceValid { identifiedOccupantDisclosedAndPresent := true, identifiedOccupantServedProperly := true } == true)

-- all-occupants copy missing (P07): shall post and mail
#guard (serviceValid { allOccupantsCopyPostedAndMailed := false } == false)

-- date missing (P08 P09): missing date does not invalidate
#guard (serviceValid { dateStated := false } == true)

-- owner obtained valid service bars objection (P12): no occupant may object
#guard (barredFromObjecting { ownerDirectedAndObtainedService := true } == true)

-- owner did not obtain service (P12): no bar
#guard (barredFromObjecting { ownerDirectedAndObtainedService := false } == false)

-- service by wrong server (P03 P12): not in accordance with section
#guard (barredFromObjecting { ownerDirectedAndObtainedService := true, server := Server.other } == false)

-- foreclosure tenant (P13): P13 preserves tenant's right
#guard (barredFromObjecting { ownerDirectedAndObtainedService := true, foreclosureSaleAction := true, isTenantOrSubtenant := true } == false)

-- foreclosure non-tenant occupant (P12 P13): P13 only protects tenants/subtenants
#guard (barredFromObjecting { ownerDirectedAndObtainedService := true, foreclosureSaleAction := true, isTenantOrSubtenant := false } == true)

-- tenant without foreclosure (P12 P13): P13 only for foreclosure actions
#guard (barredFromObjecting { ownerDirectedAndObtainedService := true, foreclosureSaleAction := false, isTenantOrSubtenant := true } == true)

-- missing date still bars (P09 P12): date absence does not invalidate
#guard (barredFromObjecting { ownerDirectedAndObtainedService := true, dateStated := false } == true)

end CaliforniaLaw.CCP.S415_46

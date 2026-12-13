/-!
# Civil Code § 1949

Status: **passed**

## The law

Stats. 1989, Ch. 1360, Sec. 11 (AB 1910, 1989-90 session). In force from 1990-01-01.

**P01** Every tenant who receives notice of any proceeding to recover the real property occupied by him or her, or the possession of the real property, shall immediately inform his or her landlord of the proceeding, and also deliver to the landlord the notice, if in writing, and is responsible to the landlord for all damages which he or she may sustain by reason of any omission to inform the landlord of the notice, or to deliver it to him or her if in writing.
-/

/-!
## Choices made where the text is open

- Informing the landlord late (not "immediately") is treated as an omission. Does a late but eventual notice count as informing?
- The damages figure is supplied as a fact; whether the damages are caused "by reason of" the omission is left to the fact-finder.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'immediately inform' but makes the tenant liable for an 'omission to inform'. The code treats a late notice as an omission. Reading only a total failure to inform as an omission is also possible. The code's reading is fair.
-/

namespace CaliforniaLaw.CIV.S1949

/-- Facts for CIV 1949 (P01): tenant's duty to tell the landlord of eviction or possession proceedings. -/
structure Case where
  /-- The tenant received notice of a proceeding to recover the real property they occupy or its possession (P01). -/
  tenantReceivedNotice : Bool := false
  /-- The notice was in writing (P01). -/
  noticeInWriting : Bool := false
  /-- The tenant immediately informed the landlord of the proceeding (P01). -/
  informedLandlordImmediately : Bool := false
  /-- The tenant delivered the written notice to the landlord (P01). Irrelevant if the notice was not in writing. -/
  deliveredNoticeToLandlord : Bool := false
  /-- Damages in cents the landlord sustained by reason of the tenant's omission to inform or deliver (P01). -/
  landlordDamagesFromOmissionCents : Nat := 0
  deriving DecidableEq, Repr

/-- Cents the tenant is responsible to the landlord for under P01: the landlord's damages by reason of the omission if the tenant failed to inform or deliver, else 0.
Does NOT cover other liability. -/
/- "Every tenant who receives notice of any proceeding ... shall immediately inform his or her landlord of the proceeding, and also deliver to the landlord the notice, if in writing, and is responsible to the landlord for all damages ... by reason of any omission to inform the landlord of the notice, or to deliver it to him or her if in writing."
   Reading: omission = not informed immediately, or (notice in writing and not delivered). -/
def tenantLiabilityCents (c : Case) : Nat :=
  let omitted := !c.informedLandlordImmediately || (c.noticeInWriting && !c.deliveredNoticeToLandlord)
  if c.tenantReceivedNotice && omitted then c.landlordDamagesFromOmissionCents else 0

#guard tenantLiabilityCents {} = 0
#guard tenantLiabilityCents { landlordDamagesFromOmissionCents := 500 } = 0
#guard tenantLiabilityCents { tenantReceivedNotice := true, landlordDamagesFromOmissionCents := 500 } = 500
#guard tenantLiabilityCents { tenantReceivedNotice := true, informedLandlordImmediately := true, landlordDamagesFromOmissionCents := 500 } = 0
#guard tenantLiabilityCents { tenantReceivedNotice := true, noticeInWriting := true, informedLandlordImmediately := true, landlordDamagesFromOmissionCents := 500 } = 500
#guard tenantLiabilityCents { tenantReceivedNotice := true, noticeInWriting := true, informedLandlordImmediately := true, deliveredNoticeToLandlord := true, landlordDamagesFromOmissionCents := 500 } = 0
#guard tenantLiabilityCents { tenantReceivedNotice := true, informedLandlordImmediately := true, deliveredNoticeToLandlord := false, landlordDamagesFromOmissionCents := 500 } = 0
#guard tenantLiabilityCents { tenantReceivedNotice := true, landlordDamagesFromOmissionCents := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no notice received (P01): duty only for a tenant who receives notice
#guard (tenantLiabilityCents {landlordDamagesFromOmissionCents := 5000} == 0)

-- oral notice, informed (P01): informed; delivery only required if written
#guard (tenantLiabilityCents {tenantReceivedNotice := true, informedLandlordImmediately := true, landlordDamagesFromOmissionCents := 5000} == 0)

-- oral notice, not informed (P01): omission to inform
#guard (tenantLiabilityCents {tenantReceivedNotice := true, landlordDamagesFromOmissionCents := 5000} == 5000)

-- written, informed and delivered (P01): both duties met
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true, informedLandlordImmediately := true, deliveredNoticeToLandlord := true, landlordDamagesFromOmissionCents := 5000} == 0)

-- written, informed, not delivered (P01): omission to deliver written notice
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true, informedLandlordImmediately := true, landlordDamagesFromOmissionCents := 5000} == 5000)

-- written, delivered, not informed (P01): omission to inform
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true, deliveredNoticeToLandlord := true, landlordDamagesFromOmissionCents := 5000} == 5000)

-- written, neither (P01): all damages from omission
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true, landlordDamagesFromOmissionCents := 5000} == 5000)

-- oral, not informed, delivered flag set (P01): failure to inform; delivery irrelevant for oral notice
#guard (tenantLiabilityCents {tenantReceivedNotice := true, deliveredNoticeToLandlord := true, landlordDamagesFromOmissionCents := 7000} == 7000)

-- oral, informed, not delivered (P01): no delivery duty for oral notice
#guard (tenantLiabilityCents {tenantReceivedNotice := true, informedLandlordImmediately := true, landlordDamagesFromOmissionCents := 7000} == 0)

-- omission, zero damages (P01): liable only for damages sustained
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true} == 0)

-- omission, 1 cent damages (P01): all damages
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true, landlordDamagesFromOmissionCents := 1} == 1)

-- no notice received, written flag, nothing done (P01): no notice received, no duty
#guard (tenantLiabilityCents {noticeInWriting := true, landlordDamagesFromOmissionCents := 99999} == 0)

-- written, neither, large damages (P01): all damages, no cap
#guard (tenantLiabilityCents {tenantReceivedNotice := true, noticeInWriting := true, landlordDamagesFromOmissionCents := 123456789} == 123456789)

end CaliforniaLaw.CIV.S1949

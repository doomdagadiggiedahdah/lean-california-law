/-!
# Vehicle Code § 22851.1

Status: **passed**

## The law

Stats. 1996, Ch. 124, Sec. 129 (AB 3470, 1995-96 session). In force from 1997-01-01.

**P01** (a) If the vehicle is impounded pursuant to subdivision (i) of Section 22651 and not released as provided in that subdivision, the vehicle may be sold pursuant to this chapter to satisfy the liens specified in Section 22851 and in subdivision (b) of this section.

**P02** (b) A local authority impounding a vehicle pursuant to subdivision (i) of Section 22651 shall have a lien dependent upon possession by the keeper of the garage for satisfaction of bail for all outstanding notices of parking violation issued by the local authority for the vehicle, when the conditions specified in subdivision (c) have been met.

**P03** This lien shall be subordinate in priority to the lien established by Section 22851, and the proceeds of any sale shall be applied accordingly.

**P04** Consistent with this order of priority, the term “lien,” as used in this article and in Chapter 6.5 (commencing with Section 3067) of Title 14 of Part 4 of Division 3 of the Civil Code, includes a lien imposed by this subdivision.

**P05** In any action brought to perfect the lien, where required by subdivision (d) of Section 22851.8 of this code, or by subdivision (d) of Section 3071 or subdivision (d) of Section 3072 of the Civil Code, it shall be a defense to the recovery of bail that the owner of the vehicle at the time of impoundment was not the owner of the vehicle at the time of the parking offense.

**P06** (c) A lien shall exist for bail with respect to parking violations for which no person has answered the charge in the notice of parking violation given, or filed an affidavit of nonownership pursuant to and within the time specified in subdivision (b) of Section 41103.
-/

/-!
## Choices made where the text is open

- P02 "outstanding" notices: the header has no field for whether a notice is still unpaid or the bail already paid; all listed notices are treated as outstanding. A person should confirm.
- P05 the owner-change defense is applied only to recovery (recoverableBailCents) and not to the lien amount itself, and only where an action to perfect the lien is brought; whether the lien exists without such an action is not decided.
- P06 "no person has answered the charge ... or filed an affidavit" is read as one flag per notice, as in the header.
- The header has no field for the condition "when the conditions specified in subdivision (c) have been met" beyond the per-notice flag; this is assumed enough.
- P03/P04 priority rules (subordinate to the Section 22851 lien) are not modelled; header has no amounts for the senior lien.
- A vehicle released under 22651(i) while the keeper is still recorded as having possession: P02 itself does not require non-release for the lien, though the header says 0.
- Whether maySellVehicle depends on the keeper still having possession (P01 does not mention possession).
-/

/-!
## Points a checker marked as unclear or missing

- the 'within the time specified in 41103(b)' timing for the affidavit is folded into the answeredOrAffidavitFiled boolean, so a late affidavit has to be encoded as false by whoever supplies the facts.
- P03/P04 priority (subordinate to the Section 22851 lien) and the application of sale proceeds are not modeled; the code gives only the bail amount secured, not what this lien actually receives from a sale.
- P05's defense is limited to actions to perfect the lien 'where required' by 22851.8(d) / Civ. 3071(d) / 3072(d); recoverableBailCents applies it without checking whether such an action exists.
-/

namespace CaliforniaLaw.VEH.S22851_1

/-- One notice of parking violation issued for the vehicle. -/
structure Notice where
  /-- Bail amount for the violation, in cents (P02). -/
  bailCents : Nat := 0
  /-- The notice was issued by the local authority that impounded the vehicle (P02). -/
  issuedByImpoundingAuthority : Bool := true
  /-- Someone answered the charge in the notice, or filed an affidavit of nonownership within the time in Section 41103(b) (P06). -/
  answeredOrAffidavitFiled : Bool := false
  /-- The owner at the time of impoundment was not the owner at the time of the parking offense (P05). -/
  ownerChangedSinceOffense : Bool := false
  deriving DecidableEq, Repr

/-- A vehicle impounded for parking violations. -/
structure Case where
  /-- The vehicle was impounded under Section 22651(i) (P01, P02). -/
  impoundedUnder22651i : Bool := false
  /-- The vehicle was released as provided in Section 22651(i) (P01). -/
  releasedUnder22651i : Bool := false
  /-- The keeper of the garage still has possession of the vehicle (P02). -/
  keeperHasPossession : Bool := true
  /-- All notices of parking violation outstanding for the vehicle (P02, P06). -/
  notices : List Notice := []
  deriving DecidableEq, Repr

/-- Helper: sum of bail over a list of notices. -/
def sumBail (l : List Notice) : Nat :=
  l.foldl (fun a n => a + n.bailCents) 0

/-- Helper: a notice is secured by the lien (issued by the impounding authority, no answer or affidavit). -/
def noticeSecured (n : Notice) : Bool :=
  n.issuedByImpoundingAuthority && !n.answeredOrAffidavitFiled

/-- Helper: the lien can exist at all for this case. -/
def lienAvailable (c : Case) : Bool :=
  c.impoundedUnder22651i && !c.releasedUnder22651i && c.keeperHasPossession

/-- Total bail in cents secured by the local authority's Sec. 22851.1(b) lien. Counts notices from the impounding authority with no answer or affidavit; 0 if the vehicle was not impounded and unreleased or the keeper lacks possession (P01, P02, P06). Ignores the owner-change defense. -/
-- (b) "A local authority impounding a vehicle pursuant to subdivision (i) of Section 22651 shall have a lien dependent upon possession by the keeper of the garage for satisfaction of bail for all outstanding notices of parking violation issued by the local authority for the vehicle"
-- (c) "A lien shall exist for bail with respect to parking violations for which no person has answered the charge ... or filed an affidavit of nonownership"
def lienBailCents (c : Case) : Nat :=
  if lienAvailable c then sumBail (c.notices.filter noticeSecured) else 0

/-- Bail in cents recoverable in an action to perfect the lien: the lien amount minus notices where the owner at impoundment was not the owner at the offense (P05). -/
-- P05: "it shall be a defense to the recovery of bail that the owner of the vehicle at the time of impoundment was not the owner of the vehicle at the time of the parking offense."
def recoverableBailCents (c : Case) : Nat :=
  if lienAvailable c then
    sumBail ((c.notices.filter noticeSecured).filter (fun n => !n.ownerChangedSinceOffense))
  else 0

/-- True if the vehicle may be sold under this chapter to satisfy the liens, per P01 (impounded under 22651(i) and not released). Does NOT cover the amounts or priority. -/
-- P01: "If the vehicle is impounded pursuant to subdivision (i) of Section 22651 and not released as provided in that subdivision, the vehicle may be sold pursuant to this chapter"
def maySellVehicle (c : Case) : Bool :=
  c.impoundedUnder22651i && !c.releasedUnder22651i

def testA : Case :=
  { impoundedUnder22651i := true
    notices := [ { bailCents := 100 }
               , { bailCents := 250, answeredOrAffidavitFiled := true }
               , { bailCents := 50, issuedByImpoundingAuthority := false }
               , { bailCents := 400, ownerChangedSinceOffense := true } ] }

#guard lienBailCents testA == 500
#guard recoverableBailCents testA == 100
#guard lienBailCents { testA with releasedUnder22651i := true } == 0
#guard lienBailCents { testA with keeperHasPossession := false } == 0
#guard lienBailCents { testA with impoundedUnder22651i := false } == 0
#guard maySellVehicle testA == true
#guard maySellVehicle { testA with releasedUnder22651i := true } == false
#guard maySellVehicle {} == false
#guard lienBailCents { impoundedUnder22651i := true } == 0
#guard recoverableBailCents { testA with releasedUnder22651i := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two unanswered notices (P02 P06): 5000 + 3500
#guard (lienBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 3500}]} == 8500)

-- notice from another authority excluded (P02): only notices issued by the local authority
#guard (lienBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 3500}, {bailCents := 2000, issuedByImpoundingAuthority := false}]} == 8500)

-- answered notice excluded (P06): no lien where charge answered or affidavit filed
#guard (lienBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 1500, answeredOrAffidavitFiled := true}]} == 5000)

-- not impounded under 22651(i) (P02): lien only for 22651(i) impound
#guard (lienBailCents {impoundedUnder22651i := false, notices := [{bailCents := 5000}]} == 0)

-- keeper lacks possession (P02): lien dependent upon possession
#guard (lienBailCents {impoundedUnder22651i := true, keeperHasPossession := false, notices := [{bailCents := 5000}]} == 0)

-- no notices (P02): no bail outstanding
#guard (lienBailCents {impoundedUnder22651i := true, notices := []} == 0)

-- owner change ignored in lien amount (P02 P05): defense only affects recovery; 5000 + 4000
#guard (lienBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 4000, ownerChangedSinceOffense := true}]} == 9000)

-- recoverable minus owner-change notice (P05): 9000 - 4000
#guard (recoverableBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 4000, ownerChangedSinceOffense := true}]} == 5000)

-- recoverable all owner-changed (P05): defense covers the only notice
#guard (recoverableBailCents {impoundedUnder22651i := true, notices := [{bailCents := 4000, ownerChangedSinceOffense := true}]} == 0)

-- recoverable no owner change (P05): no defense applies
#guard (recoverableBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 3500}]} == 8500)

-- owner change on excluded notice not double-subtracted (P02 P05): lien 5000; excluded notice not part of lien
#guard (recoverableBailCents {impoundedUnder22651i := true, notices := [{bailCents := 5000}, {bailCents := 2000, issuedByImpoundingAuthority := false, ownerChangedSinceOffense := true}]} == 5000)

-- recoverable when not impounded (P02 P05): no lien
#guard (recoverableBailCents {impoundedUnder22651i := false, notices := [{bailCents := 5000}]} == 0)

-- may sell impounded unreleased (P01): impounded under 22651(i) and not released
#guard (maySellVehicle {impoundedUnder22651i := true, releasedUnder22651i := false} == true)

-- may not sell released (P01): released as provided
#guard (maySellVehicle {impoundedUnder22651i := true, releasedUnder22651i := true} == false)

-- may not sell not impounded (P01): not impounded under 22651(i)
#guard (maySellVehicle {impoundedUnder22651i := false} == false)

-- may sell with no notices (P01): P01 only needs impound and no release
#guard (maySellVehicle {impoundedUnder22651i := true, notices := []} == true)

end CaliforniaLaw.VEH.S22851_1

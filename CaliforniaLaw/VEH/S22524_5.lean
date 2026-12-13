/-!
# Vehicle Code § 22524.5

Status: **passed**

## The law

Stats. 2025, Ch. 345, Sec. 2 (AB 987, 2025-26 session). In force from 2026-01-01.

**P01** (a) Any insurer that is responsible for coverage for ordinary and reasonable towing and storage charges under an automobile insurance policy to an insured or on behalf of an insured to a valid claimant, is liable for those charges to the person performing those services when a vehicle is towed and stored as a result of an accident or stolen recovery.

**P02** The insurer may discharge the obligation by making payment to the person performing the towing and storage services or to the insured or on behalf of the insured to the claimant.

**P03** (b) Any insured or claimant who has received payment, which includes towing and storage charges, from an insurer for a loss relating to a vehicle is liable
for those charges to the person performing those services.

**P04** (c) (1) All towing and storage fees charged when those services are performed as a result of an accident or recovery of a stolen vehicle shall be reasonable.

**P05** (2) (A) For purposes of this section, a towing and storage charge shall be deemed reasonable if it does not exceed those fees and rates charged for similar services provided in response to requests initiated by a public agency, including, but not limited to, the Department of the California Highway Patrol or local police department.

**P06** (B) A storage rate and fee shall also be deemed reasonable if it is comparable to storage-related rates and fees charged by other facilities
in the same locale.

**P07** This does not preclude a rate or fee that is higher or lower if it is otherwise reasonable.

**P08** (3) The following rates and fees are presumptively unreasonable:

**P09** (A) Administrative or filing fees, except those incurred related to documentation from the Department of Motor Vehicles and those related to the lien sale of a vehicle.

**P10** (B) Security fees.
(C) Dolly fees.

**P11** (D) Load and unload fees.

**P12** (E) Pull-out fees.
(F) Gate fees, except when the owner or insurer of the
vehicle
requests that the vehicle be released outside of normal business hours.

**P13** (G) When gate fees are reasonably assessed, any additional towing fees that exceed 10 percent of the normal towing rate due to the call originating after normal business hours.

**P14** (H) Any storage fees charged for state holidays that exceed the posted standard daily storage rate.

**P15** (I) (i) Towing fees when the owner or the operator of a tow truck is directed by a law enforcement officer to remove
a vehicle to the nearest shoulder or to level ground adjacent to the roadway for the sole purpose of clearing a roadway to facilitate access by an emergency vehicle at the scene of a state emergency, as defined in Section 8625 of the Government Code, or a local emergency, as defined in Section 8630 of the Government Code.

**P16** (ii) An owner or operator of a tow truck that removes a vehicle under the circumstances described in
clause (i) and acts in good faith shall not be subject to civil liability for any damage to personal property that results from the removal of the vehicle.

**P17** (iii) The limitation of liability described in clause (ii) shall not apply to an act or omission by an owner or operator of a tow truck that constitutes gross negligence or willful or wanton misconduct.

**P18** (J) Following a request from the vehicle owner to release their vehicle, and upon payment of all fees then due, storage fees for any day that a storage facility fails to release the vehicle.

**P19** (K) Storage fees in excess of 50 percent of the daily storage rate when a vehicle is recovered within the first four hours of storage.

**P20** (d) Notwithstanding this section, an insurer shall comply with all of its obligations under Section 2695.8 of Chapter 5 of Title 10 of the California Code of Regulations.

**P21** (e) Nothing in paragraph (3) of subdivision (c) prohibits any fees authorized in a written agreement between a law enforcement agency and a towing or storage company, including, but not limited to,
official police garages operating under the jurisdiction of a municipal police commission, if the tow was initiated by the law enforcement agency.

**P22** (f) For purposes of this section, “normal business hours” means Monday through Friday from 8:00 a.m. to 5:00 p.m., inclusive, except for state holidays.
-/

/-!
## Choices made where the text is open

- A charge may be both "deemed reasonable" under (c)(2) and "presumptively unreasonable" under (c)(3). The section does not say which wins; the two functions are kept separate and do not look at each other.
- Does (c)(2)(A) apply to every charge kind, or only to ordinary towing and storage? I applied it to every kind.
- For (G), I flag the whole after-hours addition when it is over 10 percent of the normal towing rate. It could mean only the part above 10 percent is presumptively unreasonable. Likewise for (H) and (K): I flag the whole fee when over the limit.
- (G) applies "when gate fees are reasonably assessed"; I take that as the supplied fact gateFeesReasonablyAssessed. If it is false, (G) does not flag the fee.
- (J) and (K) and (H) are applied only to charges of kind storage; (I) only to kind towing. If a charge of another kind carries those facts, they are ignored.
- (e) applies to all of (c)(3); a charge under a law-enforcement agreement is never presumptively unreasonable.
- "Normal business hours" (P22, Mon-Fri 8-5 except state holidays) is not computed; the header supplies yes/no facts instead. A fact for whether a holiday day's storage is a "state holiday" is also supplied.
- (c)(2)(B) says "rate and fee ... comparable"; "comparable" is left to a court and supplied as a fact.
- Insurer and claimant liability (a), (b) and the Insurance regulation (d) are not modelled.
- After-hours towing addition over 10% when gate fees were NOT reasonably assessed: (G) is phrased only for the case when gate fees are reasonably assessed; whether such an addition is otherwise presumptively unreasonable is not stated.
- Whether a fee of a listed presumptively unreasonable kind (e.g. a security fee) can be "deemed reasonable" under (c)(2) because it does not exceed public-agency rates.
- Whether the "authorized by law enforcement agreement" exception affects deemedReasonable (it is stated only for paragraph (3)).
-/

/-!
## Points a checker marked as unclear or missing

- deemedReasonable lets any charge kind, including a presumptively unreasonable (c)(3) fee such as a security fee, be deemed reasonable if it does not exceed the public-agency rate. The text does not say how (c)(2) and (c)(3) interact.
- P06's 'storage rate and fee' comparability is limited to ChargeKind.storage. Storage-related fees of other kinds (e.g. gate) are excluded. That is a fair reading.
- 'normal business hours' (P22: Mon-Fri 8:00-17:00 inclusive, excluding state holidays) is not computed. The after-hours status comes in as flags, so its boundaries cannot be tested.
- insurer and insured liability (P01-P03), the good-faith tow immunity and its gross-negligence exception (P16-P17), and the 2695.8 compliance requirement (P20) are not modeled.
- P07 (a higher or lower rate can be otherwise reasonable) is outside the model. deemedReasonable covers only the safe harbors.
-/

namespace CaliforniaLaw.VEH.S22524_5

/-- The kind of charge billed for a tow or storage (P04-P19). -/
inductive ChargeKind where
  /-- Ordinary towing fee. -/
  | towing
  /-- Ordinary storage fee. -/
  | storage
  /-- Administrative or filing fee (P09). -/
  | administrativeOrFiling
  /-- Security fee (P10). -/
  | security
  /-- Dolly fee (P10). -/
  | dolly
  /-- Load and unload fee (P11). -/
  | loadUnload
  /-- Pull-out fee (P12). -/
  | pullOut
  /-- Gate fee (P12). -/
  | gate
  /-- Additional towing fee because the call originated after normal business hours (P13). -/
  | afterHoursTowingAddition
  /-- Any other charge. -/
  | other
  deriving DecidableEq, Repr

/-- One towing or storage charge for a vehicle towed and stored because of an accident or stolen-vehicle recovery. -/
structure Case where
  /-- Kind of charge (P09-P13). -/
  kind : ChargeKind := ChargeKind.towing
  /-- Amount charged, in cents. -/
  amountCents : Nat := 0
  /-- Fee or rate charged for similar services requested by a public agency (CHP, local police), in cents for the same unit; none if unknown (P05). -/
  publicAgencyRateCents : Option Nat := none
  /-- Storage rate/fee is comparable to those charged by other facilities in the same locale (P06). -/
  comparableToLocalFacilities : Bool := false
  /-- Administrative fee is incurred for Department of Motor Vehicles documentation or for the lien sale of a vehicle (P09). -/
  adminFeeIsDMVOrLienSale : Bool := false
  /-- Gate fee: the owner or insurer requested release outside normal business hours (P12). -/
  gateFeeRequestedAfterHours : Bool := false
  /-- After-hours towing addition: gate fees were reasonably assessed (P13). -/
  gateFeesReasonablyAssessed : Bool := false
  /-- After-hours towing addition: the normal towing rate, in cents (P13). -/
  normalTowingRateCents : Nat := 0
  /-- Storage fee is for a state holiday day (P14). -/
  storageOnStateHoliday : Bool := false
  /-- Posted standard daily storage rate, in cents (P14, P19). -/
  postedDailyStorageRateCents : Nat := 0
  /-- Towing fee where a law enforcement officer directed the tow operator to move the vehicle to the nearest shoulder or level ground solely to clear a roadway for emergency vehicles in a state or local emergency (P15). -/
  towDirectedToClearRoadwayInEmergency : Bool := false
  /-- Storage fee for a day the facility failed to release the vehicle after the owner requested release and all fees then due were paid (P18). -/
  storageDayAfterFailureToRelease : Bool := false
  /-- Vehicle was recovered within the first four hours of storage (P19). -/
  recoveredWithinFirstFourHours : Bool := false
  /-- The fee is authorized in a written agreement between a law enforcement agency and the towing/storage company, and the tow was initiated by the law enforcement agency (P21). -/
  authorizedByLawEnforcementAgreement : Bool := false
  deriving DecidableEq, Repr

/-- Whether this charge is presumptively unreasonable under subdivision (c)(3), taking the law-enforcement agreement
exception of (e) into account (then false). Does NOT decide actual reasonableness or who is liable. -/
/- (3) "The following rates and fees are presumptively unreasonable: (A) Administrative or filing fees, except
   those incurred related to documentation from the Department of Motor Vehicles and those related to the lien
   sale of a vehicle. (B) Security fees. (C) Dolly fees. (D) Load and unload fees. (E) Pull-out fees. (F) Gate
   fees, except when the owner or insurer of the vehicle requests that the vehicle be released outside of
   normal business hours. (G) When gate fees are reasonably assessed, any additional towing fees that exceed
   10 percent of the normal towing rate due to the call originating after normal business hours. (H) Any
   storage fees charged for state holidays that exceed the posted standard daily storage rate. (I) Towing fees
   when [directed by law enforcement to clear a roadway in an emergency] ... (J) ... storage fees for any day
   that a storage facility fails to release the vehicle. (K) Storage fees in excess of 50 percent of the daily
   storage rate when a vehicle is recovered within the first four hours of storage."
   (e) "Nothing in paragraph (3) of subdivision (c) prohibits any fees authorized in a written agreement
   between a law enforcement agency and a towing or storage company ... if the tow was initiated by the law
   enforcement agency." Reading of (G): the whole addition is flagged when it exceeds 10 percent of the normal
   rate (amount*10 > normal rate). Reading of (H) and (K): the whole fee is flagged when over the limit. -/
def presumptivelyUnreasonable (c : Case) : Bool :=
  if c.authorizedByLawEnforcementAgreement then false else
  match c.kind with
  | ChargeKind.administrativeOrFiling => !c.adminFeeIsDMVOrLienSale
  | ChargeKind.security => true
  | ChargeKind.dolly => true
  | ChargeKind.loadUnload => true
  | ChargeKind.pullOut => true
  | ChargeKind.gate => !c.gateFeeRequestedAfterHours
  | ChargeKind.afterHoursTowingAddition =>
      c.gateFeesReasonablyAssessed && decide (c.normalTowingRateCents < c.amountCents * 10)
  | ChargeKind.towing => c.towDirectedToClearRoadwayInEmergency
  | ChargeKind.storage =>
      (c.storageOnStateHoliday && decide (c.postedDailyStorageRateCents < c.amountCents))
      || c.storageDayAfterFailureToRelease
      || (c.recoveredWithinFirstFourHours && decide (c.postedDailyStorageRateCents < c.amountCents * 2))
  | ChargeKind.other => false

/-- Whether this charge is deemed reasonable under subdivision (c)(2) (not exceeding public-agency-request rates, or for storage
comparable to local facilities). Does NOT cover charges that are reasonable on other grounds. -/
/- "(A) ... a towing and storage charge shall be deemed reasonable if it does not exceed those fees and rates
   charged for similar services provided in response to requests initiated by a public agency ... (B) A
   storage rate and fee shall also be deemed reasonable if it is comparable to storage-related rates and fees
   charged by other facilities in the same locale." Not exceeding = amount <= public agency rate. This does
   not look at the (c)(3) presumptions (see questions). -/
def deemedReasonable (c : Case) : Bool :=
  (match c.publicAgencyRateCents with
    | some r => decide (c.amountCents ≤ r)
    | none => false)
  || (c.kind == ChargeKind.storage && c.comparableToLocalFacilities)

#guard presumptivelyUnreasonable {} == false
#guard presumptivelyUnreasonable { kind := ChargeKind.security } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.dolly } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.security, authorizedByLawEnforcementAgreement := true } == false
#guard presumptivelyUnreasonable { kind := ChargeKind.administrativeOrFiling } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.administrativeOrFiling, adminFeeIsDMVOrLienSale := true } == false
#guard presumptivelyUnreasonable { kind := ChargeKind.gate } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.gate, gateFeeRequestedAfterHours := true } == false
-- (G): exactly 10 percent is not over; one cent more is
#guard presumptivelyUnreasonable { kind := ChargeKind.afterHoursTowingAddition, gateFeesReasonablyAssessed := true, normalTowingRateCents := 10000, amountCents := 1000 } == false
#guard presumptivelyUnreasonable { kind := ChargeKind.afterHoursTowingAddition, gateFeesReasonablyAssessed := true, normalTowingRateCents := 10000, amountCents := 1001 } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.afterHoursTowingAddition, gateFeesReasonablyAssessed := false, normalTowingRateCents := 10000, amountCents := 5000 } == false
-- (H): holiday storage at the posted rate is fine; one cent over is not
#guard presumptivelyUnreasonable { kind := ChargeKind.storage, storageOnStateHoliday := true, postedDailyStorageRateCents := 5000, amountCents := 5000 } == false
#guard presumptivelyUnreasonable { kind := ChargeKind.storage, storageOnStateHoliday := true, postedDailyStorageRateCents := 5000, amountCents := 5001 } == true
-- (K): exactly 50 percent is fine; one cent over is not
#guard presumptivelyUnreasonable { kind := ChargeKind.storage, recoveredWithinFirstFourHours := true, postedDailyStorageRateCents := 5000, amountCents := 2500 } == false
#guard presumptivelyUnreasonable { kind := ChargeKind.storage, recoveredWithinFirstFourHours := true, postedDailyStorageRateCents := 5000, amountCents := 2501 } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.storage, storageDayAfterFailureToRelease := true } == true
#guard presumptivelyUnreasonable { kind := ChargeKind.towing, towDirectedToClearRoadwayInEmergency := true } == true
#guard deemedReasonable { amountCents := 10000, publicAgencyRateCents := some 10000 } == true
#guard deemedReasonable { amountCents := 10001, publicAgencyRateCents := some 10000 } == false
#guard deemedReasonable { amountCents := 100 } == false
#guard deemedReasonable { kind := ChargeKind.storage, amountCents := 9000, comparableToLocalFacilities := true } == true
#guard deemedReasonable { kind := ChargeKind.towing, amountCents := 9000, comparableToLocalFacilities := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain towing fee (P08): ordinary towing not in the (c)(3) list
#guard (presumptivelyUnreasonable ({kind := ChargeKind.towing, amountCents := 10000} : Case) == false)

-- plain storage fee (P08): ordinary storage not in the list
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 4000, postedDailyStorageRateCents := 4000} : Case) == false)

-- administrative fee (P09): administrative or filing fees presumptively unreasonable
#guard (presumptivelyUnreasonable ({kind := ChargeKind.administrativeOrFiling, amountCents := 5000} : Case) == true)

-- administrative fee for DMV/lien sale (P09): exception for DMV documentation and lien sale
#guard (presumptivelyUnreasonable ({kind := ChargeKind.administrativeOrFiling, amountCents := 5000, adminFeeIsDMVOrLienSale := true} : Case) == false)

-- security fee (P10): security fees listed
#guard (presumptivelyUnreasonable ({kind := ChargeKind.security, amountCents := 2000} : Case) == true)

-- load/unload fee (P11): load and unload fees listed
#guard (presumptivelyUnreasonable ({kind := ChargeKind.loadUnload, amountCents := 2000} : Case) == true)

-- pull-out fee (P12): pull-out fees listed
#guard (presumptivelyUnreasonable ({kind := ChargeKind.pullOut, amountCents := 2000} : Case) == true)

-- gate fee, no after-hours request (P12): gate fees listed
#guard (presumptivelyUnreasonable ({kind := ChargeKind.gate, amountCents := 3000} : Case) == true)

-- gate fee, release requested after hours (P12): exception when owner/insurer requests release outside normal hours
#guard (presumptivelyUnreasonable ({kind := ChargeKind.gate, amountCents := 3000, gateFeeRequestedAfterHours := true} : Case) == false)

-- security fee under law enforcement agreement (P10 P21): (e): (c)(3) does not prohibit fees authorized in agency agreement for agency-initiated tow
#guard (presumptivelyUnreasonable ({kind := ChargeKind.security, amountCents := 2000, authorizedByLawEnforcementAgreement := true} : Case) == false)

-- after-hours addition exactly 10% (P13): 1000 is 10% of 10000; does not exceed
#guard (presumptivelyUnreasonable ({kind := ChargeKind.afterHoursTowingAddition, amountCents := 1000, gateFeesReasonablyAssessed := true, normalTowingRateCents := 10000} : Case) == false)

-- after-hours addition just over 10% (P13): exceeds 10% of normal towing rate
#guard (presumptivelyUnreasonable ({kind := ChargeKind.afterHoursTowingAddition, amountCents := 1001, gateFeesReasonablyAssessed := true, normalTowingRateCents := 10000} : Case) == true)

-- holiday storage equal to posted rate (P14): does not exceed posted standard daily rate
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 4000, storageOnStateHoliday := true, postedDailyStorageRateCents := 4000} : Case) == false)

-- holiday storage above posted rate (P14): exceeds posted standard daily rate
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 4001, storageOnStateHoliday := true, postedDailyStorageRateCents := 4000} : Case) == true)

-- towing to clear roadway in emergency (P15): towing fees for emergency roadway clearing listed
#guard (presumptivelyUnreasonable ({kind := ChargeKind.towing, amountCents := 10000, towDirectedToClearRoadwayInEmergency := true} : Case) == true)

-- storage after failure to release (P18): storage for days facility fails to release after request and payment
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 4000, postedDailyStorageRateCents := 4000, storageDayAfterFailureToRelease := true} : Case) == true)

-- recovered within 4 hours, exactly 50% (P19): 2000 is 50% of 4000; not in excess
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 2000, postedDailyStorageRateCents := 4000, recoveredWithinFirstFourHours := true} : Case) == false)

-- recovered within 4 hours, over 50% (P19): in excess of 50% of daily rate
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 2001, postedDailyStorageRateCents := 4000, recoveredWithinFirstFourHours := true} : Case) == true)

-- over 50% in 4 hours but law enforcement agreement (P19 P21): (e) exception
#guard (presumptivelyUnreasonable ({kind := ChargeKind.storage, amountCents := 2001, postedDailyStorageRateCents := 4000, recoveredWithinFirstFourHours := true, authorizedByLawEnforcementAgreement := true} : Case) == false)

-- towing equal to public agency rate (P05): does not exceed public agency rate
#guard (deemedReasonable ({kind := ChargeKind.towing, amountCents := 10000, publicAgencyRateCents := some 10000} : Case) == true)

-- towing one cent over public agency rate (P05): exceeds public agency rate; comparability applies only to storage
#guard (deemedReasonable ({kind := ChargeKind.towing, amountCents := 10001, publicAgencyRateCents := some 10000} : Case) == false)

-- storage comparable to local facilities (P06): storage comparable to same-locale facilities deemed reasonable even above agency rate
#guard (deemedReasonable ({kind := ChargeKind.storage, amountCents := 5000, publicAgencyRateCents := some 3000, comparableToLocalFacilities := true} : Case) == true)

-- towing comparable flag does not count (P05 P06): (B) covers only storage rates and fees; no agency rate known
#guard (deemedReasonable ({kind := ChargeKind.towing, amountCents := 10000, comparableToLocalFacilities := true} : Case) == false)

-- storage above agency rate, not comparable (P05 P06): neither deeming rule met
#guard (deemedReasonable ({kind := ChargeKind.storage, amountCents := 5000, publicAgencyRateCents := some 3000} : Case) == false)

end CaliforniaLaw.VEH.S22524_5

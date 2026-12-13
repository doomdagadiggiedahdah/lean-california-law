/-!
# Business and Professions Code § 17361

Status: **passed**

## The law

Stats. 1983, Ch. 738, Sec. 2. In force from 1983-11-01.

**P01** Any person offering for sale or selling telephone handsets or keysets or private branch exchanges or private automatic branch exchanges of not more than 20-station capacity, whether new or reconditioned, shall specify in all advertisements and catalogs therefor, except point-of-sale advertising, and on or in the equipment package both of the following:

**P02** (a) Whether the equipment employs pulse, tone, pulse-or-tone, or other signaling method, and a general description of the services it can or cannot access as a result thereof.

**P03** (b) Whether the equipment is registered with the Federal Communications Commission pursuant to Part 68 of Title 47 of the Code of Federal Regulations.
-/

/-!
## Choices made where the text is open

- "of not more than 20-station capacity" could attach to all four kinds of equipment or only to the exchanges; it is read as only the exchanges (handsets and keysets have no station capacity).
- "advertisements and catalogs therefor, except point-of-sale advertising" - whether the exception also covers the package is read as no (the package is listed separately).
- What counts as "point-of-sale advertising" is left to the medium the caller supplies.
- The header has no field for "new or reconditioned"; it is read as not changing the answer.
- Whether "of not more than 20-station capacity" modifies private branch exchanges (pbx) as well as private automatic branch exchanges, e.g. a pbx of 21 stations.
- Whether the 20-station limit also applies to handsets or keysets with a stated capacity over 20.
-/

/-!
## Points a checker marked as unclear or missing

- whether 'of not more than 20-station capacity' modifies only the exchanges or also handsets and keysets; the code attaches it to the exchanges only, which is a fair reading.
- the duty covers ads and catalogs 'therefor' (for this equipment); the medium enum does not check that the ad/catalog is for the equipment.
- whether the disclosure actually given is adequate (signaling method plus a general description of services) is not modelled.
-/

namespace CaliforniaLaw.BPC.S17361

/-- Kind of equipment offered (P01). -/
inductive Equipment where
  /-- Telephone handset. -/
  | handset
  /-- Telephone keyset. -/
  | keyset
  /-- Private branch exchange. -/
  | pbx
  /-- Private automatic branch exchange. -/
  | pabx
  /-- Any other equipment. -/
  | other
  deriving DecidableEq, Repr

/-- Where the information would appear (P01). -/
inductive Medium where
  /-- An advertisement other than point-of-sale advertising. -/
  | advertisement
  /-- A catalog. -/
  | catalog
  /-- On or in the equipment package. -/
  | package
  /-- Point-of-sale advertising. -/
  | pointOfSaleAd
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an offer or sale of telephone equipment (BPC 17361). -/
structure Case where
  /-- The person offers for sale or sells the equipment (P01). -/
  offersOrSells : Bool := true
  /-- Kind of equipment (P01). -/
  equipment : Equipment := Equipment.other
  /-- Station capacity of the exchange; matters only for pbx and pabx, which must be not more than 20 (P01). -/
  stationCapacity : Nat := 0
  /-- Where the question is asked: which medium (P01). -/
  medium : Medium := Medium.other
  deriving DecidableEq, Repr

-- P01: "telephone handsets or keysets or private branch exchanges or private automatic branch
-- exchanges of not more than 20-station capacity, whether new or reconditioned". The capacity
-- limit is read as attaching to the exchanges only (as the header states).
def coveredEquipment (c : Case) : Bool :=
  match c.equipment with
  | Equipment.handset => true
  | Equipment.keyset => true
  | Equipment.pbx => decide (c.stationCapacity ≤ 20)
  | Equipment.pabx => decide (c.stationCapacity ≤ 20)
  | Equipment.other => false

-- P01: "in all advertisements and catalogs therefor, except point-of-sale advertising, and on or
-- in the equipment package".
def coveredMedium (c : Case) : Bool :=
  match c.medium with
  | Medium.advertisement => true
  | Medium.catalog => true
  | Medium.package => true
  | Medium.pointOfSaleAd => false
  | Medium.other => false

/-- True if the seller must state in this medium whether the equipment uses pulse, tone, pulse-or-tone or other signaling, with a general description of the services it can or cannot access (P02). Does NOT say whether the statement given is accurate. -/
-- "(a) Whether the equipment employs pulse, tone, pulse-or-tone, or other signaling method, and
-- a general description of the services it can or cannot access as a result thereof."
def mustDiscloseSignaling (c : Case) : Bool :=
  c.offersOrSells && coveredEquipment c && coveredMedium c

/-- True if the seller must state in this medium whether the equipment is registered with the FCC under 47 CFR Part 68 (P03). Does NOT say whether it is in fact registered. -/
-- "(b) Whether the equipment is registered with the Federal Communications Commission pursuant
-- to Part 68 of Title 47 of the Code of Federal Regulations." Both items are required ("both").
def mustDiscloseFccRegistration (c : Case) : Bool :=
  c.offersOrSells && coveredEquipment c && coveredMedium c

#guard mustDiscloseSignaling { equipment := Equipment.handset, medium := Medium.advertisement } = true
#guard mustDiscloseSignaling { equipment := Equipment.keyset, medium := Medium.catalog } = true
#guard mustDiscloseSignaling { equipment := Equipment.pbx, stationCapacity := 20, medium := Medium.package } = true
#guard mustDiscloseSignaling { equipment := Equipment.pbx, stationCapacity := 21, medium := Medium.package } = false
#guard mustDiscloseSignaling { equipment := Equipment.pabx, stationCapacity := 19, medium := Medium.catalog } = true
#guard mustDiscloseSignaling { equipment := Equipment.pabx, stationCapacity := 21, medium := Medium.catalog } = false
#guard mustDiscloseSignaling { equipment := Equipment.handset, medium := Medium.pointOfSaleAd } = false
#guard mustDiscloseSignaling { equipment := Equipment.other, medium := Medium.catalog } = false
#guard mustDiscloseSignaling { equipment := Equipment.handset, medium := Medium.other } = false
#guard mustDiscloseSignaling { offersOrSells := false, equipment := Equipment.handset, medium := Medium.catalog } = false
#guard mustDiscloseFccRegistration { equipment := Equipment.handset, medium := Medium.package } = true
#guard mustDiscloseFccRegistration { equipment := Equipment.pbx, stationCapacity := 21, medium := Medium.package } = false
#guard mustDiscloseFccRegistration { equipment := Equipment.keyset, medium := Medium.pointOfSaleAd } = false
#guard mustDiscloseFccRegistration { equipment := Equipment.pbx, stationCapacity := 20, medium := Medium.advertisement } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- handset advertisement signaling (P01 P02): handset, advertisement
#guard (mustDiscloseSignaling {equipment := Equipment.handset, medium := Medium.advertisement} == true)

-- handset advertisement FCC (P01 P03): both items required
#guard (mustDiscloseFccRegistration {equipment := Equipment.handset, medium := Medium.advertisement} == true)

-- keyset catalog (P01 P02): catalogs covered
#guard (mustDiscloseSignaling {equipment := Equipment.keyset, medium := Medium.catalog} == true)

-- keyset package FCC (P01 P03): on or in package
#guard (mustDiscloseFccRegistration {equipment := Equipment.keyset, medium := Medium.package} == true)

-- pbx 20 stations package (P01 P02): not more than 20
#guard (mustDiscloseSignaling {equipment := Equipment.pbx, stationCapacity := 20, medium := Medium.package} == true)

-- pabx 20 stations ad (P01 P03): exactly 20 is not more than 20
#guard (mustDiscloseFccRegistration {equipment := Equipment.pabx, stationCapacity := 20, medium := Medium.advertisement} == true)

-- pabx 19 stations (P01 P02): under 20
#guard (mustDiscloseSignaling {equipment := Equipment.pabx, stationCapacity := 19, medium := Medium.catalog} == true)

-- pabx 21 stations signaling (P01 P02): more than 20-station capacity
#guard (mustDiscloseSignaling {equipment := Equipment.pabx, stationCapacity := 21, medium := Medium.advertisement} == false)

-- pabx 21 stations FCC (P01 P03): more than 20-station capacity
#guard (mustDiscloseFccRegistration {equipment := Equipment.pabx, stationCapacity := 21, medium := Medium.package} == false)

-- point-of-sale advertising signaling (P01): point-of-sale advertising excepted
#guard (mustDiscloseSignaling {equipment := Equipment.handset, medium := Medium.pointOfSaleAd} == false)

-- point-of-sale advertising FCC (P01): point-of-sale advertising excepted
#guard (mustDiscloseFccRegistration {equipment := Equipment.keyset, medium := Medium.pointOfSaleAd} == false)

-- other medium (P01): only ads, catalogs, package
#guard (mustDiscloseSignaling {equipment := Equipment.handset, medium := Medium.other} == false)

-- other equipment (P01): equipment not covered
#guard (mustDiscloseFccRegistration {equipment := Equipment.other, medium := Medium.advertisement} == false)

-- not offering or selling (P01): duty is on person offering or selling
#guard (mustDiscloseSignaling {offersOrSells := false, equipment := Equipment.handset, medium := Medium.advertisement} == false)

-- not offering or selling FCC (P01): duty is on person offering or selling
#guard (mustDiscloseFccRegistration {offersOrSells := false, equipment := Equipment.keyset, medium := Medium.package} == false)

end CaliforniaLaw.BPC.S17361

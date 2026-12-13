/-!
# Vehicle Code § 22662

Status: **passed**

## The law

Stats. 1976, Ch. 29. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Vehicles or parts thereof may be disposed of by removal to a scrapyard, automobile dismantler’s yard, or any suitable site operated by a local authority for processing as scrap, or other final disposition consistent with subdivision (e) of Section 22661.

**P02** A local authority may operate such a disposal site when its governing body determines that commercial channels of disposition are not available or are inadequate, and it may make final disposition of such vehicles or parts, or the local agency may transfer such vehicle or parts to another, provided such disposal shall be only as scrap.
-/

/-!
## Choices made where the text is open

- Does the "only as scrap" proviso in P02 apply to every disposal (including a scrapyard or other disposition) or only to disposal by or transfer from a local authority? Plainest reading used: only the local authority site.
- Does the governing-body determination apply to any use of a local authority site, or only to the authority operating its own site? Treated as required for the local authority site destination.
- Whether "other final disposition consistent with 22661(e)" must also be only as scrap is not stated; not required.
- Whether removal to a scrapyard or dismantler's yard must be only as scrap ("for processing as scrap" may modify only the local authority site, and the P02 proviso may cover only local authority disposals).
- Whether a final disposition consistent with 22661(e) must also be only as scrap.
- Whether a local authority site without a governing-body determination is allowed when the disposition is consistent with 22661(e).
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 — removal to a local-authority site without a governing-body determination is disallowed even if consistentWith22661e; P01's 'other final disposition' reads as a different destination, so this is fair.
- P02 lets the local agency transfer vehicles to another (only as scrap); there is no separate fact for transfer versus direct disposition, both folded into onlyAsScrap.
-/

namespace CaliforniaLaw.VEH.S22662

/-- Where a vehicle or part is to be removed to (P01, P02). -/
inductive Destination where
  /-- Scrapyard (P01). -/
  | scrapyard
  /-- Automobile dismantler's yard (P01). -/
  | dismantlerYard
  /-- Suitable site operated by a local authority (P01, P02). -/
  | localAuthoritySite
  /-- Any other place. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed disposal of vehicles or parts. -/
structure Case where
  /-- Where the vehicle or parts are removed to (P01). -/
  destination : Destination := Destination.other
  /-- The disposal is only as scrap (P02). -/
  onlyAsScrap : Bool := false
  /-- Final disposition is consistent with Section 22661(e) (P01). -/
  consistentWith22661e : Bool := false
  /-- The local authority's governing body determined commercial channels of disposition are unavailable or inadequate (P02). -/
  governingBodyDetermination : Bool := false
  deriving DecidableEq, Repr

/-- True if this disposal is allowed by this section (including a local authority operating the site only after the governing body's determination). Does NOT cover other sections' requirements. -/
-- P01: "Vehicles or parts thereof may be disposed of by removal to a scrapyard, automobile
-- dismantler's yard, or any suitable site operated by a local authority for processing as scrap,
-- or other final disposition consistent with subdivision (e) of Section 22661."
-- P02: "A local authority may operate such a disposal site when its governing body determines that
-- commercial channels of disposition are not available or are inadequate ... provided such disposal
-- shall be only as scrap."
-- Reading: scrapyard or dismantler's yard allowed; a local authority site needs the governing body
-- determination and scrap-only disposal; any other disposition needs consistency with 22661(e).
def disposalAllowed (c : Case) : Bool :=
  match c.destination with
  | Destination.scrapyard => true
  | Destination.dismantlerYard => true
  | Destination.localAuthoritySite => c.governingBodyDetermination && c.onlyAsScrap
  | Destination.other => c.consistentWith22661e

#guard disposalAllowed { destination := Destination.scrapyard } = true
#guard disposalAllowed { destination := Destination.dismantlerYard } = true
#guard disposalAllowed { destination := Destination.localAuthoritySite, governingBodyDetermination := true, onlyAsScrap := true } = true
#guard disposalAllowed { destination := Destination.localAuthoritySite, onlyAsScrap := true } = false
#guard disposalAllowed { destination := Destination.localAuthoritySite, governingBodyDetermination := true } = false
#guard disposalAllowed { destination := Destination.localAuthoritySite, consistentWith22661e := true } = false
#guard disposalAllowed { destination := Destination.other, consistentWith22661e := true } = true
#guard disposalAllowed { destination := Destination.other } = false
#guard disposalAllowed {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- scrapyard as scrap (P01): removal to a scrapyard allowed
#guard (disposalAllowed {destination := Destination.scrapyard, onlyAsScrap := true} == true)

-- dismantler yard as scrap (P01): automobile dismantler's yard allowed
#guard (disposalAllowed {destination := Destination.dismantlerYard, onlyAsScrap := true} == true)

-- scrapyard without local determination (P01 P02): determination is only for local authority sites
#guard (disposalAllowed {destination := Destination.scrapyard, onlyAsScrap := true, governingBodyDetermination := false} == true)

-- local site with determination, scrap (P01 P02): local authority may operate site after determination, disposal as scrap
#guard (disposalAllowed {destination := Destination.localAuthoritySite, onlyAsScrap := true, governingBodyDetermination := true} == true)

-- local site without determination (P02): may operate only when governing body determines channels unavailable
#guard (disposalAllowed {destination := Destination.localAuthoritySite, onlyAsScrap := true, governingBodyDetermination := false} == false)

-- local site not only as scrap (P02): provided such disposal shall be only as scrap
#guard (disposalAllowed {destination := Destination.localAuthoritySite, onlyAsScrap := false, governingBodyDetermination := true} == false)

-- local site neither condition (P02): neither determination nor scrap
#guard (disposalAllowed {destination := Destination.localAuthoritySite} == false)

-- other place consistent with 22661(e) (P01): other final disposition consistent with 22661(e)
#guard (disposalAllowed {destination := Destination.other, onlyAsScrap := true, consistentWith22661e := true} == true)

-- other place not consistent (P01): no listed route
#guard (disposalAllowed {destination := Destination.other, onlyAsScrap := true, consistentWith22661e := false} == false)

-- all defaults (P01): other place, not consistent with 22661(e)
#guard (disposalAllowed {} == false)

-- other place with determination only (P01 P02): determination does not authorize other places
#guard (disposalAllowed {destination := Destination.other, onlyAsScrap := true, governingBodyDetermination := true} == false)

-- dismantler yard with determination (P01): dismantler yard allowed regardless
#guard (disposalAllowed {destination := Destination.dismantlerYard, onlyAsScrap := true, governingBodyDetermination := true} == true)

end CaliforniaLaw.VEH.S22662

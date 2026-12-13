/-!
# Vehicle Code § 21118

Status: **passed**

## The law

Stats. 2017, Ch. 310, Sec. 2 (AB 25, 2017-18 session). In force from 2018-01-01.

**P01** (a) A local authority may adopt rules and regulations by ordinance or resolution to restrict the routes or streets upon which a tour bus described in subdivision (b) of Section 612 may be operated, if the local authority determines that it is unsafe to operate those vehicles on those routes or streets.

**P02** (b) A local
authority may adopt rules and regulations by ordinance or resolution to prohibit the use of loudspeakers or public address systems by a tour bus described in subdivision (b) of Section 612, and instead require the use of headphones or similar devices by passengers for any information or presentation provided for the passengers.
-/

/-!
## Points a checker marked as unclear or missing

- the 'instead require headphones' part of P02 is folded into the same permission and not separately modeled.
-/

namespace CaliforniaLaw.VEH.S21118

/-- Facts about a local authority's proposed rule on tour buses. -/
structure Case where
  /-- P01, P02: the vehicle is a tour bus described in Vehicle Code 612(b). -/
  isTourBusUnder612b : Bool := true
  /-- P01: the local authority has determined that operating those vehicles on the affected routes or streets is unsafe. -/
  authorityDeterminedUnsafe : Bool := false
  /-- P01, P02: the rule is adopted by ordinance or resolution. -/
  byOrdinanceOrResolution : Bool := true
  deriving DecidableEq, Repr

/-- True if the local authority may restrict the routes or streets on which the tour bus may be operated (P01). Does NOT cover other regulation. -/
/- "A local authority may adopt rules and regulations by ordinance or resolution to restrict the routes or streets upon which a tour bus described in subdivision (b) of Section 612 may be operated, if the local authority determines that it is unsafe to operate those vehicles on those routes or streets." -/
def mayRestrictRoutes (c : Case) : Bool :=
  c.isTourBusUnder612b && c.byOrdinanceOrResolution && c.authorityDeterminedUnsafe

/-- True if the local authority may prohibit loudspeakers or public address systems on the tour bus and require passengers to use headphones or similar devices (P02). Does NOT cover other regulation. -/
/- "A local authority may adopt rules and regulations by ordinance or resolution to prohibit the use of loudspeakers or public address systems by a tour bus described in subdivision (b) of Section 612, and instead require the use of headphones..."
   No safety determination is required here. -/
def mayProhibitLoudspeakers (c : Case) : Bool :=
  c.isTourBusUnder612b && c.byOrdinanceOrResolution

#guard mayRestrictRoutes { authorityDeterminedUnsafe := true } == true
#guard mayRestrictRoutes {} == false
#guard mayRestrictRoutes { authorityDeterminedUnsafe := true, isTourBusUnder612b := false } == false
#guard mayRestrictRoutes { authorityDeterminedUnsafe := true, byOrdinanceOrResolution := false } == false
#guard mayProhibitLoudspeakers {} == true
#guard mayProhibitLoudspeakers { authorityDeterminedUnsafe := true } == true
#guard mayProhibitLoudspeakers { isTourBusUnder612b := false } == false
#guard mayProhibitLoudspeakers { byOrdinanceOrResolution := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- restrict: all conditions met (P01): tour bus, unsafe determination, by ordinance
#guard (mayRestrictRoutes ({isTourBusUnder612b := true, authorityDeterminedUnsafe := true, byOrdinanceOrResolution := true} : Case) == true)

-- restrict: no unsafe determination (P01): requires determination that it is unsafe
#guard (mayRestrictRoutes ({isTourBusUnder612b := true, authorityDeterminedUnsafe := false, byOrdinanceOrResolution := true} : Case) == false)

-- restrict: not a 612(b) tour bus (P01): only tour buses under 612(b)
#guard (mayRestrictRoutes ({isTourBusUnder612b := false, authorityDeterminedUnsafe := true, byOrdinanceOrResolution := true} : Case) == false)

-- restrict: not by ordinance or resolution (P01): must be by ordinance or resolution
#guard (mayRestrictRoutes ({isTourBusUnder612b := true, authorityDeterminedUnsafe := true, byOrdinanceOrResolution := false} : Case) == false)

-- restrict: nothing met (P01): no condition met
#guard (mayRestrictRoutes ({isTourBusUnder612b := false, authorityDeterminedUnsafe := false, byOrdinanceOrResolution := false} : Case) == false)

-- loudspeakers: tour bus by ordinance, no unsafe determination (P02): P02 needs no unsafe determination
#guard (mayProhibitLoudspeakers ({isTourBusUnder612b := true, authorityDeterminedUnsafe := false, byOrdinanceOrResolution := true} : Case) == true)

-- loudspeakers: with unsafe determination (P02): determination irrelevant
#guard (mayProhibitLoudspeakers ({isTourBusUnder612b := true, authorityDeterminedUnsafe := true, byOrdinanceOrResolution := true} : Case) == true)

-- loudspeakers: not a tour bus (P02): only 612(b) tour buses
#guard (mayProhibitLoudspeakers ({isTourBusUnder612b := false, authorityDeterminedUnsafe := false, byOrdinanceOrResolution := true} : Case) == false)

-- loudspeakers: not by ordinance (P02): must be by ordinance or resolution
#guard (mayProhibitLoudspeakers ({isTourBusUnder612b := true, authorityDeterminedUnsafe := true, byOrdinanceOrResolution := false} : Case) == false)

-- loudspeakers: defaults (P02): defaults: tour bus, by ordinance
#guard (mayProhibitLoudspeakers ({} : Case) == true)

-- restrict: defaults (P01): default has no unsafe determination
#guard (mayRestrictRoutes ({} : Case) == false)

-- loudspeakers: nothing met (P02): no condition met
#guard (mayProhibitLoudspeakers ({isTourBusUnder612b := false, authorityDeterminedUnsafe := false, byOrdinanceOrResolution := false} : Case) == false)

end CaliforniaLaw.VEH.S21118

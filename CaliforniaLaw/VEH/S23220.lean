/-!
# Vehicle Code § 23220

Status: **passed**

## The law

Stats. 2017, Ch. 232, Sec. 1 (SB 65, 2017-18 session). In force from 2018-01-01.

**P01** (a) A person shall not drink any alcoholic beverage or smoke or ingest marijuana or any marijuana product while driving a motor vehicle on any lands described in subdivision (c).

**P02** (b) A person shall not drink any alcoholic beverage or smoke or ingest marijuana or any marijuana product while riding as a passenger in any motor vehicle being driven on any lands described in subdivision (c).

**P03** (c) As used in this section, “lands” means those lands to which the Chappie-Z’berg Off-Highway Motor Vehicle Law of 1971 (Division 16.5 (commencing with Section 38000)) applies as to off-highway motor vehicles, as described in Section 38001.

**P04** (d) A violation of subdivision (a) or (b) shall be punished as an infraction.
-/

namespace CaliforniaLaw.VEH.S23220

/-- Facts about one person's conduct in a motor vehicle (VEH 23220). -/
structure Case where
  /-- P01/P02: the person drank an alcoholic beverage, or smoked or ingested marijuana or a marijuana product. -/
  usedAlcoholOrMarijuana : Bool := false
  /-- P01: the person was driving the motor vehicle at the time. -/
  isDriver : Bool := false
  /-- P02: the person was a passenger in a motor vehicle being driven at the time. -/
  isPassenger : Bool := false
  /-- P03: the vehicle was on lands to which the Chappie-Z'berg Off-Highway Motor Vehicle Law of 1971 applies as to off-highway motor vehicles (Section 38001). -/
  onOffHighwayLands : Bool := false
  deriving DecidableEq, Repr

/- (a) "A person shall not drink any alcoholic beverage or smoke or ingest marijuana or any marijuana product while driving a motor vehicle on any lands described in subdivision (c)."
   (b) "...while riding as a passenger in any motor vehicle being driven on any lands described in subdivision (c)."
   (c) "'lands' means those lands to which the Chappie-Z'berg ... applies as to off-highway motor vehicles"
   (d) "A violation of subdivision (a) or (b) shall be punished as an infraction." -/
/-- True if the person violated subdivision (a) or (b) (P01-P03), which is punished as an infraction (P04). Does NOT cover any penalty amount or other laws. -/
def isInfraction (c : Case) : Bool :=
  c.usedAlcoholOrMarijuana && c.onOffHighwayLands && (c.isDriver || c.isPassenger)

#guard isInfraction { usedAlcoholOrMarijuana := true, isDriver := true, onOffHighwayLands := true } = true
#guard isInfraction { usedAlcoholOrMarijuana := true, isPassenger := true, onOffHighwayLands := true } = true
#guard isInfraction { usedAlcoholOrMarijuana := true, isDriver := true, onOffHighwayLands := false } = false
#guard isInfraction { usedAlcoholOrMarijuana := true, isPassenger := true, onOffHighwayLands := false } = false
#guard isInfraction { usedAlcoholOrMarijuana := false, isDriver := true, onOffHighwayLands := true } = false
#guard isInfraction { usedAlcoholOrMarijuana := true, onOffHighwayLands := true } = false
#guard isInfraction { usedAlcoholOrMarijuana := false, isPassenger := true, onOffHighwayLands := true } = false
#guard isInfraction {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver uses on lands (P01 P04): subdivision (a) violated
#guard (isInfraction { usedAlcoholOrMarijuana := true, isDriver := true, onOffHighwayLands := true } == true)

-- passenger uses on lands (P02 P04): subdivision (b) violated
#guard (isInfraction { usedAlcoholOrMarijuana := true, isPassenger := true, onOffHighwayLands := true } == true)

-- driver uses off the lands (P01 P03): only on lands described in (c)
#guard (isInfraction { usedAlcoholOrMarijuana := true, isDriver := true, onOffHighwayLands := false } == false)

-- passenger uses off the lands (P02 P03): only on lands described in (c)
#guard (isInfraction { usedAlcoholOrMarijuana := true, isPassenger := true, onOffHighwayLands := false } == false)

-- driver does not use (P01): no consumption
#guard (isInfraction { usedAlcoholOrMarijuana := false, isDriver := true, onOffHighwayLands := true } == false)

-- passenger does not use (P02): no consumption
#guard (isInfraction { usedAlcoholOrMarijuana := false, isPassenger := true, onOffHighwayLands := true } == false)

-- neither driver nor passenger (P01 P02): must be driving or riding as passenger
#guard (isInfraction { usedAlcoholOrMarijuana := true, onOffHighwayLands := true } == false)

-- both flags, uses on lands (P01 P02 P04): either subdivision suffices
#guard (isInfraction { usedAlcoholOrMarijuana := true, isDriver := true, isPassenger := true, onOffHighwayLands := true } == true)

-- both flags, no use (P01 P02): no consumption
#guard (isInfraction { usedAlcoholOrMarijuana := false, isDriver := true, isPassenger := true, onOffHighwayLands := true } == false)

-- both flags, off lands (P03): not on described lands
#guard (isInfraction { usedAlcoholOrMarijuana := true, isDriver := true, isPassenger := true, onOffHighwayLands := false } == false)

-- use, neither role, off lands (P01 P02): no role, no lands
#guard (isInfraction { usedAlcoholOrMarijuana := true } == false)

-- defaults (P01): nothing true
#guard (isInfraction {} == false)

end CaliforniaLaw.VEH.S23220

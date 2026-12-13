/-!
# Code of Civil Procedure § 340.10

Status: **passed**

## The law

Stats. 2002, Ch. 448, Sec. 4 (SB 688, 2001-02 session). In force from 2003-01-01.

**P01** (a) For purposes of this section, “terrorist victim” means any individual who died or was injured as a consequence of the terrorist-related aircraft crashes of September 11, 2001, including persons who were present at the World Trade Center in New York City, New York, the Pentagon in Arlington, Virginia, or at the site of the crash at Shanksville, Pennsylvania, or in the immediate aftermath of the terrorist-related aircraft crashes of September 11, 2001, including members of the flight crew and passengers on American Airlines Flight 11,
American Airlines Flight 77, United Airlines Flight 175, and United Airlines Flight 93, and who suffered physical harm or death as a result of any of the crashes, as defined in Section 40101 of Title 49 of the United States Code and the related, applicable regulations, other than an individual identified by the Attorney General of the United States as a participant or conspirator in the terrorist-related aircraft crashes, or a representative or heir of such an individual.

**P02** (b) The statute of limitations for injury or death set forth in Section 335.1 shall apply to any action brought for injury to, or for the death of, any terrorist victim described in subdivision (a) and caused by the wrongful act or neglect of another, regardless of whether that action lapsed or was otherwise barred by time under California law predating the passage of this section and Section 335.1.
-/

/-!
## Choices made where the text is open

- P01: "any individual who died or was injured ... including persons who were present ... and who suffered physical harm or death". I read "including" as giving examples, so presence at the sites or on the flights is NOT required; death or injury from the crashes plus physical harm or death is enough. Should presence be required?
- P01: I required both "died or was injured as a consequence" and "suffered physical harm or death" (two header facts). Are they meant to be separate conditions?
- P01: The exclusion covers someone identified by the US Attorney General as a participant or conspirator, and also a representative or heir of such a person; I excluded both.
- P02: "caused by the wrongful act or neglect of another" is taken from the header fact actionForInjuryOrDeathByWrongfulAct. The action must also be for a terrorist victim; I required isTerroristVictim.
- P02: The length of the Section 335.1 period is outside this section, so it is not modelled.
- Whether presence at the sites, in the aftermath, or on the flights is a requirement or only illustrative ("including persons who were present ..."): injured and physically harmed person with presentAtSitesOrAftermathOrOnFlights false.
-/

/-!
## Points a checker marked as unclear or missing

- the code reads 'including persons who were present at ...' as illustrative, so presence at a site or on a flight is not required. That is a fair reading of 'including'.
- the length of the 335.1 period, and whether a particular filing is timely, are not computed.
-/

namespace CaliforniaLaw.CCP.S340_10

/-- Facts about one person and one civil action (P01, P02). -/
structure Case where
  /-- P01: the person died or was injured as a consequence of the September 11, 2001 terrorist-related aircraft crashes. -/
  diedOrInjuredFromCrashes : Bool := false
  /-- P01: the person was present at the World Trade Center, the Pentagon, the Shanksville crash site, or in the immediate aftermath, including flight crew and passengers of the four named flights. -/
  presentAtSitesOrAftermathOrOnFlights : Bool := false
  /-- P01: the person suffered physical harm or death as a result of any of the crashes. -/
  sufferedPhysicalHarmOrDeath : Bool := false
  /-- P01: the Attorney General of the United States identified the person as a participant or conspirator in the crashes. -/
  identifiedAsParticipantOrConspirator : Bool := false
  /-- P01: the person is a representative or heir of an individual identified as a participant or conspirator. -/
  representativeOrHeirOfParticipant : Bool := false
  /-- P02: the action is for injury to, or death of, the person and is caused by the wrongful act or neglect of another. -/
  actionForInjuryOrDeathByWrongfulAct : Bool := false
  deriving DecidableEq, Repr

/-- True when the person is a "terrorist victim" under P01. Does not cover limitation periods. -/
/- P01: "'terrorist victim' means any individual who died or was injured as a consequence of the
   terrorist-related aircraft crashes of September 11, 2001, including persons who were present at the
   World Trade Center ... and who suffered physical harm or death as a result of any of the crashes ...
   other than an individual identified by the Attorney General of the United States as a participant or
   conspirator ..., or a representative or heir of such an individual."
   Reading: "including" is illustrative, so presence is not required (see the open points above). -/
def isTerroristVictim (c : Case) : Bool :=
  c.diedOrInjuredFromCrashes && c.sufferedPhysicalHarmOrDeath &&
  !c.identifiedAsParticipantOrConspirator && !c.representativeOrHeirOfParticipant

/-- True when the Section 335.1 limitation period applies to the action under P02, even if the action had earlier lapsed under prior California law. Does not give the length of that period. -/
/- P02: "The statute of limitations for injury or death set forth in Section 335.1 shall apply to any
   action brought for injury to, or for the death of, any terrorist victim ... caused by the wrongful
   act or neglect of another, regardless of whether that action lapsed or was otherwise barred by time
   under California law predating the passage of this section". Prior lapse is irrelevant. -/
def section335_1Applies (c : Case) : Bool :=
  isTerroristVictim c && c.actionForInjuryOrDeathByWrongfulAct

#guard isTerroristVictim { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true, presentAtSitesOrAftermathOrOnFlights := true } == true
#guard isTerroristVictim { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true } == true
#guard isTerroristVictim { diedOrInjuredFromCrashes := true } == false
#guard isTerroristVictim { sufferedPhysicalHarmOrDeath := true } == false
#guard isTerroristVictim { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true, identifiedAsParticipantOrConspirator := true } == false
#guard isTerroristVictim { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true, representativeOrHeirOfParticipant := true } == false
#guard section335_1Applies { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true, actionForInjuryOrDeathByWrongfulAct := true } == true
#guard section335_1Applies { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true } == false
#guard section335_1Applies { actionForInjuryOrDeathByWrongfulAct := true } == false
#guard section335_1Applies { diedOrInjuredFromCrashes := true, sufferedPhysicalHarmOrDeath := true, identifiedAsParticipantOrConspirator := true, actionForInjuryOrDeathByWrongfulAct := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- victim all facts (P01): meets definition
#guard (isTerroristVictim {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true} == true)

-- default (P01): not injured
#guard (isTerroristVictim {} == false)

-- identified participant (P01): excluded
#guard (isTerroristVictim {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true, identifiedAsParticipantOrConspirator := true} == false)

-- heir of participant (P01): excluded
#guard (isTerroristVictim {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true, representativeOrHeirOfParticipant := true} == false)

-- no physical harm (P01): must suffer physical harm or death
#guard (isTerroristVictim {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := false} == false)

-- not died or injured from crashes (P01): must die or be injured as a consequence
#guard (isTerroristVictim {diedOrInjuredFromCrashes := false, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true} == false)

-- 335.1 applies (P02): victim, wrongful act action
#guard (section335_1Applies {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true, actionForInjuryOrDeathByWrongfulAct := true} == true)

-- 335.1 no wrongful-act action (P02): action must be for injury/death by wrongful act
#guard (section335_1Applies {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true, actionForInjuryOrDeathByWrongfulAct := false} == false)

-- 335.1 participant (P01 P02): not a terrorist victim
#guard (section335_1Applies {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true, identifiedAsParticipantOrConspirator := true, actionForInjuryOrDeathByWrongfulAct := true} == false)

-- 335.1 heir of participant (P01 P02): not a terrorist victim
#guard (section335_1Applies {diedOrInjuredFromCrashes := true, presentAtSitesOrAftermathOrOnFlights := true, sufferedPhysicalHarmOrDeath := true, representativeOrHeirOfParticipant := true, actionForInjuryOrDeathByWrongfulAct := true} == false)

-- 335.1 not injured (P01 P02): not a terrorist victim
#guard (section335_1Applies {actionForInjuryOrDeathByWrongfulAct := true} == false)

-- 335.1 default (P02): nothing
#guard (section335_1Applies {} == false)

end CaliforniaLaw.CCP.S340_10

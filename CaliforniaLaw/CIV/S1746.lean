/-!
# Civil Code § 1746

Status: **passed**

## The law

Stats. 2005, Ch. 638, Sec. 2 (AB 1179, 2005-06 session). In force from 2006-01-01.

**P01** For purposes of this title, the following definitions shall apply:

**P02** (a) “Minor” means any natural person who is under 18 years of age.

**P03** (b) “Person” means any natural person, partnership, firm, association, corporation, limited liability company, or other legal entity.

**P04** (c) “Video game” means any electronic amusement device that utilizes a computer, microprocessor, or similar
electronic circuitry and its own monitor, or is designed to be used with a television set or a computer monitor, that interacts with the user of the device.

**P05** (d) (1) “Violent video game” means a video game in which the range of options available to a player includes killing, maiming, dismembering, or sexually assaulting an image of a human being, if those acts are depicted in the game in a manner that does either of the following:

**P06** (A) Comes within all of the following descriptions:

**P07** (i) A reasonable person, considering the game as a whole, would find appeals to a deviant or morbid interest of minors.

**P08** (ii) It is patently offensive to prevailing standards in the community as to what is suitable for minors.

**P09** (iii) It causes the game, as a whole, to lack serious literary, artistic, political, or scientific value for minors.

**P10** (B) Enables the player to virtually inflict serious injury upon images of human beings or characters with substantially human characteristics in a manner which is especially heinous, cruel, or depraved in that it involves torture or serious physical abuse to the victim.

**P11** (2) For purposes of this subdivision, the following definitions apply:

**P12** (A) “Cruel” means that the player intends to virtually inflict a high degree of pain by torture or serious physical abuse of the victim in addition to killing the victim.

**P13** (B) “Depraved” means that the player relishes the virtual killing or
shows indifference to the suffering of the victim, as evidenced by torture or serious physical abuse of the victim.

**P14** (C) “Heinous” means shockingly atrocious.

**P15** For the killing depicted in a video game to be heinous, it must involve additional acts of torture or serious physical abuse of the victim as set apart from other killings.

**P16** (D) “Serious physical abuse” means a significant or considerable amount of injury or damage to the victim’s body which involves a substantial risk of death, unconsciousness, extreme physical pain, substantial disfigurement, or substantial impairment of the function of a bodily member, organ, or mental faculty.

**P17** Serious physical abuse, unlike torture, does not require that the victim be conscious of the abuse at the time it is inflicted.

**P18** However, the player must specifically intend the abuse apart from the killing.

**P19** (E) “Torture” includes mental as well as physical abuse of the victim.

**P20** In either case, the virtual victim must be conscious of the abuse at the time it is inflicted; and the player must specifically intend to virtually inflict severe mental or physical pain or suffering upon the victim, apart from killing the victim.

**P21** (3) Pertinent factors in determining whether a killing depicted in a video game is especially heinous, cruel, or depraved include infliction of gratuitous violence upon the victim beyond that necessary to commit the killing, needless mutilation of the victim’s body, and helplessness of the victim.
-/

/-!
## Choices made where the text is open

- Prong B: I read "especially heinous, cruel, or depraved in that it involves torture or serious physical abuse" as: (serious injury enabled) and (heinous or cruel or depraved) and (torture or serious physical abuse). The "in that" clause could instead be read as already built into each of the three flags. Please confirm.
- Heinous/cruel/depraved/torture/abuse are supplied as facts in the header; deciding them (and the reasonable-person tests in prong A) is for a court.
- P21 lists pertinent factors (gratuitous violence, needless mutilation, helplessness) that have no header fields; I do not model them.
- The word "or" in P05 ("killing, maiming, dismembering, or sexually assaulting") is a single header flag.
- P03 (definition of "person") is not used by any header function.
- "Minor" tests age under 18 only; the header gives age in whole years.
- Device without computer/microprocessor circuitry but designed for use with a TV or computer monitor: P04 can be read as "(circuitry and own monitor) or designed for TV/monitor", so whether circuitry is needed in the TV branch isn't settled.
- Prong B with serious injury and torture or serious physical abuse flagged, but none of heinous/cruel/depraved flagged: those definitions overlap with torture and serious physical abuse, so the outcome isn't settled.
- Prong B with heinous/cruel/depraved flagged but neither torture nor serious physical abuse flagged: P10 says "in that it involves torture or serious physical abuse", and the facts don't agree with each other.
-/

/-!
## Points a checker marked as unclear or missing

- Prong B (P10) reaches 'characters with substantially human characteristics', but the P05 gate speaks of 'an image of a human being'. The code applies the gate to both prongs, as P05's grammar does. A game whose only violence is against substantially-human non-human characters therefore fails. That is a fair reading of the text.
- The word 'especially' and the P21 factors (gratuitous violence, needless mutilation, helplessness) are left to the caller's setting of killingIsHeinous, isCruel and isDepraved. They are factors to weigh, not elements, so leaving them to the caller is acceptable.
- P03 (definition of 'person') is not modeled. It is a pure definition with no decision in this section that depends on it.
-/

namespace CaliforniaLaw.CIV.S1746

structure Case where
  /-- Age in years of the natural person asked about (P02). -/
  ageYears : Nat := 0
  /-- Electronic amusement device using a computer, microprocessor or similar circuitry (P04). -/
  isElectronicDeviceWithCircuitry : Bool := true
  /-- Has its own monitor, or is designed for use with a television set or computer monitor (P04). -/
  hasOwnOrConnectedMonitor : Bool := true
  /-- The device interacts with its user (P04). -/
  interactsWithUser : Bool := true
  /-- The player's options include killing, maiming, dismembering, or sexually assaulting an image of a human being (P05). -/
  optionsIncludeViolenceToHumanImage : Bool := false
  /-- Prong A(i): a reasonable person, considering the game as a whole, would find it appeals to a deviant or morbid interest of minors (P07). -/
  appealsToMorbidInterestOfMinors : Bool := false
  /-- Prong A(ii): patently offensive to prevailing community standards of what is suitable for minors (P08). -/
  patentlyOffensiveForMinors : Bool := false
  /-- Prong A(iii): the game as a whole lacks serious literary, artistic, political, or scientific value for minors (P09). -/
  lacksSeriousValueForMinors : Bool := false
  /-- Prong B: the game enables the player to virtually inflict serious injury on images of humans or substantially human characters (P10). -/
  enablesSeriousInjuryToHumanImages : Bool := false
  /-- The game involves torture: the virtual victim is conscious of the abuse (mental or physical) and the player specifically intends to inflict severe pain or suffering apart from killing (P19, P20). -/
  involvesTorture : Bool := false
  /-- The game involves serious physical abuse: significant injury with substantial risk of death, unconsciousness, extreme pain, disfigurement or impairment, and the player specifically intends the abuse apart from the killing (P16-P18). Victim need not be conscious. -/
  involvesSeriousPhysicalAbuse : Bool := false
  /-- Heinous (shockingly atrocious): the killing involves additional acts of torture or serious abuse beyond other killings (P14, P15). -/
  killingIsHeinous : Bool := false
  /-- Cruel: the player intends to inflict a high degree of pain by torture or serious physical abuse in addition to killing (P12). -/
  isCruel : Bool := false
  /-- Depraved: the player relishes the virtual killing or shows indifference to the victim's suffering, as evidenced by torture or serious physical abuse (P13). -/
  isDepraved : Bool := false
  deriving DecidableEq, Repr

/-- Whether the game is a video game (helper). -/
/- P04: "'Video game' means any electronic amusement device that utilizes a computer, microprocessor,
   or similar electronic circuitry and its own monitor, or is designed to be used with a television
   set or a computer monitor, that interacts with the user of the device." -/
def isVideoGame (c : Case) : Bool :=
  c.isElectronicDeviceWithCircuitry && c.hasOwnOrConnectedMonitor && c.interactsWithUser

/-- Whether the game is a "violent video game" under subdivision (d): a video game with violent options, depicted either
under prong A (all of its three descriptions) or prong B (serious injury that is especially heinous, cruel, or depraved
through torture or serious physical abuse). Does NOT cover any restriction on sale or rental. -/
/- P05: "'Violent video game' means a video game in which the range of options available to a player
   includes killing, maiming, dismembering, or sexually assaulting an image of a human being, if those
   acts are depicted in the game in a manner that does either of the following:"
   P06: "(A) Comes within all of the following descriptions:" (P07, P08, P09: all three).
   P10: "(B) Enables the player to virtually inflict serious injury upon images of human beings ... in
   a manner which is especially heinous, cruel, or depraved in that it involves torture or serious
   physical abuse to the victim."
   Prong B: any one of heinous, cruel, depraved, and (torture or serious physical abuse). -/
def isViolentVideoGame (c : Case) : Bool :=
  isVideoGame c && c.optionsIncludeViolenceToHumanImage &&
  ((c.appealsToMorbidInterestOfMinors && c.patentlyOffensiveForMinors && c.lacksSeriousValueForMinors) ||
   (c.enablesSeriousInjuryToHumanImages &&
    (c.killingIsHeinous || c.isCruel || c.isDepraved) &&
    (c.involvesTorture || c.involvesSeriousPhysicalAbuse)))

/-- Whether the person (age in `ageYears`) is a "minor" (under 18) (P02). -/
/- P02: "'Minor' means any natural person who is under 18 years of age." -/
def isMinor (c : Case) : Bool := decide (c.ageYears < 18)

#guard isMinor { ageYears := 17 } == true
#guard isMinor { ageYears := 18 } == false
#guard isMinor { ageYears := 0 } == true
#guard isMinor { ageYears := 19 } == false
#guard isViolentVideoGame {} == false
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == true
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := false } == false
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := false, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := false, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, isCruel := true, involvesTorture := true } == true
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, isDepraved := true, involvesSeriousPhysicalAbuse := true } == true
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, killingIsHeinous := true } == false
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, involvesTorture := true } == false
#guard isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := false, isCruel := true, involvesTorture := true } == false
#guard isViolentVideoGame { isElectronicDeviceWithCircuitry := false, optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 17 is minor (P02): under 18
#guard (isMinor { ageYears := 17 } == true)

-- age 18 not minor (P02): not under 18
#guard (isMinor { ageYears := 18 } == false)

-- age 19 not minor (P02): over 18
#guard (isMinor { ageYears := 19 } == false)

-- age 0 is minor (P02): under 18
#guard (isMinor { ageYears := 0 } == true)

-- prong A all three met (P04 P05 P06 P07 P08 P09): video game with violent options depicted meeting all of prong A
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == true)

-- prong A missing morbid appeal (P06 P07): prong A needs all three; prong B not met
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := false, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false)

-- prong A missing patently offensive (P06 P08): prong A needs all three; prong B not met
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := false, lacksSeriousValueForMinors := true } == false)

-- prong A missing lack of value (P06 P09): prong A needs all three; prong B not met
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := false } == false)

-- prong A met but no violent options (P05): options must include killing, maiming, dismembering or sexually assaulting a human image
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := false, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false)

-- prong B heinous via torture (P05 P10 P14 P15 P19 P20): serious injury, especially heinous, involving torture
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, involvesTorture := true, killingIsHeinous := true } == true)

-- prong B cruel via serious physical abuse (P05 P10 P12 P16): serious injury, cruel, involving serious physical abuse
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, involvesSeriousPhysicalAbuse := true, isCruel := true } == true)

-- prong B depraved via serious physical abuse (P05 P10 P13 P16): serious injury, depraved, involving serious physical abuse
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, involvesSeriousPhysicalAbuse := true, isDepraved := true } == true)

-- prong B without enabling serious injury (P10): prong B requires enabling serious injury; prong A not met
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := false, involvesTorture := true, killingIsHeinous := true } == false)

-- serious injury only, nothing heinous/cruel/depraved (P10): prong B requires especially heinous, cruel or depraved manner involving torture or serious physical abuse
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true } == false)

-- prong B met but no violent options (P05 P10): violent options requirement of P05 not met
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := false, enablesSeriousInjuryToHumanImages := true, involvesTorture := true, killingIsHeinous := true, isCruel := true, isDepraved := true, involvesSeriousPhysicalAbuse := true } == false)

-- no monitor, prong A met (P04): no own monitor and not designed for TV/monitor: not a video game
#guard (isViolentVideoGame { hasOwnOrConnectedMonitor := false, optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false)

-- no interaction, prong A met (P04): video game must interact with the user
#guard (isViolentVideoGame { interactsWithUser := false, optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true } == false)

-- no monitor, prong B met (P04 P10): not a video game
#guard (isViolentVideoGame { hasOwnOrConnectedMonitor := false, optionsIncludeViolenceToHumanImage := true, enablesSeriousInjuryToHumanImages := true, involvesTorture := true, killingIsHeinous := true } == false)

-- both prongs met (P05 P06 P10): either prong suffices
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, patentlyOffensiveForMinors := true, lacksSeriousValueForMinors := true, enablesSeriousInjuryToHumanImages := true, involvesTorture := true, isCruel := true } == true)

-- default case (P05): no violent options, no prong met
#guard (isViolentVideoGame {} == false)

-- prong A partial plus prong B met (P05 P06 P10): prong B alone suffices
#guard (isViolentVideoGame { optionsIncludeViolenceToHumanImage := true, appealsToMorbidInterestOfMinors := true, enablesSeriousInjuryToHumanImages := true, involvesSeriousPhysicalAbuse := true, killingIsHeinous := true } == true)

end CaliforniaLaw.CIV.S1746

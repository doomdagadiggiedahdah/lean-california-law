/-!
# Business and Professions Code § 17529.2

Status: **passed**

## The law

Stats. 2003, Ch. 487, Sec. 1 (SB 186, 2003-04 session). In force from 2004-01-01.

**P01** Notwithstanding any other provision of law, a person or entity may not do any of the following:

**P02** (a) Initiate or advertise in an unsolicited commercial e-mail advertisement from California or advertise in an unsolicited commercial e-mail advertisement sent from California.

**P03** (b) Initiate or advertise in an unsolicited commercial e-mail advertisement to a California electronic mail address, or advertise in an unsolicited commercial e-mail
advertisement sent to a California electronic mail address.

**P04** (c) The provisions of this section are severable.

**P05** If any provision of this section or its application is held invalid, that invalidity shall not affect any other provision or application that can be given effect without the invalid provision or application.
-/

/-!
## Points a checker marked as unclear or missing

- Unsolicited and commercial-advertisement are merged into one flag, so neither can be tested on its own. Severability (P04-P05) is not modelled; it does not affect the prohibition.
-/

namespace CaliforniaLaw.BPC.S17529_2

/-- Where the e-mail is sent from / to (P02, P03). -/
structure Case where
  /-- The e-mail is an unsolicited commercial e-mail advertisement (P02, P03). -/
  unsolicitedCommercialAd : Bool := false
  /-- The advertisement is sent from California (P02). -/
  sentFromCalifornia : Bool := false
  /-- The advertisement is sent to a California electronic mail address (P03). -/
  sentToCaliforniaAddress : Bool := false
  /-- The person or entity initiated the e-mail (P02, P03). -/
  initiated : Bool := false
  /-- The person or entity advertised in the e-mail (P02, P03). -/
  advertised : Bool := false
  deriving DecidableEq, Repr

/-- True if the person or entity is prohibited by this section from the e-mail described (initiating or advertising an unsolicited commercial e-mail ad from California or to a California address). Does NOT cover remedies, penalties, or other sections. -/
-- P01: "Notwithstanding any other provision of law, a person or entity may not do any of the following:"
-- P02: "(a) Initiate or advertise in an unsolicited commercial e-mail advertisement from California
-- or advertise in an unsolicited commercial e-mail advertisement sent from California."
-- P03: "(b) Initiate or advertise in an unsolicited commercial e-mail advertisement to a California
-- electronic mail address, or advertise in ... sent to a California electronic mail address."
-- The (a) and (b) items are alternatives: prohibited if the ad is unsolicited commercial, the person
-- initiated or advertised, and it is from California or to a California address.
def isProhibited (c : Case) : Bool :=
  c.unsolicitedCommercialAd && (c.initiated || c.advertised)
    && (c.sentFromCalifornia || c.sentToCaliforniaAddress)

#guard isProhibited { unsolicitedCommercialAd := true, initiated := true, sentFromCalifornia := true } = true
#guard isProhibited { unsolicitedCommercialAd := true, advertised := true, sentFromCalifornia := true } = true
#guard isProhibited { unsolicitedCommercialAd := true, initiated := true, sentToCaliforniaAddress := true } = true
#guard isProhibited { unsolicitedCommercialAd := true, advertised := true, sentToCaliforniaAddress := true } = true
#guard isProhibited { unsolicitedCommercialAd := true, advertised := true, sentFromCalifornia := true, sentToCaliforniaAddress := true } = true
#guard isProhibited { initiated := true, sentFromCalifornia := true } = false
#guard isProhibited { unsolicitedCommercialAd := true, initiated := true } = false
#guard isProhibited { unsolicitedCommercialAd := true, sentFromCalifornia := true, sentToCaliforniaAddress := true } = false
#guard isProhibited {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- initiated from California (P02): initiate from California
#guard (isProhibited {unsolicitedCommercialAd := true, sentFromCalifornia := true, initiated := true} == true)

-- advertised from California (P02): advertise in ad sent from California
#guard (isProhibited {unsolicitedCommercialAd := true, sentFromCalifornia := true, advertised := true} == true)

-- initiated to California address (P03): initiate to California address
#guard (isProhibited {unsolicitedCommercialAd := true, sentToCaliforniaAddress := true, initiated := true} == true)

-- advertised to California address (P03): advertise in ad to California address
#guard (isProhibited {unsolicitedCommercialAd := true, sentToCaliforniaAddress := true, advertised := true} == true)

-- neither from nor to California (P02 P03): no California link
#guard (isProhibited {unsolicitedCommercialAd := true, initiated := true, advertised := true} == false)

-- not unsolicited commercial ad (P02 P03): only unsolicited commercial e-mail ads
#guard (isProhibited {unsolicitedCommercialAd := false, sentFromCalifornia := true, sentToCaliforniaAddress := true, initiated := true, advertised := true} == false)

-- neither initiated nor advertised (P02 P03): person did neither act
#guard (isProhibited {unsolicitedCommercialAd := true, sentFromCalifornia := true, sentToCaliforniaAddress := true} == false)

-- from and to California (P02 P03): both prohibitions met
#guard (isProhibited {unsolicitedCommercialAd := true, sentFromCalifornia := true, sentToCaliforniaAddress := true, initiated := true, advertised := true} == true)

-- to California, initiated and advertised (P03): to California address
#guard (isProhibited {unsolicitedCommercialAd := true, sentToCaliforniaAddress := true, initiated := true, advertised := true} == true)

-- from California, initiated and advertised (P02): from California
#guard (isProhibited {unsolicitedCommercialAd := true, sentFromCalifornia := true, initiated := true, advertised := true} == true)

-- not ad, from California, initiated (P02): not an unsolicited commercial ad
#guard (isProhibited {unsolicitedCommercialAd := false, sentFromCalifornia := true, initiated := true} == false)

-- not ad, to California, advertised (P03): not an unsolicited commercial ad
#guard (isProhibited {unsolicitedCommercialAd := false, sentToCaliforniaAddress := true, advertised := true} == false)

-- nothing (P02 P03): no facts
#guard (isProhibited {} == false)

end CaliforniaLaw.BPC.S17529_2

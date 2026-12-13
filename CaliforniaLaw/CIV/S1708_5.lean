/-!
# Civil Code § 1708.5

Status: **passed**

## The law

Stats. 2021, Ch. 613, Sec. 1 (AB 453, 2021-22 session). In force from 2022-01-01.

**P01** (a) A person commits a sexual battery who does any of the following:

**P02** (1) Acts with the intent to cause a harmful or offensive contact with an intimate part of another, and a sexually offensive contact with that person directly or indirectly results.

**P03** (2) Acts with the intent to cause a harmful or offensive contact with another by use of the person’s intimate part, and a sexually offensive contact with that person directly or indirectly results.

**P04** (3) Acts to cause an imminent apprehension of the conduct described in paragraph

**P05** (1) or (2), and a sexually offensive contact with that person directly or indirectly results.

**P06** (4) Causes contact between a sexual organ, from which a condom has been removed, and the intimate part of another who did not verbally consent to the condom being removed.

**P07** (5) Causes contact between an intimate part of the person and a sexual organ of another from which the person removed a condom without verbal consent.

**P08** (b) A person who commits a sexual battery upon another is liable
to that person for damages, including, but not limited to, general damages, special damages, and punitive damages.

**P09** (c) The court in an action pursuant to this section may award equitable relief, including, but not limited to, an injunction, costs, and any other relief the court deems proper.

**P10** (d) For the purposes of this
section:

**P11** (1) “Intimate part” means the sexual organ, anus, groin, or buttocks of any person, or the breast of a female.

**P12** (2) “Offensive contact” means contact that offends a reasonable sense of personal dignity.

**P13** (e) The rights and remedies provided in this section are in addition to any other rights and remedies provided by law.
-/

/-!
## Choices made where the text is open

- Paragraph (a)(3) says "acts to cause an imminent apprehension of the conduct described in paragraph (1) or (2)". I read it as: the actor acted to cause such apprehension, and a sexually offensive contact resulted. It is unclear whether the contact must be the conduct apprehended.
- Paragraphs (a)(4) and (a)(5) do not mention intent or a sexually offensive contact result. I treat the condom facts alone as enough.
- "Harmful or offensive" (intent) versus "sexually offensive" (result) are different words. I treat "sexually offensive" as a given fact, since the section does not define it.
- Paragraph (a)(4) says "verbally consent" and (a)(5) says "without verbal consent". Whether non-verbal consent counts is left to a court.
- Header gap: no fact says who the injured person is in (a)(4) and (a)(5). Liability under (b) is assumed to follow from a sexual battery and is not modelled apart from that.
-/

namespace CaliforniaLaw.CIV.S1708_5

/-- One person's act toward another. -/
structure Case where
  /-- Actor intended a harmful or offensive contact with an intimate part (sexual organ, anus, groin,
  buttocks, or female breast, P11) of another (P02). -/
  intendedContactWithOthersIntimatePart : Bool := false
  /-- Actor intended a harmful or offensive contact with another by use of the actor's own intimate
  part (P03). -/
  intendedContactUsingOwnIntimatePart : Bool := false
  /-- Actor acted to cause imminent apprehension of the conduct in the two fields above (P04, P05). -/
  actedToCauseImminentApprehension : Bool := false
  /-- A sexually offensive contact with that person directly or indirectly resulted (P02-P05). -/
  sexuallyOffensiveContactResulted : Bool := false
  /-- Actor caused contact between a sexual organ from which a condom had been removed and another's
  intimate part, and the other did not verbally consent to the removal (P06). -/
  condomRemovedContactOtherNoVerbalConsent : Bool := false
  /-- Actor caused contact between actor's intimate part and another's sexual organ from which the
  actor removed a condom without verbal consent (P07). -/
  actorRemovedCondomNoVerbalConsent : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person commits sexual battery under subdivision (a) (P01-P07), which makes them liable
for damages (P08). Does not cover amount of damages or equitable relief. -/
-- "A person commits a sexual battery who does any of the following: (1) Acts with the intent to cause
-- a harmful or offensive contact with an intimate part of another, and a sexually offensive contact
-- with that person directly or indirectly results. (2) Acts with the intent to cause a harmful or
-- offensive contact with another by use of the person's intimate part, and a sexually offensive
-- contact ... results. (3) Acts to cause an imminent apprehension of the conduct described in
-- paragraph (1) or (2), and a sexually offensive contact with that person ... results. (4) Causes
-- contact between a sexual organ, from which a condom has been removed, and the intimate part of
-- another who did not verbally consent ... (5) Causes contact between an intimate part of the person
-- and a sexual organ of another from which the person removed a condom without verbal consent."
-- "any of the following" means the paragraphs are alternatives.
def commitsSexualBattery (c : Case) : Bool :=
  (c.intendedContactWithOthersIntimatePart && c.sexuallyOffensiveContactResulted)
    || (c.intendedContactUsingOwnIntimatePart && c.sexuallyOffensiveContactResulted)
    || (c.actedToCauseImminentApprehension && c.sexuallyOffensiveContactResulted)
    || c.condomRemovedContactOtherNoVerbalConsent
    || c.actorRemovedCondomNoVerbalConsent

#guard commitsSexualBattery { intendedContactWithOthersIntimatePart := true, sexuallyOffensiveContactResulted := true } == true
#guard commitsSexualBattery { intendedContactWithOthersIntimatePart := true } == false
#guard commitsSexualBattery { intendedContactUsingOwnIntimatePart := true, sexuallyOffensiveContactResulted := true } == true
#guard commitsSexualBattery { intendedContactUsingOwnIntimatePart := true } == false
#guard commitsSexualBattery { actedToCauseImminentApprehension := true, sexuallyOffensiveContactResulted := true } == true
#guard commitsSexualBattery { actedToCauseImminentApprehension := true } == false
#guard commitsSexualBattery { sexuallyOffensiveContactResulted := true } == false
#guard commitsSexualBattery { condomRemovedContactOtherNoVerbalConsent := true } == true
#guard commitsSexualBattery { actorRemovedCondomNoVerbalConsent := true } == true
#guard commitsSexualBattery {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- intended contact with other's intimate part, contact results (P01 P02): (a)(1)
#guard (commitsSexualBattery {intendedContactWithOthersIntimatePart := true, sexuallyOffensiveContactResulted := true} == true)

-- intended contact with other's intimate part, no contact (P02): a sexually offensive contact must result
#guard (commitsSexualBattery {intendedContactWithOthersIntimatePart := true, sexuallyOffensiveContactResulted := false} == false)

-- contact using own intimate part, results (P03): (a)(2)
#guard (commitsSexualBattery {intendedContactUsingOwnIntimatePart := true, sexuallyOffensiveContactResulted := true} == true)

-- contact using own intimate part, no contact (P03): a contact must result
#guard (commitsSexualBattery {intendedContactUsingOwnIntimatePart := true, sexuallyOffensiveContactResulted := false} == false)

-- imminent apprehension, contact results (P04 P05): (a)(3)
#guard (commitsSexualBattery {actedToCauseImminentApprehension := true, sexuallyOffensiveContactResulted := true} == true)

-- imminent apprehension, no contact (P04 P05): a contact must result
#guard (commitsSexualBattery {actedToCauseImminentApprehension := true, sexuallyOffensiveContactResulted := false} == false)

-- condom removed, other did not verbally consent (P06): (a)(4) needs no separate resulting contact
#guard (commitsSexualBattery {condomRemovedContactOtherNoVerbalConsent := true} == true)

-- actor removed condom without verbal consent (P07): (a)(5)
#guard (commitsSexualBattery {actorRemovedCondomNoVerbalConsent := true} == true)

-- nothing (P01): no paragraph met
#guard (commitsSexualBattery {} == false)

-- contact resulted but no intent or act (P02 P03 P05): requires the intent or act
#guard (commitsSexualBattery {sexuallyOffensiveContactResulted := true} == false)

-- intent without result, plus condom removal (P02 P06): (a)(4) independently met
#guard (commitsSexualBattery {intendedContactWithOthersIntimatePart := true, condomRemovedContactOtherNoVerbalConsent := true} == true)

-- all facts true (P01 P02 P03 P05 P06 P07): any paragraph suffices
#guard (commitsSexualBattery {intendedContactWithOthersIntimatePart := true, intendedContactUsingOwnIntimatePart := true, actedToCauseImminentApprehension := true, sexuallyOffensiveContactResulted := true, condomRemovedContactOtherNoVerbalConsent := true, actorRemovedCondomNoVerbalConsent := true} == true)

-- apprehension and own part intent, no contact (P03 P05): neither has resulting contact
#guard (commitsSexualBattery {intendedContactUsingOwnIntimatePart := true, actedToCauseImminentApprehension := true} == false)

end CaliforniaLaw.CIV.S1708_5

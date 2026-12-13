/-!
# Business and Professions Code § 17502

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 3 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** This article does not apply to any visual or sound radio broadcasting station, to any internet service provider or commercial online service, or to any publisher of a newspaper, magazine, or other publication, who broadcasts or publishes, including over the Internet, an advertisement in good faith, without knowledge of its false, deceptive, or misleading character.
-/

/-!
## Choices made where the text is open

- Does the "who broadcasts or publishes ... in good faith, without knowledge" clause qualify all listed entities (radio, internet service providers, online services, publishers), or only the last one (publishers)? I applied it to all.
- Must the entity act in good faith AND lack knowledge, or is either enough? I required both.
- Is an entity that did not broadcast or publish the ad at all exempt? I said no, since the exemption is tied to broadcasting or publishing.
- A listed entity that did not itself broadcast or publish the advertisement (broadcastOrPublished false): the section does not say whether the article applies to it.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies the 'who broadcasts or publishes ... in good faith, without knowledge' clause to all listed entities and requires both good faith and no knowledge. This matches the plain reading.
-/

namespace CaliforniaLaw.BPC.S17502

/-- Kind of the entity that ran the advertisement. -/
inductive Entity where
  /-- Visual or sound radio broadcasting station (P01). -/
  | radioStation
  /-- Internet service provider (P01). -/
  | internetServiceProvider
  /-- Commercial online service (P01). -/
  | commercialOnlineService
  /-- Publisher of a newspaper, magazine, or other publication (P01). -/
  | publisher
  /-- Any other entity. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an advertisement. -/
structure Case where
  /-- The kind of entity. -/
  entity : Entity := Entity.other
  /-- It broadcast or published the advertisement, including over the Internet (P01). -/
  broadcastOrPublished : Bool := true
  /-- It did so in good faith (P01). -/
  goodFaith : Bool := true
  /-- It had knowledge of the advertisement's false, deceptive, or misleading character (P01). -/
  hadKnowledge : Bool := false
  deriving DecidableEq, Repr

/- Helper: the entity is one of the four listed kinds. -/
def listedEntity (e : Entity) : Bool :=
  match e with
  | Entity.radioStation => true
  | Entity.internetServiceProvider => true
  | Entity.commercialOnlineService => true
  | Entity.publisher => true
  | Entity.other => false

/-- Whether the article does NOT apply to this entity (true = exempt). Does not cover liability of the advertiser. -/
/- "This article does not apply to any visual or sound radio broadcasting station, to any internet
   service provider or commercial online service, or to any publisher of a newspaper, magazine, or
   other publication, who broadcasts or publishes, including over the Internet, an advertisement
   in good faith, without knowledge of its false, deceptive, or misleading character."
   Plainest reading: the "who ..." clause applies to all listed entities, and both good faith and
   lack of knowledge are required (see the open points above). -/
def articleExempt (c : Case) : Bool :=
  listedEntity c.entity && c.broadcastOrPublished && c.goodFaith && !c.hadKnowledge

-- Tests
#guard articleExempt { entity := Entity.radioStation } == true
#guard articleExempt { entity := Entity.internetServiceProvider } == true
#guard articleExempt { entity := Entity.commercialOnlineService } == true
#guard articleExempt { entity := Entity.publisher } == true
#guard articleExempt { entity := Entity.other } == false
#guard articleExempt { entity := Entity.publisher, hadKnowledge := true } == false
#guard articleExempt { entity := Entity.publisher, goodFaith := false } == false
#guard articleExempt { entity := Entity.radioStation, goodFaith := false, hadKnowledge := true } == false
#guard articleExempt { entity := Entity.radioStation, broadcastOrPublished := false } == false
#guard articleExempt {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- radio station good faith (P01): broadcaster in good faith without knowledge
#guard (articleExempt {entity := Entity.radioStation} == true)

-- ISP good faith (P01): listed
#guard (articleExempt {entity := Entity.internetServiceProvider} == true)

-- commercial online service (P01): listed
#guard (articleExempt {entity := Entity.commercialOnlineService} == true)

-- publisher good faith (P01): listed
#guard (articleExempt {entity := Entity.publisher} == true)

-- other entity (P01): not listed
#guard (articleExempt {entity := Entity.other} == false)

-- publisher with knowledge (P01): must be without knowledge
#guard (articleExempt {entity := Entity.publisher, hadKnowledge := true} == false)

-- radio not good faith (P01): must be in good faith
#guard (articleExempt {entity := Entity.radioStation, goodFaith := false} == false)

-- ISP bad faith and knowledge (P01): both conditions fail
#guard (articleExempt {entity := Entity.internetServiceProvider, goodFaith := false, hadKnowledge := true} == false)

-- online service with knowledge (P01): knowledge defeats exemption
#guard (articleExempt {entity := Entity.commercialOnlineService, hadKnowledge := true} == false)

-- other entity good faith no knowledge (P01): entity not listed
#guard (articleExempt {entity := Entity.other, goodFaith := true, hadKnowledge := false} == false)

-- radio with knowledge (P01): knowledge
#guard (articleExempt {entity := Entity.radioStation, hadKnowledge := true} == false)

-- publisher not good faith (P01): good faith required
#guard (articleExempt {entity := Entity.publisher, goodFaith := false} == false)

end CaliforniaLaw.BPC.S17502

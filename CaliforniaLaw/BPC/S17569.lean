/-!
# Business and Professions Code § 17569

Status: **passed**

## The law

Stats. 1965, Ch. 996. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** It is unlawful to barter, trade, sell, or offer for sale or trade, any article represented as made by authentic American Indian labor or workmanship, unless the basic article was produced wholly by American Indian labor or workmanship.

**P02** Any article bearing a trademark or label registered by Indian persons, groups, bands, tribes, pueblos, or communities with the Indian Arts and Crafts Board in Washington, D.C., or with the American Indian Historical Society, Incorporated, in San Francisco, California, shall be presumed to be authentic.

**P03** Only those articles bearing a registered trademark or label
of authentic Indian labor or workmanship may be deemed an art or craft of authentic Indian labor or workmanship.
-/

/-!
## Choices made where the text is open

- P03 says only articles with a registered mark "may be deemed" authentic, but P01 makes an unmarked article lawful if actually made wholly by Indian labor. Read as: P03 limits deeming only; P01's actual-production exception still applies (as the header directs).
- P02 presumption is treated as rebuttable and as applying only when production is not established; the section does not say who may rebut it or how.
- P03's "registered trademark or label" is read as the same two registrations named in P02 (per the header).
- Article established as wholly Indian-made but bearing no registered mark: P01 makes the dealing lawful, but P03 says only marked articles may be deemed authentic Indian work, so the result is not settled by the words.
- Article bearing a registered mark but established as not Indian-made: whether it "may be deemed" authentic under P03 (necessary condition only) is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- an article established as wholly Indian-made but bearing no registered mark is treated as lawful to sell under P01's 'unless' clause, even though P03 says only marked articles may be 'deemed' authentic. P03 can be read as either barring such sales or only governing designation; the code picks the P01 reading.
- P03's 'registered trademark or label' is read as the same two registries named in P02.
- the P02 presumption is treated as rebuttable (proven non-Indian production overrides a mark); 'presumed' supports this.
-/

namespace CaliforniaLaw.BPC.S17569

/-- Facts about one article and one dealing in it. -/
structure Case where
  /-- The person barters, trades, sells, or offers for sale or trade the article (P01). -/
  bartersTradesOrSells : Bool := false
  /-- The article is represented as made by authentic American Indian labor or workmanship (P01). -/
  representedAsAuthenticIndianMade : Bool := false
  /-- What is established about whether the basic article was actually produced wholly by American Indian labor or workmanship (P01).
      `some true` = established that it was; `some false` = established that it was not;
      `none` = production is not established either way, so only the P02/P03 mark rule is available. -/
  producedWhollyByIndianLabor : Option Bool := none
  /-- The article bears a trademark or label registered by Indian persons, groups, bands, tribes, pueblos or communities with the Indian Arts and Crafts Board in Washington, D.C., or with the American Indian Historical Society, Incorporated, in San Francisco (P02). P03's "registered trademark or label" is read as the same two registrations; a mark registered with any other registry makes this field false. -/
  bearsRegisteredMarkOrLabel : Bool := false
  deriving DecidableEq, Repr

/-- Whether the dealing is unlawful under P01 (true = unlawful). Not unlawful unless the person trades/sells and the article is represented as authentic Indian-made.
If production is established (`some`), that actual fact decides: `some false` is unlawful, `some true` lawful, even if a registered mark is present (P02 is only a rebuttable presumption).
If production is `none`, a registered mark means the article is presumed authentic (lawful); with no mark and production not established it is not shown authentic (P03), so unlawful.
Does not cover penalties. -/
-- "It is unlawful to barter, trade, sell, or offer for sale or trade, any article represented as made by
-- authentic American Indian labor or workmanship, unless the basic article was produced wholly by American
-- Indian labor or workmanship."
-- "Any article bearing a trademark or label registered ... shall be presumed to be authentic."
def dealingIsUnlawful (c : Case) : Bool :=
  if c.bartersTradesOrSells && c.representedAsAuthenticIndianMade then
    match c.producedWhollyByIndianLabor with
    | some true => false
    | some false => true
    | none => !c.bearsRegisteredMarkOrLabel
  else false

/-- Whether the article may be deemed an art or craft of authentic Indian labor or workmanship (P03: only if it bears a registered mark or label as in `bearsRegisteredMarkOrLabel`). -/
-- "Only those articles bearing a registered trademark or label of authentic Indian labor or workmanship
-- may be deemed an art or craft of authentic Indian labor or workmanship."
def mayBeDeemedAuthentic (c : Case) : Bool :=
  c.bearsRegisteredMarkOrLabel

#guard dealingIsUnlawful { bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some false } = true
#guard dealingIsUnlawful { bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some true } = false
#guard dealingIsUnlawful { bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some false, bearsRegisteredMarkOrLabel := true } = true
#guard dealingIsUnlawful { bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, bearsRegisteredMarkOrLabel := true } = false
#guard dealingIsUnlawful { bartersTradesOrSells := true, representedAsAuthenticIndianMade := true } = true
#guard dealingIsUnlawful { bartersTradesOrSells := false, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some false } = false
#guard dealingIsUnlawful { bartersTradesOrSells := true, representedAsAuthenticIndianMade := false, producedWhollyByIndianLabor := some false } = false
#guard mayBeDeemedAuthentic { bearsRegisteredMarkOrLabel := true } = true
#guard mayBeDeemedAuthentic { producedWhollyByIndianLabor := some true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not dealing (P01): no barter, trade, sale or offer
#guard (dealingIsUnlawful {bartersTradesOrSells := false, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some false} == false)

-- not represented as Indian-made (P01): no representation of authenticity
#guard (dealingIsUnlawful {bartersTradesOrSells := true, representedAsAuthenticIndianMade := false, producedWhollyByIndianLabor := some false} == false)

-- established not Indian-made, no mark (P01): not produced wholly by Indian labor
#guard (dealingIsUnlawful {bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some false} == true)

-- established not Indian-made, with mark (P01 P02): presumption yields to the established fact
#guard (dealingIsUnlawful {bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some false, bearsRegisteredMarkOrLabel := true} == true)

-- established Indian-made, with mark (P01 P02): wholly Indian-made and marked
#guard (dealingIsUnlawful {bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := some true, bearsRegisteredMarkOrLabel := true} == false)

-- unknown production, with mark (P02): presumed authentic
#guard (dealingIsUnlawful {bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := (none : Option Bool), bearsRegisteredMarkOrLabel := true} == false)

-- unknown production, no mark (P01 P03): only marked articles may be deemed authentic
#guard (dealingIsUnlawful {bartersTradesOrSells := true, representedAsAuthenticIndianMade := true, producedWhollyByIndianLabor := (none : Option Bool), bearsRegisteredMarkOrLabel := false} == true)

-- default (P01): no dealing
#guard (dealingIsUnlawful {} == false)

-- not dealing with mark and unknown (P01): no dealing
#guard (dealingIsUnlawful {representedAsAuthenticIndianMade := true} == false)

-- deemed: mark, unknown production (P02 P03): bears registered mark
#guard (mayBeDeemedAuthentic {bearsRegisteredMarkOrLabel := true} == true)

-- deemed: no mark (P03): only marked articles
#guard (mayBeDeemedAuthentic {bearsRegisteredMarkOrLabel := false} == false)

-- deemed: no mark though Indian-made (P03): only marked articles, regardless of production
#guard (mayBeDeemedAuthentic {bearsRegisteredMarkOrLabel := false, producedWhollyByIndianLabor := some true} == false)

-- deemed: mark and Indian-made (P02 P03): marked and authentic
#guard (mayBeDeemedAuthentic {bearsRegisteredMarkOrLabel := true, producedWhollyByIndianLabor := some true} == true)

end CaliforniaLaw.BPC.S17569

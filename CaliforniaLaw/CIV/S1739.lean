/-!
# Civil Code § 1739

Status: **passed**

## The law

Stats. 1977, Ch. 69. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** No person shall sell, advertise for sale, or offer for sale any political item which is purported to be an original political item but which is not in fact an original political item.
-/

/-!
## Points a checker marked as unclear or missing

- 'political item' and 'original' are not defined in the section. The code takes them as plain Bool inputs, which is a fair choice.
- the section says nothing about knowledge or intent. The code has no intent element either, which follows the words.
-/

namespace CaliforniaLaw.CIV.S1739

/-- The kind of act done. -/
inductive Act where
  /-- P01: actually selling the item. -/
  | sell
  /-- P01: advertising the item for sale. -/
  | advertise
  /-- P01: offering the item for sale. -/
  | offer
  /-- Some other act, such as buying or displaying. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one transaction under CIV 1739. -/
structure Case where
  /-- P01: the act done by the person. -/
  act : Act := Act.other
  /-- P01: the item is a political item. -/
  isPoliticalItem : Bool := false
  /-- P01: the item is purported (represented) to be an original political item. -/
  purportedOriginal : Bool := false
  /-- P01: the item is in fact an original political item. -/
  isActuallyOriginal : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is prohibited by CIV 1739 (P01). Does NOT cover penalties or remedies. -/
-- "No person shall sell, advertise for sale, or offer for sale any political item which is
-- purported to be an original political item but which is not in fact an original political item."
def isProhibited (c : Case) : Bool :=
  (c.act == Act.sell || c.act == Act.advertise || c.act == Act.offer)
    && c.isPoliticalItem && c.purportedOriginal && !c.isActuallyOriginal

#guard isProhibited { act := Act.sell, isPoliticalItem := true, purportedOriginal := true } == true
#guard isProhibited { act := Act.advertise, isPoliticalItem := true, purportedOriginal := true } == true
#guard isProhibited { act := Act.offer, isPoliticalItem := true, purportedOriginal := true } == true
#guard isProhibited { act := Act.other, isPoliticalItem := true, purportedOriginal := true } == false
#guard isProhibited { act := Act.sell, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := true } == false
#guard isProhibited { act := Act.sell, isPoliticalItem := true, purportedOriginal := false } == false
#guard isProhibited { act := Act.sell, isPoliticalItem := false, purportedOriginal := true } == false
#guard isProhibited {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sell fake purported original (P01): selling a political item purported original but not original
#guard (isProhibited {act := Act.sell, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := false} == true)

-- advertise fake purported original (P01): advertise for sale is listed
#guard (isProhibited {act := Act.advertise, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := false} == true)

-- offer fake purported original (P01): offer for sale is listed
#guard (isProhibited {act := Act.offer, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := false} == true)

-- other act fake purported original (P01): only sell, advertise, offer are covered
#guard (isProhibited {act := Act.other, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := false} == false)

-- sell genuine original purported original (P01): item is in fact original
#guard (isProhibited {act := Act.sell, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := true} == false)

-- advertise genuine original (P01): item is in fact original
#guard (isProhibited {act := Act.advertise, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := true} == false)

-- offer genuine original (P01): item is in fact original
#guard (isProhibited {act := Act.offer, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := true} == false)

-- sell non-original not purported original (P01): not purported to be original
#guard (isProhibited {act := Act.sell, isPoliticalItem := true, purportedOriginal := false, isActuallyOriginal := false} == false)

-- advertise non-original not purported (P01): not purported to be original
#guard (isProhibited {act := Act.advertise, isPoliticalItem := true, purportedOriginal := false, isActuallyOriginal := false} == false)

-- sell original not purported (P01): not purported and is original
#guard (isProhibited {act := Act.sell, isPoliticalItem := true, purportedOriginal := false, isActuallyOriginal := true} == false)

-- sell non-political item purported original fake (P01): section covers only political items
#guard (isProhibited {act := Act.sell, isPoliticalItem := false, purportedOriginal := true, isActuallyOriginal := false} == false)

-- offer non-political item purported original fake (P01): section covers only political items
#guard (isProhibited {act := Act.offer, isPoliticalItem := false, purportedOriginal := true, isActuallyOriginal := false} == false)

-- other act genuine original (P01): no listed act and item genuine
#guard (isProhibited {act := Act.other, isPoliticalItem := true, purportedOriginal := true, isActuallyOriginal := true} == false)

-- all defaults (P01): other act, not political, nothing purported
#guard (isProhibited {} == false)

-- other act not political (P01): neither a listed act nor a political item
#guard (isProhibited {act := Act.other, isPoliticalItem := false, purportedOriginal := true, isActuallyOriginal := false} == false)

end CaliforniaLaw.CIV.S1739

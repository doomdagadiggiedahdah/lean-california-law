/-!
# Penal Code § 502.5

Status: **passed**

## The law

Stats. 1979, Ch. 373. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Every person who, after mortgaging or encumbering by deed of trust any real property, and during the existence of such mortgage or deed of trust, or after such mortgaged or encumbered property shall have been sold under an order and decree of foreclosure or at trustee’s sale, and with intent to defraud or injure the mortgagee or the beneficiary or trustee, under such deed of trust, his representatives, successors or assigns, or the purchaser of such mortgaged or encumbered premises at such foreclosure or trustee’s sale, his representatives, successors or assigns, takes, removes or carries away from such mortgaged or encumbered
premises, or otherwise disposes of or permits the taking, removal or carrying away or otherwise disposing of any house, barn, windmill, water tank, pump, engine or other part of the freehold that is attached or affixed to such premises as an improvement thereon, without the written consent of the mortgagee or beneficiary, under deed of trust, his representatives, successors or assigns, or the purchaser at such foreclosure or trustee’s sale, his representatives, successors or assigns, is guilty of larceny and shall be punished accordingly.
-/

/-!
## Choices made where the text is open

- Intent: the text can be read as requiring intent to defraud or injure for both the taking and the "permits" branch; I require intent for every branch.
- Written consent: I read it as consent from the same class of persons whose interests are targeted (mortgagee, beneficiary, purchaser, or their representatives, successors or assigns); the header gives one Boolean, so any such consent defeats guilt. A person only has to be one of those, not all of them.
- "Other part of the freehold ... attached or affixed": whether an item qualifies is left to the single header Boolean.
- Whether the person must still own the property at the time of the act is not stated; I do not require it.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — which party's written consent counts (mortgagee or beneficiary during the encumbrance; purchaser after the sale) is folded into the single fact writtenConsentGiven. The section lists the parties with 'or', so this is a fair simplification.
-/

namespace CaliforniaLaw.PEN.S502_5

/-- When the act happened relative to the encumbrance. P01 -/
inductive Timing where
  /-- During the existence of the mortgage or deed of trust. P01 -/
  | duringEncumbrance
  /-- After the property was sold under an order and decree of foreclosure or at trustee's sale. P01 -/
  | afterForeclosureOrTrusteeSale
  /-- Any other time. P01 -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one alleged removal of attached property from encumbered real property. -/
structure Case where
  /-- The person mortgaged or encumbered by deed of trust the real property. P01 -/
  personEncumberedProperty : Bool := false
  /-- When the act occurred. P01 -/
  timing : Timing := .other
  /-- The person intended to defraud or injure the mortgagee, beneficiary, trustee, or the foreclosure/trustee's-sale purchaser (or their representatives, successors or assigns). P01 -/
  intentToDefraudOrInjure : Bool := false
  /-- The person took, removed, carried away or otherwise disposed of the item, or permitted any of that. P01 -/
  tookRemovedOrDisposedOrPermitted : Bool := false
  /-- The item is a house, barn, windmill, water tank, pump, engine or other part of the freehold attached or affixed to the premises as an improvement. P01 -/
  itemIsAttachedImprovement : Bool := false
  /-- The mortgagee, beneficiary, or the foreclosure/trustee's-sale purchaser (or their representatives, successors or assigns) gave written consent. P01 -/
  writtenConsentGiven : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the act happened during the encumbrance or after the foreclosure or trustee's sale. -/
def timingQualifies (c : Case) : Bool :=
  match c.timing with
  | .duringEncumbrance => true
  | .afterForeclosureOrTrusteeSale => true
  | .other => false

/-- True if the person is guilty of larceny under this section. Does NOT cover the punishment itself or other offenses. -/
-- "Every person who, after mortgaging or encumbering by deed of trust any real property, and during the existence of such
-- mortgage or deed of trust, or after such mortgaged or encumbered property shall have been sold under an order and decree
-- of foreclosure or at trustee's sale, and with intent to defraud or injure ... takes, removes or carries away ... or
-- otherwise disposes of or permits ... any house, barn, windmill, water tank, pump, engine or other part of the freehold
-- that is attached or affixed ... as an improvement thereon, without the written consent of the mortgagee or beneficiary
-- ... or the purchaser ..., is guilty of larceny"
-- Reading: the "or" joins the two timings only; every other element is required, and written consent defeats guilt.
def isGuiltyOfLarceny (c : Case) : Bool :=
  c.personEncumberedProperty && timingQualifies c && c.intentToDefraudOrInjure &&
  c.tookRemovedOrDisposedOrPermitted && c.itemIsAttachedImprovement && !c.writtenConsentGiven

-- Tests
def okCase : Case :=
  { personEncumberedProperty := true
    timing := .duringEncumbrance
    intentToDefraudOrInjure := true
    tookRemovedOrDisposedOrPermitted := true
    itemIsAttachedImprovement := true
    writtenConsentGiven := false }

#guard isGuiltyOfLarceny okCase == true
#guard isGuiltyOfLarceny { okCase with timing := .afterForeclosureOrTrusteeSale } == true
#guard isGuiltyOfLarceny { okCase with timing := .other } == false
#guard isGuiltyOfLarceny { okCase with personEncumberedProperty := false } == false
#guard isGuiltyOfLarceny { okCase with intentToDefraudOrInjure := false } == false
#guard isGuiltyOfLarceny { okCase with tookRemovedOrDisposedOrPermitted := false } == false
#guard isGuiltyOfLarceny { okCase with itemIsAttachedImprovement := false } == false
#guard isGuiltyOfLarceny { okCase with writtenConsentGiven := true } == false
#guard isGuiltyOfLarceny {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- during encumbrance, all elements (P01): removal of attached improvement with intent, no consent
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .duringEncumbrance, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true} == true)

-- after foreclosure sale, all elements (P01): after sale also covered
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .afterForeclosureOrTrusteeSale, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true} == true)

-- other timing (P01): must be during encumbrance or after sale
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .other, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true} == false)

-- no intent (P01): intent to defraud or injure required
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .duringEncumbrance, intentToDefraudOrInjure := false, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true} == false)

-- written consent given (P01): only without written consent
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .duringEncumbrance, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true, writtenConsentGiven := true} == false)

-- written consent after foreclosure (P01): purchaser's written consent
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .afterForeclosureOrTrusteeSale, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true, writtenConsentGiven := true} == false)

-- item not attached improvement (P01): must be part of freehold attached as improvement
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .duringEncumbrance, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := false} == false)

-- no taking or disposal (P01): no act
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .duringEncumbrance, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := false, itemIsAttachedImprovement := true} == false)

-- person did not encumber property (P01): applies to person who mortgaged/encumbered
#guard (isGuiltyOfLarceny {personEncumberedProperty := false, timing := .duringEncumbrance, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true} == false)

-- all defaults (P01): nothing
#guard (isGuiltyOfLarceny {} == false)

-- after sale, no intent, no consent (P01): intent missing
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .afterForeclosureOrTrusteeSale, tookRemovedOrDisposedOrPermitted := true, itemIsAttachedImprovement := true} == false)

-- after sale, not attached (P01): not an attached improvement
#guard (isGuiltyOfLarceny {personEncumberedProperty := true, timing := .afterForeclosureOrTrusteeSale, intentToDefraudOrInjure := true, tookRemovedOrDisposedOrPermitted := true} == false)

end CaliforniaLaw.PEN.S502_5

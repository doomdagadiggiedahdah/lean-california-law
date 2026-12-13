/-!
# Commercial Code § 7505

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** The indorsement of a tangible document of title issued by a bailee does not make the indorser liable for any default by the bailee or previous endorsers.
-/

/-!
## Choices made where the text is open

- When the document is not tangible or not issued by a bailee, this section is silent. I return true (liable, i.e. not protected by this section); a person may prefer a different default or a third value.
- Does "issued by a bailee" restrict only the document, so that the bailee-default protection applies regardless of who the bailee is? I assumed so.
- `isIndorsement := false`: if there is no indorsement by the person, the section says nothing about liability; whether the function should say liable or not is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- outside the section's scope (non-tangible, or not issued by a bailee) the code returns true ('liable'). The section only takes liability away inside its scope. It never says an indorser outside the scope IS liable. The docstring presents true as 'not shielded by this section', so this is a modelling choice rather than a contradiction of the words. Still, a caller who reads true as 'liable under this section' would be misled.
- the default Case {} (isTangible false, issuedByBailee false) returns true. A caller who leaves out the facts gets 'liable', which the section never states.
-/

namespace CaliforniaLaw.COM.S7505

/-- Facts about one indorsement (P01). -/
structure Case where
  /-- The document of title is a tangible document (P01). -/
  isTangible : Bool := false
  /-- The document of title was issued by a bailee (P01). -/
  issuedByBailee : Bool := false
  /-- The indorsement is made by the indorser in question (P01). -/
  isIndorsement : Bool := true
  deriving DecidableEq, Repr

/-- Whether the indorsement, by itself, makes the indorser liable for a default by the bailee or previous indorsers. True means liable; false means this section says the indorsement does not create that liability. Does not cover liability arising from other causes (such as the indorser's own warranties). -/
-- "The indorsement of a tangible document of title issued by a bailee does not make the
-- indorser liable for any default by the bailee or previous endorsers."
-- No indorsement: nothing makes anyone liable, so false. Inside the section's scope: false.
-- Outside the scope (not tangible or not issued by a bailee): this section gives no
-- protection, so true (not shielded). This is a choice; see the open points above.
def indorserLiableForDefault (c : Case) : Bool :=
  if !c.isIndorsement then false
  else if c.isTangible && c.issuedByBailee then false
  else true

#guard indorserLiableForDefault { isTangible := true, issuedByBailee := true, isIndorsement := true } == false
#guard indorserLiableForDefault { isTangible := false, issuedByBailee := true, isIndorsement := true } == true
#guard indorserLiableForDefault { isTangible := true, issuedByBailee := false, isIndorsement := true } == true
#guard indorserLiableForDefault { isTangible := false, issuedByBailee := false, isIndorsement := true } == true
#guard indorserLiableForDefault { isTangible := true, issuedByBailee := true, isIndorsement := false } == false
#guard indorserLiableForDefault { isTangible := false, issuedByBailee := false, isIndorsement := false } == false
#guard indorserLiableForDefault {} == true
#guard indorserLiableForDefault { isTangible := true, issuedByBailee := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tangible, bailee-issued (P01): indorsement does not make indorser liable
#guard (indorserLiableForDefault {isTangible := true, issuedByBailee := true, isIndorsement := true} == false)

-- tangible, bailee-issued, default indorsement flag (P01): same situation, default isIndorsement true
#guard (indorserLiableForDefault {isTangible := true, issuedByBailee := true} == false)

-- tangible, bailee-issued, decide form (P01): section says no liability
#guard (decide (indorserLiableForDefault {isTangible := true, issuedByBailee := true, isIndorsement := true} = false))

-- electronic document, bailee-issued (P01): section covers tangible documents only; header: false only where section says no liability
#guard (indorserLiableForDefault {isTangible := false, issuedByBailee := true, isIndorsement := true} == true)

-- tangible, not bailee-issued (P01): section covers bailee-issued only
#guard (indorserLiableForDefault {isTangible := true, issuedByBailee := false, isIndorsement := true} == true)

-- neither tangible nor bailee (P01): outside section
#guard (indorserLiableForDefault {isTangible := false, issuedByBailee := false, isIndorsement := true} == true)

-- electronic, default flags (P01): not tangible
#guard (indorserLiableForDefault {issuedByBailee := true} == true)

-- not bailee, default flags (P01): not issued by bailee
#guard (indorserLiableForDefault {isTangible := true} == true)

-- all defaults (P01): not tangible, not bailee-issued: outside section
#guard (indorserLiableForDefault {} == true)

-- electronic, decide form (P01): outside section
#guard (decide (indorserLiableForDefault {isTangible := false, issuedByBailee := true} = true))

-- contrast tangible vs electronic (P01): tangibility decides the result
#guard (indorserLiableForDefault {isTangible := true, issuedByBailee := true} != indorserLiableForDefault {isTangible := false, issuedByBailee := true})

-- contrast bailee vs not (P01): bailee issuance decides the result
#guard (indorserLiableForDefault {isTangible := true, issuedByBailee := true} != indorserLiableForDefault {isTangible := true, issuedByBailee := false})

end CaliforniaLaw.COM.S7505

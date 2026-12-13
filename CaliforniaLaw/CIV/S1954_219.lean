/-!
# Civil Code § 1954.219

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** Any property that is required to install individual submeters pursuant to Article 5 (commencing with Section 537) of Chapter 8 of Division 1 of the Water Code shall at all times be required to bill residents for water service pursuant to this chapter.
-/

/-!
## Points a checker marked as unclear or missing

- A false result means only that this section imposes no duty. It does not mean billing under the chapter is forbidden.
-/

namespace CaliforniaLaw.CIV.S1954_219

/-- Facts about one property (CIV 1954.219). -/
structure Case where
  /-- Whether the property is required to install individual submeters under Article 5 (commencing with Section 537) of Chapter 8 of Division 1 of the Water Code (P01). -/
  requiredToInstallSubmetersUnderWaterCode : Bool := false
  deriving DecidableEq, Repr

/-- Whether the property must at all times bill residents for water service under this chapter (P01). -/
/- "Any property that is required to install individual submeters pursuant to Article 5 ... shall at all times be required to bill residents for water service pursuant to this chapter."
   "At all times" is not modelled separately: the answer does not depend on time. -/
def mustBillUnderChapter (c : Case) : Bool :=
  c.requiredToInstallSubmetersUnderWaterCode

#guard mustBillUnderChapter {} = false
#guard mustBillUnderChapter { requiredToInstallSubmetersUnderWaterCode := true } = true
#guard mustBillUnderChapter { requiredToInstallSubmetersUnderWaterCode := false } = false
#guard (mustBillUnderChapter { requiredToInstallSubmetersUnderWaterCode := true }) != (mustBillUnderChapter {})
#guard mustBillUnderChapter { requiredToInstallSubmetersUnderWaterCode := true } == true
#guard mustBillUnderChapter { requiredToInstallSubmetersUnderWaterCode := false } == false
#guard !(mustBillUnderChapter {})
#guard mustBillUnderChapter { requiredToInstallSubmetersUnderWaterCode := true } && true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- required under Water Code (P01): required properties must bill under chapter
#guard (mustBillUnderChapter {requiredToInstallSubmetersUnderWaterCode := true} == true)

-- not required (P01): this section's duty only reaches required properties
#guard (mustBillUnderChapter {requiredToInstallSubmetersUnderWaterCode := false} == false)

-- default facts (P01): default is not required
#guard (mustBillUnderChapter {} == false)

-- anonymous constructor true (P01): required
#guard (mustBillUnderChapter ⟨true⟩ == true)

-- anonymous constructor false (P01): not required
#guard (mustBillUnderChapter ⟨false⟩ == false)

-- decide form true (P01): required
#guard (decide (mustBillUnderChapter {requiredToInstallSubmetersUnderWaterCode := true} = true))

-- decide form false (P01): not required
#guard (decide (mustBillUnderChapter {requiredToInstallSubmetersUnderWaterCode := false} = false))

-- negation of not-required (P01): not required
#guard (!(mustBillUnderChapter ({} : Case)))

-- required, plain Bool (P01): at all times
#guard (mustBillUnderChapter ({requiredToInstallSubmetersUnderWaterCode := true} : Case))

-- required differs from not required (P01): the fact decides the duty
#guard (mustBillUnderChapter ⟨true⟩ != mustBillUnderChapter ⟨false⟩)

-- required and not required, both (P01): both answers
#guard (mustBillUnderChapter ⟨true⟩ && !mustBillUnderChapter ⟨false⟩)

-- required, or-form (P01): required case is true
#guard ((mustBillUnderChapter ⟨false⟩ || mustBillUnderChapter ⟨true⟩) == true)

end CaliforniaLaw.CIV.S1954_219

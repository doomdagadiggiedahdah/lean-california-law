/-!
# Code of Civil Procedure § 354.3

Status: **passed**

## The law

Stats. 2002, Ch. 332, Sec. 2 (AB 1758, 2001-02 session). In force from 2003-01-01.

**P01** (a) The following definitions govern the construction of this section:

**P02** (1) “Entity” means any museum or gallery that displays, exhibits, or sells any article of historical, interpretive, scientific, or artistic significance.

**P03** (2) “Holocaust-era artwork” means any article of artistic significance taken as a result of Nazi persecution during the period of 1929 to 1945, inclusive.

**P04** (b) Notwithstanding any other provision of law, any owner, or heir or beneficiary of an owner, of Holocaust-era artwork, may bring an action to recover Holocaust-era artwork from any entity described in paragraph (1) of subdivision (a).

**P05** Subject to Section 410.10, that action may be brought in a superior court of this state, which court shall have jurisdiction over that action until its completion or resolution.

**P06** Section 361 does not apply to this section.

**P07** (c) Any action brought under this section shall not be dismissed for failure to comply with the applicable statute of limitation, if the action is commenced on or before December 31, 2010.
-/

/-!
## Choices made where the text is open

- "Taken as a result of Nazi persecution during the period of 1929 to 1945": does the period date the persecution or the taking? I use the year taken.
- Must the article also be of "historical, interpretive, scientific, or artistic significance" for the defendant test? The header folds this into defendantIsMuseumOrGallery.
- Section 361 and jurisdiction rules (P05, P06) are not modelled.
- Is the 2010 cut-off date inclusive of December 31, 2010? I read "on or before" as inclusive.
-/

/-!
## Points a checker marked as unclear or missing

- P03 is read as applying the 1929-1945 period to the year the article was taken, inclusive at both ends. That is the natural reading.
- protectedFromLimitationDismissal also requires mayBringAction. P07 protects 'any action brought under this section', and the code reads that as a permitted action. That is a fair reading.
- P05 (superior court jurisdiction subject to Section 410.10) and P06 (Section 361 does not apply) are not modeled.
- the Date structure does not check that a date is valid (e.g. month 13). This has no effect on valid dates.
-/

namespace CaliforniaLaw.CCP.S354_3

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2010. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One action to recover Holocaust-era artwork (CCP 354.3). -/
structure Case where
  /-- The plaintiff is an owner, or an heir or beneficiary of an owner, of the artwork (P04). -/
  plaintiffIsOwnerHeirOrBeneficiary : Bool := false
  /-- The article is of artistic significance (P03). -/
  articleArtisticSignificance : Bool := false
  /-- The article was taken as a result of Nazi persecution (P03). -/
  takenDueToNaziPersecution : Bool := false
  /-- Year in which it was taken; the definition covers 1929 to 1945 inclusive (P03). -/
  yearTaken : Nat := 0
  /-- The defendant is a museum or gallery that displays, exhibits, or sells articles of historical, interpretive, scientific, or artistic significance (P02). -/
  defendantIsMuseumOrGallery : Bool := false
  /-- Date the action was commenced (P07). -/
  filingDate : Date := {}
  /-- The action is brought under this section (P07). -/
  broughtUnderThisSection : Bool := true
  deriving DecidableEq, Repr

/-- True if the plaintiff may bring an action under this section to recover the artwork from the defendant: plaintiff is owner/heir/beneficiary, the article is Holocaust-era artwork (artistic, taken through Nazi persecution, 1929-1945 inclusive), and the defendant is a museum or gallery (P02-P04). Does not say whether the plaintiff wins. -/
-- (a)(2) "'Holocaust-era artwork' means any article of artistic significance taken as a result of Nazi
-- persecution during the period of 1929 to 1945, inclusive."
-- (b) "any owner, or heir or beneficiary of an owner, of Holocaust-era artwork, may bring an action to recover
-- Holocaust-era artwork from any entity described in paragraph (1) of subdivision (a)."
-- Reading chosen: the period 1929-1945 applies to the year the article was taken.
def mayBringAction (c : Case) : Bool :=
  c.plaintiffIsOwnerHeirOrBeneficiary && c.articleArtisticSignificance && c.takenDueToNaziPersecution
    && decide (1929 ≤ c.yearTaken) && decide (c.yearTaken ≤ 1945)
    && c.defendantIsMuseumOrGallery

/-- True if the action is protected from dismissal for failing the statute of limitation: it is brought under this section, is a permitted action, and was commenced on or before December 31, 2010 (P07). false means this section gives no such protection (not that the action is time-barred). -/
-- (c) "Any action brought under this section shall not be dismissed for failure to comply with the applicable
-- statute of limitation, if the action is commenced on or before December 31, 2010."
def protectedFromLimitationDismissal (c : Case) : Bool :=
  c.broughtUnderThisSection && mayBringAction c
    && (decide (c.filingDate.year < 2010)
        || (decide (c.filingDate.year = 2010)
            && (decide (c.filingDate.month < 12)
                || (decide (c.filingDate.month = 12) && decide (c.filingDate.day ≤ 31)))))

#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1929, defendantIsMuseumOrGallery := true } = true
#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1945, defendantIsMuseumOrGallery := true } = true
#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1928, defendantIsMuseumOrGallery := true } = false
#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1946, defendantIsMuseumOrGallery := true } = false
#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := false, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true } = false
#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := false, yearTaken := 1940, defendantIsMuseumOrGallery := true } = false
#guard mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := false } = false
#guard protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2010, month := 12, day := 31 } } = true
#guard protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2011, month := 1, day := 1 } } = false
#guard protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2010, month := 12, day := 30 } } = true
#guard protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2005, month := 6, day := 1 }, broughtUnderThisSection := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- qualifying action 1938 (P02 P03 P04): all elements met
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1938, defendantIsMuseumOrGallery := true } == true)

-- taken 1929 (P03): 1929 inclusive
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1929, defendantIsMuseumOrGallery := true } == true)

-- taken 1928 (P03): before period
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1928, defendantIsMuseumOrGallery := true } == false)

-- taken 1945 (P03): 1945 inclusive
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1945, defendantIsMuseumOrGallery := true } == true)

-- taken 1946 (P03): after period
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1946, defendantIsMuseumOrGallery := true } == false)

-- not Nazi persecution (P03): not Holocaust-era artwork
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := false, yearTaken := 1940, defendantIsMuseumOrGallery := true } == false)

-- not artistic (P03): not artwork
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := false, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true } == false)

-- defendant not museum (P02 P04): action only against an entity
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := false } == false)

-- plaintiff not owner/heir (P04): wrong plaintiff
#guard (mayBringAction { plaintiffIsOwnerHeirOrBeneficiary := false, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true } == false)

-- filed 2010-12-31 (P07): on the deadline
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2010, month := 12, day := 31 } } == true)

-- filed 2010-12-30 (P07): before the deadline
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2010, month := 12, day := 30 } } == true)

-- filed 2011-01-01 (P07): after the deadline
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2011, month := 1, day := 1 } } == false)

-- filed 2005-06-15 (P07): well before the deadline
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2005, month := 6, day := 15 } } == true)

-- filed 2010-12-31 not under this section (P07): only actions under this section
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := true, filingDate := { year := 2010, month := 12, day := 31 }, broughtUnderThisSection := false } == false)

-- timely but taken 1946 (P03 P07): not a permitted action
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1946, defendantIsMuseumOrGallery := true, filingDate := { year := 2008, month := 3, day := 1 } } == false)

-- timely but defendant not museum (P04 P07): not a permitted action
#guard (protectedFromLimitationDismissal { plaintiffIsOwnerHeirOrBeneficiary := true, articleArtisticSignificance := true, takenDueToNaziPersecution := true, yearTaken := 1940, defendantIsMuseumOrGallery := false, filingDate := { year := 2008, month := 3, day := 1 } } == false)

end CaliforniaLaw.CCP.S354_3

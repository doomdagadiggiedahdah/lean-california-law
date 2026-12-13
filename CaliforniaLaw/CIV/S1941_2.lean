/-!
# Civil Code § 1941.2

Status: **passed**

## The law

Stats. 1979, Ch. 307. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) No duty on the part of the landlord to repair a dilapidation shall arise under Section 1941 or 1942 if the tenant is in substantial violation of any of the following affirmative obligations, provided the tenant’s violation contributes substantially to the existence of the dilapidation or interferes substantially with the landlord’s obligation under Section 1941 to effect the necessary repairs:

**P02** (1) To keep that part of the premises which he occupies and uses clean and sanitary as the condition of the premises permits.

**P03** (2) To dispose from his dwelling unit of all rubbish, garbage and other waste, in a clean and sanitary manner.

**P04** (3) To properly use and operate all electrical, gas and plumbing fixtures and keep them as clean and sanitary as their condition permits.

**P05** (4) Not to permit any person on the premises, with his permission, to willfully or wantonly destroy, deface, damage, impair or remove any part of the structure or dwelling unit or the facilities, equipment, or appurtenances thereto, nor himself do any such thing.

**P06** (5) To occupy the premises as his abode, utilizing portions thereof for living, sleeping, cooking or dining purposes only which were respectively designed or intended to be used for such occupancies.

**P07** (b) Paragraphs (1) and (2) of subdivision (a) shall not apply if the landlord has expressly agreed in writing to perform the act or acts mentioned therein.
-/

/-!
## Choices made where the text is open

- Subdivision (b): does a written agreement on paragraph (1) or (2) remove only that paragraph, or both? I read it paragraph by paragraph.
- The "contributes substantially ... or interferes substantially" proviso is not tied to a particular violation. I used one flag pair for the case as a whole.
- Whether a violation is "substantial" is left to the court. I take the header flags as already meaning substantial.
- Whether a written agreement covering only paragraph (2) turns off paragraph (1) as well (or the other way round). P07 says "Paragraphs (1) and (2) ... shall not apply if the landlord has expressly agreed in writing to perform the act or acts mentioned therein", which could be read jointly or one paragraph at a time.
- With several violations at once, whether the contributing or interfering violation has to be one that still counts (e.g. a paragraph (1) violation that is turned off by agreement and contributes, plus a fixture violation that does not contribute).
-/

/-!
## Points a checker marked as unclear or missing

- The code applies P07 paragraph by paragraph: a written agreement on (1) disapplies only (1). That fairly reads 'the act or acts mentioned therein'.
- contributesSubstantially/interferesSubstantially is one flag pair for the whole case, not one per violation. Suppose the tenant violates (1), which the landlord has disapplied by a written agreement, and also (3). Suppose only the (1) violation contributes to the dilapidation. The facts cannot express that, and the code would excuse the duty. P01 requires 'the tenant's violation' itself to contribute or interfere.
-/

namespace CaliforniaLaw.CIV.S1941_2

/-- Facts about a tenant and landlord dispute over a dilapidation (CIV 1941.2). -/
structure Case where
  /-- Tenant substantially violates the duty to keep occupied premises clean and sanitary as condition permits. P02 -/
  violatesCleanSanitary : Bool := false
  /-- Tenant substantially violates the duty to dispose of rubbish, garbage and waste cleanly and sanitarily. P03 -/
  violatesRubbishDisposal : Bool := false
  /-- Tenant substantially violates the duty to properly use/operate electrical, gas, plumbing fixtures and keep them clean. P04 -/
  violatesFixtureUse : Bool := false
  /-- Tenant substantially violates the duty not to destroy/deface/damage (or let permitted persons do so). P05 -/
  violatesNoDestruction : Bool := false
  /-- Tenant substantially violates the duty to use premises as abode only for the designed purposes of each portion. P06 -/
  violatesOccupancyUse : Bool := false
  /-- The tenant's violation contributes substantially to the existence of the dilapidation. P01 -/
  contributesSubstantially : Bool := false
  /-- The tenant's violation interferes substantially with the landlord's duty under Section 1941 to make repairs. P01 -/
  interferesSubstantially : Bool := false
  /-- The landlord expressly agreed in writing to perform the acts in paragraph (1) (keeping clean and sanitary). P07 -/
  landlordAgreedInWritingPara1 : Bool := false
  /-- The landlord expressly agreed in writing to perform the acts in paragraph (2) (rubbish disposal). P07 -/
  landlordAgreedInWritingPara2 : Bool := false
  deriving DecidableEq, Repr

/-- True if the landlord's duty to repair the dilapidation under Sections 1941/1942 does not arise because of tenant violations under this section. False means this section does not excuse the duty (not whether the duty otherwise exists). -/
/-
"(a) No duty on the part of the landlord to repair a dilapidation shall arise under Section 1941 or 1942 if the tenant is in substantial violation of any of the following affirmative obligations, provided the tenant's violation contributes substantially to the existence of the dilapidation or interferes substantially with the landlord's obligation..."
"(b) Paragraphs (1) and (2) of subdivision (a) shall not apply if the landlord has expressly agreed in writing to perform the act or acts mentioned therein."
Reading: (b) is applied paragraph by paragraph (a written agreement on para 1 removes only para 1).
The "contributes ... or interferes" proviso is a single flag pair, not tied to a particular violation.
-/
def landlordDutyExcused (c : Case) : Bool :=
  let anyViolation :=
    (c.violatesCleanSanitary && !c.landlordAgreedInWritingPara1) ||
    (c.violatesRubbishDisposal && !c.landlordAgreedInWritingPara2) ||
    c.violatesFixtureUse || c.violatesNoDestruction || c.violatesOccupancyUse
  anyViolation && (c.contributesSubstantially || c.interferesSubstantially)

#guard landlordDutyExcused {} = false
#guard landlordDutyExcused { violatesCleanSanitary := true } = false
#guard landlordDutyExcused { violatesCleanSanitary := true, contributesSubstantially := true } = true
#guard landlordDutyExcused { violatesFixtureUse := true, interferesSubstantially := true } = true
#guard landlordDutyExcused { violatesNoDestruction := true, contributesSubstantially := true, interferesSubstantially := true } = true
#guard landlordDutyExcused { violatesCleanSanitary := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true } = false
#guard landlordDutyExcused { violatesRubbishDisposal := true, contributesSubstantially := true, landlordAgreedInWritingPara2 := true } = false
#guard landlordDutyExcused { violatesRubbishDisposal := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true } = true
#guard landlordDutyExcused { violatesOccupancyUse := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true, landlordAgreedInWritingPara2 := true } = true
#guard landlordDutyExcused { contributesSubstantially := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violation (P01): no tenant violation
#guard (landlordDutyExcused {contributesSubstantially := true} == false)

-- clean, contributes (P01 P02): violation contributes
#guard (landlordDutyExcused {violatesCleanSanitary := true, contributesSubstantially := true} == true)

-- clean, interferes (P01 P02): violation interferes
#guard (landlordDutyExcused {violatesCleanSanitary := true, interferesSubstantially := true} == true)

-- clean, neither (P01): must contribute or interfere
#guard (landlordDutyExcused {violatesCleanSanitary := true} == false)

-- clean, landlord agreed para 1 (P07): para 1 does not apply
#guard (landlordDutyExcused {violatesCleanSanitary := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true} == false)

-- rubbish, contributes (P03): P03
#guard (landlordDutyExcused {violatesRubbishDisposal := true, contributesSubstantially := true} == true)

-- rubbish, landlord agreed para 2 (P07): para 2 does not apply
#guard (landlordDutyExcused {violatesRubbishDisposal := true, contributesSubstantially := true, landlordAgreedInWritingPara2 := true} == false)

-- fixtures, contributes (P04): P04
#guard (landlordDutyExcused {violatesFixtureUse := true, contributesSubstantially := true} == true)

-- fixtures, both agreements (P04 P07): agreement only affects paras 1 and 2
#guard (landlordDutyExcused {violatesFixtureUse := true, interferesSubstantially := true, landlordAgreedInWritingPara1 := true, landlordAgreedInWritingPara2 := true} == true)

-- destruction, interferes (P05): P05
#guard (landlordDutyExcused {violatesNoDestruction := true, interferesSubstantially := true} == true)

-- occupancy, contributes (P06): P06
#guard (landlordDutyExcused {violatesOccupancyUse := true, contributesSubstantially := true} == true)

-- occupancy, landlord agreed both (P06 P07): P07 does not reach para 5
#guard (landlordDutyExcused {violatesOccupancyUse := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true, landlordAgreedInWritingPara2 := true} == true)

-- clean and rubbish, both agreed (P07): neither paragraph applies
#guard (landlordDutyExcused {violatesCleanSanitary := true, violatesRubbishDisposal := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true, landlordAgreedInWritingPara2 := true} == false)

-- destruction, neither (P01 P05): needs contribution or interference
#guard (landlordDutyExcused {violatesNoDestruction := true} == false)

-- clean agreed para 1, fixtures contributes (P04 P07): fixture violation still counts
#guard (landlordDutyExcused {violatesCleanSanitary := true, violatesFixtureUse := true, contributesSubstantially := true, landlordAgreedInWritingPara1 := true} == true)

end CaliforniaLaw.CIV.S1941_2

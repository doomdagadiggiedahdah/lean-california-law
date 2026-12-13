/-!
# Commercial Code § 3301

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** “Person entitled to enforce” an instrument means (a) the holder of the instrument, (b) a nonholder in possession of the instrument who has the rights of a holder, or (c) a person not in possession of the instrument who is entitled to enforce the instrument pursuant to Section 3309 or subdivision (d) of Section 3418.

**P02** A person may be a person entitled to enforce the instrument even though the person is not the owner of the instrument or is in wrongful possession of the instrument.
-/

/-!
## Choices made where the text is open

- P01 (c): The header has no "in possession" field. I treated entitlement under 3309 or 3418(d) as enough, assuming the header facts already mean "not in possession".
- P02: Rights of a wrongful possessor who is also a holder (for example a thief holding a bearer instrument) are left to other law; I simply ignore wrongfulness.
-/

namespace CaliforniaLaw.COM.S3301

/-- Facts about a person and an instrument. -/
structure Case where
  /-- The person is the holder of the instrument (P01 a). -/
  isHolder : Bool := false
  /-- The person is a nonholder in possession of the instrument who has the rights of a holder (P01 b). -/
  nonholderInPossessionWithHolderRights : Bool := false
  /-- The person is not in possession and is entitled to enforce under Section 3309 (lost, destroyed or stolen instrument) (P01 c). -/
  entitledUnder3309 : Bool := false
  /-- The person is not in possession and is entitled to enforce under subdivision (d) of Section 3418 (P01 c). -/
  entitledUnder3418d : Bool := false
  /-- The person is the owner of the instrument (P02; does not matter). -/
  isOwner : Bool := false
  /-- The person's possession is wrongful (P02; does not matter). -/
  wrongfulPossession : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is a "person entitled to enforce" the instrument (true = yes) (P01, P02). Does NOT cover defenses or holder-in-due-course status. -/
-- P01: "'Person entitled to enforce' an instrument means (a) the holder of the instrument, (b) a
-- nonholder in possession of the instrument who has the rights of a holder, or (c) a person not
-- in possession of the instrument who is entitled to enforce the instrument pursuant to Section
-- 3309 or subdivision (d) of Section 3418."
-- P02: "A person may be a person entitled to enforce the instrument even though the person is not
-- the owner of the instrument or is in wrongful possession of the instrument."
-- So ownership and wrongfulness of possession are ignored.
def entitledToEnforce (c : Case) : Bool :=
  c.isHolder || c.nonholderInPossessionWithHolderRights || c.entitledUnder3309
    || c.entitledUnder3418d

#guard entitledToEnforce {} = false
#guard entitledToEnforce { isHolder := true } = true
#guard entitledToEnforce { nonholderInPossessionWithHolderRights := true } = true
#guard entitledToEnforce { entitledUnder3309 := true } = true
#guard entitledToEnforce { entitledUnder3418d := true } = true
#guard entitledToEnforce { isOwner := true } = false
#guard entitledToEnforce { wrongfulPossession := true } = false
#guard entitledToEnforce { isHolder := true, wrongfulPossession := true, isOwner := false } = true
#guard entitledToEnforce { nonholderInPossessionWithHolderRights := true, wrongfulPossession := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): none of (a)-(c)
#guard (entitledToEnforce {} == false)

-- holder (P01): (a)
#guard (entitledToEnforce {isHolder := true} == true)

-- nonholder in possession with rights (P01): (b)
#guard (entitledToEnforce {nonholderInPossessionWithHolderRights := true} == true)

-- under 3309 (P01): (c)
#guard (entitledToEnforce {entitledUnder3309 := true} == true)

-- under 3418(d) (P01): (c)
#guard (entitledToEnforce {entitledUnder3418d := true} == true)

-- owner only (P02): ownership alone does not qualify
#guard (entitledToEnforce {isOwner := true} == false)

-- wrongful possession only (P02): not in any category
#guard (entitledToEnforce {wrongfulPossession := true} == false)

-- owner and wrongful (P02): not in any category
#guard (entitledToEnforce {isOwner := true, wrongfulPossession := true} == false)

-- holder in wrongful possession (P01 P02): wrongful possession does not matter
#guard (entitledToEnforce {isHolder := true, wrongfulPossession := true} == true)

-- holder not owner (P01 P02): need not be owner
#guard (entitledToEnforce {isHolder := true, isOwner := false} == true)

-- nonholder wrongful (P01 P02): wrongful possession does not matter
#guard (entitledToEnforce {nonholderInPossessionWithHolderRights := true, wrongfulPossession := true} == true)

-- all true (P01 P02): qualifies
#guard (entitledToEnforce {isHolder := true, nonholderInPossessionWithHolderRights := true, entitledUnder3309 := true, entitledUnder3418d := true, isOwner := true, wrongfulPossession := true} == true)

end CaliforniaLaw.COM.S3301

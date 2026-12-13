/-!
# Business and Professions Code § 16600

Status: **passed**

## The law

Stats. 2023, Ch. 828, Sec. 1 (AB 1076, 2023-24 session). In force from 2024-01-01.

**P01** (a) Except as provided in this chapter, every contract by which anyone is restrained from engaging in a lawful profession, trade, or business of any kind is to that extent void.

**P02** (b) (1) This section shall be read broadly, in accordance with Edwards v.

**P03** Arthur Andersen LLP (2008) 44 Cal.4th 937, to void the application of any noncompete agreement in an employment context, or any noncompete clause in an employment contract, no matter how narrowly tailored, that does not satisfy an exception in this chapter.

**P04** (2) This subdivision does not constitute a change in, but is declaratory
of, existing law.

**P05** (c) This section shall not be limited to contracts where the person being restrained from engaging in a lawful profession, trade, or business is a party to the contract.
-/

/-!
## Choices made where the text is open

- Does (b)(1) void an employment noncompete even if the trade is not "lawful"? I made (b) only interpretive, so lawfulTrade is still required.
- Should the employmentNoncompete flag alone ever make a restraint void if restrains is false? I treated it as irrelevant.
- The "broad reading" instruction in (b)(1) is for courts and has no rule form; any sense in which it widens (a) is left open.
- Whether an employment noncompete is void when the separate "restrains" or "lawfulTrade" fields are false (P03 voids noncompetes without restating those conditions).
-/

/-!
## Points a checker marked as unclear or missing

- employmentNoncompete is never used. This is correct as long as every employment noncompete is entered with restrains=true. Under P03 (no matter how narrowly tailored) such a clause always restrains, so the user has to set both fields consistently.
- 'to that extent void' (partial voidness) collapses into one Bool.
-/

namespace CaliforniaLaw.BPC.S16600

/-- A contract restraining someone from a profession, trade or business (P01-P05). -/
structure Case where
  /-- The contract restrains someone from engaging in a profession, trade, or business (P01). -/
  restrains : Bool := false
  /-- The profession, trade, or business restrained is lawful (P01). -/
  lawfulTrade : Bool := false
  /-- An exception provided in this chapter (Bus. & Prof. Code ch.) applies to the contract (P01, P03). -/
  chapterExceptionApplies : Bool := false
  /-- The contract is a noncompete agreement or clause in an employment context (P03). -/
  employmentNoncompete : Bool := false
  /-- The restrained person is a party to the contract (P05). Irrelevant to the answer, but recorded. -/
  restrainedIsParty : Bool := true
  deriving DecidableEq, Repr

/-- True if the restraint is void (to that extent) under this section. Does NOT cover the content of
the exceptions elsewhere in the chapter (that is the single field chapterExceptionApplies). -/
-- P01: "Except as provided in this chapter, every contract by which anyone is restrained
--   from engaging in a lawful profession, trade, or business of any kind is to that extent void."
-- P03: voids a noncompete "no matter how narrowly tailored, that does not satisfy an exception".
-- P05: "shall not be limited to contracts where the person being restrained ... is a party".
-- Choice: (b) and (c) only interpret (a), so they add no condition: void iff restrains,
--   lawful trade, and no chapter exception. Narrowness and party status are irrelevant.
def restraintVoid (c : Case) : Bool :=
  c.restrains && c.lawfulTrade && !c.chapterExceptionApplies

-- Tests
#guard restraintVoid { restrains := true, lawfulTrade := true } == true
#guard restraintVoid { restrains := true, lawfulTrade := true, chapterExceptionApplies := true } == false
#guard restraintVoid { restrains := false, lawfulTrade := true } == false
#guard restraintVoid { restrains := true, lawfulTrade := false } == false
#guard restraintVoid {} == false
#guard restraintVoid { restrains := true, lawfulTrade := true, employmentNoncompete := true } == true
#guard restraintVoid { restrains := true, lawfulTrade := true, employmentNoncompete := true, chapterExceptionApplies := true } == false
#guard restraintVoid { restrains := true, lawfulTrade := true, restrainedIsParty := false } == true
#guard restraintVoid { restrains := true, lawfulTrade := true, restrainedIsParty := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- restraint of lawful trade, no exception (P01): void to that extent
#guard (restraintVoid {restrains := true, lawfulTrade := true} == true)

-- restraint of lawful trade with chapter exception (P01): except as provided in this chapter
#guard (restraintVoid {restrains := true, lawfulTrade := true, chapterExceptionApplies := true} == false)

-- restraint of unlawful trade (P01): only lawful profession, trade or business
#guard (restraintVoid {restrains := true, lawfulTrade := false} == false)

-- no restraint (P01): nothing restrained
#guard (restraintVoid {restrains := false, lawfulTrade := true} == false)

-- all defaults (P01): no restraint
#guard (restraintVoid {} == false)

-- restrained person not a party (P01 P05): not limited to parties
#guard (restraintVoid {restrains := true, lawfulTrade := true, restrainedIsParty := false} == true)

-- non-party with exception (P01 P05): exception still applies
#guard (restraintVoid {restrains := true, lawfulTrade := true, restrainedIsParty := false, chapterExceptionApplies := true} == false)

-- employment noncompete, no exception (P01 P03): void no matter how narrowly tailored
#guard (restraintVoid {restrains := true, lawfulTrade := true, employmentNoncompete := true} == true)

-- employment noncompete with exception (P01 P03): satisfies an exception
#guard (restraintVoid {restrains := true, lawfulTrade := true, employmentNoncompete := true, chapterExceptionApplies := true} == false)

-- employment noncompete, non-party (P03 P05): void, party status irrelevant
#guard (restraintVoid {restrains := true, lawfulTrade := true, employmentNoncompete := true, restrainedIsParty := false} == true)

-- unlawful trade with exception (P01): not void under this section
#guard (restraintVoid {restrains := true, lawfulTrade := false, chapterExceptionApplies := true} == false)

-- restrains only, trade not lawful by default (P01): trade not lawful
#guard (restraintVoid {restrains := true} == false)

end CaliforniaLaw.BPC.S16600

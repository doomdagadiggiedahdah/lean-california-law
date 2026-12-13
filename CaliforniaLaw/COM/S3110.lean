/-!
# Commercial Code § 3110

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) The person to whom an instrument is initially payable is determined by the intent of the person, whether or not authorized, signing as, or in the name or behalf of, the issuer of the instrument.

**P02** The instrument is payable to the person intended by the signer even if that person is identified in the instrument by a name or other identification that is not that of the intended person.

**P03** If more than one person signs in the name or behalf of the issuer of an instrument and all the signers do not intend the same person as payee, the instrument is
payable to any person intended by one or more of the signers.

**P04** (b) If the signature of the issuer of an instrument is made by automated means, such as a check-writing machine, the payee of the instrument is determined by the intent of the person who supplied the name or identification of the payee, whether or not authorized to do so.

**P05** (c) A person to whom an instrument is payable may be identified in any way, including by name, identifying number, office, or account number.

**P06** For the purpose of determining the holder of an instrument, the following rules apply:

**P07** (1) If an instrument is payable to an account and the account is identified only by number, the instrument is payable to the person to whom the account is payable.

**P08** If an instrument is payable to an account identified by number and by the name of a person, the
instrument is payable to the named person, whether or not that person is the owner of the account identified by number.

**P09** (2) If an instrument is payable to:

**P10** (A) A trust, an estate, or a person described as trustee or representative of a trust or estate, the instrument is payable to the trustee, the representative, or a successor of either, whether or not the beneficiary or estate is also named.

**P11** (B) A person described as agent or similar representative of a named or identified person, the instrument is payable to the represented person, the representative, or a successor of the representative.

**P12** (C) A fund or organization that is not a legal entity, the instrument is payable to a representative of the members of the fund or organization.

**P13** (D) An office or to a person described as holding an office, the instrument is payable to the named person, the incumbent of the office, or a successor to the incumbent.

**P14** (d) If an instrument is payable to two or more persons alternatively, it is payable to any of them and may be negotiated, discharged, or enforced by any or all of them in possession of the instrument.

**P15** If an instrument is payable to two or more persons not alternatively, it is payable to all of them and may be negotiated, discharged, or enforced only by all of them.

**P16** If an instrument payable to two or more persons is ambiguous as to whether it is payable to the persons alternatively, the instrument is payable to the persons alternatively.
-/

/-!
## Choices made where the text is open

- P04: if the signature is automated and no supplier intent is given, I return no payees rather than falling back on the signers' intent.
- P10-P13 say "or": I return every listed person who exists (named or represented person plus the representatives) as the persons to whom the instrument is payable. The text could also mean that any one of them alone qualifies. For trust, estate and non-entity organization I return only the representatives.
- P10: the header has no field for a beneficiary or estate name that is also named, so it is not returned.
- P14: "any or all in possession" is modelled as anyOne.
- initialPayees removes duplicate names, since the same person may be intended by several signers.
- Order and duplicates in the result lists (e.g. two signers both intending the same person, or the order of represented person vs agent) are not fixed by the section.
- Automated signature with supplierIntended = none.
-/

/-!
## Points a checker marked as unclear or missing

- With automatedSignature true, the code ignores human signers entirely. P04 makes the supplier's intent control when the issuer's signature is automated, so this is a fair reading.
- For PayeeKind.office (P13) or agentOfPerson with no named person, the default namedPerson "" is included in the payee list as an empty-string 'person'.
- The interaction between P02 (misidentified payee) and holderPayees is not modeled. holderPayees uses the description on its face.
-/

namespace CaliforniaLaw.COM.S3110

/-- How the payee is described on the instrument (P05-P13). -/
inductive PayeeKind where
  /-- A person identified in an ordinary way, by name, number, etc. (P05). -/
  | plain
  /-- Payable to an account identified only by number (P07). -/
  | accountByNumberOnly
  /-- Payable to an account identified by number and by a person's name (P08). -/
  | accountByNumberAndName
  /-- A trust, estate, or a person described as trustee or representative of one (P10). -/
  | trustOrEstate
  /-- A person described as agent or similar representative of a named person (P11). -/
  | agentOfPerson
  /-- A fund or organization that is not a legal entity (P12). -/
  | nonEntityOrganization
  /-- An office, or a person described as holding an office (P13). -/
  | office
  deriving DecidableEq, Repr

/-- How several payees are joined (P14-P16). -/
inductive Joint where
  /-- Payable to "A or B" (alternatively) (P14). -/
  | alternatively
  /-- Payable to "A and B" (not alternatively) (P15). -/
  | notAlternatively
  /-- Ambiguous (P16). -/
  | ambiguous
  deriving DecidableEq, Repr

/-- Who can negotiate, discharge or enforce (P14-P16). -/
inductive Enforcers where
  /-- Any one of the payees, or any or all in possession. -/
  | anyOne
  /-- Only all of the payees together. -/
  | allTogether
  deriving DecidableEq, Repr

/-- Facts about one instrument. Persons are given as names (Strings). -/
structure Case where
  /-- For each person who signed in the name or behalf of the issuer, the person that signer intended as payee, whether or not authorized (P01, P03). -/
  signerIntended : List String := []
  /-- The issuer's signature was made by automated means such as a check-writing machine (P04). -/
  automatedSignature : Bool := false
  /-- If automated, the payee intended by the person who supplied the name or identification of the payee, whether or not authorized (P04). -/
  supplierIntended : Option String := none
  /-- How the payee is described (P05-P13). -/
  kind : PayeeKind := PayeeKind.plain
  /-- The person named in the description (the named person, represented person, named account holder, named office holder) (P08, P11, P13). -/
  namedPerson : String := ""
  /-- Person to whom the numbered account is payable (P07). -/
  accountPayableTo : String := ""
  /-- The trustee, representative, agent, incumbent of the office, or representative of members, together with their successors, who exist (P10-P13). -/
  representatives : List String := []
  /-- When two or more persons are payees, how they are joined (P14-P16). -/
  joint : Joint := Joint.alternatively
  deriving DecidableEq, Repr

/-- Helper: remove duplicates, keeping first occurrences. -/
def dedupStr (l : List String) : List String :=
  l.foldl (fun acc x => if acc.contains x then acc else acc ++ [x]) []

/-- Persons to whom the instrument is initially payable by intent of the signer(s) (P01-P04): every person intended by one or more signers, or, if the signature is automated, the person intended by the supplier. Does NOT cover the identification rules of subdivision (c). -/
-- P03: "the instrument is payable to any person intended by one or more of the signers."
-- P04: "If the signature of the issuer ... is made by automated means ... the payee ... is determined by
-- the intent of the person who supplied the name or identification of the payee".
def initialPayees (c : Case) : List String :=
  if c.automatedSignature then
    match c.supplierIntended with
    | some p => [p]
    | none => []
  else dedupStr c.signerIntended

/-- Persons to whom the instrument is payable for determining the holder, per the description rules in (c) (P07-P13), based on `kind`. For `plain` the list is `namedPerson`. -/
-- P07: account identified only by number -> "the person to whom the account is payable".
-- P08: account by number and name -> "the named person, whether or not that person is the owner".
-- P10: trust/estate -> "the trustee, the representative, or a successor of either".
-- P11: agent -> "the represented person, the representative, or a successor of the representative".
-- P12: non-entity fund -> "a representative of the members".
-- P13: office -> "the named person, the incumbent of the office, or a successor to the incumbent".
def holderPayees (c : Case) : List String :=
  match c.kind with
  | PayeeKind.plain => [c.namedPerson]
  | PayeeKind.accountByNumberOnly => [c.accountPayableTo]
  | PayeeKind.accountByNumberAndName => [c.namedPerson]
  | PayeeKind.trustOrEstate => dedupStr c.representatives
  | PayeeKind.agentOfPerson => dedupStr (c.namedPerson :: c.representatives)
  | PayeeKind.nonEntityOrganization => dedupStr c.representatives
  | PayeeKind.office => dedupStr (c.namedPerson :: c.representatives)

/-- Who may negotiate, discharge or enforce an instrument payable to two or more persons (P14-P16); ambiguous counts as alternatively. -/
-- P14: alternatively -> any of them. P15: not alternatively -> "only by all of them".
-- P16: ambiguous -> "payable to the persons alternatively".
def enforcers (c : Case) : Enforcers :=
  match c.joint with
  | Joint.alternatively => Enforcers.anyOne
  | Joint.notAlternatively => Enforcers.allTogether
  | Joint.ambiguous => Enforcers.anyOne

#guard initialPayees ({ signerIntended := ["A"] } : Case) == ["A"]
#guard initialPayees ({ signerIntended := ["A", "B"] } : Case) == ["A", "B"]
#guard initialPayees ({ signerIntended := ["A", "A"] } : Case) == ["A"]
#guard initialPayees ({ signerIntended := [] } : Case) == []
#guard initialPayees ({ signerIntended := ["A"], automatedSignature := true, supplierIntended := some "S" } : Case) == ["S"]
#guard initialPayees ({ signerIntended := ["A"], automatedSignature := true, supplierIntended := none } : Case) == []
#guard holderPayees ({ kind := PayeeKind.plain, namedPerson := "P" } : Case) == ["P"]
#guard holderPayees ({ kind := PayeeKind.accountByNumberOnly, accountPayableTo := "X", namedPerson := "N" } : Case) == ["X"]
#guard holderPayees ({ kind := PayeeKind.accountByNumberAndName, accountPayableTo := "X", namedPerson := "N" } : Case) == ["N"]
#guard holderPayees ({ kind := PayeeKind.trustOrEstate, namedPerson := "Estate", representatives := ["T", "S"] } : Case) == ["T", "S"]
#guard holderPayees ({ kind := PayeeKind.agentOfPerson, namedPerson := "Princ", representatives := ["Ag"] } : Case) == ["Princ", "Ag"]
#guard holderPayees ({ kind := PayeeKind.nonEntityOrganization, namedPerson := "Club", representatives := ["Rep"] } : Case) == ["Rep"]
#guard holderPayees ({ kind := PayeeKind.office, namedPerson := "Mayor Bob", representatives := ["Inc"] } : Case) == ["Mayor Bob", "Inc"]
#guard enforcers ({ joint := Joint.alternatively } : Case) == Enforcers.anyOne
#guard enforcers ({ joint := Joint.notAlternatively } : Case) == Enforcers.allTogether
#guard enforcers ({ joint := Joint.ambiguous } : Case) == Enforcers.anyOne

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single signer intent (P01): payable to the person intended by the signer
#guard (initialPayees {signerIntended := ["Alice"]} == ["Alice"])

-- two signers intend different persons: Alice (P03): payable to any person intended by one or more signers
#guard ((initialPayees {signerIntended := ["Alice", "Bob"]}).contains "Alice")

-- two signers intend different persons: Bob (P03): payable to any person intended by one or more signers
#guard ((initialPayees {signerIntended := ["Alice", "Bob"]}).contains "Bob")

-- two signers: nobody else (P03): only persons intended by a signer
#guard ((initialPayees {signerIntended := ["Alice", "Bob"]}).contains "Carol" == false)

-- automated signature, supplier intent (P04): payee determined by intent of the person who supplied the name
#guard (initialPayees {automatedSignature := true, supplierIntended := some "Sam"} == ["Sam"])

-- automated signature overrides listed signer intent (P04): with automated signature the supplier's intent determines payee
#guard ((initialPayees {automatedSignature := true, supplierIntended := some "Sam", signerIntended := ["Xena"]}).contains "Sam")

-- plain payee (P05): identified by name
#guard (holderPayees {kind := PayeeKind.plain, namedPerson := "Alice"} == ["Alice"])

-- account by number only (P07): payable to the person to whom the account is payable
#guard (holderPayees {kind := PayeeKind.accountByNumberOnly, accountPayableTo := "Owner", namedPerson := ""} == ["Owner"])

-- account by number and name (P08): payable to the named person whether or not owner of the account
#guard (holderPayees {kind := PayeeKind.accountByNumberAndName, namedPerson := "Named", accountPayableTo := "Owner"} == ["Named"])

-- trust: trustee not beneficiary (P10): payable to trustee whether or not beneficiary is also named
#guard (holderPayees {kind := PayeeKind.trustOrEstate, namedPerson := "Beneficiary", representatives := ["Trustee"]} == ["Trustee"])

-- agent: represented person (P11): payable to the represented person
#guard ((holderPayees {kind := PayeeKind.agentOfPerson, namedPerson := "Principal", representatives := ["Agent"]}).contains "Principal")

-- agent: the agent (P11): payable to the representative
#guard ((holderPayees {kind := PayeeKind.agentOfPerson, namedPerson := "Principal", representatives := ["Agent"]}).contains "Agent")

-- non-entity organization (P12): payable to a representative of the members
#guard (holderPayees {kind := PayeeKind.nonEntityOrganization, representatives := ["Rep"]} == ["Rep"])

-- office: named person (P13): payable to the named person
#guard ((holderPayees {kind := PayeeKind.office, namedPerson := "Named", representatives := ["Incumbent", "Successor"]}).contains "Named")

-- office: incumbent and successor (P13): payable to the incumbent or a successor
#guard ((holderPayees {kind := PayeeKind.office, namedPerson := "Named", representatives := ["Incumbent", "Successor"]}).contains "Incumbent" && (holderPayees {kind := PayeeKind.office, namedPerson := "Named", representatives := ["Incumbent", "Successor"]}).contains "Successor")

-- alternatively (P14): any of them may negotiate
#guard (enforcers {joint := Joint.alternatively} == Enforcers.anyOne)

-- not alternatively (P15): only by all of them
#guard (enforcers {joint := Joint.notAlternatively} == Enforcers.allTogether)

-- ambiguous (P16): ambiguous is treated as alternatively
#guard (enforcers {joint := Joint.ambiguous} == Enforcers.anyOne)

end CaliforniaLaw.COM.S3110

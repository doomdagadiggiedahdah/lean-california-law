/-!
# Commercial Code § 3401

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 13 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** A person is not liable on an instrument unless (a) the person signed the instrument, or (b) the person is represented by an agent or representative who signed the instrument and the signature is binding on the represented person under Section 3402.
-/

namespace CaliforniaLaw.COM.S3401

/-- Facts about whether a person is liable on an instrument. -/
structure Case where
  /-- The person personally signed the instrument (P01(a)). -/
  signedPersonally : Bool := false
  /-- An agent or representative of the person signed the instrument (P01(b)). -/
  agentSigned : Bool := false
  /-- The agent's signature is binding on the represented person under Section 3402; a question decided by that section, one yes/no field (P01(b)). -/
  signatureBindingUnder3402 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person can be liable on the instrument under this section: 1 if a condition of P01 is met, 0 if not. It does NOT say the person is actually liable (other rules may still defeat liability); 0 means not liable. -/
-- "A person is not liable on an instrument unless (a) the person signed the instrument,
-- or (b) the person is represented by an agent or representative who signed the
-- instrument and the signature is binding on the represented person under Section 3402."
-- The "and" in (b) joins agent signing and binding signature; "or" joins (a) and (b).
def mayBeLiable (c : Case) : Nat :=
  if c.signedPersonally || (c.agentSigned && c.signatureBindingUnder3402) then 1 else 0

#guard mayBeLiable {} = 0
#guard mayBeLiable { signedPersonally := true } = 1
#guard mayBeLiable { agentSigned := true, signatureBindingUnder3402 := true } = 1
#guard mayBeLiable { agentSigned := true } = 0
#guard mayBeLiable { signatureBindingUnder3402 := true } = 0
#guard mayBeLiable { signedPersonally := true, agentSigned := true } = 1
#guard mayBeLiable { signedPersonally := true, signatureBindingUnder3402 := true } = 1
#guard mayBeLiable { signedPersonally := true, agentSigned := true, signatureBindingUnder3402 := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signed personally (P01): (a)
#guard (mayBeLiable {signedPersonally := true} == 1)

-- agent signed, binding (P01): (b)
#guard (mayBeLiable {agentSigned := true, signatureBindingUnder3402 := true} == 1)

-- agent signed, not binding (P01): (b) requires binding signature
#guard (mayBeLiable {agentSigned := true, signatureBindingUnder3402 := false} == 0)

-- binding flag but no agent signature (P01): (b) requires agent to have signed
#guard (mayBeLiable {agentSigned := false, signatureBindingUnder3402 := true} == 0)

-- nobody signed (P01): neither condition
#guard (mayBeLiable {} == 0)

-- signed personally and agent not binding (P01): (a) suffices
#guard (mayBeLiable {signedPersonally := true, agentSigned := true, signatureBindingUnder3402 := false} == 1)

-- all true (P01): both conditions
#guard (mayBeLiable {signedPersonally := true, agentSigned := true, signatureBindingUnder3402 := true} == 1)

-- signed personally, binding flag, no agent (P01): (a) suffices
#guard (mayBeLiable {signedPersonally := true, signatureBindingUnder3402 := true} == 1)

-- agent signed alone default binding (P01): binding not shown
#guard (mayBeLiable {agentSigned := true} == 0)

-- removing personal signature drops liability (P01): only (a) was met
#guard (mayBeLiable {signedPersonally := true, agentSigned := true} - mayBeLiable {signedPersonally := false, agentSigned := true} == 1)

-- both routes give same answer (P01): either condition suffices
#guard (mayBeLiable {signedPersonally := true} == mayBeLiable {agentSigned := true, signatureBindingUnder3402 := true})

-- two unrelated failures sum zero (P01): each fails (b)
#guard (mayBeLiable {agentSigned := true} + mayBeLiable {signatureBindingUnder3402 := true} == 0)

end CaliforniaLaw.COM.S3401

/-!
# Civil Code § 1954.208

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** Unless it can be documented that a penalty is primarily the result of a tenant’s or tenants’ failure to comply with state or local water use regulations or restrictions, or both, regarding wasting of water, a landlord shall not charge, recover, or allow to be charged or recovered, fees incurred by the landlord from the water purveyors, billing agent, or any other person for any deposit, disconnection, reconnection, late payment by the landlord, or any other penalty assessed against
the landlord.

**P02** This section shall not prevent a landlord from charging a tenant for the tenant’s late payment of any bill.
-/

/-!
## Choices made where the text is open

- The "unless it can be documented that a penalty is primarily the result of..." clause is read as covering every listed fee (deposit, disconnection, reconnection, landlord late payment, other penalty), though a deposit is not obviously a "penalty". Should deposits be excluded from the exception?
- "Primarily" is left to the header's yes/no documentation flag; what counts as documented, or primary, is for a person or court to decide.
- P02 lets the landlord charge a tenant for the tenant's own late payment of a bill. It is not modelled, since it is not one of the landlord's fees in the header.
- Whether the documented-tenant-waste exception ("a penalty ... primarily the result of") covers non-penalty fees such as deposit, disconnection, reconnection, or landlord late-payment fees, or only penalties.
-/

/-!
## Points a checker marked as unclear or missing

- The 'unless it can be documented that a penalty is primarily the result of ... tenants' failure' exception is applied to every fee kind, including deposit, disconnection, reconnection and the landlord's own late payment. The words say 'a penalty', so a narrower reading (penalties only) is possible. But the exception sits at the head of the whole prohibition, so the code's reading is fair.
- P02 (a landlord may charge for the tenant's own late payment) is outside the Fee model. Such charges are not landlord-incurred fees, so they are not wrongly prohibited.
-/

namespace CaliforniaLaw.CIV.S1954_208

/-- Kind of fee the landlord incurred (P01). -/
inductive FeeKind where
  | deposit
  | disconnection
  | reconnection
  /-- Late payment by the landlord. -/
  | landlordLatePayment
  /-- Any other penalty assessed against the landlord. -/
  | otherPenalty
  deriving DecidableEq, Repr

/-- A fee the landlord incurred from a water purveyor, billing agent or other person (P01). -/
structure Fee where
  /-- Kind of fee. -/
  kind : FeeKind := FeeKind.otherPenalty
  /-- Amount, in cents. -/
  amountCents : Nat := 0
  /-- P01: it is documented that the penalty is primarily the result of tenants' failure to comply with state or local water use regulations or restrictions on wasting water. -/
  documentedTenantWasteCaused : Bool := false
  /-- P01: the landlord charged, recovered, or allowed this to be charged or recovered from tenants. -/
  chargedToTenants : Bool := false
  deriving DecidableEq, Repr

/-- The landlord's fees and charges (CIV 1954.208). -/
structure Case where
  /-- P01: fees incurred by the landlord. -/
  fees : List Fee := []
  deriving DecidableEq, Repr

/-- Total in cents of fees the landlord may charge or recover from tenants under P01: sum of amounts of fees documented as tenant waste caused. Does not cover a tenant's own late payment of a bill (P02), which is not one of these fees. -/
/- "Unless it can be documented that a penalty is primarily the result of a tenant's or tenants' failure to comply with state or local water use regulations or restrictions, or both, regarding wasting of water, a landlord shall not charge, recover, or allow to be charged or recovered, fees incurred by the landlord ... for any deposit, disconnection, reconnection, late payment by the landlord, or any other penalty"
   The "unless" is read as applying to every listed kind of fee, as the header says. -/
def recoverableFeeCents (c : Case) : Nat :=
  c.fees.foldl (fun acc f => if f.documentedTenantWasteCaused then acc + f.amountCents else acc) 0

/-- Total in cents of fees actually charged to tenants that P01 prohibits (chargedToTenants and not documentedTenantWasteCaused). -/
/- Same quote: a fee that is charged to tenants without the documentation is prohibited. -/
def prohibitedChargedCents (c : Case) : Nat :=
  c.fees.foldl
    (fun acc f => if f.chargedToTenants && !f.documentedTenantWasteCaused then acc + f.amountCents else acc) 0

#guard recoverableFeeCents {} = 0
#guard recoverableFeeCents { fees := [{ amountCents := 100, documentedTenantWasteCaused := true }] } = 100
#guard recoverableFeeCents { fees := [{ amountCents := 100 }] } = 0
#guard recoverableFeeCents { fees := [{ amountCents := 100, documentedTenantWasteCaused := true }, { amountCents := 50 }, { amountCents := 25, documentedTenantWasteCaused := true }] } = 125
#guard recoverableFeeCents { fees := [{ kind := FeeKind.deposit, amountCents := 70 }] } = 0
#guard prohibitedChargedCents {} = 0
#guard prohibitedChargedCents { fees := [{ amountCents := 50, chargedToTenants := true }] } = 50
#guard prohibitedChargedCents { fees := [{ amountCents := 50 }] } = 0
#guard prohibitedChargedCents { fees := [{ amountCents := 50, chargedToTenants := true, documentedTenantWasteCaused := true }] } = 0
#guard prohibitedChargedCents { fees := [{ amountCents := 50, chargedToTenants := true }, { amountCents := 30, chargedToTenants := true, kind := FeeKind.disconnection }, { amountCents := 10 }] } = 80

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no fees: recoverable (P01): nothing
#guard (recoverableFeeCents {} == 0)

-- no fees: prohibited (P01): nothing
#guard (prohibitedChargedCents {} == 0)

-- documented waste penalty recoverable (P01): exception for documented tenant water waste
#guard (recoverableFeeCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 5000, documentedTenantWasteCaused := true}]} == 5000)

-- undocumented penalty not recoverable (P01): general prohibition
#guard (recoverableFeeCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 5000, documentedTenantWasteCaused := false}]} == 0)

-- undocumented penalty charged (P01): prohibited charge
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 5000, chargedToTenants := true}]} == 5000)

-- documented penalty charged (P01): exception applies
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 5000, documentedTenantWasteCaused := true, chargedToTenants := true}]} == 0)

-- undocumented, not charged (P01): not charged
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 5000, chargedToTenants := false}]} == 0)

-- deposit fee charged (P01): deposit fee may not be charged
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.deposit, amountCents := 2500, chargedToTenants := true}]} == 2500)

-- reconnection fee charged (P01): reconnection fee
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.reconnection, amountCents := 3000, chargedToTenants := true}]} == 3000)

-- landlord late fee charged (P01 P02): landlord's own late payment
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.landlordLatePayment, amountCents := 700, chargedToTenants := true}]} == 700)

-- disconnection fee not recoverable (P01): undocumented
#guard (recoverableFeeCents {fees := [{kind := FeeKind.disconnection, amountCents := 4000, chargedToTenants := true}]} == 0)

-- mixed list recoverable (P01): 1000 + 400
#guard (recoverableFeeCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 1000, documentedTenantWasteCaused := true, chargedToTenants := true}, {kind := FeeKind.deposit, amountCents := 2000, chargedToTenants := true}, {kind := FeeKind.reconnection, amountCents := 3000}, {kind := FeeKind.otherPenalty, amountCents := 400, documentedTenantWasteCaused := true}]} == 1400)

-- mixed list prohibited (P01): only the undocumented charged deposit
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.otherPenalty, amountCents := 1000, documentedTenantWasteCaused := true, chargedToTenants := true}, {kind := FeeKind.deposit, amountCents := 2000, chargedToTenants := true}, {kind := FeeKind.reconnection, amountCents := 3000}, {kind := FeeKind.otherPenalty, amountCents := 400, documentedTenantWasteCaused := true}]} == 2000)

-- two undocumented charged (P01): 1500 + 2500
#guard (prohibitedChargedCents {fees := [{kind := FeeKind.disconnection, amountCents := 1500, chargedToTenants := true}, {kind := FeeKind.reconnection, amountCents := 2500, chargedToTenants := true}]} == 4000)

end CaliforniaLaw.CIV.S1954_208

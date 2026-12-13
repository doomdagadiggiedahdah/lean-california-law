/-!
# Civil Code § 1950.8

Status: **passed**

## The law

Stats. 2001, Ch. 368, Sec. 1 (AB 533, 2001-02 session). In force from 2002-01-01.

**P01** (a) This section applies only to commercial leases and nonresidential tenancies of real property.

**P02** (b) It shall be unlawful for any person to require, demand, or cause to make payable any payment of money, including, but not limited to, “key money,” however denominated, or the lessor’s attorney’s fees reasonably incurred in preparing the lease or rental agreement, as a condition of initiating, continuing, or renewing a lease or rental agreement, unless the amount of payment
is stated in the written lease or rental agreement.

**P03** (c) Any person who requires, demands, or causes to make payable any payment in violation of subdivision (a), shall be subject to civil penalty of three times the amount of actual damages proximately suffered by the person seeking to obtain the lease or rental of real property, and the person so damaged shall be entitled to an award of costs, including reasonable attorney’s fees, reasonable incurred in connection with obtaining the civil penalty.

**P04** (d) Nothing in this section shall prohibit the advance payment of rent, if the amount and character of the payment are clearly stated in a written lease or rental agreement.

**P05** (e) Nothing in this section shall prohibit any person from charging a reasonable amount for the purpose of conducting reasonable business activity in
connection with initiating, continuing, or renewing a lease or rental agreement for nonresidential real property, including, but not limited to, verifying creditworthiness or qualifications of any person seeking to initiate, continue, or renew a lease or rental agreement for any use other than residential use, or cleaning fees, reasonably incurred in connection with the hiring of the real property.

**P06** (f) Nothing in this section shall prohibit a person from increasing a tenant’s rent for nonresidential real property in order to recover building operating costs incurred on behalf of the tenant, if the right to the rent, the method of calculating the increase, and the period of time covered by the increase is stated in the lease or rental agreement.
-/

/-!
## Choices made where the text is open

- P03 refers to "a payment in violation of subdivision (a)", but (a) only states scope and the prohibition is in (b). Read as a violation of (b).
- A payment whose amount is stated in the written lease is lawful under (b) whatever its kind. Whether (d) additionally requires the character to be stated, when the amount alone is stated, is not decided: the amount alone is read as enough under (b).
- Exceptions (d), (e), (f) are read as saving an unstated payment only when their own condition holds (character stated; reasonable amount; right, method and period stated).
- Attorney's fees "reasonably incurred in preparing the lease" are listed in (b) as a payment that must be stated; the header models them as a conditionPayment.
- The penalty is read as 3 x actual damages once, however many unlawful payments there are.
- (e) says "any person" may charge for business activity, but the text only mentions verifying creditworthiness for non-residential use; read as applying to all nonresidential leases covered by (a).
- Advance rent with neither amount nor character stated: whether it is a "condition" payment made unlawful by (b), since (d) only says nothing prohibits it when stated.
- Business activity charge of an unreasonable amount, not stated in the lease: (e) does not save it, but whether (b) reaches it is not stated.
- Operating-cost rent increase without right/method/period stated in the lease.
- P03 refers to violation of "subdivision (a)", which states no duty; the penalty is assumed to follow (b).
-/

/-!
## Points a checker marked as unclear or missing

- P03 refers to a 'violation of subdivision (a)', but (a) is only a scope clause. The model treats violations of (b) as triggering the penalty, which is the only workable reading.
- whether a payment is actually required, demanded, or made payable 'as a condition of initiating, continuing, or renewing' is not a separate fact. It is assumed by the PaymentKind classification.
-/

namespace CaliforniaLaw.CIV.S1950_8

/-- Kind of payment demanded in connection with a lease (P02-P06). -/
inductive PaymentKind where
  /-- Key money or any other payment, including the lessor's attorney's fees reasonably
  incurred in preparing the lease, required as a condition of initiating, continuing or
  renewing the lease (P02). -/
  | conditionPayment
  /-- Advance payment of rent (P04). -/
  | advanceRent
  /-- A charge for reasonable business activity in connection with initiating, continuing or
  renewing a nonresidential lease, such as verifying creditworthiness, or reasonably incurred
  cleaning fees (P05). -/
  | businessActivityCharge
  /-- A rent increase to recover building operating costs incurred on behalf of the tenant (P06). -/
  | operatingCostRentIncrease
  deriving DecidableEq, Repr

/-- One payment required, demanded or made payable (P02-P06). -/
structure Payment where
  /-- Kind of payment. -/
  kind : PaymentKind
  /-- The amount of the payment is stated in the written lease or rental agreement (P02). -/
  amountStatedInWrittenLease : Bool := false
  /-- For advanceRent: both the amount and character of the payment are clearly stated in the
  written lease (P04). -/
  amountAndCharacterStated : Bool := false
  /-- For businessActivityCharge: the amount is reasonable (P05). -/
  reasonableAmount : Bool := false
  /-- For operatingCostRentIncrease: the right to the rent, the method of calculating the
  increase, and the period covered are stated in the lease (P06). -/
  rightMethodPeriodStated : Bool := false
  deriving DecidableEq, Repr

/-- A commercial lease situation (P01-P06). -/
structure Case where
  /-- The lease is a commercial lease or nonresidential tenancy of real property (P01). -/
  isNonresidential : Bool := false
  /-- Payments required, demanded or made payable (P02-P06). -/
  payments : List Payment := []
  /-- Actual damages proximately suffered by the person seeking the lease, in cents (P03). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/- A payment is unlawful when its amount is not stated in the written lease (b) and no
exception saves it: (d) advance rent "if the amount and character of the payment are clearly
stated"; (e) "a reasonable amount for the purpose of conducting reasonable business activity";
(f) rent increase "if the right to the rent, the method of calculating the increase, and the
period of time covered by the increase is stated". -/
def isUnlawful (p : Payment) : Bool :=
  if p.amountStatedInWrittenLease then false
  else match p.kind with
    | PaymentKind.conditionPayment => true
    | PaymentKind.advanceRent => !p.amountAndCharacterStated
    | PaymentKind.businessActivityCharge => !p.reasonableAmount
    | PaymentKind.operatingCostRentIncrease => !p.rightMethodPeriodStated

/-- Number of the payments that are unlawful under this section: those not saved by the
exceptions in P04, P05 or P06, and not stated in the written lease (P02). 0 if the section
does not apply (P01). -/
/- (a): "This section applies only to commercial leases and nonresidential tenancies".
(b): "unlawful for any person to require, demand, or cause to make payable any payment of
money ... as a condition of initiating, continuing, or renewing a lease or rental agreement,
unless the amount of payment is stated in the written lease or rental agreement." -/
def unlawfulPaymentCount (c : Case) : Nat :=
  if c.isNonresidential then c.payments.countP isUnlawful else 0

/-- Civil penalty in cents: three times actual damages if at least one payment is unlawful,
else 0 (P03). Does NOT cover the costs and attorney's fees award. -/
/- (c): "shall be subject to civil penalty of three times the amount of actual damages
proximately suffered by the person seeking to obtain the lease". -/
def civilPenaltyCents (c : Case) : Nat :=
  if unlawfulPaymentCount c > 0 then 3 * c.actualDamagesCents else 0

def keyMoney : Payment := { kind := PaymentKind.conditionPayment }

#guard unlawfulPaymentCount { isNonresidential := true, payments := [keyMoney] } == 1
#guard unlawfulPaymentCount { isNonresidential := false, payments := [keyMoney] } == 0
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ keyMoney with amountStatedInWrittenLease := true }] } == 0
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ kind := PaymentKind.advanceRent, amountAndCharacterStated := true }] } == 0
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ kind := PaymentKind.advanceRent }] } == 1
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ kind := PaymentKind.businessActivityCharge, reasonableAmount := true }] } == 0
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ kind := PaymentKind.businessActivityCharge }] } == 1
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ kind := PaymentKind.operatingCostRentIncrease, rightMethodPeriodStated := true }] } == 0
#guard unlawfulPaymentCount { isNonresidential := true, payments := [{ kind := PaymentKind.operatingCostRentIncrease }, keyMoney] } == 2
#guard civilPenaltyCents { isNonresidential := true, payments := [keyMoney], actualDamagesCents := 1000 } == 3000
#guard civilPenaltyCents { isNonresidential := true, payments := [keyMoney, keyMoney], actualDamagesCents := 1000 } == 3000
#guard civilPenaltyCents { isNonresidential := true, payments := [], actualDamagesCents := 1000 } == 0
#guard civilPenaltyCents { isNonresidential := false, payments := [keyMoney], actualDamagesCents := 1000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- key money not in lease (P01 P02): amount not stated in written lease
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment}]} == 1)

-- key money stated in lease (P02): stated amount allowed
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment, amountStatedInWrittenLease := true}]} == 0)

-- residential lease (P01): section applies only to commercial/nonresidential
#guard (unlawfulPaymentCount {payments := [{kind := PaymentKind.conditionPayment}]} == 0)

-- no payments (P02): nothing demanded
#guard (unlawfulPaymentCount {isNonresidential := true} == 0)

-- advance rent clearly stated (P04): advance rent saved
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.advanceRent, amountAndCharacterStated := true}]} == 0)

-- advance rent amount stated only (P02 P04): amount stated in written lease satisfies (b)
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.advanceRent, amountStatedInWrittenLease := true}]} == 0)

-- reasonable business charge (P05): reasonable charge allowed
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.businessActivityCharge, reasonableAmount := true}]} == 0)

-- operating cost increase stated (P06): allowed
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.operatingCostRentIncrease, rightMethodPeriodStated := true}]} == 0)

-- two unstated, one stated (P02): two unstated
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment}, {kind := PaymentKind.conditionPayment}, {kind := PaymentKind.conditionPayment, amountStatedInWrittenLease := true}]} == 2)

-- mixed: business charge plus key money (P02 P05): only key money unlawful
#guard (unlawfulPaymentCount {isNonresidential := true, payments := [{kind := PaymentKind.businessActivityCharge, reasonableAmount := true}, {kind := PaymentKind.conditionPayment}]} == 1)

-- penalty treble (P03): 3 x 1000
#guard (civilPenaltyCents {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment}], actualDamagesCents := 1000} == 3000)

-- penalty not per payment (P03): three times actual damages
#guard (civilPenaltyCents {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment}, {kind := PaymentKind.conditionPayment}], actualDamagesCents := 1000} == 3000)

-- no unlawful payment (P03): no violation
#guard (civilPenaltyCents {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment, amountStatedInWrittenLease := true}], actualDamagesCents := 1000} == 0)

-- residential, no penalty (P01 P03): section inapplicable
#guard (civilPenaltyCents {payments := [{kind := PaymentKind.conditionPayment}], actualDamagesCents := 1000} == 0)

-- zero damages (P03): 3 x 0
#guard (civilPenaltyCents {isNonresidential := true, payments := [{kind := PaymentKind.conditionPayment}]} == 0)

end CaliforniaLaw.CIV.S1950_8

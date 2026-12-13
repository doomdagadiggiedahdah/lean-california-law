/-!
# Code of Civil Procedure § 384

Status: **passed**

## The law

Stats. 2018, Ch. 776, Sec. 6 (AB 3250, 2017-18 session). In force from 2019-01-01.

**P01** (a) It is the policy of the State of California to ensure that the unpaid cash residue and unclaimed or abandoned funds in class action litigation are distributed, to the fullest extent possible, in a manner designed either to further the purposes of the underlying class action or causes of action, or to promote justice for all Californians.

**P02** The Legislature finds that the use of funds for these purposes is in the public
interest, is a proper use of the funds, and is consistent with essential public and governmental purposes.

**P03** (b) Except as provided in subdivision (c), before the entry of a judgment in a class action established pursuant to Section 382 that provides for the payment of money to members of the class, the court shall determine the total amount that will be payable to all class members if all class members are paid the amount to which they are entitled pursuant to the judgment.

**P04** The court shall also set a date when the parties shall report to the court the total amount that was actually paid to the class members.

**P05** After the report is received, the court shall amend the judgment to direct the defendant to pay the sum of the unpaid residue or unclaimed or abandoned class member funds, plus any interest that has accrued thereon, to nonprofit organizations or foundations to support projects that will benefit the class or similarly situated persons, or
that promote the law consistent with the objectives and purposes of the underlying cause of action, to child advocacy programs, or to nonprofit organizations providing civil legal services to the indigent.

**P06** The court shall ensure that the distribution of any unpaid residue or unclaimed or abandoned class member funds derived from multistate or national cases brought under California law shall provide substantial or commensurate benefit to California consumers.

**P07** For purposes of this subdivision, “judgment” includes a consent judgment, decree, or settlement agreement that has been approved by the court.

**P08** (c) This section shall not apply to any class action brought against any public entity, as defined in Section 811.2 of the Government Code, or against any public employee, as defined in Section 811.4 of the Government Code.

**P09** However, this section shall not be construed to abrogate any equitable cy pres remedy that may be available in any class action
with regard to all or part of the cash residue or unclaimed or abandoned class member funds.
-/

/-!
## Choices made where the text is open

- P05 lists several kinds of recipient (nonprofits supporting the class, child advocacy programs, civil legal services nonprofits). Which one receives the money is left to the court; the function returns only the amount.
- P06: for multistate or national cases the court must ensure substantial or commensurate benefit to California consumers. What that means in numbers is left to the court; I do not reduce the amount.
- If actual payments exceed the total payable, I treat the residue as 0.
- Accrued interest is always added to the residue, even when the residue is 0. Is that intended?
- P09 keeps equitable cy pres remedies; whether a cy pres remedy changes the amount is not modelled.
- Interest reported when the residue is zero (fully paid): interest "accrued thereon" refers to the residue, so whether a nonzero interest figure is still redirected is not fixed.
-/

/-!
## Points a checker marked as unclear or missing

- A case with both a public defendant and private co-defendants cannot be expressed, because there is a single Bool field. The P09 equitable cy pres remedy, which survives P08, is not modelled. The P06 requirement of benefit to California consumers and the allowed recipient categories are not modelled either.
- P07 includes only a settlement agreement 'approved by the court'. The judgmentProvidesMoney field folds that approval into one Bool.
-/

namespace CaliforniaLaw.CCP.S384

/-- A class action judgment providing money payments (P03-P09). -/
structure Case where
  /-- The action is a class action established under Section 382 (P03). -/
  isClassActionUnderSection382 : Bool := true
  /-- The judgment (including approved consent judgment, decree or settlement agreement) provides for payment of money to class members (P03, P07). -/
  judgmentProvidesMoney : Bool := true
  /-- The action is against a public entity (Gov. Code 811.2) or a public employee (Gov. Code 811.4) (P08). -/
  againstPublicEntityOrEmployee : Bool := false
  /-- Total amount payable to all class members if all are paid in full, in cents (P03). -/
  totalPayableCents : Nat := 0
  /-- Total amount actually paid to class members as reported to the court, in cents (P04). -/
  actuallyPaidCents : Nat := 0
  /-- Interest accrued on the unpaid residue or unclaimed funds, in cents (P05). -/
  accruedInterestCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount, in cents, the amended judgment directs the defendant to pay to nonprofit organizations or foundations,
child advocacy programs or civil legal services nonprofits: unpaid residue (total payable minus actually paid,
not below 0) plus accrued interest (P05). 0 if the section does not apply (not a covered class action, no money
judgment, or public defendant, P08). Does NOT cover who receives it or equitable cy pres remedies (P09). -/
/- P03: "before the entry of a judgment in a class action established pursuant to Section 382 that provides for
   the payment of money to members of the class, the court shall determine the total amount that will be
   payable to all class members".
   P05: "the court shall amend the judgment to direct the defendant to pay the sum of the unpaid residue or
   unclaimed or abandoned class member funds, plus any interest that has accrued thereon".
   P07: "judgment" includes an approved consent judgment, decree, or settlement agreement.
   P08: "This section shall not apply to any class action brought against any public entity ... or against
   any public employee". Nat subtraction stops at 0, so an overpayment gives no negative residue. -/
def residueToRedirectCents (c : Case) : Nat :=
  if c.isClassActionUnderSection382 && c.judgmentProvidesMoney && !c.againstPublicEntityOrEmployee then
    (c.totalPayableCents - c.actuallyPaidCents) + c.accruedInterestCents
  else 0

#guard residueToRedirectCents { totalPayableCents := 1000, actuallyPaidCents := 600 } == 400
#guard residueToRedirectCents { totalPayableCents := 1000, actuallyPaidCents := 600, accruedInterestCents := 25 } == 425
#guard residueToRedirectCents { totalPayableCents := 1000, actuallyPaidCents := 1000 } == 0
#guard residueToRedirectCents { totalPayableCents := 1000, actuallyPaidCents := 1001 } == 0
#guard residueToRedirectCents { totalPayableCents := 1000, actuallyPaidCents := 999 } == 1
#guard residueToRedirectCents { totalPayableCents := 1000, actuallyPaidCents := 1000, accruedInterestCents := 5 } == 5
#guard residueToRedirectCents { totalPayableCents := 1000, againstPublicEntityOrEmployee := true } == 0
#guard residueToRedirectCents { totalPayableCents := 1000, isClassActionUnderSection382 := false } == 0
#guard residueToRedirectCents { totalPayableCents := 1000, judgmentProvidesMoney := false } == 0
#guard residueToRedirectCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- partial payment with interest (P03 P04 P05): 100000-60000=40000 plus 500
#guard (residueToRedirectCents {totalPayableCents := 100000, actuallyPaidCents := 60000, accruedInterestCents := 500} == 40500)

-- partial payment no interest (P05): unpaid residue
#guard (residueToRedirectCents {totalPayableCents := 50000, actuallyPaidCents := 20000} == 30000)

-- nothing paid (P05): all unpaid
#guard (residueToRedirectCents {totalPayableCents := 50000} == 50000)

-- fully paid (P05): no residue
#guard (residueToRedirectCents {totalPayableCents := 1000, actuallyPaidCents := 1000} == 0)

-- one cent unpaid (P05): 1 cent residue
#guard (residueToRedirectCents {totalPayableCents := 1000, actuallyPaidCents := 999} == 1)

-- overpaid (P05): no unpaid residue
#guard (residueToRedirectCents {totalPayableCents := 1000, actuallyPaidCents := 1001} == 0)

-- residue and interest 6000+250 (P05): 6000 + 250
#guard (residueToRedirectCents {totalPayableCents := 10000, actuallyPaidCents := 4000, accruedInterestCents := 250} == 6250)

-- public entity defendant (P08): section does not apply to public entities or employees
#guard (residueToRedirectCents {againstPublicEntityOrEmployee := true, totalPayableCents := 100000, actuallyPaidCents := 60000, accruedInterestCents := 500} == 0)

-- not a Section 382 class action (P03): only class actions under 382
#guard (residueToRedirectCents {isClassActionUnderSection382 := false, totalPayableCents := 100000, actuallyPaidCents := 60000} == 0)

-- judgment provides no money (P03): only judgments for payment of money to class
#guard (residueToRedirectCents {judgmentProvidesMoney := false, totalPayableCents := 100000, actuallyPaidCents := 60000} == 0)

-- public defendant and no money (P03 P08): excluded twice over
#guard (residueToRedirectCents {againstPublicEntityOrEmployee := true, judgmentProvidesMoney := false, totalPayableCents := 5000} == 0)

-- large amounts (P05): 250000000-187654321=62345679; +1234567=63580246
#guard (residueToRedirectCents {totalPayableCents := 250000000, actuallyPaidCents := 187654321, accruedInterestCents := 1234567} == 63580246)

end CaliforniaLaw.CCP.S384

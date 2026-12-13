/-!
# Code of Civil Procedure § 1174

Status: **passed**

## The law

Stats. 1993, Ch. 755, Sec. 2 (SB 444, 1993-94 session). In force from 1994-01-01.

**P01** (a) If upon the trial, the verdict of the jury, or, if the case be tried without a jury, the findings of the court be in favor of the plaintiff and against the defendant, judgment shall be entered for the possession of the premises; and if the proceedings be for an unlawful detainer after neglect, or failure to perform the conditions or covenants of the lease or agreement under which the property is held, or after default in the payment of rent, the judgment shall also declare the forfeiture of that lease or agreement if the notice required
by Section 1161 states the election of the landlord to declare the forfeiture thereof, but if that notice does not so state that election, the lease or agreement shall not be forfeited.

**P02** Except as provided in Section 1166a, in any action for unlawful detainer brought by a petroleum distributor against a gasoline dealer, possession shall not be restored to the petroleum distributor unless the court in the unlawful detainer action determines that the petroleum distributor had good cause under Section 20999.1 of the Business and Professions Code to terminate, cancel, or refuse to renew the franchise of the gasoline dealer.

**P03** In any action for unlawful detainer brought by a petroleum distributor against the gasoline dealer, the court may, at the time of request of either party, require the tenant to make rental payments into the court, for the lessor, at the contract rate, pending the resolution of the action.

**P04** (b) The jury or the court, if the proceedings be tried without a jury, shall also assess the damages occasioned to the plaintiff by any forcible entry, or by any forcible or unlawful detainer, alleged in the complaint and proved on the trial, and find the amount of any rent due, if the alleged unlawful detainer be after default in the payment of rent.

**P05** If the defendant is found guilty of forcible entry, or forcible or unlawful detainer, and malice is shown, the plaintiff may be awarded statutory damages of up to six hundred dollars ($600), in addition to actual damages, including rent found due.

**P06** The trier of fact shall determine whether actual damages, statutory damages, or both, shall be awarded, and judgment shall be entered accordingly.

**P07** (c) When the proceeding is for an unlawful detainer after default in the payment of rent, and the lease or agreement under which the rent is
payable has not by its terms expired, and the notice required by Section 1161 has not stated the election of the landlord to declare the forfeiture thereof, the court may, and, if the lease or agreement is in writing, is for a term of more than one year, and does not contain a forfeiture clause, shall order that a writ shall not be issued to enforce the judgment until the expiration of five days after the entry of the judgment, within which time the tenant, or any subtenant, or any mortgagee of the term, or any other party interested in its continuance, may pay into the court, for the landlord, the amount found due as rent, with interest thereon, and the amount of the damages found by the jury or the court for the unlawful detainer, and the costs of the proceedings, and thereupon the judgment shall be satisfied and the tenant be restored to the tenant’s estate.

**P08** If payment as provided in this subdivision is not made within five days, the judgment may be enforced for its full amount and for the possession of
the premises.

**P09** In all other cases the judgment may be enforced immediately.

**P10** (d) Subject to subdivision (c), the judgment for possession of the premises may be enforced as provided in Division 3 (commencing with Section 712.010) of Title 9 of Part 2.

**P11** (e) Personal property remaining on the premises which the landlord reasonably believes to have been lost shall be disposed of pursuant to Article 1 (commencing with Section 2080) of Chapter 4 of Title 6 of Part 4 of Division 3 of the Civil Code.

**P12** The landlord is not liable to the owner of any property which is disposed of in this manner.

**P13** If the appropriate police or sheriff’s department refuses to accept that property, it shall be deemed not to have been lost for the purposes of this subdivision.

**P14** (f) The landlord shall give notice pursuant to Section 1983 of the Civil Code
to any person (other than the tenant) reasonably believed by the landlord to be the owner of personal property remaining on the premises unless the procedure for surrender of property under Section 1965 of the Civil Code has been initiated or completed.

**P15** (g) The landlord shall store the personal property in a place of safekeeping until it is either released pursuant to subdivision (h) or disposed of pursuant to subdivision (i).

**P16** (h) The landlord shall release the personal property pursuant to Section 1965 of the Civil Code or shall release it to the tenant or, at the landlord’s option, to a person reasonably believed by the landlord to be its owner if the tenant or other person pays the costs of storage as provided in Section 1990 of the Civil Code and claims the property not later than the date specified in the writ of possession before which the tenant must make his or her claim
or the date specified in the notice before which a person other than the tenant must make his or her claim.

**P17** (i) Personal property not released pursuant to subdivision (h) shall be disposed of pursuant to Section 1988 of the Civil Code.

**P18** (j) Where the landlord releases personal property to the tenant pursuant to subdivision (h), the landlord is not liable with respect to that property to any person.

**P19** (k) Where the landlord releases personal property pursuant to subdivision (h) to a person (other than the tenant) reasonably believed by the landlord to be its owner, the landlord is not liable with respect to that property to:

**P20** (1) The tenant or to any person to whom notice was given pursuant to subdivision (f); or

**P21** (2) Any other person, unless that person proves that, prior to releasing the property, the landlord believed or reasonably should have believed that the person had an interest in the property and also that the landlord knew or should have known upon reasonable investigation the address of that person.
( l ) Where personal property is disposed of pursuant to Section 1988 of the Civil Code, the landlord is not liable with respect to that property to:

**P22** (1) The tenant or to any person to whom notice was given pursuant to subdivision (f); or

**P23** (2) Any other person, unless that person proves that, prior to disposing of the property pursuant to Section 1988 of the Civil Code, the landlord believed or reasonably should have believed that the person had an interest
in the property and also that the landlord knew or should have known upon reasonable investigation the address of that person.

**P24** (m) For the purposes of subdivisions (e), (f), (h), (k), and ( l ), the terms “owner,” “premises,” and “reasonable belief” have the same meaning as provided in Section 1980 of the Civil Code.
-/

/-!
## Choices made where the text is open

- Should forfeiture (P01) be declared when the petroleum bar in P02 stops possession being restored? Modelled as depending only on findings for plaintiff, proceeding kind and the election.
- "Up to $600" statutory damages: only the maximum is computed; the trier of fact decides the amount and whether actual, statutory or both (P06).
- "Term of more than one year" modelled as more than 12 months.
- The mandatory writ delay is modelled only when findings are for the plaintiff; the text of (c) does not say so expressly.
- Header has no facts for the court's discretionary delay, for the P03 rent-into-court order, or for P11-P23 (personal property); those are not modelled.
- Does "any other party interested" etc. in P07 matter? Not modelled (no fields).
- Whether forfeiture is declared in a petroleum distributor action where possession is not restored for lack of good cause (P01 vs P02).
- Whether P02 ("possession shall not be restored") means judgment for possession is not entered, or only that it is not enforced.
-/

/-!
## Points a checker marked as unclear or missing

- In a petroleum distributor v. gasoline dealer case without good cause, forfeitureDeclared can still be true even though possession is not restored (P01 vs P02). The text does not settle whether forfeiture survives the possession bar.
- P02 says possession 'shall not be restored'. The code turns this into 'no judgment for possession entered', which is a fair way to model it.
- The lease term is in whole months, so a term of 'more than one year' such as 12 months plus some days (P07) cannot be expressed.
- A proceeding cannot be both a covenant breach and a rent default at the same time. This does not change forfeiture, but it limits mandatoryWritDelayDays to the rentDefault kind.
- Only the mandatory 5-day writ delay is computed. The court's discretionary delay (P07 'may'), the petroleum rent-into-court order (P03), and the property-disposal provisions (P11-P23) are not modeled.
-/

namespace CaliforniaLaw.CCP.S1174

/-- P01: type of unlawful detainer proceeding. -/
inductive ProceedingKind where
  /-- After neglect or failure to perform lease conditions or covenants. -/
  | breachOfCovenant
  /-- After default in the payment of rent. -/
  | rentDefault
  /-- Any other. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one unlawful detainer trial (CCP 1174). -/
structure Case where
  /-- P01: verdict or findings are for the plaintiff and against the defendant. -/
  findingsForPlaintiff : Bool := false
  /-- P01: kind of proceeding. -/
  proceeding : ProceedingKind := ProceedingKind.other
  /-- P01: the Sec. 1161 notice stated the landlord's election to declare forfeiture. -/
  noticeElectedForfeiture : Bool := false
  /-- P02: the action is brought by a petroleum distributor against a gasoline dealer. -/
  petroleumDistributorAgainstDealer : Bool := false
  /-- P02: Sec. 1166a applies (exception to the good cause requirement). -/
  section1166aApplies : Bool := false
  /-- P02: the court determined the distributor had good cause under B&P 20999.1. -/
  courtFoundGoodCause : Bool := false
  /-- P05: defendant found guilty of forcible entry, or forcible or unlawful detainer. -/
  defendantFoundGuilty : Bool := false
  /-- P05: malice is shown. -/
  maliceShown : Bool := false
  /-- P07: the lease or agreement has expired by its terms. -/
  leaseExpired : Bool := false
  /-- P07: the lease is in writing. -/
  leaseInWriting : Bool := false
  /-- P07: lease term in months. -/
  leaseTermMonths : Nat := 0
  /-- P07: the lease contains a forfeiture clause. -/
  leaseHasForfeitureClause : Bool := false
  deriving DecidableEq, Repr

/-- "(a) ... judgment shall be entered for the possession of the premises" when findings favour the
plaintiff. "Except as provided in Section 1166a, ... possession shall not be restored to the petroleum
distributor unless the court ... determines that the petroleum distributor had good cause". -/
def possessionJudgmentEntered (c : Case) : Bool :=
  c.findingsForPlaintiff &&
    !(c.petroleumDistributorAgainstDealer && !c.section1166aApplies && !c.courtFoundGoodCause)

/-- "if the proceedings be for an unlawful detainer after neglect, or failure to perform the conditions
or covenants ..., or after default in the payment of rent, the judgment shall also declare the forfeiture
... if the notice required by Section 1161 states the election of the landlord to declare the forfeiture".
Based on findings for plaintiff only (not on the petroleum bar); see questions. -/
def forfeitureDeclared (c : Case) : Bool :=
  c.findingsForPlaintiff && c.noticeElectedForfeiture &&
    (match c.proceeding with
     | ProceedingKind.breachOfCovenant => true
     | ProceedingKind.rentDefault => true
     | ProceedingKind.other => false)

/-- "If the defendant is found guilty ... and malice is shown, the plaintiff may be awarded statutory
damages of up to six hundred dollars ($600), in addition to actual damages". -/
def maxStatutoryDamagesCents (c : Case) : Nat :=
  if c.defendantFoundGuilty && c.maliceShown then 60000 else 0

/-- "(c) When the proceeding is for an unlawful detainer after default in the payment of rent, and the
lease ... has not by its terms expired, and the notice ... has not stated the election ... to declare the
forfeiture, the court may, and, if the lease ... is in writing, is for a term of more than one year, and
does not contain a forfeiture clause, shall order that a writ shall not be issued ... until the expiration
of five days". Only the mandatory case is computed. -/
def mandatoryWritDelayDays (c : Case) : Nat :=
  let rentDefault := match c.proceeding with
    | ProceedingKind.rentDefault => true
    | _ => false
  if c.findingsForPlaintiff && rentDefault && !c.leaseExpired && !c.noticeElectedForfeiture
      && c.leaseInWriting && decide (c.leaseTermMonths > 12) && !c.leaseHasForfeitureClause
  then 5 else 0

def rentCase : Case :=
  { findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault,
    leaseInWriting := true, leaseTermMonths := 24 }

#guard possessionJudgmentEntered { findingsForPlaintiff := true } = true
#guard possessionJudgmentEntered {} = false
#guard possessionJudgmentEntered { findingsForPlaintiff := true, petroleumDistributorAgainstDealer := true } = false
#guard possessionJudgmentEntered { findingsForPlaintiff := true, petroleumDistributorAgainstDealer := true, courtFoundGoodCause := true } = true
#guard possessionJudgmentEntered { findingsForPlaintiff := true, petroleumDistributorAgainstDealer := true, section1166aApplies := true } = true
#guard forfeitureDeclared { findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, noticeElectedForfeiture := true } = true
#guard forfeitureDeclared { findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault } = false
#guard forfeitureDeclared { findingsForPlaintiff := true, proceeding := ProceedingKind.other, noticeElectedForfeiture := true } = false
#guard maxStatutoryDamagesCents { defendantFoundGuilty := true, maliceShown := true } = 60000
#guard maxStatutoryDamagesCents { defendantFoundGuilty := true } = 0
#guard mandatoryWritDelayDays rentCase = 5
#guard mandatoryWritDelayDays { rentCase with leaseTermMonths := 12 } = 0
#guard mandatoryWritDelayDays { rentCase with leaseTermMonths := 13 } = 5
#guard mandatoryWritDelayDays { rentCase with leaseHasForfeitureClause := true } = 0
#guard mandatoryWritDelayDays { rentCase with noticeElectedForfeiture := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- findings for plaintiff: possession (P01): judgment shall be entered for possession
#guard (possessionJudgmentEntered {findingsForPlaintiff := true} == true)

-- findings for defendant (P01): no findings for plaintiff
#guard (possessionJudgmentEntered {findingsForPlaintiff := false} == false)

-- petroleum distributor, no good cause, no 1166a (P02): possession not restored without good cause finding
#guard (possessionJudgmentEntered {findingsForPlaintiff := true, petroleumDistributorAgainstDealer := true} == false)

-- petroleum distributor with good cause (P02): good cause found
#guard (possessionJudgmentEntered {findingsForPlaintiff := true, petroleumDistributorAgainstDealer := true, courtFoundGoodCause := true} == true)

-- petroleum distributor, 1166a applies (P02): except as provided in Section 1166a
#guard (possessionJudgmentEntered {findingsForPlaintiff := true, petroleumDistributorAgainstDealer := true, section1166aApplies := true} == true)

-- rent default with forfeiture election (P01): notice states election, judgment declares forfeiture
#guard (forfeitureDeclared {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, noticeElectedForfeiture := true} == true)

-- breach of covenant with election (P01): neglect/failure to perform covenants with election
#guard (forfeitureDeclared {findingsForPlaintiff := true, proceeding := ProceedingKind.breachOfCovenant, noticeElectedForfeiture := true} == true)

-- rent default without election (P01): lease shall not be forfeited if notice does not state election
#guard (forfeitureDeclared {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, noticeElectedForfeiture := false} == false)

-- other proceeding with election (P01): forfeiture only for covenant breach or rent default
#guard (forfeitureDeclared {findingsForPlaintiff := true, proceeding := ProceedingKind.other, noticeElectedForfeiture := true} == false)

-- findings for defendant, no forfeiture (P01): no judgment for plaintiff
#guard (forfeitureDeclared {findingsForPlaintiff := false, proceeding := ProceedingKind.rentDefault, noticeElectedForfeiture := true} == false)

-- guilty with malice (P05): up to $600
#guard (maxStatutoryDamagesCents {findingsForPlaintiff := true, defendantFoundGuilty := true, maliceShown := true} == 60000)

-- guilty without malice (P05): malice required
#guard (maxStatutoryDamagesCents {findingsForPlaintiff := true, defendantFoundGuilty := true, maliceShown := false} == 0)

-- malice but not guilty (P05): must be found guilty
#guard (maxStatutoryDamagesCents {findingsForPlaintiff := false, defendantFoundGuilty := false, maliceShown := true} == 0)

-- mandatory delay: 13-month written lease (P07): rent default, unexpired, no election, written, over one year, no forfeiture clause
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 13} == 5)

-- lease term exactly 12 months (P07): not more than one year
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 12} == 0)

-- lease term 11 months (P07): not more than one year
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 11} == 0)

-- lease term 24 months (P07): more than one year
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 24} == 5)

-- lease has forfeiture clause (P07): mandatory only if no forfeiture clause
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 24, leaseHasForfeitureClause := true} == 0)

-- lease not in writing (P07): mandatory only if in writing
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := false, leaseTermMonths := 24} == 0)

-- lease expired (P07): lease must not have expired by its terms
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 24, leaseExpired := true} == 0)

-- notice elected forfeiture (P07): notice must not have stated the election
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.rentDefault, leaseInWriting := true, leaseTermMonths := 24, noticeElectedForfeiture := true} == 0)

-- breach of covenant, not rent default (P07): subdivision (c) only for default in payment of rent
#guard (mandatoryWritDelayDays {findingsForPlaintiff := true, proceeding := ProceedingKind.breachOfCovenant, leaseInWriting := true, leaseTermMonths := 24} == 0)

end CaliforniaLaw.CCP.S1174

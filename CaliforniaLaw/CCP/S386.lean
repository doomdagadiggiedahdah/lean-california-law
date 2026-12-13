/-!
# Code of Civil Procedure § 386

Status: **passed**

## The law

Stats. 1975, Ch. 670. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) A defendant, against whom an action is pending upon a contract, or for specific personal property, may, at any time before answer, upon affidavit that a person not a party to the action makes against him, and without any collusion with him, a demand upon such contract, or for such property, upon notice to such person and the adverse party, apply to the court for an order to substitute such person in his place, and discharge him from liability to either party, on his depositing in court the amount claimed on the contract, or delivering the property or its value to such person as the court may direct; and the court may, in its discretion, make the order;
or such defendant may file a verified cross-complaint in interpleader, admitting that he has no interest in such amount or such property claimed, or in a portion of such amount or such property and alleging that all or such portion of the amount or property is demanded by parties to such action or cross-action and apply to the court upon notice to such parties for an order to deliver such property or portion thereof or its value to such person as the court shall direct.

**P02** And whenever conflicting claims are or may be made upon a person for or relating to personal property, or the performance of an obligation, or any portion thereof, such person may bring an action against the conflicting claimants to compel them to interplead and litigate their several claims.

**P03** The order of substitution may be made and the action of interpleader may be maintained, and the applicant or interpleading party be discharged from liability to all or any of the conflicting claimants, although their titles or claims have not a common
origin, or are not identical but are adverse to and independent of one another.

**P04** (b) Any person, firm, corporation, association or other entity against whom double or multiple claims are made, or may be made, by two or more persons which are such that they may give rise to double or multiple liability, may bring an action against the claimants to compel them to interplead and litigate their several claims.

**P05** When the person, firm, corporation, association or other entity against whom such claims are made, or may be made, is a defendant in an action brought upon one or more of such claims, it may either file a verified cross-complaint in interpleader, admitting that it has no interest in the money or property claimed, or in only a portion thereof, and alleging that all or such portion is demanded by parties to such action, and apply to the court upon notice to such parties for an order to deliver such
money or property or such portion thereof to such person as the court shall direct; or may bring a separate action against the claimants to compel them to interplead and litigate their several claims.

**P06** The action of interpleader may be maintained although the claims have not a common origin, are not identical but are adverse to and independent of one another, or the claims are unliquidated and no liability on the part of the party bringing the action or filing the cross-complaint has arisen.

**P07** The applicant or interpleading party may deny liability in whole or in part to any or all of the claimants.

**P08** The applicant or interpleading party may join as a defendant in such action any other party against whom claims are made by one or more of the claimants or such other party may interplead by cross-complaint; provided, however, that such claims arise out of the same transaction or occurrence.

**P09** (c) Any amount which a plaintiff or cross-complainant admits
to be payable may be deposited by him with the clerk of the court at the time of the filing of the complaint or cross-complaint in interpleader without first obtaining an order of the court therefor.

**P10** Any interest on amounts deposited and any right to damages for detention of property so delivered, or its value, shall cease to accrue after the date of such deposit or delivery.

**P11** (d) A defendant named in a complaint to compel conflicting claimants to interplead and litigate their claims, or a defendant named in a cross-complaint in interpleader, may, in lieu of or in addition to any other pleading, file an answer to the complaint or cross-complaint which shall be served upon all other parties to the action and which shall contain allegations of fact as to his ownership of or other interest in the amount or property and any affirmative defenses and the relief requested.

**P12** The allegations in such answer shall be deemed denied by all other parties to
the action, unless otherwise admitted in the pleadings.

**P13** (e) Except in cases where by the law a right to a jury trial is now given, conflicting claims to funds or property or the value thereof so deposited or delivered shall be deemed issues triable by the court, and such issues may be first tried.

**P14** In the event the amount deposited shall be less than the amount claimed to be due by one or more of the conflicting claimants thereto, or in the event the property or the value thereof delivered is less than all of the property or the value thereof claimed by one or more of such conflicting claimants, any issues of fact involved in determining whether there is a deficiency in such deposit or delivery shall be tried by the court or a jury as provided in Title 8 (commencing with Section 577) of Part 2 of this code.

**P15** (f) After any such complaint or cross-complaint in interpleader has been
filed, the court in which it is filed may enter its order restraining all parties to the action from instituting or further prosecuting any other proceeding in any court in this state affecting the rights and obligations as between the parties to the interpleader until further order of the court.
-/

/-!
## Choices made where the text is open

- P02 (property or obligation claims) and P04 (double or multiple liability claims) read as two separate grounds joined by "or", so canBringInterpleader needs two or more claimants plus either concernsPropertyOrObligation or mayCauseMultipleLiability. The header comment suggests both may be needed. Which is right? Because concernsPropertyOrObligation defaults to true, the multiple-liability fact then rarely matters.
- P01 says "claimed on the contract" is deposited; I did not model whether the deposit equals the full amount claimed, only the fact depositedOrDelivered.
- The header has no fact for whether the non-party claimant is in fact "not a party to the action", or whether the cross-complaint route (P01 second half, P05) has been used. canApplyForSubstitution covers only the first route.
- Whether depositing/delivering (P01 "on his depositing in court") is a condition to applying for substitution or only to the order and discharge; a case with every condition but the deposit is left out.
- Whether P02 lets a person with conflicting claims over personal property or an obligation bring interpleader even when the claims may not cause double or multiple liability (P02 does not mention multiple liability; P04 does).
-/

/-!
## Points a checker marked as unclear or missing

- P01 says the defendant may 'apply ... for an order to substitute ... and discharge him ... on his depositing in court the amount claimed'. The words 'on his depositing' can be read as a condition of the order/discharge rather than of making the application. canApplyForSubstitution requires depositedOrDelivered before the defendant is even eligible to apply. That is a fair reading if 'eligible' means eligible to get the order.
- concernsPropertyOrObligation is documented as covering 'money or property (P05)'. P02 is limited to personal property or performance of an obligation. If the flag is set for claims that do not cause multiple liability and involve real property, canBringInterpleader returns true under P02, although P02 does not literally reach real property. This depends on how the flag is filled in.
- The P01 cross-complaint route, the deposit rules (P09-P10), answers (P11-P12), how issues are tried (P13-P14) and restraining orders (P15) are not modelled. Nothing in the code contradicts them.
-/

namespace CaliforniaLaw.CCP.S386

/-- Facts about a person facing claims, and any pending action (Code of Civil Procedure 386). -/
structure Case where
  /-- Number of distinct persons making or who may make conflicting claims on the applicant for the same personal property, obligation, money or property (P02, P04). -/
  claimantCount : Nat := 0
  /-- True if the claims are such that they may give rise to double or multiple liability (P04). -/
  mayCauseMultipleLiability : Bool := false
  /-- True if the claims relate to personal property or performance of an obligation (P02), or to money or property (P05). -/
  concernsPropertyOrObligation : Bool := true
  /-- True if the person is a defendant in a pending action brought on a contract or for specific personal property (P01). -/
  defendantInPendingContractOrPropertyAction : Bool := false
  /-- True if the defendant has not yet filed an answer (P01: application is "at any time before answer"). -/
  beforeAnswer : Bool := true
  /-- True if an affidavit is filed that a non-party makes a demand on the contract or property (P01). -/
  affidavitOfNonPartyDemand : Bool := false
  /-- True if the non-party's demand is made without collusion with the defendant (P01). -/
  noCollusion : Bool := true
  /-- True if notice was given to the non-party and to the adverse party (P01). -/
  noticeGiven : Bool := false
  /-- True if the defendant deposits in court the amount claimed, or delivers the property or its value as the court directs (P01). -/
  depositedOrDelivered : Bool := false
  deriving DecidableEq, Repr

/-- Whether the defendant meets every stated condition to apply to the court to substitute the non-party claimant and be discharged (P01, first method). True only means eligible to apply; the court decides in its discretion. Does not cover cross-complaints in interpleader. -/
/- "A defendant, against whom an action is pending upon a contract, or for specific personal
   property, may, at any time before answer, upon affidavit that a person not a party to the
   action makes against him, and without any collusion with him, a demand upon such contract, or
   for such property, upon notice to such person and the adverse party, apply to the court for an
   order to substitute such person in his place ... on his depositing in court the amount claimed
   on the contract, or delivering the property or its value ..." -/
def canApplyForSubstitution (c : Case) : Bool :=
  c.defendantInPendingContractOrPropertyAction && c.beforeAnswer && c.affidavitOfNonPartyDemand
    && c.noCollusion && c.noticeGiven && c.depositedOrDelivered

/-- Whether the person may bring an action (or cross-complaint) to compel the claimants to interplead (P02, P04, P05, P06): two or more claimants with conflicting claims that may give rise to multiple liability. Common origin, identical claims, and liquidated claims are not required. Does not cover the court's later orders, deposits or the merits. -/
/- P02: "whenever conflicting claims are or may be made upon a person for or relating to personal
   property, or the performance of an obligation, or any portion thereof, such person may bring
   an action against the conflicting claimants to compel them to interplead".
   P04: "Any person ... against whom double or multiple claims are made, or may be made, by two or
   more persons which are such that they may give rise to double or multiple liability, may bring
   an action against the claimants to compel them to interplead".
   P03/P06: "although their titles or claims have not a common origin, or are not identical but
   are adverse to and independent of one another ... or the claims are unliquidated".
   Reading chosen: P02 and P04 are separate, alternative grounds (listed in the open points above). -/
def canBringInterpleader (c : Case) : Bool :=
  decide (c.claimantCount ≥ 2) && (c.concernsPropertyOrObligation || c.mayCauseMultipleLiability)

#guard canApplyForSubstitution { defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noticeGiven := true, depositedOrDelivered := true } == true
#guard canApplyForSubstitution { defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noticeGiven := true, depositedOrDelivered := true, beforeAnswer := false } == false
#guard canApplyForSubstitution { defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noticeGiven := true, depositedOrDelivered := true, noCollusion := false } == false
#guard canApplyForSubstitution { defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noticeGiven := true } == false
#guard canApplyForSubstitution {} == false
#guard canBringInterpleader { claimantCount := 2 } == true
#guard canBringInterpleader { claimantCount := 1 } == false
#guard canBringInterpleader { claimantCount := 0 } == false
#guard canBringInterpleader { claimantCount := 2, concernsPropertyOrObligation := false, mayCauseMultipleLiability := true } == true
#guard canBringInterpleader { claimantCount := 3, concernsPropertyOrObligation := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- substitution all conditions met (P01): defendant in contract action, before answer, affidavit of non-collusive non-party demand, notice, deposit
#guard (canApplyForSubstitution {defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noticeGiven := true, depositedOrDelivered := true} == true)

-- substitution not a defendant (P01): only a defendant in a pending contract or property action may apply
#guard (canApplyForSubstitution {defendantInPendingContractOrPropertyAction := false, affidavitOfNonPartyDemand := true, noticeGiven := true, depositedOrDelivered := true} == false)

-- substitution after answer (P01): application must be at any time before answer
#guard (canApplyForSubstitution {defendantInPendingContractOrPropertyAction := true, beforeAnswer := false, affidavitOfNonPartyDemand := true, noticeGiven := true, depositedOrDelivered := true} == false)

-- substitution no affidavit (P01): application is upon affidavit
#guard (canApplyForSubstitution {defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := false, noticeGiven := true, depositedOrDelivered := true} == false)

-- substitution with collusion (P01): demand must be without any collusion
#guard (canApplyForSubstitution {defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noCollusion := false, noticeGiven := true, depositedOrDelivered := true} == false)

-- substitution no notice (P01): upon notice to such person and the adverse party
#guard (canApplyForSubstitution {defendantInPendingContractOrPropertyAction := true, affidavitOfNonPartyDemand := true, noticeGiven := false, depositedOrDelivered := true} == false)

-- interpleader two claimants multiple liability (P04): two or more persons, claims may give rise to multiple liability
#guard (canBringInterpleader {claimantCount := 2, mayCauseMultipleLiability := true} == true)

-- interpleader three claimants (P04): more than two claimants also qualifies
#guard (canBringInterpleader {claimantCount := 3, mayCauseMultipleLiability := true} == true)

-- interpleader one claimant (P02 P04): needs two or more claimants / conflicting claimants
#guard (canBringInterpleader {claimantCount := 1, mayCauseMultipleLiability := true} == false)

-- interpleader zero claimants (P02 P04): no claimants
#guard (canBringInterpleader {claimantCount := 0, mayCauseMultipleLiability := true} == false)

-- interpleader no multiple liability and not property (P02 P04): neither P02 subject matter nor P04 multiple liability
#guard (canBringInterpleader {claimantCount := 2, mayCauseMultipleLiability := false, concernsPropertyOrObligation := false} == false)

-- interpleader multiple liability, not property (P04): P04 does not restrict the subject matter of the claims
#guard (canBringInterpleader {claimantCount := 2, mayCauseMultipleLiability := true, concernsPropertyOrObligation := false} == true)

-- interpleader as defendant in pending action (P04 P05): a defendant may cross-complain or bring a separate action; no before-answer limit
#guard (canBringInterpleader {claimantCount := 2, mayCauseMultipleLiability := true, defendantInPendingContractOrPropertyAction := true, beforeAnswer := false} == true)

end CaliforniaLaw.CCP.S386

/-!
# Code of Civil Procedure § 488.465

Status: **passed**

## The law

Stats. 1984, Ch. 538, Sec. 6.3. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) Except as provided in subdivision (b), a deposit account or safe-deposit box standing in the name of a person other than the defendant, either alone or together with other third persons, is not subject to levy under Section 488.455 or 488.460 unless the levy is authorized by court order.

**P02** The levying officer shall serve a copy of the court order on the third person at the time the copy of the writ of attachment and the notice of attachment are served on the third person.

**P03** (b) A court order is not required as a prerequisite to levy on a deposit account or
safe-deposit box standing in the name of any of the following:

**P04** (1) The defendant, whether alone or together with third persons.

**P05** (2) The defendant’s spouse, whether alone or together with other third persons.

**P06** An affidavit showing that the person in whose name the account stands is the defendant’s spouse shall be delivered to the financial institution at the time of levy.

**P07** (3) A fictitious business name if an unexpired fictitious business name statement filed pursuant to Chapter 5 (commencing with Section 17900) of Part 3 of Division 7 of the Business and Professions Code lists as the persons doing business under the fictitious business name either (A) the defendant or (B) the defendant’s spouse or (C) the defendant and the defendant’s spouse, but does not list any other person.

**P08** A copy of a fictitious business name
statement, certified as provided in Section 17926 of the Business and Professions Code, that satisfies these requirements shall be delivered to the financial institution at the time of levy and, if a person other than the defendant is listed in the statement, an affidavit showing that the other person is the defendant’s spouse shall also be delivered to the financial institution at the time of levy.

**P09** (c) In any case where a deposit account in the name of a person other than the defendant, whether alone or together with the defendant, is levied upon, the financial institution shall not pay to the levying officer the amount levied upon until being notified to do so by the levying officer.

**P10** The levying officer may not require the financial institution to pay the amount levied upon until the expiration of 15 days after service of notice of attachment on the third person.
-/

/-!
## Choices made where the text is open

- Is delivery of the certified fictitious name statement (and spouse affidavit) a condition of the exemption, or only a duty when levying? The rule treats it as a condition, so missing delivery means a court order is required.
- For a fictitious business name listing only the defendant, is the account "in the name of a person other than the defendant" for the P09-P10 payment wait? The rule says no; it looks at the listed persons.
- Does "until the expiration of 15 days" mean payment may be required on day 15 or only on day 16? The rule allows it once 15 whole days have passed.
- P09 says the institution may not pay until notified by the levying officer; there is no fact for that notice, so it is not modelled.
- Spouse among holders together with other third persons: (b)(2) says no order is needed, provided the affidavit is delivered. The rule follows that.
- Fictitious-name account where the certified copy (P08) was not delivered: whether delivery is a condition of the exemption or a separate duty is not stated.
- Fictitious-name account listing the spouse where the spouse affidavit (P08) was not delivered: same question.
- Whether an account in a fictitious business name counts as "in the name of a person other than the defendant" for the 15-day rule in P09-P10.
- Account with an empty holder list.
-/

/-!
## Points a checker marked as unclear or missing

- P06/P08 - delivery of the spouse affidavit and certified FBN copy is treated as a condition of the no-court-order exemption rather than a separate procedural duty; a fair reading.
- P10 - 'expiration of 15 days after service' read as allowing payment from day 15; fair.
- P09-P10 - subdivision (c) applies only to deposit accounts, not safe-deposit boxes; the Case has no field distinguishing them, so mayRequirePayment applies the 15-day wait to boxes too.
- P02, P09 - service of the court order on the third person and the institution's duty not to pay until notified are not modeled.
-/

namespace CaliforniaLaw.CCP.S488_465

/-- A person in whose name the account or box stands. -/
inductive Holder where
  /-- The defendant. -/
  | defendant
  /-- The defendant's spouse. -/
  | defendantSpouse
  /-- Any other third person. -/
  | otherThird
  deriving DecidableEq, Repr

/-- A fictitious business name statement (P07-P08). -/
structure FictitiousName where
  /-- P07: the statement is unexpired and filed under B&P Code ch. 5 of Part 3 of Div. 7. -/
  unexpired : Bool := false
  /-- P07: persons listed as doing business under the name. -/
  listedPersons : List Holder := []
  /-- P08: a copy certified under B&P 17926 was delivered to the financial institution at levy. -/
  certifiedCopyDelivered : Bool := false
  /-- P08: if a person other than the defendant is listed, an affidavit showing that person is the defendant's spouse was delivered at levy. -/
  spouseAffidavitDelivered : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a levy on a deposit account or safe-deposit box (CCP 488.465). -/
structure Case where
  /-- P01, P04-P05: persons in whose name the account/box stands (alone or together). Ignored if fictitiousName is some. -/
  holders : List Holder := []
  /-- P07: if the account stands in a fictitious business name, its statement; otherwise none. -/
  fictitiousName : Option FictitiousName := none
  /-- P06: an affidavit showing the holder is the defendant's spouse was delivered to the institution at levy. -/
  spouseAffidavitDelivered : Bool := false
  /-- P01: the levy is authorized by court order. -/
  courtOrderObtained : Bool := false
  /-- P10: whole days since notice of attachment was served on the third person. -/
  daysSinceNoticeServedOnThirdPerson : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: a fictitious business name statement meets (b)(3), so no court order is needed. -/
/- (b)(3) "A fictitious business name if an unexpired fictitious business name statement ... lists as the persons
   doing business under the fictitious business name either (A) the defendant or (B) the defendant's spouse or
   (C) the defendant and the defendant's spouse, but does not list any other person."
   P08 "A copy of a fictitious business name statement, certified ... shall be delivered ... at the time of levy
   and, if a person other than the defendant is listed in the statement, an affidavit showing that the other
   person is the defendant's spouse shall also be delivered".
   Reading: the statement must be unexpired, list at least one person, list only the defendant and/or spouse;
   the certified copy must be delivered, and the spouse affidavit too if the spouse is listed.
   Delivery is treated as a condition of the exemption (same as the header does for the spouse affidavit). -/
def fictitiousNameExempt (f : FictitiousName) : Bool :=
  f.unexpired && !f.listedPersons.isEmpty
    && f.listedPersons.all (fun h => h == Holder.defendant || h == Holder.defendantSpouse)
    && f.certifiedCopyDelivered
    && (!(f.listedPersons.any (fun h => h == Holder.defendantSpouse)) || f.spouseAffidavitDelivered)

/-- Whether a court order is required as a prerequisite to the levy (P01, P03-P08): true when the account/box stands in the name of a person other than the defendant with no defendant or qualifying spouse/fictitious-name exemption satisfied. The spouse exemption is treated as met only if the affidavit was delivered. Does not cover whether an order was obtained. -/
/- (a) "Except as provided in subdivision (b), a deposit account or safe-deposit box standing in the name of a
   person other than the defendant, either alone or together with other third persons, is not subject to levy ...
   unless the levy is authorized by court order."
   (b) "A court order is not required ... (1) The defendant, whether alone or together with third persons.
   (2) The defendant's spouse, whether alone or together with other third persons. An affidavit showing that the
   person ... is the defendant's spouse shall be delivered ..."
   Reading: a defendant among the holders means no order; otherwise a spouse among the holders means no order if
   the affidavit was delivered; otherwise any other third person means an order is required. No holders: no
   person other than the defendant is named, so none required. -/
def courtOrderRequired (c : Case) : Bool :=
  match c.fictitiousName with
  | some f => !fictitiousNameExempt f
  | none =>
    if c.holders.any (fun h => h == Holder.defendant) then false
    else if c.holders.any (fun h => h == Holder.defendantSpouse) then !c.spouseAffidavitDelivered
    else c.holders.any (fun h => h == Holder.otherThird)

/-- Helper: the account stands in the name of some person other than the defendant (alone or with the defendant). -/
def namedToNonDefendant (c : Case) : Bool :=
  match c.fictitiousName with
  | some f => f.listedPersons.any (fun h => h != Holder.defendant)
  | none => c.holders.any (fun h => h != Holder.defendant)

/-- Whether the levying officer may now require the institution to pay over the amount levied (P09-P10): false while the account stands in the name of a non-defendant (alone or with the defendant) and fewer than 15 days have passed since notice was served on the third person. -/
/- (c) "In any case where a deposit account in the name of a person other than the defendant, whether alone or
   together with the defendant, is levied upon ... The levying officer may not require the financial institution
   to pay the amount levied upon until the expiration of 15 days after service of notice of attachment on the
   third person."
   Reading: 15 whole days elapsed counts as expired, so day 15 is allowed and day 14 is not. -/
def mayRequirePayment (c : Case) : Bool :=
  !namedToNonDefendant c || decide (c.daysSinceNoticeServedOnThirdPerson ≥ 15)

def spouseAcct : Case := { holders := [Holder.defendantSpouse] }

#guard courtOrderRequired { holders := [Holder.otherThird] } = true
#guard courtOrderRequired { holders := [Holder.defendant] } = false
#guard courtOrderRequired { holders := [Holder.defendant, Holder.otherThird] } = false
#guard courtOrderRequired spouseAcct = true
#guard courtOrderRequired { spouseAcct with spouseAffidavitDelivered := true } = false
#guard courtOrderRequired { holders := [Holder.defendantSpouse, Holder.otherThird], spouseAffidavitDelivered := true } = false
#guard courtOrderRequired { holders := [Holder.otherThird], spouseAffidavitDelivered := true } = true
#guard courtOrderRequired { fictitiousName := some { unexpired := true, listedPersons := [Holder.defendant], certifiedCopyDelivered := true } } = false
#guard courtOrderRequired { fictitiousName := some { unexpired := false, listedPersons := [Holder.defendant], certifiedCopyDelivered := true } } = true
#guard courtOrderRequired { fictitiousName := some { unexpired := true, listedPersons := [Holder.defendant, Holder.otherThird], certifiedCopyDelivered := true, spouseAffidavitDelivered := true } } = true
#guard courtOrderRequired { fictitiousName := some { unexpired := true, listedPersons := [Holder.defendantSpouse], certifiedCopyDelivered := true } } = true
#guard courtOrderRequired { fictitiousName := some { unexpired := true, listedPersons := [Holder.defendant, Holder.defendantSpouse], certifiedCopyDelivered := true, spouseAffidavitDelivered := true } } = false
#guard courtOrderRequired { fictitiousName := some { unexpired := true, listedPersons := [Holder.defendant] } } = true
#guard mayRequirePayment { holders := [Holder.otherThird], daysSinceNoticeServedOnThirdPerson := 14 } = false
#guard mayRequirePayment { holders := [Holder.otherThird], daysSinceNoticeServedOnThirdPerson := 15 } = true
#guard mayRequirePayment { holders := [Holder.defendant, Holder.otherThird], daysSinceNoticeServedOnThirdPerson := 0 } = false
#guard mayRequirePayment { holders := [Holder.defendant], daysSinceNoticeServedOnThirdPerson := 0 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defendant alone (P03 P04): account in defendant's name needs no order
#guard (courtOrderRequired {holders := [Holder.defendant]} == false)

-- defendant with third person (P03 P04): defendant together with third persons
#guard (courtOrderRequired {holders := [Holder.defendant, Holder.otherThird]} == false)

-- third person alone (P01): name of person other than defendant
#guard (courtOrderRequired {holders := [Holder.otherThird]} == true)

-- third person alone, order obtained (P01): requirement exists regardless of whether order was obtained
#guard (courtOrderRequired {holders := [Holder.otherThird], courtOrderObtained := true} == true)

-- spouse alone with affidavit (P05 P06): spouse exemption met with affidavit
#guard (courtOrderRequired {holders := [Holder.defendantSpouse], spouseAffidavitDelivered := true} == false)

-- spouse alone without affidavit (P05 P06): spouse exemption treated as met only with affidavit
#guard (courtOrderRequired {holders := [Holder.defendantSpouse], spouseAffidavitDelivered := false} == true)

-- spouse with other third person, affidavit (P05 P06): spouse together with other third persons
#guard (courtOrderRequired {holders := [Holder.defendantSpouse, Holder.otherThird], spouseAffidavitDelivered := true} == false)

-- fictitious name listing defendant only (P07 P08): unexpired statement lists only defendant, certified copy delivered
#guard (courtOrderRequired {fictitiousName := some {unexpired := true, listedPersons := [Holder.defendant], certifiedCopyDelivered := true}} == false)

-- fictitious name listing defendant and spouse (P07 P08): option (C), with copy and spouse affidavit
#guard (courtOrderRequired {fictitiousName := some {unexpired := true, listedPersons := [Holder.defendant, Holder.defendantSpouse], certifiedCopyDelivered := true, spouseAffidavitDelivered := true}} == false)

-- fictitious name listing spouse only (P07 P08): option (B), with copy and spouse affidavit
#guard (courtOrderRequired {fictitiousName := some {unexpired := true, listedPersons := [Holder.defendantSpouse], certifiedCopyDelivered := true, spouseAffidavitDelivered := true}} == false)

-- fictitious name statement expired (P07): exemption needs an unexpired statement
#guard (courtOrderRequired {fictitiousName := some {unexpired := false, listedPersons := [Holder.defendant], certifiedCopyDelivered := true}} == true)

-- fictitious name also lists another person (P07): must not list any other person
#guard (courtOrderRequired {fictitiousName := some {unexpired := true, listedPersons := [Holder.defendant, Holder.otherThird], certifiedCopyDelivered := true, spouseAffidavitDelivered := true}} == true)

-- defendant-only account, no waiting (P09 P10): P09-P10 apply only to accounts in name of a non-defendant
#guard (mayRequirePayment {holders := [Holder.defendant], daysSinceNoticeServedOnThirdPerson := 0} == true)

-- joint with third person, 14 days (P09 P10): 15 days not yet expired
#guard (mayRequirePayment {holders := [Holder.defendant, Holder.otherThird], daysSinceNoticeServedOnThirdPerson := 14} == false)

-- joint with third person, 15 days (P09 P10): 15 days have expired
#guard (mayRequirePayment {holders := [Holder.defendant, Holder.otherThird], daysSinceNoticeServedOnThirdPerson := 15} == true)

-- joint with third person, 16 days (P09 P10): past 15 days
#guard (mayRequirePayment {holders := [Holder.defendant, Holder.otherThird], daysSinceNoticeServedOnThirdPerson := 16} == true)

-- third person alone with order, 14 days (P01 P09 P10): non-defendant account; under 15 days
#guard (mayRequirePayment {holders := [Holder.otherThird], courtOrderObtained := true, daysSinceNoticeServedOnThirdPerson := 14} == false)

-- spouse account, 14 days (P05 P09 P10): spouse is a person other than defendant; under 15 days
#guard (mayRequirePayment {holders := [Holder.defendantSpouse], spouseAffidavitDelivered := true, daysSinceNoticeServedOnThirdPerson := 14} == false)

-- spouse account, 15 days (P05 P09 P10): 15 days expired
#guard (mayRequirePayment {holders := [Holder.defendantSpouse], spouseAffidavitDelivered := true, daysSinceNoticeServedOnThirdPerson := 15} == true)

end CaliforniaLaw.CCP.S488_465

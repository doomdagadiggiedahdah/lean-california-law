/-!
# Labor Code § 1138.1

Status: **passed**

## The law

Stats. 1999, Ch. 616, Sec. 1 (AB 1268, 1999-00 session). In force from 2000-01-01.

**P01** (a) No court of this state shall have authority to issue a temporary or permanent injunction in any case involving or growing out of a labor dispute, except after hearing the testimony of witnesses in open court, with opportunity for cross-examination, in support of the allegations of a complaint made under oath, and testimony in opposition thereto, if offered, and except after findings of fact by the court, of all of the following:

**P02** (1) That unlawful acts have been threatened and will be committed unless restrained or have been committed and will be continued unless restrained, but no injunction or temporary restraining order shall be issued on account of any threat or unlawful act excepting against the person or persons, association, or organization making the threat or committing the unlawful act or actually authorized those acts.

**P03** (2) That substantial and irreparable injury to complainant’s property will follow.

**P04** (3) That as to each item of relief granted greater injury will be inflicted upon complainant by the denial of relief than will be inflicted upon defendants by the granting of relief.

**P05** (4) That complainant has no adequate remedy at law.

**P06** (5) That the public officers charged with the duty to protect complainant’s property are unable or unwilling to furnish adequate protection.

**P07** (b) The hearing shall be held after due and personal notice thereof has been given, in the manner that the court shall direct, to all known persons against whom relief is sought, and also to the chief of those public officials of the county and city within which the unlawful acts have been threatened or committed charged with the duty to protect complainant’s property.

**P08** However, if a complainant also alleges that, unless a temporary restraining order is issued without notice, a substantial and irreparable injury to complainant’s property will be unavoidable, such a temporary restraining order may be issued upon testimony under oath, sufficient, if sustained, to justify the court in issuing a temporary injunction upon a hearing after notice.

**P09** Such a temporary restraining order shall be effective for no longer than five days and shall become void at the expiration of those five days.

**P10** No temporary restraining order shall be issued unless the judicial officer issuing the temporary restraining order first hears oral argument from the opposing party or opposing party’s attorney, except in the instances specified in subparagraphs (B) and (C) of paragraph (2) of subdivision (c) of Section 527 of the Code of Civil Procedure.

**P11** No temporary restraining order or temporary injunction shall be issued except on the condition that the complainant first files an undertaking with adequate security in an amount to be fixed by the court sufficient to recompense those enjoined for any loss, expense, or damage caused by the improvident or erroneous issuance of the order or injunction, including all reasonable costs, together with a reasonable attorney’s fee, and expense of defense against the order or against the granting of any injunctive relief sought in the same proceeding and subsequently denied by the court.

**P12** (c) The undertaking shall be an agreement entered into by the complainant and the surety upon which a decree may be rendered in the same suit or proceeding against the complainant and surety, upon a hearing to assess damages of which hearing the complainant and surety shall have reasonable notice, the complainant and surety submitting themselves to the jurisdiction of the court for that purpose.

**P13** Nothing contained in this section shall deprive any party having a claim or cause of action under or upon such undertaking from electing to pursue his or her ordinary remedy by suit at law or in equity.
-/

/-!
## Choices made where the text is open

- Must the five court findings (P01 items 1-5) and the actor-only limit be made before a temporary restraining order is issued without notice? P08 says the TRO may issue "upon testimony under oath" instead of a noticed hearing but does not say the findings are dropped. I required them (the header says only notice and full hearing are replaced).
- If the case is not a labor dispute, this section does not limit the court, so I return true (the order may issue as far as this section is concerned).
- P10 oral argument is required for every TRO, including one issued after a noticed hearing, unless the CCP 527 exception applies.
- P11 undertaking is required for temporary injunctions and TROs, not permanent injunctions (the text names only the temporary orders).
- A TRO issued without notice is allowed in my model only when both the P08 allegation and sufficient sworn testimony are present; I did not model the court's own assessment that the testimony would justify a temporary injunction beyond that single fact.
- P01 "unlawful acts have been threatened and will be committed unless restrained or have been committed and will be continued unless restrained" is one finding fact (foundUnlawfulActs).
- Case not involving a labor dispute: the section imposes no limits, but whether the order "may issue" under this function is not stated.
- A TRO sought with notice: whether it needs the full P01 hearing and findings or only P10-P11 conditions.
-/

/-!
## Points a checker marked as unclear or missing

- P01's hearing and findings requirement names only temporary and permanent injunctions. The section does not say what a TRO needs outside the P08 route. The code requires the full hearing for a TRO with notice, which is one possible reading, but see the counterexample.
- the code treats a case that is not a labor dispute as 'may issue' (true). The section simply does not apply there, so that is a fair default.
- P01/P07/P08 - the section does not separately say what a temporary restraining order issued with notice requires. The code makes such a TRO meet either the full hearing-and-findings conditions or the P08 without-notice conditions. That is a fair reading.
- P02 - the code applies the limit to actors and authorizers on both paths, including the P08 TRO without notice. That is consistent with 'no injunction or temporary restraining order'.
- P01 - hearingWithTestimonyHeld combines open-court testimony, the opportunity for cross-examination, a complaint under oath and opposing testimony if offered. P04's 'each item of relief' is a single Bool, so the code cannot tell when only some items of relief qualify.
- P11-P13 - the code checks only whether an undertaking was filed. Its adequacy, the surety agreement, the damages hearing and the alternative remedy are not modelled.
-/

namespace CaliforniaLaw.LAB.S1138_1

/-- Kind of order sought (LAB 1138.1). -/
inductive OrderKind where
  /-- P01: permanent injunction. -/
  | permanentInjunction
  /-- P01: temporary injunction. -/
  | temporaryInjunction
  /-- P08: temporary restraining order. -/
  | temporaryRestrainingOrder
  deriving DecidableEq, Repr

/-- Facts about a request for an injunction or order in a case involving or growing out of a labor dispute. -/
structure Case where
  /-- The kind of order sought. -/
  kind : OrderKind := OrderKind.temporaryInjunction
  /-- P01: true if the case involves or grows out of a labor dispute. -/
  laborDispute : Bool := true
  /-- P01: true if the court heard witness testimony in open court with opportunity for cross-examination in support of a complaint made under oath, and testimony in opposition if offered. -/
  hearingWithTestimonyHeld : Bool := false
  /-- P01(1): true if the court found unlawful acts threatened or committed that will continue unless restrained. -/
  foundUnlawfulActs : Bool := false
  /-- P02: true if relief is only against the persons or organizations who made the threat, committed the acts, or actually authorized them. -/
  reliefOnlyAgainstActors : Bool := false
  /-- P03: true if the court found substantial and irreparable injury to complainant's property will follow. -/
  foundIrreparableInjury : Bool := false
  /-- P04: true if the court found, for each item of relief, greater injury to complainant from denial than to defendants from grant. -/
  foundBalanceOfHardship : Bool := false
  /-- P05: true if the court found complainant has no adequate remedy at law. -/
  foundNoAdequateRemedy : Bool := false
  /-- P06: true if the court found public officers are unable or unwilling to furnish adequate protection. -/
  foundPublicOfficersUnable : Bool := false
  /-- P07: true if due and personal notice of the hearing was given to all known persons against whom relief is sought and to the chief public official of the county and city charged with protecting the property. -/
  noticeGiven : Bool := false
  /-- P08: true if the complainant alleges that unless a temporary restraining order issues without notice, substantial and irreparable injury will be unavoidable. -/
  allegesUnavoidableInjuryWithoutNotice : Bool := false
  /-- P08: true if testimony under oath was given that, if sustained, would justify a temporary injunction after noticed hearing. -/
  swornTestimonySufficient : Bool := false
  /-- P10: true if the judicial officer first heard oral argument from the opposing party or their attorney. -/
  oralArgumentHeard : Bool := false
  /-- P10: true if an exception in Code of Civil Procedure 527(c)(2)(B) or (C) applies. -/
  oralArgumentExceptionApplies : Bool := false
  /-- P11: true if the complainant first filed an undertaking with adequate security in an amount fixed by the court. -/
  undertakingFiled : Bool := false
  deriving DecidableEq, Repr

/-- The noticed-hearing path: hearing with testimony, all five findings, relief only against actors, and due notice. -/
/- P01: "except after hearing the testimony of witnesses in open court ... and except after findings of fact by the court, of all of the following: (1) ... (5) ..."
   P02: "no injunction or temporary restraining order shall be issued ... excepting against the person or persons, association, or organization making the threat or committing the unlawful act or actually authorized those acts."
   P07: "The hearing shall be held after due and personal notice thereof has been given ..." -/
def fullConditions (c : Case) : Bool :=
  c.hearingWithTestimonyHeld && c.foundUnlawfulActs && c.reliefOnlyAgainstActors
  && c.foundIrreparableInjury && c.foundBalanceOfHardship && c.foundNoAdequateRemedy
  && c.foundPublicOfficersUnable && c.noticeGiven

/-- The without-notice path for a temporary restraining order. -/
/- P08: "if a complainant also alleges that, unless a temporary restraining order is issued without notice, a substantial and irreparable injury to complainant's property will be unavoidable, such a temporary restraining order may be issued upon testimony under oath, sufficient, if sustained, to justify the court in issuing a temporary injunction upon a hearing after notice."
   Reading: this replaces notice, the full hearing and the five findings; the P02 limit to actors still applies (it says "no ... temporary restraining order"). -/
def exParteConditions (c : Case) : Bool :=
  c.allegesUnavoidableInjuryWithoutNotice && c.swornTestimonySufficient
  && c.reliefOnlyAgainstActors

/-- Oral argument condition. -/
/- P10: "No temporary restraining order shall be issued unless the judicial officer issuing the temporary restraining order first hears oral argument from the opposing party or opposing party's attorney, except in the instances specified in subparagraphs (B) and (C) of paragraph (2) of subdivision (c) of Section 527 ..." -/
def oralArgumentOk (c : Case) : Bool :=
  c.oralArgumentHeard || c.oralArgumentExceptionApplies

/-- Whether the court may issue the order (P01-P11). A temporary restraining order issued without notice follows the P08-P11 conditions in place of the notice and full hearing. Does not cover the amount of the undertaking. -/
/- P01: "No court of this state shall have authority to issue a temporary or permanent injunction in any case involving or growing out of a labor dispute, except after ..."
   P11: "No temporary restraining order or temporary injunction shall be issued except on the condition that the complainant first files an undertaking ..." (so not for a permanent injunction).
   If there is no labor dispute this section does not restrict the court, so the result is true. -/
def mayIssueOrder (c : Case) : Bool :=
  if !c.laborDispute then true
  else match c.kind with
    | OrderKind.permanentInjunction => fullConditions c
    | OrderKind.temporaryInjunction => fullConditions c && c.undertakingFiled
    | OrderKind.temporaryRestrainingOrder =>
        (fullConditions c || exParteConditions c) && oralArgumentOk c && c.undertakingFiled

/-- Maximum days a temporary restraining order issued without notice stays effective (P09): 5. -/
/- "Such a temporary restraining order shall be effective for no longer than five days and shall become void at the expiration of those five days." -/
def maxExParteOrderDays (c : Case) : Nat := 5

/-- Test case: all conditions for a noticed hearing are met. -/
def fullCase : Case :=
  { hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true,
    foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true,
    foundPublicOfficersUnable := true, noticeGiven := true }

#guard mayIssueOrder { fullCase with kind := OrderKind.permanentInjunction } == true
#guard mayIssueOrder { fullCase with kind := OrderKind.permanentInjunction, noticeGiven := false } == false
#guard mayIssueOrder { fullCase with kind := OrderKind.permanentInjunction, foundNoAdequateRemedy := false } == false
#guard mayIssueOrder { fullCase with undertakingFiled := true } == true
#guard mayIssueOrder fullCase == false
#guard mayIssueOrder { fullCase with undertakingFiled := true, reliefOnlyAgainstActors := false } == false
#guard mayIssueOrder { fullCase with undertakingFiled := true, hearingWithTestimonyHeld := false } == false
#guard mayIssueOrder { fullCase with laborDispute := false, kind := OrderKind.permanentInjunction } == true
#guard mayIssueOrder { fullCase with kind := OrderKind.temporaryRestrainingOrder, undertakingFiled := true } == false
#guard mayIssueOrder { fullCase with kind := OrderKind.temporaryRestrainingOrder, undertakingFiled := true, oralArgumentHeard := true } == true
#guard mayIssueOrder { kind := OrderKind.temporaryRestrainingOrder, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, reliefOnlyAgainstActors := true, oralArgumentExceptionApplies := true, undertakingFiled := true } == true
#guard mayIssueOrder { kind := OrderKind.temporaryRestrainingOrder, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, reliefOnlyAgainstActors := true, oralArgumentHeard := true } == false
#guard mayIssueOrder { kind := OrderKind.temporaryRestrainingOrder, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := false, reliefOnlyAgainstActors := true, oralArgumentHeard := true, undertakingFiled := true } == false
#guard mayIssueOrder { kind := OrderKind.temporaryRestrainingOrder, noticeGiven := true, hearingWithTestimonyHeld := false, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := true } == true
#guard maxExParteOrderDays {} == 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- temporary injunction all met (P01 P02 P03 P04 P05 P06 P07 P11): hearing, all findings, notice, undertaking
#guard (mayIssueOrder {kind := OrderKind.temporaryInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == true)

-- temporary injunction no undertaking (P11): undertaking required for temporary injunction
#guard (mayIssueOrder {kind := OrderKind.temporaryInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := false} == false)

-- permanent injunction no undertaking (P01 P07 P11): P11 undertaking applies only to TRO and temporary injunction
#guard (mayIssueOrder {kind := OrderKind.permanentInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := false} == true)

-- temporary injunction no public officer finding (P06): all findings required
#guard (mayIssueOrder {kind := OrderKind.temporaryInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := false, noticeGiven := true, undertakingFiled := true} == false)

-- temporary injunction no balance finding (P04): all findings required
#guard (mayIssueOrder {kind := OrderKind.temporaryInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := false, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == false)

-- permanent injunction adequate remedy at law (P05): all findings required
#guard (mayIssueOrder {kind := OrderKind.permanentInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := false, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == false)

-- permanent injunction no unlawful acts finding (P02): all findings required
#guard (mayIssueOrder {kind := OrderKind.permanentInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := false, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == false)

-- temporary injunction no irreparable injury (P03): all findings required
#guard (mayIssueOrder {kind := OrderKind.temporaryInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := false, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == false)

-- injunction without notice (P07): hearing must follow notice
#guard (mayIssueOrder {kind := OrderKind.permanentInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := false, undertakingFiled := true} == false)

-- injunction without testimony hearing (P01): testimony in open court required
#guard (mayIssueOrder {kind := OrderKind.temporaryInjunction, hearingWithTestimonyHeld := false, foundUnlawfulActs := true, reliefOnlyAgainstActors := true, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == false)

-- injunction against non-actors (P02): only against those who threatened, committed or authorized
#guard (mayIssueOrder {kind := OrderKind.permanentInjunction, hearingWithTestimonyHeld := true, foundUnlawfulActs := true, reliefOnlyAgainstActors := false, foundIrreparableInjury := true, foundBalanceOfHardship := true, foundNoAdequateRemedy := true, foundPublicOfficersUnable := true, noticeGiven := true, undertakingFiled := true} == false)

-- ex parte TRO all met (P08 P10 P11): Subdivision (a)'s hearing and findings apply to temporary or permanent injunctions. A TRO without notice may instead issue on sworn testimony that would be sufficient, and nothing requires prior findings. Every condition is met here: the allegation, the sufficient sworn testimony, relief only against the actors (P02), oral argument heard first (P10) and an undertaking filed (P11).
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := true} == true)

-- ex parte TRO with 527 exception (P10): The oral-argument requirement does not apply when a CCP 527(c)(2)(B) or (C) exception applies, so its absence here is not a bar. The other P08 and P11 conditions are met, and the hearing and findings of subdivision (a) are not required for a TRO issued without notice.
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := false, oralArgumentExceptionApplies := true, undertakingFiled := true} == true)

-- ex parte TRO no oral argument (P10): oral argument required
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := false, oralArgumentExceptionApplies := false, undertakingFiled := true} == false)

-- ex parte TRO no undertaking (P11): undertaking required
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := false} == false)

-- ex parte TRO no sworn testimony (P08): sworn testimony required
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := false, oralArgumentHeard := true, undertakingFiled := true} == false)

-- TRO no notice and no allegation (P07 P08): no notice and no basis for issuing without notice
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := false, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := true} == false)

-- ex parte TRO against non-actors (P02): The limit to the actors explicitly names temporary restraining orders. So even an ex parte TRO that meets the P08-P11 conditions cannot issue when the relief reaches people who are not actors.
#guard (mayIssueOrder {kind := OrderKind.temporaryRestrainingOrder, reliefOnlyAgainstActors := false, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := true} == false)

-- permanent injunction on ex parte facts (P01 P07): ex parte path only for TROs
#guard (mayIssueOrder {kind := OrderKind.permanentInjunction, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := true} == false)

-- max ex parte days (P09): no longer than five days
#guard (maxExParteOrderDays {kind := OrderKind.temporaryRestrainingOrder} == 5)

-- audit 1 case 0 (whole section): The hearing-and-findings rule in P01 is about temporary or permanent injunctions. A TRO can issue under P08 when the complainant makes the allegation and gives sufficient sworn testimony. Every other TRO condition is also met: relief only against the actors (P02), oral argument heard (P10) and an undertaking filed (P11). The fact that notice was also given takes nothing away from the P08 route.
#guard (mayIssueOrder { kind := OrderKind.temporaryRestrainingOrder, noticeGiven := true, hearingWithTestimonyHeld := false, reliefOnlyAgainstActors := true, allegesUnavoidableInjuryWithoutNotice := true, swornTestimonySufficient := true, oralArgumentHeard := true, undertakingFiled := true } == true)

end CaliforniaLaw.LAB.S1138_1

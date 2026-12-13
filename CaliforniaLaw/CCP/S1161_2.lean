/-!
# Code of Civil Procedure § 1161.2

Status: **passed**

## The law

Stats. 2024, Ch. 711, Sec. 1 (AB 2304, 2023-24 session). In force from 2025-01-01.

**P01** (a) (1) The clerk shall allow access to limited civil case records filed under this chapter, including the court file, index, and register of actions, only as follows:

**P02** (A) To a party to the action, including a party’s attorney.

**P03** (B) To a person who provides the clerk with the names of at least one plaintiff and one defendant and the address of the premises, including the apartment or unit number, if any.

**P04** (C) To a resident of the premises who provides the clerk with the name of one of the parties or the case
number and shows proof of residency.

**P05** (D) To a person by order of the court, which may be granted ex parte, on a showing of good cause.

**P06** (E) Except as provided in subparagraph (G), to any person by order of the court if judgment is entered for the plaintiff after trial more than 60 days since the filing of the complaint.

**P07** The court shall issue the order upon issuing judgment for the plaintiff.

**P08** (F) Except as provided in subparagraph (G), to any other person 60 days after the complaint has been filed if judgment against all defendants has been entered for the plaintiff within 60 days of the filing of the complaint, in which case the clerk shall allow access to any court records in the action.

**P09** If a default or default judgment is set aside more than 60 days after the complaint has been filed, this section shall apply as if
the complaint had been filed on the date the default or default judgment is set aside.

**P10** (G) (i) In the case of a complaint involving residential property based on Section 1161a as indicated in the caption of the complaint, as required in subdivision (c) of Section 1166, to any other person, if 60 days have elapsed since the complaint was filed with the court, and, as of that date, judgment against all defendants has been entered for the plaintiff, after a trial.

**P11** (ii) Subparagraphs (E) and (F) shall not apply if the plaintiff filed the action between March 4, 2020, and September 30, 2021, and the action is based on an alleged default in the payment of rent.

**P12** (2) This section shall not be construed to prohibit the court from issuing an order that bars access to the court record in an action filed
under this chapter if the parties to the action so stipulate.

**P13** (b) (1) For purposes of this section, “good cause” includes, but is not limited to, both of the following:

**P14** (A) The gathering of newsworthy facts by a person described in Section 1070 of the Evidence Code.

**P15** (B) The gathering of evidence by a party to an unlawful detainer action solely for the purpose of making a request for judicial notice pursuant to subdivision (d) of Section 452 of the Evidence Code.

**P16** (2) It is the intent of the Legislature that a simple procedure be established to request the ex parte order described in subparagraph (D) of paragraph (1) of subdivision (a).

**P17** (c) Upon the filing of a case so
restricted, the court clerk shall mail notice to each defendant named in the action.

**P18** The notice shall be mailed to the address provided in the complaint.

**P19** The notice shall contain a statement that an unlawful detainer complaint (eviction action) has been filed naming that party as a defendant, and that access to the court file will be delayed for 60 days except to a party, an attorney for one of the parties, or any other person who (1) provides to the clerk the names of at least one plaintiff and one defendant in the action and provides to the clerk the address, including any applicable apartment, unit, or space number, of the subject premises, or (2) provides to the clerk the name of one of the parties in the action or the case number and can establish through proper identification that the person lives at the subject premises.

**P20** The notice shall also contain a statement that access to the court index, register of actions, or other records is not permitted until 60 days after the complaint is filed, except
pursuant to an order upon a showing of good cause for access.

**P21** The notice shall contain on its face the following information:

**P22** (1) The name and telephone number of the county bar association.

**P23** (2) The name and telephone number of any entity that requests inclusion on the notice and demonstrates to the satisfaction of the court that it has been certified by the State Bar of California as a lawyer referral service and maintains a panel of attorneys qualified in the practice of landlord-tenant law pursuant to the minimum standards for a lawyer referral service established by the State Bar of California and Section 6155 of the Business and Professions Code.

**P24** (3) The following statement:
“The State Bar of California certifies lawyer referral
services in California and publishes a list of certified lawyer referral services organized by county.

**P25** To locate a lawyer referral service in your county, go to the State Bar’s internet website at www.calbar.ca.gov or call 1-866-442-2529.”

**P26** (4) The name and telephone number of an office or offices funded by the federal Legal Services Corporation or qualified legal services projects that receive funds distributed pursuant to Section 6216 of the Business and Professions Code that provide legal services to low-income persons in the county in which the action is filed.

**P27** The notice shall state that these telephone numbers may be called for legal advice regarding the case.

**P28** The notice shall be issued between 24 and 48 hours of the filing of the complaint, excluding weekends and holidays.

**P29** One copy of the notice shall be addressed to “all occupants” and mailed separately to the subject premises.

**P30** The notice shall
not constitute service of the summons and complaint.

**P31** (5) The following statement, for a notice sent out pursuant to this section between October 1, 2021, and March 31, 2022:
“IMPORTANT NOTICE FROM THE STATE OF CALIFORNIA – YOU MUST TAKE ACTION TO AVOID AN EVICTION:

**P32** As part of the state’s COVID-19 relief plan, money has been set aside to help renters who have fallen behind on rent or utility payments.

**P33** If you are behind on rent or utility payments, YOU SHOULD COMPLETE A RENTAL ASSISTANCE APPLICATION IMMEDIATELY! It is free and simple to apply.

**P34** Citizenship or immigration status does not matter.

**P35** You can find out how to start your application by calling 1-833-430-2122 or visiting http://housingiskey.com right away.”

**P36** (d) Notwithstanding any other law, the court shall charge an additional fee of fifteen dollars ($15) for filing a first appearance by the plaintiff.

**P37** This fee shall be added to the uniform filing fee for actions filed under this chapter.

**P38** (e) This section does not alter any provision of the Evidence Code.
-/

/-!
## Choices made where the text is open

- Does a stipulated court bar order (P12) block access for everyone, including parties and their attorneys? I read it as blocking everyone.
- "Except as provided in subparagraph (G)" (P06, P08): are E and F switched off for every 1161a complaint, or only when G(i)'s own conditions are met? I switched them off for every 1161a complaint.
- Does the P11 rent-default window switch off only E and F, leaving G(i) available? I read it that way, since P11 names only E and F.
- Is "60 days after the complaint has been filed" (P08) and "60 days have elapsed" (P10) days >= 60 or days > 60? I used >= 60.
- After a set-aside (P09), I use days since set-aside for the F and G 60-day clocks. Should the "within 60 days" judgment test in F also be measured from the set-aside date?
- E (P06) has no day count of its own in the model; it relies on the header fact that judgment came after trial more than 60 days after filing. Does P09's reset change that test?
- What is good cause (P13-P15)? The text leaves it to the court; it is taken as the header input courtOrderedAccessForGoodCause.
- Is the clerk's access under B and C (P03, P04) also available during a bar order or before any 60 days pass? I allow it any time unless a bar order exists.
- Notice, timing and fee provisions (P17-P37) are not modelled, as the header says.
- P12: the section says the court is not prohibited from barring access on stipulation, but does not say how such an order interacts with (A)-(G) (e.g. whether a party or a person under (F) is still allowed access).
- P06/P10: for a 1161a residential complaint, judgment after trial entered more than 60 days after filing: "Except as provided in (G)" may or may not take away (E) access.
- P08/P10: for a 1161a residential complaint with a default (non-trial) judgment within 60 days: whether (G) displaces (F) or is only an extra route.
- P08/P09: whether "judgment within 60 days of filing" is measured from the original filing or from the set-aside date once P09 applies.
-/

/-!
## Points a checker marked as unclear or missing

- P06/P08 vs P10: 'Except as provided in subparagraph (G)' is read as switching (E) and (F) off for every 1161a residential complaint, so (G) replaces them. That is a fair reading. Under the narrower reading, (E)/(F) would still apply wherever (G) gives no access.
- P12: a stipulated bar order is read as blocking every requester, parties included. The text only says the section doesn't prevent such an order and doesn't define its reach.
- P08/P10 '60 days after' / '60 days have elapsed' are read as days >= 60. P09 uses days since the set-aside in place of days since filing. Both are reasonable.
- P10 needs judgment against all defendants after trial to be entered 'as of' the 60-day date. judgmentAfterTrial is a single Bool with no entry date, so a 1161a judgment entered after day 60 can't be told apart from one entered by day 60.
-/

namespace CaliforniaLaw.CCP.S1161_2

/-- A request to access an unlawful detainer (eviction) court record (CCP 1161.2). -/
structure Case where
  /-- P02: requester is a party to the action, or a party's attorney. -/
  isPartyOrAttorney : Bool := false
  /-- P03: requester gives the clerk names of at least one plaintiff and one defendant and the premises address (with unit number if any). -/
  givesNamesAndAddress : Bool := false
  /-- P04: requester is a resident of the premises, gives one party's name or the case number, and shows proof of residency. -/
  residentWithProof : Bool := false
  /-- P05: the court ordered access (ex parte, on good cause, which includes P14/P15 situations). -/
  courtOrderedAccessForGoodCause : Bool := false
  /-- P12: the parties stipulated and the court issued an order barring access. -/
  courtBarOrderOnStipulation : Bool := false
  /-- P06, P07: judgment was entered for the plaintiff after trial more than 60 days after the complaint was filed (court then orders access). -/
  judgmentForPlaintiffAfterTrialOver60Days : Bool := false
  /-- P08: judgment against all defendants was entered for the plaintiff within 60 days of filing. -/
  judgmentForPlaintiffAgainstAllWithin60Days : Bool := false
  /-- P10: complaint involves residential property based on Section 1161a as indicated in the caption. -/
  is1161aResidentialComplaint : Bool := false
  /-- P10: judgment against all defendants was entered for the plaintiff after a trial. -/
  judgmentAfterTrial : Bool := false
  /-- P01, P08: days elapsed since the complaint was filed (as of the request). -/
  daysSinceComplaintFiled : Nat := 0
  /-- P09: if a default or default judgment was set aside more than 60 days after filing, days elapsed since the set-aside; the 60 days then run from that date. none otherwise. -/
  daysSinceDefaultSetAside : Option Nat := none
  /-- P11: plaintiff filed the action between March 4, 2020 and September 30, 2021. -/
  filedInMar2020ToSep2021 : Bool := false
  /-- P11: the action is based on an alleged default in payment of rent. -/
  basedOnRentDefault : Bool := false
  deriving DecidableEq, Repr

/-- True if the clerk must/may allow this requester access to the limited civil case records under subdivision (a)(1) (P01-P11). False if access is barred or not yet available. Does not cover the notice or fee provisions. -/
/- "The clerk shall allow access ... only as follows: (A) To a party to the action, including a party's attorney.
   (B) To a person who provides the clerk with the names of at least one plaintiff and one defendant and the address of the premises...
   (C) To a resident of the premises who provides ... the name of one of the parties or the case number and shows proof of residency.
   (D) To a person by order of the court ... on a showing of good cause.
   (E) Except as provided in subparagraph (G), to any person by order of the court if judgment is entered for the plaintiff after trial more than 60 days since the filing of the complaint.
   (F) Except as provided in subparagraph (G), to any other person 60 days after the complaint has been filed if judgment against all defendants has been entered for the plaintiff within 60 days ...
   If a default or default judgment is set aside more than 60 days after the complaint has been filed, this section shall apply as if the complaint had been filed on the date the default or default judgment is set aside.
   (G)(i) In the case of a complaint involving residential property based on Section 1161a ... to any other person, if 60 days have elapsed since the complaint was filed ... and ... judgment against all defendants has been entered for the plaintiff, after a trial.
   (ii) Subparagraphs (E) and (F) shall not apply if the plaintiff filed the action between March 4, 2020, and September 30, 2021, and the action is based on an alleged default in the payment of rent.
   (2) ... an order that bars access ... if the parties to the action so stipulate."
   Readings (see the open points above): a bar order blocks everyone; E and F are off for every 1161a complaint (G replaces them);
   "60 days after" / "have elapsed" is read as days >= 60; after a set-aside the clock is the days since set-aside. -/
def accessAllowed (c : Case) : Bool :=
  let days := c.daysSinceDefaultSetAside.getD c.daysSinceComplaintFiled
  let sixty := decide (60 ≤ days)
  let efOff := c.is1161aResidentialComplaint || (c.filedInMar2020ToSep2021 && c.basedOnRentDefault)
  let rE := !efOff && c.judgmentForPlaintiffAfterTrialOver60Days
  let rF := !efOff && c.judgmentForPlaintiffAgainstAllWithin60Days && sixty
  let rG := c.is1161aResidentialComplaint && sixty && c.judgmentAfterTrial
  if c.courtBarOrderOnStipulation then false
  else c.isPartyOrAttorney || c.givesNamesAndAddress || c.residentWithProof
    || c.courtOrderedAccessForGoodCause || rE || rF || rG

#guard !accessAllowed {}
#guard accessAllowed { isPartyOrAttorney := true }
#guard accessAllowed { givesNamesAndAddress := true }
#guard accessAllowed { residentWithProof := true }
#guard accessAllowed { courtOrderedAccessForGoodCause := true }
#guard accessAllowed { judgmentForPlaintiffAfterTrialOver60Days := true }
#guard !accessAllowed { judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 59 }
#guard accessAllowed { judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 60 }
#guard !accessAllowed { is1161aResidentialComplaint := true, judgmentAfterTrial := true, daysSinceComplaintFiled := 59 }
#guard accessAllowed { is1161aResidentialComplaint := true, judgmentAfterTrial := true, daysSinceComplaintFiled := 60 }
#guard !accessAllowed { is1161aResidentialComplaint := true, judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 90 }
#guard !accessAllowed { judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 90, filedInMar2020ToSep2021 := true, basedOnRentDefault := true }
#guard accessAllowed { judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 90, filedInMar2020ToSep2021 := true }
#guard !accessAllowed { isPartyOrAttorney := true, courtBarOrderOnStipulation := true }
#guard !accessAllowed { judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 100, daysSinceDefaultSetAside := some 59 }
#guard accessAllowed { judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 100, daysSinceDefaultSetAside := some 60 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no basis for access (P01): access only as listed in (A)-(G); none applies at day 0
#guard (accessAllowed {} == false)

-- party or attorney (P02): (A) party including attorney
#guard (accessAllowed {isPartyOrAttorney := true} == true)

-- names and address (P03): (B)
#guard (accessAllowed {givesNamesAndAddress := true} == true)

-- resident with proof (P04): (C)
#guard (accessAllowed {residentWithProof := true} == true)

-- court order good cause (P05): (D)
#guard (accessAllowed {courtOrderedAccessForGoodCause := true} == true)

-- F exactly day 60 (P08): access 60 days after filing
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 60} == true)

-- F day 59 (P08): not yet 60 days
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 59} == false)

-- F day 61 (P08): more than 60 days
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 61} == true)

-- day 100 no judgment (P01 P08): F requires judgment against all defendants within 60 days
#guard (accessAllowed {daysSinceComplaintFiled := 100} == false)

-- F barred by COVID rent rule (P08 P11): (F) does not apply to rent-default actions filed in window
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 100, filedInMar2020ToSep2021 := true, basedOnRentDefault := true} == false)

-- F window but not rent (P08 P11): P11 needs both conditions
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 100, filedInMar2020ToSep2021 := true} == true)

-- F rent but not window (P08 P11): P11 needs both conditions
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 100, basedOnRentDefault := true} == true)

-- E judgment after trial over 60 days (P06 P07): court shall issue order on judgment
#guard (accessAllowed {judgmentForPlaintiffAfterTrialOver60Days := true, daysSinceComplaintFiled := 90} == true)

-- E barred by COVID rent rule (P06 P11): (E) does not apply
#guard (accessAllowed {judgmentForPlaintiffAfterTrialOver60Days := true, daysSinceComplaintFiled := 90, filedInMar2020ToSep2021 := true, basedOnRentDefault := true} == false)

-- party in COVID rent case (P02 P11): P11 only removes (E),(F)
#guard (accessAllowed {isPartyOrAttorney := true, filedInMar2020ToSep2021 := true, basedOnRentDefault := true} == true)

-- court order in COVID rent case (P05 P11): (D) unaffected by P11
#guard (accessAllowed {courtOrderedAccessForGoodCause := true, judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 100, filedInMar2020ToSep2021 := true, basedOnRentDefault := true} == true)

-- default set aside 59 days ago (P08 P09): 60 days run from set-aside
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 200, daysSinceDefaultSetAside := some 59} == false)

-- default set aside 60 days ago (P08 P09): 60 days after deemed filing date
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 200, daysSinceDefaultSetAside := some 60} == true)

-- default set aside 61 days ago (P08 P09): past 60 days
#guard (accessAllowed {judgmentForPlaintiffAgainstAllWithin60Days := true, daysSinceComplaintFiled := 200, daysSinceDefaultSetAside := some 61} == true)

-- G 1161a day 60 trial judgment (P10): 60 days elapsed and judgment after trial
#guard (accessAllowed {is1161aResidentialComplaint := true, judgmentAfterTrial := true, daysSinceComplaintFiled := 60} == true)

-- G 1161a day 59 (P10): 60 days not elapsed
#guard (accessAllowed {is1161aResidentialComplaint := true, judgmentAfterTrial := true, daysSinceComplaintFiled := 59} == false)

-- G with COVID rent facts (P10 P11): P11 removes only (E) and (F), not (G)
#guard (accessAllowed {is1161aResidentialComplaint := true, judgmentAfterTrial := true, daysSinceComplaintFiled := 90, filedInMar2020ToSep2021 := true, basedOnRentDefault := true} == true)

-- 1161a no trial judgment (P10): G needs judgment after trial
#guard (accessAllowed {is1161aResidentialComplaint := true, daysSinceComplaintFiled := 90} == false)

end CaliforniaLaw.CCP.S1161_2

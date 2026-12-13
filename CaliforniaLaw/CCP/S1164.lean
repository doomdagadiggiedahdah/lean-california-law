/-!
# Code of Civil Procedure § 1164

Status: **passed**

## The law

Stats. 1975, Ch. 1241. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** No person other than the tenant of the premises and subtenant, if there be one, in the actual occupation of the premises when the complaint is filed, need be made parties defendant in the proceeding, nor shall any proceeding abate, nor the plaintiff be nonsuited for the nonjoinder of any person who might have been made party defendant, but when it appears that any of the parties served with process, or appearing in the proceeding, are guilty of the offense charged, judgment must be rendered against him or her.

**P02** In case a defendant has become a subtenant of the premises in controversy, after the service of the notice provided for
by subdivision 2 of Section 1161 of this code, upon the tenant of the premises, the fact that such notice was not served on each subtenant shall constitute no defense to the action.

**P03** All persons who enter the premises under the tenant, after the commencement of the suit, shall be bound by the judgment, the same as if he or they had been made party to the action.
-/

/-!
## Choices made where the text is open

- P01: "the tenant of the premises and subtenant, if there be one, in the actual occupation of the premises": does "in the actual occupation" qualify both the tenant and the subtenant, or only the subtenant? Modelled as both.
- P01 also says no proceeding abates and no nonsuit follows from nonjoinder; this is not modelled (no function for it in the header).
- P03: "bound ... the same as if made party" is modelled as true for anyone who entered under the tenant after suit began, whether or not they are also already a party.
- P02: the rule is modelled as true when the person became a subtenant after the notice and was not served; it does not separately require the isSubtenant flag.
- Whether a tenant who was NOT in actual occupation when the complaint was filed must be made a defendant ("in the actual occupation" may modify only "subtenant" or both).
- Whether noNoticeIsNoDefense is true for a subtenant who became subtenant BEFORE the notice was served; P02 only speaks of later subtenants and is silent otherwise.
- What noNoticeIsNoDefense should return when the person became a subtenant after notice but notice was in fact served on them (no lack of service to assess).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'the tenant of the premises and subtenant, if there be one, in the actual occupation of the premises'. The commas suggest 'in the actual occupation' attaches only to the subtenant, so a tenant not in occupation would still be a necessary party. The code applies the occupation requirement to the tenant as well: mustBeDefendant {isTenant := true} is false. P01 is also worded only negatively ('no person other than ... need be made parties'), so 'must be a defendant' is itself an inference. Because of that, I treat the code's choice as a contestable reading, not a counterexample.
- P01's no-abatement and no-nonsuit rule for nonjoinder is not modeled.
-/

namespace CaliforniaLaw.CCP.S1164

/-- Facts about one person in relation to an unlawful detainer proceeding (P01-P03). -/
structure Case where
  /-- Person is the tenant of the premises (P01). -/
  isTenant : Bool := false
  /-- Person is a subtenant of the premises (P01). -/
  isSubtenant : Bool := false
  /-- Person was in actual occupation of the premises when the complaint was filed (P01). -/
  occupiedWhenComplaintFiled : Bool := false
  /-- Person was served with process or has appeared in the proceeding (P01). -/
  servedOrAppeared : Bool := false
  /-- Person is guilty of the offense charged (P01); a finding for the court, given here as a yes/no. -/
  guiltyOfOffense : Bool := false
  /-- Person became a subtenant after the notice under subdivision 2 of Section 1161 was served on the tenant (P02). -/
  becameSubtenantAfterNotice : Bool := false
  /-- The notice was not served on this subtenant (P02). -/
  noticeNotServedOnPerson : Bool := false
  /-- Person entered the premises under the tenant after the suit began (P03). -/
  enteredUnderTenantAfterSuitBegan : Bool := false
  deriving DecidableEq, Repr

/-- True if this person must be made a defendant (the only required defendants are the tenant and subtenant in actual occupation when the complaint was filed) (P01). False means joinder is not required; it does not say the person may not be joined. -/
/- P01 "No person other than the tenant of the premises and subtenant, if there be one, in the
   actual occupation of the premises when the complaint is filed, need be made parties
   defendant".  Reading chosen: "in the actual occupation" qualifies both tenant and subtenant. -/
def mustBeDefendant (c : Case) : Bool :=
  (c.isTenant || c.isSubtenant) && c.occupiedWhenComplaintFiled

/-- True if judgment must be rendered against this person as a party served or appearing and guilty of the offense (P01). -/
/- P01 "when it appears that any of the parties served with process, or appearing in the
   proceeding, are guilty of the offense charged, judgment must be rendered against him or her." -/
def judgmentMustBeRendered (c : Case) : Bool :=
  c.servedOrAppeared && c.guiltyOfOffense

/-- True if this person is bound by the judgment as if made a party solely because they entered under the tenant after the suit began (P03). -/
/- P03 "All persons who enter the premises under the tenant, after the commencement of the suit,
   shall be bound by the judgment, the same as if he or they had been made party to the action." -/
def boundAsIfParty (c : Case) : Bool :=
  c.enteredUnderTenantAfterSuitBegan

/-- True if the lack of service of the Section 1161(2) notice on this person is NOT a defense (P02). -/
/- P02 "In case a defendant has become a subtenant of the premises in controversy, after the
   service of the notice ... upon the tenant of the premises, the fact that such notice was not
   served on each subtenant shall constitute no defense to the action." -/
def noNoticeIsNoDefense (c : Case) : Bool :=
  c.becameSubtenantAfterNotice && c.noticeNotServedOnPerson

-- Tests
#guard mustBeDefendant ({ isTenant := true, occupiedWhenComplaintFiled := true } : Case) == true
#guard mustBeDefendant ({ isSubtenant := true, occupiedWhenComplaintFiled := true } : Case) == true
#guard mustBeDefendant ({ isTenant := true, occupiedWhenComplaintFiled := false } : Case) == false
#guard mustBeDefendant ({ occupiedWhenComplaintFiled := true } : Case) == false
#guard judgmentMustBeRendered ({ servedOrAppeared := true, guiltyOfOffense := true } : Case) == true
#guard judgmentMustBeRendered ({ servedOrAppeared := true, guiltyOfOffense := false } : Case) == false
#guard judgmentMustBeRendered ({ servedOrAppeared := false, guiltyOfOffense := true } : Case) == false
#guard boundAsIfParty ({ enteredUnderTenantAfterSuitBegan := true } : Case) == true
#guard boundAsIfParty ({} : Case) == false
#guard noNoticeIsNoDefense ({ becameSubtenantAfterNotice := true, noticeNotServedOnPerson := true } : Case) == true
#guard noNoticeIsNoDefense ({ becameSubtenantAfterNotice := true, noticeNotServedOnPerson := false } : Case) == false
#guard noNoticeIsNoDefense ({ becameSubtenantAfterNotice := false, noticeNotServedOnPerson := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tenant in occupation (P01): tenant in actual occupation when complaint filed is a required defendant
#guard (mustBeDefendant {isTenant := true, occupiedWhenComplaintFiled := true} == true)

-- subtenant in occupation (P01): subtenant in actual occupation is a required defendant
#guard (mustBeDefendant {isSubtenant := true, occupiedWhenComplaintFiled := true} == true)

-- subtenant not in occupation (P01): only a subtenant in actual occupation must be joined
#guard (mustBeDefendant {isSubtenant := true, occupiedWhenComplaintFiled := false} == false)

-- occupant neither tenant nor subtenant (P01): no person other than tenant and subtenant need be made defendant
#guard (mustBeDefendant {occupiedWhenComplaintFiled := true} == false)

-- stranger (P01): no status, no occupation
#guard (mustBeDefendant {} == false)

-- served and guilty (P01): party served and guilty: judgment must be rendered
#guard (judgmentMustBeRendered {servedOrAppeared := true, guiltyOfOffense := true} == true)

-- served not guilty (P01): guilt required
#guard (judgmentMustBeRendered {servedOrAppeared := true, guiltyOfOffense := false} == false)

-- guilty not served (P01): must be served or appear
#guard (judgmentMustBeRendered {servedOrAppeared := false, guiltyOfOffense := true} == false)

-- non-required occupant served and guilty (P01): any party served or appearing who is guilty gets judgment, even if joinder not required
#guard (judgmentMustBeRendered {occupiedWhenComplaintFiled := true, servedOrAppeared := true, guiltyOfOffense := true} == true)

-- tenant occupant served and guilty (P01): served and guilty
#guard (judgmentMustBeRendered {isTenant := true, occupiedWhenComplaintFiled := true, servedOrAppeared := true, guiltyOfOffense := true} == true)

-- entered under tenant after suit (P03): bound by judgment as if party
#guard (boundAsIfParty {enteredUnderTenantAfterSuitBegan := true} == true)

-- did not enter after suit (P03): P03 condition not met
#guard (boundAsIfParty {} == false)

-- became subtenant after notice, not served (P02): lack of notice on later subtenant is no defense
#guard (noNoticeIsNoDefense {isSubtenant := true, becameSubtenantAfterNotice := true, noticeNotServedOnPerson := true} == true)

end CaliforniaLaw.CCP.S1164

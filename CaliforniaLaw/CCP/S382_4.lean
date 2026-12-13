/-!
# Code of Civil Procedure § 382.4

Status: **passed**

## The law

Stats. 2018, Ch. 45, Sec. 1 (SB 847, 2017-18 session). In force from 2018-06-27.

**P01** If a proposed settlement in a class action established pursuant to Section 382, including a consent judgment, decree, or settlement agreement, provides for the distribution of money or any other thing of value to a person or entity that is not a party to the action, an attorney for a party to the action shall, in connection with the hearing for preliminary approval pursuant to subdivision (c) of Rule 3.769 of the California Rules of Court, notify the court if the attorney has a connection to or a
relationship with a nonparty recipient of the distribution that could reasonably create the appearance of impropriety as between the selection of the recipient of the money or thing of value and the interests of the class.
-/

/-!
## Choices made where the text is open

- Whether a connection "could reasonably create the appearance of impropriety" is a judgment call; it is one boolean input.
- "In connection with the hearing" is read as the duty arising at the preliminary approval hearing; the text does not say whether notice must be before, at, or after the hearing.
- The text does not say what happens if the attorney fails to notify; not modelled.
- Whether "thing of value" includes cy pres or charitable distributions is not stated; left to the input boolean.
- atPreliminaryApprovalHearing = false: the duty is tied to the preliminary approval hearing, but it is unclear whether that means no duty exists or only that the notice is to be given in connection with that hearing.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'in connection with the hearing for preliminary approval' reads most naturally as the time and setting for performing the duty, not as a condition that creates it. The code makes atPreliminaryApprovalHearing a conjunct, so the duty disappears when it is false. That is defensible if the question is read as 'must the attorney notify at this occasion'. The default is true, so ordinary cases are unaffected.
- 'could reasonably create the appearance of impropriety' is a judgment standard collapsed into one Bool (couldAppearImproper). This is fine as an input, but the code cannot check it.
-/

namespace CaliforniaLaw.CCP.S382_4

/-- Facts about a proposed class action settlement (P01). -/
structure Case where
  /-- P01: the action is a class action established under Code of Civil Procedure section 382. -/
  isSection382ClassAction : Bool := true
  /-- P01: the proposed settlement (including a consent judgment, decree or settlement agreement) provides for distribution of money or any other thing of value to a person or entity that is not a party to the action. -/
  distributesToNonparty : Bool := false
  /-- P01: the person asking is an attorney for a party to the action. -/
  isAttorneyForParty : Bool := true
  /-- P01: the attorney has a connection to or relationship with a nonparty recipient of the distribution. -/
  hasConnectionToRecipient : Bool := false
  /-- P01: the connection or relationship could reasonably create the appearance of impropriety as between the selection of the recipient and the interests of the class (a judgment call; one yes/no field). -/
  couldAppearImproper : Bool := false
  /-- P01: the occasion is the hearing for preliminary approval under Rule 3.769(c) of the California Rules of Court. -/
  atPreliminaryApprovalHearing : Bool := true
  deriving DecidableEq, Repr

/-- True if the attorney must notify the court, in connection with the preliminary approval hearing, of the connection or relationship (P01). Does NOT cover consequences of failing to notify or later approval stages. -/
/- P01: "If a proposed settlement in a class action established pursuant to Section 382 ... provides for the distribution of money or any other thing of value to a person or entity that is not a party to the action, an attorney for a party to the action shall, in connection with the hearing for preliminary approval ..., notify the court if the attorney has a connection to or a relationship with a nonparty recipient of the distribution that could reasonably create the appearance of impropriety". All conditions must hold. -/
def mustNotifyCourt (c : Case) : Bool :=
  c.isSection382ClassAction && c.distributesToNonparty && c.isAttorneyForParty
    && c.hasConnectionToRecipient && c.couldAppearImproper
    && c.atPreliminaryApprovalHearing

#guard mustNotifyCourt { distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true } == true
#guard mustNotifyCourt { hasConnectionToRecipient := true, couldAppearImproper := true } == false
#guard mustNotifyCourt { distributesToNonparty := true, couldAppearImproper := true } == false
#guard mustNotifyCourt { distributesToNonparty := true, hasConnectionToRecipient := true } == false
#guard mustNotifyCourt { distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true, isAttorneyForParty := false } == false
#guard mustNotifyCourt { distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true, isSection382ClassAction := false } == false
#guard mustNotifyCourt { distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true, atPreliminaryApprovalHearing := false } == false
#guard mustNotifyCourt {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): every element met
#guard (mustNotifyCourt {distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true} == true)

-- no nonparty distribution (P01): no distribution to nonparty
#guard (mustNotifyCourt {distributesToNonparty := false, hasConnectionToRecipient := true, couldAppearImproper := true} == false)

-- no connection (P01): no connection
#guard (mustNotifyCourt {distributesToNonparty := true, hasConnectionToRecipient := false, couldAppearImproper := true} == false)

-- connection not improper-looking (P01): no reasonable appearance of impropriety
#guard (mustNotifyCourt {distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := false} == false)

-- not a 382 class action (P01): only class actions under 382
#guard (mustNotifyCourt {isSection382ClassAction := false, distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true} == false)

-- not attorney for party (P01): duty is on attorney for a party
#guard (mustNotifyCourt {isAttorneyForParty := false, distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true} == false)

-- defaults only (P01): no distribution or connection
#guard (mustNotifyCourt {} == false)

-- distribution only (P01): no connection
#guard (mustNotifyCourt {distributesToNonparty := true} == false)

-- connection and improper but no distribution (P01): no nonparty distribution
#guard (mustNotifyCourt {hasConnectionToRecipient := true, couldAppearImproper := true} == false)

-- not class action and not attorney (P01): two failures
#guard (mustNotifyCourt {isSection382ClassAction := false, isAttorneyForParty := false, distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true} == false)

-- distribution and connection only (P01): no appearance of impropriety
#guard (mustNotifyCourt {distributesToNonparty := true, hasConnectionToRecipient := true} == false)

-- all explicit true (P01): every element met
#guard (mustNotifyCourt {isSection382ClassAction := true, isAttorneyForParty := true, atPreliminaryApprovalHearing := true, distributesToNonparty := true, hasConnectionToRecipient := true, couldAppearImproper := true} == true)

end CaliforniaLaw.CCP.S382_4

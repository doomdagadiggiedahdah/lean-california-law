/-!
# Commercial Code § 9104

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 25 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A secured party has control of a deposit account if any of the following conditions is satisfied:

**P02** (1) The secured party is the bank with which the deposit account is maintained.

**P03** (2) The debtor, secured party, and bank have agreed in a signed record that the bank will comply with instructions originated by the secured party directing disposition of the funds in the deposit account without further consent by the debtor.

**P04** (3) The secured party becomes the bank’s customer with respect to the deposit account.

**P05** (4) Another person, other than the debtor, satisfies either of the following conditions:

**P06** (A) The person has control of the deposit account and acknowledges that it has control on behalf of the secured party.

**P07** (B) The person obtains control of the deposit account after having acknowledged that it will obtain control of the deposit account on behalf of the secured party.

**P08** (b) A secured party that has satisfied subdivision (a) has control, even if the debtor retains the right to direct the disposition of funds from the deposit account.
-/

namespace CaliforniaLaw.COM.S9104

/-- Facts about a secured party and a deposit account. -/
structure Case where
  /-- True if the secured party is the bank with which the deposit account is maintained (P02). -/
  securedPartyIsBank : Bool := false
  /-- True if the debtor, secured party and bank have agreed in a signed record that the bank will comply with the secured party's instructions directing disposition of the funds without further consent by the debtor (P03). -/
  signedControlAgreement : Bool := false
  /-- True if the secured party becomes the bank's customer with respect to the deposit account (P04). -/
  securedPartyBecomesCustomer : Bool := false
  /-- True if another person, other than the debtor, has control of the deposit account and acknowledges that it has control on behalf of the secured party (P06). -/
  otherPersonHasControlAndAcknowledges : Bool := false
  /-- True if another person, other than the debtor, obtains control of the deposit account after having acknowledged that it will obtain control on behalf of the secured party (P07). -/
  otherPersonObtainsControlAfterAcknowledging : Bool := false
  /-- True if the debtor retains the right to direct disposition of funds from the account (P08). -/
  debtorRetainsRightToDirect : Bool := false
  deriving DecidableEq, Repr

/-- Whether the secured party has control of the deposit account (P01-P08). Does NOT cover priority or perfection. -/
/- "A secured party has control of a deposit account if any of the following conditions is satisfied:
(1) The secured party is the bank ... (2) The debtor, secured party, and bank have agreed in a signed
record ... (3) The secured party becomes the bank's customer ... (4) Another person, other than the
debtor, satisfies either of the following conditions: (A) ... has control ... and acknowledges ...
(B) ... obtains control ... after having acknowledged". (b): "has control, even if the debtor retains
the right to direct the disposition of funds" - so debtorRetainsRightToDirect does not matter. -/
def hasControl (c : Case) : Bool :=
  c.securedPartyIsBank || c.signedControlAgreement || c.securedPartyBecomesCustomer ||
  c.otherPersonHasControlAndAcknowledges || c.otherPersonObtainsControlAfterAcknowledging

#guard hasControl {} = false
#guard hasControl { securedPartyIsBank := true } = true
#guard hasControl { signedControlAgreement := true } = true
#guard hasControl { securedPartyBecomesCustomer := true } = true
#guard hasControl { otherPersonHasControlAndAcknowledges := true } = true
#guard hasControl { otherPersonObtainsControlAfterAcknowledging := true } = true
#guard hasControl { debtorRetainsRightToDirect := true } = false
#guard hasControl { signedControlAgreement := true, debtorRetainsRightToDirect := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no condition satisfied
#guard (hasControl {} == false)

-- secured party is bank (P02): (a)(1)
#guard (hasControl {securedPartyIsBank := true} == true)

-- signed control agreement (P03): (a)(2)
#guard (hasControl {signedControlAgreement := true} == true)

-- becomes customer (P04): (a)(3)
#guard (hasControl {securedPartyBecomesCustomer := true} == true)

-- other person has control and acknowledges (P05 P06): (a)(4)(A)
#guard (hasControl {otherPersonHasControlAndAcknowledges := true} == true)

-- other person obtains control after acknowledging (P05 P07): (a)(4)(B)
#guard (hasControl {otherPersonObtainsControlAfterAcknowledging := true} == true)

-- debtor retains right only (P01 P08): no (a) condition
#guard (hasControl {debtorRetainsRightToDirect := true} == false)

-- bank, debtor retains right (P02 P08): control even if debtor retains right
#guard (hasControl {securedPartyIsBank := true, debtorRetainsRightToDirect := true} == true)

-- agreement, debtor retains right (P03 P08): control even if debtor retains right
#guard (hasControl {signedControlAgreement := true, debtorRetainsRightToDirect := true} == true)

-- customer, debtor retains right (P04 P08): control even if debtor retains right
#guard (hasControl {securedPartyBecomesCustomer := true, debtorRetainsRightToDirect := true} == true)

-- other has control, debtor retains right (P06 P08): control even if debtor retains right
#guard (hasControl {otherPersonHasControlAndAcknowledges := true, debtorRetainsRightToDirect := true} == true)

-- other obtains control, debtor retains right (P07 P08): control even if debtor retains right
#guard (hasControl {otherPersonObtainsControlAfterAcknowledging := true, debtorRetainsRightToDirect := true} == true)

-- agreement and customer (P03 P04): any one suffices
#guard (hasControl {signedControlAgreement := true, securedPartyBecomesCustomer := true} == true)

-- all conditions (P01-P08): conditions satisfied
#guard (hasControl {securedPartyIsBank := true, signedControlAgreement := true, securedPartyBecomesCustomer := true, otherPersonHasControlAndAcknowledges := true, otherPersonObtainsControlAfterAcknowledging := true, debtorRetainsRightToDirect := true} == true)

end CaliforniaLaw.COM.S9104

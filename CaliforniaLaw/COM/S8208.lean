/-!
# Commercial Code § 8208

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person signing a security certificate as authenticating trustee, registrar, transfer agent, or the like, warrants all of the following to a purchaser for value of the certificated security, if the purchaser is without notice of a particular defect:

**P02** (1) The certificate is genuine.

**P03** (2) The person’s own participation in the issue of the security is within the person’s capacity and within the scope of the authority received by the person from the issuer.

**P04** (3) The person has reasonable grounds to believe that the certificated security is in the form and within the amount the issuer is authorized to issue.

**P05** (b) Unless otherwise agreed, a person signing under subdivision (a) does not assume responsibility for the validity of the security in other respects.
-/

/-!
## Choices made where the text is open

- Notice is "of a particular defect". The header has one notice flag; I treat notice as removing all three warranties, though in law it may remove only the warranty touching that defect.
- Header gap: no field says which warranty the notice concerns, nor whether the purchaser's notice differs per warranty.
- (b) "Unless otherwise agreed" is read as: responsibility is assumed only if the signer signed under (a) and the parties agreed. Whether the agreement must be with this purchaser is not stated.
- Whether warranty (a)(3) is breached is modelled as the person lacking reasonable grounds, as the header's flag says.
- Whether notice of a particular defect removes only the warranty that defect concerns, or all three warranties.
- Whether P05's agreement rule applies to a person who did not sign in a capacity under (a).
-/

/-!
## Points a checker marked as unclear or missing

- P05 - the section only says what happens 'unless otherwise agreed'. assumesOtherValidityResponsibility = 1 when there is an agreement is a fair simplification, but the agreement's actual scope is not modelled.
- P01 - the notice condition applies defect by defect ('without notice of a particular defect'), but purchaserHadNoticeOfDefect is one Bool. When it is true, warrantiesGiven returns 0 for all three warranties. Take a purchaser who knew the certificate was not genuine but did not know the signer exceeded its authority: that purchaser should still recover for the P03 breach. The facts cannot describe that case, and the code reports 0 breaches.
-/

namespace CaliforniaLaw.COM.S8208

/-- A person signing a security certificate as authenticating trustee, registrar, transfer agent or the like, and a purchaser. -/
structure Case where
  /-- The person signed the certificate in such a capacity (P01). -/
  signedAsAuthenticatingAgent : Bool := true
  /-- The security is a certificated security and the claimant is a purchaser for value (P01). -/
  purchaserForValue : Bool := true
  /-- The purchaser had notice of the particular defect in question (P01). -/
  purchaserHadNoticeOfDefect : Bool := false
  /-- The certificate is genuine (P02). -/
  certificateGenuine : Bool := true
  /-- The person's own participation in the issue is within their capacity and within the authority received from the issuer (P03). -/
  participationWithinAuthority : Bool := true
  /-- The person has reasonable grounds to believe the security is in the form and within the amount the issuer is authorized to issue (P04). -/
  reasonableGroundsFormAndAmount : Bool := true
  /-- The parties otherwise agreed that the person assumes responsibility for validity in other respects (P05). -/
  agreedToAssumeValidityResponsibility : Bool := false
  deriving DecidableEq, Repr

/- (a) "A person signing a security certificate as authenticating trustee, registrar, transfer
   agent, or the like, warrants all of the following to a purchaser for value of the
   certificated security, if the purchaser is without notice of a particular defect:" -/
/-- How many of the three warranties of (a)(1)-(3) the person gives to this purchaser: 3 if they apply to this purchaser, else 0 (P01). -/
def warrantiesGiven (c : Case) : Nat :=
  if c.signedAsAuthenticatingAgent && c.purchaserForValue && !c.purchaserHadNoticeOfDefect
  then 3 else 0

/- (1) "The certificate is genuine."
   (2) "The person's own participation in the issue of the security is within the person's
   capacity and within the scope of the authority received by the person from the issuer."
   (3) "The person has reasonable grounds to believe that the certificated security is in the
   form and within the amount the issuer is authorized to issue." -/
/-- How many of the three given warranties are untrue on the facts (P02-P04). 0 if no warranties are given. Does not cover remedies. -/
def warrantiesBreached (c : Case) : Nat :=
  if warrantiesGiven c == 0 then 0
  else
    (if c.certificateGenuine then 0 else 1)
      + (if c.participationWithinAuthority then 0 else 1)
      + (if c.reasonableGroundsFormAndAmount then 0 else 1)

/- (b) "Unless otherwise agreed, a person signing under subdivision (a) does not assume
   responsibility for the validity of the security in other respects." -/
/-- Whether the person assumes responsibility for the validity of the security in respects beyond the three warranties: 1 only if otherwise agreed, else 0 (P05). -/
def assumesOtherValidityResponsibility (c : Case) : Nat :=
  if c.signedAsAuthenticatingAgent && c.agreedToAssumeValidityResponsibility then 1 else 0

#guard warrantiesGiven {} == 3
#guard warrantiesGiven { purchaserHadNoticeOfDefect := true } == 0
#guard warrantiesGiven { purchaserForValue := false } == 0
#guard warrantiesGiven { signedAsAuthenticatingAgent := false } == 0
#guard warrantiesBreached {} == 0
#guard warrantiesBreached { certificateGenuine := false } == 1
#guard warrantiesBreached { certificateGenuine := false, participationWithinAuthority := false } == 2
#guard warrantiesBreached { certificateGenuine := false, participationWithinAuthority := false, reasonableGroundsFormAndAmount := false } == 3
#guard warrantiesBreached { reasonableGroundsFormAndAmount := false } == 1
#guard warrantiesBreached { certificateGenuine := false, purchaserHadNoticeOfDefect := true } == 0
#guard assumesOtherValidityResponsibility {} == 0
#guard assumesOtherValidityResponsibility { agreedToAssumeValidityResponsibility := true } == 1
#guard assumesOtherValidityResponsibility { signedAsAuthenticatingAgent := false, agreedToAssumeValidityResponsibility := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default warranties (P01): signer, purchaser for value, no notice
#guard (warrantiesGiven {} == 3)

-- not signed as agent (P01): only signing trustee/registrar/agent warrants
#guard (warrantiesGiven {signedAsAuthenticatingAgent := false} == 0)

-- not for value (P01): only to purchaser for value
#guard (warrantiesGiven {purchaserForValue := false} == 0)

-- purchaser had notice (P01): only if without notice
#guard (warrantiesGiven {purchaserHadNoticeOfDefect := true} == 0)

-- no breach (P02 P03 P04): all true
#guard (warrantiesBreached {} == 0)

-- not genuine (P02): (a)(1) untrue
#guard (warrantiesBreached {certificateGenuine := false} == 1)

-- outside authority (P03): (a)(2) untrue
#guard (warrantiesBreached {participationWithinAuthority := false} == 1)

-- no reasonable grounds (P04): (a)(3) untrue
#guard (warrantiesBreached {reasonableGroundsFormAndAmount := false} == 1)

-- two breaches (P02 P03): two untrue
#guard (warrantiesBreached {certificateGenuine := false, participationWithinAuthority := false} == 2)

-- three breaches (P02 P03 P04): all untrue
#guard (warrantiesBreached {certificateGenuine := false, participationWithinAuthority := false, reasonableGroundsFormAndAmount := false} == 3)

-- breaches but notice (P01): no warranties given
#guard (warrantiesBreached {purchaserHadNoticeOfDefect := true, certificateGenuine := false, participationWithinAuthority := false, reasonableGroundsFormAndAmount := false} == 0)

-- breach but not for value (P01 P02): no warranties given
#guard (warrantiesBreached {purchaserForValue := false, certificateGenuine := false} == 0)

-- breach but not signer (P01 P02): no warranties given
#guard (warrantiesBreached {signedAsAuthenticatingAgent := false, certificateGenuine := false} == 0)

-- no agreement on other validity (P05): does not assume responsibility unless agreed
#guard (assumesOtherValidityResponsibility {} == 0)

-- agreed to other validity (P05): otherwise agreed
#guard (assumesOtherValidityResponsibility {agreedToAssumeValidityResponsibility := true} == 1)

end CaliforniaLaw.COM.S8208

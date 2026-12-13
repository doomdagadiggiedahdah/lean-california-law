/-!
# Commercial Code § 8114

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** The following rules apply in an action on a certificated security against the issuer:

**P02** (a) Unless specifically denied in the pleadings, each signature on a security certificate or in a necessary endorsement is admitted.

**P03** (b) If the effectiveness of a signature is put in issue, the burden of establishing effectiveness is on the party claiming under the signature, but the signature is presumed to be genuine or authorized.

**P04** (c) If signatures on a security certificate are admitted or established, production of the certificate entitles a holder to recover on it unless the defendant establishes a defense or a defect going to the validity of the security.

**P05** (d) If it is shown that a defense or defect exists, the plaintiff has the burden of establishing that the plaintiff or some person under whom the plaintiff claims is a person against whom the defense or defect cannot be asserted.
-/

/-!
## Choices made where the text is open

- P02 speaks of a signature being "specifically denied", P03 of effectiveness being "put in issue". Are these the same? I treated them as the same.
- P03 puts the burden on the claimant but also says the signature is "presumed to be genuine or authorized". How the presumption and the burden fit together is for a court; the header only has an "established" flag, which I used.
- P04: I read "defendant establishes a defense" as the header's defenseOrDefectShown flag, and P05's burden as the plaintiffEstablishedImmune flag.
- plaintiffEntitledToRecover false means no entitlement under P04-P05, not that the plaintiff loses on other grounds.
-/

/-!
## Points a checker marked as unclear or missing

- Under P03, a denied signature is still 'presumed to be genuine or authorized'. The code treats a denied signature that is not established as failing. That is right only if the presumption is folded into the signaturesEstablished input.
- The model has no field for whether this is an action on a certificated security against the issuer (P01). It is assumed.
-/

namespace CaliforniaLaw.COM.S8114

/-- Facts about an action on a certificated security against the issuer (P01). -/
structure Case where
  /-- Signatures are specifically denied in the pleadings (P02). -/
  signaturesSpecificallyDenied : Bool := false
  /-- Signatures have been established by the party claiming under them, if they were denied (P03). -/
  signaturesEstablished : Bool := false
  /-- The plaintiff produces the certificate and is a holder (P04). -/
  holderProducesCertificate : Bool := false
  /-- The defendant has shown a defense or a defect going to the validity of the security (P04, P05). -/
  defenseOrDefectShown : Bool := false
  /-- The plaintiff has established that the plaintiff, or someone the plaintiff claims under, is a person against whom the defense or defect cannot be asserted (P05). -/
  plaintiffEstablishedImmune : Bool := false
  deriving DecidableEq, Repr

/-- True if the signatures count as admitted or established: not specifically denied (P02) or established after denial (P03). -/
/- P02: "Unless specifically denied in the pleadings, each signature on a security certificate or in a necessary
   endorsement is admitted."
   P03: "If the effectiveness of a signature is put in issue, the burden of establishing effectiveness is on the
   party claiming under the signature, but the signature is presumed to be genuine or authorized."
   Plainest reading: admitted if not denied; if denied, only if established. -/
def signaturesAdmittedOrEstablished (c : Case) : Bool :=
  !c.signaturesSpecificallyDenied || c.signaturesEstablished

/-- True if the plaintiff holder is entitled to recover on the certificate against the issuer under P04 and P05: signatures admitted or established, certificate produced, and either no defense or defect shown, or the plaintiff has established immunity from it. Does NOT cover the amount recovered. -/
/- P04: "If signatures on a security certificate are admitted or established, production of the certificate
   entitles a holder to recover on it unless the defendant establishes a defense or a defect going to the
   validity of the security."
   P05: "If it is shown that a defense or defect exists, the plaintiff has the burden of establishing that the
   plaintiff or some person under whom the plaintiff claims is a person against whom the defense or defect
   cannot be asserted." -/
def plaintiffEntitledToRecover (c : Case) : Bool :=
  signaturesAdmittedOrEstablished c && c.holderProducesCertificate
    && (!c.defenseOrDefectShown || c.plaintiffEstablishedImmune)

#guard signaturesAdmittedOrEstablished {} = true
#guard signaturesAdmittedOrEstablished { signaturesSpecificallyDenied := true } = false
#guard signaturesAdmittedOrEstablished { signaturesSpecificallyDenied := true, signaturesEstablished := true } = true
#guard plaintiffEntitledToRecover {} = false
#guard plaintiffEntitledToRecover { holderProducesCertificate := true } = true
#guard plaintiffEntitledToRecover { holderProducesCertificate := true, signaturesSpecificallyDenied := true } = false
#guard plaintiffEntitledToRecover { holderProducesCertificate := true, signaturesSpecificallyDenied := true, signaturesEstablished := true } = true
#guard plaintiffEntitledToRecover { holderProducesCertificate := true, defenseOrDefectShown := true } = false
#guard plaintiffEntitledToRecover { holderProducesCertificate := true, defenseOrDefectShown := true, plaintiffEstablishedImmune := true } = true
#guard plaintiffEntitledToRecover { defenseOrDefectShown := true, plaintiffEstablishedImmune := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not denied admitted (P02): admitted unless specifically denied
#guard (signaturesAdmittedOrEstablished {} == true)

-- denied not established (P02 P03): denied and not established
#guard (signaturesAdmittedOrEstablished {signaturesSpecificallyDenied := true, signaturesEstablished := false} == false)

-- denied then established (P03): established
#guard (signaturesAdmittedOrEstablished {signaturesSpecificallyDenied := true, signaturesEstablished := true} == true)

-- not denied established flag false (P02): admitted
#guard (signaturesAdmittedOrEstablished {signaturesSpecificallyDenied := false, signaturesEstablished := false} == true)

-- not denied and established (P02): admitted
#guard (signaturesAdmittedOrEstablished {signaturesSpecificallyDenied := false, signaturesEstablished := true} == true)

-- basic recovery (P04): admitted signatures plus production
#guard (plaintiffEntitledToRecover {holderProducesCertificate := true} == true)

-- no production (P04): production of certificate needed
#guard (plaintiffEntitledToRecover {holderProducesCertificate := false} == false)

-- denied not established no recovery (P04): signatures neither admitted nor established
#guard (plaintiffEntitledToRecover {signaturesSpecificallyDenied := true, signaturesEstablished := false, holderProducesCertificate := true} == false)

-- denied established recovery (P03 P04): established signatures plus production
#guard (plaintiffEntitledToRecover {signaturesSpecificallyDenied := true, signaturesEstablished := true, holderProducesCertificate := true} == true)

-- defense shown no immunity (P04 P05): defendant establishes defense
#guard (plaintiffEntitledToRecover {holderProducesCertificate := true, defenseOrDefectShown := true, plaintiffEstablishedImmune := false} == false)

-- defense shown immune (P05): defense cannot be asserted against plaintiff
#guard (plaintiffEntitledToRecover {holderProducesCertificate := true, defenseOrDefectShown := true, plaintiffEstablishedImmune := true} == true)

-- no defense immune flag (P04): no defense shown
#guard (plaintiffEntitledToRecover {holderProducesCertificate := true, defenseOrDefectShown := false, plaintiffEstablishedImmune := true} == true)

-- immune but no production (P04 P05): still needs production
#guard (plaintiffEntitledToRecover {holderProducesCertificate := false, defenseOrDefectShown := true, plaintiffEstablishedImmune := true} == false)

-- denied unestablished with immunity (P04 P05): signatures not established
#guard (plaintiffEntitledToRecover {signaturesSpecificallyDenied := true, signaturesEstablished := false, holderProducesCertificate := true, defenseOrDefectShown := true, plaintiffEstablishedImmune := true} == false)

-- denied established defense not immune (P03 P05): defense shown, no immunity
#guard (plaintiffEntitledToRecover {signaturesSpecificallyDenied := true, signaturesEstablished := true, holderProducesCertificate := true, defenseOrDefectShown := true, plaintiffEstablishedImmune := false} == false)

-- all established immune (P03 P04 P05): all conditions met
#guard (plaintiffEntitledToRecover {signaturesSpecificallyDenied := true, signaturesEstablished := true, holderProducesCertificate := true, defenseOrDefectShown := true, plaintiffEstablishedImmune := true} == true)

end CaliforniaLaw.COM.S8114

/-!
# Code of Civil Procedure § 1161.4

Status: **passed**

## The law

Stats. 2017, Ch. 489, Sec. 8 (AB 291, 2017-18 session). In force from 2018-01-01.

**P01** (a) A landlord shall not cause a tenant or occupant to quit involuntarily or bring an action to recover possession because of the immigration or citizenship status of a tenant, occupant, or other person known to the landlord to be associated with a tenant or occupant, unless the landlord is complying with any legal obligation under any federal government program that provides for rent limitations or rental assistance to a qualified tenant.

**P02** (b) In an unlawful detainer action, a tenant or occupant may raise, as an affirmative defense, that the landlord violated subdivision (a).

**P03** (c) It is a rebuttable presumption that a tenant or occupant has established an affirmative defense under this section in an unlawful detainer action if the landlord did both of the following:

**P04** (1) Approved the tenant or occupant to take possession of the unit before filing the unlawful detainer action.

**P05** (2) Included in the unlawful detainer action a claim based on one of the following:

**P06** (A) The failure at any time of a previously approved tenant or occupant to provide a valid social security number.

**P07** (B) The failure at any time of a previously approved tenant or occupant to provide information required to obtain a consumer credit report under Section 1785.11 of the Civil Code.

**P08** (C) The failure at any time of a previously approved tenant or occupant to provide a form of identification deemed acceptable by the landlord.

**P09** (d) This section does not create a rebuttable presumption that a tenant or occupant has established an affirmative defense under this section if a landlord has requested the information described in paragraph (2) of subdivision (c) for the purpose of complying with any legal obligation under any federal government program that provides for rent limitations or rental assistance to a qualified tenant, or any other federal law, or a subpoena, warrant, or other order issued by a court.

**P10** (e) The rebuttable presumption in this section does not limit paragraph (2) of subdivision (c) of Section 1940.3 of the Civil Code.

**P11** (f) No affirmative defense is established under subdivision (b) if a landlord files an unlawful detainer action for the purpose of complying with any legal obligation under any federal government program that provides for rent limitations or rental assistance to a qualified tenant.

**P12** (g) For purposes of this section, “immigration or citizenship status” includes a perception that the person has a particular immigration status or citizenship status, or that the person is associated with a person who has, or is perceived to have, a particular immigration status or citizenship status.
-/

/-!
## Choices made where the text is open

- Subdivision (f) says no defense is "established" if the action was filed to comply with a federal program. I treat that as making the defense unavailable (the header says "barred by (f)"). Is it only a bar on success, with the tenant still free to raise it?
- Should (f) also switch off the presumption in (c)? I applied only (d) to the presumption, as the header describes, so the presumption can be true while the defense is barred by (f).
- (a)'s federal-program exception and (f) overlap: (a) turns on whether the landlord "is complying" and (f) on the purpose of filing. I kept them as two separate facts.
- Does the presumption in (c) require that the landlord actually acted because of immigration status? I did not require it, since (c) lists only two conditions.
- (d) refers to information "described in paragraph (2) of subdivision (c)". I treat the single header field requestedForLegalCompliance as covering all three kinds of claim.
- (e) refers to Civil Code 1940.3(c)(2), which is not in this section's text, so it is not modelled.
- Does defenseAvailable need the landlord to have violated (a)? I read "may raise" as not needing proof of violation, since that is the merits.
- P02: whether the defense is "available" when the facts show no violation of (a) (e.g. landlord not acting because of status), since (b) only lets the tenant raise it.
- P03/P11: whether the presumption still applies when the action was filed to comply with a federal program (f) but the information was not requested for compliance (d).
-/

/-!
## Points a checker marked as unclear or missing

- P11 (f) is applied in defenseAvailable and not in presumptionApplies, so a presumption can be reported even where (f) means no defense is established. The two functions answer different questions (presumption under (c)/(d) vs. defense not barred under (f)), so this is a fair split.
- defenseAvailable models 'may raise' under (b) together with the (f) bar, and doesn't require an actual (a) violation. That fits 'may raise as an affirmative defense'.
-/

namespace CaliforniaLaw.CCP.S1161_4

/-- A landlord's eviction action or conduct and the tenant's defense. -/
structure Case where
  /-- True if the landlord caused the tenant/occupant to quit involuntarily or brought an action to recover possession (P01). -/
  landlordActed : Bool := false
  /-- True if the reason is the immigration or citizenship status of a tenant, occupant, or person known to the landlord to be associated with them, including perceived status (P01, P12). -/
  becauseOfImmigrationStatus : Bool := false
  /-- True if the landlord is complying with a legal obligation under a federal program providing rent limitations or rental assistance to a qualified tenant (P01). -/
  complyingWithFederalRentProgram : Bool := false
  /-- True if an unlawful detainer action was filed (P02). -/
  isUnlawfulDetainer : Bool := false
  /-- True if the landlord approved the tenant/occupant to take possession before filing (P04). -/
  approvedBeforeFiling : Bool := false
  /-- True if the action includes a claim based on failure to provide a valid social security number (P06). -/
  claimNoSSN : Bool := false
  /-- True if the action includes a claim based on failure to provide information needed for a consumer credit report under Civil Code 1785.11 (P07). -/
  claimNoCreditReportInfo : Bool := false
  /-- True if the action includes a claim based on failure to provide a form of identification the landlord deems acceptable (P08). -/
  claimNoAcceptableId : Bool := false
  /-- True if the landlord requested that information to comply with a federal rent/assistance program, other federal law, or a subpoena, warrant or court order (P09). -/
  requestedForLegalCompliance : Bool := false
  /-- True if the landlord filed the action to comply with a legal obligation under a federal rent-limitation or rental-assistance program (P11). -/
  filedToComplyWithFederalProgram : Bool := false
  deriving DecidableEq, Repr

/-- True if the landlord's act violates subdivision (a) (P01). -/
/- "A landlord shall not cause a tenant or occupant to quit involuntarily or bring an action to recover possession because of the immigration or citizenship status of a tenant, occupant, or other person known to the landlord to be associated with a tenant or occupant, unless the landlord is complying with any legal obligation under any federal government program ..." -/
def violatesSubdivisionA (c : Case) : Bool :=
  c.landlordActed && c.becauseOfImmigrationStatus && !c.complyingWithFederalRentProgram

/-- True if the tenant is presumed (rebuttably) to have established the affirmative defense under (c) and (d). Does NOT decide whether the defense is actually established or rebutted. -/
/- "(c) It is a rebuttable presumption ... in an unlawful detainer action if the landlord did both of the following: (1) Approved the tenant or occupant to take possession of the unit before filing the unlawful detainer action. (2) Included in the unlawful detainer action a claim based on one of the following: (A) ... valid social security number. (B) ... information required to obtain a consumer credit report ... (C) ... a form of identification deemed acceptable by the landlord.
   (d) This section does not create a rebuttable presumption ... if a landlord has requested the information described in paragraph (2) of subdivision (c) for the purpose of complying with any legal obligation under any federal government program ..., or any other federal law, or a subpoena, warrant, or other order issued by a court."
   Subdivision (f) is NOT applied here; it is applied in defenseAvailable (see the open points above). -/
def presumptionApplies (c : Case) : Bool :=
  c.isUnlawfulDetainer && c.approvedBeforeFiling
    && (c.claimNoSSN || c.claimNoCreditReportInfo || c.claimNoAcceptableId)
    && !c.requestedForLegalCompliance

/-- True if the affirmative defense is available to raise under (b) and not barred by (f). Does NOT cover whether it succeeds. -/
/- "(b) In an unlawful detainer action, a tenant or occupant may raise, as an affirmative defense, that the landlord violated subdivision (a).
   (f) No affirmative defense is established under subdivision (b) if a landlord files an unlawful detainer action for the purpose of complying with any legal obligation under any federal government program ..." -/
def defenseAvailable (c : Case) : Bool :=
  c.isUnlawfulDetainer && !c.filedToComplyWithFederalProgram

#guard violatesSubdivisionA { landlordActed := true, becauseOfImmigrationStatus := true }
#guard !violatesSubdivisionA { landlordActed := true, becauseOfImmigrationStatus := true, complyingWithFederalRentProgram := true }
#guard !violatesSubdivisionA { landlordActed := true }
#guard !violatesSubdivisionA { becauseOfImmigrationStatus := true }
#guard presumptionApplies { isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoSSN := true }
#guard presumptionApplies { isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoCreditReportInfo := true }
#guard presumptionApplies { isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoAcceptableId := true }
#guard !presumptionApplies { isUnlawfulDetainer := true, claimNoSSN := true }
#guard !presumptionApplies { isUnlawfulDetainer := true, approvedBeforeFiling := true }
#guard !presumptionApplies { isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoSSN := true, requestedForLegalCompliance := true }
#guard !presumptionApplies { approvedBeforeFiling := true, claimNoSSN := true }
#guard defenseAvailable { isUnlawfulDetainer := true }
#guard !defenseAvailable { isUnlawfulDetainer := true, filedToComplyWithFederalProgram := true }
#guard !defenseAvailable {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- evicts for status (P01): prohibited
#guard (violatesSubdivisionA {landlordActed := true, becauseOfImmigrationStatus := true} == true)

-- status but federal program compliance (P01): unless complying with federal program
#guard (violatesSubdivisionA {landlordActed := true, becauseOfImmigrationStatus := true, complyingWithFederalRentProgram := true} == false)

-- acted for other reason (P01): not because of status
#guard (violatesSubdivisionA {landlordActed := true} == false)

-- no action (P01): landlord did not act
#guard (violatesSubdivisionA {becauseOfImmigrationStatus := true} == false)

-- presumption SSN (P03 P04 P06): approved + SSN claim
#guard (presumptionApplies {isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoSSN := true} == true)

-- presumption credit info (P03 P04 P07): approved + credit report claim
#guard (presumptionApplies {isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoCreditReportInfo := true} == true)

-- presumption ID (P03 P04 P08): approved + ID claim
#guard (presumptionApplies {isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoAcceptableId := true} == true)

-- no qualifying claim (P03 P05): needs both (1) and (2)
#guard (presumptionApplies {isUnlawfulDetainer := true, approvedBeforeFiling := true} == false)

-- not approved (P03 P04): needs prior approval
#guard (presumptionApplies {isUnlawfulDetainer := true, claimNoSSN := true} == false)

-- requested for legal compliance (P09): (d) no presumption
#guard (presumptionApplies {isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoSSN := true, requestedForLegalCompliance := true} == false)

-- not an unlawful detainer (P03): presumption is in an unlawful detainer action
#guard (presumptionApplies {approvedBeforeFiling := true, claimNoSSN := true} == false)

-- all three claims (P03 P05): one or more claims suffices
#guard (presumptionApplies {isUnlawfulDetainer := true, approvedBeforeFiling := true, claimNoSSN := true, claimNoCreditReportInfo := true, claimNoAcceptableId := true} == true)

-- defense available in UD (P02): (b)
#guard (defenseAvailable {landlordActed := true, becauseOfImmigrationStatus := true, isUnlawfulDetainer := true} == true)

-- defense barred filed for federal program (P02 P11): (f)
#guard (defenseAvailable {landlordActed := true, becauseOfImmigrationStatus := true, isUnlawfulDetainer := true, filedToComplyWithFederalProgram := true} == false)

-- no UD action (P02): defense raised in unlawful detainer action
#guard (defenseAvailable {landlordActed := true, becauseOfImmigrationStatus := true} == false)

end CaliforniaLaw.CCP.S1161_4

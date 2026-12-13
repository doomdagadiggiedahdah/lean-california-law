/-!
# Business and Professions Code § 17550.24

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 14.5 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** (a) The Attorney General or his or her delegate shall issue a separate registration number to each registrant whose registration is accepted.

**P02** That registration number shall be valid for the period specified in subdivision (b) of Section 17550.20, unless revoked or suspended by the Attorney General or his or her delegate.

**P03** Grounds for suspension or revocation include material misrepresentation in a registration application, or a failure to amend a registration as provided in subdivision (c) of Section 17550.20.

**P04** (b) Any registration issued to a seller of travel who is required to comply with the provisions of Section 17550.15 shall set forth the number and location of the required trust account.

**P05** (c) Any registration issued to a seller of travel who has complied with the requirements of subdivision (b) of Section 17550.23 shall state that the seller of travel claims an exemption from the requirements of Section 17550.15 pursuant to subdivision (b) of Section 17550.16.

**P06** (d) Any registration issued to a seller of travel who has complied with the requirements of subdivision (c) of Section 17550.23 shall state that the seller of travel claims an exemption from the requirements of Section 17550.15 pursuant to subdivision (c) of Section 17550.16.

**P07** (e) A registered seller
of travel shall display a copy of its current registration certificate in a manner and place easily accessible to the public, in each location in which the seller of travel conducts its business, and shall provide a copy of its current registration upon request to any other registered seller of travel from whom it receives passenger funds in payment for transportation or travel services.

**P08** (f) The registration number of the seller of travel shall be clearly and conspicuously displayed on all advertising materials offering for sale or soliciting the purchase of any air or sea transportation or travel services, including, but not limited to, any writings, or promotional materials of any kind which are advertised, displayed, or disseminated in any manner to any persons in California, or from California to any person elsewhere.

**P09** A registered seller of travel that does business in California from one or more locations in California and that meets the
requirements of paragraph (16) of subdivision (e) of Section 17511.1 shall display its registration number only on advertising materials that are produced or placed by its business locations within California or that make reference to specific business locations offering air or sea transportation or travel services.

**P10** Wherever seller of travel, registered seller of travel, or similar terms are used in any advertising materials, they shall be accompanied by a statement which discloses, at least as prominently, that “registration as a seller of travel does not constitute approval by the State of California.”
-/

/-!
## Choices made where the text is open

- If a seller has complied with both 17550.23(b) and (c), which exemption statement must the registration carry? I chose subdivision (b) first.
- P10 says "similar terms" are covered; what counts as similar is left to a court. I use the fact adUsesSellerOfTravelTerm.
- Does the P10 statement duty apply to sellers who are not registered? I read it as applying to any advertising that uses the term, registered or not.
- P08/P09 number display: I require the seller to be registered. For P09 I read "only on" as: display is required only when the ad is produced or placed by California locations or references specific locations.
- Header may be missing a fact: whether the trust-account number/location are actually known; not needed for the rules.
- Seller that complied with both 17550.23(b) and (c): the single result type cannot express both statements.
- Whether an unregistered seller (no registration number) must show a number on advertising under P08.
- Whether the P10 statement is required on material that uses the term but is not "covered advertising" as defined for P08.
-/

/-!
## Points a checker marked as unclear or missing

- P08 display of the registration number is limited to registered sellers. An unregistered seller has no number, so this is a fair reading.
- P05 and P06 are cumulative. A seller that complied with both 17550.23(b) and (c) would have to state both exemptions, but ExemptionStatement can return only one, and the code returns subdivB. The result type cannot express the answer the words require.
- P01-P03 (number issuance, validity, suspension and revocation grounds) and P07 (certificate display, giving a copy on request) are not modelled.
-/

namespace CaliforniaLaw.BPC.S17550_24

/-- Which exemption statement a registration must carry (P05, P06). -/
inductive ExemptionStatement where
  /-- No exemption statement required. -/
  | none
  /-- Must state exemption claimed under subdivision (b) of Section 17550.16 (P05). -/
  | subdivB
  /-- Must state exemption claimed under subdivision (c) of Section 17550.16 (P06). -/
  | subdivC
  deriving DecidableEq, Repr

/-- Facts about one seller of travel and one registration / advertising item. -/
structure Case where
  /-- The seller of travel is a registered seller of travel (P07-P10). -/
  isRegistered : Bool := false
  /-- The seller is required to comply with Section 17550.15 (trust account) (P04). -/
  requiredToComplyWith17550_15 : Bool := false
  /-- The seller has complied with subdivision (b) of Section 17550.23 (P05). -/
  compliedWith17550_23b : Bool := false
  /-- The seller has complied with subdivision (c) of Section 17550.23 (P06). -/
  compliedWith17550_23c : Bool := false
  /-- The material is advertising offering for sale or soliciting purchase of air or sea transportation or travel services, disseminated to persons in California or from California to anyone elsewhere (P08). -/
  isCoveredAdvertising : Bool := false
  /-- The seller does business in California from one or more California locations (P09). -/
  doesBusinessFromCaliforniaLocations : Bool := false
  /-- The seller meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1 (P09). -/
  meets17511_1_e16 : Bool := false
  /-- The advertising material is produced or placed by the seller's business locations within California (P09). -/
  adProducedOrPlacedByCaliforniaLocations : Bool := false
  /-- The advertising material refers to specific business locations offering air or sea transportation or travel services (P09). -/
  adReferencesSpecificLocations : Bool := false
  /-- The advertising material uses the term "seller of travel", "registered seller of travel" or a similar term (P10). -/
  adUsesSellerOfTravelTerm : Bool := false
  deriving DecidableEq, Repr

/-- Must the registration set forth the number and location of the trust account? (P04). Does not cover validity period or revocation. -/
/- "(b) Any registration issued to a seller of travel who is required to comply with the
   provisions of Section 17550.15 shall set forth the number and location of the required trust account." -/
def registrationMustStateTrustAccount (c : Case) : Bool :=
  c.requiredToComplyWith17550_15

/-- Which exemption statement the registration must contain (P05, P06). Does not cover whether the exemption is actually valid. -/
/- "(c) Any registration issued to a seller of travel who has complied with the requirements of
   subdivision (b) of Section 17550.23 shall state that the seller of travel claims an exemption ...
   pursuant to subdivision (b) of Section 17550.16."
   "(d) ... subdivision (c) of Section 17550.23 ... pursuant to subdivision (c) of Section 17550.16."
   Unclear if both were complied with: plainest reading chosen, (b) takes precedence (see the open points above). -/
def requiredExemptionStatement (c : Case) : ExemptionStatement :=
  if c.compliedWith17550_23b then ExemptionStatement.subdivB
  else if c.compliedWith17550_23c then ExemptionStatement.subdivC
  else ExemptionStatement.none

/-- Must the registration number be displayed on this advertising material? (P08, P09). Does not cover how conspicuously. -/
/- "(f) The registration number of the seller of travel shall be clearly and conspicuously displayed on all
   advertising materials offering for sale or soliciting the purchase of any air or sea transportation or travel services ..."
   "A registered seller of travel that does business in California from one or more locations in California and
   that meets the requirements of paragraph (16) of subdivision (e) of Section 17511.1 shall display its registration
   number only on advertising materials that are produced or placed by its business locations within California or
   that make reference to specific business locations ..." -/
def adMustShowRegistrationNumber (c : Case) : Bool :=
  if c.isRegistered && c.isCoveredAdvertising then
    if c.doesBusinessFromCaliforniaLocations && c.meets17511_1_e16 then
      c.adProducedOrPlacedByCaliforniaLocations || c.adReferencesSpecificLocations
    else true
  else false

/-- Must the advertising carry the statement "registration as a seller of travel does not constitute approval by the State of California"? (P10). -/
/- "Wherever seller of travel, registered seller of travel, or similar terms are used in any advertising
   materials, they shall be accompanied by a statement which discloses, at least as prominently, that
   'registration as a seller of travel does not constitute approval by the State of California.'"
   Applies whether or not the seller is registered (see the open points above). -/
def adMustCarryNotApprovedStatement (c : Case) : Bool :=
  c.adUsesSellerOfTravelTerm

#guard registrationMustStateTrustAccount { requiredToComplyWith17550_15 := true } = true
#guard registrationMustStateTrustAccount {} = false
#guard requiredExemptionStatement { compliedWith17550_23b := true } = ExemptionStatement.subdivB
#guard requiredExemptionStatement { compliedWith17550_23c := true } = ExemptionStatement.subdivC
#guard requiredExemptionStatement {} = ExemptionStatement.none
#guard adMustShowRegistrationNumber { isRegistered := true, isCoveredAdvertising := true } = true
#guard adMustShowRegistrationNumber { isCoveredAdvertising := true } = false
#guard adMustShowRegistrationNumber { isRegistered := true } = false
#guard adMustShowRegistrationNumber { isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := true } = false
#guard adMustShowRegistrationNumber { isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := true, adReferencesSpecificLocations := true } = true
#guard adMustShowRegistrationNumber { isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := true, adProducedOrPlacedByCaliforniaLocations := true } = true
#guard adMustShowRegistrationNumber { isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true } = true
#guard adMustCarryNotApprovedStatement { adUsesSellerOfTravelTerm := true } = true
#guard adMustCarryNotApprovedStatement {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- trust account required (P04): must set forth number and location of trust account
#guard (registrationMustStateTrustAccount {requiredToComplyWith17550_15 := true} == true)

-- trust account not required (P04): not required to comply with 17550.15
#guard (registrationMustStateTrustAccount {requiredToComplyWith17550_15 := false} == false)

-- exemption statement (b) (P05): complied with 17550.23(b)
#guard (decide (requiredExemptionStatement {compliedWith17550_23b := true} = ExemptionStatement.subdivB))

-- exemption statement (c) (P06): complied with 17550.23(c)
#guard (decide (requiredExemptionStatement {compliedWith17550_23c := true} = ExemptionStatement.subdivC))

-- no exemption statement (P05 P06): complied with neither
#guard (decide (requiredExemptionStatement {} = ExemptionStatement.none))

-- ordinary covered ad shows number (P08): number on all advertising materials
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := true} == true)

-- not covered advertising (P08): not advertising offering travel services
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := false} == false)

-- P09 seller, ad not from CA location and no specific location (P09): shall display only on ads produced by CA locations or referencing specific locations
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := true, adProducedOrPlacedByCaliforniaLocations := false, adReferencesSpecificLocations := false} == false)

-- P09 seller, ad produced by CA location (P09): produced or placed by CA business location
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := true, adProducedOrPlacedByCaliforniaLocations := true} == true)

-- P09 seller, ad references specific locations (P09): makes reference to specific business locations
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := true, adReferencesSpecificLocations := true} == true)

-- meets 17511.1 but no CA locations (P08 P09): P09 needs both conditions; general rule applies
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := false, meets17511_1_e16 := true} == true)

-- CA locations but not meeting 17511.1 (P08 P09): P09 needs both conditions; general rule applies
#guard (adMustShowRegistrationNumber {isRegistered := true, isCoveredAdvertising := true, doesBusinessFromCaliforniaLocations := true, meets17511_1_e16 := false} == true)

-- ad uses seller of travel term (P10): term used in advertising
#guard (adMustCarryNotApprovedStatement {isRegistered := true, isCoveredAdvertising := true, adUsesSellerOfTravelTerm := true} == true)

-- ad does not use term (P10): statement only wherever the terms are used
#guard (adMustCarryNotApprovedStatement {isRegistered := true, isCoveredAdvertising := true, adUsesSellerOfTravelTerm := false} == false)

end CaliforniaLaw.BPC.S17550_24

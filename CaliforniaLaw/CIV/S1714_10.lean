/-!
# Civil Code § 1714.10

Status: **passed**

## The law

Stats. 2000, Ch. 472, Sec. 2 (AB 2069, 1999-00 session). In force from 2001-01-01.

**P01** (a) No cause of action against an attorney for a civil conspiracy with his or her client arising from any attempt to contest or compromise a claim or dispute, and which is based upon the attorney’s representation of the client, shall be included in a complaint or other pleading unless the court enters an order allowing the pleading that includes the claim for civil conspiracy to be filed after the court determines that the party seeking to file the pleading has established that there is a reasonable probability that the party will prevail
in the action.

**P02** The court may allow the filing of a pleading claiming liability based upon such a civil conspiracy following the filing of a verified petition therefor accompanied by the proposed pleading and supporting affidavits stating the facts upon which the liability is based.

**P03** The court shall order service of the petition upon the party against whom the action is proposed to be filed and permit that party to submit opposing affidavits prior to making its determination.

**P04** The filing of the petition, proposed pleading, and accompanying affidavits shall toll the running of any applicable statute of limitations until the final determination of the matter, which ruling, if favorable to the petitioning party, shall permit the proposed pleading to be filed.

**P05** (b) Failure to obtain a court order where required by subdivision (a) shall be a defense to any action for civil conspiracy filed in violation thereof.

**P06** The defense shall be raised by the
attorney charged with civil conspiracy upon that attorney’s first appearance by demurrer, motion to strike, or such other motion or application as may be appropriate.

**P07** Failure to timely raise the defense shall constitute a waiver thereof.

**P08** (c) This section shall not apply to a cause of action against an attorney for a civil conspiracy with his or her client, where (1) the attorney has an independent legal duty to the plaintiff, or (2) the attorney’s acts go beyond the performance of a professional duty to serve the client and involve a conspiracy to violate a legal duty in furtherance of the attorney’s financial gain.

**P09** (d) This section establishes a special proceeding of a civil nature.

**P10** Any order made under subdivision (a), (b), or (c) which determines the rights of a petitioner or an attorney against whom a pleading has been or is proposed to be filed, shall be appealable as a final
judgment in a civil action.

**P11** (e) Subdivision (d) does not constitute a change in, but is declaratory of, the existing law.
-/

/-!
## Choices made where the text is open

- Subdivision (c) exceptions: read as either one alone removes the order requirement ("or"), as the header's two flags suggest.
- "First appearance" for the defense is taken as the single flag defenseRaisedAtFirstAppearance; whether a later-raised defense can ever be timely is left to a court.
- The defense is modelled only when the claim is included in a pleading without an order; whether an order obtained after filing cures it is not stated.
-/

namespace CaliforniaLaw.CIV.S1714_10

/-- Facts about a civil conspiracy claim against an attorney (Civ. Code 1714.10). -/
structure Case where
  /-- The claim is for civil conspiracy by an attorney with the attorney's client (P01). -/
  isAttorneyClientConspiracy : Bool := false
  /-- The claim arises from an attempt to contest or compromise a claim or dispute, and is based on the attorney's representation of the client (P01). -/
  arisesFromRepresentation : Bool := false
  /-- The attorney has an independent legal duty to the plaintiff (P08). -/
  independentLegalDuty : Bool := false
  /-- The attorney's acts go beyond performing a professional duty to serve the client and involve a conspiracy to violate a legal duty in furtherance of the attorney's financial gain (P08). -/
  beyondProfessionalDutyForGain : Bool := false
  /-- The court entered an order allowing the pleading with the conspiracy claim to be filed, before it was filed (P01). -/
  courtOrderObtained : Bool := false
  /-- The claim was included in a pleading (filed in violation if the order was required and not obtained) (P05). -/
  claimIncludedInPleading : Bool := true
  /-- The attorney raised the defense on the attorney's first appearance by demurrer, motion to strike, or other appropriate motion (P06, P07). -/
  defenseRaisedAtFirstAppearance : Bool := false
  deriving DecidableEq, Repr

/-- Whether a court order was required before the conspiracy claim could be included in a pleading (P01, P08): the claim is an attorney-client conspiracy arising from the representation, and neither exception in subdivision (c) applies. -/
-- (a) "No cause of action against an attorney for a civil conspiracy with his or her client arising from any attempt to contest or compromise a claim or dispute, and which is based upon the attorney's representation of the client, shall be included in a complaint or other pleading unless the court enters an order"
-- (c) "This section shall not apply ... where (1) the attorney has an independent legal duty to the plaintiff, or (2) the attorney's acts go beyond ... financial gain."
-- Either exception alone removes the requirement ("or").
def courtOrderRequired (c : Case) : Bool :=
  c.isAttorneyClientConspiracy && c.arisesFromRepresentation &&
    !(c.independentLegalDuty || c.beyondProfessionalDutyForGain)

/-- Whether the attorney has a successful defense to the conspiracy action for failure to obtain the required order (P05-P07): order required, claim included, no order obtained, and defense timely raised. Does NOT cover the merits, tolling, or appealability. -/
-- (b) "Failure to obtain a court order where required by subdivision (a) shall be a defense to any action for civil conspiracy filed in violation thereof."
-- "Failure to timely raise the defense shall constitute a waiver thereof."
def failureToObtainOrderDefenseAvailable (c : Case) : Bool :=
  courtOrderRequired c && c.claimIncludedInPleading && !c.courtOrderObtained &&
    c.defenseRaisedAtFirstAppearance

#guard courtOrderRequired { isAttorneyClientConspiracy := true, arisesFromRepresentation := true } = true
#guard courtOrderRequired { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, independentLegalDuty := true } = false
#guard courtOrderRequired { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, beyondProfessionalDutyForGain := true } = false
#guard courtOrderRequired { isAttorneyClientConspiracy := true, arisesFromRepresentation := false } = false
#guard courtOrderRequired { isAttorneyClientConspiracy := false, arisesFromRepresentation := true } = false
#guard failureToObtainOrderDefenseAvailable { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, defenseRaisedAtFirstAppearance := true } = true
#guard failureToObtainOrderDefenseAvailable { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, defenseRaisedAtFirstAppearance := false } = false
#guard failureToObtainOrderDefenseAvailable { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, courtOrderObtained := true, defenseRaisedAtFirstAppearance := true } = false
#guard failureToObtainOrderDefenseAvailable { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, independentLegalDuty := true, defenseRaisedAtFirstAppearance := true } = false
#guard failureToObtainOrderDefenseAvailable { isAttorneyClientConspiracy := true, arisesFromRepresentation := true, claimIncludedInPleading := false, defenseRaisedAtFirstAppearance := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic covered claim needs order (P01): attorney-client conspiracy from representation, no exception
#guard (courtOrderRequired {isAttorneyClientConspiracy := true, arisesFromRepresentation := true} == true)

-- not attorney-client conspiracy (P01): P01 only covers conspiracy with client
#guard (courtOrderRequired {isAttorneyClientConspiracy := false, arisesFromRepresentation := true} == false)

-- not arising from representation (P01): P01 requires arising from contesting/compromising and based on representation
#guard (courtOrderRequired {isAttorneyClientConspiracy := true, arisesFromRepresentation := false} == false)

-- neither element (P01): no covered claim
#guard (courtOrderRequired {} == false)

-- independent duty exception (P01 P08): P08(1) section does not apply
#guard (courtOrderRequired {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, independentLegalDuty := true} == false)

-- beyond duty for gain exception (P01 P08): P08(2) section does not apply
#guard (courtOrderRequired {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, beyondProfessionalDutyForGain := true} == false)

-- both exceptions (P08): either exception suffices
#guard (courtOrderRequired {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, independentLegalDuty := true, beyondProfessionalDutyForGain := true} == false)

-- order obtained does not change requirement (P01): requirement exists regardless of whether it was met
#guard (courtOrderRequired {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, courtOrderObtained := true} == true)

-- defense available, all elements (P05 P06): order required, not obtained, claim filed, defense timely raised
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, defenseRaisedAtFirstAppearance := true} == true)

-- defense waived if not timely raised (P05 P06 P07): failure to timely raise is waiver
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, defenseRaisedAtFirstAppearance := false} == false)

-- no defense when order obtained (P05): no failure to obtain order
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, courtOrderObtained := true, defenseRaisedAtFirstAppearance := true} == false)

-- no defense when order not required (independent duty) (P05 P08): defense only where order required by (a); section does not apply
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, independentLegalDuty := true, defenseRaisedAtFirstAppearance := true} == false)

-- no defense when order not required (gain) (P05 P08): exception (c)(2)
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, beyondProfessionalDutyForGain := true, defenseRaisedAtFirstAppearance := true} == false)

-- no defense when claim not included (P05): no action filed in violation
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, claimIncludedInPleading := false, defenseRaisedAtFirstAppearance := true} == false)

-- no defense for non-client conspiracy (P01 P05): order not required
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := false, arisesFromRepresentation := true, defenseRaisedAtFirstAppearance := true} == false)

-- no defense, not raised and order obtained (P05 P07): neither condition met
#guard (failureToObtainOrderDefenseAvailable {isAttorneyClientConspiracy := true, arisesFromRepresentation := true, courtOrderObtained := true} == false)

end CaliforniaLaw.CIV.S1714_10

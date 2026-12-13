/-!
# Civil Code § 1714.45

Status: **passed**

## The law

Stats. 1998, Ch. 485, Sec. 38 (AB 2803, 1997-98 session). In force from 1999-01-01.

**P01** (a) In a product liability action, a manufacturer or seller shall not be liable if both of the following apply:

**P02** (1) The product is inherently unsafe and the product is known to be unsafe by the ordinary consumer who consumes the product with the ordinary knowledge common to the community.

**P03** (2) The product is a common consumer product intended for personal consumption, such as sugar, castor oil, alcohol, and
butter, as identified in comment i to Section 402A of the Restatement (Second) of Torts.

**P04** (b) This section does not exempt the manufacture or sale of tobacco products by tobacco manufacturers and their successors in interest from product liability actions, but does exempt the sale or distribution of tobacco products by any other person, including, but not limited to, retailers or distributors.

**P05** (c) For purposes of this section, the term “product liability action” means any action for injury or death caused by a product, except that the term does not include an action based on a manufacturing defect or breach of an express warranty.

**P06** (d) This section is intended to be declarative of and does not alter or amend existing California law, including Cronin v.

**P07** J.B.E. Olson Corp. (1972), 8 Cal. 3d 121, and shall apply to all
product liability actions pending on, or commenced after, January 1, 1988.

**P08** (e) This section does not apply to, and never applied to, an action brought by a public entity to recover the value of benefits provided to individuals injured by a tobacco-related illness caused by the tortious conduct of a tobacco company or its successor in interest, including, but not limited to, an action brought pursuant to Section 14124.71 of the Welfare and Institutions Code.

**P09** In the action brought by a public entity, the fact that the injured individual’s claim against the defendant may be barred by a prior version of this section shall not be a defense.

**P10** This subdivision does not constitute a change in, but is declaratory of, existing law relating to tobacco products.

**P11** (f) It is the intention of the Legislature in enacting the amendments to subdivisions (a) and (b) of this section adopted at the
1997–98 Regular Session to declare that there exists no statutory bar to tobacco-related personal injury, wrongful death, or other tort claims against tobacco manufacturers and their successors in interest by California smokers or others who have suffered or incurred injuries, damages, or costs arising from the promotion, marketing, sale, or consumption of tobacco products.

**P12** It is also the intention of the Legislature to clarify that those claims that were or are brought shall be determined on their merits, without the imposition of any claim of statutory bar or categorical defense.

**P13** (g) This section shall not be construed to grant immunity to a tobacco industry research organization.
-/

/-!
## Choices made where the text is open

- (b) says the section "does exempt the sale or distribution of tobacco products by any other person". Plainest reading used: other tobacco sellers still must meet (a)(1) and (a)(2) to be barred. Another reading is that they are always exempt. A person must decide.
- (d) says the section applies to actions pending on, or commenced after, January 1, 1988, but is in force from 1999 and says it is "declaratory" of existing law. Used: if the action is not in that period, no bar. Confirm.
- Does a research organization (g) get no immunity at all, or just none "by this section"? Used: never barred under this section.
- What counts as "inherently unsafe", "ordinary knowledge common to the community", and "common consumer product" (comment i to 402A) is left to a court; each is one yes/no header field.
- A manufacturer of a tobacco product sold by a seller who is also the manufacturer: which Defendant value applies is left to the caller.
- Header gap: no field for whether the defendant is a "manufacturer or seller" at all (for example a distributor of a non-tobacco product). Not changed.
- An action neither pending on nor commenced after January 1, 1988 (field false): P07 says the section "shall apply" to later actions, but P06 says it is declarative of existing law, so whether liability would still be barred for earlier actions is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says the section 'does exempt' sale or distribution of tobacco by other persons. The code still requires (a)(1) and (a)(2) for those sellers. Since (b) qualifies the exemption in (a), this is a fair reading.
- P04 withholds the exemption only for 'the manufacture or sale of tobacco products' by tobacco manufacturers. Defendant.tobaccoManufacturer is denied immunity for every product, so a tobacco manufacturer sued over a non-tobacco common consumer product (e.g. butter) cannot be represented as covered. The facts have no field for whether the product is a tobacco product.
-/

namespace CaliforniaLaw.CIV.S1714_45

/-- Who the defendant is (P01, P04, P08, P13). -/
inductive Defendant where
  /-- A tobacco manufacturer or its successor in interest (P04). -/
  | tobaccoManufacturer
  /-- A seller or distributor of tobacco products other than a tobacco manufacturer, such as a retailer or distributor (P04). -/
  | otherTobaccoSeller
  /-- A tobacco industry research organization (P13). -/
  | tobaccoResearchOrg
  /-- A manufacturer or seller of a non-tobacco product. -/
  | nonTobaccoManufacturerOrSeller
  deriving DecidableEq, Repr

/-- Facts about a product liability action (CIV 1714.45, in force from 1999-01-01). -/
structure Case where
  /-- The action is for injury or death caused by a product (P05). -/
  actionForInjuryOrDeathByProduct : Bool := true
  /-- The action is based on a manufacturing defect (P05). -/
  basedOnManufacturingDefect : Bool := false
  /-- The action is based on breach of an express warranty (P05). -/
  basedOnExpressWarranty : Bool := false
  /-- The action was pending on, or commenced after, January 1, 1988 (P07). -/
  pendingOrCommencedOnOrAfter1988 : Bool := true
  /-- The defendant (P04, P13). -/
  defendant : Defendant := Defendant.nonTobaccoManufacturerOrSeller
  /-- The product is inherently unsafe (P02). -/
  productInherentlyUnsafe : Bool := false
  /-- The product is known to be unsafe by the ordinary consumer with the ordinary knowledge common to the community (P02). -/
  knownUnsafeByOrdinaryConsumer : Bool := false
  /-- The product is a common consumer product intended for personal consumption, such as sugar, castor oil, alcohol or butter (comment i to Restatement (Second) of Torts 402A) (P03). One yes/no field; that comment is left to another source. -/
  commonConsumerProductForPersonalConsumption : Bool := false
  /-- The action is brought by a public entity to recover the value of benefits provided to individuals injured by a tobacco-related illness caused by the tortious conduct of a tobacco company or its successor (P08). -/
  publicEntityTobaccoRecoveryAction : Bool := false
  deriving DecidableEq, Repr

/-- "product liability action" means an action for injury or death caused by a product, other than one based on manufacturing defect or breach of express warranty. -/
-- (c) "the term 'product liability action' means any action for injury or death caused by a
-- product, except that the term does not include an action based on a manufacturing defect or
-- breach of an express warranty."
def isProductLiabilityAction (c : Case) : Bool :=
  c.actionForInjuryOrDeathByProduct && !c.basedOnManufacturingDefect && !c.basedOnExpressWarranty

/-- Whether the defendant is one the section can protect. -/
-- (b) "does not exempt the manufacture or sale of tobacco products by tobacco manufacturers
-- ... but does exempt the sale or distribution of tobacco products by any other person"
-- (g) "shall not be construed to grant immunity to a tobacco industry research organization."
def defendantCovered (d : Defendant) : Bool :=
  match d with
  | Defendant.tobaccoManufacturer => false
  | Defendant.tobaccoResearchOrg => false
  | Defendant.otherTobaccoSeller => true
  | Defendant.nonTobaccoManufacturerOrSeller => true

/-- True if the section bars liability of the defendant in this action (P01-P08, P13): the action is a "product liability action" (P05), the product is both inherently unsafe and known so, and a common consumer product (P02, P03); with the tobacco rules: tobacco manufacturers are not exempted, other tobacco sellers are (P04); the section does not apply to public-entity tobacco recovery actions (P08); and it grants no immunity to a tobacco research organization (P13). Does NOT cover other defenses. -/
-- (a) "a manufacturer or seller shall not be liable if both of the following apply: (1) The
-- product is inherently unsafe and the product is known to be unsafe by the ordinary consumer
-- ... (2) The product is a common consumer product intended for personal consumption"
-- (d) "shall apply to all product liability actions pending on, or commenced after, January 1, 1988."
-- (e) "This section does not apply to ... an action brought by a public entity to recover the
-- value of benefits provided to individuals injured by a tobacco-related illness"
-- Reading: other tobacco sellers are protected only if (a)(1) and (a)(2) also hold.
def liabilityBarred (c : Case) : Bool :=
  isProductLiabilityAction c
    && c.pendingOrCommencedOnOrAfter1988
    && !c.publicEntityTobaccoRecoveryAction
    && defendantCovered c.defendant
    && c.productInherentlyUnsafe
    && c.knownUnsafeByOrdinaryConsumer
    && c.commonConsumerProductForPersonalConsumption

#guard liabilityBarred { productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = true
#guard liabilityBarred { productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true } = false
#guard liabilityBarred { productInherentlyUnsafe := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { basedOnManufacturingDefect := true, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { basedOnExpressWarranty := true, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { actionForInjuryOrDeathByProduct := false, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { pendingOrCommencedOnOrAfter1988 := false, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { defendant := Defendant.tobaccoManufacturer, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { defendant := Defendant.otherTobaccoSeller, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = true
#guard liabilityBarred { defendant := Defendant.tobaccoResearchOrg, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false
#guard liabilityBarred { publicEntityTobaccoRecoveryAction := true, productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-tobacco, all conditions: barred (P01 P02 P03 P05): both (a)(1) and (a)(2) apply
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true} == true)

-- not inherently unsafe (P02): (a)(1) fails
#guard (liabilityBarred {productInherentlyUnsafe := false, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true} == false)

-- not known unsafe by ordinary consumer (P02): (a)(1) fails
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := false, commonConsumerProductForPersonalConsumption := true} == false)

-- not common consumer product (P03): (a)(2) fails
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := false} == false)

-- manufacturing defect action (P05): not a product liability action
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, basedOnManufacturingDefect := true} == false)

-- express warranty action (P05): not a product liability action
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, basedOnExpressWarranty := true} == false)

-- not for injury or death (P05): not a product liability action
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, actionForInjuryOrDeathByProduct := false} == false)

-- tobacco manufacturer not exempt (P04): (b) does not exempt tobacco manufacturers
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.tobaccoManufacturer} == false)

-- tobacco retailer exempt (P04): (b) exempts other sellers/distributors
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.otherTobaccoSeller} == true)

-- tobacco research org no immunity (P13): (g)
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.tobaccoResearchOrg} == false)

-- public entity tobacco recovery action (P08): section does not apply
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, publicEntityTobaccoRecoveryAction := true} == false)

-- public entity action against tobacco retailer (P04 P08): (e) overrides (b) exemption
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.otherTobaccoSeller, publicEntityTobaccoRecoveryAction := true} == false)

-- tobacco retailer but product not known unsafe (P02 P04): still needs (a) conditions
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := false, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.otherTobaccoSeller} == false)

-- tobacco retailer, manufacturing defect (P04 P05): not a product liability action
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.otherTobaccoSeller, basedOnManufacturingDefect := true} == false)

-- default: not barred (P01): no conditions met
#guard (liabilityBarred {} == false)

-- tobacco manufacturer, express warranty (P04 P05): neither path bars
#guard (liabilityBarred {productInherentlyUnsafe := true, knownUnsafeByOrdinaryConsumer := true, commonConsumerProductForPersonalConsumption := true, defendant := Defendant.tobaccoManufacturer, basedOnExpressWarranty := true} == false)

end CaliforniaLaw.CIV.S1714_45

/-!
# Code of Civil Procedure § 488.405

Status: **passed with doubts**

## The law

Stats. 2021, Ch. 124, Sec. 8 (AB 938, 2021-22 session). In force from 2022-01-01.

**P01** (a) This section provides an alternative method of attaching farm products or inventory of a going business in the possession or under the control of the defendant, but this section does not apply to property described in Section 488.325.

**P02** This section applies if the plaintiff instructs the levying officer to attach the farm products or inventory under this section.

**P03** (b) To attach under this section farm products or inventory of a going business in the possession or under the control of the defendant, the levying officer shall file a notice of attachment with the Secretary of State.

**P04** (c) Except as provided in subdivisions (d) and (e), the filing of the notice of
attachment gives the plaintiff an attachment lien on all of the following:

**P05** (1) The farm products or inventory described in the notice.

**P06** (2) Identifiable cash proceeds (as that term is used in Section 9315 of the Commercial Code).

**P07** (3) If permitted by the writ of attachment or court order, after-acquired property.

**P08** (d) The attachment lien created by the filing of the notice of attachment under this section does not extend to either of the following:

**P09** (1) A vehicle or vessel required to be registered with the Department of Motor Vehicles or a mobilehome or commercial coach required to be registered pursuant to the Health and Safety Code.

**P10** (2) The inventory of a retail merchant held for sale except to the extent that the inventory of the retail merchant consists of durable goods having a unit retail value of at least five hundred dollars ($500).

**P11** For the purposes of this paragraph, “retail merchant” does not include (A) a person whose sales for resale exceeded 75 percent in dollar volume of the person’s total sales of all goods during the 12 months preceding the filing of the notice of attachment or (B) a cooperative association organized pursuant to Chapter 1 (commencing with Section 54001) of Division 20 of the Food and Agricultural Code (agricultural cooperative associations) or Part 3 (commencing with Section 13200) of Division 3 of Title 1 of the Corporations Code (Fish Marketing Act).

**P12** (e) If property subject to an attachment lien under this section becomes a fixture (as defined in paragraph (41) of subdivision (a) of Section 9102 of the Commercial Code), the
attachment lien under this section is extinguished.

**P13** (f) The notice of attachment shall be in the form prescribed by the Secretary of State and shall contain all of the following:

**P14** (1) The name and mailing address of the plaintiff.

**P15** (2) The name and last known mailing address of the defendant.

**P16** (3) The title of the court where the action is pending and the cause and number of the action.

**P17** (4) A description of the farm products and inventory attached.

**P18** (5) A statement that the plaintiff has acquired an attachment lien on the described property and on identifiable cash proceeds (as that term is used in Section 9315 of the Commercial
Code) and, if permitted by the writ of attachment or court order, on after-acquired property.

**P19** (g) Upon presentation of a notice of attachment under this section for filing and tender of the filing fee to the office of the Secretary of State, the notice of attachment shall be filed, marked, and indexed in the same manner as a financing statement.

**P20** The fee for filing in the office of the Secretary of State is the same as the fee for filing a financing statement in the standard form.

**P21** (h) Upon the request of any person, the Secretary of State shall issue a certificate showing whether there is on file in that office on the date and hour stated therein any notice of attachment filed against the farm products or inventory of a particular person named in the request.

**P22** If a notice of attachment is on file, the certificate shall state the date and hour of filing of each such notice of
attachment and any notice affecting any such notice of attachment and the name and address of the plaintiff.

**P23** Upon request, the Secretary of State shall furnish a copy of any notice of attachment or notice affecting a notice of attachment.

**P24** The certificate shall be issued as part of a combined certificate pursuant to Section 9528 of the Commercial Code, and the fee for the certificate and copies shall be in accordance with that section.

**P25** (i) The fee for filing, indexing, and furnishing filing data for a notice of extension of attachment is the same as the fee for a continuation statement under Section 9525 of the Commercial Code.

**P26** The fee for filing, indexing, and furnishing filing data for a notice of release of attachment is the same as the fee for a statement of release under Section
9525 of the Commercial Code.
-/

/-!
## Doubts

- The section covers only inventory 'of a going business'. No field records whether the defendant's business is a going business, so a condition that limits when the section applies is missing. For example: Defendant closed its store months ago and still holds leftover inventory. This alternative filing method does not reach that inventory, but with kind = inventory, notice filed, and the property described, the facts force 'lien exists'.
-/

/-!
## Choices made where the text is open

- P01/P03: I require "possessed farm products or inventory" for every kind of property, including cash proceeds and after-acquired property. Should proceeds be allowed without it?
- P10: the $500 durable-goods exception is read as: retail merchant inventory is excluded unless the item is a durable good worth at least $500 per unit (exactly $500 is included).
- P10/P11: the retail inventory exclusion applies to all property kinds. "More than 75 percent" is tested as resale x 100 > 75 x total; with zero total sales the owner counts as a retail merchant.
- P12: once the property becomes a fixture the lien is treated as not attaching, with no timing fact.
- P08: "does not extend to either" read as each exclusion removes the lien on its own.
- P04 "Except as provided in subdivisions (d) and (e)": applied to all three kinds of property.
- Owner with zero total sales in the prior 12 months: the 75 percent test cannot be computed.
- Cash proceeds or after-acquired property flagged as a registered vehicle or retail inventory: how the exclusions in (d) apply to those kinds.
-/

/-!
## Points a checker marked as unclear or missing

- For after-acquired property (P07), the code also requires the item to be farm products or inventory in the defendant's possession or control. A reasonable reading is that after-acquired property means after-acquired farm products or inventory. The possession timing (at filing or when acquired) is not stated.
- If total sales are zero, the owner is treated as a retail merchant, because 0 does not exceed 75 percent of 0. The text gives no answer for this case.
- P01/P03 limit the section to farm products or inventory in the defendant's possession or control; the code does not apply that requirement to identifiable cash proceeds (P06). Proceeds are by nature not the farm products/inventory themselves, so this is a fair reading.
- The code requires after-acquired property (P07) to be farm products/inventory of the going business in the defendant's possession or control; the text does not say so expressly, but the section's scope in P01 supports it.
- P12 says 'the attachment lien under this section is extinguished'; the code extinguishes it only as to the property that became a fixture, not the whole lien. That reading is reasonable.
- 'going business' is folded into possessedFarmOrInventory, and 'farm products' vs 'inventory' are not separated. For a farmer's farm products, P10's retail-merchant exclusion depends on the user setting retailInventoryHeldForSale correctly.
- Notice contents (P13-P18), filing/indexing and fees (P19-P20, P25-P26), and certificates (P21-P24) are not modeled. Only lien existence is covered.
-/

namespace CaliforniaLaw.CCP.S488_405

/-- Kind of property the lien is asked about (P04-P07). -/
inductive PropertyKind where
  /-- Farm products or inventory described in the notice (P05). -/
  | described
  /-- Identifiable cash proceeds (P06). -/
  | cashProceeds
  /-- After-acquired property (P07). -/
  | afterAcquired
  deriving DecidableEq, Repr

/-- One item of property of the defendant and the attachment under this section. -/
structure Case where
  /-- True if the plaintiff instructed the levying officer to attach under this section (P02). -/
  plaintiffInstructed : Bool := true
  /-- True if the property is described in Section 488.325, to which this section does not apply (P01). -/
  describedIn488_325 : Bool := false
  /-- True if the levying officer filed the notice of attachment with the Secretary of State (P03, P04). -/
  noticeFiled : Bool := true
  /-- True if the property is farm products or inventory of a going business in the defendant's possession or control (P01, P03). -/
  possessedFarmOrInventory : Bool := true
  /-- Kind of property (P05-P07). -/
  kind : PropertyKind := PropertyKind.described
  /-- True if the writ of attachment or court order permits after-acquired property (P07). -/
  afterAcquiredPermitted : Bool := false
  /-- True if the property is a vehicle or vessel required to be registered with the DMV, or a mobilehome or commercial coach required to be registered under the Health and Safety Code (P09). -/
  registeredVehicleEtc : Bool := false
  /-- True if the property is inventory of a retail merchant held for sale (P10). -/
  retailInventoryHeldForSale : Bool := false
  /-- True if the property is a durable good (P10). -/
  durableGood : Bool := false
  /-- Unit retail value in cents (P10: at least 50000 for durable goods). -/
  unitRetailValueCents : Nat := 0
  /-- Owner's sales for resale in the 12 months before filing, in cents (P11). -/
  resaleSalesCents : Nat := 0
  /-- Owner's total sales of all goods in the 12 months before filing, in cents (P11). -/
  totalSalesCents : Nat := 0
  /-- True if the owner is an agricultural cooperative association or Fish Marketing Act cooperative (P11). -/
  isCooperative : Bool := false
  /-- True if the property has become a fixture under Commercial Code 9102(a)(41) (P12). -/
  becameFixture : Bool := false
  deriving DecidableEq, Repr

/-- (P11) The owner counts as a "retail merchant" unless resale sales exceeded 75 percent of total sales, or it is a listed cooperative. -/
/-
"'retail merchant' does not include (A) a person whose sales for resale exceeded 75 percent
in dollar volume of the person's total sales ... or (B) a cooperative association ..."
-/
def isRetailMerchant (c : Case) : Bool :=
  !(decide (c.resaleSalesCents * 100 > 75 * c.totalSalesCents)) && !c.isCooperative

/-- (P10) Retail inventory held for sale is outside the lien unless it is a durable good worth at least $500 per unit. -/
/-
"The inventory of a retail merchant held for sale except to the extent that the inventory
of the retail merchant consists of durable goods having a unit retail value of at least
five hundred dollars ($500)."
-/
def retailExcluded (c : Case) : Bool :=
  c.retailInventoryHeldForSale && isRetailMerchant c
    && !(c.durableGood && decide (c.unitRetailValueCents ≥ 50000))

/-- 1 if the plaintiff has an attachment lien under this section on this property, else 0 (P01-P12).
Does NOT cover fees, notice contents, or liens under other sections. -/
/-
P01: "this section does not apply to property described in Section 488.325."
P02: "applies if the plaintiff instructs the levying officer to attach under this section."
P03/P04: "the filing of the notice of attachment gives the plaintiff an attachment lien on all
of the following: (1) farm products or inventory described in the notice (2) Identifiable
cash proceeds (3) If permitted by the writ ... after-acquired property."
P08/P09: lien "does not extend to ... A vehicle or vessel required to be registered ..."
P12: "If property ... becomes a fixture ... the attachment lien under this section is extinguished."
Reading: the possession/going-business requirement is applied to described and after-acquired
property only, not to cash proceeds. The exclusions in (d) are applied to every kind.
-/
def lienAttaches (c : Case) : Nat :=
  let inScope :=
    match c.kind with
    | PropertyKind.described => c.possessedFarmOrInventory
    | PropertyKind.cashProceeds => true
    | PropertyKind.afterAcquired => c.possessedFarmOrInventory && c.afterAcquiredPermitted
  if c.plaintiffInstructed && !c.describedIn488_325 && c.noticeFiled && inScope
      && !c.registeredVehicleEtc && !retailExcluded c && !c.becameFixture then 1 else 0

-- Tests
#guard lienAttaches ({} : Case) == 1
#guard lienAttaches ({ plaintiffInstructed := false } : Case) == 0
#guard lienAttaches ({ describedIn488_325 := true } : Case) == 0
#guard lienAttaches ({ noticeFiled := false } : Case) == 0
#guard lienAttaches ({ kind := PropertyKind.cashProceeds } : Case) == 1
#guard lienAttaches ({ kind := PropertyKind.afterAcquired } : Case) == 0
#guard lienAttaches ({ kind := PropertyKind.afterAcquired, afterAcquiredPermitted := true } : Case) == 1
#guard lienAttaches ({ registeredVehicleEtc := true } : Case) == 0
#guard lienAttaches ({ becameFixture := true } : Case) == 0
#guard lienAttaches ({ retailInventoryHeldForSale := true } : Case) == 0
#guard lienAttaches ({ retailInventoryHeldForSale := true, durableGood := true, unitRetailValueCents := 50000 } : Case) == 1
#guard lienAttaches ({ retailInventoryHeldForSale := true, durableGood := true, unitRetailValueCents := 49999 } : Case) == 0
#guard lienAttaches ({ retailInventoryHeldForSale := true, resaleSalesCents := 75, totalSalesCents := 100 } : Case) == 0
#guard lienAttaches ({ retailInventoryHeldForSale := true, resaleSalesCents := 76, totalSalesCents := 100 } : Case) == 1
#guard lienAttaches ({ retailInventoryHeldForSale := true, isCooperative := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- described inventory (P03 P04 P05): notice filed on described property
#guard (lienAttaches {} == 1)

-- not instructed (P02): section applies only on instruction
#guard (lienAttaches { plaintiffInstructed := false } == 0)

-- 488.325 property (P01): section does not apply
#guard (lienAttaches { describedIn488_325 := true } == 0)

-- notice not filed (P03 P04): filing gives the lien
#guard (lienAttaches { noticeFiled := false } == 0)

-- not farm products or inventory (P01 P03): section covers only those
#guard (lienAttaches { possessedFarmOrInventory := false } == 0)

-- cash proceeds (P06): identifiable cash proceeds
#guard (lienAttaches { kind := PropertyKind.cashProceeds } == 1)

-- after-acquired not permitted (P07): needs writ or order
#guard (lienAttaches { kind := PropertyKind.afterAcquired, afterAcquiredPermitted := false } == 0)

-- after-acquired permitted (P07): permitted by writ
#guard (lienAttaches { kind := PropertyKind.afterAcquired, afterAcquiredPermitted := true } == 1)

-- registered vehicle (P09): excluded
#guard (lienAttaches { registeredVehicleEtc := true } == 0)

-- retail inventory, not durable (P10): only durable goods over $500 reached
#guard (lienAttaches { retailInventoryHeldForSale := true, durableGood := false, unitRetailValueCents := 60000 } == 0)

-- retail durable exactly $500 (P10): at least $500
#guard (lienAttaches { retailInventoryHeldForSale := true, durableGood := true, unitRetailValueCents := 50000 } == 1)

-- retail durable $499.99 (P10): under $500
#guard (lienAttaches { retailInventoryHeldForSale := true, durableGood := true, unitRetailValueCents := 49999 } == 0)

-- retail durable $500.01 (P10): over $500
#guard (lienAttaches { retailInventoryHeldForSale := true, durableGood := true, unitRetailValueCents := 50001 } == 1)

-- resale exactly 75 percent (P11): not exceeding 75 percent: still retail merchant
#guard (lienAttaches { retailInventoryHeldForSale := true, resaleSalesCents := 7500, totalSalesCents := 10000 } == 0)

-- resale 75.01 percent (P11): exceeded 75 percent: not retail merchant
#guard (lienAttaches { retailInventoryHeldForSale := true, resaleSalesCents := 7501, totalSalesCents := 10000 } == 1)

-- resale 74.99 percent (P11): under 75 percent
#guard (lienAttaches { retailInventoryHeldForSale := true, resaleSalesCents := 7499, totalSalesCents := 10000 } == 0)

-- cooperative (P11): cooperative not retail merchant
#guard (lienAttaches { retailInventoryHeldForSale := true, isCooperative := true } == 1)

-- fixture (P12): lien extinguished
#guard (lienAttaches { becameFixture := true } == 0)

-- fixture, durable retail (P10 P12): fixture extinguishes
#guard (lienAttaches { becameFixture := true, retailInventoryHeldForSale := true, durableGood := true, unitRetailValueCents := 90000 } == 0)

-- audit 1 case 0 (whole section): Cash proceeds are by nature not farm products or inventory, so the flag being false is expected for this kind of property. The filed notice gives a lien on identifiable cash proceeds directly, and no exclusion in (d) or (e) applies.
#guard (lienAttaches { kind := PropertyKind.cashProceeds, possessedFarmOrInventory := false } == 1)

end CaliforniaLaw.CCP.S488_405

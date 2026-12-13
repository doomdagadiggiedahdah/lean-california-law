/-!
# Business and Professions Code § 17530.7

Status: **passed**

## The law

Stats. 1998, Ch. 286, Sec. 3 (AB 1709, 1997-98 session). In force from 1999-01-01.

**P01** It is unlawful for any person, other than a funeral director as defined in Section 7615, to sell, or offer to sell, on a retail basis, a casket, alternative container, or outer burial container, unless that person does all of the following:

**P02** (a) Provides to any person, upon beginning any discussion of prices, a written or printed list containing, but not necessarily limited to, the price of all caskets and containers that are normally offered for sale by that seller.

**P03** The seller shall also provide a
written statement or list that, at a minimum, specifically identifies particular caskets or containers by price and by thickness of metal, type of wood, or other construction, and by interior and color, when a request for specific information on caskets or containers is made in person by any individual.

**P04** This information shall also be provided over the telephone, upon request.

**P05** (b) Places the price in a conspicuous manner on each casket.

**P06** Individual price tags on caskets shall include the thickness of metal and type of wood or other construction, as applicable, in addition to interior and color information.

**P07** (c) Places in a conspicuous manner on each casket represented as having a sealing device of any kind, the following notices in at least eight-point boldface type: “THERE IS NO SCIENTIFIC OR OTHER EVIDENCE THAT ANY CASKET WITH A SEALING DEVICE WILL PRESERVE HUMAN REMAINS.”

**P08** (d) Furnishes to the buyer prior to the sale, a written or printed itemized statement of all costs associated with the sale.

**P09** (e) Provides to the buyer a statement that includes a notice to the buyer that he or she may contact the office of the district attorney in that jurisdiction with any questions or complaints.

**P10** At a minimum, the information shall be in eight-point boldface type, and state the following: “THE SELLER IS NOT A FUNERAL DIRECTOR AND IS NOT LICENSED BY THE DEPARTMENT OF CONSUMER AFFAIRS, AND MAY NOT OFFER OR PERFORM FUNERAL SERVICES.

**P11** STATE AND FEDERAL LAWS PROHIBIT A FUNERAL DIRECTOR FROM CHARGING HANDLING FEES FOR A CASKET SUPPLIED BY ANOTHER PARTY.

**P12** THE MONEYS RECEIVED BY THE SELLER FOR THE PURCHASE OF A CASKET ARE NOT SUBJECT TO STATE LAW GOVERNING MONEY HELD IN TRUST.

**P13** THE SELLER IS NOT BOUND BY STATE LAWS OR REGULATIONS THAT GOVERN FUNERAL HOMES AND CEMETERIES.

**P14** THE
PURCHASER ENTERS THIS AGREEMENT AT HIS OR HER OWN RISK.

**P15** FOR MORE INFORMATION, CONTACT THE OFFICE OF THE DISTRICT ATTORNEY IN YOUR COUNTY.”
-/

/-!
## Choices made where the text is open

- Duties (d) and (e) are applied only when a sale occurred (per header). A mere offer with no sale is not tested against them; a person should confirm.
- P03 and P04 (specific statement in person; information by phone) are read as part of duty (a), so missing them makes the sale or offer unlawful.
- Duties (b) and (c) are applied only to sellers offering caskets (per header); the text of (b) and (c) names only caskets.
- P09-P15: the exact wording of the required notice is folded into one fact (gaveRequiredNotice); the rule does not check the words. Also only the (e) notice is tested for 8-point boldface; the text of P10 says "at a minimum", read as 8 points or larger.
- P02 "upon beginning any discussion of prices": timing is taken as given by the header flag; no clock is modelled.
- The header has no field for the sealing-device notice wording or for "conspicuous" placement beyond the booleans.
-/

/-!
## Points a checker marked as unclear or missing

- (d) and (e) refer to 'the buyer' and (d) to 'prior to the sale'. The code treats them as unbreachable when no sale has occurred. Fair reading.
- P06 'as applicable' and the exact required notice wording (P10-P15) are folded into single flags. 'Conspicuous manner' is likewise not separately modeled.
-/

namespace CaliforniaLaw.BPC.S17530_7

/-- Facts about a retail casket seller (BPC 17530.7). Sizes are in points. Duties apply only when their trigger happened; fields for a trigger that did not happen are false and the matching duty field is ignored. -/
structure Case where
  /-- P01: the seller is a funeral director as defined in Section 7615. -/
  isFuneralDirector : Bool := false
  /-- P01: the seller sells or offers to sell caskets, alternative containers or outer burial containers on a retail basis. -/
  sellsRetail : Bool := false
  /-- P05-P07: the seller offers caskets (not only alternative containers or outer burial containers). Duties (b) and (c) apply only if true. -/
  offersCaskets : Bool := false
  /-- P02: a discussion of prices with some person began. Duty (a) general list applies only if true. -/
  priceDiscussionBegan : Bool := false
  /-- P02: upon beginning that discussion, gave a written/printed price list of all caskets and containers normally offered. Ignored if no price discussion began. -/
  gaveGeneralPriceList : Bool := false
  /-- P03: a request for specific information was made in person by an individual. -/
  specificRequestInPerson : Bool := false
  /-- P03: if so, gave written statement identifying items by price, construction and interior/color. Ignored if no such request. -/
  gaveSpecificStatement : Bool := false
  /-- P04: a request for the information was made by telephone. -/
  phoneRequest : Bool := false
  /-- P04: if so, the information was provided by telephone. Ignored if no such request. -/
  gaveInfoByPhone : Bool := false
  /-- P05: price is conspicuously placed on each casket. Ignored if no caskets offered. -/
  priceOnEachCasket : Bool := false
  /-- P06: each price tag includes metal thickness/wood or construction, interior and color. Ignored if no caskets offered. -/
  tagsHaveDetails : Bool := false
  /-- P07: some casket is represented as having a sealing device. -/
  sealingDeviceCasketsExist : Bool := false
  /-- P07: each such casket has the required notice conspicuously placed. Ignored if none such. -/
  sealingNoticePlaced : Bool := false
  /-- P07: that notice is at least 8-point boldface. Ignored if none such. -/
  sealingNoticeAtLeast8Bold : Bool := false
  /-- P08-P09: a sale or purchase occurred, so there is a buyer. Duties (d) and (e) apply only if true. -/
  saleOccurred : Bool := false
  /-- P08: gave the buyer a written itemized statement of all costs before the sale. Ignored if no sale. -/
  gaveItemizedStatementBeforeSale : Bool := false
  /-- P09-P15: gave the buyer the required district attorney/non-funeral-director statement with the specified text. Ignored if no sale. -/
  gaveRequiredNotice : Bool := false
  /-- P10: that statement is at least 8-point boldface. Ignored if no sale. -/
  requiredNoticeAtLeast8Bold : Bool := false
  deriving DecidableEq, Repr

/-- Answer: 1 if the sale or offer is unlawful under this section (a triggered duty was not met), else 0. Does NOT cover penalties. -/
/- P01: "It is unlawful for any person, other than a funeral director as defined in Section 7615, to sell, or offer to sell, on a retail basis, a casket, alternative container, or outer burial container, unless that person does all of the following:"
   (a) P02-P04: price list "upon beginning any discussion of prices"; written statement "when a request for specific information ... is made in person"; "also be provided over the telephone, upon request."
   (b) P05-P06: "Places the price in a conspicuous manner on each casket" with metal thickness, wood/construction, interior and color.
   (c) P07: sealing-device notice "in at least eight-point boldface type".
   (d) P08: "Furnishes to the buyer prior to the sale, a written or printed itemized statement of all costs".
   (e) P09-P15: the district attorney / non-funeral-director notice, "At a minimum ... in eight-point boldface type".
   Each duty counts only when its trigger happened (per header); the whole set must be met. -/
def isUnlawful (c : Case) : Nat :=
  let unmetA := (c.priceDiscussionBegan && !c.gaveGeneralPriceList)
    || (c.specificRequestInPerson && !c.gaveSpecificStatement)
    || (c.phoneRequest && !c.gaveInfoByPhone)
  let unmetB := c.offersCaskets && (!c.priceOnEachCasket || !c.tagsHaveDetails)
  let unmetC := c.offersCaskets && c.sealingDeviceCasketsExist
    && (!c.sealingNoticePlaced || !c.sealingNoticeAtLeast8Bold)
  let unmetD := c.saleOccurred && !c.gaveItemizedStatementBeforeSale
  let unmetE := c.saleOccurred && (!c.gaveRequiredNotice || !c.requiredNoticeAtLeast8Bold)
  if !c.isFuneralDirector && c.sellsRetail && (unmetA || unmetB || unmetC || unmetD || unmetE)
  then 1 else 0

-- Tests
#guard isUnlawful {} = 0
#guard isUnlawful { sellsRetail := true } = 0
#guard isUnlawful { sellsRetail := true, priceDiscussionBegan := true } = 1
#guard isUnlawful { sellsRetail := true, priceDiscussionBegan := true, gaveGeneralPriceList := true } = 0
#guard isUnlawful { sellsRetail := true, isFuneralDirector := true, priceDiscussionBegan := true } = 0
#guard isUnlawful { sellsRetail := true, specificRequestInPerson := true } = 1
#guard isUnlawful { sellsRetail := true, specificRequestInPerson := true, gaveSpecificStatement := true } = 0
#guard isUnlawful { sellsRetail := true, phoneRequest := true } = 1
#guard isUnlawful { sellsRetail := true, phoneRequest := true, gaveInfoByPhone := true } = 0
#guard isUnlawful { sellsRetail := true, offersCaskets := true, priceOnEachCasket := true } = 1
#guard isUnlawful { sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true } = 0
#guard isUnlawful { sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true, sealingDeviceCasketsExist := true, sealingNoticePlaced := true } = 1
#guard isUnlawful { sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true, sealingDeviceCasketsExist := true, sealingNoticePlaced := true, sealingNoticeAtLeast8Bold := true } = 0
#guard isUnlawful { sellsRetail := true, saleOccurred := true, gaveRequiredNotice := true, requiredNoticeAtLeast8Bold := true } = 1
#guard isUnlawful { sellsRetail := true, saleOccurred := true, gaveItemizedStatementBeforeSale := true, gaveRequiredNotice := true } = 1
#guard isUnlawful { sellsRetail := true, saleOccurred := true, gaveItemizedStatementBeforeSale := true, gaveRequiredNotice := true, requiredNoticeAtLeast8Bold := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not selling (P01): no sale or offer
#guard (isUnlawful ({} : Case) == 0)

-- retail seller, nothing triggered (P01): no duty triggered
#guard (isUnlawful ({ sellsRetail := true } : Case) == 0)

-- price discussion, no list (P01 P02): duty (a) unmet
#guard (isUnlawful ({ sellsRetail := true, priceDiscussionBegan := true } : Case) == 1)

-- price discussion, list given (P01 P02): duty (a) met
#guard (isUnlawful ({ sellsRetail := true, priceDiscussionBegan := true, gaveGeneralPriceList := true } : Case) == 0)

-- funeral director, no list (P01): funeral directors excluded
#guard (isUnlawful ({ isFuneralDirector := true, sellsRetail := true, priceDiscussionBegan := true } : Case) == 0)

-- in-person request, no statement (P03): specific statement required
#guard (isUnlawful ({ sellsRetail := true, specificRequestInPerson := true } : Case) == 1)

-- in-person request, statement given (P03): duty met
#guard (isUnlawful ({ sellsRetail := true, specificRequestInPerson := true, gaveSpecificStatement := true } : Case) == 0)

-- phone request unanswered (P04): must provide over telephone
#guard (isUnlawful ({ sellsRetail := true, phoneRequest := true } : Case) == 1)

-- phone request answered (P04): duty met
#guard (isUnlawful ({ sellsRetail := true, phoneRequest := true, gaveInfoByPhone := true } : Case) == 0)

-- caskets priced with detailed tags (P05 P06): duties (b) met
#guard (isUnlawful ({ sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true } : Case) == 0)

-- caskets without prices (P05): price not placed on each casket
#guard (isUnlawful ({ sellsRetail := true, offersCaskets := true, tagsHaveDetails := true } : Case) == 1)

-- tags lack details (P06): tags must include construction, interior, color
#guard (isUnlawful ({ sellsRetail := true, offersCaskets := true, priceOnEachCasket := true } : Case) == 1)

-- only containers, no tags (P05): (b) applies to caskets
#guard (isUnlawful ({ sellsRetail := true } : Case) == 0)

-- sealing notice placed in 8-point bold (P07): duty (c) met
#guard (isUnlawful ({ sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true, sealingDeviceCasketsExist := true, sealingNoticePlaced := true, sealingNoticeAtLeast8Bold := true } : Case) == 0)

-- sealing notice too small (P07): must be at least eight-point boldface
#guard (isUnlawful ({ sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true, sealingDeviceCasketsExist := true, sealingNoticePlaced := true } : Case) == 1)

-- sealing notice missing (P07): notice required
#guard (isUnlawful ({ sellsRetail := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true, sealingDeviceCasketsExist := true } : Case) == 1)

-- sale with all statements (P08 P09 P10): duties (d) and (e) met
#guard (isUnlawful ({ sellsRetail := true, saleOccurred := true, gaveItemizedStatementBeforeSale := true, gaveRequiredNotice := true, requiredNoticeAtLeast8Bold := true } : Case) == 0)

-- sale without itemized statement (P08): duty (d) unmet
#guard (isUnlawful ({ sellsRetail := true, saleOccurred := true, gaveRequiredNotice := true, requiredNoticeAtLeast8Bold := true } : Case) == 1)

-- sale without required notice (P09): duty (e) unmet
#guard (isUnlawful ({ sellsRetail := true, saleOccurred := true, gaveItemizedStatementBeforeSale := true } : Case) == 1)

-- required notice too small (P10): must be at least eight-point boldface
#guard (isUnlawful ({ sellsRetail := true, saleOccurred := true, gaveItemizedStatementBeforeSale := true, gaveRequiredNotice := true } : Case) == 1)

-- funeral director, sale with nothing (P01 P08): funeral directors excluded
#guard (isUnlawful ({ isFuneralDirector := true, sellsRetail := true, saleOccurred := true, offersCaskets := true } : Case) == 0)

-- all met but one phone failure (P02 P04 P05 P08): must do all of the following
#guard (isUnlawful ({ sellsRetail := true, priceDiscussionBegan := true, gaveGeneralPriceList := true, phoneRequest := true, offersCaskets := true, priceOnEachCasket := true, tagsHaveDetails := true, saleOccurred := true, gaveItemizedStatementBeforeSale := true, gaveRequiredNotice := true, requiredNoticeAtLeast8Bold := true } : Case) == 1)

end CaliforniaLaw.BPC.S17530_7

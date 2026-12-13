/-!
# Business and Professions Code § 17765

Status: **passed**

## The law

Stats. 1997, Ch. 310, Sec. 2 (SB 170, 1997-98 session). In force from 1998-01-01.

**P01** Any person who advertises the giving of trading stamps, or who gives trading stamps, with the sale of any merchandise or service, shall give those stamps, if the purchaser requests them, with the sale of all items of merchandise or service offered for sale at his or her place of business, unless that person advertises that he or she does not give trading stamps on certain items of merchandise or service and designates those items or services in the advertisement or posts a list of those items or services in a conspicuous place in his or her place of business.
-/

/-!
## Choices made where the text is open

- "Advertises ... or posts a list": read so that either the advertisement designating the item or the posted list covering the item excuses the duty. The header fields are per item, so an exclusion that does not name this item has no effect.
- Does the exclusion advertisement have to be made before the sale or the request? Not modelled; the fields are taken as true at the time of sale.
-/

/-!
## Points a checker marked as unclear or missing

- P01's exception reads 'advertises that he or she does not give trading stamps on certain items ... and designates those items in the advertisement or posts a list ... in a conspicuous place'. One parse requires the 'does not give stamps' advertisement in both branches, and the posted list only replaces naming the items in the ad. The model lets a posted list alone excuse the item, which follows the other parse ((advertise and designate) or post). Both parses are grammatical.
- Under the stricter parse, the facts cannot express whether the seller advertised that it does not give stamps on certain items, separately from whether the item is on the posted list. That would change the answer for a posted list with no such advertisement.
-/

namespace CaliforniaLaw.BPC.S17765

/-- A sale of one item of merchandise or service, under BPC 17765. -/
structure Case where
  /-- P01: the seller advertises the giving of trading stamps or gives trading stamps with the sale of any merchandise or service. -/
  advertisesOrGivesStamps : Bool := false
  /-- P01: the purchaser requests trading stamps with this sale. -/
  purchaserRequestsStamps : Bool := false
  /-- P01: the seller advertises that it does not give stamps on certain items and designates this item or service in the advertisement. -/
  itemExcludedInAdvertisement : Bool := false
  /-- P01: the seller posts a list of items or services without stamps in a conspicuous place in its place of business and this item is on it. -/
  itemOnPostedExclusionList : Bool := false
  deriving DecidableEq, Repr

-- Whether the seller must give trading stamps with this sale (true = required).
-- Does NOT cover penalties or any other duty.
/-
"Any person who advertises the giving of trading stamps, or who gives trading stamps, with the sale
of any merchandise or service, shall give those stamps, if the purchaser requests them, with the
sale of all items of merchandise or service offered for sale at his or her place of business,
unless that person advertises that he or she does not give trading stamps on certain items ... and
designates those items or services in the advertisement or posts a list of those items or services
in a conspicuous place in his or her place of business."
The "unless" attaches to the duty; either the advertisement designation or the posted list excuses this item.
-/
def mustGiveStamps (c : Case) : Bool :=
  c.advertisesOrGivesStamps && c.purchaserRequestsStamps
    && !(c.itemExcludedInAdvertisement || c.itemOnPostedExclusionList)

#guard mustGiveStamps ({} : Case) == false
#guard mustGiveStamps ({ advertisesOrGivesStamps := true, purchaserRequestsStamps := true } : Case) == true
#guard mustGiveStamps ({ advertisesOrGivesStamps := true } : Case) == false
#guard mustGiveStamps ({ purchaserRequestsStamps := true } : Case) == false
#guard mustGiveStamps ({ advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemExcludedInAdvertisement := true } : Case) == false
#guard mustGiveStamps ({ advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemOnPostedExclusionList := true } : Case) == false
#guard mustGiveStamps ({ advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemExcludedInAdvertisement := true, itemOnPostedExclusionList := true } : Case) == false
#guard mustGiveStamps ({ itemExcludedInAdvertisement := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default (P01): not a stamp giver
#guard (mustGiveStamps {} == false)

-- giver, request, no exclusion (P01): must give on all items
#guard (mustGiveStamps {advertisesOrGivesStamps := true, purchaserRequestsStamps := true} == true)

-- giver, no request (P01): only if purchaser requests
#guard (mustGiveStamps {advertisesOrGivesStamps := true} == false)

-- not giver, request (P01): duty only on advertisers/givers
#guard (mustGiveStamps {purchaserRequestsStamps := true} == false)

-- excluded in ad (P01): designated in advertisement
#guard (mustGiveStamps {advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemExcludedInAdvertisement := true} == false)

-- on posted list (P01): conspicuous posted list
#guard (mustGiveStamps {advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemOnPostedExclusionList := true} == false)

-- both exclusions (P01): excluded
#guard (mustGiveStamps {advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemExcludedInAdvertisement := true, itemOnPostedExclusionList := true} == false)

-- excluded, no request (P01): no request and excluded
#guard (mustGiveStamps {advertisesOrGivesStamps := true, itemExcludedInAdvertisement := true} == false)

-- posted list, no request (P01): no request
#guard (mustGiveStamps {advertisesOrGivesStamps := true, itemOnPostedExclusionList := true} == false)

-- not giver, request, posted list (P01): not giver
#guard (mustGiveStamps {purchaserRequestsStamps := true, itemOnPostedExclusionList := true} == false)

-- not giver, request, ad exclusion (P01): not giver
#guard (mustGiveStamps {purchaserRequestsStamps := true, itemExcludedInAdvertisement := true} == false)

-- giver, request (variant via decide) (P01): no exclusion applies
#guard (decide (mustGiveStamps {advertisesOrGivesStamps := true, purchaserRequestsStamps := true, itemExcludedInAdvertisement := false, itemOnPostedExclusionList := false} = true))

end CaliforniaLaw.BPC.S17765

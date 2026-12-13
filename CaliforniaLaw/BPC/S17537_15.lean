/-!
# Business and Professions Code § 17537.15

Status: **passed**

## The law

Stats. 2012, Ch. 633, Sec. 1 (AB 1581, 2011-12 session). In force from 2013-01-01.

**P01** (a) For purposes of this section, “floral or ornamental products or services” means floral arrangements, cut flowers, floral bouquets, potted plants, balloons, floral designs, and related products and services.

**P02** (b) For the purposes of this section, “local telephone number” means a specific telephone number (area code and prefix) assigned for the purpose of completing local calls between a calling party
or station and any other party or station within a designated exchange or all of its designated local calling areas.

**P03** The term “local telephone number” does not include long distance telephone numbers or any toll-free telephone numbers listed in a local telephone directory.

**P04** (c) (1) It is an infraction for a provider or vendor of floral or ornamental products or services to misrepresent the geographic location of its business by doing either of the following:

**P05** (A) Listing a local telephone number in any advertisement or listing, unless the advertisement or listing identifies the true physical address, including the city, of the provider’s or vendor’s business.

**P06** (B) Listing a fictitious business name or an assumed business name in any advertisement or listing if both of the following criteria are
met:

**P07** (i) The name of the business misrepresents the provider’s or vendor’s geographic location.

**P08** (ii) The advertisement or listing does not identify the true physical address, including the city and state, of the provider’s or vendor’s business.

**P09** (2) Notwithstanding Sections 17534 and 17534.5, a violation of this section is punishable, exclusively, by a fine not to exceed two hundred fifty dollars ($250).

**P10** (d) This section does not create or impose any duty or obligation on a person other than a vendor or provider described in subdivision (a).

**P11** (e) This section does not apply to any of the following:

**P12** (1) A publisher of a
telephone directory or other publication or a provider of a directory assistance service publishing or providing information about another business.

**P13** (2) An Internet Web site that aggregates and provides information about other businesses.

**P14** (3) An owner or publisher of a print advertising medium providing information about other businesses.

**P15** (4) An Internet service provider.

**P16** (5) An Internet service that displays or distributes advertisements for other businesses.
-/

/-!
## Choices made where the text is open

- (A) needs the address with city only, but (B)(ii) needs city and state. I follow each as written; a person should confirm the difference is intended.
- P09: the $250 cap is read as per violation; the section does not say how many violations one listing counts as.
- The (e) exception is applied through one flag (excepted "in that role"); a person who is both a florist and, say, an aggregator is not split by role in the rules.
- P09 "notwithstanding 17534 and 17534.5" is not modelled beyond the exclusive $250 cap.
- P01-P03 definitions (what counts as floral products or a local number) are left to the header facts.
- Whether an infraction under both (A) and (B) in one listing raises the maximum fine (one violation or two); left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02-P03 (local versus long-distance/toll-free number) and P01 (what is floral) are folded into input flags.
- the inputs allow identifiesAddressWithCityAndState = true with identifiesAddressWithCity = false. That is inconsistent and could make (A) fire despite a full address. This is an input-validity issue, not a rule error.
-/

namespace CaliforniaLaw.BPC.S17537_15

/-- Facts about an advertisement or listing by a floral business (BPC 17537.15). -/
structure Case where
  /-- P01, P04: the person is a provider or vendor of floral or ornamental products or services (floral arrangements, cut flowers, bouquets, potted plants, balloons, floral designs, and related). -/
  isFloralProviderOrVendor : Bool := false
  /-- P11-P16: the person is one excepted by (e): a directory or directory-assistance publisher, website aggregating other businesses, print medium owner or publisher, Internet service provider, or Internet service displaying others' advertisements, in that role. -/
  isExceptedPublisherOrService : Bool := false
  /-- P05: the advertisement or listing lists a local telephone number (not long distance and not toll-free). -/
  listsLocalNumber : Bool := false
  /-- P05: the advertisement or listing identifies the true physical address, including the city, of the business. -/
  identifiesAddressWithCity : Bool := false
  /-- P06: the advertisement or listing lists a fictitious or assumed business name. -/
  listsFictitiousName : Bool := false
  /-- P07: the business name misrepresents the provider's or vendor's geographic location. -/
  nameMisrepresentsLocation : Bool := false
  /-- P08: the advertisement or listing identifies the true physical address, including the city and state, of the business. -/
  identifiesAddressWithCityAndState : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person commits an infraction under this section, else 0. -/
/- P04: "It is an infraction for a provider or vendor of floral or ornamental products or services to misrepresent the geographic location of its business by doing either of the following:"
   P05: "(A) Listing a local telephone number in any advertisement or listing, unless the advertisement or listing identifies the true physical address, including the city, of the provider's or vendor's business."
   P06-P08: "(B) Listing a fictitious business name or an assumed business name in any advertisement or listing if both of the following criteria are met: (i) The name of the business misrepresents the provider's or vendor's geographic location. (ii) The advertisement or listing does not identify the true physical address, including the city and state".
   P10: "This section does not create or impose any duty or obligation on a person other than a vendor or provider".
   P11-P16: "This section does not apply to" the listed publishers and services. -/
def isInfraction (c : Case) : Nat :=
  if c.isFloralProviderOrVendor && !c.isExceptedPublisherOrService
      && ((c.listsLocalNumber && !c.identifiesAddressWithCity)
        || (c.listsFictitiousName && c.nameMisrepresentsLocation && !c.identifiesAddressWithCityAndState))
  then 1 else 0

/-- Maximum fine in cents for an infraction under this section (the exclusive punishment); 0 if there is no infraction. -/
/- P09: "a violation of this section is punishable, exclusively, by a fine not to exceed two hundred fifty dollars ($250)." $250 = 25000 cents. -/
def maxFineCents (c : Case) : Nat :=
  if isInfraction c = 1 then 25000 else 0

-- Tests
#guard isInfraction {} = 0
#guard isInfraction { isFloralProviderOrVendor := true, listsLocalNumber := true } = 1
#guard isInfraction { isFloralProviderOrVendor := true, listsLocalNumber := true, identifiesAddressWithCity := true } = 0
#guard isInfraction { listsLocalNumber := true } = 0
#guard isInfraction { isFloralProviderOrVendor := true, isExceptedPublisherOrService := true, listsLocalNumber := true } = 0
#guard isInfraction { isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true } = 1
#guard isInfraction { isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true, identifiesAddressWithCityAndState := true } = 0
#guard isInfraction { isFloralProviderOrVendor := true, listsFictitiousName := true } = 0
#guard isInfraction { isFloralProviderOrVendor := true, nameMisrepresentsLocation := true } = 0
#guard isInfraction { isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true, identifiesAddressWithCity := true } = 1
#guard maxFineCents { isFloralProviderOrVendor := true, listsLocalNumber := true } = 25000
#guard maxFineCents {} = 0
#guard maxFineCents { isFloralProviderOrVendor := true, listsLocalNumber := true, identifiesAddressWithCity := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P04): no listing
#guard (isInfraction ({} : Case) == 0)

-- local number, no address (P04 P05): (c)(1)(A)
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsLocalNumber := true } : Case) == 1)

-- local number with address and city (P05): address with city identified
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsLocalNumber := true, identifiesAddressWithCity := true } : Case) == 0)

-- local number, not floral vendor (P04 P10): applies only to floral providers
#guard (isInfraction ({ listsLocalNumber := true } : Case) == 0)

-- fictitious name misrepresenting, no address (P06 P07 P08): (c)(1)(B)
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true } : Case) == 1)

-- fictitious name, city but no state (P06 P07 P08): (B) requires city and state
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true, identifiesAddressWithCity := true } : Case) == 1)

-- fictitious name with city and state (P06 P08): criterion (ii) not met
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true, identifiesAddressWithCity := true, identifiesAddressWithCityAndState := true } : Case) == 0)

-- fictitious name not misrepresenting (P06 P07): criterion (i) not met
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsFictitiousName := true } : Case) == 0)

-- local number with city, misleading name, no state (P05 P06): (A) satisfied but (B) violated
#guard (isInfraction ({ isFloralProviderOrVendor := true, listsLocalNumber := true, identifiesAddressWithCity := true, listsFictitiousName := true, nameMisrepresentsLocation := true } : Case) == 1)

-- excepted Internet service (P11 P15): section does not apply
#guard (isInfraction ({ isFloralProviderOrVendor := true, isExceptedPublisherOrService := true, listsLocalNumber := true } : Case) == 0)

-- fine for infraction (P09): not to exceed $250
#guard (maxFineCents ({ isFloralProviderOrVendor := true, listsLocalNumber := true } : Case) == 25000)

-- fine for (B) infraction (P09): not to exceed $250
#guard (maxFineCents ({ isFloralProviderOrVendor := true, listsFictitiousName := true, nameMisrepresentsLocation := true } : Case) == 25000)

-- no fine when compliant (P09): no infraction
#guard (maxFineCents ({ isFloralProviderOrVendor := true, listsLocalNumber := true, identifiesAddressWithCity := true } : Case) == 0)

-- no fine when excepted (P09 P11): no infraction
#guard (maxFineCents ({ isFloralProviderOrVendor := true, isExceptedPublisherOrService := true, listsFictitiousName := true, nameMisrepresentsLocation := true } : Case) == 0)

end CaliforniaLaw.BPC.S17537_15

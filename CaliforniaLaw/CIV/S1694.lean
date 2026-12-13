/-!
# Civil Code § 1694

Status: **passed**

## The law

Stats. 2017, Ch. 578, Sec. 1 (AB 314, 2017-18 session). In force from 2018-01-01.

**P01** (a) As used in this chapter, a dating service contract is any contract with any organization that offers dating, matrimonial, or social referral services by any of the following means:

**P02** (1) An exchange of names, telephone numbers, addresses, and statistics.

**P03** (2) A photograph or video
selection process.

**P04** (3) Personal introductions provided by the organization at its place of business.

**P05** (4) A social environment provided by the organization intended primarily as an alternative to other singles’ bars or club-type environments.

**P06** (b) As used in this chapter, an “online dating service” means any person or organization engaged in the business of offering dating, matrimonial, or social referral services online, where the services are offered primarily online, such as by means of an Internet Web site or a mobile application.
-/

/-!
## Choices made where the text is open

- P01 "by any of the following means": I read it as at least one means, not all.
- P06 "primarily online" and "such as" (Web site or app) are left open; I use the yes/no fields only.
- P06: whether an online dating service must also satisfy P01 (a listed means) is not stated; I do not require it.
-/

/-!
## Points a checker marked as unclear or missing

- The 'place of business' (P04) and 'primarily as an alternative' (P05) qualifiers are built into the Boolean fields rather than checked separately. This is acceptable.
- offersDatingServices combines 'the contract is with an organization' and 'offers dating/matrimonial/social referral services'. A contract with an individual rather than an organization can only be shown by setting this field false.
-/

namespace CaliforniaLaw.CIV.S1694

/-- Facts about one contract or organization (P01-P06). -/
structure Case where
  /-- The contract is with an organization that offers dating, matrimonial, or social referral services (P01). -/
  offersDatingServices : Bool := false
  /-- Means used: exchange of names, telephone numbers, addresses, and statistics (P02). -/
  exchangeOfNamesAndStatistics : Bool := false
  /-- Means used: a photograph or video selection process (P03). -/
  photoOrVideoSelection : Bool := false
  /-- Means used: personal introductions provided by the organization at its place of business (P04). -/
  personalIntroductionsAtBusiness : Bool := false
  /-- Means used: a social environment provided by the organization intended primarily as an alternative to singles' bars or club-type environments (P05). -/
  socialEnvironmentAlternative : Bool := false
  /-- The person or organization is engaged in the business of offering dating, matrimonial, or social referral services online (P06). -/
  engagedInOnlineBusiness : Bool := false
  /-- The services are offered primarily online, e.g. by Internet Web site or mobile application (P06). -/
  offeredPrimarilyOnline : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract is a dating service contract (P01): true if it is with an organization offering dating services by at least one listed means. -/
-- P01: "a dating service contract is any contract with any organization that offers dating,
-- matrimonial, or social referral services by any of the following means:" (1)-(4). Any one suffices.
def isDatingServiceContract (c : Case) : Bool :=
  c.offersDatingServices
    && (c.exchangeOfNamesAndStatistics || c.photoOrVideoSelection
        || c.personalIntroductionsAtBusiness || c.socialEnvironmentAlternative)

/-- Whether the person or organization is an "online dating service" (P06). -/
-- P06: "any person or organization engaged in the business of offering dating, matrimonial, or social
-- referral services online, where the services are offered primarily online".
def isOnlineDatingService (c : Case) : Bool :=
  c.engagedInOnlineBusiness && c.offeredPrimarilyOnline

#guard isDatingServiceContract ({ offersDatingServices := true, exchangeOfNamesAndStatistics := true } : Case) == true
#guard isDatingServiceContract ({ offersDatingServices := true, photoOrVideoSelection := true } : Case) == true
#guard isDatingServiceContract ({ offersDatingServices := true, personalIntroductionsAtBusiness := true } : Case) == true
#guard isDatingServiceContract ({ offersDatingServices := true, socialEnvironmentAlternative := true } : Case) == true
#guard isDatingServiceContract ({ offersDatingServices := true } : Case) == false
#guard isDatingServiceContract ({ offersDatingServices := false, photoOrVideoSelection := true } : Case) == false
#guard isDatingServiceContract ({} : Case) == false
#guard isOnlineDatingService ({ engagedInOnlineBusiness := true, offeredPrimarilyOnline := true } : Case) == true
#guard isOnlineDatingService ({ engagedInOnlineBusiness := true, offeredPrimarilyOnline := false } : Case) == false
#guard isOnlineDatingService ({ engagedInOnlineBusiness := false, offeredPrimarilyOnline := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exchange of names (P01 P02): listed means (1)
#guard (isDatingServiceContract {offersDatingServices := true, exchangeOfNamesAndStatistics := true} == true)

-- photo or video selection (P01 P03): listed means (2)
#guard (isDatingServiceContract {offersDatingServices := true, photoOrVideoSelection := true} == true)

-- personal introductions (P01 P04): listed means (3)
#guard (isDatingServiceContract {offersDatingServices := true, personalIntroductionsAtBusiness := true} == true)

-- social environment (P01 P05): listed means (4)
#guard (isDatingServiceContract {offersDatingServices := true, socialEnvironmentAlternative := true} == true)

-- all means (P01-P05): any of the following means
#guard (isDatingServiceContract {offersDatingServices := true, exchangeOfNamesAndStatistics := true, photoOrVideoSelection := true, personalIntroductionsAtBusiness := true, socialEnvironmentAlternative := true} == true)

-- dating org, no listed means (P01): must be by one of the listed means
#guard (isDatingServiceContract {offersDatingServices := true} == false)

-- means but not dating org (P01): organization must offer dating, matrimonial or social referral services
#guard (isDatingServiceContract {offersDatingServices := false, photoOrVideoSelection := true} == false)

-- nothing (P01): no element met
#guard (isDatingServiceContract {} == false)

-- online: engaged and primarily online (P06): both elements of the definition
#guard (isOnlineDatingService {engagedInOnlineBusiness := true, offeredPrimarilyOnline := true} == true)

-- online: not primarily online (P06): services must be offered primarily online
#guard (isOnlineDatingService {engagedInOnlineBusiness := true, offeredPrimarilyOnline := false} == false)

-- online: primarily online but not engaged (P06): must be engaged in the business online
#guard (isOnlineDatingService {engagedInOnlineBusiness := false, offeredPrimarilyOnline := true} == false)

-- online: neither (P06): a dating service contract alone is not an online dating service
#guard (isOnlineDatingService {offersDatingServices := true, photoOrVideoSelection := true} == false)

end CaliforniaLaw.CIV.S1694

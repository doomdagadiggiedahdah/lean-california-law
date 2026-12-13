/-!
# Civil Code § 1785.14

Status: **passed**

## The law

Stats. 1997, Ch. 768, Sec. 1 (AB 156, 1997-98 session). In force from 1998-07-01.

**P01** (a) Every consumer credit reporting agency shall maintain reasonable procedures designed to avoid violations of Section 1785.13 and to limit furnishing of consumer credit reports to the purposes listed under Section 1785.11.

**P02** These procedures shall require that prospective users of the information identify themselves, certify the purposes for which the information is sought and certify that the information will be used for no other purposes.

**P03** From the effective date of this act the consumer credit reporting agency shall keep a record of
the purposes as stated by the user.

**P04** Every consumer credit reporting agency shall make a reasonable effort to verify the identity of a new prospective user and the uses certified by the prospective user prior to furnishing the user a consumer report.

**P05** No consumer credit reporting agency may furnish a consumer credit report to any person unless the consumer credit reporting agency has reasonable grounds for believing that the consumer credit report will be used by the person for the purposes listed in Section 1785.11.

**P06** A consumer credit reporting agency does not have reasonable grounds for believing that a consumer credit report will be used by the person for the purposes listed in Section 1785.11 unless all of the following requirements are met:

**P07** (1) If the prospective user is a retail seller, as defined in Section 1802.3, and intends to issue credit to a consumer who appears in person on the basis of an application for credit submitted in person,
the consumer credit reporting agency shall, with a reasonable degree of certainty, match at least three categories of identifying information within the file maintained by the consumer credit reporting agency on the consumer with the information provided to the consumer credit reporting agency by the retail seller.

**P08** The categories of identifying information may include, but are not limited to, first and last name, month and date of birth, driver’s license number, place of employment, current residence address, previous residence address, or social security number.

**P09** The categories of information shall not include mother’s maiden name.

**P10** (2) If the prospective user is a retail seller, as defined in Section 1802.3, and intends to issue credit to a consumer who appears in person on the basis of an application for credit submitted in person, the retail seller certifies, in writing, to the consumer credit reporting agency that it instructs its employees
and agents to inspect a photo identification of the consumer at the time the application was submitted in person.

**P11** This paragraph does not apply to an application for credit submitted by mail.

**P12** (3) If the prospective user intends to extend credit by mail pursuant to a solicitation by mail, the extension of credit shall be mailed to the same address as on the solicitation unless the prospective user verifies any address change by, among other methods, contacting the person to whom the extension of credit will be mailed.

**P13** (b) Whenever a consumer credit reporting agency prepares a consumer credit report, it shall follow reasonable procedures to assure maximum possible accuracy of the information concerning the individual about whom the report relates.

**P14** These reasonable procedures shall include, but not be limited to, permanent retention by the consumer credit reporting agency in the
consumer’s file, or a separately individualized file, of that portion of the data in the file that is used by the consumer credit reporting agency to identify the individual consumer pursuant to paragraph (1) of subdivision (a).

**P15** This permanently retained data shall be available for use in either a reinvestigation pursuant to subdivision (a) of Section 1785.16, an investigation where the consumer has filed a police report pursuant to subdivision (k) of Section 1785.16, or a restoration of a file involving the consumer.

**P16** If the permanently retained identifying information is retained in a consumer’s file, it shall be clearly identified in the file in order for an individual who reviews the file to easily distinguish between the permanently stored identifying information and any other identifying information that may be a part of the file.

**P17** This retention requirement shall not apply to data that is reported in error, that is obsolete, or that is found to be inaccurate through the results of a reinvestigation
initiated by a consumer pursuant to subdivision (a) of Section 1785.16.

**P18** (c) No consumer credit reporting agency may prohibit any user of any consumer credit report furnished by the consumer credit reporting agency from disclosing the contents of the consumer credit report to the consumer who is the subject of the report if adverse action may be taken by the user based in whole or in part on the consumer credit report.

**P19** The act of disclosure to the consumer by the user of the contents of a consumer credit report shall not be a basis for liability of the consumer credit reporting agency or the user under Section 1785.31.

**P20** (d) A consumer credit reporting agency shall provide a written notice to any person who regularly and in the ordinary course of business supplies information to the consumer credit reporting agency concerning any consumer or to whom a consumer credit report is
provided by the consumer credit reporting agency.

**P21** The notice shall specify the person’s obligations under this title.

**P22** Copies of the appropriate code sections shall satisfy the requirement of this subdivision.
-/

/-!
## Choices made where the text is open

- P04 applies only to a "new" prospective user. The header has no field for whether the user is new, so I require verifiedUserAndUses in every case. Header gap: a "newUser" fact may be needed.
- P02 is a duty to have procedures; I treat a missing user certification as a bar to furnishing. Confirm.
- P07 and P10 both depend on a retail seller dealing in person; I use one flag (retailSellerInPerson) for both, as the header does.
- P11 says paragraph (2) does not apply to mail applications; I assume retailSellerInPerson is false for those.
- Paragraph (3) "unless the prospective user verifies any address change": I treat the requirement as met if the credit is mailed to the solicitation address, or if the change was verified.
- "reasonable degree of certainty" in P07 is left to the caller, who supplies the matched count.
- Whether the P06 requirements are conditions in addition to the P05 grounds or part of them: I require both.
-/

/-!
## Points a checker marked as unclear or missing

- Whether P04 verification is a condition of furnishing or only a separate procedural duty; the code treats it as a condition, which is a fair reading of 'prior to furnishing'.
- P04's verification duty applies only to a 'new' prospective user; there is no field for new vs existing, so an existing user who was not re-verified (verifiedUserAndUses = false) is refused.
- P09's exclusion of mother's maiden name lives only in the doc of matchedCategories; it cannot be checked.
-/

namespace CaliforniaLaw.CIV.S1785_14

/-- Facts about one request for a consumer credit report (CIV 1785.14(a)). -/
structure Case where
  /-- P05: the agency has reasonable grounds to believe the report will be used for the purposes listed in Section 1785.11 (other than the P06 requirements below). -/
  groundsForListedPurpose : Bool := true
  /-- P04: the agency made a reasonable effort to verify the identity of a new prospective user and the uses it certified, before furnishing. -/
  verifiedUserAndUses : Bool := true
  /-- P02: the user identified itself and certified the purposes and no other use. -/
  userCertified : Bool := true
  /-- P07, P10: the user is a retail seller (Section 1802.3) intending to issue credit to a consumer who appears in person on an in-person application. -/
  retailSellerInPerson : Bool := false
  /-- P07: number of categories of identifying information matched with reasonable certainty (mother's maiden name excluded, P09). -/
  matchedCategories : Nat := 0
  /-- P10: the retail seller certified in writing that it instructs employees and agents to inspect photo identification at the time of the application. -/
  photoIdCertifiedInWriting : Bool := false
  /-- P12: the user intends to extend credit by mail pursuant to a mailed solicitation. -/
  creditByMailSolicitation : Bool := false
  /-- P12: the extension of credit will be mailed to the same address as on the solicitation. -/
  mailedToSolicitationAddress : Bool := true
  /-- P12: if the address differs, the user verified the change (e.g. by contacting the person). -/
  addressChangeVerified : Bool := false
  deriving DecidableEq, Repr

-- Helper for P06 "unless all of the following requirements are met":
-- (1) retail seller in person: "match at least three categories of identifying information"
-- (2) retail seller in person: certifies in writing that it instructs staff to inspect photo ID
-- (3) credit by mail on a solicitation: "mailed to the same address as on the solicitation unless
--     the prospective user verifies any address change"
-- A requirement that does not apply to the user's situation is met.
def sixthRequirementsMet (c : Case) : Bool :=
  (!c.retailSellerInPerson || decide (3 ≤ c.matchedCategories))
  && (!c.retailSellerInPerson || c.photoIdCertifiedInWriting)
  && (!c.creditByMailSolicitation || c.mailedToSolicitationAddress || c.addressChangeVerified)

/-- True if the agency is permitted to furnish the report (P02, P04-P12). Does not cover subdivisions (b)-(d). -/
-- P02 "These procedures shall require that prospective users ... identify themselves, certify
--     the purposes ..."; P04 "shall make a reasonable effort to verify the identity of a new
--     prospective user and the uses certified ... prior to furnishing";
-- P05 "No consumer credit reporting agency may furnish a consumer credit report to any person
--     unless the ... agency has reasonable grounds for believing ..."; P06 reasonable grounds
--     are missing "unless all of the following requirements are met".
def mayFurnish (c : Case) : Bool :=
  c.userCertified && c.verifiedUserAndUses && c.groundsForListedPurpose && sixthRequirementsMet c

#guard mayFurnish {} == true
#guard mayFurnish { userCertified := false } == false
#guard mayFurnish { verifiedUserAndUses := false } == false
#guard mayFurnish { groundsForListedPurpose := false } == false
#guard mayFurnish { retailSellerInPerson := true, matchedCategories := 3, photoIdCertifiedInWriting := true } == true
#guard mayFurnish { retailSellerInPerson := true, matchedCategories := 2, photoIdCertifiedInWriting := true } == false
#guard mayFurnish { retailSellerInPerson := true, matchedCategories := 4, photoIdCertifiedInWriting := true } == true
#guard mayFurnish { retailSellerInPerson := true, matchedCategories := 3, photoIdCertifiedInWriting := false } == false
#guard mayFurnish { retailSellerInPerson := false, matchedCategories := 0 } == true
#guard mayFurnish { creditByMailSolicitation := true } == true
#guard mayFurnish { creditByMailSolicitation := true, mailedToSolicitationAddress := false } == false
#guard mayFurnish { creditByMailSolicitation := true, mailedToSolicitationAddress := false, addressChangeVerified := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary request, all met (P02 P04 P05): all general requirements met
#guard (mayFurnish {} == true)

-- no grounds for listed purpose (P05): P05
#guard (mayFurnish {groundsForListedPurpose := false} == false)

-- user not verified (P04): verification required before furnishing
#guard (mayFurnish {verifiedUserAndUses := false} == false)

-- user did not certify (P02): procedures require certification
#guard (mayFurnish {userCertified := false} == false)

-- retail in person, 3 matched, photo certified (P07 P10): at least three matched
#guard (mayFurnish {retailSellerInPerson := true, matchedCategories := 3, photoIdCertifiedInWriting := true} == true)

-- retail in person, 2 matched (P07): under three
#guard (mayFurnish {retailSellerInPerson := true, matchedCategories := 2, photoIdCertifiedInWriting := true} == false)

-- retail in person, 4 matched (P07 P10): over three
#guard (mayFurnish {retailSellerInPerson := true, matchedCategories := 4, photoIdCertifiedInWriting := true} == true)

-- retail in person, no photo ID certification (P10): (2) required
#guard (mayFurnish {retailSellerInPerson := true, matchedCategories := 3, photoIdCertifiedInWriting := false} == false)

-- retail in person, nothing (P07 P10): neither requirement met
#guard (mayFurnish {retailSellerInPerson := true, matchedCategories := 0, photoIdCertifiedInWriting := false} == false)

-- not retail in person, zero matched (P07): (1),(2) only for in-person retail
#guard (mayFurnish {retailSellerInPerson := false, matchedCategories := 0, photoIdCertifiedInWriting := false} == true)

-- mail solicitation, same address (P12): (3) met
#guard (mayFurnish {creditByMailSolicitation := true, mailedToSolicitationAddress := true} == true)

-- mail solicitation, different address, unverified (P12): (3) not met
#guard (mayFurnish {creditByMailSolicitation := true, mailedToSolicitationAddress := false, addressChangeVerified := false} == false)

-- mail solicitation, different address, verified (P12): change verified
#guard (mayFurnish {creditByMailSolicitation := true, mailedToSolicitationAddress := false, addressChangeVerified := true} == true)

-- not mail solicitation, different address (P12): (3) only for mail solicitations
#guard (mayFurnish {creditByMailSolicitation := false, mailedToSolicitationAddress := false, addressChangeVerified := false} == true)

-- retail ok but mail address fails (P07 P10 P12): all requirements must be met
#guard (mayFurnish {retailSellerInPerson := true, matchedCategories := 3, photoIdCertifiedInWriting := true, creditByMailSolicitation := true, mailedToSolicitationAddress := false} == false)

-- retail ok, grounds lacking (P05 P07 P10): P05
#guard (mayFurnish {groundsForListedPurpose := false, retailSellerInPerson := true, matchedCategories := 3, photoIdCertifiedInWriting := true} == false)

end CaliforniaLaw.CIV.S1785_14

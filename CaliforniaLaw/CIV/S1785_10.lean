/-!
# Civil Code § 1785.10

Status: **passed**

## The law

Stats. 2002, Ch. 9, Sec. 2 (AB 1531, 2001-02 session). In force from 2003-01-01.

**P01** (a) Every consumer credit reporting agency shall, upon request and proper identification of any consumer, allow the consumer to visually inspect all files maintained regarding that consumer at the time of the request.

**P02** (b) Every consumer reporting agency, upon contact by a consumer by telephone, mail, or in person regarding information which may be contained in the agency files regarding that consumer, shall promptly advise the consumer of his or
her rights under Sections 1785.11.8, 1785.19, and 1785.19.5, and of the obligation of the agency to provide disclosure of the files in person, by mail, or by telephone pursuant to Section 1785.15, including the obligation of the agency to provide a decoded written version of the file or a written copy of the file with an explanation of any code, including any credit score used, and the key factors, as defined in Section 1785.15.1, if the consumer so requests that copy.

**P03** The disclosure shall be provided in the manner selected by the consumer, chosen from among any reasonable means available to the consumer credit reporting agency.

**P04** The agency shall determine the applicability of subdivision (1) of Section 1785.17 and, where applicable, the agency shall inform the consumer of the rights under that section.

**P05** (c) All information on a consumer in the files of a consumer credit reporting agency at the time of a
request for inspection under subdivision (a), shall be available for inspection, including the names, addresses and, if provided by the sources of information, the telephone numbers identified for customer service for the sources of information.

**P06** (d) (1) The consumer credit reporting agency shall also disclose the recipients of any consumer credit report on the consumer which the consumer credit reporting agency has furnished:

**P07** (A) For employment purposes within the two-year period preceding the request.

**P08** (B) For any other purpose within the 12-month period preceding the request.

**P09** (2) Disclosure of recipients of consumer credit reports for purposes of this subdivision shall include the name of the recipient or, if applicable, the
fictitious business name under which the recipient does business disclosed in full.

**P10** The identification shall also include the address and, if provided by the recipient, the telephone number identified for customer service for the recipient.

**P11** (e) The consumer credit reporting agency shall also disclose a record of all inquiries received by the agency in the 12-month period preceding the request that identified the consumer in connection with a credit transaction which is not initiated by the consumer.

**P12** This record of inquiries shall include the name, address and, if provided by the recipient, the telephone number identified for customer service for each recipient making an inquiry.

**P13** (f) Any consumer credit reporting agency when it is subject to the provisions of Section 1785.22 is exempted from the requirements of subdivisions (c), (d), and (e), only with regard to the provision of
the address and telephone number.

**P14** (g) Any consumer credit reporting agency, that provides a consumer credit report to another consumer credit reporting agency that procures the consumer credit report for the purpose of resale and is subject to Section 1785.22, is exempted from the requirements of subdivisions (d) and (e), only with regard to the provision of the address and telephone number regarding each prospective user to which the consumer credit report was sold.

**P15** (h) This section shall become operative on January 1, 2003.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not model whether an inquiry concerned a credit transaction the consumer did not initiate (P11). Consumer-initiated inquiries are outside (e), but the model gives only a lookback period, so no answer changes. The address/phone exemptions (P13, P14) and the inspection and advice duties (P01-P05) are also not modeled.
-/

namespace CaliforniaLaw.CIV.S1785_10

/-- Why a consumer credit report was furnished (P07, P08). -/
inductive Purpose where
  /-- P07: furnished for employment purposes. -/
  | employment
  /-- P08: furnished for any other purpose. -/
  | other
  deriving DecidableEq, Repr

/-- One question about a consumer credit report or inquiry disclosure (CIV 1785.10). -/
structure Case where
  /-- P06-P08: the purpose for which the report was furnished. -/
  purpose : Purpose := Purpose.other
  /-- P11: the item in question is an inquiry (not a furnished report) that identified the consumer in connection with a credit transaction not initiated by the consumer. -/
  isInquiry : Bool := false
  deriving DecidableEq, Repr

/- (d)(1)(A) "For employment purposes within the two-year period preceding the request."
   (B) "For any other purpose within the 12-month period preceding the request."
   (e) "a record of all inquiries received by the agency in the 12-month period preceding the request"
   Inquiries are checked first: an inquiry is always 12 months, whatever the purpose field says. -/
/-- Number of months before the consumer's request within which the agency must disclose the recipient (P06-P08) or inquiry (P11). Employment-purpose reports: 24 months; other reports: 12 months; inquiries: 12 months. Does NOT cover address/telephone exemptions. -/
def lookbackMonths (c : Case) : Nat :=
  if c.isInquiry then 12
  else match c.purpose with
    | Purpose.employment => 24
    | Purpose.other => 12

#guard lookbackMonths { purpose := Purpose.employment } = 24
#guard lookbackMonths { purpose := Purpose.other } = 12
#guard lookbackMonths {} = 12
#guard lookbackMonths { isInquiry := true } = 12
#guard lookbackMonths { isInquiry := true, purpose := Purpose.employment } = 12
#guard lookbackMonths { isInquiry := false, purpose := Purpose.employment } = 24
#guard lookbackMonths { purpose := Purpose.employment } ≠ lookbackMonths { purpose := Purpose.other }
#guard lookbackMonths { purpose := Purpose.other, isInquiry := true } = 12

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employment report: two years (P06 P07): two-year period for employment purposes
#guard (lookbackMonths { purpose := Purpose.employment, isInquiry := false } == 24)

-- employment report (decide) (P07): two years = 24 months
#guard (decide (lookbackMonths { purpose := Purpose.employment } = 24))

-- employment report not 12 (P07 P08): employment uses two years, not 12 months
#guard ((lookbackMonths { purpose := Purpose.employment } != 12) == true)

-- employment longer than other (P07 P08): 24 > 12
#guard (decide (lookbackMonths { purpose := Purpose.employment } > lookbackMonths { purpose := Purpose.other }))

-- other report: 12 months (P06 P08): any other purpose within 12 months
#guard (lookbackMonths { purpose := Purpose.other, isInquiry := false } == 12)

-- defaults (P08): default purpose is other
#guard (lookbackMonths {} == 12)

-- other report not 24 (P08): 12 months for other purposes
#guard ((lookbackMonths { purpose := Purpose.other } != 24) == true)

-- inquiry: 12 months (P11): inquiries in the 12-month period
#guard (lookbackMonths { purpose := Purpose.other, isInquiry := true } == 12)

-- inquiry with employment purpose flag (P11): inquiries use 12 months regardless
#guard (lookbackMonths { purpose := Purpose.employment, isInquiry := true } == 12)

-- inquiry with employment flag (decide) (P11): inquiry rule is 12 months
#guard (decide (lookbackMonths { purpose := Purpose.employment, isInquiry := true } = 12))

-- inquiry equals other report (P08 P11): both 12 months
#guard ((lookbackMonths { isInquiry := true } == lookbackMonths { purpose := Purpose.other }) == true)

-- employment report vs employment-flag inquiry (P07 P11): 24 - 12 = 12
#guard (decide (lookbackMonths { purpose := Purpose.employment } - lookbackMonths { purpose := Purpose.employment, isInquiry := true } = 12))

end CaliforniaLaw.CIV.S1785_10

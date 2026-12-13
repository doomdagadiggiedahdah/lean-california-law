/-!
# Business and Professions Code § 17550.54

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** (a) The Secretary of State shall not file articles for the incorporation of the Travel Consumer Restitution Corporation or an amendment to the articles unless the office of the Attorney General has issued written approval of the articles or amendment.

**P02** (b) The Travel Consumer Restitution Corporation shall not adopt any bylaws or amendments thereto without the written consent of the office of the Attorney General.

**P03** If the office of the Attorney General does not approve or
disapprove any bylaws or amendments within 60 days of receipt, such bylaws or amendments shall be deemed to be approved.
-/

/-!
## Choices made where the text is open

- Is deemed approval reached on day 60 or only after day 60 (day 61)? I used after day 60 (days > 60).
- If the Attorney General's office disapproves within 60 days, bylaws cannot be adopted; if it disapproves after 60 days, are they already deemed approved? I treated them as deemed approved.
- Is "approved" in the 60-day clause the same as "written consent" in (b)? I treated them as the same.
- Exactly 60 days after receipt with no action and no consent: whether "within 60 days" has run out on day 60 or only on day 61 is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- the code counts day 60 as still 'within 60 days', so deemed approval starts on day 61. This is a fair reading of the day count.
- agActedWithin60Days does not say whether the AG approved or disapproved. A timely approval that was not also recorded as agWrittenConsentToBylaws gives false. This is only correct if every approval is treated as written consent.
-/

namespace CaliforniaLaw.BPC.S17550_54

/-- Facts about the Travel Consumer Restitution Corporation's articles and bylaws. -/
structure Case where
  /-- The office of the Attorney General has issued written approval of the articles or amendment to the articles (P01). -/
  agWrittenApprovalOfArticles : Bool := false
  /-- The office of the Attorney General gave written consent to the bylaws or amendment (P02). -/
  agWrittenConsentToBylaws : Bool := false
  /-- The Attorney General's office approved or disapproved the bylaws or amendment within 60 days of receipt (P03). -/
  agActedWithin60Days : Bool := false
  /-- Days elapsed since the Attorney General's office received the bylaws or amendment (P03). -/
  daysSinceBylawsReceipt : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the Secretary of State may file the articles of incorporation or amendment (true) or not (false), per (a). -/
-- "(a) The Secretary of State shall not file articles for the incorporation of the Travel
-- Consumer Restitution Corporation or an amendment to the articles unless the office of the
-- Attorney General has issued written approval of the articles or amendment."
def mayFileArticles (c : Case) : Bool :=
  c.agWrittenApprovalOfArticles

/-- Whether the corporation may adopt the bylaws or amendment (true) or not (false), per (b): written consent, or deemed approval when the Attorney General's office neither approved nor disapproved within 60 days of receipt. -/
-- "(b) The Travel Consumer Restitution Corporation shall not adopt any bylaws or amendments
-- thereto without the written consent of the office of the Attorney General. If the office
-- of the Attorney General does not approve or disapprove any bylaws or amendments within 60
-- days of receipt, such bylaws or amendments shall be deemed to be approved."
-- Reading: day 60 is still "within 60 days"; deemed approval starts when more than 60 days
-- have passed with no action.
def mayAdoptBylaws (c : Case) : Bool :=
  c.agWrittenConsentToBylaws ||
  (!c.agActedWithin60Days && decide (c.daysSinceBylawsReceipt > 60))

#guard mayFileArticles { agWrittenApprovalOfArticles := true } == true
#guard mayFileArticles {} == false
#guard mayFileArticles { agWrittenConsentToBylaws := true, daysSinceBylawsReceipt := 100 } == false
#guard mayAdoptBylaws { agWrittenConsentToBylaws := true } == true
#guard mayAdoptBylaws {} == false
#guard mayAdoptBylaws { daysSinceBylawsReceipt := 60 } == false
#guard mayAdoptBylaws { daysSinceBylawsReceipt := 61 } == true
#guard mayAdoptBylaws { daysSinceBylawsReceipt := 59 } == false
#guard mayAdoptBylaws { agActedWithin60Days := true, daysSinceBylawsReceipt := 90 } == false
#guard mayAdoptBylaws { agActedWithin60Days := true, agWrittenConsentToBylaws := true, daysSinceBylawsReceipt := 10 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- articles approved (P01): written approval issued
#guard (mayFileArticles {agWrittenApprovalOfArticles := true} == true)

-- articles not approved (P01): no written approval
#guard (mayFileArticles {agWrittenApprovalOfArticles := false} == false)

-- bylaws consent does not cover articles (P01 P02): articles need their own approval
#guard (mayFileArticles {agWrittenApprovalOfArticles := false, agWrittenConsentToBylaws := true, daysSinceBylawsReceipt := 100} == false)

-- bylaws consent (P02): written consent
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := true} == true)

-- no consent, day 0 (P02 P03): no consent, 60 days not passed
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := false, daysSinceBylawsReceipt := 0} == false)

-- no consent, day 59 (P02 P03): still within 60 days
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := false, agActedWithin60Days := false, daysSinceBylawsReceipt := 59} == false)

-- no action, day 61 (P03): deemed approved after 60 days without action
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := false, agActedWithin60Days := false, daysSinceBylawsReceipt := 61} == true)

-- no action, day 365 (P03): deemed approved
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := false, agActedWithin60Days := false, daysSinceBylawsReceipt := 365} == true)

-- AG acted, no consent, day 100 (P02 P03): AG acted (disapproved) within 60 days; no deemed approval
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := false, agActedWithin60Days := true, daysSinceBylawsReceipt := 100} == false)

-- consent and acted, day 10 (P02): written consent
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := true, agActedWithin60Days := true, daysSinceBylawsReceipt := 10} == true)

-- articles approved does not cover bylaws (P01 P02): bylaws need own consent
#guard (mayAdoptBylaws {agWrittenApprovalOfArticles := true, agWrittenConsentToBylaws := false, daysSinceBylawsReceipt := 5} == false)

-- articles approved and bylaws pending (P01): articles approval is independent
#guard (mayFileArticles {agWrittenApprovalOfArticles := true, daysSinceBylawsReceipt := 5} == true)

-- consent, day 0 (P02): consent suffices immediately
#guard (mayAdoptBylaws {agWrittenConsentToBylaws := true, daysSinceBylawsReceipt := 0} == true)

end CaliforniaLaw.BPC.S17550_54

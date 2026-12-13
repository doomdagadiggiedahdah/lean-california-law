/-!
# Civil Code § 1785.17

Status: **passed**

## The law

Stats. 1992, Ch. 1194, Sec. 8 (AB 1629, 1991-92 session). In force from 1993-07-01.

**P01** (a) Except as otherwise provided, a consumer credit reporting agency may impose a reasonable charge upon a consumer, as follows:

**P02** (1) For making a disclosure pursuant to Section 1785.10 or 1785.15, the consumer credit reporting agency may charge a fee not exceeding eight dollars ($8).

**P03** (2) For furnishing a notification, statement, or summary, to any person pursuant to subdivision (h) of Section 1785.16, the
consumer credit reporting agency may charge a fee not exceeding the charge that it would impose on each designated recipient for a consumer credit report, and the amount of the charge shall be indicated to the consumer before furnishing the notification, statement, or summary.

**P04** (b) A consumer credit reporting agency shall make all disclosures pursuant to Sections 1785.10 and 1785.15 and furnish all consumer reports pursuant to Section 1785.16 without charge, if requested by the consumer within 60 days after receipt by the consumer of a notification of adverse action pursuant to Section 1785.20 or of a notification from a debt collection agency affiliated with the consumer credit reporting agency stating that the consumer’s credit rating may be or has been adversely affected.

**P05** (c) A consumer credit reporting agency shall not impose any charge for (1) providing notice to a consumer
required under Section 1785.16 or (2) notifying a person pursuant to subdivision (h) of Section 1785.16 of the deletion of any information which is found to be inaccurate or which can no longer be verified, if the consumer designates that person to the consumer credit reporting agency before the end of the 30-day period beginning on that date of notice under subdivision (d) of Section 1785.16.
-/

/-!
## Choices made where the text is open

- A consumer report under Section 1785.16 requested outside the 60 days: the section sets no cap. I used $8 (800 cents); please decide the right figure or whether the cap is only "reasonable".
- P04 free reports "pursuant to Section 1785.16" versus P03 notifications under 1785.16(h): I treat notifications to persons as not free under P04 (capped by P03). Please confirm.
- P05's "if the consumer designates that person" attaches only to (2) deletion notices; (1) notice to the consumer is always free. A deletion notice without timely designation is capped under P03.
- "Reasonable charge" and "except as otherwise provided" (P01) are not modelled.
- P04: the 60-day free rule is modelled with a single flag covering both triggering notices.
- Report under 1785.16 requested outside the 60-day window: this section sets no fee cap for it.
- Deletion notice where the person was not designated within the 30-day period: unclear whether P03's recipient-charge cap applies or something else does.
- Notification to a person under 1785.16(h) requested within 60 days: P04 lists disclosures and consumer reports but not notifications, so it is unclear whether it makes them free.
-/

/-!
## Points a checker marked as unclear or missing

- for a 1785.16 consumer report not requested within the 60-day window, the section states no fee. P01 allows charges only 'as follows', which could mean nothing may be charged, or the matter may be left to other law. The code invents an $8 cap (P02 covers only 1785.10/1785.15 disclosures). The text gives no definite figure, so this is not listed as a counterexample, but the 800 is not supported by the section.
- whether P04's 'furnish all consumer reports pursuant to Section 1785.16' includes notifications/statements/summaries under 1785.16(h); the code keeps the P03 charge even within 60 days.
- '30-day period beginning on that date of notice' — boolean designatedWithin30Days avoids the day-count off-by-one question.
- P03 requires the amount to be indicated to the consumer before furnishing; not modeled. requestedWithin60Days merges the two triggers in P04 (1785.20 notice, affiliated debt-collector notice); the affiliation condition can't be checked.
-/

namespace CaliforniaLaw.CIV.S1785_17

/-- The service the consumer asks the agency for. -/
inductive Service where
  /-- P02: a disclosure under Section 1785.10 or 1785.15. -/
  | disclosure
  /-- P03: furnishing a notification, statement or summary to a person under Section 1785.16(h). -/
  | notificationToPerson
  /-- P04: furnishing a consumer report under Section 1785.16. -/
  | reportUnder1785_16
  /-- P05: giving the consumer notice required under Section 1785.16. -/
  | noticeUnder1785_16
  /-- P05: notifying a designated person of deletion of inaccurate or unverifiable information under Section 1785.16(h). -/
  | deletionNotice
  deriving DecidableEq, Repr

/-- Facts of a consumer's request to a consumer credit reporting agency. -/
structure Case where
  /-- The service requested. -/
  service : Service := Service.disclosure
  /-- P04: request made within 60 days after the consumer received a Section 1785.20 adverse-action notice or a notice from an affiliated debt collection agency that credit rating may be or was adversely affected. -/
  requestedWithin60Days : Bool := false
  /-- P05: the consumer designated the person to the agency before the 30-day period beginning on the date of notice under Section 1785.16(d) ended. -/
  designatedWithin30Days : Bool := false
  /-- P03: in cents, the charge the agency would impose on each designated recipient for a consumer credit report. -/
  recipientReportChargeCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum charge in cents the agency may impose for the service (P01-P05); 0 if it must be free. Does NOT cover whether the charge is "reasonable" or exceptions elsewhere ("except as otherwise provided"). -/
-- P02: "may charge a fee not exceeding eight dollars ($8)."
-- P03: "a fee not exceeding the charge that it would impose on each designated recipient for a
-- consumer credit report"
-- P04: "shall make all disclosures pursuant to Sections 1785.10 and 1785.15 and furnish all
-- consumer reports pursuant to Section 1785.16 without charge, if requested by the consumer
-- within 60 days ..."
-- P05: "shall not impose any charge for (1) providing notice to a consumer required under
-- Section 1785.16 or (2) notifying a person pursuant to subdivision (h) ... of the deletion ...
-- if the consumer designates that person ... before the end of the 30-day period"
-- Choices: the condition in P05 attaches to (2) only; (1) is always free. A deletion notice
-- without timely designation falls back to the P03 cap. A report under 1785.16 not requested
-- in the 60 days has no stated cap; I use the $8 cap (see the open points above).
def maxChargeCents (c : Case) : Nat :=
  match c.service with
  | Service.disclosure => if c.requestedWithin60Days then 0 else 800
  | Service.notificationToPerson => c.recipientReportChargeCents
  | Service.reportUnder1785_16 => if c.requestedWithin60Days then 0 else 800
  | Service.noticeUnder1785_16 => 0
  | Service.deletionNotice =>
      if c.designatedWithin30Days then 0 else c.recipientReportChargeCents

#guard maxChargeCents { service := Service.disclosure } == 800
#guard maxChargeCents { service := Service.disclosure, requestedWithin60Days := true } == 0
#guard maxChargeCents { service := Service.notificationToPerson, recipientReportChargeCents := 1200 } == 1200
#guard maxChargeCents { service := Service.notificationToPerson, recipientReportChargeCents := 0 } == 0
#guard maxChargeCents { service := Service.notificationToPerson, recipientReportChargeCents := 500, requestedWithin60Days := true } == 500
#guard maxChargeCents { service := Service.reportUnder1785_16, requestedWithin60Days := true } == 0
#guard maxChargeCents { service := Service.reportUnder1785_16 } == 800
#guard maxChargeCents { service := Service.noticeUnder1785_16 } == 0
#guard maxChargeCents { service := Service.noticeUnder1785_16, designatedWithin30Days := true } == 0
#guard maxChargeCents { service := Service.deletionNotice, designatedWithin30Days := true, recipientReportChargeCents := 900 } == 0
#guard maxChargeCents { service := Service.deletionNotice, recipientReportChargeCents := 900 } == 900

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- disclosure, ordinary (P01 P02): not exceeding $8
#guard (maxChargeCents { service := Service.disclosure } == 800)

-- disclosure within 60 days of adverse notice (P04): without charge
#guard (maxChargeCents { service := Service.disclosure, requestedWithin60Days := true } == 0)

-- disclosure ignores recipient charge (P02): $8 cap for disclosures
#guard (maxChargeCents { service := Service.disclosure, recipientReportChargeCents := 2000 } == 800)

-- notification to person, recipient charge $12.50 (P03): not exceeding recipient report charge
#guard (maxChargeCents { service := Service.notificationToPerson, recipientReportChargeCents := 1250 } == 1250)

-- notification to person, recipient charge $7.99 (P03): not exceeding recipient report charge
#guard (maxChargeCents { service := Service.notificationToPerson, recipientReportChargeCents := 799 } == 799)

-- notification to person, recipient charge 0 (P03): cap equals recipient charge
#guard (maxChargeCents { service := Service.notificationToPerson, recipientReportChargeCents := 0 } == 0)

-- 1785.16 report within 60 days (P04): without charge
#guard (maxChargeCents { service := Service.reportUnder1785_16, requestedWithin60Days := true } == 0)

-- notice under 1785.16 (P05): no charge for notice to consumer
#guard (maxChargeCents { service := Service.noticeUnder1785_16 } == 0)

-- notice under 1785.16 with other flags (P05): P05(1) has no designation condition
#guard (maxChargeCents { service := Service.noticeUnder1785_16, designatedWithin30Days := false, recipientReportChargeCents := 500 } == 0)

-- notice under 1785.16 within 60 days (P04 P05): free
#guard (maxChargeCents { service := Service.noticeUnder1785_16, requestedWithin60Days := true } == 0)

-- deletion notice, designated in time (P05): no charge
#guard (maxChargeCents { service := Service.deletionNotice, designatedWithin30Days := true } == 0)

-- deletion notice, designated in time, recipient charge set (P05): no charge overrides P03 cap
#guard (maxChargeCents { service := Service.deletionNotice, designatedWithin30Days := true, recipientReportChargeCents := 1000 } == 0)

-- disclosure within 60 days and designated (P04): free under P04
#guard (maxChargeCents { service := Service.disclosure, requestedWithin60Days := true, designatedWithin30Days := true } == 0)

end CaliforniaLaw.CIV.S1785_17

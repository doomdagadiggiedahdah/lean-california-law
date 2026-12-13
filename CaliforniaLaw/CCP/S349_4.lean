/-!
# Code of Civil Procedure § 349.4

Status: **passed**

## The law

Stats. 1977, Ch. 7. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** All acts and proceedings heretofore or hereafter taken under color of law for the formation, organization or incorporation of, or for any change in the territorial boundaries of, any city, county, city and county, special district, public corporation or other public entity, or improvement district, annexed area or zone within any of the foregoing, and for the authorization, issuance, sale, or exchange of bonds of the entity or the territory thereof may be confirmed, validated, and declared legally effective in the manner provided in this section.

**P02** The legislative body of the entity may instruct its clerk or secretary to mail a
notice to all owners of property within the entity, within the improvement district or zone, or within the annexed area, as the case may be, as their names and addresses appear on the last equalized county assessment roll, or as known to the clerk or secretary.

**P03** Such notice shall include the name of the entity, the date the entity or the zone or improvement district therein was ordered formed or its territory changed by annexation or otherwise, as the case may be, the amount of bonds authorized, if any, and a statement that commencing with the date of mailing of said notice there shall be a 60-calendar-day period during which period any property owner may file an action contesting the validity of the formation of the entity, or of such improvement district or zone, or of such change of boundaries by annexation or otherwise, as the case may be, or the validity of the bond authorization, if any.

**P04** The clerk or secretary shall make and file with the legislative body of the entity a certificate of mailing of the
notices.

**P05** The legislative body of the entity may order the clerk or secretary to include in such notice such other additional information that it deems pertinent.

**P06** If no action is filed during such 60-day period, the formation of the entity or of such improvement district or zone, or the change of boundaries by annexation or otherwise, as the case may be, and the bond authorization, if any, are valid and uncontestable.
-/

/-!
## Choices made where the text is open

- Is the certificate of mailing (P04) a condition of uncontestability? The text does not say so; the rule ignores it.
- Is the notice's mailing to all owners and its required contents a condition of the P06 effect? P06 only says "such 60-day period", which depends on the notice; the rule requires both.
- Day counting: the period commences "with the date of mailing", so the rule treats it as over once daysSinceMailing >= 60. If the mailing day is not counted, it would need > 60. Confirm.
- "Within 60 days" in the header's actionFiledWithin60Days is taken as the same window as the "60-calendar-day period" in P03 and the "60-day period" in P06 (different wording).
- Is a notice mailed without full coverage of owners (e.g. a missed owner) still effective? Not stated; the rule requires all owners.
- The header's isUncontestable covers all three subjects (formation, boundary change, bonds) as one yes/no.
- daysSinceMailing = 60: whether the 60-calendar-day period "commencing with the date of mailing" has ended depends on whether the mailing day counts as day 1.
- Certificate of mailing not filed (P04): the section requires it but does not say whether the lack of it stops P06 from applying.
- Notice missing required contents (P03): unclear whether a defective notice still starts the 60-day period.
- Notice not mailed to all owners (P02): unclear whether partial mailing still starts the period.
-/

/-!
## Points a checker marked as unclear or missing

- day counting. The 60-calendar-day period 'commences with the date of mailing'. The code treats 60 elapsed days as the end of the period, with the mailing date as day 1. Counting the mailing date plus 60 more days would also be a fair reading, which would make the period end one day later.
- the code makes mailing to all owners (P02) and full required contents (P03) conditions for validation. The section does not say what a defective notice does. Requiring them is a fair reading, since the notice under P06 is 'such' notice. The certificate of mailing (P04) is not a condition, which is also fair.
- the P01 scope (acts under color of law for formation, boundary change or bonds of a public entity, district, zone or annexed area) has no field. The code can therefore return true for a matter outside the section's scope.
-/

namespace CaliforniaLaw.CCP.S349_4

/-- Facts for CCP 349.4 (P01-P06): mailed notice and 60-day contest period for formation, boundary changes and bonds of public entities. -/
structure Case where
  /-- A notice was mailed to property owners (P02). -/
  noticeMailed : Bool := false
  /-- The notice was mailed to all owners of property in the entity, zone, district or annexed area, per the last equalized assessment roll or as known to the clerk (P02). -/
  mailedToAllOwners : Bool := false
  /-- The notice included the entity name, the date of formation or change, the bond amount authorized if any, and the statement of the 60-calendar-day contest period starting at mailing (P03). -/
  noticeHasRequiredContents : Bool := false
  /-- The clerk or secretary made and filed a certificate of mailing with the legislative body (P04). -/
  certificateOfMailingFiled : Bool := false
  /-- Calendar days elapsed since the date of mailing (P03, P06). -/
  daysSinceMailing : Nat := 0
  /-- Some action contesting validity was filed within the 60 days after mailing (P03, P06). -/
  actionFiledWithin60Days : Bool := false
  deriving DecidableEq, Repr

/-- True if the formation, boundary change, and bond authorization covered by the notice are valid and uncontestable under P06.
Does NOT cover validity by other means or the outcome of a filed action. -/
-- P02: "mail a notice to all owners of property within the entity ..."
-- P03: "Such notice shall include the name of the entity, the date ... , the amount of bonds
-- authorized, if any, and a statement that commencing with the date of mailing of said notice
-- there shall be a 60-calendar-day period ..."
-- P06: "If no action is filed during such 60-day period, the formation ... and the bond
-- authorization, if any, are valid and uncontestable."
-- Reading: the notice was mailed to all owners with the required contents, the 60 days have
-- run (the mailing date counts as day 1, so 60 elapsed days means the period is over), and no
-- action was filed. The certificate of mailing (P04) is NOT treated as a condition.
def isUncontestable (c : Case) : Bool :=
  c.noticeMailed && c.mailedToAllOwners && c.noticeHasRequiredContents
  && decide (60 ≤ c.daysSinceMailing) && !c.actionFiledWithin60Days

#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 60 } = true
#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 59 } = false
#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 61 } = true
#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 90, actionFiledWithin60Days := true } = false
#guard isUncontestable { mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 90 } = false
#guard isUncontestable { noticeMailed := true, noticeHasRequiredContents := true, daysSinceMailing := 90 } = false
#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, daysSinceMailing := 90 } = false
#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 90, certificateOfMailingFiled := true } = true
#guard isUncontestable { noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, daysSinceMailing := 90 } = true
#guard isUncontestable {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all done, 61 days, no action (P02 P03 P04 P06): 60-day period over with no action filed
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 61} == true)

-- all done, 100 days, no action (P06): period over, no action
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 100} == true)

-- all done, 365 days, no action (P06): period over, no action
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 365} == true)

-- action filed, 61 days (P06): action filed during period
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 61, actionFiledWithin60Days := true} == false)

-- action filed, 365 days (P06): action filed during period
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 365, actionFiledWithin60Days := true} == false)

-- action filed, 30 days (P06): action filed
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 30, actionFiledWithin60Days := true} == false)

-- 0 days since mailing (P03 P06): period has just started
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 0} == false)

-- 30 days since mailing (P03 P06): period still running
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 30} == false)

-- 59 days since mailing (P03 P06): period not yet over under any counting
#guard (isUncontestable {noticeMailed := true, mailedToAllOwners := true, noticeHasRequiredContents := true, certificateOfMailingFiled := true, daysSinceMailing := 59} == false)

-- no notice mailed, 100 days (P02 P06): no mailing, no 60-day period ever started
#guard (isUncontestable {daysSinceMailing := 100} == false)

-- no notice mailed, 61 days, other flags set (P02 P06): no notice mailed
#guard (isUncontestable {noticeMailed := false, mailedToAllOwners := false, noticeHasRequiredContents := true, certificateOfMailingFiled := false, daysSinceMailing := 61} == false)

-- nothing (P06): no notice, no period
#guard (isUncontestable {} == false)

end CaliforniaLaw.CCP.S349_4

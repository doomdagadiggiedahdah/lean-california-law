/-!
# Code of Civil Procedure § 413.20

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** If a summons is served by mail pursuant to this chapter, the provisions of Section 1013 that extend the time for exercising a right or doing an act shall not extend any time specified in this title.
-/

/-!
## Choices made where the text is open

- The enactment date is only known to be between 1969-01-01 and 1971-01-01; the rule does not depend on it.
- "Pursuant to this chapter" and "specified in this title" are taken as given facts in the header.
-/

/-!
## Points a checker marked as unclear or missing

- 'served by mail pursuant to this chapter' is one Bool. Mail service that is not under this chapter must be entered as false. That is fair, but the name summonsServedByMail could mislead a user into setting it true for any mail service.
- the section bars only the extension that comes from Section 1013. The model returns 0 extension days, not 0 days from every source, which matches the text.
-/

namespace CaliforniaLaw.CCP.S413_20

/-- Facts about a time period and service of summons. -/
structure Case where
  /-- The summons was served by mail pursuant to this chapter (P01). -/
  summonsServedByMail : Bool := false
  /-- The time in question is a time specified in this title (P01). -/
  timeSpecifiedInThisTitle : Bool := false
  /-- Days that Section 1013 would otherwise add to the time for the right or act, absent this section (P01). -/
  section1013ExtensionDays : Nat := 0
  deriving DecidableEq, Repr

/-- Number of days Section 1013 extends the time in question (P01): zero when the summons was served by mail and the time is specified in this title; otherwise the Section 1013 extension. Does NOT cover the length of the base time period. -/
-- P01: "If a summons is served by mail pursuant to this chapter, the provisions of Section 1013 that
-- extend the time for exercising a right or doing an act shall not extend any time specified in this title."
def extensionDays (c : Case) : Nat :=
  if c.summonsServedByMail && c.timeSpecifiedInThisTitle then 0 else c.section1013ExtensionDays

#guard extensionDays {} = 0
#guard extensionDays { section1013ExtensionDays := 5 } = 5
#guard extensionDays { summonsServedByMail := true, section1013ExtensionDays := 5 } = 5
#guard extensionDays { timeSpecifiedInThisTitle := true, section1013ExtensionDays := 5 } = 5
#guard extensionDays { summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 5 } = 0
#guard extensionDays { summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 0 } = 0
#guard extensionDays { summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 1 } = 0
#guard extensionDays { summonsServedByMail := true, section1013ExtensionDays := 1 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mail, title time, 5 days (P01): 1013 shall not extend time in this title
#guard (extensionDays {summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 5} == 0)

-- mail, other time, 5 days (P01): limit only applies to times in this title
#guard (extensionDays {summonsServedByMail := true, timeSpecifiedInThisTitle := false, section1013ExtensionDays := 5} == 5)

-- not mail, title time, 5 days (P01): only when summons served by mail
#guard (extensionDays {summonsServedByMail := false, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 5} == 5)

-- not mail, other time, 10 days (P01): section inapplicable
#guard (extensionDays {section1013ExtensionDays := 10} == 10)

-- mail, title, 0 days (P01): zero
#guard (extensionDays {summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 0} == 0)

-- defaults (P01): no extension
#guard (extensionDays {} == 0)

-- mail, title, 2 days (P01): barred
#guard (extensionDays {summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 2} == 0)

-- mail, other time, 2 days (P01): not in this title
#guard (extensionDays {summonsServedByMail := true, section1013ExtensionDays := 2} == 2)

-- not mail, title, 0 days (P01): 1013 adds nothing
#guard (extensionDays {timeSpecifiedInThisTitle := true, section1013ExtensionDays := 0} == 0)

-- not mail, title, 2 days (P01): not served by mail
#guard (extensionDays {timeSpecifiedInThisTitle := true, section1013ExtensionDays := 2} == 2)

-- not mail, other, 0 days (P01): nothing
#guard (extensionDays {section1013ExtensionDays := 0} == 0)

-- mail, title, 100 days (P01): barred regardless of size
#guard (extensionDays {summonsServedByMail := true, timeSpecifiedInThisTitle := true, section1013ExtensionDays := 100} == 0)

end CaliforniaLaw.CCP.S413_20

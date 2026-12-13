/-!
# Business and Professions Code § 17539.6

Status: **passed**

## The law

Stats. 1992, Ch. 944, Sec. 3 (AB 2746, 1991-92 session). In force from 1993-01-01.

**P01** Any broadcast or print advertisement or notice that contains a 900 number shall be written or spoken in the same language as the language used in a recorded message or by a live operator of the 900 number call.
-/

/-!
## Choices made where the text is open

- "A recorded message or by a live operator": if both exist and use different languages, must the ad match both or either? I accept a match with either.
- If a 900 number call has neither a recorded message nor a live operator, I treat the ad as not complying (no language to match). A person should decide if it should comply.
- Ads that are not broadcast or print are treated as complying (outside the rule).
- Ad with a 900 number where neither a recorded message nor a live operator language is known (both none).
- Recorded message and live operator use different languages and the ad matches only one of them.
- Whether `Lang.other "Spanish"` counts as the same language as `Lang.spanish`.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'a recorded message or ... a live operator'. When the recorded message and the live operator use different languages, the code accepts an ad that matches either one. That is a fair reading of 'or'.
- If a 900 number has neither a recorded message nor a live operator, the code says the ad does not comply. With no call language to match, it could also be read as no violation.
- Each fact holds a single language. An ad or a call that uses more than one language, or a recorded message in several languages, cannot be expressed.
-/

namespace CaliforniaLaw.BPC.S17539_6

/-- Languages that can be used. -/
inductive Lang where
  | english
  | spanish
  | other (name : String)
  deriving DecidableEq, Repr

/-- Facts about a broadcast or print advertisement (BPC 17539.6). -/
structure Case where
  /-- P01: the advertisement or notice is broadcast or print. -/
  isBroadcastOrPrint : Bool := true
  /-- P01: the advertisement or notice contains a 900 number. -/
  contains900Number : Bool := false
  /-- P01: language in which the advertisement is written or spoken. -/
  adLanguage : Lang := Lang.english
  /-- P01: language of the recorded message on the 900 number call, if there is one. -/
  recordedMessageLanguage : Option Lang := none
  /-- P01: language used by a live operator of the 900 number call, if there is one. -/
  liveOperatorLanguage : Option Lang := none
  deriving DecidableEq, Repr

/-- P01: whether the advertisement complies (true), i.e. it has no 900 number or is in the same language as the recorded message or live operator. Does not cover penalties. -/
-- "Any broadcast or print advertisement or notice that contains a 900 number shall be written or
-- spoken in the same language as the language used in a recorded message or by a live operator of
-- the 900 number call."
-- "or" is read as: matching either one that exists is enough. If a 900 number has neither a
-- recorded message nor a live operator language, there is nothing to match and the ad does not
-- comply (see the open points above). Ads that are not broadcast or print are outside the rule.
def adComplies (c : Case) : Bool :=
  !c.isBroadcastOrPrint || !c.contains900Number ||
  decide (c.recordedMessageLanguage = some c.adLanguage) ||
  decide (c.liveOperatorLanguage = some c.adLanguage)

#guard adComplies {} = true
#guard adComplies { contains900Number := true } = false
#guard adComplies { contains900Number := true, recordedMessageLanguage := some Lang.english } = true
#guard adComplies { contains900Number := true, recordedMessageLanguage := some Lang.spanish } = false
#guard adComplies { contains900Number := true, liveOperatorLanguage := some Lang.english } = true
#guard adComplies { contains900Number := true, adLanguage := Lang.spanish, liveOperatorLanguage := some Lang.english } = false
#guard adComplies { contains900Number := true, recordedMessageLanguage := some Lang.spanish, liveOperatorLanguage := some Lang.english } = true
#guard adComplies { contains900Number := true, isBroadcastOrPrint := false } = true
#guard adComplies { contains900Number := true, adLanguage := Lang.other "French", recordedMessageLanguage := some (Lang.other "French") } = true
#guard adComplies { contains900Number := true, adLanguage := Lang.other "French", recordedMessageLanguage := some (Lang.other "German") } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no 900 number, languages differ (P01): rule only covers ads containing a 900 number
#guard (adComplies {contains900Number := false, adLanguage := Lang.english, recordedMessageLanguage := some Lang.spanish} == true)

-- no 900 number, nothing else (P01): no 900 number
#guard (adComplies {} == true)

-- not broadcast or print (P01): only broadcast or print ads are covered
#guard (adComplies {isBroadcastOrPrint := false, contains900Number := true, adLanguage := Lang.english, recordedMessageLanguage := some Lang.spanish} == true)

-- English ad, English recording (P01): same language
#guard (adComplies {contains900Number := true, adLanguage := Lang.english, recordedMessageLanguage := some Lang.english} == true)

-- English ad, Spanish recording (P01): different language
#guard (adComplies {contains900Number := true, adLanguage := Lang.english, recordedMessageLanguage := some Lang.spanish} == false)

-- Spanish ad, Spanish live operator (P01): same language as live operator
#guard (adComplies {contains900Number := true, adLanguage := Lang.spanish, liveOperatorLanguage := some Lang.spanish} == true)

-- English ad, Spanish live operator (P01): different language
#guard (adComplies {contains900Number := true, adLanguage := Lang.english, liveOperatorLanguage := some Lang.spanish} == false)

-- French ad, French recording (P01): same language
#guard (adComplies {contains900Number := true, adLanguage := Lang.other "French", recordedMessageLanguage := some (Lang.other "French")} == true)

-- French ad, German recording (P01): different language
#guard (adComplies {contains900Number := true, adLanguage := Lang.other "French", recordedMessageLanguage := some (Lang.other "German")} == false)

-- Spanish ad, English recording and operator (P01): call is in English only
#guard (adComplies {contains900Number := true, adLanguage := Lang.spanish, recordedMessageLanguage := some Lang.english, liveOperatorLanguage := some Lang.english} == false)

-- English ad, English recording and operator (P01): same language
#guard (adComplies {contains900Number := true, adLanguage := Lang.english, recordedMessageLanguage := some Lang.english, liveOperatorLanguage := some Lang.english} == true)

-- Spanish everywhere (P01): same language
#guard (adComplies {contains900Number := true, adLanguage := Lang.spanish, recordedMessageLanguage := some Lang.spanish, liveOperatorLanguage := some Lang.spanish} == true)

end CaliforniaLaw.BPC.S17539_6

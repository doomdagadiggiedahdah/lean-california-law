/-!
# Code of Civil Procedure § 1167

Status: **passed**

## The law

Stats. 2024, Ch. 512, Sec. 1 (AB 2347, 2023-24 session). In force from 2025-01-01.

**P01** (a) The summons shall be in the form specified in Section 412.20 except that when the defendant is served, the defendant’s response shall be filed within 10 days, excluding Saturdays and Sundays and other judicial holidays, after the complaint is served upon the defendant.

**P02** (b) If service is completed by mail or in person through the Secretary of State’s address confidentiality program under Chapter 3.1 (commencing with Section 6205) of Division 7 of Title 1 of the Government Code, the defendant shall have an additional five court days to file a response.

**P03** (c) Except as otherwise provided in this section, the summons shall be
issued and served and returned in the same manner as a summons in a civil action.
-/

/-!
## Choices made where the text is open

- P02: "by mail or in person through the Secretary of State's address confidentiality program" could mean mail service of any kind, or only mail/in-person service through the program; read as the latter (the header flag).
- P01: when the defendant has not been served, the function returns 0 (no response period runs); the text does not say.
- P01: "10 days, excluding Saturdays, Sundays and judicial holidays" is read as 10 court days; the calendar date is not computed.
- Result when the defendant has not been served (served = false): the section only counts days after service, so whether the function should return 0, 10 or something else is not fixed.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'by mail or in person through the Secretary of State's address confidentiality program' is modelled as one flag, so 'through the program' applies to both mail and in-person service. If the words were read to give plain mail service (not through the program) the extra 5 court days, the Case could not express that. The code's reading is the more natural grammatical one.
- served=false returns 0. The section sets no period before service, so this is a modelling convention, not a holding of the section.
-/

namespace CaliforniaLaw.CCP.S1167

/-- Facts about service of an unlawful detainer summons. Source: CCP 1167. -/
structure Case where
  /-- The defendant has been served with the complaint. P01 -/
  served : Bool := true
  /-- Service was completed by mail or in person through the Secretary of State's address confidentiality program (Gov. Code ch. 3.1, Sec. 6205 ff). P02 -/
  serviceViaConfidentialityProgram : Bool := false
  deriving DecidableEq, Repr

/-- Number of court days (excluding Saturdays, Sundays and other judicial holidays) after service within which the defendant must file a response: 10, plus 5 more when (b) applies. Does NOT give a calendar date, nor cover form or return of the summons. -/
/- (a) "when the defendant is served, the defendant's response shall be filed within 10 days, excluding Saturdays and Sundays and other judicial holidays, after the complaint is served"
   (b) "the defendant shall have an additional five court days to file a response."
   If not served, no period runs: 0 (see questions). -/
def responseCourtDays (c : Case) : Nat :=
  if c.served then
    10 + (if c.serviceViaConfidentialityProgram then 5 else 0)
  else 0

#guard responseCourtDays {} == 10
#guard responseCourtDays { serviceViaConfidentialityProgram := true } == 15
#guard responseCourtDays { served := false } == 0
#guard responseCourtDays { served := false, serviceViaConfidentialityProgram := true } == 0
#guard responseCourtDays { served := true, serviceViaConfidentialityProgram := false } == 10
#guard responseCourtDays { served := true, serviceViaConfidentialityProgram := true } == 15
#guard responseCourtDays {} != 11
#guard responseCourtDays { serviceViaConfidentialityProgram := true } != 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary service (P01): 10 days excluding weekends and holidays
#guard (responseCourtDays {} == 10)

-- ordinary service explicit (P01 P02): no extra days without (b)
#guard (responseCourtDays {served := true, serviceViaConfidentialityProgram := false} == 10)

-- ordinary not 15 (P01): extra days only under (b)
#guard (responseCourtDays {} != 15)

-- ordinary not 11 (P01): exactly 10
#guard (responseCourtDays {} != 11)

-- ordinary not 9 (P01): exactly 10
#guard (responseCourtDays {} != 9)

-- confidentiality program (P01 P02): 10 plus additional five court days
#guard (responseCourtDays {serviceViaConfidentialityProgram := true} == 15)

-- confidentiality program explicit (P01 P02): 10 + 5
#guard (responseCourtDays {served := true, serviceViaConfidentialityProgram := true} == 15)

-- confidentiality not 10 (P02): five additional days
#guard (responseCourtDays {serviceViaConfidentialityProgram := true} != 10)

-- confidentiality not 16 (P02): exactly five additional
#guard (responseCourtDays {serviceViaConfidentialityProgram := true} != 16)

-- confidentiality not 14 (P02): exactly five additional
#guard (responseCourtDays {serviceViaConfidentialityProgram := true} != 14)

-- difference is five (P02): additional five court days
#guard (responseCourtDays {serviceViaConfidentialityProgram := true} == responseCourtDays {} + 5)

-- decide ordinary (P01): 10 days
#guard (decide (responseCourtDays {} = 10))

end CaliforniaLaw.CCP.S1167

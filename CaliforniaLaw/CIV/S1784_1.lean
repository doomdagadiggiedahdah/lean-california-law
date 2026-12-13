/-!
# Civil Code § 1784.1

Status: **passed**

## The law

Stats. 2022, Ch. 863, Sec. 1 (AB 1871, 2021-22 session). In force from 2023-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “Affiliate” means any person or persons controlling, controlled by, or under common control with, other persons.

**P03** (2) “Dealer” has the same meaning as in Section 285 of the Vehicle Code.

**P04** (3) “Vehicle” has the same meaning as in Section 670 of the Vehicle Code.

**P05** (4) “Vehicle history database” means a database from which a person may obtain vehicle history information specific to a vehicle identification number
(VIN).

**P06** (5) “Vehicle history report provider” means an entity that generates vehicle history reports from a vehicle history database that are provided directly to consumers for the purpose of selling or purchasing a vehicle. “Vehicle history report provider” does not include a dealer that obtains a vehicle history report from a third party that is not an affiliate of the dealer and who then communicates the vehicle history report without altering the vehicle history information therein.

**P07** (6) “Vehicle history information” includes, but is not limited to, any of the following related to a vehicle:

**P08** (A) Accident or damage information.

**P09** (B) The number of previous owners.

**P10** (C) Information regarding service or maintenance history.

**P11** (D) Odometer reading.
(7) “Vehicle history report” means any written or electronic communication of vehicle history information made by a vehicle history
report provider that is made available to consumers.

**P12** (b) (1) Every vehicle history report shall clearly and conspicuously disclose the vehicle history report provider’s contact information by which an owner can submit an inquiry regarding the vehicle history information contained in a vehicle history report, including a request for a vehicle history report provider to
research and address any potential discrepancies found within the vehicle history report.

**P13** (2) A vehicle history report provider shall confirm receipt of a California resident’s inquiry under paragraph (1) promptly, within three days of receipt.

**P14** The confirmation shall include a means to obtain regular updates until the request is completed.

**P15** (3) A vehicle history report provider shall use reasonable efforts to complete the inquiry within 14 days from the date it was received.

**P16** If there is a delay in completing the inquiry that is beyond the reasonable control of the vehicle history report provider, the 14-day requirement is waived and the vehicle history report provider shall promptly notify the consumer of the delay no later than the 15th day from the date the inquiry was received and shall provide the requester weekly updates thereafter
until the inquiry is completed.

**P17** (c) Any attempted waiver of the provisions of this section is contrary to public policy, and is void and unenforceable.

**P18** (d) This section does not relieve any party of its responsibilities under Section 11713.26 of the Vehicle Code.

**P19** To the extent that a provision of this section conflicts with Section 11713.26 of the Vehicle Code, Section 11713.26 of the Vehicle Code shall control.
-/

/-!
## Choices made where the text is open

- P13 says "promptly, within three days of receipt". Is "promptly" a separate duty, or is day 3 the only limit? I used day 3 (received day plus 3) as the last day.
- P15 asks only for "reasonable efforts" to finish in 14 days. I treated day 14 as the due day, not as a hard deadline.
- The 14-day inquiry rule is not limited to California residents in the text. I applied it to every provider's inquiry, while the 3-day confirmation applies only to California residents.
- P16 says notice is due "no later than the 15th day". I used received day plus 15. If a delay is beyond control the 14-day requirement is waived, so I return only the notice day.
- Is a dealer excluded when it alters the report, or when the third party is an affiliate? I assumed the dealer is excluded only when all four conditions hold (dealer, third-party source, not an affiliate, unaltered).
- Header gap: no fact says whether the entity generated the report itself or whether the database is VIN-specific. These are folded into generatesReportsFromDatabase.
- Whether the completion / delay-notice deadline (P15, P16) applies to inquiries from non-California residents; "the inquiry" may refer back to the California resident's inquiry in P13.
-/

/-!
## Points a checker marked as unclear or missing

- P15/P16 - completionOrDelayNoticeDueDay applies to inquirers who are not California residents. P15 says 'the inquiry', which may refer back to P13's 'California resident's inquiry' or to any P12 inquiry. Both readings are fair.
-/

namespace CaliforniaLaw.CIV.S1784_1

/-- Facts about an entity and a consumer inquiry about a vehicle history report. -/
structure Case where
  /-- The entity generates vehicle history reports from a vehicle history database (a database from which information specific to a VIN can be obtained) (P05, P06). -/
  generatesReportsFromDatabase : Bool := false
  /-- The reports are provided directly to consumers (P06). -/
  providedDirectlyToConsumers : Bool := false
  /-- The purpose is selling or purchasing a vehicle (P06). -/
  forSellingOrPurchasingVehicle : Bool := false
  /-- The entity is a dealer as defined in Vehicle Code Section 285 (P03, P06). -/
  isDealer : Bool := false
  /-- The dealer obtained the report from a third party (P06). -/
  obtainedFromThirdParty : Bool := false
  /-- That third party is an affiliate of the dealer (a person controlling, controlled by, or under common control with it) (P02, P06). -/
  thirdPartyIsAffiliateOfDealer : Bool := false
  /-- The dealer communicates the report without altering the vehicle history information (P06). -/
  communicatedUnaltered : Bool := false
  /-- The inquirer is a California resident (P13). -/
  inquirerIsCaliforniaResident : Bool := false
  /-- Day number on which the inquiry was received (day 0 is any fixed origin) (P13, P15, P16). -/
  inquiryReceivedDay : Nat := 0
  /-- A delay in completing the inquiry is beyond the provider's reasonable control (P16). -/
  delayBeyondReasonableControl : Bool := false
  deriving DecidableEq, Repr

/-- True if the entity is a "vehicle history report provider" (P06). Does not cover whether it obeyed any duty. -/
-- P06: "'Vehicle history report provider' means an entity that generates vehicle history reports
-- from a vehicle history database that are provided directly to consumers for the purpose of selling
-- or purchasing a vehicle. ... does not include a dealer that obtains a vehicle history report from a
-- third party that is not an affiliate of the dealer and who then communicates the vehicle history
-- report without altering the vehicle history information therein."
-- The exclusion needs all four: dealer, third-party source, source not an affiliate, unaltered.
def isReportProvider (c : Case) : Bool :=
  let excludedDealer := c.isDealer && c.obtainedFromThirdParty
    && !c.thirdPartyIsAffiliateOfDealer && c.communicatedUnaltered
  c.generatesReportsFromDatabase && c.providedDirectlyToConsumers
    && c.forSellingOrPurchasingVehicle && !excludedDealer

/-- The last day number on which the provider must confirm receipt of the inquiry (three days after receipt, P13). None if no such duty applies (not a provider, or the inquirer is not a California resident). Does not cover contents of the confirmation. -/
-- P13: "A vehicle history report provider shall confirm receipt of a California resident's inquiry
-- under paragraph (1) promptly, within three days of receipt."
def confirmationDueDay (c : Case) : Option Nat :=
  if isReportProvider c && c.inquirerIsCaliforniaResident then
    some (c.inquiryReceivedDay + 3)
  else
    none

/-- The last day number by which the provider must complete the inquiry (14 days after receipt) or, if a delay is beyond its reasonable control, give notice of the delay (the 15th day after receipt) (P15, P16). None if not a provider. Does not cover weekly updates. -/
-- P15: "... shall use reasonable efforts to complete the inquiry within 14 days from the date it was
-- received."
-- P16: "If there is a delay ... beyond the reasonable control of the ... provider, the 14-day
-- requirement is waived and the ... provider shall promptly notify the consumer of the delay no
-- later than the 15th day from the date the inquiry was received ..."
def completionOrDelayNoticeDueDay (c : Case) : Option Nat :=
  if isReportProvider c then
    if c.delayBeyondReasonableControl then
      some (c.inquiryReceivedDay + 15)
    else
      some (c.inquiryReceivedDay + 14)
  else
    none

def provider : Case :=
  { generatesReportsFromDatabase := true, providedDirectlyToConsumers := true,
    forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true,
    inquiryReceivedDay := 100 }

#guard isReportProvider provider = true
#guard isReportProvider {} = false
#guard isReportProvider { provider with generatesReportsFromDatabase := false } = false
#guard isReportProvider { provider with providedDirectlyToConsumers := false } = false
#guard isReportProvider { provider with isDealer := true, obtainedFromThirdParty := true, communicatedUnaltered := true } = false
#guard isReportProvider { provider with isDealer := true, obtainedFromThirdParty := true, communicatedUnaltered := true, thirdPartyIsAffiliateOfDealer := true } = true
#guard isReportProvider { provider with isDealer := true, obtainedFromThirdParty := true, communicatedUnaltered := false } = true
#guard confirmationDueDay provider = some 103
#guard confirmationDueDay { provider with inquirerIsCaliforniaResident := false } = none
#guard confirmationDueDay { provider with generatesReportsFromDatabase := false } = none
#guard completionOrDelayNoticeDueDay provider = some 114
#guard completionOrDelayNoticeDueDay { provider with delayBeyondReasonableControl := true } = some 115
#guard completionOrDelayNoticeDueDay { provider with inquirerIsCaliforniaResident := false } = some 114
#guard completionOrDelayNoticeDueDay {} = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- generates reports for consumers buying cars (P06): meets the definition
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true} == true)

-- not directly to consumers (P06): must be provided directly to consumers
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := false, forSellingOrPurchasingVehicle := true} == false)

-- not for selling or purchasing (P06): purpose requirement
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := false} == false)

-- does not generate reports (P06): must generate reports from a database
#guard (isReportProvider {generatesReportsFromDatabase := false, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true} == false)

-- dealer passing on unaffiliated third-party report unaltered (P06): dealer exclusion
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, isDealer := true, obtainedFromThirdParty := true, thirdPartyIsAffiliateOfDealer := false, communicatedUnaltered := true} == false)

-- dealer, third party is affiliate (P02 P06): exclusion requires non-affiliate third party
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, isDealer := true, obtainedFromThirdParty := true, thirdPartyIsAffiliateOfDealer := true, communicatedUnaltered := true} == true)

-- dealer altered the report (P06): exclusion requires no alteration
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, isDealer := true, obtainedFromThirdParty := true, thirdPartyIsAffiliateOfDealer := false, communicatedUnaltered := false} == true)

-- dealer generating its own reports (P06): exclusion requires obtaining from a third party
#guard (isReportProvider {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, isDealer := true, obtainedFromThirdParty := false, communicatedUnaltered := true} == true)

-- confirmation due 3 days after receipt (P13): within three days of receipt: 10 + 3 = 13
#guard (confirmationDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 10} == some 13)

-- confirmation from day 0 (P13): 0 + 3 = 3
#guard (confirmationDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 0} == some 3)

-- no confirmation duty for non-resident (P13): P13 covers California residents' inquiries
#guard (confirmationDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := false, inquiryReceivedDay := 10} == (none : Option Nat))

-- no confirmation duty for non-provider (P06 P13): not a provider
#guard (confirmationDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := false, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 10} == (none : Option Nat))

-- excluded dealer, no confirmation duty (P06 P13): excluded dealer is not a provider
#guard (confirmationDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, isDealer := true, obtainedFromThirdParty := true, communicatedUnaltered := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 10} == (none : Option Nat))

-- completion due 14 days after receipt (P15): 10 + 14 = 24
#guard (completionOrDelayNoticeDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 10} == some 24)

-- delay notice due 15th day (P16): no later than the 15th day: 10 + 15 = 25
#guard (completionOrDelayNoticeDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 10, delayBeyondReasonableControl := true} == some 25)

-- completion from day 0 (P15): 0 + 14 = 14
#guard (completionOrDelayNoticeDueDay {generatesReportsFromDatabase := true, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 0} == some 14)

-- no completion duty for non-provider (P06 P15): not a provider
#guard (completionOrDelayNoticeDueDay {generatesReportsFromDatabase := false, providedDirectlyToConsumers := true, forSellingOrPurchasingVehicle := true, inquirerIsCaliforniaResident := true, inquiryReceivedDay := 10} == (none : Option Nat))

end CaliforniaLaw.CIV.S1784_1

/-!
# Civil Code § 1714.24

Status: **passed**

## The law

Stats. 2016, Ch. 238, Sec. 2 (SB 1229, 2015-16 session). In force from 2017-01-01.

**P01** (a) For purposes of this section, the following definitions shall apply:

**P02** (1) “Collector” includes only those entities authorized by and registered with the federal Drug Enforcement Administration to receive a controlled substance for the purpose of destruction, if the entity is in good standing with any applicable licensing authority.

**P03** (2) “Compensation” means reimbursement or funds received from a customer to compensate for the cost incurred in obtaining, installing, or maintaining a secure drug take-back bin. “Compensation” does not include reimbursement or funds received from any other person or entity, other than a customer, to compensate for the costs incurred in obtaining, installing, or maintaining a secure drug take-back bin.

**P04** (3) “Home-generated pharmaceutical waste” means a pharmaceutical that is no longer wanted or needed by the consumer and includes any delivery system, such as pills, liquids, and inhalers.

**P05** (4) “Maintains” includes owning, leasing, operating, or otherwise hosting a secure drug take-back bin on the collector’s premises.

**P06** (5) “Pharmaceutical” means a prescription or over-the-counter human or veterinary drug,
including, but not limited to, a drug as defined in Section 109925 of the Health and Safety Code and Section 321(g)(1) of Title 21 of the United States Code. “Pharmaceutical” includes controlled substances included in Schedule II, III, IV, or V of the California Uniform Controlled Substances Act (Division 10 (commencing with Section 11000) of the Health and Safety Code), but does not include a controlled substance included in Schedule I.

**P07** (6) “Secure drug take-back bin” means a collection receptacle as described in Section 1317.75 of Title 21 of the Code of Federal Regulations.

**P08** (b) Any collector that maintains a secure drug take-back bin shall not be liable in a civil action, or be subject to criminal prosecution, for any injury or harm that results from the collector maintaining a secure drug take-back bin on its premises provided that the collector, not for compensation, acts in
good faith to take all of the following steps to ensure the health and safety of consumers and employees and the proper disposal in the waste stream of the home-generated pharmaceutical waste contained in a secure drug take-back bin, unless the injury or harm results from the collector’s gross negligence or willful and wanton misconduct:

**P09** (1) Complies with all applicable state and federal laws and regulations relating to the collection of home-generated pharmaceutical waste for disposal in secure drug take-back bins, including, but not limited to, the federal Secure and Responsible Drug Disposal Act of 2010 (Public Law 111-273).

**P10** (2) Notifies local law enforcement and any local environmental health department as to the existence and location of any secure drug take-back bin on the collector’s premises and the status of the collector’s registration as a collector with the federal
Drug Enforcement Administration.

**P11** (3) Ensures that the secure drug take-back bin is placed in a location that is regularly monitored by employees of the registered collector.

**P12** (4) Ensures that conspicuous signage is posted on the secure drug take-back bin that clearly notifies customers as to what controlled and noncontrolled substances are and are not acceptable for deposit into the bin, as well as the hours during which collection is allowed.

**P13** (5) Ensures that public access to the secure drug take-back bin is limited to hours in which employees of the registered collector are present and able to monitor the operation of the secure drug take-back bin.

**P14** (6) Regularly inspects the area surrounding the secure drug take-back bin for potential tampering or
diversion.

**P15** Record logs of those inspections shall be maintained and retained for two years, reflecting the date and time of the inspection, and the initials of the employee inspecting the area.

**P16** The logs shall be maintained in writing or electronically and may be combined with logs required by state or federal regulations.

**P17** The logs may be used to demonstrate regular inspection of the area.

**P18** Other records or reports mandated by federal or state regulations shall also be retained for a minimum of two years unless regulations mandate a longer period.

**P19** (7) Notifies local law enforcement authorities of any suspected or known tampering, theft, or significant loss of controlled substances, within one business day of discovery.

**P20** If the collector maintains daily business hours, this notification shall be made within one calendar day.

**P21** (8) Notify local law enforcement as to any decision to
discontinue its voluntary collection of controlled substances and provide documentation of its written notification to the federal Drug Enforcement Administration’s Registration Unit as otherwise required under federal laws and regulations.

**P22** (c) Nothing in this section shall be construed to require entities that may qualify as a collector to acquire, maintain, or make available to the public a secure drug take-back bin on its premises.
-/

/-!
## Choices made where the text is open

- P08 "acts in good faith to take all of the following steps": read as requiring good faith AND every step actually done (not merely attempted).
- P08 "not for compensation" is read as: no customer compensation (per P03 definition); funds from others do not defeat protection.
- P08 "unless ... gross negligence or willful and wanton misconduct" is read as removing the whole protection, civil and criminal.
- P21 step 8 is worded "Notify" (not "Notifies"); read as applying only when the collector decided to discontinue.
- P18 other records kept two years: the header has no field, so it is not part of the rule. A person should decide whether it is a condition of protection.
- P08 civil immunity and criminal immunity are treated as one yes/no result.
- The "collector" definition requires DEA registration and good standing; a bin maintained by a non-collector gets no protection from this section.
- Whether a receptacle that is not a 21 CFR 1317.75 receptacle (binIsSecure false) removes protection or simply falls outside the section; left untested.
-/

/-!
## Points a checker marked as unclear or missing

- P19/P20 timing (one business day, or one calendar day if daily business hours) is folded into the single lossNotifiedInTime boolean, so the caller has to apply the right deadline.
- treating step 7 and step 8 as vacuously met when no loss event or discontinuation happened is a fair reading.
- P08 protects only against injury or harm that 'results from the collector maintaining a secure drug take-back bin on its premises'; there is no fact for whether the harm arose from maintaining the bin, so harm from unrelated conduct would still be reported as protected.
- P18 (other federal/state-mandated records retained at least two years, or longer if regulations require) is not a separate fact; it is either ignored or folded into inspectionsAndLogsKept.
-/

namespace CaliforniaLaw.CIV.S1714_24

/-- A collector that maintains a secure drug take-back bin, and an injury or harm claim. -/
structure Case where
  /-- The entity is authorized by and registered with the federal DEA to receive controlled substances for destruction (P02). -/
  deaRegistered : Bool := false
  /-- The entity is in good standing with any applicable licensing authority (P02). -/
  goodStanding : Bool := true
  /-- The entity owns, leases, operates or otherwise hosts the bin on its premises (P05). -/
  maintainsBin : Bool := false
  /-- The receptacle is a collection receptacle as described in 21 CFR 1317.75 (P07). -/
  binIsSecure : Bool := false
  /-- The collector received reimbursement or funds from a customer to compensate for the cost of obtaining, installing or maintaining the bin. Funds from others do not count (P03, P08). -/
  compensatedByCustomer : Bool := false
  /-- The collector acted in good faith (P08). -/
  goodFaith : Bool := true
  /-- Step 1: complies with all applicable state and federal laws on collection of home-generated pharmaceutical waste in bins (P09). -/
  compliesWithLaws : Bool := false
  /-- Step 2: notified local law enforcement and local environmental health department of the bin's existence, location and the DEA registration status (P10). -/
  notifiedOfBin : Bool := false
  /-- Step 3: the bin is in a location regularly monitored by employees of the collector (P11). -/
  locationMonitored : Bool := false
  /-- Step 4: conspicuous signage on the bin states accepted and unaccepted substances and collection hours (P12). -/
  signageConspicuous : Bool := false
  /-- Step 5: public access is limited to hours when employees are present and able to monitor (P13). -/
  accessLimitedToStaffedHours : Bool := false
  /-- Step 6: the area is regularly inspected for tampering or diversion, with logs (date, time, initials) kept for two years (P14-P18). -/
  inspectionsAndLogsKept : Bool := false
  /-- Tampering, theft or significant loss of controlled substances was suspected or known (P19). -/
  lossEventOccurred : Bool := false
  /-- Step 7: law enforcement was notified within one business day of discovery, or within one calendar day if the collector keeps daily business hours. Only matters if a loss event occurred (P19, P20). -/
  lossNotifiedInTime : Bool := false
  /-- The collector decided to discontinue voluntary collection of controlled substances (P21). -/
  discontinued : Bool := false
  /-- Step 8: law enforcement was notified of the decision and given documentation of the written notice to the DEA Registration Unit. Only matters if discontinued (P21). -/
  discontinuationNotified : Bool := false
  /-- The injury or harm results from the collector's gross negligence or willful and wanton misconduct (P08). -/
  grossNegligenceOrWillful : Bool := false
  deriving DecidableEq, Repr

/-- True if the entity is a "collector" under P02 (DEA registered and in good standing). -/
-- P02: "'Collector' includes only those entities authorized by and registered with the federal Drug Enforcement Administration to receive a controlled substance for the purpose of destruction, if the entity is in good standing with any applicable licensing authority."
def isCollector (c : Case) : Bool :=
  c.deaRegistered && c.goodStanding

/-- True if the collector is not liable in a civil action and not subject to criminal prosecution for injury or harm from maintaining the bin (P08). Does NOT cover liability for other conduct, nor whether a collector must have a bin (P22: it need not). -/
-- P08: "Any collector that maintains a secure drug take-back bin shall not be liable in a civil action, or be subject to criminal prosecution ... provided that the collector, not for compensation, acts in good faith to take all of the following steps ... unless the injury or harm results from the collector's gross negligence or willful and wanton misconduct"
-- Reading: the "unless" removes the whole protection. Steps 7 and 8 only bite when a loss event / discontinuation occurred.
def protectedFromLiability (c : Case) : Bool :=
  isCollector c && c.maintainsBin && c.binIsSecure
  && !c.compensatedByCustomer && c.goodFaith
  && c.compliesWithLaws && c.notifiedOfBin && c.locationMonitored
  && c.signageConspicuous && c.accessLimitedToStaffedHours
  && c.inspectionsAndLogsKept
  && (!c.lossEventOccurred || c.lossNotifiedInTime)
  && (!c.discontinued || c.discontinuationNotified)
  && !c.grossNegligenceOrWillful

def okCase : Case :=
  { deaRegistered := true, maintainsBin := true, binIsSecure := true
    compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true
    signageConspicuous := true, accessLimitedToStaffedHours := true
    inspectionsAndLogsKept := true }

#guard protectedFromLiability okCase == true
#guard protectedFromLiability { okCase with compensatedByCustomer := true } == false
#guard protectedFromLiability { okCase with grossNegligenceOrWillful := true } == false
#guard protectedFromLiability { okCase with lossEventOccurred := true } == false
#guard protectedFromLiability { okCase with lossEventOccurred := true, lossNotifiedInTime := true } == true
#guard protectedFromLiability { okCase with discontinued := true } == false
#guard protectedFromLiability { okCase with discontinued := true, discontinuationNotified := true } == true
#guard protectedFromLiability { okCase with goodStanding := false } == false
#guard protectedFromLiability { okCase with binIsSecure := false } == false
#guard protectedFromLiability { okCase with goodFaith := false } == false
#guard protectedFromLiability { okCase with inspectionsAndLogsKept := false } == false
#guard isCollector { deaRegistered := true } == true
#guard isCollector {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- collector registered and good standing (P02): DEA registered and in good standing
#guard (isCollector {deaRegistered := true} == true)

-- not DEA registered (P02): must be DEA registered
#guard (isCollector {deaRegistered := false} == false)

-- registered but not good standing (P02): must be in good standing
#guard (isCollector {deaRegistered := true, goodStanding := false} == false)

-- all steps met (P08 P09 P10 P11 P12 P13 P14): all steps, good faith, no compensation, no gross negligence
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == true)

-- not a collector (P02 P08): only collectors protected
#guard (protectedFromLiability {deaRegistered := false, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == false)

-- customer compensation (P03 P08): must act not for compensation
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compensatedByCustomer := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == false)

-- no good faith (P08): must act in good faith
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, goodFaith := false, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == false)

-- gross negligence (P08): unless gross negligence or willful misconduct
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true, grossNegligenceOrWillful := true} == false)

-- missing signage (P12): all steps required
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := false, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == false)

-- no inspection logs (P14 P15): step 6 required
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := false} == false)

-- no notice to law enforcement of bin (P10): step 2 required
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := false, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == false)

-- loss event notified in time (P19): step 7 satisfied
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true, lossEventOccurred := true, lossNotifiedInTime := true} == true)

-- loss event not notified in time (P19 P20): step 7 failed
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true, lossEventOccurred := true, lossNotifiedInTime := false} == false)

-- discontinued and notified (P21): step 8 satisfied
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true, discontinued := true, discontinuationNotified := true} == true)

-- discontinued not notified (P21): step 8 failed
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true, discontinued := true, discontinuationNotified := false} == false)

-- does not maintain bin (P05 P08): protection is for collector that maintains a bin
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := false, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := true, inspectionsAndLogsKept := true} == false)

-- access not limited (P13): step 5 required
#guard (protectedFromLiability {deaRegistered := true, maintainsBin := true, binIsSecure := true, compliesWithLaws := true, notifiedOfBin := true, locationMonitored := true, signageConspicuous := true, accessLimitedToStaffedHours := false, inspectionsAndLogsKept := true} == false)

end CaliforniaLaw.CIV.S1714_24

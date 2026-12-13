/-!
# Civil Code § 1954.14

Status: **passed**

## The law

Stats. 2016, Ch. 714, Sec. 5 (SB 944, 2015-16 session). In force from 2017-01-01.

**P01** (a) The clerk shall transmit a copy of each temporary restraining order or injunction or modification or termination thereof, granted under this chapter, by the close of the business day on which the order was granted, to the law enforcement agencies having jurisdiction over the program site.

**P02** Each law enforcement agency may make available information as to the existence and current status of these orders to law enforcement officers responding to the scene of
reported abuse or program misconduct.

**P03** (b) Any willful disobedience of any temporary restraining order or injunction granted under this section shall be a misdemeanor pursuant to Section 166 of the Penal Code.

**P04** (c) If a participant is found in contempt of a court order issued pursuant to this section, the court may, in addition to any other punishment, modify the order to exclude the participant from the program site.
-/

/-!
## Choices made where the text is open

- P01: if the order is granted on a day that is not a business day, "the business day on which the order was granted" does not exist. The rule uses the day granted; the header has no business-day calendar.
- P03: it says "granted under this section" although the orders are granted under the chapter; read as the same orders as in P01.
- P03: the header has no fact for whether the order was valid or served; only willful disobedience is tested.
-/

/-!
## Points a checker marked as unclear or missing

- P03 and P04 refer to orders granted 'under this section' while P01 says 'under this chapter'. The flags take the order's source as given.
- P02 (agencies may share order status with responding officers) is permissive and not modeled.
-/

namespace CaliforniaLaw.CIV.S1954_14

/-- Facts about one temporary restraining order (TRO) or injunction granted under this chapter. -/
structure Case where
  /-- P01: the day number (any consistent day count) on which the order, or its modification or termination, was granted. -/
  orderGrantedDay : Nat := 0
  /-- P03: the person willfully disobeyed a TRO or injunction granted under this section. -/
  willfulDisobedience : Bool := false
  /-- P04: a participant was found in contempt of a court order issued under this section. -/
  participantFoundInContempt : Bool := false
  deriving DecidableEq, Repr

/-- P01: the last day number (same day count as `orderGrantedDay`) by which the clerk must transmit the copy to the law enforcement agencies with jurisdiction over the program site (close of business on the day granted). Does not cover what the agencies make available (P02). -/
/- P01: "The clerk shall transmit a copy of each temporary restraining order or injunction or modification or termination thereof ... by the close of the business day on which the order was granted" - the deadline is the day granted. -/
def clerkDeadlineDay (c : Case) : Nat :=
  c.orderGrantedDay

/-- P03: true if the conduct is a misdemeanor under this section (willful disobedience of the order). Does not cover punishment amounts, which are in Penal Code 166. -/
/- P03: "Any willful disobedience of any temporary restraining order or injunction granted under this section shall be a misdemeanor pursuant to Section 166 of the Penal Code." -/
def isMisdemeanor (c : Case) : Bool :=
  c.willfulDisobedience

/-- P04: true if the court may, in addition to other punishment, modify the order to exclude the participant from the program site (participant found in contempt). It is a permission, not a duty. -/
/- P04: "If a participant is found in contempt of a court order issued pursuant to this section, the court may, in addition to any other punishment, modify the order to exclude the participant from the program site." -/
def courtMayExclude (c : Case) : Bool :=
  c.participantFoundInContempt

#guard clerkDeadlineDay {} = 0
#guard clerkDeadlineDay { orderGrantedDay := 1 } = 1
#guard clerkDeadlineDay { orderGrantedDay := 100 } = 100
#guard isMisdemeanor {} == false
#guard isMisdemeanor { willfulDisobedience := true } == true
#guard isMisdemeanor { participantFoundInContempt := true } == false
#guard courtMayExclude {} == false
#guard courtMayExclude { participantFoundInContempt := true } == true
#guard courtMayExclude { willfulDisobedience := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order granted day 0 (P01): same business day
#guard (clerkDeadlineDay {orderGrantedDay := 0} == 0)

-- order granted day 5 (P01): close of business on day granted
#guard (clerkDeadlineDay {orderGrantedDay := 5} == 5)

-- order granted day 100 (P01): not the next day
#guard (clerkDeadlineDay {orderGrantedDay := 100} == 100)

-- deadline not changed by contempt (P01 P04): deadline depends only on grant day
#guard (clerkDeadlineDay {orderGrantedDay := 7, participantFoundInContempt := true, willfulDisobedience := true} == 7)

-- willful disobedience (P03): misdemeanor
#guard (isMisdemeanor {willfulDisobedience := true} == true)

-- no willful disobedience (P03): requires willfulness
#guard (isMisdemeanor {willfulDisobedience := false} == false)

-- contempt only, not willful (P03 P04): P03 needs willful disobedience
#guard (isMisdemeanor {participantFoundInContempt := true} == false)

-- willful and contempt (P03 P04): willful disobedience
#guard (isMisdemeanor {willfulDisobedience := true, participantFoundInContempt := true} == true)

-- contempt allows exclusion (P04): court may modify to exclude
#guard (courtMayExclude {participantFoundInContempt := true} == true)

-- no contempt (P04): requires contempt finding
#guard (courtMayExclude {} == false)

-- willful but no contempt finding (P03 P04): P04 needs contempt finding
#guard (courtMayExclude {willfulDisobedience := true} == false)

-- willful and contempt allows exclusion (P04): contempt found
#guard (courtMayExclude {willfulDisobedience := true, participantFoundInContempt := true} == true)

end CaliforniaLaw.CIV.S1954_14

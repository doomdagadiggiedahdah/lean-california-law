/-!
# Labor Code § 1308.1

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 19 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** (a) No minor under the age of 6 years shall be permitted to engage in the door-to-door sales or street sales of candy, cookies, flowers, or any other merchandise or commodities.

**P02** (b) No minor under 16 years of age, permitted by law to engage in door-to-door sales of newspaper or magazine subscriptions, or of candy, cookies, flowers, or other merchandise or commodities, shall be employed in those activities more than 50 miles from his or her place of residence.
-/

/-!
## Choices made where the text is open

- P02 mentions only door-to-door sales, not street sales; I applied the distance limit only to door-to-door employment (the header fact). A person should confirm that street sales are not meant to be included.
- P02 "50 miles from his or her place of residence": the text does not say whether this is straight-line or travel distance; I used the header's single distance figure and treated exactly 50 miles as allowed.
- P01 "No minor ... shall be permitted": the section does not say who is liable or what the penalty is; only the bar is modelled.
- Age is whole years (header); a minor aged 5 years and 364 days is 5 and is barred under P01.
- P02 "employed": whether unpaid or volunteer selling counts as employment is not stated; I used the header fact.
-/

/-!
## Points a checker marked as unclear or missing

- Age is in whole completed years; 'under 6' and 'under 16' map correctly to < 6 and < 16 on completed years.
- Distance is whole miles; exactly 50 allowed, matching 'more than 50 miles'. Fractional distances like 50.5 cannot be expressed (minor GAP at the boundary).
-/

namespace CaliforniaLaw.LAB.S1308_1

/-- Facts about a minor engaged in door-to-door or street sales. -/
structure Case where
  /-- The minor's age in whole years. Years. (P01, P02) -/
  ageYears : Nat := 0
  /-- The activity is door-to-door sales or street sales of candy, cookies, flowers, or other merchandise or commodities. (P01) -/
  isDoorToDoorOrStreetSales : Bool := false
  /-- The minor is permitted by law to engage in door-to-door sales of newspaper or magazine subscriptions or merchandise, and is employed in those activities. (P02) -/
  permittedAndEmployedDoorToDoor : Bool := false
  /-- Distance from the minor's place of residence to where the minor is employed in those activities. Miles. (P02) -/
  milesFromResidence : Nat := 0
  deriving DecidableEq, Repr

/-- True if the minor is barred from the sales activity because under 6 years of age. Does not cover the distance rule. (P01) -/
/- "(a) No minor under the age of 6 years shall be permitted to engage in the door-to-door sales or street sales of candy, cookies, flowers, or any other merchandise or commodities." -/
def barredByAge (c : Case) : Bool :=
  c.isDoorToDoorOrStreetSales && decide (c.ageYears < 6)

/-- True if the employment is barred because the minor is under 16 and employed more than 50 miles from residence. Does not cover the age-6 rule. (P02) -/
/- "(b) No minor under 16 years of age, permitted by law to engage in door-to-door sales ... shall be employed in those activities more than 50 miles from his or her place of residence."
   Reading: exactly 50 miles is allowed; only more than 50 is barred. -/
def barredByDistance (c : Case) : Bool :=
  c.permittedAndEmployedDoorToDoor && decide (c.ageYears < 16) && decide (c.milesFromResidence > 50)

#guard barredByAge { ageYears := 5, isDoorToDoorOrStreetSales := true } == true
#guard barredByAge { ageYears := 6, isDoorToDoorOrStreetSales := true } == false
#guard barredByAge { ageYears := 0, isDoorToDoorOrStreetSales := true } == true
#guard barredByAge { ageYears := 4, isDoorToDoorOrStreetSales := false } == false
#guard barredByAge { ageYears := 10, isDoorToDoorOrStreetSales := true } == false
#guard barredByDistance { ageYears := 15, permittedAndEmployedDoorToDoor := true, milesFromResidence := 51 } == true
#guard barredByDistance { ageYears := 15, permittedAndEmployedDoorToDoor := true, milesFromResidence := 50 } == false
#guard barredByDistance { ageYears := 15, permittedAndEmployedDoorToDoor := true, milesFromResidence := 49 } == false
#guard barredByDistance { ageYears := 16, permittedAndEmployedDoorToDoor := true, milesFromResidence := 80 } == false
#guard barredByDistance { ageYears := 14, permittedAndEmployedDoorToDoor := false, milesFromResidence := 80 } == false
#guard barredByDistance { ageYears := 7, permittedAndEmployedDoorToDoor := true, milesFromResidence := 200 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 5 door-to-door (P01): under 6
#guard (barredByAge {ageYears := 5, isDoorToDoorOrStreetSales := true} == true)

-- age 6 door-to-door (P01): not under 6
#guard (barredByAge {ageYears := 6, isDoorToDoorOrStreetSales := true} == false)

-- age 7 street sales (P01): over 6
#guard (barredByAge {ageYears := 7, isDoorToDoorOrStreetSales := true} == false)

-- age 0 street sales (P01): under 6
#guard (barredByAge {ageYears := 0, isDoorToDoorOrStreetSales := true} == true)

-- age 5 not sales (P01): not the covered activity
#guard (barredByAge {ageYears := 5} == false)

-- age 15, 51 miles (P02): more than 50 miles
#guard (barredByDistance {ageYears := 15, permittedAndEmployedDoorToDoor := true, milesFromResidence := 51} == true)

-- age 15, 50 miles (P02): not more than 50
#guard (barredByDistance {ageYears := 15, permittedAndEmployedDoorToDoor := true, milesFromResidence := 50} == false)

-- age 15, 49 miles (P02): under 50
#guard (barredByDistance {ageYears := 15, permittedAndEmployedDoorToDoor := true, milesFromResidence := 49} == false)

-- age 16, 100 miles (P02): not under 16
#guard (barredByDistance {ageYears := 16, permittedAndEmployedDoorToDoor := true, milesFromResidence := 100} == false)

-- age 17, 51 miles (P02): not under 16
#guard (barredByDistance {ageYears := 17, permittedAndEmployedDoorToDoor := true, milesFromResidence := 51} == false)

-- age 15 not employed (P02): not employed in those activities
#guard (barredByDistance {ageYears := 15, milesFromResidence := 100} == false)

-- age 10, 60 miles (P02): under 16, over 50 miles
#guard (barredByDistance {ageYears := 10, permittedAndEmployedDoorToDoor := true, milesFromResidence := 60, isDoorToDoorOrStreetSales := true} == true)

end CaliforniaLaw.LAB.S1308_1

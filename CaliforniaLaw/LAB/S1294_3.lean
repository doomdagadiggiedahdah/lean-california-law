/-!
# Labor Code § 1294.3

Status: **passed**

## The law

Stats. 1995, Ch. 887, Sec. 5 (SB 443, 1995-96 session). In force from 1996-01-01.

**P01** Minors 14 and 15 years of age may be employed in occupations not otherwise prohibited by this chapter, including, but not limited to, the following:

**P02** (a) Office and clerical work, including the operation of office machines.

**P03** (b) Cashiering, selling, modeling, art work, work in advertising departments, window trimming, and comparative shopping.

**P04** (c) Price marking and tagging by hand or by machine, assembling orders, packing and shelving.

**P05** (d) Bagging and carrying out customers’ orders.

**P06** (e) Errand and delivery work by foot, bicycle, and public transportation.

**P07** (f) Cleanup work, including the use of vacuum cleaners and floor waxers, and maintenance of grounds, but not including the use of power-driven mowers or cutters.

**P08** (g) Kitchen work and other work involved in preparing and serving food and beverages, including the operation of machines and devices used in the performance of this work, including, but not limited to, dishwashers, toasters, dumbwaiters, popcorn poppers, milkshake blenders, and coffee grinders.

**P09** (h) Cleaning vegetables and fruits, and wrapping, sealing, labeling, weighing, pricing, and stocking goods when performed in areas physically separate from areas where meat is prepared for sale and outside freezers or meat coolers.
-/

/-!
## Choices made where the text is open

- In (h), does the "when performed in areas physically separate from meat areas and outside freezers or coolers" condition apply to every activity in (h) (cleaning, wrapping, stocking, etc.) or only the last? I applied it to all of (h).
- Work not on the list (otherWork) and not prohibited: the section says "including, but not limited to", so it may be allowed, but expresslyListedPermitted returns false for it. A person must decide how that is used.
- Whether work is "otherwise prohibited by this chapter" is taken as a given fact (prohibitedByChapter); it is not decided here.
- In (f), only "power-driven mowers or cutters" are excluded; I did not exclude other power equipment.
- Non-cleanup work (e.g. kitchen) where usesPowerMowerOrCutter is set, or non-produce work where separateFromMeatAreas is false: whether those limits affect other categories.
-/

/-!
## Points a checker marked as unclear or missing

- the P09 location condition (separate from meat areas, outside freezers and coolers) is applied to all of (h), including cleaning vegetables and fruits. The sentence could be read as limiting only the wrapping-through-stocking clause.
- otherWork returns false because the function decides only 'expressly listed'. Under P01, unlisted work that is not otherwise prohibited is still permitted. The function's name and scope say it does not decide that.
- P06 lists errand and delivery work only 'by foot, bicycle, and public transportation'. There is no field for the mode of transport. Errand work by motor vehicle is therefore reported as expressly listed and permitted unless prohibitedByChapter is set.
-/

namespace CaliforniaLaw.LAB.S1294_3

/-- Kind of work (P02-P09). -/
inductive Work where
  /-- Office and clerical work, including office machines (P02). -/
  | officeClerical
  /-- Cashiering, selling, modeling, art work, advertising departments, window trimming, comparative shopping (P03). -/
  | salesAndDisplay
  /-- Price marking and tagging, assembling orders, packing, shelving (P04). -/
  | pricingPacking
  /-- Bagging and carrying out customers' orders (P05). -/
  | baggingCarryOut
  /-- Errand and delivery work by foot, bicycle, public transportation (P06). -/
  | errandDelivery
  /-- Cleanup work, vacuums, floor waxers, grounds maintenance (P07). -/
  | cleanup
  /-- Kitchen work and preparing and serving food and beverages (P08). -/
  | kitchenFood
  /-- Cleaning, wrapping, labeling, weighing, pricing, stocking produce and goods (P09). -/
  | produceAndGoods
  /-- Any other work not listed. -/
  | otherWork
  deriving DecidableEq, Repr

/-- Facts about a minor's employment (LAB 1294.3). -/
structure Case where
  /-- Age of the minor in years (P01). -/
  age : Nat := 14
  /-- Kind of work (P02-P09). -/
  work : Work := Work.otherWork
  /-- The work is otherwise prohibited by this chapter (P01). -/
  prohibitedByChapter : Bool := false
  /-- Cleanup work uses a power-driven mower or cutter (P07). -/
  usesPowerMowerOrCutter : Bool := false
  /-- For produce and goods work: performed in areas physically separate from where meat is prepared for sale and outside freezers or meat coolers (P09). -/
  separateFromMeatAreas : Bool := true
  deriving DecidableEq, Repr

/-- Whether this section expressly permits the minor to do this work: age 14 or 15, not otherwise prohibited, work in a listed category subject to the P07 and P09 limits (P01-P09). The list is "including, but not limited to", so otherWork that is not prohibited is NOT decided here. -/
-- "Minors 14 and 15 years of age may be employed in occupations not otherwise prohibited by this chapter, including, but not limited to, the following:"
-- (f) "...but not including the use of power-driven mowers or cutters."
-- (h) "...when performed in areas physically separate from areas where meat is prepared for sale and outside freezers or meat coolers."
-- Reading: the (h) condition applies to the whole of category (h).
def expresslyListedPermitted (c : Case) : Bool :=
  (c.age == 14 || c.age == 15) && !c.prohibitedByChapter &&
  (match c.work with
   | Work.officeClerical => true
   | Work.salesAndDisplay => true
   | Work.pricingPacking => true
   | Work.baggingCarryOut => true
   | Work.errandDelivery => true
   | Work.cleanup => !c.usesPowerMowerOrCutter
   | Work.kitchenFood => true
   | Work.produceAndGoods => c.separateFromMeatAreas
   | Work.otherWork => false)

#guard expresslyListedPermitted { age := 14, work := Work.officeClerical } == true
#guard expresslyListedPermitted { age := 15, work := Work.officeClerical } == true
#guard expresslyListedPermitted { age := 13, work := Work.officeClerical } == false
#guard expresslyListedPermitted { age := 16, work := Work.officeClerical } == false
#guard expresslyListedPermitted { age := 14, work := Work.cleanup } == true
#guard expresslyListedPermitted { age := 14, work := Work.cleanup, usesPowerMowerOrCutter := true } == false
#guard expresslyListedPermitted { age := 14, work := Work.produceAndGoods, separateFromMeatAreas := false } == false
#guard expresslyListedPermitted { age := 15, work := Work.produceAndGoods } == true
#guard expresslyListedPermitted { age := 14, work := Work.kitchenFood, prohibitedByChapter := true } == false
#guard expresslyListedPermitted { age := 14, work := Work.otherWork } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 14 office work (P01 P02): listed work, age 14
#guard (expresslyListedPermitted {age := 14, work := Work.officeClerical} == true)

-- age 15 office work (P01 P02): age 15 covered
#guard (expresslyListedPermitted {age := 15, work := Work.officeClerical} == true)

-- age 13 office work (P01 P02): only 14 and 15
#guard (expresslyListedPermitted {age := 13, work := Work.officeClerical} == false)

-- age 16 office work (P01 P02): only 14 and 15
#guard (expresslyListedPermitted {age := 16, work := Work.officeClerical} == false)

-- cashiering (P03): listed
#guard (expresslyListedPermitted {age := 14, work := Work.salesAndDisplay} == true)

-- price marking (P04): listed
#guard (expresslyListedPermitted {age := 15, work := Work.pricingPacking} == true)

-- bagging (P05): listed
#guard (expresslyListedPermitted {age := 14, work := Work.baggingCarryOut} == true)

-- errand delivery (P06): listed
#guard (expresslyListedPermitted {age := 14, work := Work.errandDelivery} == true)

-- cleanup without power mower (P07): listed
#guard (expresslyListedPermitted {age := 14, work := Work.cleanup, usesPowerMowerOrCutter := false} == true)

-- cleanup with power mower (P07): power-driven mowers excluded
#guard (expresslyListedPermitted {age := 14, work := Work.cleanup, usesPowerMowerOrCutter := true} == false)

-- kitchen work (P08): listed
#guard (expresslyListedPermitted {age := 15, work := Work.kitchenFood} == true)

-- produce separate from meat areas (P09): listed with location limit met
#guard (expresslyListedPermitted {age := 14, work := Work.produceAndGoods, separateFromMeatAreas := true} == true)

-- produce near meat areas (P09): location limit not met
#guard (expresslyListedPermitted {age := 14, work := Work.produceAndGoods, separateFromMeatAreas := false} == false)

-- listed work otherwise prohibited (P01 P02): only occupations not otherwise prohibited
#guard (expresslyListedPermitted {age := 14, work := Work.officeClerical, prohibitedByChapter := true} == false)

-- other work (P01): not expressly listed
#guard (expresslyListedPermitted {age := 14, work := Work.otherWork} == false)

-- age 16 kitchen (P01 P08): only 14 and 15
#guard (expresslyListedPermitted {age := 16, work := Work.kitchenFood} == false)

-- age 13 cleanup without mower (P01 P07): only 14 and 15
#guard (expresslyListedPermitted {age := 13, work := Work.cleanup} == false)

end CaliforniaLaw.LAB.S1294_3

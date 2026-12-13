/-!
# Vehicle Code § 21100.3

Status: **passed**

## The law

Stats. 1976, Ch. 15. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** It is unlawful for any person to disobey the traffic directions of a person appointed or authorized by a local authority to regulate traffic pursuant to subdivision (e) of Section 21100 when such appointee is wearing an official insignia issued by the local authority and is acting in the course of his appointed duties.
-/

/-!
## Points a checker marked as unclear or missing

- wearingOfficialInsignia's doc requires the insignia to be issued by the local authority. The single flag covers both 'official' and 'issued by the local authority'.
-/

namespace CaliforniaLaw.VEH.S21100_3

/-- One instance of a person responding to traffic directions (P01). -/
structure Case where
  /-- The person giving directions was appointed or authorized by a local authority to regulate traffic under Section 21100(e) (P01). -/
  directorAuthorizedUnder21100e : Bool := false
  /-- The director was wearing an official insignia issued by the local authority (P01). -/
  wearingOfficialInsignia : Bool := false
  /-- The director was acting in the course of appointed duties (P01). -/
  actingInCourseOfDuties : Bool := false
  /-- The person disobeyed the traffic directions (P01). -/
  disobeyed : Bool := false
  deriving DecidableEq, Repr

/-- True if the disobedience is unlawful under this section. Does not cover penalties. -/
-- "It is unlawful for any person to disobey the traffic directions of a person appointed
-- or authorized by a local authority to regulate traffic pursuant to subdivision (e) of
-- Section 21100 when such appointee is wearing an official insignia issued by the local
-- authority and is acting in the course of his appointed duties."
def isUnlawful (c : Case) : Bool :=
  c.disobeyed && c.directorAuthorizedUnder21100e && c.wearingOfficialInsignia
    && c.actingInCourseOfDuties

#guard isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := true } = true
#guard isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := true } = false
#guard isUnlawful { wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := true } = false
#guard isUnlawful { directorAuthorizedUnder21100e := true, actingInCourseOfDuties := true, disobeyed := true } = false
#guard isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, disobeyed := true } = false
#guard isUnlawful {} = false
#guard isUnlawful { disobeyed := true } = false
#guard isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): disobeyed authorized, insignia-wearing appointee on duty
#guard (isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := true } == true)

-- not authorized under 21100(e) (P01): director must be appointed/authorized under 21100(e)
#guard (isUnlawful { directorAuthorizedUnder21100e := false, wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := true } == false)

-- no insignia (P01): only when wearing official insignia
#guard (isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := false, actingInCourseOfDuties := true, disobeyed := true } == false)

-- off duty (P01): only when acting in course of appointed duties
#guard (isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := false, disobeyed := true } == false)

-- obeyed (P01): unlawful act is disobeying
#guard (isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := false } == false)

-- nothing (P01): no element
#guard (isUnlawful {} == false)

-- disobeyed only (P01): director conditions missing
#guard (isUnlawful { disobeyed := true } == false)

-- no insignia and off duty (P01): both conditions missing
#guard (isUnlawful { directorAuthorizedUnder21100e := true, disobeyed := true } == false)

-- unauthorized with insignia on duty (P01): not appointed under 21100(e)
#guard (isUnlawful { wearingOfficialInsignia := true, actingInCourseOfDuties := true, disobeyed := true } == false)

-- all director conditions, obeyed (P01): no disobedience
#guard (isUnlawful { directorAuthorizedUnder21100e := true, wearingOfficialInsignia := true, actingInCourseOfDuties := true } == false)

-- insignia only, disobeyed (P01): not authorized, not on duty
#guard (isUnlawful { wearingOfficialInsignia := true, disobeyed := true } == false)

-- authorized and on duty, no insignia, disobeyed (P01): insignia required
#guard (isUnlawful { directorAuthorizedUnder21100e := true, actingInCourseOfDuties := true, disobeyed := true } == false)

end CaliforniaLaw.VEH.S21100_3

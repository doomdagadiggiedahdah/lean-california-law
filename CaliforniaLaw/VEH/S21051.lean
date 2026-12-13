/-!
# Vehicle Code § 21051

Status: **passed**

## The law

Stats. 2007, Ch. 682, Sec. 15 (AB 430, 2007-08 session). In force from 2008-01-01.

**P01** The following sections apply to trolley coaches:

**P02** (a) Sections 1800, 4000, 4001, 4002, 4003, 4006, 4009, 4150, 4151, 4152, 4153, 4155, 4156, 4158, 4166, 4300 to 4309, inclusive, 4450 to 4454, inclusive, 4457, 4458, 4459, 4460, 4600 to 4610, inclusive, 4750, 4751, 4850, 4851, 4852, 4853, 5000, 5200 to 5205, inclusive, 5904, 6052, 8801, 9254, and 40001 with respect to 4000, relating to original and renewal of registration.

**P03** (b) Sections 9250, 9265, 9400, 9406, 9407, 9408, 9550, 9552, 9553, 9554, 9800 to 9808, inclusive, 14901, 42230 to 42233, inclusive, relating to registration and other fees.

**P04** (c) Sections 2800, 10851, 10852, 10853, 20001 to 20009, inclusive, 21052, 21053, 21054, 21450 to 21457, inclusive, 21461, 21650, 21651, 21658, 21659, 21700, 21701, 21702, 21703, 21709, 21712, 21750, 21753, 21754, 21755, 21800, 21801, 21802, 21806, 21950, 21951, 22106, 22107, 22108, 22109, 22350, 22351, 22352, 22400, 22450 to 22453, inclusive, 23103, 23104, 23105, 23110, 23152, 23153, 40831, 42002 with respect to 10852 and 10853, and 42004, relating to traffic laws.

**P05** (d) Sections 26706, 26707, and 26708, relating to equipment.

**P06** (e) Sections 17301, 17302, 17303, 21461, 35000, 35100, 35101, 35105, 35106, 35111, 35550, 35551, 35750, 35751, 35753, 40000.1 to 40000.25, inclusive, 40001, 40003, and 42031, relating to the size, weight, and loading of vehicles.
-/

/-!
## Choices made where the text is open

- Section 40001 is limited to section 4000 in (a) but listed outright in (e). I treat it as applying outright, since (e) names it without limit.
- The range "40000.1 to 40000.25" is read as the decimal parts 1 through 25 as whole numbers, as the header defines them.
- Whether single-digit decimal sections such as 40000.3 to 40000.9 fall inside "40000.1 to 40000.25, inclusive" (yes under section-number order, no under numeric order).
- Whether 40001 asked "with respect to" some section other than 4000 matters, given it is also listed outright in (e).
-/

/-!
## Points a checker marked as unclear or missing

- The code treats '40000.1 to 40000.25' as section subnumbers 1..25 (so 40000.3 is inside the range) rather than as decimal fractions. This is the natural reading for section numbering.
-/

namespace CaliforniaLaw.VEH.S21051

/-- A Vehicle Code section asked about (VEH 21051). -/
structure Case where
  /-- The whole-number part of the Vehicle Code section number, e.g. 4000 or 40000 (P02-P06). -/
  sectionNumber : Nat := 0
  /-- The part written after a decimal point, if any, as an integer: 40000.1 is `some 1`, 40000.25 is `some 25`; `none` for a plain number like 4000 (P06). -/
  decimalPart : Option Nat := none
  /-- The other Vehicle Code section that the question concerns, when asking about section 42002 as applied to 10852 or 10853 (P04); otherwise `none`. -/
  respectingSection : Option Nat := none
  deriving DecidableEq, Repr

def inRange (n lo hi : Nat) : Bool :=
  decide (lo ≤ n ∧ n ≤ hi)

/-
(a) "Sections 1800, 4000, 4001, 4002, 4003, 4006, 4009, 4150, 4151, 4152, 4153, 4155, 4156, 4158,
4166, 4300 to 4309, inclusive, 4450 to 4454, inclusive, 4457, 4458, 4459, 4460, 4600 to 4610,
inclusive, 4750, 4751, 4850, 4851, 4852, 4853, 5000, 5200 to 5205, inclusive, 5904, 6052, 8801, 9254,
and 40001 with respect to 4000". Section 40001 is listed outright in (e), so it is handled there.
-/
def inSubdivA (n : Nat) : Bool :=
  [1800, 4000, 4001, 4002, 4003, 4006, 4009, 4150, 4151, 4152, 4153, 4155, 4156, 4158, 4166,
   4457, 4458, 4459, 4460, 4750, 4751, 4850, 4851, 4852, 4853, 5000, 5904, 6052, 8801,
   9254].contains n ||
  inRange n 4300 4309 || inRange n 4450 4454 || inRange n 4600 4610 || inRange n 5200 5205

/-
(b) "Sections 9250, 9265, 9400, 9406, 9407, 9408, 9550, 9552, 9553, 9554, 9800 to 9808, inclusive,
14901, 42230 to 42233, inclusive".
-/
def inSubdivB (n : Nat) : Bool :=
  [9250, 9265, 9400, 9406, 9407, 9408, 9550, 9552, 9553, 9554, 14901].contains n ||
  inRange n 9800 9808 || inRange n 42230 42233

/-
(c) "Sections 2800, 10851, 10852, 10853, 20001 to 20009, inclusive, 21052, 21053, 21054, 21450 to
21457, inclusive, 21461, 21650, 21651, 21658, 21659, 21700, 21701, 21702, 21703, 21709, 21712,
21750, 21753, 21754, 21755, 21800, 21801, 21802, 21806, 21950, 21951, 22106, 22107, 22108, 22109,
22350, 22351, 22352, 22400, 22450 to 22453, inclusive, 23103, 23104, 23105, 23110, 23152, 23153,
40831, 42002 with respect to 10852 and 10853, and 42004". Section 42002 is handled separately
through `respectingSection`.
-/
def inSubdivC (n : Nat) (r : Option Nat) : Bool :=
  [2800, 10851, 10852, 10853, 21052, 21053, 21054, 21461, 21650, 21651, 21658, 21659, 21700,
   21701, 21702, 21703, 21709, 21712, 21750, 21753, 21754, 21755, 21800, 21801, 21802, 21806,
   21950, 21951, 22106, 22107, 22108, 22109, 22350, 22351, 22352, 22400, 23103, 23104, 23105,
   23110, 23152, 23153, 40831, 42004].contains n ||
  inRange n 20001 20009 || inRange n 21450 21457 || inRange n 22450 22453 ||
  (n == 42002 && (r == some 10852 || r == some 10853))

/-
(d) "Sections 26706, 26707, and 26708".
-/
def inSubdivD (n : Nat) : Bool :=
  [26706, 26707, 26708].contains n

/-
(e) "Sections 17301, 17302, 17303, 21461, 35000, 35100, 35101, 35105, 35106, 35111, 35550, 35551,
35750, 35751, 35753, 40000.1 to 40000.25, inclusive, 40001, 40003, and 42031". The decimal sections
are 40000.k for k from 1 to 25.
-/
def inSubdivE (n : Nat) (d : Option Nat) : Bool :=
  match d with
  | none =>
      [17301, 17302, 17303, 21461, 35000, 35100, 35101, 35105, 35106, 35111, 35550, 35551,
       35750, 35751, 35753, 40001, 40003, 42031].contains n
  | some k => n == 40000 && inRange k 1 25

/-- True if this Vehicle Code section is listed as applying to trolley coaches: any section named in subdivisions (a)-(e), including ranges "to ... inclusive" (decimal sections 40000.1 to 40000.25 inclusive), with these limits: 40001 as listed in (a) is only with respect to 4000 but is listed outright in (e); 42002 applies only with respect to 10852 and 10853. False for any section not named. Does NOT cover whether the section is otherwise applicable. -/
/-
"The following sections apply to trolley coaches: (a) ... (b) ... (c) ... (d) ... (e) ..."
A section applies if it is named in any one subdivision.
-/
def appliesToTrolleyCoaches (c : Case) : Bool :=
  match c.decimalPart with
  | some k => inSubdivE c.sectionNumber (some k)
  | none =>
      inSubdivA c.sectionNumber || inSubdivB c.sectionNumber ||
      inSubdivC c.sectionNumber c.respectingSection || inSubdivD c.sectionNumber ||
      inSubdivE c.sectionNumber none

#guard appliesToTrolleyCoaches { sectionNumber := 4000 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 4300 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 4309 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 4310 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 4299 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 4854 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 4853 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 9808 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 9809 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 42233 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 42234 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 21461 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 26707 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 40001 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 40000 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 40000, decimalPart := some 1 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 40000, decimalPart := some 25 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 40000, decimalPart := some 26 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 40000, decimalPart := some 0 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 4000, decimalPart := some 5 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 42002, respectingSection := some 10852 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 42002, respectingSection := some 10853 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 42002, respectingSection := some 10851 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 42002 } = false
#guard appliesToTrolleyCoaches { sectionNumber := 42004 } = true
#guard appliesToTrolleyCoaches { sectionNumber := 1 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 4000 (P02): listed (a)
#guard (appliesToTrolleyCoaches {sectionNumber := 4000} == true)

-- 4004 not listed (P02): gap
#guard (appliesToTrolleyCoaches {sectionNumber := 4004} == false)

-- 4299 below range (P02): one under 4300
#guard (appliesToTrolleyCoaches {sectionNumber := 4299} == false)

-- 4300 start of range (P02): inclusive
#guard (appliesToTrolleyCoaches {sectionNumber := 4300} == true)

-- 4309 end of range (P02): inclusive
#guard (appliesToTrolleyCoaches {sectionNumber := 4309} == true)

-- 4310 above range (P02): one over
#guard (appliesToTrolleyCoaches {sectionNumber := 4310} == false)

-- 9808 and 9809 (P03): 9800-9808 inclusive
#guard (appliesToTrolleyCoaches {sectionNumber := 9808} == true && appliesToTrolleyCoaches {sectionNumber := 9809} == false)

-- 20009 and 20010 (P04): 20001-20009
#guard (appliesToTrolleyCoaches {sectionNumber := 20009} == true && appliesToTrolleyCoaches {sectionNumber := 20010} == false)

-- 21461 (P04 P06): listed
#guard (appliesToTrolleyCoaches {sectionNumber := 21461} == true)

-- 26707 (P05): equipment
#guard (appliesToTrolleyCoaches {sectionNumber := 26707} == true)

-- 42031 (P06): listed (e)
#guard (appliesToTrolleyCoaches {sectionNumber := 42031} == true)

-- 40001 outright (P06): listed in (e) outright
#guard (appliesToTrolleyCoaches {sectionNumber := 40001} == true)

-- 42002 re 10852 (P04): with respect to 10852
#guard (appliesToTrolleyCoaches {sectionNumber := 42002, respectingSection := some 10852} == true)

-- 42002 re 10853 (P04): with respect to 10853
#guard (appliesToTrolleyCoaches {sectionNumber := 42002, respectingSection := some 10853} == true)

-- 42002 re 10851 (P04): only 10852, 10853
#guard (appliesToTrolleyCoaches {sectionNumber := 42002, respectingSection := some 10851} == false)

-- 42002 plain (P04): limited
#guard (appliesToTrolleyCoaches {sectionNumber := 42002} == false)

-- 40000.1 (P06): range start
#guard (appliesToTrolleyCoaches {sectionNumber := 40000, decimalPart := some 1} == true)

-- 40000.25 (P06): range end
#guard (appliesToTrolleyCoaches {sectionNumber := 40000, decimalPart := some 25} == true)

-- 40000.15 (P06): inside range
#guard (appliesToTrolleyCoaches {sectionNumber := 40000, decimalPart := some 15} == true)

-- 40000.26 (P06): past range
#guard (appliesToTrolleyCoaches {sectionNumber := 40000, decimalPart := some 26} == false)

-- 40000 plain (P06): not listed
#guard (appliesToTrolleyCoaches {sectionNumber := 40000} == false)

-- 4000.1 not listed (P02): different section
#guard (appliesToTrolleyCoaches {sectionNumber := 4000, decimalPart := some 1} == false)

-- 42004 and 40831 (P04): listed
#guard (appliesToTrolleyCoaches {sectionNumber := 42004} == true && appliesToTrolleyCoaches {sectionNumber := 40831} == true)

-- section 0 (P01): not named
#guard (appliesToTrolleyCoaches {} == false)

end CaliforniaLaw.VEH.S21051

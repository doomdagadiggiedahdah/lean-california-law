/-!
# Business and Professions Code § 17570

Status: **passed**

## The law

Stats. 1977, Ch. 365. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** On and after July 1, 1969, every person who owns a vending machine shall have his name and address affixed thereto in a place where it may be seen by anyone using the machine.

**P02** Notwithstanding the foregoing, in the event that a person owns more than one vending machine located at the same place, such a person may, as an alternative to the above, post a clearly readable sign containing his name and address in a conspicuous location near the machines.
-/

/-!
## Choices made where the text is open

- "Clearly readable" and "conspicuous location" are matters of judgment. I use the yes/no fields from the header.
- P01 requires the name and address on each machine. The header has one yes/no field for all machines at the place, so I use it as covering all of them.
- The sign alternative is only for owners with more than one machine at the same place. I read "more than one" as 2 or more. An owner of one machine must affix the name and address.
- The header has no fact for the owner's pre-1969 ownership beyond one flag. I treat a false flag as no duty.
-/

/-!
## Points a checker marked as unclear or missing

- signPosted is taken to mean a sign that contains both name and address (P02). There is no separate field for what the sign says.
- When there are several machines, nameAddressAffixedVisible is a single flag for 'the machine(s)'. It cannot express the name being affixed to only some of the machines.
-/

namespace CaliforniaLaw.BPC.S17570

/-- One owner of vending machines at one place, and how the owner's identity is displayed (P01, P02). -/
structure Case where
  /-- Number of vending machines the person owns that are located at this same place (P02). Zero means the person owns none here, so no duty arises. -/
  machinesAtPlace : Nat := 0
  /-- True if the machines are being owned on or after July 1, 1969 (P01). -/
  onOrAfterJuly1969 : Bool := true
  /-- True if the owner's name and address are affixed to the machine(s) in a place where anyone using the machine may see them (P01). -/
  nameAddressAffixedVisible : Bool := false
  /-- True if a sign containing the owner's name and address has been posted near the machines (P02). -/
  signPosted : Bool := false
  /-- True if that sign is clearly readable (P02). -/
  signClearlyReadable : Bool := false
  /-- True if that sign is in a conspicuous location near the machines (P02). -/
  signConspicuousNearMachines : Bool := false
  deriving DecidableEq, Repr

/-- Whether the owner complies with the name-and-address display duty: 1 if complies (or no duty because no machine or before July 1, 1969), 0 if not. The alternative sign is available only if the owner has more than one machine at the same place. Does NOT cover whether the device is a "vending machine" by definition (assume the machines are), nor penalties. -/
/- P01: "On and after July 1, 1969, every person who owns a vending machine shall have his name and address affixed
   thereto in a place where it may be seen by anyone using the machine."
   P02: "in the event that a person owns more than one vending machine located at the same place, such a person may, as
   an alternative to the above, post a clearly readable sign containing his name and address in a conspicuous location
   near the machines." -/
def complies (c : Case) : Nat :=
  if c.machinesAtPlace = 0 then 1
  else if !c.onOrAfterJuly1969 then 1
  else if c.nameAddressAffixedVisible then 1
  else if c.machinesAtPlace > 1 && c.signPosted && c.signClearlyReadable && c.signConspicuousNearMachines then 1
  else 0

#guard complies {} == 1
#guard complies { machinesAtPlace := 1, onOrAfterJuly1969 := false } == 1
#guard complies { machinesAtPlace := 1 } == 0
#guard complies { machinesAtPlace := 1, nameAddressAffixedVisible := true } == 1
#guard complies { machinesAtPlace := 1, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := true } == 0
#guard complies { machinesAtPlace := 2, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := true } == 1
#guard complies { machinesAtPlace := 2, signPosted := true, signClearlyReadable := false, signConspicuousNearMachines := true } == 0
#guard complies { machinesAtPlace := 2, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := false } == 0
#guard complies { machinesAtPlace := 2, signPosted := false, signClearlyReadable := true, signConspicuousNearMachines := true } == 0
#guard complies { machinesAtPlace := 2, nameAddressAffixedVisible := true } == 1
#guard complies { machinesAtPlace := 5 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no machines (P01): no duty
#guard (complies {machinesAtPlace := 0} == 1)

-- before July 1969 (P01): duty begins July 1, 1969
#guard (complies {machinesAtPlace := 3, onOrAfterJuly1969 := false} == 1)

-- one machine, affixed (P01): name and address affixed visibly
#guard (complies {machinesAtPlace := 1, nameAddressAffixedVisible := true} == 1)

-- one machine, nothing (P01): must affix name and address
#guard (complies {machinesAtPlace := 1} == 0)

-- one machine, sign only (P02): sign alternative needs more than one machine
#guard (complies {machinesAtPlace := 1, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := true} == 0)

-- two machines, proper sign (P02): more than one machine at same place
#guard (complies {machinesAtPlace := 2, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := true} == 1)

-- two machines, sign not readable (P02): sign must be clearly readable
#guard (complies {machinesAtPlace := 2, signPosted := true, signClearlyReadable := false, signConspicuousNearMachines := true} == 0)

-- two machines, sign not conspicuous (P02): sign must be in conspicuous location
#guard (complies {machinesAtPlace := 2, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := false} == 0)

-- two machines, no sign no affix (P01 P02): neither method used
#guard (complies {machinesAtPlace := 2} == 0)

-- two machines, affixed (P01): primary method still available
#guard (complies {machinesAtPlace := 2, nameAddressAffixedVisible := true} == 1)

-- five machines, proper sign (P02): more than one machine
#guard (complies {machinesAtPlace := 5, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := true} == 1)

-- one machine, before 1969, nothing (P01): no duty before July 1, 1969
#guard (complies {machinesAtPlace := 1, onOrAfterJuly1969 := false} == 1)

-- one machine, affixed and sign (P01): affixing satisfies duty
#guard (complies {machinesAtPlace := 1, nameAddressAffixedVisible := true, signPosted := true, signClearlyReadable := true, signConspicuousNearMachines := true} == 1)

end CaliforniaLaw.BPC.S17570

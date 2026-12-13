/-!
# Civil Code § 3341

Status: **passed**

## The law

Stats. 1945, Ch. 1327. In force from between 1945-01-01 and 1947-01-01 (exact day not in files).

**P01** The owner, possessor, or harborer of any dog or other animal, that shall, on the premises of any person other than the owner, possessor, or harborer of such dog or other animal, kill, worry, or wound any bovine animal, swine, horse, mule, burro, sheep, angora goat, or cashmere goat, or poultry, shall be liable to the owner of the same for the damages and costs of suit, to be recovered in any court of competent jurisdiction:
1.

**P02** In the prosecution of actions under the provisions of this chapter, it shall not be necessary for the plaintiff to show that the owner, possessor, or harborer of such dog or other
animal, had knowledge of the fact that such dog or other animal would kill, wound or worry bovine animals, swine, horses, mules, burros, sheep, goats, or poultry.
2.

**P03** Any person on finding any dog or dogs, or other animal, not on the premises of the owner or possessor of such dog or dogs, or other animal, worrying, wounding, or killing any bovine animals, swine, horses, mules, burros, sheep, angora or cashmere goats, may, at the time of finding such dog or dogs, or other animal, kill the same, and the owner or owners thereof shall sustain no action for damages against any person so killing such dog or dogs, or other animal.

**P04** Nothing in this section shall render an owner, possessor, or harborer of a dog liable for the accidental or unavoidable killing or injury of any bovine animal, swine, horse, mule, burro, sheep, angora goat, cashmere goat, or poultry which occurs in connection with or as a incident to
the driving or herding the same from the premises of the owner, possessor, or harborer of the dog, whether such killing or injury occurs upon such premises or off of such premises.
-/

/-!
## Choices made where the text is open

- P04 exempts "accidental or unavoidable killing or injury" incident to driving or herding. I apply it to killing and wounding only, not to worrying. Should "worry" be exempt too?
- Poultry is in P01 and P04 but not in P03's list. I follow that literally: owners are liable for poultry, but a finder may not kill an animal attacking poultry under P03. Was the omission intended?
- P02 says "goats" and P01 says "angora goat, or cashmere goat". I read "goats" as those two kinds only.
- P03 lets a finder kill the animal "on finding" it. I require that the act be in progress when it was found, using `actInProgressWhenFound`.
- P03 names "owner or possessor" but not "harborer". I follow the text and use the header's one flag.
- P03's "no action for damages" shield for the killer is folded into `mayKillAttacker`. There is no separate damages rule.
- P01: the text names liability "on the premises of any person other than the owner, possessor, or harborer". I use the header's `onOthersPremises` flag for that.
- Header gap: no field for the victim's owner, or for whether the killed animal was the "attacker" in the P03 sense. Both are taken as given.
- P04 speaks only of owners of a dog, not "other animal"; the model has no dog/other flag, so cases relying on that difference are left out.
- Whether P04 (accidental herding) affects mayKillAttacker: P04 speaks only of liability, so it was not tested.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies P04 only to killing and wounding, not to worrying, reading 'killing or injury' as excluding worrying. That is a fair reading.
- P04's exception covers only the owner, possessor or harborer 'of a dog', while P01 covers 'any dog or other animal'. The Case has no field for whether the attacker is a dog. If the attacker is not a dog, the accidental-herding exception should not remove liability, but the model cannot express that difference.
- P03 requires killing 'at the time of finding'. That is folded into actInProgressWhenFound; a later killing can only be expressed by setting that flag false.
-/

namespace CaliforniaLaw.CIV.S3341

/-- Kind of animal that was killed, worried or wounded (P01, P03). -/
inductive Victim where
  /-- Bovine animal. -/
  | bovine
  /-- Swine. -/
  | swine
  /-- Horse. -/
  | horse
  /-- Mule. -/
  | mule
  /-- Burro. -/
  | burro
  /-- Sheep. -/
  | sheep
  /-- Angora goat. -/
  | angoraGoat
  /-- Cashmere goat. -/
  | cashmereGoat
  /-- Poultry (listed in P01 and P04, but NOT in P03's list). -/
  | poultry
  /-- Any other animal. -/
  | other
  deriving DecidableEq, Repr

/-- What the attacking dog or other animal did (P01, P03). -/
inductive Act where
  /-- Killed the victim. -/
  | kill
  /-- Worried the victim. -/
  | worry
  /-- Wounded the victim. -/
  | wound
  /-- None of these. -/
  | noAct
  deriving DecidableEq, Repr

/-- One incident involving a dog or other animal and livestock (P01-P04). -/
structure Case where
  /-- Kind of animal attacked (P01, P03). -/
  victim : Victim := Victim.other
  /-- What the attacking animal did (P01, P03). -/
  act : Act := Act.noAct
  /-- The act took place on the premises of someone other than the owner, possessor or
  harborer of the attacking animal (P01). -/
  onOthersPremises : Bool := false
  /-- The attacking animal was not on the premises of its owner or possessor when found (P03). -/
  attackerNotOnOwnerPremises : Bool := false
  /-- The act was in progress when the person found the animal and killed it (P03). -/
  actInProgressWhenFound : Bool := false
  /-- Owner/possessor/harborer knew the animal would attack livestock (P02: not needed). -/
  ownerKnewPropensity : Bool := false
  /-- The killing or injury was accidental or unavoidable and occurred in connection with
  or incident to driving or herding the victim from the premises of the dog's owner,
  possessor or harborer, on or off those premises (P04). -/
  accidentalDuringDrivingOrHerding : Bool := false
  deriving DecidableEq, Repr

/-- Helper: victims listed in P01 (and P04): bovine, swine, horse, mule, burro, sheep,
angora goat, cashmere goat, poultry. -/
def isP01Victim (v : Victim) : Bool :=
  match v with
  | Victim.other => false
  | _ => true

/-- Helper: victims listed in P03: the same, but without poultry. -/
def isP03Victim (v : Victim) : Bool :=
  match v with
  | Victim.other => false
  | Victim.poultry => false
  | _ => true

/-- Helper: the act is killing, worrying or wounding. -/
def isAttack (a : Act) : Bool :=
  match a with
  | Act.noAct => false
  | _ => true

/-- Whether the owner, possessor or harborer of the attacking animal is liable to the
victim's owner for damages and costs of suit under this section (P01, P02, P04).
Does NOT cover the amount of damages. -/
/- "The owner, possessor, or harborer of any dog or other animal, that shall, on the premises
of any person other than the owner, possessor, or harborer ..., kill, worry, or wound any
bovine animal, swine, horse, mule, burro, sheep, angora goat, or cashmere goat, or poultry,
shall be liable to the owner". P02: no need to show knowledge (so `ownerKnewPropensity` is
ignored). P04: "Nothing in this section shall render ... liable for the accidental or
unavoidable killing or injury ... which occurs in connection with or as a incident to the
driving or herding". I apply P04 to killing and wounding only; worrying is not a "killing or
injury" (see the open points above). -/
def ownerLiable (c : Case) : Bool :=
  isP01Victim c.victim && isAttack c.act && c.onOthersPremises &&
    !(c.accidentalDuringDrivingOrHerding && (c.act == Act.kill || c.act == Act.wound))

/-- Whether a person who finds the attacking animal may kill it at that time with no
damages action by its owner (P03). Does NOT cover other law. -/
/- "Any person on finding any dog or dogs, or other animal, not on the premises of the owner
or possessor ..., worrying, wounding, or killing any bovine animals, swine, horses, mules,
burros, sheep, angora or cashmere goats, may, at the time of finding ..., kill the same". -/
def mayKillAttacker (c : Case) : Bool :=
  isP03Victim c.victim && isAttack c.act && c.attackerNotOnOwnerPremises && c.actInProgressWhenFound

#guard ownerLiable { victim := Victim.sheep, act := Act.kill, onOthersPremises := true } == true
#guard ownerLiable { victim := Victim.poultry, act := Act.wound, onOthersPremises := true } == true
#guard ownerLiable { victim := Victim.horse, act := Act.worry, onOthersPremises := true } == true
#guard ownerLiable { victim := Victim.other, act := Act.kill, onOthersPremises := true } == false
#guard ownerLiable { victim := Victim.sheep, act := Act.noAct, onOthersPremises := true } == false
#guard ownerLiable { victim := Victim.sheep, act := Act.kill, onOthersPremises := false } == false
#guard ownerLiable { victim := Victim.sheep, act := Act.kill, onOthersPremises := true, ownerKnewPropensity := true } == true
#guard ownerLiable { victim := Victim.sheep, act := Act.kill, onOthersPremises := true, accidentalDuringDrivingOrHerding := true } == false
#guard ownerLiable { victim := Victim.sheep, act := Act.wound, onOthersPremises := true, accidentalDuringDrivingOrHerding := true } == false
#guard ownerLiable { victim := Victim.sheep, act := Act.worry, onOthersPremises := true, accidentalDuringDrivingOrHerding := true } == true
#guard mayKillAttacker { victim := Victim.bovine, act := Act.worry, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true } == true
#guard mayKillAttacker { victim := Victim.cashmereGoat, act := Act.kill, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true } == true
#guard mayKillAttacker { victim := Victim.poultry, act := Act.kill, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true } == false
#guard mayKillAttacker { victim := Victim.sheep, act := Act.kill, attackerNotOnOwnerPremises := false, actInProgressWhenFound := true } == false
#guard mayKillAttacker { victim := Victim.sheep, act := Act.kill, attackerNotOnOwnerPremises := true, actInProgressWhenFound := false } == false
#guard mayKillAttacker { victim := Victim.sheep, act := Act.noAct, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dog kills sheep on neighbor's land (P01): listed victim, listed act, others' premises
#guard (ownerLiable {victim := Victim.sheep, act := Act.kill, onOthersPremises := true} == true)

-- worries poultry (P01): poultry listed in P01
#guard (ownerLiable {victim := Victim.poultry, act := Act.worry, onOthersPremises := true} == true)

-- wounds cashmere goat (P01): listed
#guard (ownerLiable {victim := Victim.cashmereGoat, act := Act.wound, onOthersPremises := true} == true)

-- other animal victim (P01): not listed
#guard (ownerLiable {victim := Victim.other, act := Act.kill, onOthersPremises := true} == false)

-- on owner's own premises (P01): must be on premises of someone else
#guard (ownerLiable {victim := Victim.horse, act := Act.kill, onOthersPremises := false} == false)

-- no act (P01): no kill/worry/wound
#guard (ownerLiable {victim := Victim.mule, act := Act.noAct, onOthersPremises := true} == false)

-- knowledge not needed (P01 P02): plaintiff need not show knowledge
#guard (ownerLiable {victim := Victim.bovine, act := Act.wound, onOthersPremises := true, ownerKnewPropensity := false} == true)

-- accidental during herding (P01 P04): P04 excludes accidental herding injuries even off premises
#guard (ownerLiable {victim := Victim.sheep, act := Act.kill, onOthersPremises := true, accidentalDuringDrivingOrHerding := true} == false)

-- kill attacker of burro (P03): found off owner's premises worrying listed animal
#guard (mayKillAttacker {victim := Victim.burro, act := Act.worry, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true} == true)

-- kill attacker of swine (P03): listed
#guard (mayKillAttacker {victim := Victim.swine, act := Act.kill, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true} == true)

-- kill attacker of poultry (P03): poultry not in P03 list
#guard (mayKillAttacker {victim := Victim.poultry, act := Act.kill, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true} == false)

-- attacker on owner's premises (P03): must be off owner's premises
#guard (mayKillAttacker {victim := Victim.sheep, act := Act.kill, attackerNotOnOwnerPremises := false, actInProgressWhenFound := true} == false)

-- not at time of finding (P03): only at the time of finding it attacking
#guard (mayKillAttacker {victim := Victim.sheep, act := Act.wound, attackerNotOnOwnerPremises := true, actInProgressWhenFound := false} == false)

-- attacker of other animal (P03): not listed
#guard (mayKillAttacker {victim := Victim.other, act := Act.kill, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true} == false)

-- angora goat (P03): listed
#guard (mayKillAttacker {victim := Victim.angoraGoat, act := Act.wound, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true} == true)

-- no act (P03): not worrying, wounding or killing
#guard (mayKillAttacker {victim := Victim.sheep, act := Act.noAct, attackerNotOnOwnerPremises := true, actInProgressWhenFound := true} == false)

end CaliforniaLaw.CIV.S3341

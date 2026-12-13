/-!
# Code of Civil Procedure § 458

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In pleading the Statute of Limitations it is not necessary to state the facts showing the defense, but it may be stated generally that the cause of action is barred by the provisions of Section ____ (giving the number of the section and subdivision thereof, if it is so divided, relied upon) of T he C ode of C ivil P rocedure ; and if such allegation be controverted, the party pleading must establish, on the trial, the facts showing that the cause of action is so barred.
-/

/-!
## Choices made where the text is open

- If the pleader stated the facts in detail (not the general allegation) and the other side denies them, the text does not say who must prove what. I required proof at trial only when the general allegation was made and controverted, as the header comment says.
- Both functions return false when the pleading is not a limitations-defense pleading; the text says nothing about other pleadings. Is that the right default?
- The text does not say whether citing the wrong section makes the general allegation insufficient; allegedGenerallyCitingSection is taken as already meaning a proper citation.
- Facts stated in detail (no general allegation) and controverted: the trial-proof sentence speaks of "such allegation", i.e. the general allegation; whether it reaches a detailed factual pleading is not stated.
- Pleadings that are not a Statute of Limitations defense (isLimitationsDefensePleading false): the section says nothing about them.
-/

/-!
## Points a checker marked as unclear or missing

- The trial-proof burden is tied to 'such allegation', meaning the general allegation. When facts were pleaded in full and then controverted, this section does not itself impose the burden, and the code returns false.
- allegedGenerallyCitingSection combines citing the section with citing the subdivision when the section is divided. A general allegation that leaves out a required subdivision cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S458

/-- Facts about pleading the Statute of Limitations as a defense (CCP 458, P01). -/
structure Case where
  /-- The pleading is one raising the Statute of Limitations defense (P01). -/
  isLimitationsDefensePleading : Bool := true
  /-- The pleader states the facts showing the defense in detail (P01). -/
  factsStated : Bool := false
  /-- The pleader alleges generally that the cause of action is barred by a cited section (and subdivision if divided) of the Code of Civil Procedure (P01). -/
  allegedGenerallyCitingSection : Bool := false
  /-- The opposing party controverts the allegation (P01). -/
  controverted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the limitations defense is sufficiently pleaded: true if facts are stated or the general
allegation citing the section is made. Does NOT cover whether the defense is actually valid. -/
-- Law: "it is not necessary to state the facts showing the defense, but it may be stated generally that the cause of action is barred by the provisions of Section ____".
-- Either way suffices ("or"). Only applies to a limitations-defense pleading.
def pleadingSufficient (c : Case) : Bool :=
  c.isLimitationsDefensePleading && (c.factsStated || c.allegedGenerallyCitingSection)

/-- Whether the pleader must establish at trial the facts showing the cause of action is barred
(true when the general allegation is controverted). -/
-- Law: "if such allegation be controverted, the party pleading must establish, on the trial, the facts showing that the cause of action is so barred."
def mustProveAtTrial (c : Case) : Bool :=
  c.isLimitationsDefensePleading && c.allegedGenerallyCitingSection && c.controverted

#guard pleadingSufficient { factsStated := true }
#guard pleadingSufficient { allegedGenerallyCitingSection := true }
#guard pleadingSufficient { factsStated := true, allegedGenerallyCitingSection := true }
#guard !(pleadingSufficient {})
#guard !(pleadingSufficient { isLimitationsDefensePleading := false, factsStated := true })
#guard mustProveAtTrial { allegedGenerallyCitingSection := true, controverted := true }
#guard !(mustProveAtTrial { allegedGenerallyCitingSection := true })
#guard !(mustProveAtTrial { controverted := true })
#guard !(mustProveAtTrial { isLimitationsDefensePleading := false, allegedGenerallyCitingSection := true, controverted := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing pleaded (P01): neither facts nor general allegation
#guard (pleadingSufficient {} == false)

-- facts stated (P01): stating the facts is sufficient; general form is merely optional
#guard (pleadingSufficient {factsStated := true} == true)

-- general allegation citing section (P01): may be stated generally citing the section
#guard (pleadingSufficient {allegedGenerallyCitingSection := true} == true)

-- both facts and general allegation (P01): either suffices
#guard (pleadingSufficient {factsStated := true, allegedGenerallyCitingSection := true} == true)

-- general allegation controverted still sufficient (P01): controverting goes to proof, not pleading sufficiency
#guard (pleadingSufficient {allegedGenerallyCitingSection := true, controverted := true} == true)

-- only controverted, nothing pleaded (P01): no facts and no general allegation
#guard (pleadingSufficient {controverted := true} == false)

-- general allegation controverted must prove (P01): if such allegation be controverted the pleader must establish the facts at trial
#guard (mustProveAtTrial {allegedGenerallyCitingSection := true, controverted := true} == true)

-- general allegation not controverted (P01): duty arises only if controverted
#guard (mustProveAtTrial {allegedGenerallyCitingSection := true} == false)

-- nothing at all (P01): no allegation, nothing controverted
#guard (mustProveAtTrial {} == false)

-- controverted but no general allegation or facts (P01): there is no such allegation to be controverted
#guard (mustProveAtTrial {controverted := true} == false)

-- general allegation plus facts, controverted (P01): the general allegation was made and controverted
#guard (mustProveAtTrial {factsStated := true, allegedGenerallyCitingSection := true, controverted := true} == true)

-- facts stated, not controverted (P01): nothing controverted
#guard (mustProveAtTrial {factsStated := true} == false)

end CaliforniaLaw.CCP.S458

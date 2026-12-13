/-!
# Labor Code § 973

Status: **passed**

## The law

Stats. 1947, Ch. 281. In force from between 1947-01-01 and 1949-01-01 (exact day not in files).

**P01** If any person advertises for, or seeks employees by means of newspapers, posters, letters, or otherwise, or solicits or communicates by letter or otherwise with persons to work for him or the person for whom he is acting, or to work at any shop, plant, or establishment while a strike, lockout, or other trade dispute is still in active progress at such shop, plant, or establishment, he shall plainly and explicitly mention in such advertisement or oral or written solicitations or communications that a strike, lockout, or other labor disturbance exists.

**P02** The person inserting any such advertisement, solicitation, or communication in a newspaper, on a poster, or otherwise, shall insert in such advertisement, solicitation or communication his own name and, if he is representing another, the name of the person he is representing and at whose direction and under whose authority he is inserting the advertisement, solicitation or communication.

**P03** The appearance of this name in connection with such advertisement, solicitation or communication is prima facie evidence as to the person responsible for the advertisement, solicitation or communication.
-/

/-!
## Choices made where the text is open

- P01: the "while a strike ... is still in active progress" clause may attach only to the last branch ("to work at any shop") or to the whole sentence. I read it as applying to every branch, so both seeksWorkers and disputeInActiveProgress are needed.
- P02: "any such advertisement" may mean only communications made during an active dispute (my reading) or any worker-seeking communication. Under my reading namesRequired is 0 when no dispute is in progress.
- P03: the name is only prima facie evidence of who is responsible; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'any such advertisement, solicitation, or communication' is read as only the P01 communications made during an active dispute. It could also be read as any job advertisement or solicitation of the kinds P01 lists, whether or not a dispute is in progress. In that case namesRequired would be 1 or 2 rather than 0 when there is no dispute. The code's reading is fair.
- The 'while a strike ... is still in active progress' condition is applied to every branch of P01 (advertising, soliciting to work for him, working at a shop). The duty is to disclose that a dispute exists, so this reading is natural.
- P03 (the name appearing is prima facie evidence of who is responsible) is not modeled.
-/

namespace CaliforniaLaw.LAB.S973

/-- Facts about one job advertisement or solicitation. -/
structure Case where
  /-- The person advertises for or seeks employees, or solicits or communicates with persons to work, by any means (P01). -/
  seeksWorkers : Bool := false
  /-- A strike, lockout or other trade dispute is still in active progress at the shop, plant or establishment where the work would be (P01). -/
  disputeInActiveProgress : Bool := false
  /-- The person inserting the communication is representing another person (P02). -/
  representingAnother : Bool := false
  deriving DecidableEq, Repr

/-- True when the communication must plainly and explicitly say that a strike, lockout or other labor disturbance exists (P01).
Does NOT cover whether a given text actually does so. -/
/- "If any person advertises for, or seeks employees by means of newspapers, posters, letters, or otherwise, or solicits or
   communicates ... with persons to work ... while a strike, lockout, or other trade dispute is still in active progress at
   such shop, plant, or establishment, he shall plainly and explicitly mention ... that a strike, lockout, or other labor
   disturbance exists."
   Plainest reading: the "while ... in active progress" condition applies to the whole sentence, so both facts are needed. -/
def mustMentionDispute (c : Case) : Bool :=
  c.seeksWorkers && c.disputeInActiveProgress

/-- Number of names that must appear in the communication (P02): 0 if it is not a covered communication,
1 (own name) if not representing another, 2 (own name and the person represented) if representing another. -/
/- "The person inserting any such advertisement, solicitation, or communication ... shall insert ... his own name and, if he is
   representing another, the name of the person he is representing."
   "such" read as the communications described in P01 (seeking workers during an active dispute). -/
def namesRequired (c : Case) : Nat :=
  if mustMentionDispute c then (if c.representingAnother then 2 else 1) else 0

#guard mustMentionDispute {} == false
#guard mustMentionDispute { seeksWorkers := true } == false
#guard mustMentionDispute { disputeInActiveProgress := true } == false
#guard mustMentionDispute { seeksWorkers := true, disputeInActiveProgress := true } == true
#guard namesRequired {} == 0
#guard namesRequired { representingAnother := true } == 0
#guard namesRequired { seeksWorkers := true } == 0
#guard namesRequired { seeksWorkers := true, disputeInActiveProgress := true } == 1
#guard namesRequired { seeksWorkers := true, disputeInActiveProgress := true, representingAnother := true } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Seeking workers during active strike (P01): must mention the dispute
#guard (mustMentionDispute { seeksWorkers := true, disputeInActiveProgress := true } == true)

-- Seeking workers, no dispute (P01): no dispute in progress
#guard (mustMentionDispute { seeksWorkers := true } == false)

-- Dispute but not seeking workers (P01): no advertisement or solicitation
#guard (mustMentionDispute { disputeInActiveProgress := true } == false)

-- Neither (P01): nothing covered
#guard (mustMentionDispute {} == false)

-- Representing another during strike (P01 P02): representation does not matter for P01
#guard (mustMentionDispute { seeksWorkers := true, disputeInActiveProgress := true, representingAnother := true } == true)

-- Names: own account during strike (P02): own name only
#guard (namesRequired { seeksWorkers := true, disputeInActiveProgress := true } == 1)

-- Names: representing another during strike (P02): own name and represented person
#guard (namesRequired { seeksWorkers := true, disputeInActiveProgress := true, representingAnother := true } == 2)

-- Names: no dispute, representing (P02): not such an advertisement
#guard (namesRequired { seeksWorkers := true, representingAnother := true } == 0)

-- Names: no dispute, own account (P02): not such an advertisement
#guard (namesRequired { seeksWorkers := true } == 0)

-- Names: dispute but no solicitation (P02): no communication
#guard (namesRequired { disputeInActiveProgress := true, representingAnother := true } == 0)

-- Names: nothing (P02): no communication
#guard (namesRequired {} == 0)

-- Names: dispute, no solicitation, own account (P02): no communication
#guard (namesRequired { disputeInActiveProgress := true } == 0)

end CaliforniaLaw.LAB.S973

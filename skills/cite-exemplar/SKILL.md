---
name: cite-exemplar
description: Judge whether code is good enough by comparing it with a verified piece of real, mature code that solved the same shape of problem, and say what property the better shape has, how it translates here and how far this code is from it. Use when a review or survey makes a claim about design quality or taste, when "is this good enough?" is being answered by assertion, or when someone wants to add to the repository's reference set.
---

# cite-exemplar

"Is this good enough?" cannot be answered in the abstract. It can be answered by
comparison with how practitioners whose standard the repository wants to reach
solved the analogous problem. This skill is the method that keeps the comparison
evidence and not name-dropping. A taste finding in a [review](../review/SKILL.md)
that points at an exemplar uses it; one that cannot is argued on its own terms.

The conventions in [the skills README](../README.md) apply.

## Method

1. **Find the analogous construct.** Not "this author writes well" but the
   specific thing in their code that solves the same shape of problem: a type
   that cannot hold an invalid value, an interface that hides a state machine, a
   resource whose owner is visible at the call site.
2. **Verify it exists before citing it.** Fetch the real source or the real talk
   and read the part you cite, and record the address you checked and the date.
   **Never cite from memory.** An invented "as that library does" launders a
   guess as authority, which is worse than no citation. If you cannot verify it,
   drop the citation and let the finding stand on its reasoning. Assume your
   recall is that unreliable: reference sets written from memory are routinely
   found to contain misattributed talks and wrong dates.
3. **Name the property, not the syntax.** State what the exemplar achieves, such
   as that the caller cannot express an invalid state or that the error path is
   visible where it is called. The property is what transfers.
4. **Translate honestly.** The principle crosses languages and the mechanism
   usually does not. If you cannot say what the property looks like here, the
   exemplar does not apply. Copying the mechanism is worse than not citing.
   Where the language or platform's own idiom fights the exemplar's, the
   idiom wins, and say so.
5. **Compare fairly.** A mature library written for general use is a direction,
   not a standard for a young application with a product to ship. Say plainly
   when the gap is acceptable now.

## Form

```
Finding: <what the code does, with its location>
Exemplar: <what it does there, and the address you verified, with the date>
Property: <what the better shape guarantees>
Translation here: <what that shape would be in this repository>
Gap: <how far, and whether it is worth closing now>
```

## Rules

- **No appeal to authority.** "They would not write this" is not a finding. The
  finding is the property the code lacks and what that costs.
- **Exemplars inform severity; they never create it.** A gap against a mature
  library is minor by default. It rises only if the code also causes a
  concrete harm, argued on its own terms: a leaking interface, a change that
  must be made in many places, or a failure no one can see coming.
- **Keep the reference set honest.** If the repository keeps a set of verified
  exemplars, add an entry only after verifying it, with the address and date,
  and re-verify anything you lean on hard: links rot and repositories move. Keep
  a log of corrections.
- **Good taste is wider than any one set.** Say where the repository's own
  stack has its own idiom that should win.

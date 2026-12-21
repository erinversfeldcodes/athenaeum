# Source skills and roles with no skill of their own here

The source repository has skills and agent roles that this repository does not
carry as a skill of the same name. Each line says which one, and either where its
method went or why it was not ported. A source skill that is ported under its own
name or another is not listed here.

The ported skills are the directories of [skills](README.md).

- **create-issue**: ported as [create-ticket](create-ticket/SKILL.md). Not a gap.
- **staff-campaign** and **staff-execute**: ported as
  [campaign](campaign/SKILL.md) and
  [campaign-execution](campaign-execution/SKILL.md). Not gaps.
- **orchestrator and principal-engineer agents**: the orchestrator is ported as
  [conductor](conductor/SKILL.md); the principal-engineer gate is folded into it
  as the system-level check.

What is not ported, and why:

- **gdpr-review**: ported as a review lens, not a skill. It is
  [packs/privacy](../packs/privacy/review.md), which binds to the repository's own
  privacy document through the manifest. The product and jurisdiction facts stay in
  that document.
- **steward** (the Staff Engineer's stewardship survey, Mode A): no separate skill;
  it is the [staff-survey](staff-survey/SKILL.md) skill. Not duplicated.
- **design** (the Staff Engineer's design lens, Mode B and its persona): no separate
  skill; it is the [review](review/SKILL.md) skill plus the survey skill. Its one
  distinct method, comparing against verified real code, is
  [cite-exemplar](cite-exemplar/SKILL.md).
- **exemplar corpus** (the curated list of practitioners and their code): the list
  is a product-and-stack asset naming particular people and libraries, so it is not
  ported. Its method is [cite-exemplar](cite-exemplar/SKILL.md).
- **partner agent**: it owns one product's partner integration (its API, its key
  scheme, its moderation surface). Every rule in it is a fact about that product, so
  there is no method to port; the general parts (authenticated inbound API,
  validation, events) are covered by the stack lenses and the contract lens.
- **security agent**: it builds one product's authentication, rate limiting and
  scanner configuration. What is general is covered where it is checked: the
  security axis of each stack lens, [privacy](../packs/privacy/review.md) for
  personal data, and the platform lens for secrets and scanners. The build work
  itself is the repository's.
- **testing-coordinator agent**: it runs one product's twelve-layer test plan across
  its environments. The method that is general is
  [test-audit](test-audit/SKILL.md) and the [test-truth](../packs/test-truth/review.md)
  lens; the layer list is a product decision and lives in that repository's documents.
- **ux-reviewer**: it judges whether the rendered experience delivers one product's
  stories and aesthetic. The story trace is step 7 of [review](review/SKILL.md); the
  rendered-experience judgement needs a running application and a design intent that
  only the repository has, so it is not ported as a lens. This is a gap, not a
  decision that none is wanted.
- **researcher agent**: a read-only subagent that gathers a task's context before
  work starts. It has no method beyond reading the repository's documents, which
  every skill here already does through the manifest, so it is not a skill.

## Outside sources: skills not taken

### mattpocock/skills

Ported skills are listed in [the README](README.md). Not taken:

- **grill-me**: a two-line alias that calls grilling. Duplicate of
  [grilling](grilling/SKILL.md).
- **grill-with-docs**: an alias that calls grilling and domain-modeling.
  Duplicate of those two.
- **ask-matt**: a router over the author's own skill set. Personal setup.
- **setup-matt-pocock-skills**: one-time setup of the author's tracker and label
  vocabulary. Personal setup; the manifest does this here.
- **triage**: a state machine over one tracker's labels. Depends on a service
  and on labels this repository's runtime owns.
- **implement** and **implement-spec**: orchestrate subagents and worktrees to
  build a spec. Duplicate of [conductor](conductor/SKILL.md) and
  [campaign-execution](campaign-execution/SKILL.md).
- **pr**: credits Dex Horthy's `show-me`, whose licence was not checked. Not
  ported until it is. Overlaps [finalize-pr](finalize-pr/SKILL.md).
- **wizard**: generates an interactive script for a person at a terminal and
  browser. Needs a person present.
- **teach**, **ea**, **loop-me**: personal assistant and learning setups.
- **claude-handoff**: hands off to one host's background agents. Tool-specific;
  [handoff](handoff/SKILL.md) is the neutral method.
- **perfect-docs**, **setup-ts-deep-modules**, **software-factory**: in-progress
  in the source, and tied to a documentation site, one language's tooling, or
  the design of a factory this repository's runtime already is.
- **writing-beats**, **writing-fragments**, **writing-shape**: the author's
  personal writing process.
- **git-guardrails-claude-code**, **migrate-to-shoehorn**,
  **scaffold-exercises**: one host's hooks, one library, and course
  scaffolding. Frozen in the source.

### ayghri/i-have-adhd

Only the skill text was taken, as [adhd-output](adhd-output/SKILL.md). Not
taken: the always-on session hook, the install guides and host adapters, and the
evaluation harness. They are tools and setup for particular hosts, not skill text.

### DietrichGebert/ponytail

Ported: ponytail, ponytail-audit, ponytail-review and ponytail-debt. Not taken:

- **ponytail-gain**: displays the source's own benchmark figures. Not a method.
- **ponytail-help**: a reference card for the source's own commands.
- **ponytail-task-to-pr**: drives a ticket to a pull request with its own review
  rounds. Duplicate of the repository's runtime executor and
  [finalize-pr](finalize-pr/SKILL.md).
- The status band, hooks and per-host rule copies: tooling for particular hosts.

### JuliusBrussee/caveman (v5.1.0)

Ported: caveman as [terse-voice](terse-voice/SKILL.md), ultracave as
[terse-voice-ultra](terse-voice-ultra/SKILL.md), and six workflow skills. Not
taken:

- **megacave**: the same voice in Classical Chinese. Its own text says the
  saving is small and noisy; a register for one reader's language.
- **caveman-commit** and **caveman-review**: compressed commit messages and
  one-line review findings. Commit messages follow the repository's own
  conventions, and [review](review/SKILL.md) owns the review verdict.
- **caveman-compress**: rewrites memory and steering files in the voice, which
  would change text that lenses and contracts cite.
- **caveman-stats**, **caveman-learn**, **caveman-optimize**, **caveman-manage**,
  **caveman-setup**, **caveman-discover**, **caveman-evidence-review**: depend on
  the source's hosted service, its proxy or one host's usage reports.
- **caveman-help**, **cavecrew** and its agents, **caveman-explore**: reference
  cards and delegation rules for the source's own commands and agents.
- The runtime (proxy, engine, command line, browser tool, hooks): tooling, not
  skill text.

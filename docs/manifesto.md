# The Morphaion manifesto

**Form through time: how people and AI agents turn ideas into change.**

Version 0.1. A living document: it is never finished.

> Everything here can change, except the decision to embrace change.

## Why a manifesto

Organizations change on many fronts at once: their people, their customers and partners, their services and systems, and the rules they work under. Each change touches the others. Without a shared way of working, every team invents its own, and good ideas stall between people instead of becoming real.

This manifesto gives an organization seven principles for turning ideas into change. It is written for people and AI agents working together, and it takes the same view of the world as the Morphaion model: everything is a typed entity, connected to others, changing over time through events produced by actors.

## How to read it

- **Principle 0 never changes.** It says that we embrace change. Everything else in this manifesto, principles 1 to 6 included, can change through a written proposal.
- **Principles 1 to 6 say how we work.** They are defaults, not laws: break one when you have a good reason, and write the reason down.
- **Four areas say where they apply:** people; customers and partners; services and systems; rules and regulation.
- **Three levels say who acts:** the organization, each team, and each person.
- **Time runs through all of it.** Every change is an event, made by a person or an agent, and recorded as a step of the journey. The next section says how we see time.

## Time

- **What has happened has happened.** The record never changes; only our understanding of it grows.
- **The past and present build the future; the future we aim for shapes today.** Causes run forward; purpose runs back.
- **The future can overturn today.** Any assumption may be refuted by what comes; principle 0 is the only one that survives.
- **Every view has an observer.** What is known is always known by someone, at some moment, on some grounds.

## Principle 0: Embrace change

**We embrace change: failures, successes and new findings alike. This is the only principle that cannot be changed.**

Every other part of the manifesto can be replaced when a better idea comes along, so the manifesto has versions, never a final edition. A system that can change every rule needs one fixed point. In the model, the fixed point is that nothing recorded is ever rewritten; even the kernel changes only by opening a new epoch ([model, section 5.1](model.md#51-how-the-model-itself-changes)). In this manifesto, the fixed point is the decision to embrace change.

History records the steps of the journey. It is not a reference point or a forecast: what worked or failed before does not decide what we do today or tomorrow. We learn from each step, then decide from what we know now.

The future can refute the present. Whatever we hold true today, our assumptions, principles 1 to 6, even the foundations of the model, may be shown wrong by what comes, and then we change, completely if we must. What the future cannot change is what has already happened: the past stays recorded, judged by what was known at its time. Principle 0 is the one statement no future can refute, because a refutation is itself a change.

- **Organization:** treats failures and successes the same way, as findings to share and learn from.
- **Team:** reviews what went wrong and what went right with the same openness, and shares new findings quickly.
- **Each person:** acts on what they learn, even when it contradicts what was done before.

**We stop:** treating any document, process or rule as finished, hiding failures, and using "this is how we did it before" as an argument.

## Principles 1 to 6

### 1. Contract first

**We agree on what is delivered, by whom and by when, before work starts.** A contract is any agreement someone depends on: a service level with a customer, a handover between teams, the expectations of a role, an interface between systems, or an organization's reading of a rule.

- **Organization:** clear responsibilities between departments, clear roles, and clear agreements with customers and partners.
- **Team:** agrees on inputs, outputs and "done" with every team it depends on. Technical teams write interfaces as specifications before they build.
- **Each person:** confirms what "done" means and who receives the result before starting a task.

**We stop:** starting work on assumptions and arguing about expectations afterwards.

### 2. Design before implementation

**We think it through and write it down before we act. The depth of the design matches the risk.**

- **Organization:** starts every strategic change (a new service, a new market, a reorganization, a new regulation) with a written proposal that covers the options and the impact on all four areas.
- **Team:** writes a short design for changes that take more than a few days or touch other teams, and opens it for comments for a fixed window.
- **Each person:** sketches the approach before starting, and lets an agent challenge it.

**We stop:** discovering the plan while carrying it out.

### 3. Share your status

**Anyone in the organization can see what is in progress, what is blocked and what comes next, without asking.**

- **Organization:** leaders share priorities, decisions and the reasons behind them on a regular schedule.
- **Team:** writes a short, regular update: done, next, blocked, and any risk to a date.
- **Each person:** raises a blocker within one working day. Red is fine; a surprise is not.

**We stop:** reporting status only when asked, and deciding things in private conversations.

### 4. Agentic by default

**AI agents work alongside people in every part of the organization. People stay accountable for every decision and every result.**

Few people can shape a new thought fully in a meeting or under time pressure. With an agent, each person can develop an idea in their own time, test it, and write it up from their own knowledge, experience, skills and role. Everyone adds value this way, and agents can merge many inputs into one picture faster than a meeting can build one. Meetings stay, but they start from prepared material and end with a decision.

- **Organization:** gives everyone approved agents and tools, sets clear data protection rules for them, and makes working with agents part of every role's development.
- **Team:** prepares input for a new topic with agents before meeting, lets an agent merge the inputs, and uses the meeting to decide. Prompts, skills and agent instructions are shared and improved like any other work.
- **Each person:** reaches for an agent first for drafts, research and analysis, brings their thinking to meetings already written down, and reviews everything before it leaves their hands.

**We stop:** treating AI as a side experiment, passing on output nobody reviewed, and holding meetings where ideas are first formed under time pressure.

### 5. Ready for change

**Change is the normal state, and time is part of every decision. We build people, processes and systems that make the next change cheap.**

- **Organization:** revisits plans regularly, lets anyone challenge a process with a written proposal, and retires what no longer serves on purpose.
- **Team:** builds modular systems and reversible steps, and documents processes well enough for others to take over.
- **Each person:** keeps learning, and shares what they know so no task depends on one person.

**We stop:** defending something because "we have always done it this way".

### 6. Question every assumption

**Every assumption has an expiry date, even the ones that look like mathematics.** Proven theorems stay true. What changes is what we assume is hard, expensive or impossible, and much of our security and planning rests on exactly those assumptions.

Today's public-key encryption relies on math problems that a large quantum computer could solve. NIST published its first post-quantum cryptography standards in 2024, and the EU asks its member states to start moving to post-quantum cryptography by the end of 2026. AI moves assumptions just as fast: work that was expensive or impossible a year ago can be cheap today.

- **Organization:** keeps a register of the key assumptions behind strategy, pricing, security and regulation, each with an owner and a review date.
- **Team:** names the assumptions in every design and says how each one will be tested. Builds so that a core algorithm, model or vendor can be replaced.
- **Each person:** checks whether something that "cannot be done" or "costs too much" is still true.

**We stop:** treating yesterday's limits as laws of nature.

## The principles across the organization

Every principle applies in every area. Read across a row to see one principle everywhere, or down a column to see what one area commits to.

| Principle | People | Customers and partners | Services and systems | Rules and regulation |
| --- | --- | --- | --- | --- |
| 0. Embrace change | Failures and successes shared openly | Feedback, good or bad, acted on quickly | Every release is a step, not a final state | New rules handled as planned changes, not emergencies |
| 1. Contract first | Clear roles, goals and responsibilities | Service levels agreed up front; clear next steps | Interfaces specified before anyone builds | The reading of each rule written down and agreed |
| 2. Design before implementation | Hiring, onboarding and team changes planned in writing | Customer journeys designed before launch | A design before the code | Privacy and compliance impact assessed in every design |
| 3. Share your status | Goals, feedback and team changes visible | Customers always know where they stand | Roadmaps, releases and incidents visible to everyone | Decisions and changes traceable for audits |
| 4. Agentic by default | Everyone equipped to work with agents | Agents help at any hour, with people one step away | Agents in planning, building, testing and operations | Agent use follows data protection rules |
| 5. Ready for change | Continuous learning and roles that can grow | Services adapt as needs change | Modular systems and reversible migrations | Each rule has an owner who raises changes early |
| 6. Question every assumption | Roles and skills revisited as AI changes work | Assumptions about customer behavior tested with data | Cryptography and models kept replaceable, including for post-quantum methods | Rules reread as technology shifts |

## Prepare with agents, meet to decide

Ideas are prepared by individuals with agents and merged before anyone meets, so meetings spend their time on decisions.

```mermaid
flowchart LR
    A["Person + agent<br/>own time, own expertise"] --> M["Agent merges inputs<br/>options, overlaps, conflicts"]
    B["Person + agent<br/>own time, own expertise"] --> M
    C["Person + agent<br/>own time, own expertise"] --> M
    M --> D["Short meeting<br/>decides on prepared input"]
    D --> W["Written decision<br/>owner and date"]
```

- Each person shapes their input with an agent, in their own time and from their own role.
- Inputs are shared before the meeting, and an agent merges them into options, overlaps and conflicts.
- The meeting starts from the merged picture, decides, and ends with a written decision, an owner and a date.
- Anyone who could not attend can still contribute, because input is written, not spoken.

## How an idea becomes change

Every idea takes the same six steps, whether it is a new service, a hiring process, a customer request or a regulatory change. The steps follow the loop of the model: issue, request, events, state, requirements, knowledge.

1. **Propose.** Shape the idea with an agent in your own time, then write a short proposal: the problem, the idea, the expected outcome and its impact on the four areas. Share it openly. In the model, this is an issue and a request.
2. **Agree on the contract.** Settle who delivers what, to whom and by when. In the model, these are the request's requirements.
3. **Design.** Work out the approach at the depth the risk needs, with a fixed window for comments.
4. **Plan in slices.** Split the work into small, releasable steps and decide which parts agents take on.
5. **Deliver and share.** Release step by step. Each step is an event that anyone can see, and together they change the state.
6. **Measure and learn.** Check the expected outcome, write down what was learned, and adjust the next step. In the model, a missed outcome is a new issue, and what was learned becomes knowledge.

## Commitments that hold it together

- **Write decisions down.** If it is not written, it was not decided. A meeting that decides something ends with a note and an owner.
- **Measure outcomes, not output.** Every proposal names how success will be measured, and the owner checks it after the change is live.
- **Small steps, shipped often.** Large changes go live as small slices, each safe to release and to roll back.
- **Whoever builds it, runs it.** The team that builds a service owns it in production, with monitoring, a runbook and a named owner.
- **Secure and compliant by default.** Privacy and security are part of every design. Every use of cryptography is listed and kept replaceable.

## The manifesto and the model

The principles are the working habits of the Morphaion model. Each one has a counterpart in the [model specification](model.md).

| Principle | In the Morphaion model |
| --- | --- |
| 0. Embrace change | Everything changes, the model's own axioms included (section 2, principle 4). Events are never rewritten; policies change by request, the kernel by epochs (section 5.1). |
| 1. Contract first | Every entity has a type, and every connection is a typed, explicit relation. |
| 2. Design before implementation | A request carries its requirements, and the effect of a change can be checked before it is made. |
| 3. Share your status | Every change is an event with one actor and two timestamps, so the state at any moment can be rebuilt. |
| 4. Agentic by default | People and agents are both actors in one model. Knowledge an agent produces stays proposed until an authorized actor approves it (axiom 12). |
| 5. Ready for change | Types are versioned through events, and changing a type is a request with a migration requirement (axiom 6). |
| 6. Question every assumption | A belief records what an actor holds true and on what grounds, and an outcome requirement can test an assumption (axiom 14). |

## A manifesto that is never finished

- Only principle 0 is fixed. Every other part can change.
- Anyone can propose a change by opening an issue in this repository, in the same way as a counter-example to the model.
- Each accepted change gets a new version and a line in the change log. Earlier versions stay readable in the repository's history.
- The history shows how the manifesto got here, not where it must go.

## Change log

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-09 | First version |

## Sources

- [NIST Post-Quantum Cryptography project](https://csrc.nist.gov/projects/post-quantum-cryptography)
- [European Commission: EU reinforces its cybersecurity with post-quantum cryptography](https://digital-strategy.ec.europa.eu/en/news/eu-reinforces-its-cybersecurity-post-quantum-cryptography)

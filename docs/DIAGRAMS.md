# Diagrams

## 1. Pipeline (target design)

```mermaid
flowchart TD
    A[Task from Slack] --> B[Intake: acceptance criteria]
    B --> C[Plan: steps, dependencies, files]
    C --> D{Plan judge}
    D -- "fail, up to 2 revisions" --> C
    D -- "pass, or limit reached" --> E{"Gate 1: you get the plan file<br/>and approve"}
    E -- comment --> C
    E -- cancel --> X[Stop]
    E -- implement --> F["Execute in parallel waves<br/>Gate 2 on risky actions"]
    F --> G[Merge]
    G --> H{Code judge}
    H -- "fail, up to 2 fixes" --> F
    H -- "still failing" --> Y[Stop and ask you]
    H -- pass --> I["Verify and report:<br/>evidence and version"]
    I --> J["Push or PR, only after approval"]
```

Tasks that produce no code skip the code judge.

## 2. Components

Solid boxes exist. Dashed boxes are not built or connected yet.

```mermaid
flowchart LR
    U[You in Slack] <--> G[Hermes gateway]
    subgraph Mac
        G <--> A[Hermes agent]
        A --> M[Claude API]
        A -. later .-> L[Local models]
        A --> S[sdlc-spike approval test]
        A -.-> P[SDLC plugin and guard]
        P -.-> C["State store, plan checker, judge loop"]
        C -.-> F["~/sdlc/runs/task/STATE.md"]
        A -.-> W[Browser]
    end
    classDef planned stroke-dasharray: 5 5
    class L,P,F,W planned
```

## 3. Every step is checkpointed

```mermaid
flowchart LR
    R[Read STATE.md] --> V{Matches reality?}
    V -- no --> H[Stop and ask you]
    V -- yes --> S[Write: started]
    S --> D[Do the step]
    D --> W[Write: result and next action]
    W --> R
```

A step marked started with no result may be half done. It is inspected, never blindly rerun.

## 4. Gate 2: a risky action

```mermaid
sequenceDiagram
    participant A as Agent
    participant H as pre_tool_call hook
    participant S as Slack
    participant Y as You
    A->>H: tool call
    alt tries to change approvals or plugins
        H-->>A: blocked
    else risky
        H->>S: approval request
        S->>Y: approve or deny?
        Y-->>S: answer
        S-->>A: run only if approved
    else ordinary
        H-->>A: run
    end
```

Whether this request reaches Slack from a `delegate_task` sub-agent is still to be tested (M3).

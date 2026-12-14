# Using Hermes

## Start and stop

```bash
hermes gateway      # start
```

**Ctrl+C** in that window stops it. When it is stopped, Slack messages are not handled by your Mac.

## Give it a task

Send a direct message to **Hermes** in Slack. A good task says what you want and how you will know it is done.

```
Create a Python script in ~/sdlc-out/hello that prints today's date.
Done when: running it prints the date as YYYY-MM-DD.
```

## Plan, approve, evidence

These steps apply after you [turn on the working rules](GETTING_STARTED.md#5-turn-on-the-working-rules).

| Step | Hermes | You |
|---|---|---|
| 0 | If the task is vague, sends numbered questions and waits | Reply like `Q1: 1, Q2: 2` |
| 1 | Writes the plan, has a sub-agent judge it (up to 2 revisions), sends `plan-v1.md` | Read it |
| 2 | Waits | Reply `implement`, or write comments |
| 3 | Does the work, in parallel where safe. If the plan changes, sends `plan-v2.md` and waits again | Reply again |
| 4 | If code changed, has a second sub-agent judge it | Nothing |
| 5 | Sends `evidence.md` with the version, and screenshots for web results | Check each criterion |

### Building an app (build track)

When the task builds a new app or changes one in `~/Dev/dispatch-builds`, Hermes also loads the `dispatch-build-pipeline` skill. The steps above stay the same, with these additions:

- The plan is `specs/<task-name>/01-refinement-vN.md`, with acceptance criteria as Given/When/Then and a test plan.
- After you reply `implement`: scaffold and simulator check, a test agent writes the tests and locks them with checksums, a code agent writes the code without touching them, Hermes re-runs everything itself, then checks the app by hand on iOS and Android with screenshots.
- Every step is logged in `specs/<task-name>/log.md` and synced to the private `dispatch-builds` repo.

To be sure it picks the build track, say so: `Use the build pipeline to build ...`.

On the general track, files are saved on your Mac in `~/sdlc-out/<task-name>/`; on the build track, in `~/Dev/dispatch-builds/specs/<task-name>/`. Both have a `STATE.md`. After a lost session, ask: `Continue the task <task-name>. Read its STATE.md first.`

Questions and read-only lookups need no plan.

**These rules are instructions to the model. Nothing enforces them yet**, so check that no change was made before you replied `implement`.

## Commands

| Command | Does |
|---|---|
| `/new` | Start a fresh session |
| `/stop` | Interrupt the current work |
| `/approve` | Allow a pending dangerous command |
| `/deny` | Refuse it |
| `/hermes sethome` | Use this chat for scheduled results |

If `/approve` is requested, read the exact command first.

## The browser

Hermes uses its own Chromium, not your Chrome. By default there is no window. To watch it:

```bash
hermes config set browser.headed true     # false to hide it again
```

Restart the gateway. By default the browser starts signed in to nothing, and closes after a short idle time.

Avoid `/browser connect`: it attaches Hermes to your own browser, where you are signed in.

## Good first tasks

- `Go to https://example.com and tell me the page title.`
- `List the five largest files in ~/sdlc-out. Do not change anything.`
- The date script above.

Do not yet give it anything involving money, accounts, personal data, or deleting files.

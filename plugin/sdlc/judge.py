"""Judge verdicts and the review loop: up to 2 revisions, so at most 3 reviews."""
import json

MAX_REVISIONS = 2
MAX_REVIEWS = MAX_REVISIONS + 1


def parse_verdict(text, criteria_ids):
    """Return (passed, comments). Anything missing or unreadable is a fail."""
    try:
        data = json.loads(text)
        results = {item["id"]: item for item in data["criteria"]}
        verdict = data["verdict"]
    except (TypeError, ValueError, KeyError):
        return False, ["the judge verdict could not be read"]
    comments = []
    for criterion in criteria_ids:
        item = results.get(criterion)
        if item is None:
            comments.append(f"{criterion}: not reviewed")
        elif item.get("result") != "pass":
            comments.append(f"{criterion}: {item.get('comment') or 'failed'}")
    if not criteria_ids:
        comments.append("there are no criteria to review")
    if verdict != "pass" and not comments:
        comments.append("the judge said fail without naming a criterion")
    return not comments, comments


def review_loop(state, kind, criteria_ids, ask_judge, revise):
    """Run reviews and revisions for kind "plan" or "code". Safe to call again after a crash.

    Returns (passed, open_comments). The count lives in STATE.md, not in a prompt.
    """
    while True:
        data = state.load()
        reviews = data["reviews"].get(kind, [])
        last = reviews[-1] if reviews else {}
        if last.get("passed"):
            return True, []
        if data["revising"].get(kind):
            return False, ["a revision was interrupted; inspect it before continuing"] + last.get("comments", [])
        if len(reviews) >= MAX_REVIEWS:
            return False, last.get("comments", ["no verdict was recorded"])

        # Count the review before asking, so a crash can never give an extra attempt.
        with state.update() as data:
            data["reviews"].setdefault(kind, []).append({"passed": False})
        try:
            passed, comments = parse_verdict(ask_judge(), criteria_ids)
        except Exception as error:  # a broken judge counts as a fail
            passed, comments = False, [f"the judge failed to run: {type(error).__name__}"]
        with state.update() as data:
            data["reviews"][kind][-1] = {"passed": passed, "comments": comments}
            used = len(data["reviews"][kind])

        if passed:
            return True, []
        if used >= MAX_REVIEWS:
            return False, comments
        with state.update() as data:
            data["revising"][kind] = True
        revise(comments)
        with state.update() as data:
            data["revising"][kind] = False

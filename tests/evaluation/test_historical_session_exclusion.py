from evaluation.coarse_historical_replay import audit_session, build_audit


def test_incomplete_and_invalid_historical_sessions_are_not_accepted(tmp_path):
    session = tmp_path / "session_incomplete"
    session.mkdir()
    (session / "INVALID_INCOMPLETE_SESSION.txt").write_text(
        "fixture marker", encoding="utf-8")
    incomplete = audit_session(session, "frames.csv")
    assert not incomplete["usable"]
    assert "INVALID_INCOMPLETE_SESSION.txt" in incomplete["markers"]

    # The repository intentionally excludes personal historical reports. The
    # default audit must therefore remain conservative instead of accepting
    # missing sessions as replay-ready.
    audit = build_audit()
    assert not audit["exact_replay_possible"]

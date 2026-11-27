"""APP-NOTES-01: Steam on a system older than the X fix gets a warning and the offer to update first."""
import argparse
import json

import alp


def _args():
    return argparse.Namespace(dry_run=False, yes=False)


def test_old_system_offers_update_and_can_stop(tmp_path, monkeypatch, capsys):
    state = tmp_path / "state.json"
    state.write_text(json.dumps({"sequence": 5}))
    monkeypatch.setattr(alp, "_UPDATE_STATE", state)
    runs = []
    monkeypatch.setattr(alp.subprocess, "run", lambda cmd, **k: runs.append(cmd) or argparse.Namespace(returncode=1))
    monkeypatch.setattr(alp, "_confirm", lambda q, y: q.startswith("Önce"))
    assert alp._app_note("com.valvesoftware.Steam", "Steam", _args()) is False
    assert "UYARI" in capsys.readouterr().out
    assert runs and runs[0][-2:] == ["alpbahos-update", "--yes"]


def test_updated_system_continues_without_question(tmp_path, monkeypatch):
    state = tmp_path / "state.json"
    state.write_text(json.dumps({"sequence": 8}))
    monkeypatch.setattr(alp, "_UPDATE_STATE", state)
    monkeypatch.setattr(alp, "_xhost_grant", lambda: None)
    monkeypatch.setattr(alp, "_confirm", lambda q, y: (_ for _ in ()).throw(AssertionError(q)))
    assert alp._app_note("com.valvesoftware.Steam", "Steam", _args()) is True
    assert alp._app_note("org.gimp.GIMP", "GIMP", _args()) is True

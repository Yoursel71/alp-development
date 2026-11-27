"""ALP-UPGRADE-ALL-01 and ALP-SEARCH-01."""
import argparse
import json

import alp


def _ns(**kw):
    base = {"dry_run": True, "yes": True, "name": None, "json": False, "no_flathub": False}
    base.update(kw)
    return argparse.Namespace(**base)


def test_plain_upgrade_runs_all_four_steps_in_order(monkeypatch, capsys, tmp_path):
    seen = []
    monkeypatch.setattr(alp, "_upgrade_system", lambda a: seen.append("system") or "güncel")
    monkeypatch.setattr(alp, "_upgrade_alp_packages", lambda *a, **k: seen.append("alp") or 0)
    monkeypatch.setattr(alp, "_upgrade_flatpak", lambda a, p: seen.append("flatpak") or "kuruldu")
    monkeypatch.setattr(alp, "_upgrade_kutu", lambda a: seen.append("kutu") or "atlandı")
    assert alp.cmd_upgrade(_ns(), None, {"entries": {}}, tmp_path) == 0
    assert seen == ["system", "alp", "flatpak", "kutu"]
    out = capsys.readouterr().out
    assert "[1/4] Sistem güncellemesi" in out and "Özet:" in out


def test_a_failed_step_does_not_stop_the_others_but_sets_the_exit_code(monkeypatch, tmp_path):
    seen = []
    monkeypatch.setattr(alp, "_upgrade_system", lambda a: seen.append("system") or "hata")
    monkeypatch.setattr(alp, "_upgrade_alp_packages", lambda *a, **k: seen.append("alp") or 0)
    monkeypatch.setattr(alp, "_upgrade_flatpak", lambda a, p: seen.append("flatpak") or "güncel")
    monkeypatch.setattr(alp, "_upgrade_kutu", lambda a: seen.append("kutu") or "güncel")
    assert alp.cmd_upgrade(_ns(), None, {"entries": {}}, tmp_path) == 1
    assert seen == ["system", "alp", "flatpak", "kutu"]


def test_store_and_named_upgrades_keep_the_packages_only_path(monkeypatch, tmp_path):
    monkeypatch.setattr(alp, "_upgrade_everything", lambda *a: (_ for _ in ()).throw(AssertionError("everything")))
    monkeypatch.setattr(alp, "_upgrade_alp_packages", lambda *a, **k: 7)
    for kw in ({"json": True}, {"no_flathub": True}, {"name": "figlet"}, {"yalniz_paketler": True}):
        assert alp.cmd_upgrade(_ns(**kw), None, {"entries": {}}, tmp_path) == 7


def test_real_upgrade_without_root_says_sudo(monkeypatch, tmp_path):
    monkeypatch.setattr(alp, "_is_root", lambda: False)
    try:
        alp.cmd_upgrade(_ns(dry_run=False), None, {"entries": {}}, tmp_path)
    except alp.AlpError as exc:
        assert "sudo alp upgrade" in str(exc)
    else:
        raise AssertionError("no error")


def test_flathub_answers_are_cached_per_term(monkeypatch, tmp_path):
    monkeypatch.setenv("XDG_CACHE_HOME", str(tmp_path))
    monkeypatch.setattr(alp.shutil, "which", lambda name, **k: "/usr/bin/" + name)
    calls = []

    def fake_run(cmd, **kw):
        calls.append(cmd)
        return argparse.Namespace(returncode=0, stdout="com.valvesoftware.Steam\tSteam\tflathub\n")
    monkeypatch.setattr(alp.subprocess, "run", fake_run)
    first = alp.flathub_candidates("steam")
    second = alp.flathub_candidates("Steam")
    assert first == second and len(calls) == 1
    data = json.loads((tmp_path / "alp" / "flathub-search.json").read_text())
    assert "flathub:steam" in data


def test_search_without_hits_suggests_a_close_name(monkeypatch, capsys):
    monkeypatch.setattr(alp, "flathub_candidates", lambda t: [])
    monkeypatch.setattr(alp, "kutu_search", lambda t: [])
    monkeypatch.setattr(alp, "_kutu_usable", lambda: False)
    index = {"entries": {"nvidia": {"method": "recipe", "description": "sürücü"}}}
    assert alp.cmd_search(index, "nvdia", everywhere=True) == 1
    out = capsys.readouterr().out
    assert "Eşleşme yok" in out and "Bunu mu demek istediniz: nvidia" in out


def test_search_lists_flathub_hits_and_marks_installed(monkeypatch, capsys):
    monkeypatch.setattr(alp, "flathub_candidates", lambda t: [("com.valvesoftware.Steam", "Steam"), ("x.y.Z", "Z")])
    monkeypatch.setattr(alp, "kutu_search", lambda t: [])
    assert alp.cmd_search({"entries": {}}, "steam", everywhere=True,
                          installed={"com.valvesoftware.Steam": {}}) == 0
    out = capsys.readouterr().out
    assert "com.valvesoftware.Steam  [kurulu]" in out and "x.y.Z" not in out


def test_turkish_and_apt_words_map_to_commands():
    assert alp._expand_alias(["kur", "steam"]) == ["install", "steam"]
    assert alp._expand_alias(["--dry-run", "güncelle"]) == ["--dry-run", "upgrade"]
    assert alp._expand_alias(["show", "htop"]) == ["info", "htop"]
    assert alp._expand_alias(["install", "kur"]) == ["install", "kur"]  # a package named like a word stays
    assert alp._expand_alias(["--root", "kur", "list"]) == ["--root", "kur", "list"]


def test_flathub_search_list_needs_a_word_start():
    assert alp._flathub_word_match("htop", "org.dupot.beatmatchtopass", "Beat And Match To Pass") is False
    assert alp._flathub_word_match("steam", "com.valvesoftware.Steam", "Steam") is True
    assert alp._flathub_word_match("rom", "com.steamgriddb.steam-rom-manager", "Steam ROM Manager") is True

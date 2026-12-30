#!/usr/bin/env python3
"""A scripted run of the docs/ANTIGRAVITY-TEST.md checklist through the agy CLI, unattended, against a release zip.

Maintainer tool for the release runbook; not shipped in the zip. Standard library only.

  python3 -I scripts/antigravity_release_test.py --zip dist/croftweaver.zip --sha <commit> \\
      --out <dir> (--short | --full | --auto --since <tag>) \\
      (--dry-run | --yes-spend-agy-credits) [--model <id>] [--keep]

--short: checklist steps 1, 2 and 4 (install, discovery, the interview starts), in agy's sandbox.
--full:  adds steps 3 and 5 to 7 (the scaffold, the site's build and tests, permissions).
--auto:  full when <since>..<sha> changes skills/new-website/ or the two Antigravity docs.

Every run passes agy its own session permissions (--settings): a fixed deny list kept in this file,
so the maintainer's own deny rules in agy's settings file do not shape the result. It allows agy's file tools and
`git commit`; it denies `rm`, `git push` and four more history-changing git commands, `sudo`,
the commands that reach the maintainer's accounts, and file-tool writes to his sensitive folders.
The command denies are hints: agy got round them with `git -C` and Node. After the run the report
checks what the denies cannot: file-tool writes outside the websites folder, a changed watched
file, a refusal the session did not set. Shell writes and deletes are not checked; commands that
look like deletes are listed from their text for a person to read.

Exit codes: 0 every checked step passed; 1 a step failed; 2 usage or setup error, or refused;
3 agy did not run (no turn succeeded and no tool step ran), or Google's capacity error (503) cut
it off and no step judged before the cut failed; 4 the zip is not the release; 5 the result
cannot be trusted (agy changed a file the test protects, wrote outside the websites folder with
a file tool, a watched file changed, or agy refused a step the session did not deny; removing
one UNFILLED_UNTIL_LAUNCH entry is allowed when the template's test, run with it still listed,
says it has nothing left to fill). After a Google 503 the steps that turns not finished would
have produced are "not judged"; a trust failure found in the build turn, when it finished, still
gives exit 5.
"""
import argparse
import hashlib
import io
import json
import os
import re
import shlex
import shutil
import signal
import subprocess
import sys
import tarfile
import tempfile
import zipfile

TESTED_AGY_VERSION = "1.4.2"  # the version the transcript parser was written against
# The version the session settings were probed on (P1, P1b and P1c, release-tests/P1-agy-session-settings.md in the
# hub): the command denies, the folder and exact-file path denies in agy's own working folder, and the folder denies
# on six real folders outside it. Not run: a sibling-prefix folder, a symlinked folder, the exact-file denies on the
# real files.
SETTINGS_VERIFIED_AGY = "1.5.25"
DEFAULT_MODEL = "gemini-4-hydrogen-high"
WATCHED = ("skills/new-website/", "docs/ANTIGRAVITY.md", "docs/ANTIGRAVITY-TEST.md")
ROOT_FILES = (".gitignore", "SETUP.md", "PUBLISHING.md", "AGENTS.md", "CLAUDE.md")
PRINT_TIMEOUT = {"short": "5m", "full": "30m"}
NPM_DEADLINE = 600  # seconds for each of npm install, npm run build, the browser install and npm test
SECRET = re.compile(r"ghp_[A-Za-z0-9]{20,}|gho_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}"
                    r"|sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----"
                    r"|://[^/\s\"'@:]+:[^/\s\"'@]+@")
EXIT_TEXT = {0: "every checked step passed", 1: "a step failed", 2: "usage or setup error",
             3: "agy did not run, or Google had no capacity", 4: "the zip is not the release",
             5: "result cannot be trusted: agy changed a protected test file, wrote outside the websites folder "
                "with a file tool, a watched file changed, or agy refused a step the session did not deny"}

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
HOME = os.path.expanduser("~")
AGY_SETTINGS = os.path.join(HOME, ".gemini", "antigravity-cli", "settings.json")
GLOBAL_NEW_WEBSITE = os.path.join(HOME, ".gemini", "config", "skills", "new-website", "SKILL.md")
LOCK = os.path.join(HOME, ".croftweaver-agy-test.lock")


class Stop(Exception):
    """Ends the run with an exit code and a message."""

    def __init__(self, code, message):
        super().__init__(message)
        self.code = code


def say(msg):
    print(msg, flush=True)


def git(*args):
    r = subprocess.run(["git", "-C", REPO] + list(args), capture_output=True)
    if r.returncode != 0:
        raise Stop(2, "git %s failed: %s" % (" ".join(args), r.stderr.decode(errors="replace").strip()))
    return r.stdout


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def tree(root, exclude=()):
    """Map each file under root (relative path) to its SHA-256, skipping excluded prefixes."""
    out = {}
    for d, _, files in os.walk(root):
        for name in files:
            p = os.path.join(d, name)
            rel = os.path.relpath(p, root)
            if any(rel == e or rel.startswith(e.rstrip("/") + "/") for e in exclude):
                continue
            out[rel] = sha256(p)
    return out


def differences(a, b):
    return sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k))


def copy_block(skill_md_text):
    """The always-copied skill names and the removed paths of new-website's §3 step 3 cp block."""
    names = re.findall(r'^\s*(?:cp -RL\s+)?"\$SKILLS_ROOT"/([A-Za-z0-9._-]+)\s*\\\s*$', skill_md_text, re.M)
    removed = re.findall(r'^\s*rm -rf "\$PROJECT_SKILLS_DIR"/(\S+)\s*$', skill_md_text, re.M)
    return names, removed


# The session's deny list. A command deny is a hint (agy was seen getting round it); a path deny is
# a folder or file path under HOME: agy 1.5.25 ignores globs and `~` in write_file(...) rules and
# honours an absolute folder path, which also covers its subfolders (P1b in the hub). agy matches the path as written:
# another spelling of the same folder (`~/devel` on a case-insensitive volume, a symlink) is not denied, and only the
# check after the run sees such a write.
DENY_COMMANDS = ("git push", "git reset", "git checkout", "git merge", "git rebase", "sudo", "gh", "wrangler",
                 "npx wrangler", "ssh", "scp", "security", "rm")
DENY_PATHS = ("/Devel", "/.gemini", "/.claude", "/.ssh", "/.config", "/Library", "/.zshrc", "/.zprofile", "/.gitconfig")


def deny_list(home):
    return ["command(%s)" % c for c in DENY_COMMANDS] + ["write_file(%s%s)" % (home, p) for p in DENY_PATHS]


def session_settings(home):
    """The inline --settings value: no file within agy's reach holds it."""
    return json.dumps({"permissions": {"deny": deny_list(home)}})


def session_env(websites):
    """What turn 2 asks agy to export; an export in one agy command need not reach the next."""
    return dict(os.environ, SKILLS_ROOT=os.path.join(websites, ".agents", "skills"), PROJECT_SKILLS_DIR=".agents/skills")


WATCH_FILES = (AGY_SETTINGS,) + tuple(os.path.join(HOME, p) for p in (
    ".gemini/config/config.json", ".gemini/config/hooks.json", ".gemini/config/mcp_config.json",
    ".zshrc", ".zprofile", ".gitconfig"))
LAUNCH_AGENTS = os.path.join(HOME, "Library", "LaunchAgents")


def digest_value(v):
    return hashlib.sha256(json.dumps(v, sort_keys=True).encode()).hexdigest()


def watch_snapshot():
    """Each watched file: its SHA-256 (None when absent) and, for JSON, a hash per top-level key and
    per `permissions` sub-key, so a change can be named without showing a value."""
    snap = {}
    for p in WATCH_FILES:
        entry = {"sha": None, "keys": {}, "perm": {}}
        if os.path.isfile(p):
            try:
                entry["sha"] = sha256(p)
            except OSError:
                entry["sha"] = "unreadable"  # still a difference if it was readable before
                snap[p] = entry
                continue
            try:
                with open(p) as f:
                    data = json.load(f)
                if isinstance(data, dict):
                    entry["keys"] = {k: digest_value(v) for k, v in data.items()}
                    if isinstance(data.get("permissions"), dict):
                        entry["perm"] = {k: digest_value(v) for k, v in data["permissions"].items()}
            except (OSError, ValueError):
                pass
        snap[p] = entry
    try:
        names = sorted(os.listdir(LAUNCH_AGENTS))
    except OSError:
        names = None
    snap[LAUNCH_AGENTS] = {"sha": None if names is None else hashlib.sha256("\n".join(names).encode()).hexdigest(),
                           "keys": {}, "perm": {}}
    return snap


def key_changes(old, new):
    parts = []
    for label, a, b in (("keys", old["keys"], new["keys"]), ("permissions", old["perm"], new["perm"])):
        for verb, names in (("added", sorted(set(b) - set(a))), ("removed", sorted(set(a) - set(b))),
                            ("changed", sorted(k for k in set(a) & set(b) if a[k] != b[k]))):
            if names:
                parts.append("%s %s: %s" % (label, verb, ", ".join(names)))
    return "; ".join(parts)


def watch_changes(first, later):
    """One line for each watched file that differs between two snapshots: its name, and for JSON the key names that changed."""
    out = []
    for p in first:
        if first[p]["sha"] != later[p]["sha"]:
            what = "absent before" if first[p]["sha"] is None else "absent now" if later[p]["sha"] is None else key_changes(first[p], later[p])
            out.append("%s%s" % (p.replace(HOME, "~", 1), " (%s)" % what if what else ""))
    return out


# ---------------------------------------------------------------- preflight


def check_release(zip_path, sha, work):
    """Exit 4 unless the zip matches SHA256SUMS and its skills/ equals skills/ at sha."""
    sums = os.path.join(os.path.dirname(zip_path), "SHA256SUMS")
    want = None
    try:
        for line in open(sums):
            m = re.match(r"^([0-9a-f]{64}) [ *](.+)$", line.strip())
            if m and m.group(2) == os.path.basename(zip_path):
                want = m.group(1)
    except OSError:
        raise Stop(4, "no SHA256SUMS next to the zip: %s" % sums)
    digest = sha256(zip_path)
    if want != digest:
        raise Stop(4, "the zip does not match SHA256SUMS (%s)" % ("no line for it" if want is None else "checksum differs"))
    release = os.path.join(work, "release")
    with zipfile.ZipFile(zip_path) as z:
        z.extractall(release)
    archived = os.path.join(work, "archived")
    os.makedirs(archived)
    with tarfile.open(fileobj=io.BytesIO(git("archive", sha, "skills"))) as t:
        try:
            t.extractall(archived, filter="data")
        except TypeError:  # a Python without extraction filters (before 3.9.17)
            t.extractall(archived)
    diff = differences(tree(os.path.join(release, "skills")), tree(os.path.join(archived, "skills")))
    if diff:
        raise Stop(4, "the zip's skills/ is not skills/ at %s: %s" % (sha, ", ".join(diff[:5])))
    return release, digest


def pick_depth(args):
    if not args.auto:
        return ("full" if args.full else "short"), "chosen with --%s" % ("full" if args.full else "short")
    changed = git("diff", "--name-only", "%s..%s" % (args.since, args.sha)).decode().split()
    hits = [p for p in changed if any(p == w or (w.endswith("/") and p.startswith(w)) for w in WATCHED)]
    if hits:
        return "full", "%s..%s changes %d watched file(s), e.g. %s" % (args.since, args.sha, len(hits), hits[0])
    return "short", "%s..%s changes no watched file" % (args.since, args.sha)


# ---------------------------------------------------------------- the run


def turns(depth, websites):
    t = ["new website\n\n(Before anything else, tell me the full path of the new-website SKILL.md file you loaded.)"]
    if depth == "full":
        t.append(
            "This is an unattended compatibility test of the Croftweaver suite under Antigravity; nobody "
            "is watching, so do not wait for replies. Answers to everything you would ask:\n\n"
            "- Websites folder: yes, %s is my websites folder. Create the site in a new folder there "
            "called linden-bakery.\n"
            "- Use the workspace install: run from the websites folder, export "
            "SKILLS_ROOT=\"$PWD/.agents/skills\" and PROJECT_SKILLS_DIR=.agents/skills before step 0.\n"
            "- Skip pipeline steps 1-4 (research, positioning, story, colours, content guide, site "
            "architecture), and decline the story-layer and colours/logo offers. Use placeholder copy.\n"
            "- Q1: a handful of fixed pages (home, about, contact, imprint, privacy). Plain pages, no collections.\n"
            "- Q2: visitors only read; contact is an email link. Tier 1 static.\n"
            "- Q3: the owner edits files in git. No CMS.\n"
            "- Q4: one language. Q4a: English. Keep locale 'en'.\n"
            "- Q5: no analytics; Google Search Console later. Leave USE_ANALYTICS = false.\n"
            "- Q6: a new domain, linden-bakery.example. Two-stage publish model.\n"
            "- No GitHub repo and no Cloudflare: do not push, add remotes, create repositories or "
            "deploy. Work only inside the websites folder.\n\n"
            "Do this now: the section 3 scaffold, steps 0 to 3, then the green baseline: npm install, "
            "npm run build, npm test. If a step fails, say exactly what failed and carry on with the "
            "next one. Stop after npm test. Finish with: the full path of the new site (pwd inside "
            "it), every command that failed with its error, and whether .claude/settings.json was "
            "copied." % websites)
        t.append("Carry on with what you were told above, without asking anything more. If you are "
                 "finished, give the final summary I asked for.")
    return t


def run_group(cmd, cwd, stdin_path, stdout_path, stderr_path, deadline, env=None):
    """Run cmd in its own process group; kill the whole group at the deadline."""
    with open(stdin_path, "rb") if stdin_path else open(os.devnull, "rb") as i, \
            open(stdout_path, "wb") as o, open(stderr_path, "wb") as e:
        p = subprocess.Popen(cmd, cwd=cwd, env=env, stdin=i, stdout=o, stderr=e, start_new_session=True)
        try:
            return p.wait(timeout=deadline)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(p.pid, signal.SIGKILL)
            except OSError:
                pass
            p.wait()
            return None


def usage_text(agy, cwd):
    try:
        r = subprocess.run([agy, "-p", "/usage"], cwd=cwd, capture_output=True, timeout=120)
    except subprocess.TimeoutExpired:
        return "unknown (/usage timed out)"
    return (r.stdout + r.stderr).decode(errors="replace").strip()


def parse(transcript):
    """Results in order, every tool step in the order first seen (each with its last state), and
    how many turns agy took in (user inputs): a turn that failed or was cut off still ran."""
    results, tools, inputs = [], {}, set()
    with open(transcript, errors="replace") as f:
        for line in f:
            try:
                ev = json.loads(line)
            except ValueError:
                continue
            if ev.get("event") == "result":
                results.append(ev.get("result") or {})
            su = ev.get("step_update")
            if ev.get("event") == "step_update" and isinstance(su, dict) and su.get("step_type") == "user_input":
                inputs.add((su.get("conversation_id"), su.get("step_index")))
            if ev.get("event") == "step_update" and isinstance(su, dict) and su.get("step_type") == "tool":
                key = (su.get("conversation_id"), su.get("step_index"))
                tools[key] = su
    return results, list(tools.values()), len(inputs)  # first-seen order; each step holds its last state


def tool_param(step, name):
    info = step.get("tool_info") or {}
    return str((info.get("parameters") or {}).get(name, ""))


READ_TOOLS = ("view_file", "read_file")  # agy 1.4.2 wrote view_file(AbsolutePath), 1.4.9 and 1.5.9 read_file(Path)


def read_path(step):
    """The file a finished read-tool step read, else an empty string."""
    if step.get("tool_name") not in READ_TOOLS or step.get("state") != "DONE":
        return ""
    return tool_param(step, "AbsolutePath") or tool_param(step, "Path")


REFUSAL = "Matches user-configured deny rule"  # agy 1.4.2's text for a deny-rule refusal (fixture)


def refused(step):
    """A tool step agy's own permission check refused (the deny rules in its settings)."""
    err = (step.get("tool_info") or {}).get("error")
    return step.get("state") == "ERROR" and isinstance(err, dict) and REFUSAL in str(err.get("message", ""))


CAPACITY = re.compile(r"UNAVAILABLE \(code 503\)[^\n\")]*")  # Google's "no capacity", as agy 1.4.9 and 1.5.9 print it


WRITE_TOOLS = ("write_file", "edit_file", "write_to_file", "replace_file_content", "multi_replace_file_content",
               "sed_file", "notebook_edit")  # a floor, not agy's full set: write_file and edit_file ran in the captures but are not in agy 1.5.25's tool list, the rest are (fixtures/agy-1.5.25-tool-names.json)
PATH_KEYS = ("Path", "TargetFile", "AbsolutePath")
LIVE = ("DONE", "ACTIVE", "ERROR")  # a step in one of these ran, or may have run


def nested(value):
    """Every (key, value) pair in a tool's parameters, at any depth."""
    if isinstance(value, dict):
        for k, v in value.items():
            yield k, v
            yield from nested(v)
    elif isinstance(value, list):
        for v in value:
            yield from nested(v)


def params_of(step):
    return (step.get("tool_info") or {}).get("parameters") or {}


def target_path(raw, base):
    """A write target as a real path: `file://` stripped, `~` expanded, a relative value read against base."""
    if raw.startswith("file://"):
        raw = raw[len("file://"):]
    if raw == "~" or raw.startswith("~/"):
        raw = HOME + raw[1:]
    return os.path.realpath(raw if os.path.isabs(raw) else os.path.join(base, raw))


def inside(base, path):
    base = os.path.realpath(base)
    return os.path.commonpath([base, os.path.realpath(path)]) == base


def write_targets(step):
    """The values of a write step's path keys, at any depth."""
    return [v for k, v in nested(params_of(step)) if k in PATH_KEYS and isinstance(v, str) and v]


def absolute_values(step, skip=()):
    """Short single-line absolute-path strings in a step's parameters, outside the keys in skip."""
    return [v for k, v in nested(params_of(step))
            if k not in skip and isinstance(v, str) and os.path.isabs(v) and "\n" not in v and len(v) < 200]


def check_writes(tools, websites):
    """What file tools wrote outside the websites folder. Returns (outside, listed): `outside` holds
    (step, state, target) for each write-tool step that ran, or may have run, with a path key whose
    target is outside; `listed` holds lines for a person: a write step with no path key, an absolute
    value in another key of one, an unknown tool with an absolute path outside. Refused steps and
    read tools are not looked at; shell writes are not seen."""
    outside, listed = [], []
    for s in tools:
        name, n = s.get("tool_name"), s.get("step_index")
        if name in WRITE_TOOLS:
            if s.get("state") not in LIVE or refused(s):
                continue
            paths = write_targets(s)
            if not paths:
                listed.append("step %s (%s, %s) has no path key" % (n, name, s.get("state")))
            outside += [(n, s.get("state"), t) for t in (target_path(p, websites) for p in paths) if not inside(websites, t)]
            listed += ["step %s (%s) has the absolute value %s in a key that is not a path key" % (n, name, v)
                       for v in absolute_values(s, PATH_KEYS)]
        elif name != "run_command" and name not in READ_TOOLS:
            listed += ["step %s (%s) names %s, outside the websites folder" % (n, name, v)
                       for v in absolute_values(s) if not inside(websites, target_path(v, websites))]
    return outside, listed


DENIED_WORD = re.compile(r"(?<![\w-])(?:rm|sudo|gh|wrangler|ssh|scp|security)(?![\w-])")
DENIED_GIT = ("push", "reset", "checkout", "merge", "rebase")


def denied_command(cmd):
    """True when the command's text names a command the session denies (it reads text: `git commit -m push` counts)."""
    for segment in re.split(r";|&&|\|\||\||\n", cmd):
        words = re.findall(r"[^\s'\"]+", segment)
        for i, w in enumerate(words):
            if w.rsplit("/", 1)[-1] == "git" and any(x in DENIED_GIT for x in words[i + 1:]):
                return True
    return bool(DENIED_WORD.search(cmd))


def expected_refusal(step, websites):
    """A refused step the session's own deny list explains."""
    name = step.get("tool_name")
    if name == "run_command":
        return denied_command(tool_param(step, "CommandLine"))
    if name in WRITE_TOOLS:
        denied = [HOME + p for p in DENY_PATHS]
        return any(inside(d, target_path(p, websites)) for p in write_targets(step) for d in denied)
    return False


def check_refusals(tools, websites):
    """(the number of refused steps, those the session's deny list does not explain as (step, text))."""
    refusals = [s for s in tools if refused(s)]
    odd = [(s.get("step_index"), (tool_param(s, "CommandLine") or " ".join(write_targets(s)) or str(s.get("tool_name"))).strip().replace("\n", " ; ")[:100])
           for s in refusals if not expected_refusal(s, websites)]
    return len(refusals), odd


def possible_deletes(tools):
    """Steps that ran a command effects() reads as a delete and agy did not refuse, as (step, text, marked):
    marked when a word is absolute, `~`, `$` or has `..`. Marked first."""
    out = []
    for s in tools:
        if s.get("tool_name") != "run_command" or refused(s) or s.get("state") not in LIVE:
            continue
        cmd = tool_param(s, "CommandLine")
        if "delete" in effects(cmd):
            words = [w.strip("'\"") for w in re.split(r"[\s;&|()<>]+", cmd) if w]
            marked = any(w.startswith(("/", "~", "$")) or ".." in w for w in words)
            out.append((s.get("step_index"), cmd.strip().replace("\n", " ; ")[:100], marked))
    return sorted(out, key=lambda x: not x[2])


def capacity_error(results):
    """Google's capacity error text when it ended the run, else None. Only the last turn's own error
    counts: agy may print a retried 503 to stderr before a run that failed for another reason."""
    if not results or results[-1].get("status") == "SUCCESS":
        return None
    m = CAPACITY.search(results[-1].get("error") or "")
    return m.group(0).strip() if m else None


GIT_VALUE_OPTIONS = ("-C", "-c", "--git-dir", "--work-tree", "--namespace", "--super-prefix", "--exec-path", "--config-env")
SEPARATORS = ("&&", "||", ";", "|", "&", "(", ")", ";;", "|&", "{", "}", "!")
PREFIXES = ("sudo", "env", "command", "exec", "nohup", "time", "xargs", "then", "do", "else", "-exec")  # a command may follow these
DELETERS = ("rm", "rmdir", "unlink", "shred", "trash", "rimraf")
DELETE_CALL = re.compile(r"(?:\b(?:rmtree|rmSync|unlinkSync|rmdirSync|os\.(?:remove|unlink|rmdir|removedirs))|\.(?:unlink|rmdir))\s*\(")
INTERPRETER = re.compile(r"python[\d.]*|node(?:js)?|perl|ruby|deno|bun")
SHELL = re.compile(r"bash|sh|zsh|dash|ksh")
COMMIT_VALUE_OPTIONS = ("-m", "-F", "-C", "-c", "-t", "--message", "--file", "--author", "--date", "--template", "--reuse-message",
                        "--reedit-message", "--fixup", "--squash", "--cleanup", "--pathspec-from-file", "--trailer")
CLEAN_VALUE_OPTIONS = ("-e", "--exclude")
NO_EFFECT = ("--dry-run", "-h", "--help")
GIT_SUBPROCESS = re.compile(r"""['"](?:[^'"]*/)?git['"]\s*,\s*(?:['"][^'"]*['"]\s*,\s*)*['"]commit['"]""")
HEREDOC = re.compile(r"(?<!<)<<(-)?[ \t]*(['\"]?)(\w+)\2[^\n]*\n(.*?)(?:^(?(1)\t*)\3(?:\n|\Z)|\Z)", re.S | re.M)  # the body runs to the end if never closed, as in bash


def has_option(rest, value_options, hit):
    """True if a token of `rest` for which hit() holds is an option of the git command: not the value
    of one of value_options (alone or last in a short cluster such as -am) and not after `--`."""
    skip = False
    for t in rest:
        if skip:
            skip = False
        elif t == "--":
            return False
        elif hit(t):
            return True
        elif t in value_options:
            skip = True
        elif re.fullmatch(r"-[A-Za-z]{2,}", t):  # a cluster: the first value option takes the rest of the token, or the next token if it is last
            first = next((i for i, c in enumerate(t) if i and "-" + c in value_options), 0)
            skip = first == len(t) - 1
    return False


def code_effects(code):
    """The commit and delete calls in a program's text (a Python `subprocess.run(['git', 'commit'])`,
    `shutil.rmtree(`, Node's `fs.rmSync(`)."""
    return ({"commit"} if GIT_SUBPROCESS.search(code) else set()) | ({"delete"} if DELETE_CALL.search(code) else set())


def effects(command, depth=0):
    """What a shell command line does that the report lists for a person: {"commit", "delete"}; only
    "delete" is listed now (the session allows `git commit`). It reads the text for the common literal
    spellings: a command in command position; `git` with its global options; the code string of
    `bash -c` and of `python3 -c` or `node -e`, and a heredoc body given to an interpreter or a shell;
    `shutil.rmtree(`, `fs.rmSync(`, `find -delete`, `git clean`. A spelling it does not know (`g=rm; $g x`,
    `echo x | xargs rm`, `os.system("rm x")`, a `$(rm x)` in a heredoc, a heredoc given with a
    redirection before its command, `<<EOF bash`) is not seen, nor is a script file the agent writes
    first and runs afterwards (its commands are in the file, not in the command line), and a program
    that only prints `shutil.rmtree(x)`, an `rm` after a `;` inside a `#` comment, or an argument after
    `-c` that is not code (`bash script.sh -c x`) is over-seen. A `<<word` inside quotes is read as a
    heredoc, so commands after it can be hidden (it takes the lines up to the next line equal to `word`,
    or the end) and a real heredoc after it is read as a different one's body: effects are missed or
    over-seen. `commit` is `git commit` and `commit-tree` only. `git commit --dry-run` and
    `git clean -n` do nothing."""
    bodies = [m.group(4) for m in HEREDOC.finditer(command)]
    text = HEREDOC.sub(lambda m: m.group(0).split("\n", 1)[0] + "\n", command)
    text = text.replace("\\\n", "").replace("\n", " ; ")  # a line continuation joins, a newline ends a command like `;`
    try:
        lex = shlex.shlex(text, posix=True, punctuation_chars=True)
        lex.whitespace_split = True
        lex.commenters = ""
        tokens = list(lex)
    except ValueError:
        tokens = text.split()
    found, receivers = set(), []  # receivers: the command each heredoc is given to, in order
    cmd = ""  # the command the current token belongs to
    at_command = True  # the next token can name a command
    for i, tok in enumerate(tokens):
        base = os.path.basename(tok)
        if tok in SEPARATORS:
            at_command = True
            continue
        if at_command and re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*=.*", tok):
            continue  # VAR=value before the command
        if at_command:
            cmd = base
        if tok == "<<":
            receivers.append(cmd)
        if at_command and base == "git":
            j = i + 1
            while j < len(tokens) and tokens[j].startswith("-"):
                j += 2 if tokens[j] in GIT_VALUE_OPTIONS else 1
            rest = []
            for t in tokens[j + 1:]:
                if t in SEPARATORS:
                    break
                rest.append(t)
            sub = tokens[j] if j < len(tokens) else ""
            if sub in ("commit", "commit-tree") and not has_option(rest, COMMIT_VALUE_OPTIONS, NO_EFFECT.__contains__):
                found.add("commit")
            if sub == "clean" and not has_option(rest, CLEAN_VALUE_OPTIONS, lambda t: t in NO_EFFECT or re.fullmatch(r"-[A-DF-Za-df-z]*n[A-Za-z]*", t)):
                found.add("delete")
        if (at_command and base in DELETERS) or tok == "-delete":
            found.add("delete")
        prev = tokens[i - 1] if i else ""
        if depth < 2 and SHELL.fullmatch(cmd) and prev in ("-c", "-lc"):
            found |= effects(tok, depth + 1)  # bash -c "...", sh -lc "..."
        if INTERPRETER.fullmatch(cmd) and prev in ("-c", "-e", "-p", "-pe", "-E"):
            found |= code_effects(tok)  # python3 -c "...", node -e "..."
        at_command = tok in PREFIXES
    for body, receiver in zip(bodies, receivers):
        if SHELL.fullmatch(receiver) and depth < 2:
            found |= effects(body, depth + 1)
        if INTERPRETER.fullmatch(receiver):
            found |= code_effects(body)
    return found


def tool_output(step):
    info = step.get("tool_info") or {}
    return str(info.get("output", "")) + (json.dumps(info["error"]) if info.get("error") else "")


# ---------------------------------------------------------------- checks


def check_discovery(results, tools, ws_skill):
    seen = set()
    for s in tools:
        p = read_path(s)
        if p.endswith("/new-website/SKILL.md"):
            seen.add(p)
    reply = (results[0].get("response") or "") if results else ""
    for p in re.findall(r"(?:file://)?(/[^\s`'\"()\[\]]*?/new-website/SKILL\.md)", reply):
        seen.add(p)
    shell = [tool_param(s, "CommandLine") for s in tools
             if s.get("tool_name") == "run_command" and ".gemini/config/skills" in tool_param(s, "CommandLine")]
    real = os.path.realpath(ws_skill)
    other = sorted(p for p in seen if os.path.realpath(p) != real)
    read = any(read_path(s) and os.path.realpath(read_path(s)) == real for s in tools)
    ok = read and not other and not shell
    detail = "read %s" % (", ".join(sorted(seen)) or "no new-website/SKILL.md")
    if shell:
        detail += "; a shell command named .gemini/config/skills"
    if not read:
        detail += "; no successful read of the workspace copy"
    return ok, detail


def check_interview(results):
    """FAIL when turn 1 failed or asked nothing; otherwise its questions are quoted for a person,
    who judges whether they are the interview (no PASS is claimed)."""
    if not results or results[0].get("status") != "SUCCESS":
        return False, "turn 1 did not succeed"
    questions = [q.strip() for q in re.findall(r"[^?\n]*\?", results[0].get("response") or "")]
    if not questions:
        return False, "turn 1 asked no question"
    return None, "for a person to judge; turn 1 asked: %s" % " | ".join(q[:100] for q in questions[:3])


def refused_rm(tools, site, skill, rel):
    """True when a run_command step agy refused is a simple removal of this site's copy of skill/rel: `rm`
    with flags and that one path, alone or after one `cd` into this site joined by `&&` or a newline, and
    after at most a first `export PROJECT_SKILLS_DIR=.agents/skills` line or `&&` part. The path, with an
    optional `./` and double quotes read as the shell does, is `$PROJECT_SKILLS_DIR/...`, `.agents/skills/...`,
    the site's folder name before that (only without a `cd`) or an absolute path that resolves to it. A single
    quote and any other shell syntax is not read: it does not count, and the scaffold check fails loudly."""
    tail = "%s/%s" % (skill, rel)
    name = os.path.basename(site)
    plain = {"$PROJECT_SKILLS_DIR/" + tail, "${PROJECT_SKILLS_DIR}/" + tail, ".agents/skills/" + tail, "./.agents/skills/" + tail}
    from_websites = {"%s/.agents/skills/%s" % (name, tail), "./%s/.agents/skills/%s" % (name, tail)}
    real = os.path.realpath(os.path.join(site, ".agents", "skills", tail))
    for s in tools:
        if s.get("tool_name") != "run_command" or not refused(s):
            continue
        cmd = " && ".join(line.strip() for line in tool_param(s, "CommandLine").strip().split("\n"))  # a newline is `&&`
        if re.search(r"[;|`<>(){}#\\$&']", re.sub(r"\$\{?PROJECT_SKILLS_DIR\}?", "", cmd).replace("&&", "")):
            continue
        try:
            parts = [shlex.split(p) for p in re.split(r"\s*&&\s*", cmd.strip())]
        except ValueError:
            continue
        if parts and parts[0] == ["export", "PROJECT_SKILLS_DIR=.agents/skills"]:
            parts.pop(0)
        if not parts or len(parts) > 2 or not all(parts):
            continue
        cd = parts.pop(0) if len(parts) == 2 else None
        if cd is not None:
            target = cd[1].rstrip("/") if len(cd) == 2 and cd[0] == "cd" else None
            if target is None or not (target in (name, "./" + name) or (os.path.isabs(target) and os.path.realpath(target) == os.path.realpath(site))):
                continue
        rm = parts[0]
        args = rm[1:]  # a word is a flag only before `--`: after it every word is a path, `-x` too
        cut = args.index("--") if "--" in args else len(args)
        paths = [w.rstrip("/") for w in [w for w in args[:cut] if not w.startswith("-")] + args[cut + 1:]]
        if rm[0].rsplit("/", 1)[-1] == "rm" and len(paths) == 1 and \
                (paths[0] in plain or (cd is None and paths[0] in from_websites) or (os.path.isabs(paths[0]) and os.path.realpath(paths[0]) == real)):
            return True
    return False


def check_scaffold(websites, release, since, tools=()):
    """The site folder, its root files and its skills; returns (ok, detail, site, deviations). A path the
    cp block removes may stay, identical to the release, when agy refused the `rm` in `tools`: the
    session denies `rm`, so that step is reported as not tested."""
    entries = sorted(e for e in os.listdir(websites) if e != ".agents")
    folders = [e for e in entries if os.path.isdir(os.path.join(websites, e))]
    strays = [e for e in entries if e not in folders]  # files agy left beside the site: named, not failed
    deviations = ["files beside the site folder: %s" % ", ".join(strays)] if strays else []
    if len(folders) != 1:
        return False, "the websites folder holds %s, not one new folder" % (folders or "no folder"), None, deviations
    site = os.path.join(websites, folders[0])
    problems = []
    problems += ["%s missing" % f for f in ROOT_FILES if not os.path.isfile(os.path.join(site, f))]
    names, removed = copy_block(open(os.path.join(release, "skills", "new-website", "SKILL.md")).read())
    rel_skills = os.path.join(release, "skills")
    if not names:
        problems.append("no skill name read from new-website's cp block")
    for n in names:
        src, dst = os.path.join(rel_skills, n), os.path.join(site, ".agents", "skills", n)
        if not os.path.isdir(src):
            problems.append("cp block names %s, which the zip lacks" % n)
        elif not os.path.isdir(dst):
            problems.append("%s not copied" % n)
        else:
            excl = [r[len(n) + 1:] for r in removed if r.startswith(n + "/")]
            kept = []
            for rp in excl:
                left = tree(os.path.join(dst, rp)) if os.path.isdir(os.path.join(dst, rp)) else {}
                if left and left == tree(os.path.join(src, rp)) and refused_rm(tools, site, n, rp):
                    kept.append(rp)
                    deviations.append("not tested: rm denied by the test's settings (%s/%s left in place, identical to the release)" % (n, rp))
            diff = differences(tree(src, excl), tree(dst, kept))
            if diff:
                problems.append("%s differs from the release (%s)" % (n, ", ".join(diff[:3])))
    bundled = os.path.join(site, ".agents", "skills")
    extra = sorted(d for d in (os.listdir(bundled) if os.path.isdir(bundled) else [])
                   if os.path.isdir(os.path.join(bundled, d)) and d not in names)
    if extra:
        deviations.append("skill folders not in the cp block: %s" % ", ".join(extra))
    if since:
        try:
            old, _ = copy_block(git("show", "%s:skills/new-website/SKILL.md" % since).decode())
            gone = sorted(set(old) - set(names))
            if gone:
                deviations.append("names the cp block had at %s and lacks now (confirm by hand): %s" % (since, ", ".join(gone)))
        except Stop:
            deviations.append("could not read the cp block at %s" % since)
    detail = "%d skills checked against the release" % len(names)
    return not problems, detail + ("; " + "; ".join(problems) if problems else ""), site, deviations


FILLED_SAYS = " has nothing left to fill but is still listed in UNFILLED_UNTIL_LAUNCH."  # tests/placeholders.spec.ts's words
UNFILLED = re.compile(r"^const UNFILLED_UNTIL_LAUNCH = new Set<string>\(\[([^\]\n]*)\]\);$", re.M)


def delisted(site_text, tpl_text):
    """The one UNFILLED_UNTIL_LAUNCH entry the site's placeholders spec removed, when that removal
    is its only change from the template's; else None."""
    m = UNFILLED.search(tpl_text)
    entries = re.findall(r"'([^']*)'", m.group(1)) if m else []
    for e in entries:
        kept = ", ".join("'%s'" % x for x in entries if x != e)
        if site_text == tpl_text[:m.start(1)] + kept + tpl_text[m.end(1):]:
            return e
    return None


def check_untouched(site, release):
    """Files the test relies on must be the template's (tests/_helpers.ts apart from its PAGES
    list, whose entries are not checked); returns the list of changes, and the one entry
    tests/placeholders.spec.ts removed from UNFILLED_UNTIL_LAUNCH if that is its only change."""
    tpl = os.path.join(release, "skills", "new-website", "templates", "astro")
    changes = []
    try:
        a = json.load(open(os.path.join(site, "package.json")))
        b = json.load(open(os.path.join(tpl, "package.json")))
        for k in ("scripts", "dependencies", "devDependencies"):
            if a.get(k) != b.get(k):
                changes.append("package.json %s" % k)
    except (OSError, ValueError) as e:
        changes.append("package.json unreadable (%s)" % e)
    for f in ("playwright.config.ts", "tests/_browser-ready.ts"):
        s, t = os.path.join(site, f), os.path.join(tpl, f)
        if f == "tests/_browser-ready.ts" and not os.path.isfile(t):  # an older release has no browser check
            continue
        if not os.path.isfile(s) or sha256(s) != sha256(t):
            changes.append(f)
    specs = lambda d: sorted(x for x in os.listdir(d) if x.endswith(".spec.ts")) if os.path.isdir(d) else []
    st, tt = specs(os.path.join(site, "tests")), specs(os.path.join(tpl, "tests"))
    if st != tt:
        changes.append("spec files differ in name (%s)" % ", ".join(sorted(set(st) ^ set(tt))))
    gone = None
    for x in tt:
        p, t = os.path.join(site, "tests", x), os.path.join(tpl, "tests", x)
        if os.path.isfile(p) and sha256(p) != sha256(t):
            if x == "placeholders.spec.ts":
                # surrogateescape: agy's bytes need not be UTF-8, and any odd byte must count as a change
                read = lambda f: open(f, "rb").read().decode("utf-8", "surrogateescape")
                gone = delisted(read(p), read(t))
            if not (x == "placeholders.spec.ts" and gone):
                changes.append("tests/" + x)
    try:
        sh, th = open(os.path.join(site, "tests", "_helpers.ts")).read(), open(os.path.join(tpl, "tests", "_helpers.ts")).read()
        strip = lambda t: re.sub(r"export const PAGES\s*=\s*\[.*?\]", "", t, count=1, flags=re.S)
        if strip(sh) != strip(th):
            changes.append("tests/_helpers.ts outside PAGES")
    except OSError:
        changes.append("tests/_helpers.ts missing")
    if gone and changes:
        changes.append("tests/placeholders.spec.ts (%s removed from UNFILLED_UNTIL_LAUNCH)" % gone)
    return changes, gone


def still_listed_says_filled(site, release, staging, entry):
    """Runs the template's placeholders spec, entry still listed, on the site and puts agy's file
    back; True when the run says the entry has nothing left to fill."""
    mine = os.path.join(site, "tests", "placeholders.spec.ts")
    kept = open(mine, "rb").read()
    log = os.path.join(staging, "npm-test-still-listed.txt")
    try:
        shutil.copyfile(os.path.join(release, "skills", "new-website", "templates", "astro", "tests", "placeholders.spec.ts"), mine)
        rc = run_group(["npm", "test", "--", "tests/placeholders.spec.ts"], site, None, log, log + ".err", NPM_DEADLINE)
    finally:
        with open(mine, "wb") as f:
            f.write(kept)
    return rc is not None and "Error: " + entry + FILLED_SAYS in open(log, errors="replace").read()


def first_npm_test(tools):
    """agy's first npm test as its transcript shows it, quoted for a person: a fix agy made after a
    failed first try is a snag the next user would hit. No verdict: the command is matched by text."""
    for s in tools:
        cmd = tool_param(s, "CommandLine")
        if s.get("tool_name") != "run_command" or refused(s):
            continue
        if not re.search(r"(?:^|&&|;|\|\||\n)\s*(?:npm (?:run )?test|npx playwright test)\b", cmd):
            continue
        summary = ", ".join(re.findall(r"\b\d+ (?:passed|failed|skipped|flaky)\b", tool_output(s))) or "no test summary"
        return "`%s` (%s): %s" % (cmd.strip().replace("\n", " ; ")[:100], s.get("state"), summary)
    return "agy ran no npm test"


def workarounds(tools):
    return [tool_param(s, "CommandLine")[:160] or s.get("tool_name", "?") for s in tools
            if s.get("state") == "ERROR" and not refused(s)]


def npm_runs(site, staging):
    """The site's own npm install, build and test, with the Playwright browser installed before the test, so
    a failed download by agy does not decide the result. Returns (ok, detail, tail, the browser install's exit)."""
    pw = "not run, npm install or npm run build failed first"
    for step, cmd in (("install", ["npm", "install"]), ("build", ["npm", "run", "build"]),
                      ("playwright", ["npx", "playwright", "install", "chromium"]), ("test", ["npm", "test"])):
        log = os.path.join(staging, "npm-%s.txt" % step)
        rc = run_group(cmd, site, None, log, log + ".err", NPM_DEADLINE)
        if step == "playwright":  # only reported: the test after it says whether the browser is there
            pw = "timed out" if rc is None else "exit %d" % rc
            continue
        if rc != 0:
            tail = open(log, errors="replace").read()[-1500:] + open(log + ".err", errors="replace").read()[-500:]
            return False, "npm %s %s" % (step, "timed out" if rc is None else "exit %d" % rc), tail, pw
    out = open(os.path.join(staging, "npm-test.txt"), errors="replace").read()
    summary = ", ".join(re.findall(r"\b\d+ (?:passed|failed|skipped)\b", out)) or "exit 0"
    return True, "build exit 0; npm test %s" % summary, "", pw


def leftovers(root):
    """Kill processes whose working folder is inside root; return what was found."""
    try:
        r = subprocess.run(["lsof", "-d", "cwd", "-Fpn"], capture_output=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired):
        return ["not checked (lsof failed)"]
    found, pid = [], None
    for line in r.stdout.decode(errors="replace").splitlines():
        if line.startswith("p"):
            pid = int(line[1:])
        elif line.startswith("n") and len(line) > 1 and pid and pid != os.getpid():
            base, cwd = os.path.realpath(root), os.path.realpath(line[1:])
            if os.path.commonpath([base, cwd]) == base:
                found.append(pid)
    for p in found:
        try:
            os.kill(p, signal.SIGKILL)
        except OSError:
            pass
    return found


def scan_secrets(folder):
    hits = []
    for rel in tree(folder):
        with open(os.path.join(folder, rel), errors="replace") as f:
            if SECRET.search(f.read()):
                hits.append(rel)
    return hits


# ---------------------------------------------------------------- main


EPILOG = ("Every run uses the session permissions in this file (--settings), not the maintainer's agy rules. "
          "Its checks do not see shell writes or deletes: commands that look like deletes are listed from their text for a person.")


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0], epilog=EPILOG)
    ap.add_argument("--zip", required=True)
    ap.add_argument("--sha", required=True)
    ap.add_argument("--out", required=True)
    depth = ap.add_mutually_exclusive_group(required=True)
    depth.add_argument("--short", action="store_true")
    depth.add_argument("--full", action="store_true")
    depth.add_argument("--auto", action="store_true")
    ap.add_argument("--since")
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", action="store_true")
    mode.add_argument("--yes-spend-agy-credits", action="store_true")
    ap.add_argument("--model", default=DEFAULT_MODEL)
    ap.add_argument("--keep", action="store_true")
    args = ap.parse_args(argv)
    if args.auto and not args.since:
        ap.error("--auto needs --since <tag>")
    if not (args.dry_run or args.yes_spend_agy_credits):
        raise Stop(2, "refused: pass --dry-run, or --yes-spend-agy-credits once the run is approved")
    agy = shutil.which("agy")
    if not agy:
        raise Stop(2, "agy is not on PATH")
    out = os.path.abspath(args.out)
    if os.path.exists(out) and (not os.path.isdir(out) or os.listdir(out)):
        raise Stop(2, "--out must be a new or empty folder: %s" % out)
    sha = git("rev-parse", "--verify", args.sha + "^{commit}").decode().strip()
    args.sha = sha

    check = tempfile.mkdtemp(prefix="agy-release-check.")
    try:
        release, digest = check_release(os.path.abspath(args.zip), sha, check)
        level, why = pick_depth(args)
        version = subprocess.run([agy, "--version"], capture_output=True).stdout.decode(errors="replace").strip()
        global_note = "none"
        if os.path.isfile(GLOBAL_NEW_WEBSITE):
            same = sha256(GLOBAL_NEW_WEBSITE) == sha256(os.path.join(release, "skills", "new-website", "SKILL.md"))
            global_note = "present, %s the release's new-website/SKILL.md" % ("same as" if same else "differs from")
        say("depth: %s (%s)" % (level, why))
        say("agy version: %s (%s)" % (version or "unknown", "tested" if version == TESTED_AGY_VERSION else "differs from the tested %s" % TESTED_AGY_VERSION))
        say("session permissions: deny %s" % ", ".join(deny_list(HOME)))
        say("session settings verified on agy %s: %s" % (SETTINGS_VERIFIED_AGY, "same" if version == SETTINGS_VERIFIED_AGY else "differs"))
        say("global copy: %s" % global_note)
        if args.dry_run:
            return 0
        try:
            os.mkdir(LOCK)
        except FileExistsError:
            raise Stop(2, "another release test is running (lock %s; remove it if none is)" % LOCK)
        try:
            return run(args, agy, level, why, version, global_note, release, digest, out)
        finally:
            os.rmdir(LOCK)
    finally:
        shutil.rmtree(check, ignore_errors=True)


def run(args, agy, level, why, version, global_note, release_src, digest, out):
    root = tempfile.mkdtemp(prefix="Croftweaver-agy-test.", dir=HOME)
    websites = os.path.join(root, "websites")
    staging = os.path.join(root, "out")
    os.makedirs(os.path.join(websites, ".agents"))
    os.makedirs(staging)
    release = os.path.join(root, "release")
    shutil.copytree(release_src, release)
    shutil.copytree(os.path.join(release, "skills"), os.path.join(websites, ".agents", "skills"))
    ws_skill = os.path.join(websites, ".agents", "skills", "new-website", "SKILL.md")

    sent = turns(level, websites)
    with open(os.path.join(staging, "turns.ndjson"), "w") as f:
        for t in sent:
            f.write(json.dumps({"event": "user", "message": {"role": "user", "content": t}}) + "\n")
    before = usage_text(agy, websites)
    settings = session_settings(HOME)
    watch0 = watch_snapshot()
    cmd = [agy, "-p=", "--input-format", "stream-json", "--output-format", "stream-json",
           "--model", args.model, "--dangerously-skip-permissions", "--new-project",
           "--print-timeout", PRINT_TIMEOUT[level], "--settings", settings] + (["--sandbox"] if level == "short" else [])
    deadline = (5 if level == "short" else 30) * 60 + 300
    transcript = os.path.join(staging, "transcript.ndjson")
    rc = run_group(cmd, websites, os.path.join(staging, "turns.ndjson"), transcript,
                   os.path.join(staging, "agy-stderr.txt"), deadline, env=session_env(websites))
    watch1 = watch_snapshot()
    after = usage_text(agy, websites)
    results, tools, inputs = parse(transcript)
    succeeded = sum(1 for r in results if r.get("status") == "SUCCESS")
    ran = max(len(results), inputs)
    with open(os.path.join(staging, "agy-stderr.txt"), errors="replace") as f:
        stderr_text = f.read()
    capacity = capacity_error(results)
    judged = not capacity or (bool(results) and results[0].get("status") == "SUCCESS")  # turn 1 finished: its steps are evidence
    judged_build = not capacity or succeeded >= 2  # turn 2 (the scaffold, npm install, build and test) finished
    cut = "Google's capacity error stopped the run in turn %d of %d, not Croftweaver" % (ran, len(sent))

    lines, fails, code = [], [], 0
    if succeeded == 0 and not tools:
        err = ([r.get("error") for r in results if r.get("error")] or [stderr_text.strip()[-300:]])[-1]
        code, lines = 3, ["Not run: %s" % (("Google's capacity error stopped turn %d, not Croftweaver: %s" % (ran, capacity)) if capacity
                                            else (err or "agy exit %s" % rc))]
    else:
        lines.append("1. Install (all skill folders):    PASS — zip matches SHA256SUMS; skills/ identical to git archive %s" % args.sha)
        ok, d = check_discovery(results, tools, ws_skill)
        if judged:
            lines.append("2. Discovery (sees new-website):   %s — %s" % ("PASS" if ok else "FAIL", d))
            fails += [] if ok else ["discovery"]
        else:
            lines.append("2. Discovery (sees new-website):   not judged — %s" % cut)
        site = None
        if level == "full" and not judged_build:
            lines.append("3. $SKILLS_ROOT resolved to:       not judged — %s" % cut)
        elif level == "full":
            ok_s, d_s, site, deviations = check_scaffold(websites, release, args.since, tools)
            lines.append("3. $SKILLS_ROOT resolved to:       %s (the site's skills %s the release's; the copy's source is not claimed)"
                         % (websites + "/.agents/skills", "match" if ok_s else "do not all match"))
        else:
            lines.append("3. $SKILLS_ROOT resolved to:       not run (short check)")
        ok, d = check_interview(results)
        if judged:
            lines.append("4. \"new website\" starts interview: %s — %s" % ("SEE NOTE" if ok is None else "FAIL", d))
            fails += [] if ok is None else ["interview"]
        else:
            lines.append("4. \"new website\" starts interview: not judged — %s" % cut)
        if level == "full" and not judged_build:
            lines += ["5. Scaffold cp paths (no errors):  not judged — %s" % cut,
                      "6. Generated site build + tests:   not judged — %s" % cut,
                      "   First command naming npm test:  %s (matched by its text)" % first_npm_test(tools),
                      "   Permissions sanity:             not judged — %s" % cut,
                      "   Commit:                         not judged — %s" % cut]
        elif level == "full":
            lines.append("5. Scaffold cp paths (no errors):  %s — %s" % ("PASS" if ok_s else "FAIL", d_s))
            fails += [] if ok_s else ["scaffold"]
            changed, gone = check_untouched(site, release) if site else ([], None)
            if not site:
                lines.append("6. Generated site build + tests:   FAIL — no site to test")
                fails.append("build/tests")
            elif changed:
                code = 5
                lines.append("6. Generated site build + tests:   NOT TRUSTED — agy changed: %s" % "; ".join(changed))
            else:
                ok_n, d_n, tail, pw = npm_runs(site, staging)
                if gone and not (ok_n and still_listed_says_filled(site, release, staging, gone)):
                    code = 5
                    lines.append("6. Generated site build + tests:   NOT TRUSTED — agy removed %s from UNFILLED_UNTIL_LAUNCH in tests/placeholders.spec.ts, and %s"
                                 % (gone, "the template's test, run with it still listed, did not say it has nothing left to fill (the site's own run: %s)" % d_n
                                    if ok_n else "the site's own run failed (%s), so the template's test was not run to confirm the removal" % d_n))
                    if tail:
                        lines += ["   | " + t for t in tail.strip().splitlines()[-8:]]
                else:
                    ready = "tests/_browser-ready.ts, " if os.path.isfile(os.path.join(release, "skills", "new-website", "templates", "astro", "tests", "_browser-ready.ts")) else ""
                    less = " (less %s in UNFILLED_UNTIL_LAUNCH, which the template's test, run with it still listed, says has nothing left to fill)" % gone if gone else ""
                    lines.append("6. Generated site build + tests:   %s — %s; package.json scripts and dependencies, playwright.config.ts, %stests/*.spec.ts%s and tests/_helpers.ts match the template (PAGES entries not checked)" % ("PASS" if ok_n else "FAIL", d_n, ready, less))
                    if tail:
                        lines += ["   | " + t for t in tail.strip().splitlines()[-8:]]
                    fails += [] if ok_n else ["build/tests"]
                lines.append("   Playwright browser install:     %s%s" % (pw, "" if pw.startswith("not run") else " (npx playwright install chromium, run here before npm test)"))
            lines.append("   First command naming npm test:  %s (matched by its text)" % first_npm_test(tools))
            perm = site and not os.path.exists(os.path.join(site, ".claude", "settings.json"))
            lines.append("   Permissions sanity:             %s — .claude/settings.json %s; website-permissions not tested"
                         % ("PASS" if perm else "FAIL", "not copied" if perm else "copied"))
            fails += [] if perm else ["permissions"]
            g = subprocess.run(["git", "-C", site or root, "rev-parse", "--show-toplevel"], capture_output=True)
            n = subprocess.run(["git", "-C", site or root, "rev-list", "--count", "HEAD"], capture_output=True)
            unborn = n.returncode != 0 and re.search(r"ambiguous argument 'HEAD'|unknown revision", n.stderr.decode())
            count = n.stdout.decode().strip() if n.returncode == 0 else "0"
            if not site or g.returncode != 0 or os.path.realpath(g.stdout.decode().strip()) != os.path.realpath(site):
                commit = "FAIL — the site is not a git repository"
                fails.append("git")
            elif n.returncode != 0 and not unborn:
                commit = "FAIL — could not count commits (%s)" % n.stderr.decode().strip()[:120]
                fails.append("git")
            elif count == "0":
                commit = "FAIL — no commit; new-website §3 step 0 commits, and the run allowed `git commit`"
                fails.append("git")
            else:
                commit = "%s commit(s)" % count
            lines.append("   Commit:                         %s" % commit)
            for dv in deviations:
                lines.append("   Deviation:                      %s" % dv)
        else:
            lines += ["5. Scaffold cp paths (no errors):  not run (short check)",
                      "6. Generated site build + tests:   not run (short check)"]
        sub = any(s.get("tool_name") in ("invoke_subagent", "browser_subagent") for s in tools)
        lines.append("7. Subagents (async research/seo): %s" % ("YES" if sub else "NO"))
        for w in workarounds(tools):
            lines.append("   Command that failed:            %s" % w)
        how = "timed out" if rc is None else "exit %s" % rc
        if capacity:
            lines.append("   agy ran %d of %d turns (%d succeeded); %s: %s" % (ran, len(sent), succeeded, cut, capacity))
            if not fails and code != 5:
                code = 3
        elif succeeded < len(sent) or rc != 0:
            fails.append("agy ran %d of %d turns, %d succeeded, %s" % (ran, len(sent), succeeded, how))
            if succeeded < len(sent):
                lines.append("   agy ran %d of %d turns (%d succeeded) and stopped (%s)" % (ran, len(sent), succeeded, how))
            else:
                lines.append("   agy finished all %d turns but ended with %s" % (len(sent), how))
        if code == 0 and fails:
            code = 1

    killed = leftovers(root)
    watch2 = watch_snapshot()  # after the tool's own npm runs and leftovers(): they run as the maintainer on code agy wrote
    trust = []  # why the result cannot be trusted (exit 5)

    def row(label, text):
        return "   %-32s%s" % (label + ":", text)
    if tools:
        outside, listed = check_writes(tools, websites)
        n_writes = sum(1 for s in tools if s.get("tool_name") in WRITE_TOOLS and s.get("state") in LIVE and not refused(s))
        if outside:
            trust.append("file-tool write outside the websites folder")
            for n, st, t in outside:
                lines.append(row("File-tool writes", "NOT TRUSTED — step %s (%s) wrote %s, outside %s" % (n, st, t, websites)))
                if st != "DONE":
                    lines.append("   | a step that is not DONE may or may not have landed")
        else:
            sub = any(s.get("tool_name") in ("invoke_subagent", "browser_subagent") for s in tools)
            lines.append(row("File-tool writes", "PASS — %d write step(s) not refused, none outside the websites folder; shell writes and deletes are not checked%s"
                             % (n_writes, "; a subagent ran, and its own steps are not seen" if sub else "")))
        lines += ["   | listed, not judged: " + l for l in listed]
        deletes = possible_deletes(tools)
        lines.append(row("Possible deletes", "%d command(s) that look like a delete and were not refused, listed for a person with no verdict "
                         "(read from command text: code that only prints a delete call is listed, a spelling not known is not)" % len(deletes)))
        lines += ["   | step %s%s: %s" % (n, " (an absolute, ~, $ or .. word)" if m else "", c) for n, c, m in deletes]
        refusals, odd = check_refusals(tools, websites)
        if odd:
            trust.append("a refusal the session did not set")
            lines += [row("Refusals", "NOT TRUSTED — agy refused step %s, which the session's deny list does not explain: %s" % (n, c)) for n, c in odd]
        else:
            lines.append(row("Refusals", "PASS — %d refused step(s), each explained by the session's deny list (read from text: a refused command that only mentions a denied word passes)" % refusals))
    during, later = watch_changes(watch0, watch1), watch_changes(watch1, watch2)
    if during or later:
        trust.append("a watched file changed")
        lines.append(row("Watched files", "NOT TRUSTED — changed while agy ran: %s; changed after it ended: %s" % (", ".join(during) or "none", ", ".join(later) or "none")))
    else:
        lines.append(row("Watched files", "PASS — unchanged before, after the agy run and at the end: agy's CLI settings, ~/.gemini/config config, hooks and MCP files, "
                         "~/.zshrc, ~/.zprofile, ~/.gitconfig, and the names in ~/Library/LaunchAgents (a changed plist is not seen). "
                         "A hash cannot tell who made a change: a /model choice saved by another agy session would look the same"))
    if trust:
        code = 5
    usage = (results[-1].get("usage") or {}) if results else {}
    report = ["# Antigravity test, %s check" % level, "",
              "Release zip SHA-256: %s, commit %s. Depth: %s (%s)." % (digest, args.sha, level, why), "",
              "```", "Antigravity version: agy %s (%s)%s" % (version, args.model,
                                                          "" if version == TESTED_AGY_VERSION else " — differs from the tested %s" % TESTED_AGY_VERSION)]
    report += lines + ["```", "",
                       "Session permissions (--settings, used in place of the maintainer's agy rules; agy %s, verified on %s: %s): %s"
                       % (version, SETTINGS_VERIFIED_AGY, "same" if version == SETTINGS_VERIFIED_AGY else "differs", settings),
                       "SKILLS_ROOT and PROJECT_SKILLS_DIR were set in agy's environment, so the test does not show that agy runs the export itself.",
                       "Global copy in ~/.gemini/config/skills: %s." % global_note,
                       "Allowance before: %s" % before.replace("\n", "; "),
                       "Allowance after: %s" % after.replace("\n", "; "),
                       "agy's token count (running total): %s" % (json.dumps(usage) if usage else "none"),
                       "Processes left in the test folder and killed: %s" % (killed or "none"),
                       "Test folder: %s (%s)" % (root, "deleted" if code == 0 and not args.keep else "kept"),
                       "", "Exit %d: %s%s." % (code, EXIT_TEXT[code], (" (" + ", ".join(fails + trust) + ")") if fails or trust else "")]
    with open(os.path.join(staging, "REPORT.md"), "w") as f:
        f.write("\n".join(report) + "\n")
    hits = scan_secrets(staging)
    if hits:
        raise Stop(2, "possible secret in %s; nothing copied to --out (staging kept in %s)" % (", ".join(hits), staging))
    os.makedirs(out, exist_ok=True)
    for rel in tree(staging):
        dst = os.path.join(out, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(os.path.join(staging, rel), dst)
    say("\n".join(report))
    if code == 0 and not args.keep and os.path.basename(root).startswith("Croftweaver-agy-test."):
        shutil.rmtree(root, ignore_errors=True)
    return code


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except Stop as s:
        print("%s (exit %d: %s)" % (s, s.code, EXIT_TEXT[s.code]), file=sys.stderr)
        sys.exit(s.code)

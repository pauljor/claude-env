"""
PreToolUse hook (Write|Edit): block writes that put secrets into files.

Reads the hook JSON on stdin. Exit 2 (message on stderr) blocks the tool call; exit 0 allows it.
Blocks: writing .env files (except *.example), and content that looks like a JWT/bearer token, a private
key, an AWS key, or a password/secret/api key set to a literal value in a config-style file (.env, .json,
.yml/.yaml, .toml, .ini, .cfg). Code and docs are only checked for JWTs, private keys and AWS keys, and any
match containing EXAMPLE/YOUR/REDACTED/dummy markers or "..." is treated as a placeholder.

Developer: Paul Jor
"""

import json
import re
import sys

PROTECTED_PATHS = (
    re.compile(r"/environments/[^/]*\.local\.env\.json$"),
    re.compile(r"(^|/)\.env($|\.)"),
)
EXEMPT_PATHS = (re.compile(r"\.example(\.|$)"),)

PATTERNS = (
    ("a JWT / bearer token", re.compile(r"eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}")),
    ("a private key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("an AWS access key", re.compile(r"\b(AKIA|ASIA)[0-9A-Z]{16}\b")),
    (
        "a literal password / secret",
        re.compile(
            r"""(?ix)
            ["']?[\w.-]*(password|passwd|secret|api[_-]?key)["']?   # key name
            \s*[:=]\s*
            ["']?(?![<{$])                                           # value must not be a placeholder
            (?P<v>[^\s"'<>{}$,;]{8,})""",
        ),
    ),
)
# Values that are names or placeholders, not secrets.
CONFIG_FILE = re.compile(r"(^|/)\.env[^/]*$|\.(json|ya?ml|toml|ini|cfg)$", re.I)
PLACEHOLDER_WORDS = re.compile(r"example|your[_-]|redacted|dummy|changeme|xxxx|\.\.\.|<[^>]+>", re.I)
SAFE_VALUE = re.compile(r"^(<<.*>>|\{\{.*\}\}|\$\{.*\}|[A-Za-z_]+(\.[A-Za-z_]+)*|\*+|x{4,}|changeme|placeholder.*)$", re.I)


def content_of(tool_input: dict) -> str:
    return "\n".join(str(tool_input.get(k, "")) for k in ("content", "new_string", "new_str"))


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except ValueError:
        return 0
    tool_input = payload.get("tool_input") or {}
    path = str(tool_input.get("file_path", "")).replace(chr(92), "/")

    if any(p.search(path) for p in PROTECTED_PATHS) and not any(p.search(path) for p in EXEMPT_PATHS):
        print(f"Blocked: {path} holds real credentials and is git-ignored. Edit it yourself; "
              "use scripts/make_env.py to regenerate environments, never write secrets via a tool.", file=sys.stderr)
        return 2

    text = content_of(tool_input)
    for label, pattern in PATTERNS:
        for m in pattern.finditer(text):
            value = m.groupdict().get("v")
            if PLACEHOLDER_WORDS.search(m.group(0)):
                continue
            if label == "an AWS access key" and re.search(r"TEST|FAKE|SAMPLE|DUMMY", m.group(0)):
                continue  # fixture keys such as AKIATEST...
            if value is not None and (not CONFIG_FILE.search(path) or SAFE_VALUE.match(value)):
                continue
            print(f"Blocked: this write to {path or 'a file'} looks like it contains {label}. "
                  "Use a placeholder (<<VAR>>) and keep real values in the git-ignored .env.", file=sys.stderr)
            return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())

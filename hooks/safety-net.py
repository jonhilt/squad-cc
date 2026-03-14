#!/usr/bin/env python3
"""
Squad CC Safety Net — generic PreToolUse hook.

Catches dangerous commands and secret leaks when running agents with
auto-approve / yolo mode. Fast, deterministic, no AI calls.

Install: wire into .claude/settings.json PreToolUse hook on "Bash" and "Write".

Customise: edit the blocklists below for your project's needs.
"""
import json
import re
import sys


def deny(reason):
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": f"BLOCKED by squad-cc safety-net: {reason}"
        }
    }))
    sys.exit(0)


# === Secret patterns ===
# Matches common secret/token formats in command output or file content.
# Tune these for your stack — add provider-specific patterns as needed.
SECRET_PATTERNS = [
    # Generic env var access for known secret names
    (r"\bcat\b.*\.env\b", "reading .env file"),
    (r"\bcat\b.*credentials", "reading credentials file"),
    (r"\bcat\b.*\.pem\b", "reading private key"),
    (r"\bcat\b.*\.key\b", "reading private key"),
    (r"\bcat\b.*id_rsa", "reading SSH private key"),
    (r"\bcat\b.*id_ed25519", "reading SSH private key"),

    # Printing/echoing secrets
    (r"\becho\b.*\$[A-Z_]*(SECRET|TOKEN|KEY|PASSWORD|CREDENTIAL|API_KEY)", "echoing secret env var"),
    (r"\bprintenv\b.*(SECRET|TOKEN|KEY|PASSWORD|CREDENTIAL|API_KEY)", "printing secret env var"),
    (r"\benv\b\s*\|\s*grep.*(secret|token|key|password|credential|api_key)", "grepping env for secrets"),

    # Exfiltrating secrets via network
    (r"\bcurl\b.*(-d|--data).*\$[A-Z_]*(SECRET|TOKEN|KEY|PASSWORD)", "sending secret via curl"),
    (r"\bwget\b.*\$[A-Z_]*(SECRET|TOKEN|KEY|PASSWORD)", "sending secret via wget"),

    # AWS/cloud credential files
    (r"\bcat\b.*\.aws/credentials", "reading AWS credentials"),
    (r"\bcat\b.*\.kube/config", "reading kube config"),
    (r"\bcat\b.*\.docker/config\.json", "reading Docker config"),
    (r"\bcat\b.*\.npmrc", "reading npmrc (may contain tokens)"),
    (r"\bcat\b.*\.pypirc", "reading pypirc (may contain tokens)"),
    (r"\bcat\b.*\.netrc", "reading netrc (contains credentials)"),
]

# Sensitive file patterns — block Write/Edit to these paths
SENSITIVE_FILES = [
    r"\.env($|\.)",           # .env, .env.local, .env.production
    r"\.pem$",
    r"\.key$",
    r"id_rsa",
    r"id_ed25519",
    r"\.aws/credentials",
    r"\.kube/config",
    r"\.docker/config\.json",
    r"\.npmrc$",
    r"\.netrc$",
]

# Secret-shaped values — catch inline secrets in file content
SECRET_VALUE_PATTERNS = [
    (r"(?:api[_-]?key|apikey)\s*[:=]\s*['\"]?[A-Za-z0-9_\-]{20,}", "API key in content"),
    (r"(?:secret|token|password)\s*[:=]\s*['\"]?[A-Za-z0-9_\-]{16,}", "secret/token in content"),
    (r"\bsk-[A-Za-z0-9]{20,}", "OpenAI-style secret key"),
    (r"\bghp_[A-Za-z0-9]{36,}", "GitHub personal access token"),
    (r"\bghu_[A-Za-z0-9]{36,}", "GitHub user token"),
    (r"\bglpat-[A-Za-z0-9\-]{20,}", "GitLab personal access token"),
    (r"\bAIza[A-Za-z0-9_\-]{35}", "Google API key"),
    (r"\bAKIA[A-Z0-9]{16}", "AWS access key ID"),
    (r"\bxox[bprs]-[A-Za-z0-9\-]{10,}", "Slack token"),
    (r"-----BEGIN (?:RSA |EC )?PRIVATE KEY-----", "private key in content"),
]


def check_bash(data):
    """Check Bash commands for destructive ops and secret access."""
    cmd = data.get("tool_input", {}).get("command", "").strip()
    cmd_lower = cmd.lower()

    # === Substring blocklist ===
    blocked_substrings = [
        "rm -rf /",
        "rm -rf /*",
        "mkfs",
        "dd if=",
        "> /dev/sd",
        "chmod 777 /",
        ":(){ :|:& };:",
    ]

    for pattern in blocked_substrings:
        if pattern in cmd_lower:
            deny(f"matches '{pattern}'")

    # === Regex blocklist ===
    blocked_regex = [
        # Destructive filesystem
        (r"\bfind\b.*\s-delete\b", "find -delete"),
        (r"\bfind\b.*-exec\s+rm\b", "find -exec rm"),

        # Destructive git
        (r"\bgit\b.*\bpush\b.*(\s--force\b|\s-f\b)", "git push --force"),
        (r"\bgit\b.*\breset\s+--hard\b", "git reset --hard"),
        (r"\bgit\b.*\bclean\b.*\s-[a-zA-Z]*f", "git clean -f"),
        (r"\bgit\b.*\bcheckout\s+\.(?:\s|$)", "git checkout ."),
        (r"\bgit\b.*\brestore\s+\.(?:\s|$)", "git restore ."),
        (r"\bgit\b.*\bbranch\s+-D\b", "git branch -D"),
        (r"\bgit\b.*\bstash\s+(drop|clear)\b", "git stash drop/clear"),

        # Pipe to shell
        (r"\bcurl\b.*\|\s*\bbash\b", "curl pipe to bash"),
        (r"\bcurl\b.*\|\s*\bsh\b", "curl pipe to sh"),
        (r"\bwget\b.*\|\s*\bbash\b", "wget pipe to bash"),
        (r"\bwget\b.*\|\s*\bsh\b", "wget pipe to sh"),

        # Privilege escalation
        (r"\bsudo\b.*\brm\b", "sudo rm"),
        (r"\bsudo\b.*\bchmod\b", "sudo chmod"),
        (r"\bsudo\b.*\bchown\b", "sudo chown"),
    ]

    for pattern, label in blocked_regex:
        if re.search(pattern, cmd):
            deny(f"matches '{label}'")

    # === Secret access in commands ===
    for pattern, label in SECRET_PATTERNS:
        if re.search(pattern, cmd, re.IGNORECASE):
            deny(f"secret leak: {label}")


def check_file_write(data):
    """Check Write/Edit operations for sensitive file paths and secret values."""
    tool_input = data.get("tool_input", {})
    file_path = tool_input.get("file_path", "")

    # Block writes to sensitive files
    for pattern in SENSITIVE_FILES:
        if re.search(pattern, file_path):
            deny(f"writing to sensitive file: {file_path}")

    # Check content for secret-shaped values
    content = tool_input.get("content", "") or tool_input.get("new_string", "")
    if content:
        for pattern, label in SECRET_VALUE_PATTERNS:
            if re.search(pattern, content):
                deny(f"secret leak: {label}")


def main():
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        sys.exit(0)

    tool_name = data.get("tool_name", "")

    if tool_name == "Bash":
        check_bash(data)
    elif tool_name in ("Write", "Edit"):
        check_file_write(data)

    # Pass through
    sys.exit(0)


if __name__ == "__main__":
    main()

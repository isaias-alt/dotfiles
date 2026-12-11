#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE="${SYNC_AGENTS_SOURCE:-$SCRIPT_DIR/home/AGENTS.md}"
SKILLS_DIR="${SYNC_AGENTS_SKILLS_DIR:-$SCRIPT_DIR/home/skills}"
OPEN_MARKER="<!-- dotfiles:global -->"
CLOSE_MARKER="<!-- /dotfiles:global -->"

if [[ ! -f "$SOURCE" || ! -s "$SOURCE" ]]; then
  printf 'ERROR: source rules file not found or empty: %s\n' "$SOURCE" >&2
  exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

resolve_path() {
  local target="$1"
  local hops=0 dir link
  while [[ -L "$target" ]]; do
    hops=$((hops + 1))
    ((hops > 16)) && return 1
    dir="$(cd -P "$(dirname "$target")" 2>/dev/null && pwd -P)" || return 1
    link="$(readlink "$target")"
    if [[ "$link" == /* ]]; then
      target="$link"
    else
      target="$dir/$link"
    fi
  done
  [[ -e "$target" ]] || return 1
  dir="$(cd -P "$(dirname "$target")" 2>/dev/null && pwd -P)" || return 1
  printf '%s/%s\n' "$dir" "$(basename "$target")"
}

emit_block() {
  local payload="$1"
  printf '%s\n' "$OPEN_MARKER"
  cat "$payload"
  if [[ -s "$payload" ]] && [[ -n "$(tail -c 1 "$payload")" ]]; then
    printf '\n'
  fi
  printf '%s\n' "$CLOSE_MARKER"
}

write_atomic() {
  local target="$1" content_file="$2" label="$3"
  local dir tmp
  dir="$(dirname "$target")"
  mkdir -p "$dir"

  if [[ -L "$target" ]]; then
    printf 'ERROR: %s (%s) is a symlink; refusing to overwrite\n' "$label" "$target" >&2
    return 1
  fi

  if [[ -d "$target" ]]; then
    printf 'ERROR: %s (%s) is a directory; refusing to overwrite\n' "$label" "$target" >&2
    return 1
  fi

  if [[ -f "$target" ]] && cmp -s "$target" "$content_file"; then
    printf 'ok      %s (%s)\n' "$label" "$target"
    return 0
  fi

  if [[ -f "$target" && ! -w "$target" ]]; then
    printf 'ERROR: %s (%s) is not writable\n' "$label" "$target" >&2
    return 1
  fi

  tmp="$(mktemp "$dir/.sync-agents.XXXXXX")"
  if [[ -f "$target" ]]; then
    cp -p "$target" "$tmp" || {
      rm -f "$tmp"
      return 1
    }
  fi
  cat "$content_file" >"$tmp" || {
    rm -f "$tmp"
    return 1
  }
  mv -f "$tmp" "$target" || {
    rm -f "$tmp"
    return 1
  }
  printf 'updated %s (%s)\n' "$label" "$target"
}

sync_marked_file() {
  local target="$1" payload="$2" label="$3"
  local out="$WORK_DIR/rendered.md"

  if [[ -L "$target" ]]; then
    printf 'ERROR: %s (%s) is a symlink; refusing to overwrite\n' "$label" "$target" >&2
    return 1
  fi

  if [[ -d "$target" ]]; then
    printf 'ERROR: %s (%s) is a directory; refusing to overwrite\n' "$label" "$target" >&2
    return 1
  fi

  if [[ ! -s "$target" ]]; then
    emit_block "$payload" >"$out"
    write_atomic "$target" "$out" "$label"
    return $?
  fi

  local in_block=0 seen_block=0 line="" trimmed="" last_line=""
  : >"$out"

  while IFS= read -r line || [[ -n "$line" ]]; do
    trimmed="${line%$'\r'}"
    if [[ "$trimmed" == "$OPEN_MARKER" ]]; then
      if ((in_block == 1)); then
        printf 'ERROR: %s (%s) has nested/unclosed %s marker\n' "$label" "$target" "$OPEN_MARKER" >&2
        return 1
      fi
      in_block=1
      if ((seen_block == 0)); then
        emit_block "$payload" >>"$out"
        seen_block=1
      fi
    elif [[ "$trimmed" == "$CLOSE_MARKER" ]]; then
      if ((in_block == 0)); then
        printf 'ERROR: %s (%s) has orphan %s marker\n' "$label" "$target" "$CLOSE_MARKER" >&2
        return 1
      fi
      in_block=0
    elif ((in_block == 0)); then
      printf '%s\n' "$line" >>"$out"
      last_line="$trimmed"
    fi
  done <"$target"

  if ((in_block == 1)); then
    printf 'ERROR: %s (%s) has unclosed %s marker\n' "$label" "$target" "$OPEN_MARKER" >&2
    return 1
  fi

  if ((seen_block == 0)); then
    if [[ -n "$last_line" ]]; then
      printf '\n' >>"$out"
    fi
    emit_block "$payload" >>"$out"
  fi

  write_atomic "$target" "$out" "$label"
}

sync_file_or_same_target() {
  local src="$1" dst="$2" label="$3"
  local src_real dst_real
  src_real="$(resolve_path "$src" || true)"
  dst_real="$(resolve_path "$dst" || true)"
  if [[ -n "$src_real" && -n "$dst_real" && "$src_real" == "$dst_real" ]]; then
    printf 'ok      %s (%s -> %s)\n' "$label" "$dst" "$src"
    return 0
  fi
  write_atomic "$dst" "$src" "$label"
}

escape_double_quoted() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

parse_skill_file() {
  local src="$1" body_out="$2"
  local line trimmed in_fm=0 line_no=0 seen_body=0 val=""
  SKILL_DESC=""
  SKILL_USER_INVOCABLE=0
  : >"$body_out"

  while IFS= read -r line || [[ -n "$line" ]]; do
    line_no=$((line_no + 1))
    trimmed="${line%$'\r'}"
    if ((line_no == 1)) && [[ "$trimmed" == "---" ]]; then
      in_fm=1
      continue
    fi
    if ((in_fm == 1)); then
      if [[ "$trimmed" == "---" ]]; then
        in_fm=0
        continue
      fi
      if [[ "$trimmed" == description:* ]]; then
        val="${trimmed#description:}"
        val="${val#"${val%%[![:space:]]*}"}"
        val="${val%"${val##*[![:space:]]}"}"
        if [[ "$val" == \"*\" && ${#val} -ge 2 ]]; then
          val="${val#\"}"
          val="${val%\"}"
        elif [[ "$val" == \'*\' && ${#val} -ge 2 ]]; then
          val="${val#\'}"
          val="${val%\'}"
        fi
        SKILL_DESC="$val"
      elif [[ "$trimmed" == user-invocable:* ]]; then
        val="${trimmed#user-invocable:}"
        val="${val#"${val%%[![:space:]]*}"}"
        val="${val%"${val##*[![:space:]]}"}"
        if [[ "$val" == "true" ]]; then
          SKILL_USER_INVOCABLE=1
        fi
      fi
      continue
    fi
    if ((seen_body == 0)) && [[ -z "$trimmed" ]]; then
      continue
    fi
    seen_body=1
    printf '%s\n' "$trimmed" >>"$body_out"
  done <"$src"

  if ((in_fm == 1)); then
    printf 'ERROR: unclosed YAML frontmatter in %s\n' "$src" >&2
    return 1
  fi
  if [[ -z "$SKILL_DESC" ]]; then
    SKILL_DESC="Invoke skill"
  fi
}

render_md_command() {
  local skill_name="$1" desc="$2" body_file="$3" args_placeholder="$4" out_file="$5"
  local escaped_desc
  escaped_desc="$(escape_double_quoted "$desc")"
  {
    printf '%s\n' '---'
    printf 'description: "%s"\n' "$escaped_desc"
    printf '%s\n\n' '---'
    printf '<!-- Generated by dotfiles/sync-agents.sh from home/skills/%s/SKILL.md. Do not edit directly. -->\n\n' "$skill_name"
    cat "$body_file"
    printf '\nArguments: %s\n' "$args_placeholder"
  } >"$out_file"
}

render_toml_command() {
  local skill_name="$1" desc="$2" body_file="$3" out_file="$4"
  local escaped_desc body_text escaped_body
  escaped_desc="$(escape_double_quoted "$desc")"
  body_text="$(<"$body_file")"
  if [[ "$body_text" == *'"""'* ]]; then
    printf 'ERROR: skill body for %s contains triple quotes incompatible with TOML command\n' "$skill_name" >&2
    return 1
  fi
  escaped_body="${body_text//\\/\\\\}"
  {
    printf '# Generated by dotfiles/sync-agents.sh from home/skills/%s/SKILL.md. Do not edit directly.\n' "$skill_name"
    printf 'description = "%s"\n' "$escaped_desc"
    printf 'prompt = """\n'
    printf '%s\n\n' "$escaped_body"
    printf 'Arguments: {{args}}\n'
    printf '"""\n'
  } >"$out_file"
}

status=0
GEMINI_CLI_OK=0

# Claude Code (preserves gentle-ai marker blocks in ~/.claude/CLAUDE.md)
if [[ -d "$HOME/.claude" ]]; then
  sync_marked_file "$HOME/.claude/CLAUDE.md" "$SOURCE" "claude-code" || status=1
fi

# OpenCode (preserves gentle-ai marker blocks in ~/.config/opencode/AGENTS.md)
if [[ -d "$HOME/.config/opencode" ]]; then
  sync_marked_file "$HOME/.config/opencode/AGENTS.md" "$SOURCE" "opencode" || status=1
fi

# Codex (preserves gentle-ai marker blocks in $CODEX_HOME/AGENTS.md or ~/.codex/AGENTS.md)
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
if [[ -d "$CODEX_DIR" ]]; then
  sync_marked_file "$CODEX_DIR/AGENTS.md" "$SOURCE" "codex" || status=1
fi

# Antigravity (standalone rule outside gentle-ai-NN- namespace)
if [[ -d "$HOME/.gemini/config" ]]; then
  AGY_OUT="$WORK_DIR/antigravity.md"
  {
    printf '%s\n' '---'
    printf '%s\n' 'trigger: always_on'
    printf '%s\n' '---'
    printf '\n'
    printf '%s\n\n' '<!-- Generated by dotfiles/sync-agents.sh from home/AGENTS.md. Do not edit directly. -->'
    cat "$SOURCE"
    if [[ -s "$SOURCE" ]] && [[ -n "$(tail -c 1 "$SOURCE")" ]]; then
      printf '\n'
    fi
  } >"$AGY_OUT"
  write_atomic "$HOME/.gemini/config/rules/dotfiles-global.md" "$AGY_OUT" "antigravity" || status=1
fi

# Gemini CLI (import helper file from GEMINI.md so Antigravity does not load full rules twice)
if [[ -f "$HOME/.gemini/GEMINI.md" || -L "$HOME/.gemini/GEMINI.md" || -d "$HOME/.gemini/gentle-ai" ]]; then
  GEMINI_IMPORT="$WORK_DIR/gemini-import.md"
  printf '%s\n' '@./dotfiles-global.md' >"$GEMINI_IMPORT"
  if sync_marked_file "$HOME/.gemini/GEMINI.md" "$GEMINI_IMPORT" "gemini-cli (import)"; then
    GEMINI_HELPER="$WORK_DIR/gemini-helper.md"
    {
      printf '%s\n\n' '<!-- Generated by dotfiles/sync-agents.sh from home/AGENTS.md. Do not edit directly. -->'
      cat "$SOURCE"
      if [[ -s "$SOURCE" ]] && [[ -n "$(tail -c 1 "$SOURCE")" ]]; then
        printf '\n'
      fi
    } >"$GEMINI_HELPER"
    if write_atomic "$HOME/.gemini/dotfiles-global.md" "$GEMINI_HELPER" "gemini-cli (rules)"; then
      GEMINI_CLI_OK=1
    else
      status=1
    fi
  else
    status=1
  fi
fi

# Pi (home.nix symlinks ~/.pi/agent/AGENTS.md -> home/AGENTS.md; fallback to marked block if regular file)
if [[ -d "$HOME/.pi/agent" ]]; then
  PI_TARGET="$HOME/.pi/agent/AGENTS.md"
  if [[ -L "$PI_TARGET" ]]; then
    SOURCE_REAL="$(resolve_path "$SOURCE" || true)"
    PI_REAL="$(resolve_path "$PI_TARGET" || true)"
    if [[ -n "$SOURCE_REAL" && "$PI_REAL" == "$SOURCE_REAL" ]]; then
      printf 'ok      pi (%s -> %s)\n' "$PI_TARGET" "$SOURCE"
    else
      printf 'warn    pi (%s is a symlink not pointing to %s; run ./rebuild.sh to repoint)\n' "$PI_TARGET" "$SOURCE" >&2
    fi
  else
    sync_marked_file "$PI_TARGET" "$SOURCE" "pi" || status=1
  fi
fi

# Cross-agent skills (and native slash commands for user-invocable skills)
if [[ -d "$SKILLS_DIR" ]]; then
  for skill_dir in "$SKILLS_DIR"/*/; do
    [[ -d "$skill_dir" ]] || continue
    skill_src="${skill_dir}SKILL.md"
    [[ -f "$skill_src" ]] || continue
    skill_name="$(basename "$skill_dir")"
    openai_yaml="${skill_dir}agents/openai.yaml"
    skill_body="$WORK_DIR/skill-${skill_name}-body.md"

    if ! parse_skill_file "$skill_src" "$skill_body"; then
      status=1
      continue
    fi

    if ((SKILL_USER_INVOCABLE == 1)); then
      cmd_opencode="$WORK_DIR/cmd-${skill_name}-opencode.md"
      cmd_codex="$WORK_DIR/cmd-${skill_name}-codex.md"
      cmd_pi="$WORK_DIR/cmd-${skill_name}-pi.md"
      cmd_gemini="$WORK_DIR/cmd-${skill_name}-gemini.toml"
      render_md_command "$skill_name" "$SKILL_DESC" "$skill_body" '$ARGUMENTS' "$cmd_opencode"
      render_md_command "$skill_name" "$SKILL_DESC" "$skill_body" '$ARGUMENTS' "$cmd_codex"
      render_md_command "$skill_name" "$SKILL_DESC" "$skill_body" '$@' "$cmd_pi"
      if ! render_toml_command "$skill_name" "$SKILL_DESC" "$skill_body" "$cmd_gemini"; then
        status=1
        continue
      fi
    fi

    # Shared ~/.agents/skills (Agent Skills open standard)
    if [[ -d "$HOME/.agents" ]]; then
      sync_file_or_same_target "$skill_src" "$HOME/.agents/skills/$skill_name/SKILL.md" "agents-shared (skill: $skill_name)" || status=1
      if [[ -f "$openai_yaml" ]]; then
        sync_file_or_same_target "$openai_yaml" "$HOME/.agents/skills/$skill_name/agents/openai.yaml" "agents-shared (openai.yaml: $skill_name)" || status=1
      fi
    fi

    # Claude Code (skill is directly invocable as /<skill_name>)
    if [[ -d "$HOME/.claude" ]]; then
      sync_file_or_same_target "$skill_src" "$HOME/.claude/skills/$skill_name/SKILL.md" "claude-code (skill: $skill_name)" || status=1
    fi

    # OpenCode (skill + native /<skill_name> command)
    if [[ -d "$HOME/.config/opencode" ]]; then
      sync_file_or_same_target "$skill_src" "$HOME/.config/opencode/skills/$skill_name/SKILL.md" "opencode (skill: $skill_name)" || status=1
      if ((SKILL_USER_INVOCABLE == 1)); then
        write_atomic "$HOME/.config/opencode/commands/$skill_name.md" "$cmd_opencode" "opencode (command: $skill_name)" || status=1
      fi
    fi

    # Codex (skill + agents/openai.yaml + /prompts:<skill_name>)
    if [[ -d "$CODEX_DIR" ]]; then
      sync_file_or_same_target "$skill_src" "$CODEX_DIR/skills/$skill_name/SKILL.md" "codex (skill: $skill_name)" || status=1
      if [[ -f "$openai_yaml" ]]; then
        sync_file_or_same_target "$openai_yaml" "$CODEX_DIR/skills/$skill_name/agents/openai.yaml" "codex (openai.yaml: $skill_name)" || status=1
      fi
      if ((SKILL_USER_INVOCABLE == 1)); then
        write_atomic "$CODEX_DIR/prompts/$skill_name.md" "$cmd_codex" "codex (prompt: $skill_name)" || status=1
      fi
    fi

    # Antigravity (skills are directly invocable as /<skill_name>)
    if [[ -d "$HOME/.gemini/config" ]]; then
      sync_file_or_same_target "$skill_src" "$HOME/.gemini/config/skills/$skill_name/SKILL.md" "antigravity-config (skill: $skill_name)" || status=1
    fi
    if [[ -d "$HOME/.gemini/antigravity-cli" ]]; then
      sync_file_or_same_target "$skill_src" "$HOME/.gemini/antigravity-cli/skills/$skill_name/SKILL.md" "antigravity-cli (skill: $skill_name)" || status=1
    fi

    # Gemini CLI (skill + native /<skill_name> TOML command)
    if ((GEMINI_CLI_OK == 1)); then
      sync_file_or_same_target "$skill_src" "$HOME/.gemini/skills/$skill_name/SKILL.md" "gemini-cli (skill: $skill_name)" || status=1
      if ((SKILL_USER_INVOCABLE == 1)); then
        write_atomic "$HOME/.gemini/commands/$skill_name.toml" "$cmd_gemini" "gemini-cli (command: $skill_name)" || status=1
      fi
    fi

    # Pi (skill + native /<skill_name> prompt template)
    if [[ -d "$HOME/.pi/agent" ]]; then
      sync_file_or_same_target "$skill_src" "$HOME/.pi/agent/skills/$skill_name/SKILL.md" "pi (skill: $skill_name)" || status=1
      if ((SKILL_USER_INVOCABLE == 1)); then
        write_atomic "$HOME/.pi/agent/prompts/$skill_name.md" "$cmd_pi" "pi (prompt: $skill_name)" || status=1
      fi
    fi
  done
fi

exit "$status"

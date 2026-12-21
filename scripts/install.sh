#!/bin/sh
# humanize 실행 파일 + humanize-korean 스킬 설치 (mac · Linux). 사용자 폴더에만 쓴다(관리자 권한 없음).
set -eu
REPO=clazic/pes-humanize-releases
VER="${HUMANIZE_VERSION:-v0.1.3}"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) A=humanize-macos-arm64 ;;
  Darwin-x86_64) A=humanize-macos-x64 ;;
  *) echo "이 운영체제는 아직 지원하지 않아요: $(uname -s)-$(uname -m)" >&2; exit 1 ;;
esac
B="https://github.com/$REPO/releases/download/$VER"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
curl -fsSL --retry 3 -o "$T/$A" "$B/$A"
curl -fsSL --retry 3 -o "$T/SHA256SUMS" "$B/SHA256SUMS"
want=$(grep " $A\$" "$T/SHA256SUMS" | awk '{print $1}')
got=$(shasum -a 256 "$T/$A" | awk '{print $1}')
[ -n "$want" ] && [ "$want" = "$got" ] || { echo "내려받은 파일 확인값이 달라요" >&2; exit 1; }
mkdir -p "$HOME/.local/bin" "$HOME/.claude/skills/humanize-korean"
install -m 755 "$T/$A" "$HOME/.local/bin/humanize"
curl -fsSL --retry 3 -o "$HOME/.claude/skills/humanize-korean/SKILL.md" "$B/SKILL.md"
mkdir -p "$HOME/.claude/skills/humanize-korean/references"
R="https://raw.githubusercontent.com/$REPO/$VER/skills/humanize-korean/references"
for f in quick-rules.md ai-tell-taxonomy.md rewriting-playbook.md diagnosis-rules.md original-agent-humanize-monolith.md; do
  curl -fsSL --retry 3 -o "$HOME/.claude/skills/humanize-korean/references/$f" "$R/$f" || true
done
curl -fsSL --retry 3 -o "$HOME/.claude/skills/humanize-korean/LICENSE-im-not-ai.txt" "https://raw.githubusercontent.com/$REPO/$VER/LICENSE-im-not-ai.txt" || true
echo "humanize $VER → $HOME/.local/bin/humanize"

#!/bin/sh
. "$(dirname "$0")/robot.sh"
cd ~ || exit 1
mkdir -p .agents/skills .agents/agents .agents/commands

if [ -t 1 ]; then M='\033[38;5;115m' L='\033[38;5;183m' D='\033[2m' B='\033[1m' N='\033[0m'; else M= L= D= B= N=; fi
problems=0 changes=0 skill_count=0 prune=0
case "$1" in
  "") ;;
  --prune-langfuse) prune=1 ;;
  *) printf "option inconnue : %s\n" "$1" >&2; exit 1 ;;
esac
fail() { printf "  ${L}✗${N} %s\n" "$*"; problems=$((problems + 1)); }
show() { printf "  ${M}%s${N} %s\n" "$1" "$2"; }
note() { show "$1" "$2"; changes=$((changes + 1)); }

link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then fail "~/$2 est un vrai fichier/dossier : déplace son contenu dans ~/.agents puis supprime-le"; return; fi
  [ "$(readlink "$2")" = "$1" ] && return
  mkdir -p "$(dirname "$2")" && ln -sfn "$1" "$2" && note "+" "~/$2"
}

link_all() {
  link ../.agents/AGENTS.md     .claude/CLAUDE.md
  link ../.agents/agents        .claude/agents
  link ../.agents/commands      .claude/commands
  link ../.agents/AGENTS.md     .codex/AGENTS.md
  link ../../.agents/AGENTS.md  .pi/agent/AGENTS.md
  link ../../.agents/commands   .pi/agent/prompts
}

adopt_stray_skills() {
  for dir in .claude/skills/*/; do
    [ -d "$dir" ] || continue
    dir=${dir%/}; name=${dir##*/}
    [ -L "$dir" ] || [ "$name" = synced ] || [ -e ".agents/skills/$name" ] && continue
    mv "$dir" ".agents/skills/$name" && note "↩" "rapatrié : $name"
  done
}

check_skill() {
  name=$1; file=.agents/skills/$name/SKILL.md
  [ -f "$file" ] || { fail "skill $name : pas de SKILL.md"; return; }
  grep -q '^description:' "$file" || fail "skill $name : pas de 'description:' (ne se déclenchera pas)"
  grep -qFx "name: $name" "$file" || fail "skill $name : 'name:' absent ou différent du nom du dossier"
  for harness in .claude/skills .pi/agent/skills .codex/skills; do
    [ -e "$harness/$name" ] && [ ! -L "$harness/$name" ] && fail "skill $name : doublon dans ~/$harness/$name"
  done
}

link_skills() {
  for dir in .agents/skills/*/; do
    [ -d "$dir" ] || continue
    dir=${dir%/}; name=${dir##*/}
    skill_count=$((skill_count + 1))
    link "../../.agents/skills/$name" ".claude/skills/$name"
    check_skill "$name"
  done
}

remove_dead_skill_links() {
  for l in .claude/skills/*; do
    [ -L "$l" ] && [ ! -e "$l" ] && rm "$l" && note "−" "retiré : ~/$l"
  done
}

report_broken_links() {
  for l in .claude/CLAUDE.md .claude/agents .claude/commands .codex/AGENTS.md .pi/agent/AGENTS.md .pi/agent/prompts .claude/skills/*; do
    [ -L "$l" ] && [ ! -e "$l" ] && fail "lien cassé : ~/$l"
  done
}

langfuse_api() {
  curl -fsS -u "$LANGFUSE_PUBLIC_KEY:$LANGFUSE_SECRET_KEY" -X "$1" "$LANGFUSE_HOST/api/public/$2"
}

prune_langfuse() {
  stale=$(langfuse_api GET "skills?limit=100" | jq -r '.data[] | "\(.name) \(.latestVersion)"' | while read -r name latest; do
    [ -d ".agents/skills/$name" ] || echo "$name $latest"
  done)
  [ -n "$stale" ] || return 0
  printf "  ${L}skills absents en local :${N} %s\n" "$(echo "$stale" | cut -d' ' -f1 | tr '\n' ' ')"
  [ -t 0 ] || { fail "langfuse : prune refusé sans terminal interactif"; return; }
  printf "  supprimer de langfuse ? [o/N] "
  read -r answer
  case "$answer" in o|O|y|Y) ;; *) return ;; esac
  while read -r name latest; do
    version=1
    while [ "$version" -le "$latest" ]; do
      langfuse_api DELETE "skills/$name/versions/$version" >/dev/null 2>&1 || fail "langfuse : $name@$version non supprimé"
      version=$((version + 1))
    done
    show "−" "langfuse : $name"
  done <<EOF
$stale
EOF
}

push_langfuse() {
  [ -f .agents/.env ] && { set -a; . ./.agents/.env; set +a; }
  [ -n "$LANGFUSE_PUBLIC_KEY" ] && [ -n "$LANGFUSE_SECRET_KEY" ] || return 0
  if output=$(cd .agents && npx -y @langfuse/cli skills push skills --recursive 2>&1); then
    [ "$prune" = 1 ] && prune_langfuse
  else
    fail "langfuse : push échoué"
    printf '%s\n' "$output"
  fi
}

link_all
mkdir -p .claude/skills
adopt_stray_skills
link_skills
remove_dead_skill_links
report_broken_links
[ $problems = 0 ] && push_langfuse

if [ $problems = 0 ]; then
  robot_happy
  printf "  ${M}${B}vos harness sont synchronisés !${N}\n  ${D}$skill_count skill(s) · $changes changement(s)${N}\n\n"
else
  robot_sad
  printf "  ${L}${B}oups, $problems problème(s)${N}\n  ${D}corrige les ✗ ci-dessus puis relance${N}\n\n"
  exit 1
fi

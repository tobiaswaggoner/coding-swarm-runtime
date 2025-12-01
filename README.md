# Coding Swarm Runtime

Runtime-Umgebung für Coding Swarm Agents. Dieses Repository wird zur Laufzeit in jeden Agent-Container geklont und stellt System-Prompts, Skripte und Tools bereit.

## Warum ein separates Repo?

- **Keine Re-Deploys**: Änderungen an Prompts/Skripten erfordern keinen Docker-Build
- **Versionierung**: Stabile Releases via Tags/Branches
- **Flexibilität**: Verschiedene Projekte können verschiedene Runtime-Versionen nutzen

## Struktur

```
coding-swarm-runtime/
├── roles/                  # Rollenspezifische Konfiguration
│   ├── project-manager/    # System-Prompt + Capabilities für PM
│   ├── developer/          # System-Prompt + Conventions für Dev
│   └── reviewer/           # System-Prompt für Reviewer
│
├── scripts/                # Bash-Skripte für Agents
│   ├── common/             # Gemeinsame Utilities
│   ├── project-manager/    # PM-spezifische Skripte
│   └── developer/          # Developer-spezifische Skripte
│
├── templates/              # Vorlagen für .ai/ Dateien
│
├── prompts/                # Prompt-Bausteine
│   ├── context/            # Kontext-Templates
│   └── instructions/       # Aufgaben-Templates
│
└── tools/                  # TypeScript CLI-Tools
    └── src/
```

## Rollen

| Rolle | Addressee-Pattern | Beschreibung |
|-------|-------------------|--------------|
| `project-manager` | `project-mgr-*` | Plant, koordiniert, delegiert. Implementiert NIE selbst. |
| `developer` | `worker-*` | Implementiert Stories gemäß Akzeptanzkriterien. |
| `reviewer` | `worker-*` + task_type=REVIEW | Prüft Code auf Qualität und Konformität. |

## Konventionen

### Branch-Namensgebung

```
main
  └── feature/E{NNN}-{name}           # Epic-Branch
        └── story/E{NNN}-S{NNN}-{name} # Story-Branch
```

Beispiele:
- `feature/E001-snake-game`
- `story/E001-S001-initialize-next-app`
- `story/E001-S002-implement-game-loop`

### IDs

- **Epic-ID**: Vierstellig, `E001`, `E002`, ...
- **Story-ID**: Vierstellig, `S001`, `S002`, ...
- IDs sind pro Projekt fortlaufend

## Verwendung

Das Runtime-Repo wird automatisch vom Unified Agent geklont:

```bash
# Environment Variables
RUNTIME_REPO="https://github.com/tobiaswaggoner/coding-swarm-runtime"
RUNTIME_BRANCH="main"  # oder "v1", "v2" für stabile Versionen
```

## Lokale Entwicklung

```bash
# Skripte testen
export RUNTIME_DIR="$(pwd)"
./scripts/common/github-context.sh

# Tools bauen
cd tools
npm install
npm run build
```

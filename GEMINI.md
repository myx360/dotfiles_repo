# Dotfiles Repository Overview

This repository contains the shell and system configuration files (dotfiles) for Ellis Tite. It is designed to create a highly productive development environment using Zsh, Neovim, and various modern CLI tools.

## Key Technologies & Tools

- **Shell:** Zsh (with `starship` prompt and `zsh-autosuggestions`)
- **Editor:** Neovim (`nvim`)
- **Package Manager:** Homebrew
- **Navigation:** `zoxide` (smart `cd`), `fzf` (fuzzy finder)
- **Git Enhancements:** `delta` (syntax-highlighted diffs), custom `git tably` aliases for visual logs.
- **Containerization:** `podman` (aliased to `docker` and `d`)
- **Node Management:** `nvm`
- **Other Tools:** `lsd` (modern `ls`), `bat` (modern `cat`), `direnv`

## Directory Structure

- `.zshrc`: Main Zsh configuration. Sourced at startup.
- `.aliases.sh`: Common shell aliases.
- `.custom_commands.sh`: Specialized shell functions for workflow automation and remote server management.
- `.gitconfig`: Git configuration, user details, and advanced aliases.
- `.env.sh`: Environment variables (Note: This file should be managed carefully to avoid committing secrets).
- `.fzf_preview_funcs.sh`: Functions used for rich previews in `fzf`.
- `config/`: Directory for tool-specific configurations (e.g., `.fzf`, `.zoxide`).

## Usage & Environment Setup

The environment is initialized via `.zshrc`, which sources the other `.sh` files.

### Key Aliases (from `.aliases.sh`)

- `ls`: Aliased to `lsd -A`
- `vi`: Aliased to `nvim`
- `docker`/`d`/`p`: Aliased to `podman`
- `compose`: Aliased to `podman compose`
- `src`: Reloads shell configuration (`source ~/.aliases.sh && source ~/.custom_commands.sh && source ~/.env.sh`)
- `dotfiles`: Git command scoped to the dotfiles repository.

### Custom Commands (from `.custom_commands.sh`)

- **Remote Management:** Functions like `rpi4`, `rpi3`, and `zero1` for SSHing into specific Raspberry Pi devices.
- **Git Workflow:** 
    - `commit`: Automated commit message generation with JIRA integration and file edit lists.
    - `dotcommit`: Specialized commit for the dotfiles repository.
    - `co`/`cor`: Interactive branch checkout using `fzf`.
- **Project Navigation:** `repos` command for interactive directory switching within the `GITREPOS` path.
- **Development Helpers:** `venv` for activating Python virtual environments, `dbuild` for Podman builds.

## Development Conventions

1. **Podman First:** Use `podman` instead of `docker`. Most commands are aliased to ensure compatibility.
2. **Modern CLI Alternatives:** Prefer `lsd` over `ls`, `bat` over `cat`, and `nvim` over `vim`/`vi`.
3. **Interactive Workflows:** Leverage `fzf` for branch switching, repository navigation, and history searches.
4. **Git Logging:** Use `git lg` (mylog2) or `git thisBranch` for rich, table-based log views provided by the `tably` alias in `.gitconfig`.
5. **Path Management:** Custom paths for LM Studio, Codeium Windsurf, and GNU coreutils are prioritized in `.zshrc`.

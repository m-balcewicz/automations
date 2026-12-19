#!/usr/bin/make -f
# ===============================================
# Global Makefile for AUTOMATIONS
# Author: Martin Balcewicz
# Date: December 2026
# Description: Centralized build/test/verify tasks for development environment setup
# ===============================================

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

# Colors for output (real escape bytes so plain `echo` renders them on macOS/BSD)
ESC := $(shell printf '\033')
COLOR_RESET := $(ESC)[0m
COLOR_RED := $(ESC)[31m
COLOR_GREEN := $(ESC)[32m
COLOR_YELLOW := $(ESC)[33m
COLOR_BLUE := $(ESC)[34m
COLOR_PURPLE := $(ESC)[35m
COLOR_CYAN := $(ESC)[36m

# Directories
SCRIPT_DIR := $(shell pwd)
DATA_DIR := $(SCRIPT_DIR)/data
PERSONAL_DIR := $(SCRIPT_DIR)/personal
UTILS_DIR := $(SCRIPT_DIR)/utils

# Phony targets
.PHONY: help setup check verify clean test lint doctor list-tools tools-installed update bash-setup

# ===============================================
# Help target (default)
# ===============================================
help: ## Show this help message
	@echo ""
	@echo "$(COLOR_PURPLE)==================================================$(COLOR_RESET)"
	@echo "$(COLOR_PURPLE)     🚀 AUTOMATIONS - Makefile Targets$(COLOR_RESET)"
	@echo "$(COLOR_PURPLE)==================================================$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Setup & Installation:$(COLOR_RESET)"
	@echo "  $(COLOR_GREEN)make setup$(COLOR_RESET)        - Run complete setup (interactive menu)"
	@echo "  $(COLOR_GREEN)make personal$(COLOR_RESET)     - Setup personal environment only"
	@echo "  $(COLOR_GREEN)make zsh$(COLOR_RESET)          - Install/configure ZSH & Oh-My-Zsh"
	@echo "  $(COLOR_GREEN)make plugins$(COLOR_RESET)      - Install ZSH plugins"
	@echo "  $(COLOR_GREEN)make fonts$(COLOR_RESET)        - Install Nerd Fonts"
	@echo "  $(COLOR_GREEN)make neovim$(COLOR_RESET)       - Install Neovim"
	@echo "  $(COLOR_GREEN)make bash-setup$(COLOR_RESET)   - Install bash env for Linux HPC (e.g. JUSUF)"
	@echo ""
	@echo "$(COLOR_CYAN)Verification & Testing:$(COLOR_RESET)"
	@echo "  $(COLOR_GREEN)make check$(COLOR_RESET)        - Syntax-check all shell scripts"
	@echo "  $(COLOR_GREEN)make verify$(COLOR_RESET)       - Verify local installation matches repo"
	@echo "  $(COLOR_GREEN)make doctor$(COLOR_RESET)       - Diagnose ZSH configuration issues"
	@echo "  $(COLOR_GREEN)make test$(COLOR_RESET)         - Run personal setup validation"
	@echo ""
	@echo "$(COLOR_CYAN)Maintenance:$(COLOR_RESET)"
	@echo "  $(COLOR_GREEN)make update$(COLOR_RESET)       - Update Oh-My-Zsh & plugins"
	@echo "  $(COLOR_GREEN)make clean$(COLOR_RESET)        - Remove .broken and temporary files"
	@echo "  $(COLOR_GREEN)make lint$(COLOR_RESET)         - Check for common shell script issues"
	@echo ""
	@echo "$(COLOR_CYAN)Information:$(COLOR_RESET)"
	@echo "  $(COLOR_GREEN)make list-tools$(COLOR_RESET)   - List third-party tools referenced in scripts"
	@echo "  $(COLOR_GREEN)make tools-installed$(COLOR_RESET) - Check which third-party tools are on this machine"
	@echo "  $(COLOR_GREEN)make help$(COLOR_RESET)         - Show this help message"
	@echo ""
	@echo "$(COLOR_YELLOW)Quick Start:$(COLOR_RESET)"
	@echo "  1. Run $(COLOR_GREEN)make check$(COLOR_RESET) to verify scripts"
	@echo "  2. Run $(COLOR_GREEN)make verify$(COLOR_RESET) to check local installation"
	@echo "  3. Run $(COLOR_GREEN)make setup$(COLOR_RESET) for complete setup"
	@echo ""

# ===============================================
# Setup & Installation targets
# ===============================================
setup: ## Run complete setup (interactive menu)
	@echo "$(COLOR_BLUE)🚀 Starting complete setup...$(COLOR_RESET)"
	@cd $(SCRIPT_DIR) && ./setup.sh

personal: ## Setup personal environment only
	@echo "$(COLOR_BLUE)👤 Setting up personal environment...$(COLOR_RESET)"
	@cd $(PERSONAL_DIR) && ./setup_personal_env.sh

zsh: ## Install/configure ZSH & Oh-My-Zsh
	@echo "$(COLOR_BLUE)🐚 Installing ZSH & Oh-My-Zsh...$(COLOR_RESET)"
	@cd $(DATA_DIR) && ./install_oh_my_zsh.sh

plugins: ## Install ZSH plugins
	@echo "$(COLOR_BLUE)🔌 Installing ZSH plugins...$(COLOR_RESET)"
	@cd $(DATA_DIR) && ./install_zsh_plugins.sh

fonts: ## Install Nerd Fonts
	@echo "$(COLOR_BLUE)🔤 Installing Nerd Fonts...$(COLOR_RESET)"
	@cd $(DATA_DIR) && ./install_fonts.sh

neovim: ## Install Neovim
	@echo "$(COLOR_BLUE)✏️  Installing Neovim...$(COLOR_RESET)"
	@cd $(DATA_DIR) && ./install_neovim.sh

bash-setup: ## Install bash env for Linux HPC clusters (e.g. JUSUF)
	@echo "$(COLOR_BLUE)🐧 Installing bash environment for HPC...$(COLOR_RESET)"
	@cd $(DATA_DIR) && ./install_bash_env.sh
	@echo ""
	@echo "$(COLOR_GREEN)✅ Bash environment installed!$(COLOR_RESET)"
	@echo "Run: source ~/.bashrc  (or open a new shell)"
	@echo ""

# ===============================================
# Verification & Testing targets
# ===============================================
check: ## Syntax-check all shell scripts
	@echo "$(COLOR_BLUE)🔍 Syntax-checking all shell scripts...$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Bash scripts:$(COLOR_RESET)"
	@for f in setup.sh data/*.sh personal/*.sh utils/*.sh; do \
		if [ -f "$$f" ]; then \
			if bash -n "$$f" 2>&1; then \
				echo "  $(COLOR_GREEN)✓$(COLOR_RESET) $$f"; \
			else \
				echo "  $(COLOR_RED)✗$(COLOR_RESET) $$f"; \
				exit 1; \
			fi; \
		fi; \
	done
	@echo ""
	@echo "$(COLOR_CYAN)Zsh scripts:$(COLOR_RESET)"
	@for f in personal/aliases/*.zsh personal/zshrc personal/linux.zsh personal/configs/zshrc personal/configs/p10k.zsh; do \
		if [ -f "$$f" ]; then \
			if zsh -n "$$f" 2>&1; then \
				echo "  $(COLOR_GREEN)✓$(COLOR_RESET) $$f"; \
			else \
				echo "  $(COLOR_RED)✗$(COLOR_RESET) $$f"; \
				exit 1; \
			fi; \
		fi; \
	done
	@echo ""
	@echo "$(COLOR_GREEN)✅ All scripts passed syntax check!$(COLOR_RESET)"
	@echo ""

verify: ## Verify local installation matches repo
	@echo "$(COLOR_BLUE)🔍 Verifying local installation...$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Checking Oh-My-Zsh...$(COLOR_RESET)"
	@if [ -d "$$HOME/.oh-my-zsh" ]; then \
		echo "  $(COLOR_GREEN)✓$(COLOR_RESET) Oh-My-Zsh installed"; \
	else \
		echo "  $(COLOR_RED)✗$(COLOR_RESET) Oh-My-Zsh NOT installed"; \
	fi
	@echo ""
	@echo "$(COLOR_CYAN)Checking ZSH plugins...$(COLOR_RESET)"
	@for plugin in zsh-autosuggestions zsh-syntax-highlighting you-should-use zsh-completions; do \
		if [ -d "$$HOME/.oh-my-zsh/custom/plugins/$$plugin" ]; then \
			echo "  $(COLOR_GREEN)✓$(COLOR_RESET) $$plugin"; \
		else \
			echo "  $(COLOR_RED)✗$(COLOR_RESET) $$plugin NOT installed"; \
		fi; \
	done
	@echo ""
	@echo "$(COLOR_CYAN)Checking Powerlevel10k theme...$(COLOR_RESET)"
	@if [ -d "$$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ]; then \
		echo "  $(COLOR_GREEN)✓$(COLOR_RESET) Powerlevel10k installed"; \
	else \
		echo "  $(COLOR_RED)✗$(COLOR_RESET) Powerlevel10k NOT installed"; \
	fi
	@echo ""
	@echo "$(COLOR_CYAN)Checking personal configs...$(COLOR_RESET)"
	@if [ -f "$$HOME/.zshrc" ]; then \
		if diff -q $(PERSONAL_DIR)/configs/zshrc "$$HOME/.zshrc" >/dev/null 2>&1; then \
			echo "  $(COLOR_GREEN)✓$(COLOR_RESET) .zshrc matches repo"; \
		else \
			echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) .zshrc differs from repo (may have local customizations)"; \
		fi; \
	else \
		echo "  $(COLOR_RED)✗$(COLOR_RESET) .zshrc NOT found"; \
	fi
	@if [ -f "$$HOME/.p10k.zsh" ]; then \
		if diff -q $(PERSONAL_DIR)/configs/p10k.zsh "$$HOME/.p10k.zsh" >/dev/null 2>&1; then \
			echo "  $(COLOR_GREEN)✓$(COLOR_RESET) .p10k.zsh matches repo"; \
		else \
			echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) .p10k.zsh differs from repo"; \
		fi; \
	else \
		echo "  $(COLOR_RED)✗$(COLOR_RESET) .p10k.zsh NOT found"; \
	fi
	@echo ""
	@echo "$(COLOR_CYAN)Checking alias files...$(COLOR_RESET)"
	@for alias_file in system.zsh dev.zsh navigation.zsh remote.zsh python.zsh macos.zsh; do \
		if [ -f "$$HOME/.oh-my-zsh/custom/$$alias_file" ]; then \
			if diff -q $(PERSONAL_DIR)/aliases/$$alias_file "$$HOME/.oh-my-zsh/custom/$$alias_file" >/dev/null 2>&1; then \
				echo "  $(COLOR_GREEN)✓$(COLOR_RESET) $$alias_file matches repo"; \
			else \
				echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) $$alias_file differs from repo"; \
			fi; \
		else \
			echo "  $(COLOR_RED)✗$(COLOR_RESET) $$alias_file NOT installed"; \
		fi; \
	done
	@echo ""
	@echo "$(COLOR_CYAN)Checking fonts...$(COLOR_RESET)"
	@if [ "$$(uname)" = "Darwin" ]; then \
		if ls "$$HOME/Library/Fonts"/*JetBrainsMonoNLNerdFont*.ttf >/dev/null 2>&1; then \
			echo "  $(COLOR_GREEN)✓$(COLOR_RESET) JetBrains Mono Nerd Font installed"; \
		else \
			echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) JetBrains Mono Nerd Font NOT found"; \
		fi; \
	else \
		if ls "$$HOME/.local/share/fonts"/*JetBrainsMonoNLNerdFont*.ttf >/dev/null 2>&1; then \
			echo "  $(COLOR_GREEN)✓$(COLOR_RESET) JetBrains Mono Nerd Font installed"; \
		else \
			echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) JetBrains Mono Nerd Font NOT found"; \
		fi; \
	fi
	@echo ""
	@echo "$(COLOR_GREEN)✅ Verification complete!$(COLOR_RESET)"
	@echo ""

doctor: ## Diagnose ZSH configuration issues
	@echo "$(COLOR_BLUE)🏥 Running ZSH diagnostics...$(COLOR_RESET)"
	@echo ""
	@cd $(UTILS_DIR) && ./fix_zsh_diagnosis.sh

test: ## Run personal setup validation
	@echo "$(COLOR_BLUE)🧪 Running personal setup tests...$(COLOR_RESET)"
	@echo ""
	@cd $(UTILS_DIR) && ./test_personal_setup.sh

# ===============================================
# Maintenance targets
# ===============================================
update: ## Update Oh-My-Zsh & plugins
	@echo "$(COLOR_BLUE)🔄 Updating Oh-My-Zsh and plugins...$(COLOR_RESET)"
	@echo ""
	@if [ -d "$$HOME/.oh-my-zsh" ]; then \
		echo "$(COLOR_CYAN)Updating Oh-My-Zsh...$(COLOR_RESET)"; \
		cd "$$HOME/.oh-my-zsh" && git pull; \
	else \
		echo "$(COLOR_RED)✗$(COLOR_RESET) Oh-My-Zsh not installed"; \
	fi
	@echo ""
	@if [ -d "$$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions" ]; then \
		echo "$(COLOR_CYAN)Updating zsh-autosuggestions...$(COLOR_RESET)"; \
		cd "$$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions" && git pull; \
	fi
	@if [ -d "$$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" ]; then \
		echo "$(COLOR_CYAN)Updating zsh-syntax-highlighting...$(COLOR_RESET)"; \
		cd "$$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" && git pull; \
	fi
	@if [ -d "$$HOME/.oh-my-zsh/custom/plugins/you-should-use" ]; then \
		echo "$(COLOR_CYAN)Updating you-should-use...$(COLOR_RESET)"; \
		cd "$$HOME/.oh-my-zsh/custom/plugins/you-should-use" && git pull; \
	fi
	@if [ -d "$$HOME/.oh-my-zsh/custom/plugins/zsh-completions" ]; then \
		echo "$(COLOR_CYAN)Updating zsh-completions...$(COLOR_RESET)"; \
		cd "$$HOME/.oh-my-zsh/custom/plugins/zsh-completions" && git pull; \
	fi
	@if [ -d "$$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ]; then \
		echo "$(COLOR_CYAN)Updating Powerlevel10k...$(COLOR_RESET)"; \
		cd "$$HOME/.oh-my-zsh/custom/themes/powerlevel10k" && git pull; \
	fi
	@echo ""
	@echo "$(COLOR_GREEN)✅ Update complete!$(COLOR_RESET)"
	@echo ""

clean: ## Remove .broken and temporary files (with confirmation)
	@echo "$(COLOR_BLUE)🧹 Cleaning up temporary files...$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Files that would be removed:$(COLOR_RESET)"
	@find $(SCRIPT_DIR) -path $(SCRIPT_DIR)/.git -prune -o \( -name "*.broken" -o -name ".DS_Store" \) -type f -print | sed 's/^/  /'
	@echo ""
	@read -r -p "Remove these files? [y/N] " ans; \
	if [ "$$ans" = "y" ] || [ "$$ans" = "Y" ]; then \
		find $(SCRIPT_DIR) -path $(SCRIPT_DIR)/.git -prune -o \( -name "*.broken" -o -name ".DS_Store" \) -type f -exec rm -v {} \; ; \
		echo ""; \
		echo "$(COLOR_GREEN)✅ Cleanup complete!$(COLOR_RESET)"; \
	else \
		echo "Aborted. No files removed."; \
	fi
	@echo ""

lint: ## Check for common shell script issues
	@echo "$(COLOR_BLUE)🔍 Linting shell scripts...$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Checking for missing shebang...$(COLOR_RESET)"
	@for f in $(DATA_DIR)/*.sh $(PERSONAL_DIR)/*.sh $(UTILS_DIR)/*.sh; do \
		if [ -f "$$f" ]; then \
			if ! head -n1 "$$f" | grep -q "^#!"; then \
				echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) $$f missing shebang"; \
			fi; \
		fi; \
	done
	@echo ""
	@echo "$(COLOR_CYAN)Checking for UTILS vs utils case sensitivity...$(COLOR_RESET)"
	@if grep -r "UTILS/" $(DATA_DIR) $(PERSONAL_DIR) $(UTILS_DIR) 2>/dev/null | grep -v Binary >/dev/null; then \
		echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) Found references to 'UTILS/' (should be 'utils/' for Linux compatibility)"; \
		grep -rn "UTILS/" $(DATA_DIR) $(PERSONAL_DIR) $(UTILS_DIR) 2>/dev/null | grep -v Binary | sed 's/^/    /'; \
	else \
		echo "  $(COLOR_GREEN)✓$(COLOR_RESET) No case sensitivity issues"; \
	fi
	@echo ""
	@echo "$(COLOR_CYAN)Checking executable permissions...$(COLOR_RESET)"
	@for f in $(DATA_DIR)/*.sh $(PERSONAL_DIR)/*.sh $(UTILS_DIR)/*.sh; do \
		if [ -f "$$f" ] && [ ! -x "$$f" ]; then \
			echo "  $(COLOR_YELLOW)⚠$(COLOR_RESET) $$f is not executable"; \
		fi; \
	done
	@echo ""
	@echo "$(COLOR_GREEN)✅ Lint check complete!$(COLOR_RESET)"
	@echo ""

# ===============================================
# Information targets
# ===============================================
list-tools: ## List third-party tools referenced in scripts
	@echo "$(COLOR_PURPLE)==================================================$(COLOR_RESET)"
	@echo "$(COLOR_PURPLE)     📦 Third-Party Tools Referenced$(COLOR_RESET)"
	@echo "$(COLOR_PURPLE)==================================================$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Package Managers:$(COLOR_RESET)"
	@echo "  - Homebrew (macOS)"
	@echo "  - apt, yum, dnf, pacman (Linux)"
	@echo ""
	@echo "$(COLOR_CYAN)Shell & Framework:$(COLOR_RESET)"
	@echo "  - zsh (Z Shell)"
	@echo "  - Oh-My-Zsh (framework)"
	@echo "  - Powerlevel10k (theme)"
	@echo ""
	@echo "$(COLOR_CYAN)ZSH Plugins:$(COLOR_RESET)"
	@echo "  - zsh-autosuggestions"
	@echo "  - zsh-syntax-highlighting"
	@echo "  - you-should-use"
	@echo "  - zsh-completions"
	@echo ""
	@echo "$(COLOR_CYAN)Fonts:$(COLOR_RESET)"
	@echo "  - JetBrains Mono Nerd Font (v3.0.2)"
	@echo ""
	@echo "$(COLOR_CYAN)Development Tools:$(COLOR_RESET)"
	@echo "  - Neovim (editor)"
	@echo "  - tmux (terminal multiplexer - documented but not auto-installed)"
	@echo "  - git (version control)"
	@echo ""
	@echo "$(COLOR_CYAN)Utilities:$(COLOR_RESET)"
	@echo "  - lsd (ls command with icons - optional, aliases adapt if missing)"
	@echo "  - curl, wget (downloaders)"
	@echo ""
	@echo "$(COLOR_CYAN)Python/Conda:$(COLOR_RESET)"
	@echo "  - conda (environment manager - assumed installed)"
	@echo "  - python, python3, pip"
	@echo ""
	@echo "$(COLOR_CYAN)Remote Access:$(COLOR_RESET)"
	@echo "  - ssh, rsync, scp"
	@echo ""
	@echo "$(COLOR_CYAN)Build Tools (Linux):$(COLOR_RESET)"
	@echo "  - build-essential, gcc, make"
	@echo ""
	@echo "$(COLOR_GREEN)✅ List complete!$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_YELLOW)Note:$(COLOR_RESET) This is a static list from script analysis."
	@echo "Run $(COLOR_GREEN)make verify$(COLOR_RESET) to check what's actually installed on your system."
	@echo ""

tools-installed: ## Check which third-party tools are actually installed on this machine
	@echo "$(COLOR_PURPLE)==================================================$(COLOR_RESET)"
	@echo "$(COLOR_PURPLE)     🔍 Tools Actually Installed On This Machine$(COLOR_RESET)"
	@echo "$(COLOR_PURPLE)==================================================$(COLOR_RESET)"
	@echo ""
	@printf "  %-14s " "zsh:";        command -v zsh >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(zsh --version 2>/dev/null)" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@printf "  %-14s " "git:";        command -v git >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(git --version 2>/dev/null | head -1)" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@printf "  %-14s " "brew:";       command -v brew >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(brew --version 2>/dev/null | head -1)" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@printf "  %-14s " "oh-my-zsh:";  [ -d "$$HOME/.oh-my-zsh" ] && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$HOME/.oh-my-zsh" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@printf "  %-14s " "powerlevel10k:"; [ -d "$$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ] && echo "$(COLOR_GREEN)✓$(COLOR_RESET) installed" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@for plugin in zsh-autosuggestions zsh-syntax-highlighting you-should-use zsh-completions; do \
		printf "  %-14s " "$$plugin:"; \
		[ -d "$$HOME/.oh-my-zsh/custom/plugins/$$plugin" ] && echo "$(COLOR_GREEN)✓$(COLOR_RESET) installed" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"; \
	done
	@printf "  %-14s " "neovim:";     command -v nvim >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(nvim --version 2>/dev/null | head -1)" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@printf "  %-14s " "tmux:";       command -v tmux >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(tmux -V 2>/dev/null)" || echo "$(COLOR_YELLOW)– not installed (documented, optional)$(COLOR_RESET)"
	@printf "  %-14s " "lsd:";        command -v lsd >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(lsd --version 2>/dev/null | head -1)" || echo "$(COLOR_YELLOW)– not installed (aliases fall back to ls)$(COLOR_RESET)"
	@printf "  %-14s " "conda:";      command -v conda >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(conda --version 2>/dev/null)" || echo "$(COLOR_YELLOW)– not installed$(COLOR_RESET)"
	@printf "  %-14s " "python3:";    command -v python3 >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(python3 --version 2>/dev/null)" || echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"
	@printf "  %-14s " "node:";       command -v node >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(node --version 2>/dev/null)" || echo "$(COLOR_YELLOW)– not installed$(COLOR_RESET)"
	@printf "  %-14s " "docker:";     command -v docker >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(docker --version 2>/dev/null | head -1)" || echo "$(COLOR_YELLOW)– not installed$(COLOR_RESET)"
	@printf "  %-14s " "jq:";         command -v jq >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(jq --version 2>/dev/null)" || echo "$(COLOR_YELLOW)– not installed$(COLOR_RESET)"
	@printf "  %-14s " "ripgrep:";    command -v rg >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(rg --version 2>/dev/null | head -1)" || echo "$(COLOR_YELLOW)– not installed$(COLOR_RESET)"
	@printf "  %-14s " "gh:";         command -v gh >/dev/null 2>&1 && echo "$(COLOR_GREEN)✓$(COLOR_RESET) $$(gh --version 2>/dev/null | head -1)" || echo "$(COLOR_YELLOW)– not installed$(COLOR_RESET)"
	@printf "  %-14s " "nerd-fonts:"; \
		if ls "$$HOME/Library/Fonts"/*NerdFont*.ttf >/dev/null 2>&1 || ls "$$HOME/.local/share/fonts"/*NerdFont*.ttf >/dev/null 2>&1; then \
			echo "$(COLOR_GREEN)✓$(COLOR_RESET) installed"; \
		else \
			echo "$(COLOR_RED)✗ not installed$(COLOR_RESET)"; \
		fi
	@echo ""
	@echo "$(COLOR_GREEN)✅ Done!$(COLOR_RESET)"
	@echo ""

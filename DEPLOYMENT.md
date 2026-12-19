# 🚀 Deployment Guide

This guide provides step-by-step instructions for deploying the development environment automation suite on new systems.

## 📋 Prerequisites

### System Requirements
- **Operating System**: macOS, Linux (Ubuntu/Debian/CentOS/Fedora/Arch), or Synology NAS
- **Internet Connection**: Required for downloading components
- **Terminal Access**: Command-line interface access
- **User Permissions**: Ability to install software and modify shell configuration

### Pre-Installation Checklist
- [ ] Backup existing shell configurations (`.zshrc`, `.bashrc`, etc.)
- [ ] Ensure you have sudo/admin privileges if needed
- [ ] Check available disk space (minimum 500MB recommended)
- [ ] Verify internet connectivity for downloads
- [ ] On case-sensitive filesystems (most Linux setups): clone into a
      lowercase directory name — all scripts and git-tracked paths use
      lowercase `utils/` and `personal/`

### Third-Party Programs

Programs installed automatically by the scripts:

| Program | Installed via | Platform |
|---|---|---|
| Homebrew | `data/install_brew.sh` | macOS |
| zsh | `data/install_zsh.sh` | Linux (macOS ships zsh) |
| Oh-My-Zsh | curl installer | all |
| Powerlevel10k theme | git clone | all |
| zsh-autosuggestions, zsh-syntax-highlighting, you-should-use, zsh-completions | git clone | all |
| JetBrains Mono Nerd Font (v3.0.2) | GitHub release | all |
| Neovim | brew / apt / yum / dnf / pacman / AppImage | all |
| build-essential / "Development Tools", curl, file, git | system package manager | Linux |

Programs referenced by aliases or docs but **not** auto-installed (install manually if needed):
`tmux`, `lsd` (aliases fall back to plain `ls`), `conda`, `docker`, `kubectl`, `jq`, `ripgrep`, `gh`, `node/npm`, `ssh/rsync/scp`.

Tip: run `make tools-installed` after deployment to see which of these are present on the target machine.

## 🛠 Using the Makefile (Recommended)

A global `Makefile` provides a consistent entry point on every machine:

```bash
make            # or: make help  - show all available targets
```

| Target | Purpose |
|---|---|
| `make setup` | Complete interactive setup (same as `./setup.sh`) |
| `make personal` | Personal environment only |
| `make zsh` / `make plugins` / `make fonts` / `make neovim` | Individual components |
| `make bash-setup` | Bash environment for Linux HPC clusters (e.g. JUSUF) |
| `make check` | Syntax-check all shell scripts (bash + zsh) |
| `make verify` | Compare local installation against repo configs |
| `make tools-installed` | List third-party tools actually installed |
| `make doctor` / `make test` | Diagnostics and setup validation |
| `make update` | Update Oh-My-Zsh, plugins, and theme |
| `make lint` | Check for script issues (shebangs, paths, permissions) |
| `make clean` | Remove `.broken`/`.DS_Store` files (with confirmation) |

## 🎯 Deployment Methods

### Method 1: Git Clone (Recommended)
```bash
# Clone the repository
git clone <repository-url> ~/automations
cd ~/automations

# Make scripts executable
chmod +x setup.sh
chmod +x data/*.sh
chmod +x personal/*.sh
chmod +x utils/*.sh

# Run the setup
./setup.sh
```

### Method 2: Direct Download
```bash
# Download and extract the archive
wget <archive-url> -O automations.zip
unzip automations.zip
cd automations

# Make scripts executable
find . -name "*.sh" -exec chmod +x {} \;

# Run the setup
./setup.sh
```

### Method 3: Manual Transfer
```bash
# After transferring files via SCP, USB, etc.
cd /path/to/automations

# Ensure all scripts are executable
chmod +x setup.sh
chmod +x data/*.sh
chmod +x personal/*.sh
chmod +x utils/*.sh

# Run the setup
./setup.sh
```

## 🔧 Installation Options

### Complete Installation (New System)
For a fresh system or complete setup:

```bash
./setup.sh
# Select option 1: "Complete Development Environment Setup"
```

This will install:
- ZSH shell
- Oh-My-Zsh framework
- Powerlevel10k theme
- Essential plugins
- Nerd Fonts
- Neovim editor
- Personal configurations
- Custom aliases

### Personal Environment Only
If you already have ZSH and Oh-My-Zsh installed:

```bash
cd personal
./setup_personal_env.sh
```

This will install:
- Personal configurations
- Custom aliases
- SSH configurations
- Theme customizations

### Individual Component Installation
Install specific components as needed:

```bash
# Install Oh-My-Zsh framework
./data/install_oh_my_zsh.sh

# Install Powerlevel10k theme
./data/install_powerlevel10k.sh

# Install ZSH plugins
./data/install_zsh_plugins.sh

# Install Nerd Fonts
./data/install_fonts.sh

# Install Neovim
./data/install_neovim.sh
```

## 🌍 Platform-Specific Instructions

### macOS Deployment
```bash
# Ensure Xcode Command Line Tools are installed
xcode-select --install

# Run the automation
./setup.sh

# Homebrew will be automatically installed if needed
```

### Linux Deployment (Ubuntu/Debian)
```bash
# Update package list
sudo apt update

# Run the automation
./setup.sh

# Package manager will be automatically detected
```

### Linux Deployment (CentOS/RHEL/Fedora)
```bash
# Update package list
sudo yum update  # or dnf update for Fedora

# Run the automation
./setup.sh

# Package manager will be automatically detected
```

### Synology NAS Deployment
```bash
# SSH into your Synology NAS
ssh admin@your-nas-ip

# Navigate to a suitable directory
cd /volume1/homes/your-username

# Run the automation
./setup.sh

# Note: Some features may have limited functionality on DSM
```

### Linux HPC Cluster Deployment (bash-only, e.g. JUSUF at JSC)

HPC login nodes typically run **bash only** (no root, no shell changes).
The repo supports this via `personal/bash/`:

```bash
# 1. Clone the repo on the cluster
git clone https://github.com/m-balcewicz/AUTOMATIONS.git automations
cd automations

# 2. Install the bash environment (idempotent, backs up ~/.bashrc)
make bash-setup

# 3. Activate
source ~/.bashrc
```

What you get:
- **Same aliases** as the zsh setup (`gs`, `ll`, `goPROJECT`, `jstat`, ...)
  — the `personal/aliases/*.zsh` files are bash-compatible by design
- **p10k-style prompt** (`personal/bash/bash_prompt.sh`): same color palette,
  conda env + git branch segments, ❯ prompt char (red on error)
- **Conda auto-detection** from `$HOME/miniconda3` or `$HOME/opt/miniconda3`
  (install miniconda in `$HOME` — no root needed)

JUSUF-specific notes (see the
[JSC environment docs](https://apps.fz-juelich.de/jsc/hps/jusuf/environment.html)):
- Persistent settings belong in `~/.bashrc` / `~/.profile`
- **Default project activation**: put your project name (one line) in
  `~/.automations_project`, e.g.:
  ```bash
  echo "project-name" > ~/.automations_project
  ```
  The bashrc then runs `jutil env activate -p project-name` automatically
  on every login (skipped silently if `jutil` is not installed).
  Alternatively `export AUTOMATIONS_PROJECT=<name>` before sourcing.
- Activate/switch projects manually per session: `jutil env activate -p <project>`
- Use `$PROJECT`, `$SCRATCH`, `$DATA`, `$ARCHIVE` for storage paths
- The bashrc adds `goPROJECT`/`goSCRATCH`/`goDATA` shortcuts and
  `jstat`/`jcanc`/`jnodes` SLURM aliases

Manual alternative (without `make bash-setup`): append these lines to `~/.bashrc`:
```bash
export AUTOMATIONS_DIR="$HOME/automations"
source "$AUTOMATIONS_DIR/personal/bash/bashrc"
```

## 🔍 Post-Installation Verification

### Test Shell Environment
```bash
# Open a new terminal session or source the configuration
source ~/.zshrc

# Verify ZSH is active
echo $SHELL

# Test custom aliases
ll              # Should show detailed file listing
repos           # Should navigate to repositories directory
sysinfo         # Should display system information
```

### Verify Theme and Fonts
```bash
# Check Powerlevel10k theme is active
echo $ZSH_THEME

# Test special characters (should display correctly with Nerd Fonts)
echo "   "

# Verify git integration (in a git repository)
git status      # Should show enhanced git prompt
```

### Test Plugin Functionality
```bash
# Test autosuggestions (start typing a command you've used before)
# Should show gray text suggestion

# Test syntax highlighting (type a command)
# Should show green for valid commands, red for invalid

# Test you-should-use plugin
ls              # Should suggest using 'll' alias if available
```

## 🚨 Troubleshooting Deployment Issues

### Installation Fails
```bash
# Check for detailed troubleshooting
cat TROUBLESHOOTING.md

# Run diagnostic utility
./utils/fix_zsh_diagnosis.sh

# For Oh-My-Zsh issues
./utils/fix_ohmyzsh_reinstall.sh
```

### Permission Issues
```bash
# Fix script permissions
find . -name "*.sh" -exec chmod +x {} \;

# Fix directory permissions
chmod 755 data/ personal/ utils/
```

### Network Issues
```bash
# Test connectivity
ping github.com

# If GitHub raw content is blocked, test the specific URLs used:
#   https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh
#   https://github.com/romkatv/powerlevel10k.git
#   https://github.com/ryanoasis/nerd-fonts/releases/download/v3.0.2/JetBrainsMono.zip
```

## 🔄 Updating Existing Installation

### Update All Components
```bash
# Pull latest changes (if using git)
git pull

# Update Oh-My-Zsh, plugins, and Powerlevel10k in one step
make update

# Or re-run the interactive setup
./setup.sh
```

### Update Specific Components
```bash
# Update Oh-My-Zsh
$ZSH/tools/upgrade.sh

# Update Powerlevel10k
git -C ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k pull

# Update plugins
cd ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions && git pull
cd ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting && git pull
```

## 📦 Backup and Restore

### Create Backup Before Installation
```bash
# Backup existing configurations
mkdir ~/shell_backup_$(date +%Y%m%d)
cp ~/.zshrc ~/shell_backup_$(date +%Y%m%d)/ 2>/dev/null || true
cp ~/.bashrc ~/shell_backup_$(date +%Y%m%d)/ 2>/dev/null || true
cp -r ~/.oh-my-zsh ~/shell_backup_$(date +%Y%m%d)/ 2>/dev/null || true
```

### Restore Previous Configuration
```bash
# Restore from backup
cp ~/shell_backup_YYYYMMDD/.zshrc ~/
cp ~/shell_backup_YYYYMMDD/.bashrc ~/
cp -r ~/shell_backup_YYYYMMDD/.oh-my-zsh ~/

# Reload shell
source ~/.zshrc
```

## 🎯 Deployment Validation

### Automated Validation
```bash
# Compare the local installation against the repo (plugins, theme, configs, aliases, fonts)
make verify

# Syntax-check all scripts
make check

# List which third-party tools are actually installed
make tools-installed

# Run the validation script
./utils/test_personal_setup.sh
```

### Manual Validation Checklist
- [ ] ZSH is the default shell
- [ ] Oh-My-Zsh is installed and functioning
- [ ] Powerlevel10k theme is active and displaying correctly
- [ ] Plugins are loaded (autosuggestions, syntax highlighting)
- [ ] Custom aliases are available
- [ ] Nerd Fonts are displaying special characters
- [ ] Git integration is working in repositories
- [ ] Conda environment detection (if applicable)
- [ ] SSH configurations are in place

## 📈 Performance Optimization

### Shell Startup Time
```bash
# Measure shell startup time
time zsh -i -c exit

# If slow, check for issues
./utils/fix_zsh_diagnosis.sh
```

### Plugin Optimization
```bash
# Disable unused plugins in ~/.zshrc
# Remove plugins from the plugins array that you don't use

# Restart shell to apply changes
exec zsh
```

## 🔐 Security Considerations

### SSH Configuration
```bash
# Verify SSH configurations are secure
ls -la ~/.ssh/
chmod 600 ~/.ssh/id_* 2>/dev/null || true
chmod 644 ~/.ssh/*.pub 2>/dev/null || true
chmod 644 ~/.ssh/config 2>/dev/null || true
```

### File Permissions
```bash
# Ensure proper permissions on shell files
chmod 644 ~/.zshrc
chmod 644 ~/.p10k.zsh
chmod 755 ~/.oh-my-zsh
```

## 🎊 Deployment Complete

Your development environment automation is now successfully deployed! 

### Next Steps
1. **Customize**: Modify aliases and configurations in `personal/aliases/`
2. **Extend**: Add new tools to the `data/` directory
3. **Share**: Use this setup on additional systems
4. **Maintain**: Regularly update components using the update procedures

### Getting Help
- Check `TROUBLESHOOTING.md` for common issues
- Use the automated fix utilities in `utils/`
- Review the main `README.md` for detailed usage information

---

**Happy coding with your new development environment! 🚀**

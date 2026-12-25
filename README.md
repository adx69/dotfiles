# dotfiles

One terminal setup for my Mac and Ubuntu servers, managed with
[chezmoi](https://www.chezmoi.io/). The Mac is the source, and the `dots`
command sends the config to each server over SSH.

```
Mac (edit here) -- dots --> home, oracle, contabo
```

## What's inside

| File in repo | Installed as | Purpose |
|---|---|---|
| `dot_zshrc` | `~/.zshrc` | Shell, aliases, `dots` |
| `dot_tmux.conf` | `~/.tmux.conf` | tmux settings |
| `dot_config/starship.toml` | `~/.config/starship.toml` | Prompt, shows hostname over SSH |
| `dot_config/git/config` | `~/.config/git/config` | Git identity and defaults |
| `run_once_before_packages.sh` | not copied | Installs packages |

Tools: Zsh, Starship, tmux, fzf, zoxide, eza, bat, ripgrep,
zsh-autosuggestions, zsh-syntax-highlighting. The Mac also uses mise,
Atuin, Bun and Java 21.

## Daily use

```bash
zshrc         # edit the shared .zshrc on the Mac
dots          # update all servers
dots home     # update one server
```

Save changes to GitHub:

```bash
cd ~/.local/share/chezmoi
git add -A && git commit -m "Update dotfiles" && git push
```

Do not edit `~/.zshrc` on a server. The Mac version replaces it.
Settings for one machine go in `~/.zshrc.local`, which is never synced.

## Shortcuts

| Alias | Does |
|---|---|
| `ll` `la` `lt` | Detailed list, with hidden files, tree |
| `gs` `gl` | Git status, short log |
| `d` `dc` `dps` | docker, docker compose, docker ps |
| `dcu` `dcd` `dcl` `dcp` | Compose up, down, logs, pull |
| `ports` `myip` `df` | Open ports, public IP, disk space |
| `update` `reload` | Update packages, restart shell |
| `sc` `jf` | systemctl, follow system logs (servers) |
| `server` `oracle` `contabo` | SSH to that server (Mac) |

## Set up a new Mac

1. Install [Homebrew](https://brew.sh), then the tools:

   ```bash
   brew install chezmoi gh starship fzf zoxide eza bat ripgrep tmux mise atuin uv
   brew install --cask temurin@21
   curl -fsSL https://bun.sh/install | bash
   ```

2. Apply this repo:

   ```bash
   chezmoi init --apply adx69
   exec zsh
   ```

3. Install languages and sign in to GitHub:

   ```bash
   mise use -g node@lts python@3.13
   gh auth login
   ```

4. Create a new SSH key and add its public half to each server.
   Never copy private keys between machines.

   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/adx.key
   ```

5. Add each server to `~/.ssh/config`:

   ```
   Host home
       HostName SERVER_IP
       User adx
       IdentityFile ~/.ssh/adx.key
       IdentitiesOnly yes
       ServerAliveInterval 60
   ```

## Add a new Ubuntu server

1. Add it to `~/.ssh/config` and check that `ssh NAME` works.
2. Add NAME to the `hosts=(...)` list in `dots` (run `zshrc`).
3. Send the config and test it:

   ```bash
   dots NAME
   ssh -t NAME zsh
   ```

4. If it works, make Zsh the default shell:

   ```bash
   ssh -t NAME 'sudo chsh -s /usr/bin/zsh adx'
   ```

5. Optional: use Docker without sudo. This gives the user
   root-level control of the server.

   ```bash
   ssh -t NAME 'sudo usermod -aG docker adx'
   ```

## Troubleshooting

**A server cannot reach GitHub to install chezmoi.** Download it through
a server that can. Use `linux_arm64` for ARM servers:

```bash
ssh oracle 'curl -fsSL https://github.com/twpayne/chezmoi/releases/download/v2.75.0/chezmoi_2.75.0_linux_amd64.tar.gz' | ssh NAME 'mkdir -p ~/.local/bin && tar xz -C ~/.local/bin chezmoi'
```

**Preview changes before applying:** `chezmoi diff`

**Restore the shell config from before this setup**, where a backup exists:

```bash
cp ~/.zshrc.before-dots ~/.zshrc && exec zsh
```

**Go back to Bash on a server:** `sudo chsh -s /bin/bash adx`

## Rules

- This repo is public. No passwords, tokens, keys, `.env` files or server IPs.
- Check a file for secrets before running `chezmoi add` on it.
- Private or machine-specific settings go in `~/.zshrc.local`.

## Contact

ar6553@gmail.com

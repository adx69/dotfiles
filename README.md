# dotfiles

Everything needed to set up my Mac and Ubuntu servers, managed with
[chezmoi](https://www.chezmoi.io/). I edit on the Mac, and `dots` sends the
config to each server over SSH.

## New Mac

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b /tmp init --apply --use-builtin-git=true adx69
```

It asks for the Mac password and the SSH key passphrase, then installs
everything. Open a new terminal and sign in to GitHub:

```bash
gh auth login
```

## New or reset server

1. Add the server, or update its IP, in the SSH config:

   ```bash
   chezmoi edit --apply ~/.ssh/config
   ```

   ```
   Host NAME
       HostName SERVER_IP
       User adx
       IdentityFile ~/.ssh/adx.key
       IdentitiesOnly yes
       ServerAliveInterval 60
   ```

2. Open a new terminal and run one of these. The second word is the user the
   provider gave you, `ubuntu` if left out.

   ```bash
   dots new NAME                      # log in as ubuntu
   dots new NAME root                 # log in as root
   dots new NAME ubuntu ~/first.key   # log in with the provider's key
   ```

It creates the user, allows the SSH key, installs the tools and makes Zsh the
default shell. If Docker is already there, it works without sudo.

**Server gone for good?** Delete its block from the SSH config. `dots` and the
shortcuts read their server list from there, so nothing else needs changing.

## Daily use

| Command | Does |
|---|---|
| `zshrc` | Edit the shared `.zshrc` on the Mac |
| `dots` | Update all servers |
| `dots NAME` | Update one server |
| `dots console NAME` | Nerd Font on a server's attached screen |
| `oracle`, `contabo`, `homeserver` | SSH to that server (`server` is `homeserver`) |

Save changes to GitHub:

```bash
cd ~/.local/share/chezmoi
git add -A && git commit -m "Update dotfiles" && git push
```

Do not edit `~/.zshrc` on a server, because `dots` replaces it. Settings for
one machine go in `~/.zshrc.local`, which is never synced.

## Server screen font

For a server with a monitor attached. This shows the prompt icons properly on
that screen, turns the screen off after 30 idle seconds, and logs it out. SSH is
not affected. The size is 10 if left out.

```bash
dots console homeserver
dots console homeserver 14
```

Go back to the normal screen:

```bash
ssh -t homeserver 'sudo bash ~/console-font/undo.sh'
```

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

## Files

| File | Purpose |
|---|---|
| `dot_zshrc` | Shell, aliases, `dots` |
| `dot_tmux.conf` | tmux settings |
| `dot_config/` | Starship prompt and Git settings |
| `private_dot_ssh/` | SSH config and public key (Mac only) |
| `adx.key.age` | SSH private key, locked with a passphrase |
| `run_once_before_packages.sh.tmpl` | Installs tools |
| `run_once_after_ssh-key.sh.tmpl` | Unlocks the SSH key on a new Mac |
| `new-server.sh` | First login to a server, used by `dots new` |
| `console/` | Screen font and its scripts, used by `dots console` |

## SSH key

This repo is public. The private key is only here as `adx.key.age`. Never
commit `adx.key`, passwords, tokens or `.env` files.

Lock the key again, for example after replacing it:

```bash
chezmoi age encrypt --passphrase --output ~/.local/share/chezmoi/adx.key.age ~/.ssh/adx.key
```

Get the key back by hand:

```bash
(umask 077; chezmoi age decrypt --passphrase --output ~/.ssh/adx.key ~/.local/share/chezmoi/adx.key.age)
```

## Troubleshooting

**Preview changes:** `chezmoi diff`

**A server cannot reach GitHub to install chezmoi.** Download it through one
that can. Use `linux_arm64` for ARM servers:

```bash
ssh oracle 'curl -fsSL https://github.com/twpayne/chezmoi/releases/download/v2.75.0/chezmoi_2.75.0_linux_amd64.tar.gz' | ssh NAME 'mkdir -p ~/.local/bin && tar xz -C ~/.local/bin chezmoi'
```

**Docker was installed after setup:** `sudo usermod -aG docker adx`, then log in again.

**Go back to Bash on a server:** `sudo chsh -s /bin/bash adx`

## Contact

ar6553@gmail.com

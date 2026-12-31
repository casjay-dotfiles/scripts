# My custom scripts
  
## Automatic install

```shell
sudo git clone https://github.com/casjay-dotfiles/scripts "/usr/local/share/CasjaysDev/scripts" && \
sudo /usr/local/share/CasjaysDev/scripts/install.sh
```

## Automatic update

```shell
sudo systemmgr update scripts
```

Set output coloring with `--color auto|yes|no`; the `NO_COLOR` environment
variable disables colors.

`composemgr` adapts help separators to the terminal width and aligns resource
names and actions in plain Docker Compose progress output when supported.
`setupmgr update` updates only tools installed through setupmgr.
`setupmgr` also installs static Linux amd64/arm64 builds of aria2, Icecast,
IceS 0.x, and Tor from the binmgr repositories.
`gitadmin private migrate` imports GitHub repository data and available
metadata into Gitea/Forgejo; new imports are one-time copies, while existing
mirrors still sync. User profile updates require a Gitea administrator token.
`translate --to LANG` translates text to the required target language; the
source language defaults to English (`en`).
`acme-cli` dry-runs use the selected ACME server; with `--prod`, Certbot may
issue and discard a live certificate.

## Virtual machine cleanup

`virtmgr prune [instances|volumes|all]` removes libvirt VMs and/or storage
volumes. `incusmgr prune [instances|volumes|images|all]` removes Incus
resources. These prune commands run without a confirmation prompt; `all` can
delete VM disks, Incus volumes, and cached images. See each command's `--help`
for details.

## Manual install
  
requires:

```shell
sudo apt install git bash zsh fish python3-pip python3-setuptools net-tools fontconfig jq tf xclip curl wget dialog qalc rsync links html2text dict sudo ruby expect nethogs iftop iotop iperf locate pass python
```  

```shell
sudo yum install git bash zsh fish python3-pip python3-setuptools net-tools fontconfig jq tinyfugue xclip curl wget dialog qalc sudo
```  

```shell
sudo pacman -S git bash zsh fish python-pip python-setuptools net-tools fontconfig jq xclip curl wget dialog qalculate-gtk sudo
yay -S tinyfugue
```  

```shell
apk add ncurses util-linux pciutils usbutils coreutils binutils findutils grep iproute2 sudo
```

```shell
export PATH="$PATH:/usr/local/share/CasjaysDev/scripts/bin"
sudo git clone https://github.com/systemmgr/installer "/usr/local/share/CasjaysDev/scripts"
echo 'for f in /usr/local/share/CasjaysDev/scripts/completions/*.bash; do source "$f" >/dev/null 2>&1; done' | sudo tee -p "/etc/bash_completion.d/_my_scripts_completions.bash" >/dev/null
sudo ln -sf /usr/local/share/CasjaysDev/scripts /usr/local/share/CasjaysDev/installer
for f in $(ls /usr/local/share/CasjaysDev/scripts/bin/); do 
  sudo ln -sf /usr/local/share/CasjaysDev/scripts/bin/$f /usr/local/bin/$f
done
```

Manual update:  

```shell
sudo git -C /usr/local/share/CasjaysDev/scripts pull
```

To add a directory to the current shell's PATH manually, source
`/usr/local/bin/append_path` and then run `append_path /path/to/directory`.
  
  
<p align="center">
  <a href="https://github.com/dfmgr" target="_blank">dotfiles</a>  |
  <a href="https://github.com/fontmgr" target="_blank">fonts</a>  |  
  <a href="https://github.com/iconmgr" target="_blank">icons</a>  |  
  <a href="https://github.com/thememgr" target="_blank">themes</a>  |  
  <a href="https://github.com/wallpapermgr" target="_blank">wallpapers</a>  <br>
  <a href="https://github.com/devenvmgr" target="_blank">devenvmgr</a>  |
  <a href="https://github.com/dockermgr" target="_blank">dockermgr</a>  |
  <a href="https://github.com/pkmgr" target="_blank">pkmgr</a> |
  <a href="https://github.com/systemmgr" target="_blank">systemmgr</a> <br />
</p>  
  
  
<p align=center>
  <a href="https://github.com/casjay-dotfiles/scripts" target="_blank">scripts site</a><br /><br />
  <a href="https://wakatime.com/@casjay" target="_blank"><img alt="Wakatime" src="https://wakatime.com/badge/github/casjay-dotfiles/scripts.svg"><br> <br>
  <a href="https://travis-ci.com/casjay-dotfiles/scripts" target="_blank"><img alt="Travis-CI" src="https://travis-ci.com/casjay-dotfiles/scripts.svg?branch=master"><br> <br>
</p>  

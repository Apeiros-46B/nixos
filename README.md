# TODO

- document new machine zfs installation and config bootstrap
- designate one non-server machine for administrating keys, should be able to decrypt server secrets

# new machine setup

also login to tailscale and bring it up

## sops

- as `apeiros` user on desktop and `config` on server: create `~/.config/sops/age` mode `0700`, then `age-keygen -o ~/.config/sops/age/keys.txt`
- if setting up from installer, write key to `/mnt/home/USER/.config/sops/age/keys.txt` before first activation. after reboot, chown it back to USER (might be root)
- add new public key and yaml alias to .sops.yaml
- add same alias to recipient lists for `config/common/` and either `config/server/`, `config/desktop/`
- `sops updatekeys FILE` for each affected shared file from a machine that can already decrypt, and commit+sync before deploying new host

## server config checkout

- after first build from `/etc/nixos` creates the `config` user, generate deploy key:

```sh
config
install -d -m 0700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/nixos_deploy -C "$(hostname).nixos"
cat ~/.ssh/nixos_deploy.pub
```

- add pubkey [in deploy keys settings](https://github.com/Apeiros-46B/nixos/settings/keys) with write access
- clone over ssh and save key selection

```sh
git clone --recurse-submodules \
  --config "core.sshCommand=ssh -i $HOME/.ssh/nixos_deploy -o IdentitiesOnly=yes" \
  git@github.com:Apeiros-46B/nixos.git "$HOME/nixos"
```

- root `rebuild` might report dubious ownership, run `sudo -H git config --global --add safe.directory /home/config/nixos`.

# tmp age key root->user and rotate + migrate SOPS files

- keep old key (`/root/.config/sops/age/keys.txt`) until the migration done
- gen new key, owner=apeiros/config depending desktop/server

```sh
owner=apeiros
key="/home/$owner/.config/sops/age/keys.txt"
sudo -H -u "$owner" install -d -m 0700 "$(dirname "$key")"
sudo -H -u "$owner" age-keygen -o "$key"
sudo -H -u "$owner" age-keygen -y "$key"
```

- replace public recipient value in .sops.yaml, sync to all hosts
- run from repo root on each host (old key updates recipients, new key rotates file enc key):

```bash
case "$(hostname)" in
  acropolis) owner=apeiros; scopes=(hosts/acropolis) ;;
  atlas) owner=apeiros; scopes=(config/common config/desktop) ;;
  bastion) owner=config; scopes=(hosts/bastion) ;;
  *) exit 1 ;;
esac

sudo -v && find "${scopes[@]}" -type f -name Secrets.yaml -exec sh -eu -c '
  owner=$1
  shift
  for file do
    sudo -H env SOPS_AGE_KEY_FILE=/root/.config/sops/age/keys.txt sops updatekeys --yes "$file"
    sudo chown "$owner:$(id -gn "$owner")" "$file"
    sudo -H -u "$owner" sops rotate --in-place "$file"
    sudo -H -u "$owner" sops decrypt "$file" >/dev/null
  done
' sh "$owner" {} +
```

rotation for existing servers where config has no sudo, run from root term after syncing new .sops.yaml with matching config key

```bash
sudo -H bash -eu <<'BASH'
cd /home/config/nixos
runuser -u config -- test -r /home/config/.config/sops/age/keys.txt
find hosts/bastion -type f -name Secrets.yaml -exec sh -eu -c '
  old_key=/root/.config/sops/age/keys.txt
  new_key=/home/config/.config/sops/age/keys.txt
  for file do
    key=$old_key
    if SOPS_AGE_KEY_FILE="$new_key" sops decrypt "$file" >/dev/null 2>&1; then
      key=$new_key
    fi
    SOPS_AGE_KEY_FILE="$key" sops updatekeys --yes "$file"
    chown "config:$(id -gn config)" "$file"
    runuser -u config -- env SOPS_AGE_KEY_FILE="$new_key" sops rotate --in-place "$file"
    runuser -u config -- env SOPS_AGE_KEY_FILE="$new_key" sops decrypt "$file" >/dev/null
  done
' sh {} +
BASH
```

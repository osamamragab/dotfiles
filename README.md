# dotfiles

> NixOS system configurations.


## Hosts

| Name                                 | Type        | Arch         | Description                   |
| :----------------------------------- | :---------: | :----------: | :---------------------------- |
| [xlab](modules/hosts/xlab.nix)       | Workstation | x86_64-linux | Main workstation              |
| [boraiy](modules/hosts/boraiy.nix)   | Laptop      | x86_64-linux | Side laptop                   |
| [homie](modules/hosts/homie.nix)     | Server      | x86_64-linux | Poor man's homelab            |
| [nagda](modules/hosts/nagda.nix)     | Image       | x86_64-linux | Rescue and installation media |


## Usage

```shell
git clone https://github.com/osamamragab/dotfiles.git
cd dotfiles
nixos-rebuild switch --flake .#<host>
```

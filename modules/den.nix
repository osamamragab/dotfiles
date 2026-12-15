{
  inputs,
  lib,
  den,
  ...
}: let
  # https://den.denful.dev/guides/aspect-settings/
  settingsType = let
    inherit (lib) mkOption types;
    inherit (den.lib.aspects.fx.keyClassification) isStructuralKey;

    # Inside an aspect, keys named after a registered class or quirk are that
    # class's or quirk's data, never child aspects. This doesn't apply at the
    # root: the keys of den.aspects are always aspect names.
    reserved = k: (den.classes or {}) ? ${k} || (den.quirks or {}) ? ${k};
    skipKey = isRoot: k: isStructuralKey k || (!isRoot && reserved k);

    # A reserved key whose `settings` holds real option declarations is an aspect
    # named like a class or quirk: its settings would otherwise vanish, with only a
    # "does not exist" error at the definition.
    hasOptions = v:
      builtins.isAttrs v
      && (v._type or null == "option" || lib.any hasOptions (builtins.attrValues v));
    collides = isRoot: k: v:
      !isRoot && reserved k && builtins.isAttrs v && hasOptions (v.settings or {});

    # `settings` is either a bare attrset of options, or a module with
    # options / config / imports.
    reshape = raw:
      if raw ? options || raw ? config || raw ? imports
      then raw
      else {options = raw;};

    hasSettingsDeep = isRoot: node:
      builtins.isAttrs node
      && (node ? settings
        || lib.any (k: let
          v = node.${k} or null;
        in
          (!(skipKey isRoot k) && hasSettingsDeep false v) || collides isRoot k v)
        (builtins.attrNames node));

    # One submodule per aspect-tree node. A node can carry its own settings
    # and also be the parent of aspects that do.
    nodeModule = path: node: let
      isRoot = path == [];
      own = reshape (node.settings or {});
      children = lib.filterAttrs (k: v:
        (!(skipKey isRoot k) && builtins.isAttrs v && hasSettingsDeep false v)
        || collides isRoot k v)
      node;
    in {
      imports = own.imports or [];
      config = own.config or {};
      options =
        (own.options or {})
        // lib.mapAttrs (name: child:
          if collides isRoot name child
          then
            throw "den settings: aspect `${lib.concatStringsSep "." (path ++ [name])}` declares settings, but `${name}` is a registered ${
              if (den.quirks or {}) ? ${name}
              then "quirk"
              else "class"
            }, so den reads it as that data and its settings would be dropped. Rename the aspect or the ${
              if (den.quirks or {}) ? ${name}
              then "quirk"
              else "class"
            }."
          else
            mkOption {
              type = types.submodule (nodeModule (path ++ [name]) child);
              default = {};
              description = "Settings under ${name}";
            })
        children;
    };
  in
    types.submodule (nodeModule [] (den.aspects or {}));
in {
  imports = [inputs.den.flakeModule];

  den = {
    reservedKeys = ["settings"];
    default.includes = [
      den.batteries.self'
      den.batteries.inputs'
      den.batteries.hostname
      den.batteries.define-user
      den.aspects.roles.default
    ];
    schema = {
      host.imports = [
        {
          options.settings = lib.mkOption {
            type = settingsType;
            default = {};
            description = "Per-aspect typed host settings";
          };
        }
      ];
      user = {
        classes = lib.mkDefault ["homeManager"];
        includes = [den.batteries.host-aspects];
        imports = [
          {
            options.settings = lib.mkOption {
              type = settingsType;
              default = {};
              description = "Per-aspect typed user settings";
            };
          }
          {
            options.identity = lib.mkOption {
              type = lib.types.submodule ({config, ...}: {
                options = {
                  name = lib.mkOption {
                    type = lib.types.str;
                    default = config.name;
                    description = "User's full/display name";
                  };
                  email = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = let
                      primary = lib.filter (account: config.accounts.${account}.primary) (lib.attrNames config.accounts);
                    in
                      if primary == []
                      then null
                      else config.accounts.${builtins.head primary}.address;
                    description = "User's primary email address, taken from the account marked primary";
                  };
                  accounts = lib.mkOption {
                    type = lib.types.attrsOf (lib.types.submodule {
                      options = {
                        address = lib.mkOption {
                          type = lib.types.str;
                          description = "Email address; also the maildir name and the pass entry (`mail/<address>`)";
                        };
                        primary = lib.mkOption {
                          type = lib.types.bool;
                          default = false;
                          description = "Whether this is the default account, and the source of `identity.email`";
                        };
                        flavor = lib.mkOption {
                          type = lib.types.enum ["plain" "gmail.com"];
                          default = "plain";
                          description = "home-manager account flavor";
                        };
                      };
                    });
                    default = {};
                    description = "Email accounts, keyed by account name";
                  };
                  gpgKey = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "User's GPG key ID";
                  };
                  sshKey = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "User's SSH public key";
                  };
                };
              });
              default = {};
              description = "User identity information";
            };
          }
        ];
      };
    };
  };
}

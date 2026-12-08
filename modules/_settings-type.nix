# Settings type generator — copied from den's aspect-settings guide
# (docs/src/content/docs/guides/aspect-settings.mdx). Walks den.aspects and turns every
# aspect's `settings` declarations into one typed `host.settings` submodule.
# `_`-prefixed so import-tree skips it; imported by schema.nix.
{ den, lib }:
let
  inherit (lib) mkOption types;
  inherit (den.lib.aspects.fx.keyClassification) isStructuralKey;

  # Inside an aspect, keys named after a registered class or quirk are that
  # class's or quirk's data, never child aspects. This doesn't apply at the
  # root: the keys of den.aspects are always aspect names.
  reserved = key: (den.classes or { }) ? ${key} || (den.quirks or { }) ? ${key};
  skipKey = isRoot: key: isStructuralKey key || (!isRoot && reserved key);

  # A reserved key whose `settings` holds real option declarations is an aspect
  # named like a class or quirk: its settings would otherwise vanish, with only a
  # "does not exist" error at the definition.
  hasOptions =
    value:
    builtins.isAttrs value
    && (value._type or null == "option" || lib.any hasOptions (builtins.attrValues value));
  collides =
    isRoot: key: value:
    !isRoot && reserved key && builtins.isAttrs value && hasOptions (value.settings or { });

  # `settings` is either a bare attrset of options, or a module with
  # options / config / imports.
  reshape = raw: if raw ? options || raw ? config || raw ? imports then raw else { options = raw; };

  hasSettingsDeep =
    isRoot: node:
    builtins.isAttrs node
    && (
      node ? settings
      || lib.any (
        key:
        let
          value = node.${key} or null;
        in
        (!(skipKey isRoot key) && hasSettingsDeep false value) || collides isRoot key value
      ) (builtins.attrNames node)
    );

  kindOf = name: if (den.quirks or { }) ? ${name} then "quirk" else "class";

  # One submodule per aspect-tree node. A node can carry its own settings
  # and also be the parent of aspects that do.
  nodeModule =
    path: node:
    let
      isRoot = path == [ ];
      own = reshape (node.settings or { });
      children = lib.filterAttrs (
        key: value:
        (!(skipKey isRoot key) && builtins.isAttrs value && hasSettingsDeep false value)
        || collides isRoot key value
      ) node;
    in
    {
      imports = own.imports or [ ];
      config = own.config or { };
      options = lib.mergeAttrs (own.options or { }) (
        lib.mapAttrs (
          name: child:
          if collides isRoot name child then
            throw "den settings: aspect `${
              lib.concatStringsSep "." (path ++ [ name ])
            }` declares settings, but `${name}` is a registered ${kindOf name}, so den reads it as that data and its settings would be dropped. Rename the aspect or the ${kindOf name}."
          else
            mkOption {
              type = types.submodule (nodeModule (path ++ [ name ]) child);
              default = { };
              description = "Settings under ${name}";
            }
        ) children
      );
    };
in
types.submodule (nodeModule [ ] (den.aspects or { }))

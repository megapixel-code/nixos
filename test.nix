#!/usr/bin/env -S nix eval --impure --show-trace --file
let
  pkgs = import <nixpkgs> { };
  inherit (pkgs) lib;
  import-tree =
    let
      commit = "eb1b52eaecc57f7c136d07ae8a93e724dfecac46"; # version 3
    in
    import "${fetchTarball {
      url = "https://github.com/denful/import-tree/archive/${commit}.tar.gz";
      sha256 = "sha256-ljEMTXP/rH0tOvDzc9gzwww6KcHRPRnEHzd9lK48V7s=";
    }}";
in
true

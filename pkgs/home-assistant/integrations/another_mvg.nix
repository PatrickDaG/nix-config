{
  fetchFromGitHub,
  buildHomeAssistantComponent,
}:

let
  attrs = rec {
    owner = "Nisbo";
    domain = "another_mvg";
    version = "2.2.0.BETA.5";

    src = fetchFromGitHub {
      owner = "Nisbo";
      repo = "another_mvg";
      tag = "v${version}";
      hash = "sha256-zmq0S3zN7mJCk8sUIfdaZvtqTHXjqC4OFqHr9MgiOto=";
    };
  };
in
buildHomeAssistantComponent attrs
# Keep the version's source position in this file for nix-update.
// builtins.intersectAttrs { version = null; } attrs

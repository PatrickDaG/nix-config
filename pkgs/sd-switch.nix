{ rustPlatform, fetchFromGitea }:
rustPlatform.buildRustPackage {
  pname = "sd-switch";
  version = "0.6.3-pre";

  src = fetchFromGitea {
    domain = "forge.lel.lol";
    owner = "patrick";
    repo = "sd-switch";
    rev = "master";
    hash = "sha256-WzbFGbFCS0TQXRM09U0nUATpduQ+ZZF6D1uFD2UlnhA=";
  };
  cargoHash = "sha256-jclRF05eUAW/ggCmfZfWE6c4q25d/WGX0dad4rsP8vk=";
  meta.mainProgram = "sd-switch";
}

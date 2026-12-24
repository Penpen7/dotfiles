{ pkgs }:
let
  version = "2026.12.16";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "3ec9e272d3ece7deaa1170ffd962bea577cd5ed48ee26dcc1b7f7e821549824b";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "934b31d4a875680fc4e1c5fb18b7328912c37f96e91473371e51a1f7bf0a9494";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "884853a17131ca2ea2de6c418d5ac1c7307ac298203d18cb2e3444226ea297fc";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "93ceecf987ea3d09a4fc609ffca05e1d9ec2e368f2e6615c85003d9cb1bdc041";
      };
    }
    .${pkgs.stdenv.hostPlatform.system}
      or (throw "mise: unsupported system ${pkgs.stdenv.hostPlatform.system}");
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "mise";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${plat.asset}.tar.gz";
    inherit (plat) sha256;
  };

  # Linux ではダウンロードしたバイナリの interpreter を修正する。
  nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.autoPatchelfHook ];

  # ルートに LICENSE / README.md を置くと buildEnv で他パッケージと衝突するため、
  # bin と share のみ展開し、LICENSE は share/doc 配下へ移す。
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r ./bin ./share $out/
    install -Dm644 ./LICENSE $out/share/doc/mise/LICENSE
    runHook postInstall
  '';

  meta = {
    description = "dev tools, env vars, task runner (prebuilt binary)";
    homepage = "https://github.com/jdx/mise";
    mainProgram = "mise";
  };
}

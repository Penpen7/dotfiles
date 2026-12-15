{ pkgs }:
let
  version = "2026.12.9";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "e0a31271438508c2de0fa2318ee1005cc0f0ecefd2be02b294fd18d8f1e99986";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "1cf8b35379253eb3cc9a2a9f1d101674172e19baacbd9d9891ee3adb1b3410f2";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "0a67034e8e995a8b158c78dc947637d869668d6a2910ee9277536908574f96f4";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "3112ee794a9dcd23749df068b95acae96f4fb8380a0469f47aa7b2adcf8fac25";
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

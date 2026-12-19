{ pkgs }:
let
  version = "2026.12.12";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "18c6c6064fad8fb9c5c76f9c03f76c78e57aecbfd35d58cf1115bc5b69177188";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "03549601825c38a0d0f8c0f31dad8834db2ca8e0f74c32153da8cbcd0e6814c8";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "f01a98231de5a95604a3efd42b44151abef0017308a4da1caa513ed7551389dd";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "e589421648b4b5eaa805c4695141834577e6f71b353e8187711eb47257789fc2";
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

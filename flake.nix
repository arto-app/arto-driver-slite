{
  description = "An Arto extension that reads a Slite workspace";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    rust-overlay = {
      url = "git+https://github.com/oxalica/rust-overlay?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
    nix-github-release = {
      url = "github:lambdalisue/nix-github-release/v0.1.4";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
      crane,
      nix-github-release,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ (import rust-overlay) ];
        };
      rustFor = pkgs: pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          inherit (pkgs) lib;
          craneLib = (crane.mkLib pkgs).overrideToolchain rustFor;
          # The tag this flake was fetched at, from VERSION; see
          # github:lambdalisue/nix-github-release.
          version = nix-github-release.lib.version { inherit self; };
          build = {
            pname = "arto-driver-slite";
            # Cargo.toml's placeholder, so the dependency layer stays cached
            # across releases; the package itself is stamped with the version.
            version = "0.0.0";
            src = lib.fileset.toSource {
              root = ./.;
              fileset = lib.fileset.unions [
                ./Cargo.toml
                ./Cargo.lock
                ./src
                ./tests
                ./xtask
              ];
            };
            cargoExtraArgs = "--locked -p arto-driver-slite";
            strictDeps = true;
            buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.libiconv ];
            # The tests run in CI and with `just test`.
            doCheck = false;
          };
          arto-driver-slite = craneLib.buildPackage (
            nix-github-release.lib.stampCargo { inherit pkgs version; } (
              build
              // {
                cargoArtifacts = craneLib.buildDepsOnly build;
                meta.mainProgram = "arto-driver-slite";
              }
            )
          );
        in
        {
          inherit arto-driver-slite;
          default = arto-driver-slite;
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          rust = rustFor pkgs;
        in
        {
          default = pkgs.mkShell {
            packages = [
              rust
              pkgs.just
              pkgs.actionlint # `just workflows`
              pkgs.zizmor # `just workflows`
            ]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.libiconv ];
          };

          # Compile and link for macOS on Linux (`just build-macos`), the way
          # Arto compiles its own macOS app: against Apple's SDK, with lld,
          # which signs what it links for arm64 ad hoc.
          cross =
            let
              llvm = pkgs.llvmPackages;
              # The compiler without its Nix wrapper, which would add the
              # host's headers and libraries. Options from a configuration
              # file, as clang does not warn there of one a call has no use
              # for, such as the linker of a compile.
              clangConfig = pkgs.writeText "darwin-clang.cfg" ''
                --target=arm64-apple-darwin
                -resource-dir ${llvm.clang}/resource-root
                -fuse-ld=lld
                -B${llvm.lld}/bin
              '';
              clang = pkgs.writeShellScript "darwin-clang" ''
                exec ${llvm.clang-unwrapped}/bin/clang --config=${clangConfig} "$@"
              '';
            in
            pkgs.mkShell {
              packages = [
                (rust.override { targets = [ "aarch64-apple-darwin" ]; })
                llvm.llvm # `llvm-otool`, which the build workflow checks with
                pkgs.just
              ];
              CC_aarch64_apple_darwin = clang;
              AR_aarch64_apple_darwin = "${llvm.llvm}/bin/llvm-ar";
              RANLIB_aarch64_apple_darwin = "${llvm.llvm}/bin/llvm-ranlib";
              CARGO_TARGET_AARCH64_APPLE_DARWIN_LINKER = clang;
              SDKROOT = pkgs.runCommand "macos-sdk-26.1" { } ''
                mkdir -p "$out"
                tar -xJf ${
                  pkgs.fetchurl {
                    url = "https://github.com/joseluisq/macosx-sdks/releases/download/26.1/MacOSX26.1.sdk.tar.xz";
                    sha256 = "beee7212d265a6d2867d0236cc069314b38d5fb3486a6515734e76fa210c784c";
                  }
                } --strip-components=1 -C "$out"
              '';
            };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}

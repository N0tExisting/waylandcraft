{
  description = "waylandcraft nix flake";

  inputs = {
    systems.url = "github:nix-systems/default-linux";
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      rust-overlay,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        overlays = [ (import rust-overlay) ];

        pkgs = import nixpkgs { inherit system overlays; };

        lib = pkgs.lib;
        mkShell = pkgs.mkShell;
        stdenv = pkgs.stdenv;

        rust = pkgs.rust-bin.stable.latest.default;
        java-dev = pkgs.jdk25;
      in
      {
        devShells.default = mkShell rec {
          nativeBuildInputs = with pkgs; [
            # rust
            rust
            pkg-config

            # java
            java-dev
            gradle_9

            # for resvg / text rendering
            cmake

            # XWayland Support
            xwayland-satellite
          ];

          buildInputs = with pkgs; [
            # wayland / drm / input libs (smithay dependencies)
            wayland
            libxkbcommon
            libdrm
            libinput
            udev
            seatd
            mesa # egl/gbm

            # x11 libs (minecraft / glfw)
            libx11
            libxcursor
            libxrandr
            libxinerama
            libxi
            libxext
            libxxf86vm

            # opengl / rendering
            libGL
            vulkan-loader

            # audio (minecraft / openal)
            openal
            libpulseaudio
            alsa-lib
            flac

            # misc
            fontconfig
            freetype
            flite
          ];

          JAVA_HOME = "${java-dev}";
          LD_LIBRARY_PATH = lib.makeLibraryPath buildInputs;

          shellHook = ''
            echo "waylandcraft dev shell"
            echo "  rust: $(rustc --version)"
            echo "  java: $(java --version 2>&1 | head -1)"
            echo "  gradle: $(gradle --version 2>/dev/null | grep '^Gradle')"
          '';
        };
      }
    );
}

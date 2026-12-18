{
  description = "A Nix-flake-based Python development environment";
  nixConfig = {
    extra-substituters = [ "https://gfauredev.cachix.org" ];
    extra-trusted-public-keys = [
      "gfauredev.cachix.org-1:mGOZ5I0bDVatgwLhbuTasIiWpVjgCyMFjfIZEPjmQfM="
    ];
  };
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  # inputs.nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1"; # unstable Nixpkgs
  outputs =
    { self, ... }@inputs:
    let
      inherit (inputs.nixpkgs) lib;
      supportedSystems = [
        "x86_64-linux" # "aarch64-linux" "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import inputs.nixpkgs {
              inherit system;
              config.permittedInsecurePackages = [
                "python3.13-python-jose-3.5.0"
              ];
            };
          }
        );
      /*
        Change this value ({major}.{min}) to
        update the Python virtual-environment
        version. When you do this, make sure
        to delete the `.venv` directory to
        have the hook rebuild it for the new
        version, since it won't overwrite an
        existing one. After this, reload the
        development shell to rebuild it.
        You'll see a warning asking you to
        do this when version mismatches are
        present. For safety, removal should
        be a manual step, even if trivial.
      */
      version = "3.13";
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs, system }:
        let
          concatMajorMinor =
            v:
            lib.pipe v [
              lib.versions.splitVersion
              (lib.sublist 0 2)
              lib.concatStrings
            ];
          python = pkgs."python${concatMajorMinor version}";
          # Runtime libraries of the Cypress binary fetched by npm (frontend/)
          cypressLibs = lib.makeLibraryPath (
            with pkgs;
            [
              stdenv.cc.cc.lib
              zlib
              glib
              nss
              nspr
              dbus
              atk
              at-spi2-atk
              at-spi2-core
              cups
              libdrm
              libgbm
              libGL
              expat
              libxkbcommon
              gtk3
              pango
              cairo
              gdk-pixbuf
              freetype
              fontconfig
              alsa-lib
              systemd # libudev
              libnotify
              libx11
              libxcb
              libxcomposite
              libxdamage
              libxext
              libxfixes
              libxrandr
              libxrender
              libxi
              libxtst
              libxscrnsaver
              libxshmfence
            ]
          );
        in
        {
          default = pkgs.mkShellNoCC {
            venvDir = ".venv";
            postShellHook = ''
              venvVersionWarn() {
              	local venvVersion
              	venvVersion="$("$venvDir/bin/python" -c 'import platform; print(platform.python_version())')"
              	[[ "$venvVersion" == "${python.version}" ]] && return
              	cat <<EOF
              Warning: Python version mismatch: [$venvVersion (venv)] != [${python.version}]
                       Delete '$venvDir' and reload to rebuild for version ${python.version}
              EOF
              }
              venvVersionWarn

              # Cypress downloads a generic Linux (Electron) binary: give nix-ld the
              # shared libraries it needs (libgobject, nss, gtk3, X11…)
              export NIX_LD_LIBRARY_PATH="${cypressLibs}''${NIX_LD_LIBRARY_PATH:+:$NIX_LD_LIBRARY_PATH}"
            '';
            packages =
              with pkgs;
              [
                nodejs
                pnpm
              ]
              ++ [ self.formatter.${system} ]
              ++ (with python.pkgs; [
                venvShellHook
                fastapi
                uvicorn
                sqlalchemy
                pydantic
                pydantic-settings
                python-jose
                passlib
                bcrypt
                python-multipart
                bleach
                (pkgs.writeShellApplication {
                  name = "e2e";
                  text = "npx run cypress & disown";
                })
              ]);
          };
        }
      );
      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}

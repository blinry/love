{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      sdl3multiseat = pkgs.sdl3.overrideAttrs (old: {
        postPatch = ''
          substituteInPlace src/events/SDL_mouse.c --replace-fail "mouseID = SDL_GLOBAL_MOUSE_ID;" "//mouseID = SDL_GLOBAL_MOUSE_ID;"
        '';
      });
      nativeBuildInputs = with pkgs; [
        cmake
        pkg-config
      ];
      buildInputs = with pkgs; [
        sdl3multiseat
        libGLU
        libGL
        openal
        luajit
        freetype
        physfs
        libmodplug
        mpg123
        libvorbis
        libogg
        libtheora
        which
        libtool
        harfbuzz
      ];
    in
    {
      packages.${system} = {
        default = pkgs.stdenv.mkDerivation {
          name = "love";
          src = ./.;

          inherit nativeBuildInputs buildInputs;
        };
        sdl3 = sdl3multiseat;
      };
      devShells.${system}.default = pkgs.mkShell {
        packages = nativeBuildInputs ++ buildInputs;
      };
    };
}

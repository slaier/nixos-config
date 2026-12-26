final: prev:
let
  python = prev.python3.override {
    packageOverrides = pythonFinal: pythonPrev: {
      ffn = pythonFinal.callPackage ./ffn.nix { };
      hatch-cython = pythonFinal.callPackage ./hatch-cpython.nix { };
      bt = pythonFinal.callPackage ./bt.nix { };
    };
  };
in
{
  python3 = python;
  python3Packages = python.pkgs;
}

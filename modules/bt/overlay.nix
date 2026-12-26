final: prev:
let
  python = prev.python3.override {
    packageOverrides = pythonFinal: pythonPrev: {
      ffn = pythonFinal.callPackage ./ffn.nix { };
      hatch-cython = pythonFinal.callPackage ./hatch-cpython.nix { };
      mini-racer = pythonFinal.callPackage ./mini-racer.nix { };
      bt = pythonFinal.callPackage ./bt.nix { };
      akshare = pythonFinal.callPackage ./akshare.nix { };
    };
  };
in
{
  python3 = python;
  python3Packages = python.pkgs;
}

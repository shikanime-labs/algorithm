{
  dune_3,
  lib,
  ocaml,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "algorithm-ocaml";
  version = "0.1.0";

  src = lib.cleanSource ./.;

  nativeBuildInputs = [
    dune_3
    ocaml
  ];

  # The library has no public name, so dune has nothing to install.
  buildPhase = ''
    runHook preBuild
    dune build @check
    runHook postBuild
  '';
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    dune runtest
    runHook postCheck
  '';
  installPhase = "touch $out";
}

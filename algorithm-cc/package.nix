{
  cmake,
  gtest,
  lib,
  ninja,
  openssl,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "algorithm-cc";
  version = "0.1.0";

  src = lib.cleanSource ./.;

  nativeBuildInputs = [
    cmake
    ninja
  ];
  buildInputs = [ openssl ];
  checkInputs = [ gtest ];

  doCheck = true;
  installPhase = "touch $out";
}

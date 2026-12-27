{
  buildNpmPackage,
  importNpmLock,
  lib,
}:

buildNpmPackage {
  pname = "algorithm-javascript";
  version = "0.1.0";

  src = lib.cleanSource ./.;
  npmDeps = importNpmLock { npmRoot = ./.; };
  inherit (importNpmLock) npmConfigHook;

  dontNpmBuild = true;
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    npm run test -- --run
    runHook postCheck
  '';
  installPhase = "touch $out";
}

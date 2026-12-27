{
  beamPackages,
  lib,
}:

beamPackages.mixRelease {
  pname = "algorithm-elixir";
  version = "0.1.0";

  src = lib.cleanSource ./.;
  mixNixDeps = { };
  mixEnv = "test";

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    mix test --no-deps-check
    runHook postCheck
  '';
}

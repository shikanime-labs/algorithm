{
  lib,
  python3Packages,
}:

python3Packages.buildPythonPackage {
  pname = "algorithm";
  version = "0.1.0";
  pyproject = true;

  src = lib.cleanSource ./.;

  build-system = [ python3Packages.setuptools ];
  dependencies = with python3Packages; [
    jinja2
    jinja2-strcase
  ];
  nativeCheckInputs = [ python3Packages.pytestCheckHook ];
}

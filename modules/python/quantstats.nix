{
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  lib,
  matplotlib,
  numpy,
  pandas,
  scipy,
  python-dateutil,
  seaborn,
  tabulate,
  yfinance,
}:

buildPythonPackage rec {
  pname = "quantstats";
  version = "0.0.86";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ranaroussi";
    repo = "quantstats";
    rev = "v${version}";
    hash = "sha256-wk6SJkpOozCaPQl277HVRsRr9eNTHRGvdPowTJoj4kQ=";
  };

  build-system = [ hatchling ];

  dependencies = [
    python-dateutil
    matplotlib
    numpy
    pandas
    scipy
    seaborn
    tabulate
    yfinance
  ];

  pythonImportsCheck = [ "quantstats" ];

  meta = {
    description = "Portfolio analytics for quants";
    homepage = "https://github.com/ranaroussi/quantstats";
    license = lib.licenses.asl20;
  };
}

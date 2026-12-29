{
  lib,
  fetchFromGitHub,
  installShellFiles,
  jq,
  python3Packages,
}:
python3Packages.buildPythonApplication rec {
  pname = "bruvtab";
  version = "2.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pschmitt";
    repo = "bruvtab";
    tag = "v${version}";
    hash = "sha256-Wyt/v8+cwteZ8Vjr5V9b91ih9F8/y9KwcGVE+VitODY=";
  };

  build-system = with python3Packages; [
    setuptools
    wheel
  ];

  nativeBuildInputs = [
    installShellFiles
    jq
  ];

  dependencies = with python3Packages; [
    argcomplete
    flask
    psutil
    requests
    rich
    rich-argparse
    werkzeug
  ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    pytest-cov
  ];

  postInstall = ''
    mkdir -p $out/lib/mozilla/native-messaging-hosts

    jq --arg out "$out" '.path = "\($out)/bin/bruvtab_mediator"' \
      bruvtab/mediator/firefox_mediator.json \
      > $out/lib/mozilla/native-messaging-hosts/bruvtab_mediator.json

    local bashCompletion="$TMPDIR/bruvtab.bash"
    local zshCompletion="$TMPDIR/_bruvtab"
    ${python3Packages.argcomplete}/bin/register-python-argcomplete --shell bash bruvtab \
      > "$bashCompletion"
    ${python3Packages.argcomplete}/bin/register-python-argcomplete --shell zsh bruvtab \
      > "$zshCompletion"
    installShellCompletion --bash "$bashCompletion" --zsh "$zshCompletion"
  '';

  pythonImportsCheck = [
    "bruvtab"
  ];

  meta = {
    description = "Control your browser's tabs from the terminal";
    homepage = "https://github.com/pschmitt/bruvtab";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [DivitMittal];
    platforms = lib.platforms.unix;
    mainProgram = "bruvtab";
  };
}

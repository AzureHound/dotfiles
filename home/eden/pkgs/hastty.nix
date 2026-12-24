{
  pkgs,
  python3Packages ? pkgs.python3Packages,
}:

let
  patchScript = pkgs.writeText "patch-hastty.py" ''
    import py_compile
    from pathlib import Path

    p = Path("hastty/app.py")
    src = p.read_text()

    target_mount = "    async def on_mount(self) -> None:\n"
    assert target_mount in src
    src = src.replace(
        target_mount,
        target_mount + '        self.theme = "catppuccin-macchiato"\n',
        1,
    )

    target_table = 'table = DataTable(id=table_id, cursor_type="row", zebra_stripes=True)'
    assert target_table in src
    src = src.replace(
        target_table,
        'table = DataTable(id=table_id, cursor_type="row", zebra_stripes=False)',
        1,
    )

    target_css = '    DataTable { height: 1fr; }\n    """'
    assert target_css in src
    patch_css = """    DataTable { height: 1fr; background: #24273a !important; }
    Screen, TabbedContent, TabPane, ContentTabs { background: #24273a !important; }
    DataTable > .datatable--cursor, DataTable:focus > .datatable--cursor { background: #363a4f !important; color: #cad3f5 !important; }
    \"\"\""""
    src = src.replace(target_css, patch_css, 1)

    p.write_text(src)
    py_compile.compile(str(p), doraise=True)
  '';
in

python3Packages.buildPythonApplication {
  pname = "hastty";
  version = "0.1.5";

  src = pkgs.fetchFromGitHub {
    owner = "jmleclercq";
    repo = "hastty";
    rev = "v0.1.5";
    hash = "sha256-rzLHVXZLs5vvdyYnKcAQ13/Qiwid4fGkkUY9w+Cl3dg=";
  };

  pyproject = true;

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    aiohttp
    python-dotenv
    pyyaml
    textual
  ];

  postPatch = ''
    ${pkgs.python3}/bin/python3 ${patchScript}
  '';

  postInstall = ''
    ln -s $out/bin/hastty $out/bin/ha
  '';
}

"""Build and/or test a cache-free Godot folder. Only copy runtime sources.
Usage from project root: python checks/portable.py [--stage|--zip]
"""
from pathlib import Path
import argparse, hashlib, shutil, zipfile
ROOT=Path(__file__).resolve().parents[1]
QA=ROOT/"checks"/"journey"
PACKAGE=QA/"release"
STAGE=QA/"cold"/"ForestRPG"
def content():
    for name in ("project.godot","main.tscn","Play.cmd","PLAY.md"):
        p=ROOT/name
        if p.exists():yield p
    for folder in ("scenes","assets","scripts"):
        for path in sorted((ROOT/folder).rglob("*")):
            if not path.is_file() or "raw" in path.parts or "__pycache__" in path.parts:continue
            yield path
def stage():
    if STAGE.exists():raise SystemExit(f"Use an empty destination. Existing folder {STAGE} was left intact.")
    for path in content():
        out=STAGE/path.relative_to(ROOT)
        out.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(path,out)
    # The test scripts are ignored by Godot and excluded from the final ZIP.
    out=STAGE/"checks"
    (out/"journey").mkdir(parents=True)
    (out/".gdignore").touch()
    for path in (ROOT/"checks").glob("*.gd"):
        shutil.copy2(path,out/path.name)
    print("Clean folder",STAGE)
def package():
    PACKAGE.mkdir(exist_ok=True)
    file=PACKAGE/"ForestRPG-Godot.zip"
    if not STAGE.is_dir():raise SystemExit("Run cold validation first.")
    for path in content():
        if path.suffix in (".gd",".gdshader",".tscn",".godot",".tres",".glb",".wav",".ogg"):
            tested=STAGE/path.relative_to(ROOT)
            if not tested.is_file() or tested.read_bytes()!=path.read_bytes():
                raise SystemExit("Revalidate changed source "+str(path))
    with zipfile.ZipFile(file,"w",compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
        for path in content():z.write(path,"ForestRPG/"+path.relative_to(ROOT).as_posix())
    with zipfile.ZipFile(file) as z:
        assert z.testzip() is None
        names=z.namelist()
        assert not any("/assets/raw/" in name or "/.godot/" in name for name in names)
        assert "ForestRPG/project.godot" in names
        assert "ForestRPG/Play.cmd" in names
    print(file,len(names),hashlib.sha256(file.read_bytes()).hexdigest())
if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("--stage",action="store_true")
    cli.add_argument("--zip",action="store_true")
    cli.add_argument("--name",default="cold",help="Unused test folder under checks/journey")
    options=cli.parse_args()
    if not options.name.isalnum():raise SystemExit("Use a simple alphanumeric folder name")
    STAGE=QA/options.name/"ForestRPG"
    if options.stage:stage()
    if options.zip:package()

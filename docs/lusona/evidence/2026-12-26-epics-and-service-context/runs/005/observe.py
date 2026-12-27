"""Record a trial actor's command and the exact tool output it receives."""
import json, os, subprocess, sys
from pathlib import Path

env = dict(os.environ, PATH=str(Path.cwd().parents[1] / "bin"))
p = subprocess.run(sys.argv[1:], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
with (Path.cwd().parent / "observations.jsonl").open("a",encoding="utf-8") as stream:
    stream.write(json.dumps(dict(argv=sys.argv[1:],exit=p.returncode,
                                 output=p.stdout.decode("utf-8",errors="replace")),ensure_ascii=False)+"\n")
sys.stdout.buffer.write(p.stdout)
sys.exit(p.returncode)

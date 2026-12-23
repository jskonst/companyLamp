#!/usr/bin/env python3
"""Nominal geometry only: no material strength, slicing or fatigue claim."""
from pathlib import Path
import sys
import subprocess
from concurrent.futures import ThreadPoolExecutor
P=Path(__file__).resolve().parent
sys.path.insert(0,str(P.parents[1]))
from test_geometry import check_stl

def check(part,lift,empty,d=1.65):
    result=subprocess.run(["openscad","-D",f'PART="{part}"',"-D",f"LIFT={lift}","-D",f"DEFLECTION={d}","--export-format","asciistl","-o","-",str(P/"latch-a.scad")],capture_output=True)
    if empty:
        assert b"Current top level object is empty." in result.stderr and not result.stdout,(part,lift,result.stderr[-700:])
    else:
        assert result.returncode==0 and b"facet normal" in result.stdout,(part,lift,result.stderr[-700:])
    print(part,lift,d,"empty" if empty else "retaining contact",flush=True)

if __name__=="__main__":
    check_stl(P/"latch-cover-A.stl")
    cases=[("check-clear",0,True),("check-capture",.8,False),("check-slot",0,True)]
    cases += [("check-slot",0,True,d) for d in [.55,1.10]]
    cases += [("check-release",z,True) for z in [0,.8,1.5,2.9,4.2,5.8]]
    cases += [("check-shade",z,True) for z in [0,.8,2.9,5.8]]
    cases += [("check-shade",0,True,0)]
    with ThreadPoolExecutor(max_workers=2) as pool:
        list(pool.map(lambda c: check(*c),cases))

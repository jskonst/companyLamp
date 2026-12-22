#!/usr/bin/env python3
"""Check committed STL topology and nominal shade-fit geometry (requires openscad for fit)."""
import argparse
from collections import defaultdict
from pathlib import Path
import struct
import subprocess

ROOT = Path(__file__).resolve().parent

def check_stl(path, expected_dims=None):
    data = path.read_bytes()
    count = struct.unpack_from("<I", data, 80)[0]
    assert count > 0 and len(data) == 84 + 50 * count, path
    edge_faces = defaultdict(list)
    vertices = set()
    volume = 0.0
    for i in range(count):
        raw = struct.unpack_from("<12fH", data, 84 + i * 50)
        a,b,c = pts = [tuple(raw[j:j+3]) for j in (3,6,9)]
        assert len(set(pts)) == 3, (path, "degenerate triangle", i)
        vertices.update(pts)
        for u,v in zip(pts, pts[1:] + pts[:1]):
            edge_faces[tuple(sorted((u,v)))].append(i)
        volume += (a[0]*(b[1]*c[2]-b[2]*c[1]) + a[1]*(b[2]*c[0]-b[0]*c[2]) + a[2]*(b[0]*c[1]-b[1]*c[0]))/6
    adjacency = defaultdict(set)
    for ids in edge_faces.values():
        assert len(ids)==2, (path, "non-manifold edge")
        a,b = ids
        adjacency[a].add(b); adjacency[b].add(a)
    seen, todo = {0}, [0]
    while todo:
        for i in adjacency[todo.pop()]:
            if i not in seen:
                seen.add(i); todo.append(i)
    assert len(seen)==count and volume > 0, (path, "disconnected or nonpositive volume")
    dims = [max(v[j] for v in vertices)-min(v[j] for v in vertices) for j in range(3)]
    if expected_dims:
        assert all(abs(a-b)<0.05 for a,b in zip(dims,expected_dims)), (path,dims)
    print(path.name,count,"triangles; closed, one component; dimensions",dims)

def fit_check(part, expected_empty):
    # ASCII STL on stdout can represent an empty result without seeking.
    p = subprocess.run(["openscad","-D",f'PART="{part}"',"--export-format","asciistl","-o","-",str(ROOT/"scad/lamp.scad")],capture_output=True)
    if expected_empty:
        assert b"Current top level object is empty." in p.stderr and not p.stdout, (part,p.stderr)
    else:
        assert p.returncode==0 and b"facet normal" in p.stdout, (part,p.stderr)
    print(part, "empty" if expected_empty else "positive retaining contact")

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--fit",action="store_true",help="also run nominal shade/cover collision checks")
    args=parser.parse_args()
    for part, dims in [("base",[116,116,45]),("cover",[116,116,8.8]),
                       ("bottom",[116,116,3]),("latch-base",None),("latch-cover",None)]:
        check_stl(ROOT/"stl"/(part+".stl"),dims)
    if args.fit:
        fit_check("check-body-shade",True)
        fit_check("check-cover-shade",True)
        fit_check("check-capture",False)
        fit_check("check-body-cover",True)
        fit_check("check-latch-capture",False)
        fit_check("check-latch-release",True)
        fit_check("check-latch-insert",True)
        fit_check("check-shade-release",True)

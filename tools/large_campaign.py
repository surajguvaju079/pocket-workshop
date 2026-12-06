"""Append 100 larger-grid puzzles while preserving the first 200 stage definitions."""
import copy
import json
import random
from pathlib import Path
from expand_campaign import route, stage, direction, key
from harden_campaign import harden_levels

ROOT=Path(__file__).resolve().parents[1]
CHAPTERS=[
 ('Riverside Works','repairs','A bigger 7×7 workshop. Five pairs and room for clever bends.','Canal footbridge'),
 ('Orchard Terrace','flower','Explore 7×7 routes around machines and blocked tiles.','Orchard fruit cart'),
 ('Lakeside Studio','paint','The board grows to 8×8. Plan every connection.','Studio cabinet'),
 ('Lantern Promenade','calendar','Five long routes share an 8×8 workshop.','Clock kiosk'),
 ('Grand Conservatory','flower','Master spacious 8×8 puzzles and restore the final pavilion.','Glass pavilion'),
]
NAMES=['New space','Quiet corners','Along the banks','Room to turn','Gentle detour','Hidden passage','Careful curves','Craft rhythm','Shared space','Halfway home','Long connections','Around the blocks','Fine details','Five paths','Winding ways','Precision work','Last bends','Master links','Final touches','Grand restoration']

def make_stage(ident):
    rank=ident-201; chapter, local=divmod(rank,20)
    size=7 if chapter<2 else 8
    rng=random.Random(20261206+ident*41)
    base=[[6,7,7,7,8],[7,7,8,8,9],[8,8,9,9,10],[9,9,10,10,11],[9,10,10,11,11]][chapter]
    for attempt in range(500):
        lengths=base[:]; rng.shuffle(lengths)
        if local>=10: lengths[local%5]+=1
        walk=route(rng,sum(lengths)+4,size=size)
        if walk is None: continue
        paths=[]; cursor=0
        for length in lengths:
            paths.append(walk[cursor:cursor+length]);cursor+=length+1
        if all(any(direction(p[i-1],p[i])!=direction(p[i],p[i+1]) for i in range(1,len(p)-1)) for p in paths): break
    else: raise RuntimeError(f'Cannot build larger stage {ident}')
    recipes=[[] for _ in range(5)]
    if local>=4 or chapter in (1,3,4):
        for lane in range(5):
            if lane%2==local%2 or chapter>=3:
                recipes[lane]=[['cut'],['polish'],['paint']][(lane+local+chapter)%3]
            if chapter>=2 and local>=10 and lane%2==0:
                recipes[lane]=[['cut','polish'],['paint','polish']][(lane+local)%2]
    level=stage(ident,paths,recipes,NAMES[local],3 if local<4 else 4 if local<12 else 5,rng,size=size)
    level['district']=10+chapter
    for delivery in level['deliveries']: delivery['checkpoints']=[]
    occupied={cell for path in paths for cell in path}
    spare=[(x,y) for y in range(size) for x in range(size) if (x,y) not in occupied]
    rng.shuffle(spare)
    for cell in spare[:max(3,len(spare)//2)]: level['fixed'][key(cell)]={'kind':'obstacle'}
    harden_levels([level])
    return level

def extend_large(original):
    assert len(original)>=200
    levels=copy.deepcopy(original[:200])
    for ident in range(201,301):
        levels.append(make_stage(ident))
        if ident%20==0: print(f'Authored through {ident}',flush=True)
    assert levels[:200]==original[:200]
    assert len({json.dumps(l['fixed'],sort_keys=True) for l in levels})==300
    return levels

def main():
    path=ROOT/'data/levels.json';original=json.loads(path.read_text())
    levels=extend_large(original)
    path.write_text(json.dumps(levels,indent=2)+'\n')
    districts_path=ROOT/'data/districts.json';districts=json.loads(districts_path.read_text())[:10]
    districts.extend(dict(zip(('name','icon','description','project'),chapter)) for chapter in CHAPTERS)
    districts_path.write_text(json.dumps(districts,indent=2)+'\n')
    print('300 stages: original 200 unchanged, then 7×7 and 8×8 workshops.')

if __name__=='__main__': main()

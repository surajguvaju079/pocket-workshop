"""Add visible constraints until an independent route counter proves uniqueness."""
import copy
import json
from pathlib import Path
from route_solver import route_solutions, SearchLimit, STEPS

ROOT=Path(__file__).resolve().parents[1]

def reference_paths(level):
    paths=[]
    for delivery in level['deliveries']:
        cell=delivery['start']; path=[]
        while cell not in path:
            path.append(cell)
            tile=level['fixed'].get(cell,{})
            if tile.get('kind')=='bench': break
            d=tile.get('dir',level['solution'].get(cell))
            if d is None: raise ValueError(f'Broken reference {level["id"]}')
            x,y=map(int,cell.split(',')); dx,dy=STEPS[d]; cell=f'{x+dx},{y+dy}'
        else: raise ValueError('Reference loop')
        paths.append(path)
    return paths

def board_paths(level,board):
    temporary={**level,'solution':board}
    return reference_paths(temporary)

def harden(level):
    level['exact_inventory']=True
    level['rules_version']=1
    paths=reference_paths(level)
    occupied=set().union(*(set(p) for p in paths))
    free_paths=[[c for c in path if c not in level['fixed']] for path in paths]
    ident=level['id']
    for lane,(delivery,path,free) in enumerate(zip(level['deliveries'],paths,free_paths)):
        if 'checkpoints' not in delivery:
            count=0 if ident<=3 or ident in (21,61) else 1 if ident<=10 or ident<=25 and ident>=21 or ident in range(41,46) or ident in range(62,66) or ident in range(81,86) else 2
            indexes=sorted({min(len(free)-1,round((i+1)*(len(free)-1)/(count+1))) for i in range(count)}) if free else []
            delivery['checkpoints']=[free[i] for i in indexes]
        if ident>=26:
            machines=[c for c in path if level['fixed'].get(c,{}).get('kind') in ('cut','polish','paint')]
            for cell in machines if ident>=31 else machines[:1]:
                previous=path[path.index(cell)-1]
                x,y=map(int,cell.split(',')); px,py=map(int,previous.split(','))
                level['fixed'][cell]['entry_dir']=STEPS.index((x-px,y-py))
    for iteration in range(100):
        try:
            solutions,nodes=route_solutions(level)
        except SearchLimit:
            # Never infer uniqueness from timeout. Add a real clue, then search again.
            solutions=None
        if solutions is not None and len(solutions)==1:
            if solutions[0]!=level['solution']: raise ValueError(f'Reference excluded: {ident}')
            return
        if solutions==[]: raise ValueError(f'No solution: {ident}')
        alternate=next((s for s in solutions or [] if s!=level['solution']),None)
        alternatives=board_paths(level,alternate) if alternate is not None else None
        candidates=[]
        if ident>=4:
            for lane,(delivery,free) in enumerate(zip(level['deliveries'],free_paths)):
                checks=delivery['checkpoints']
                if len(checks)>=3: continue
                for cell in free:
                    if cell in checks: continue
                    proposed=sorted(checks+[cell],key=free.index)
                    if alternatives is None or [c for c in alternatives[lane] if c in proposed]!=proposed:
                        spacing=min((abs(free.index(cell)-free.index(c)) for c in checks),default=len(free))
                        candidates.append((-spacing,lane,free.index(cell),cell))
        if candidates:
            _,lane,_,cell=min(candidates)
            checks=level['deliveries'][lane]['checkpoints']; checks.append(cell); checks.sort(key=free_paths[lane].index)
            continue
        # One purposeful wall removes the witnessed detour, leaving other open tiles.
        detours=[c for path in alternatives or [] for c in path if c not in occupied and c not in level['fixed']]
        if detours:
            level['fixed'][detours[0]]={'kind':'obstacle'}
            continue
        # Rare same-cell reorderings need another ordered clue rather than a hidden rule.
        for lane,free in enumerate(free_paths):
            checks=level['deliveries'][lane]['checkpoints']
            remaining=[c for c in free if c not in checks]
            if ident>=4 and remaining:
                checks.append(remaining[0]); checks.sort(key=free.index)
                break
        else: raise ValueError(f'Cannot disambiguate stage {ident} with visible rules')
    raise ValueError(f'Authoring did not converge for {ident}')

def harden_levels(levels):
    for level in levels: harden(level)
    return levels

def main():
    path=ROOT/'data/levels.json'
    levels=json.loads(path.read_text())
    original=copy.deepcopy(levels)
    harden_levels(levels)
    path.write_text(json.dumps(levels,indent=2)+'\n')
    print('Proved exactly one route layout for every stage:',len(levels))
    print('New walls:',sum(len(l['fixed'])-len(o['fixed']) for l,o in zip(levels,original)))
    print('Maximum checkpoints per material:',max(len(d['checkpoints']) for l in levels for d in l['deliveries']))

if __name__=='__main__': main()

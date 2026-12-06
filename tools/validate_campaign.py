"""Fail unless every stage has exactly one legal layout under its visible rules."""
import argparse
import hashlib
import json
from pathlib import Path
from route_solver import route_solutions, MACHINES, SearchLimit

ROOT=Path(__file__).resolve().parents[1]

def validate_definition(level):
    size=level['size']; fixed=level['fixed']; checkpoints=set(); lanes=set()
    assert size in (6,7,8), 'Campaign boards must be 6×6, 7×7 or 8×8'
    assert level.get('exact_inventory') is True, 'Exact belt counts must be explicit'
    assert 0<level['inventory']<=size*size-len(fixed), 'Invalid belt budget'
    for cell,tile in fixed.items():
        x,y=map(int,cell.split(',')); assert 0<=x<size and 0<=y<size
        assert tile['kind'] in MACHINES|{'source','bench','obstacle'}
        if tile['kind'] in MACHINES|{'source'}: assert tile.get('dir') in range(4)
        if 'entry_dir' in tile: assert tile['kind'] in MACHINES and tile['entry_dir'] in range(4)
    assert 1 <= len(level['deliveries']) <= 5, 'Only one to five colour pairs are supported'
    assert {d['lane'] for d in level['deliveries']} == set(range(len(level['deliveries']))), 'Pair labels must be contiguous A through E'
    for delivery in level['deliveries']:
        lane=delivery['lane']; assert lane not in lanes; lanes.add(lane)
        assert fixed[delivery['start']]['kind']=='source' and fixed[delivery['start']]['lane']==lane
        assert sum(t['kind']=='bench' and t.get('lane')==lane for t in fixed.values())==1
        assert all(kind in MACHINES for kind in delivery['recipe'])
        for cell in delivery.get('checkpoints',[]):
            x,y=map(int,cell.split(',')); assert 0<=x<size and 0<=y<size
            assert cell not in fixed and cell not in checkpoints
            checkpoints.add(cell)

def validate(levels):
    report=[]
    for level in levels:
        validate_definition(level)
        solutions,nodes=route_solutions(level)
        if len(solutions)!=1: raise ValueError(f'Stage {level["id"]}: {len(solutions)} solutions (2 means at least two)')
        if solutions[0]!=level['solution']: raise ValueError(f'Stage {level["id"]}: reference is not the unique legal layout')
        visible={k:v for k,v in level.items() if k!='solution'}
        report.append(dict(stage=level['id'],solutions=1,exhaustive=True,search_nodes=nodes,checkpoints=sum(len(d.get('checkpoints',[])) for d in level['deliveries']),machine_entrances=sum('entry_dir' in t for t in level['fixed'].values()),visible_rules_sha256=hashlib.sha256(json.dumps(visible,sort_keys=True).encode()).hexdigest()))
    return dict(method='Exhaustive disjoint-route enumeration, capped at two; any search limit fails validation.',stages=len(report),results=report)

def main():
    parser=argparse.ArgumentParser(); parser.add_argument('--report',type=Path)
    args=parser.parse_args()
    try:
        report=validate(json.loads((ROOT/'data/levels.json').read_text()))
    except (AssertionError,ValueError,SearchLimit) as error:
        raise SystemExit(f'Campaign validation FAILED: {error}')
    if args.report: args.report.write_text(json.dumps(report,indent=2)+'\n')
    print(f'Unique-route validation: {report["stages"]} stages, exactly one legal layout each.')
    print('Total search nodes:',sum(row['search_nodes'] for row in report['results']))

if __name__=='__main__': main()

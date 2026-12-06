"""Reproduce the expansion, then add and verify visible unique-route constraints."""
import json
import random
from pathlib import Path
from harden_campaign import harden_levels

ROOT = Path(__file__).resolve().parents[1]
DIRECTIONS = [(0, -1), (1, 0), (0, 1), (-1, 0)]
EDGE = [(x, y) for y in range(6) for x in range(6) if x in (0, 5) or y in (0, 5)]

def key(cell):
    return f'{cell[0]},{cell[1]}'

def direction(a, b):
    return DIRECTIONS.index((b[0]-a[0], b[1]-a[1]))

def route(rng, length, forbidden=frozenset(), size=6):
    """Bounded DFS; require multiple bends and boundary source/bench endpoints."""
    for _ in range(200):
        edge = EDGE if size==6 else [(x,y) for y in range(size) for x in range(size) if x in (0,size-1) or y in (0,size-1)]
        available = [p for p in edge if p not in forbidden]
        if not available:
            break
        start = rng.choice(available)
        budget = [5000]
        def walk(path, seen):
            budget[0] -= 1
            if budget[0] <= 0:
                return None
            if len(path) == length:
                bends = sum(direction(path[i-1], path[i]) != direction(path[i], path[i+1]) for i in range(1, len(path)-1))
                return path if path[-1] in edge and bends >= 2 else None
            neighbors = [(path[-1][0]+dx, path[-1][1]+dy) for dx, dy in DIRECTIONS]
            rng.shuffle(neighbors)
            for nxt in neighbors:
                if 0 <= nxt[0] < size and 0 <= nxt[1] < size and nxt not in seen and nxt not in forbidden:
                    result = walk(path+[nxt], seen | {nxt})
                    if result:
                        return result
            return None
        found = walk([start], {start})
        if found:
            return found
    return None

def stage(stage_id, paths, recipes, name, difficulty, rng, size=6):
    fixed, solution, deliveries = {}, {}, []
    for lane, (path, recipe) in enumerate(zip(paths, recipes)):
        fixed[key(path[0])] = dict(kind='source', dir=direction(path[0],path[1]), lane=lane)
        fixed[key(path[-1])] = dict(kind='bench', lane=lane)
        # Spread processing steps along the route rather than clustering exits.
        indexes = [round((i+1)*(len(path)-2)/(len(recipe)+1)) for i in range(len(recipe))]
        for i, cell in enumerate(path[1:-1], 1):
            if i in indexes:
                fixed[key(cell)] = dict(kind=recipe[indexes.index(i)], dir=direction(cell,path[i+1]), lane=lane)
            else:
                solution[key(cell)] = direction(cell,path[i+1])
        deliveries.append(dict(start=key(path[0]), recipe=recipe, lane=lane))
    occupied = {cell for path in paths for cell in path}
    for y in range(size):
        for x in range(size):
            if (x,y) not in occupied and rng.random() < .35:
                fixed[key((x,y))] = dict(kind='obstacle')
    return dict(id=stage_id, district=3 if stage_id<=80 else 4, name=name, size=size, fixed=fixed, solution=solution, inventory=len(solution), deliveries=deliveries, difficulty=difficulty)

def main():
    rng = random.Random(20261203)
    original = json.loads((ROOT/'data/levels.json').read_text())[:60]
    levels = original[:]
    names = ['Studio radio','Colorful shelf','Keepsake box','Studio easel','Toy chest','Picture frame','Painted cabinet','Record player','Color wheel','Tint console','Display stand','Patterned screen','Art trolley','Ceramic stand','Window shutter','Gallery frame','Music cabinet','Studio desk','Mural panel','Gallery centerpiece',
             'Garden lantern','Herb shelf','Watering stand','Rooftop bench','Seed cabinet','Terrace light','Flower cart','Garden clock','Balcony screen','Potting table','Hanging planter','Bird shelter','Terrace fountain','Garden gate','Greenhouse shelf','Rooftop pergola','Courtyard lanterns','Festival pavilion','Sky garden','Rooftop celebration']
    for offset in range(40):
        ident = 61+offset
        if offset == 0:
            paths = [[(x,2) for x in range(6)]]
            recipes = [['paint']]
        elif offset < 20:
            path = route(rng, 7+offset//2)
            assert path
            paths = [path]
            recipes = [['paint'] if offset<6 else ['paint','polish'] if offset<12 else ['cut','paint','polish']]
        else:
            rank = offset-20
            for _ in range(100):
                first = route(rng, 8+rank//4)
                second = route(rng, 7+rank//4, frozenset(first)) if first else None
                if second:
                    paths = [first,second]
                    break
            else:
                raise RuntimeError(f'Could not build paired stage {ident}')
            recipes = [['paint'],['paint']] if rank<5 else [['cut','paint'],['paint','polish']] if rank<12 else [['cut','paint','polish'],['paint','cut','polish']]
        levels.append(stage(ident,paths,recipes,names[offset], min(5,1+offset//5) if offset<20 else min(5,3+(offset-20)//7),rng))
    assert levels[:60] == original
    assert len({json.dumps(l['fixed'],sort_keys=True) for l in levels}) == 100
    harden_levels(levels)
    from extend_campaign import extend_levels
    levels = extend_levels(levels)
    (ROOT/'data/levels.json').write_text(json.dumps(levels,indent=2)+'\n')
    print('300 unique-route stages generated; existing IDs and reference routes retained.')

if __name__=='__main__':
    main()

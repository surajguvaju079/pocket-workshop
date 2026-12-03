"""Count legal route layouts from visible rules, without reading reference solutions.

Routes cannot merge: a deterministic conveyor exit would send both materials to
one bench. Enumerating disjoint simple routes is therefore complete for this game.
Counts stop at two; a count of one requires exhaustive search. A search limit
raises SearchLimit, and must never be reported as a uniqueness proof.
"""
from collections import defaultdict
import heapq
import itertools

STEPS = ((0,-1),(1,0),(0,1),(-1,0))
MACHINES = {'cut','polish','paint'}
class SearchLimit(RuntimeError):
    pass

def route_solutions(level, limit=2, node_limit=2_000_000):
    size = level['size']
    fixed = {tuple(map(int,k.split(','))):v for k,v in level['fixed'].items()}
    checkpoint_owner = {}
    lanes = []
    for delivery in level['deliveries']:
        checks = [tuple(map(int,k.split(','))) for k in delivery.get('checkpoints',[])]
        for point in checks:
            if point in checkpoint_owner or point in fixed:
                raise ValueError('Checkpoints must be distinct placeable tiles')
            checkpoint_owner[point] = delivery['lane']
        lanes.append((delivery,checks))
    budget = level['inventory']
    graphs = []
    for delivery,checks in lanes:
        recipe = delivery['recipe']
        lane = delivery['lane']
        start = tuple(map(int,delivery['start'].split(',')))
        def enter(point, mi, ci, incoming, lane=lane, recipe=recipe, checks=checks):
            tile = fixed.get(point,{})
            kind = tile.get('kind','belt')
            if kind in ('source','obstacle'):
                return None
            if point in checkpoint_owner:
                if checkpoint_owner[point]!=lane or ci>=len(checks) or point!=checks[ci]:
                    return None
                ci += 1
            if kind in MACHINES:
                if tile.get('entry_dir',incoming)!=incoming or mi>=len(recipe) or kind!=recipe[mi]:
                    return None
                mi += 1
            if kind=='bench' and (tile['lane']!=lane or mi!=len(recipe) or ci!=len(checks)):
                return None
            return (point,mi,ci)
        graph, reverse = {}, defaultdict(list)
        goals=[]
        for y in range(size):
            for x in range(size):
                point=(x,y); tile=fixed.get(point,{})
                if tile.get('kind')=='obstacle':
                    continue
                for mi in range(len(recipe)+1):
                    for ci in range(len(checks)+1):
                        state=(point,mi,ci)
                        if tile.get('kind')=='bench':
                            if tile['lane']==lane and mi==len(recipe) and ci==len(checks): goals.append(state)
                            graph[state]=[]
                            continue
                        directions=[tile['dir']] if 'dir' in tile else range(4)
                        transitions=[]
                        for d in directions:
                            nxt=(x+STEPS[d][0],y+STEPS[d][1])
                            if not (0<=nxt[0]<size and 0<=nxt[1]<size): continue
                            target=enter(nxt,mi,ci,d)
                            if target is None: continue
                            cost=int(nxt not in fixed)
                            transitions.append((target,cost,d))
                            reverse[target].append((state,cost))
                        graph[state]=transitions
        # An admissible remaining-belt lower bound ignores already visited cells.
        lower={state:0 for state in goals}
        serial=itertools.count()
        heap=[(0,next(serial),state) for state in goals]
        heapq.heapify(heap)
        while heap:
            dist,_,state=heapq.heappop(heap)
            if lower[state]!=dist: continue
            for parent,cost in reverse[state]:
                value=dist+cost
                if value<lower.get(parent,10**9):
                    lower[parent]=value
                    heapq.heappush(heap,(value,next(serial),parent))
        graphs.append((graph,lower,(start,0,0),set(goals)))
    solutions=[]; signatures=set(); nodes=0
    def combine(index, occupied, board):
        nonlocal nodes
        if len(solutions)>=limit: return
        if index==len(graphs):
            if level.get('exact_inventory',False) and len(board)!=budget: return
            signature=tuple(sorted(board.items()))
            if signature not in signatures:
                signatures.add(signature); solutions.append(board.copy())
            return
        graph,lower,start,goals=graphs[index]
        reserved=sum(g[1].get(g[2],10**9) for g in graphs[index+1:])
        maximum=budget-reserved
        point=start[0]; bit=1<<(point[1]*size+point[0])
        if occupied&bit: return
        def walk(state,seen,current):
            nonlocal nodes
            nodes+=1
            if nodes>node_limit: raise SearchLimit(f'Stage {level.get("id")}: search limit reached')
            if len(current)+lower.get(state,10**9)>maximum: return
            if state in goals:
                combine(index+1,occupied|seen,current)
                return
            point=state[0]
            for target,cost,direction in graph.get(state,[]):
                nxt=target[0]; mask=1<<(nxt[1]*size+nxt[0])
                if (seen|occupied)&mask or len(current)+cost>maximum: continue
                key=f'{point[0]},{point[1]}'
                if point not in fixed: current[key]=direction
                walk(target,seen|mask,current)
                if point not in fixed: del current[key]
                if len(solutions)>=limit: return
        walk(start,bit,board.copy())
    # Cost accounting uses belt entries; current contains outgoing directions.
    # At a free current tile its outgoing direction is added before recursing.
    combine(0,0,{})
    return solutions,nodes

# MATLAB modules

## Inputs and configuration

Add `src` and `dataset` to the MATLAB path. `[data,~,cfg] = load_case(pair,pose_id)` reads the [input case](../dataset/load_case.m) with its indices and [default settings](default.json). Use `ctx = utils.prepare(data,cfg)` for the point sets, target index, matched points, invariants and thresholds.

Use `bounds = utils.bounds(cfg)`, `[objective,fine] = utils.objectives(ctx)`, and `[~,rngTransfer] = utils.streams(cfg,seed)`. The task order is full pose, rotation, and local translation. For the fine stage, set `objective{1} = fine`. The caller supplies the three swarm states with fields `x`, `v`, `f`, `pb`, `pf`, `g`, and `gf`.

## Interfaces

| Module | Manuscript | Main inputs and outputs |
|---|---|---|
| `knowledge_transfer.m` | Algorithm 2 | `[swarm,fe] = knowledge_transfer(swarm,bounds,objective,ctx,cfg,rngTransfer,completePose)` returns the updated swarms and the number of additional fitness evaluations. |
| `fitness_gc.m` | Section III-C | `fitness_gc(T,ctx)` returns the geometric consistency cost for a 4-by-4 source-to-target pose. |
| `fitness_lp.m` | Section III-E, Eq. (19) | `fitness_lp(T,ctx)` returns the dense truncated residual cost for the same pose format. |
| `fitness_tim.m` | Section III-B2 | `fitness_tim(R,ctx)` returns the TIM cost for a 3-by-3 rotation. |
| `fitness_rif.m` | Section III-B3 | `fitness_rif(t,ctx)` returns the RIF cost for a local translation vector. |
| `utils.m` | Sections III-B–III-E | `utils.encode` and `utils.decode` convert between physical and normalized coordinates. `utils.pose` takes `[rx ry rz tx ty tz]`, with angles in radians and `R = Rz(rz) * Ry(ry) * Rx(rx)`. |

Algorithm 2 calls a user-supplied function `completePose(given,fixedRotation,A,B,tau,cfg)`. The input `given` contains either XYZ Euler angles when `fixedRotation` is true or a local translation otherwise. The function returns a pose row `[rx ry rz tx ty tz]` with global translation, or `[]` if completion fails. The GNC implementation and the full registration solver are not included in this release.

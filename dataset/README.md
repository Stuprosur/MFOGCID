# Registration inputs

[Pairs](input/pairs.csv) lists 15 point cloud pairs across Stanford, U3M, FGR and RESSO. Each scan contains 3,000 ordered XYZ points after joint centering, division by the largest absolute centered coordinate and farthest point sampling. Keep the double precision and point order. The coarse subset starts at `fps_start`.

Each data row in [poses.csv](input/poses.csv) defines one of 20 poses per pair. [load_case](load_case.m) fixes the source and transforms the aligned target as `Y = Y0*R' + t`, with `R = Rz*Ry*Rx`. The first three columns give x, y and z angles in radians. The last three give normalized global translation.

All indices start at 1. For each pose, `matches.csv` indexes source and target points. Each TIM or RIF index in `invariant_indices.csv` refers to a row among that pose's 500 ordered matches. Use the archived indices for the 300 benchmark instances. Numerical precision can affect recomputed matches.

## Rebuild Bunny pose 1

Run the following from the repository root in MATLAB.

```matlab
addpath('src','dataset',fullfile('dataset','preprocessing'))
reproduce_bunny()
```

The example rebuilds the matches, TIMs and RIFs before comparing them with the archived indices. It does not call the registration solver.

## KITTI

A full rerun requires the original KITTI odometry scans and the 10 m benchmark reference transformations for the [listed scan pairs](../result/IV-C_Geometric_Comparison/kitti_pairs.csv).

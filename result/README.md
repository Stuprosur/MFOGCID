# Results by experiment

| Section | Figure or Table | Data |
| --- | --- | --- |
| II | Fig. 1 | [Candidate poses and fitness scores](Illustrative_Examples/Fig1_candidates.csv) |
| III | Fig. 4 | [Correspondences](Illustrative_Examples/Fig4_correspondences.csv) · [Transforms and compatibility](Illustrative_Examples/Fig4_matrices.json) |
| IV-A | Tables S1–S2 | [Poses](../dataset/input/poses.csv) · [Datasets](IV-A_Experimental_Setup/datasets.csv) · [Instances](IV-A_Experimental_Setup/instances.csv) · [KITTI scans](IV-C_Geometric_Comparison/kitti_pairs.csv) |
| IV-B | Fig. 5, Table III | [Registration](IV-B_Evolutionary_Comparison/registration.csv) · [Preprocessing](IV-B_Evolutionary_Comparison/preprocessing.csv) · [Full timing](IV-B_Evolutionary_Comparison/runtime.csv) |
| IV-B | Table IV | [Components](IV-B_Evolutionary_Comparison/runtime_components.csv) · [Preprocessing](IV-B_Evolutionary_Comparison/preprocessing.csv) |
| IV-B | Table S5(a) | [Solver and transfer times](IV-F_Sensitivity_and_Generality/scalability_runtime.csv) |
| IV-C.1 | Fig. 6, Table V | [Five baselines](IV-C_Geometric_Comparison/controlled.csv) · [MFOGCID](IV-B_Evolutionary_Comparison/registration.csv) · [Identity initialization](IV-C_Geometric_Comparison/kiss_icp_identity.csv) |
| IV-C.2 | Table VI | [Runs](IV-C_Geometric_Comparison/kitti.csv) · [Scan order and inliers](IV-C_Geometric_Comparison/kitti_pairs.csv) |
| IV-C.2 | Fig. 7 | [Transforms](IV-C_Geometric_Comparison/kitti_example.csv) · [Point errors](IV-C_Geometric_Comparison/kitti_example_points.csv.gz) · [View and crop](IV-C_Geometric_Comparison/kitti_example.json) |
| IV-D.1 | Fig. 8, Table VII(a) | [Trajectories](IV-D_Ablation_Studies/convergence.csv.gz) · [Checkpoints](IV-D_Ablation_Studies/auxiliary_transfer.csv) · [Local translation](IV-D_Ablation_Studies/local_translation.csv) |
| IV-D.2 | Table VII(b) | [Switch and endpoint](IV-D_Ablation_Studies/stage_switch.csv) |
| IV-D.2 | Table VIII | [Six objectives](IV-D_Ablation_Studies/fitness_functions.csv) · [Fine-stage contrast](IV-D_Ablation_Studies/fine_stage_loss.csv) |
| IV-D.2 | Fig. 9(a) | [Per-generation counts](IV-D_Ablation_Studies/trajectory_ranking.csv.gz) |
| IV-D.2 | Fig. 9(b), Table IX | [Candidate scores](IV-D_Ablation_Studies/candidate_ranking.csv.gz) · [Conditions and display order](IV-D_Ablation_Studies/ranking_summary.csv) |
| IV-E | Figs. 10, S5 | [Noise](IV-E_Robustness_Analysis/noise.csv) · [Overlap](IV-E_Robustness_Analysis/overlap.csv) · [Correspondence outliers](IV-E_Robustness_Analysis/correspondence_outliers.csv) |
| IV-E | Fig. S6 | [Correspondence count](IV-E_Robustness_Analysis/correspondence_count.csv) · [Descriptor choice](IV-E_Robustness_Analysis/descriptor_choice.csv) · [Point cloud outliers](IV-E_Robustness_Analysis/point_cloud_outliers.csv) |
| IV-F.1 | Fig. 11(a,b) | [Transfer probability](IV-F_Sensitivity_and_Generality/transfer_probability.csv) · [GNC iterations](IV-F_Sensitivity_and_Generality/gnc_iterations.csv) |
| IV-F.1 | Fig. 11(c,d) | [Accuracy](IV-F_Sensitivity_and_Generality/sampling_accuracy.csv) · [Timing](IV-F_Sensitivity_and_Generality/sampling_runtime.csv) |
| IV-F.1 | Figs. S7–S8 | [Parameter settings](IV-F_Sensitivity_and_Generality/parameter_sensitivity.csv) · [Defaults](IV-D_Ablation_Studies/auxiliary_transfer.csv) · [Switch endpoints](IV-D_Ablation_Studies/stage_switch.csv) |
| IV-F.2 | Table X | [Optimizers](IV-F_Sensitivity_and_Generality/optimizer_comparison.csv) · [Other nine pairs](IV-B_Evolutionary_Comparison/registration.csv) · [KITTI](IV-C_Geometric_Comparison/kitti.csv) |
| Response | R6-Q5 | [GNC completion](additional/gnc_completion.csv) |

## Reading the records

For controlled pairs, identify a run by [pair](../dataset/input/pairs.csv), `pose_id`, `run_id`, `method` and the experimental setting. KITTI uses `scan_pair`, `run_id` and `method`. Each `run_id` identifies a repetition. Only controllable seeds are recorded. See the [input conventions](../dataset/README.md) for transformations and indices.

Rotation errors are in degrees. Translation errors are normalized and unscaled. Joint success requires a valid pose with both errors strictly below 5° and 0.025, respectively. The joint success rate includes all runs in its denominator. Missing poses have no error values.

Fields ending in `_18k` use the last complete checkpoint within 18,000 fitness evaluations, including initialization, updates, incoming transfers and reevaluation at the stage switch. Fields ending in `_final` give results at natural termination. Geometric baselines use their native stopping rules.

- **Table IX.** `candidate_ranking.csv.gz` gives Happy Buddha pose errors and scores (`gc` and `truncated_lp`) for each candidate. `et_over_d` divides translation error by the source diameter. `ranking_summary.csv` gives misranking rates and Spearman correlations by condition and error type.
- **Fig. S6.** For (a) at 500 matches, reuse level 0.97 from `correspondence_outliers.csv`. For (c) at 0% outliers, reuse the FPFH rows from (b) for MFOGCID and TEASER++. The EMTR-SSC rows are in `point_cloud_outliers.csv`.
- **Table S5(a).** Times are in seconds. All three sweeps share the 150 `fig11_default` runs at `(P, G, s) = (100, 60, 2)`. Solver time includes knowledge transfer.

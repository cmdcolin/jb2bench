# Reproducing the paper's benchmarks

This page lists the files behind each benchmark in
[Scaling interactive genome visualization in JBrowse 2](https://www.frontiersin.org/journals/bioinformatics/articles/10.3389/fbinf.2026.2021678/abstract)
(*Frontiers in Bioinformatics*, 2026). Figure and table numbers follow the
December 2026 proof.

The paper benchmarks JBrowse 2 build v5.0.0-beta.21, archived at
[10.5281/zenodo.24522897](https://doi.org/10.5281/zenodo.24522897). Table S5 was
measured with v5.0.0-beta.22. The alignments are attached to the v1.0.0 release
([`corpus.md`](corpus.md)).

## Figures

Each script reads a CSV in `results/paper/` and writes
`results/figures/paper/pdf/<output>.pdf` and a PNG copy.

| Figure | Shows | Script in `scripts/paperfigs/` | CSV in `results/paper/` | Output |
| --- | --- | --- | --- | --- |
| 8 | cold load, 100 kb | `perf-coldload.R` | `perf.csv` | `perf-coldload-100kb` |
| 9 | redraw after a zoom | `perf-crosstool-zoom.R` | `perf.csv` | `perf-crosstool-zoom` |
| S1 | deviation of the coarsened PIF | `pif-deviation.R` | `pif-deviation*.csv` | `pif-deviation` |
| S3 | clustering time | `cluster.R` | `cluster.csv` | `cluster-speedup` |
| S4 | cold load, 19 kb and 1 Mb | `perf-coldload-ab.R` | `perf.csv` | `perf-coldload-ab` |
| S5 | parser speedups | `parser.R` | `parser.csv` | `parser-time` |
| S6 | reference span of each bubble | `bubble-intervals.R` | `hprc-sv-rgfa-component-intervals.csv` | `bubble-intervals` |
| S8 | spread across runs | `perf-spread.R` | `perf.csv`, `perf-runs.csv` | `perf-spread` |

Figure S7 compares the haplotype rows with minimap2, from the data in
`scripts/paf-vs-minimap2/`. The other figures are diagrams or JBrowse
screenshots, and the paper's Data Availability Statement lists their sources.

## Tables and numbers in the text

| Table | Shows | Source |
| --- | --- | --- |
| S4 | PIF layout and bytes transferred | `scripts/pif/coarsening.ts`; bigChain comparison in `results/paper/bigchain-vs-pif.md` |
| S5 | requests and time for haplotype rows | `gbz-table.R` from `gbz.csv` |
| S7 | haplotype rows against minimap2 | `scripts/paf-vs-minimap2/walk-rows/vs-minimap2/summary.csv` |
| S9 | comparison with other tools | [`tool-comparison.md`](tool-comparison.md) |
| S10 | spread across runs | `perf-spread.R` from `perf.csv` and `perf-runs.csv` |
| S11 | peak memory | `perf-memory.R` from `memory-peak.csv` |
| S12a | without a GPU, and on a laptop | `perf-memory.R` from `nogpu.csv` |
| S12b | three drawing backends on laptops | `webgpu-lite.R` from `webgpu-lite.csv` |
| S13 | per-base signal for 100 tracks | `results/cohort-signal/perbase-2026-11-11T1742.json` |

The generated tables are in `results/figures/paper/tex/`. The `*-macros.tex`
files there hold the numbers quoted in the text: `graph-macros.R` writes the
graph-view numbers, and `perf-ratios.R` writes the cold-load ratios. The agent
evaluation runs are in `results/agent-evals*.json`, and the portal timings are
in `results/portals*.json`.

## Raw runs

Each `*-data.R` script reduces raw runs to the CSVs above.

| CSV | Script | Raw runs |
| --- | --- | --- |
| `perf.csv`, `perf-runs.csv` | `perf-data.R` | `results/crosstool.json` and `results/crosstool-zoom.json`, merged from `results/ec2/2026-11-10-beta21/` and `results/ec2/2026-11-10-2341/` |
| `parser.csv` | `parser-data.R` | `ecosystem/results/bench.json` |
| `cluster.csv` | `cluster-data.R` | `results/cluster-distance-local.json`, `results/cluster-distance-sweep.json` |
| `gbz.csv` | `gbz-data.R` | `results/ec2/2026-11-22-s5/` |
| `graph-windows.csv` | `graph-data.R` | `results/graph-track/hosted-windows-Ada-2026-11-23.jsonl` |
| `pggb-windows.csv`, `pggb-index.csv` | `graph-data.R` | the `contig` files dated 2026-11-23 in `results/pggb/` |
| `memory-peak.csv` | `memorypeak-data.R` | `results/ec2/2026-11-11-1057/memory-peak/` |
| `nogpu.csv` | `memorypeak-data.R` | `results/ec2mac/g4dn-nogpu-20261111-1551/`, `results/ec2mac/laptop-uhd630-2026-11-17-1745/` |
| `webgpu-lite.csv` | `webgpu-lite-data.R` | `results/webgpu-lite-100kb/` |

Other dated folders under `results/` hold trial runs and earlier builds that the
paper does not use.

## Redrawing

The figure scripts need R with `ggplot2`, `ggrepel`, `ragg`, `cowplot`,
`patchwork` and `jsonlite`. Run them from the top of the repository:

```bash
Rscript scripts/paperfigs/perf-coldload.R   # Figure 8
make paper-figs                             # the render, parser, cluster and PIF figures
```

`bubble-intervals.R` draws Figure S6 and is run by name.
[`running.md`](running.md) covers measuring again.

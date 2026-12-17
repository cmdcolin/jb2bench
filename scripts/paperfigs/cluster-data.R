#!/usr/bin/env Rscript
# Extract the clustering distance-build measurement into results/paper/cluster.csv:
# the wasm and WebGPU columns from results/cluster-distance-local.json, and both
# JavaScript columns from results/cluster-distance-sweep.json.
#
# Split from cluster.R for the same reason perf-data.R is split from its
# figures: nothing measured is typed by hand, and cluster.csv is committed, so
# the figure redraws from it. Both files were measured on the same machine, on
# the same dosage matrices, so the gaps between the curves are the algorithms'.
#
#   Rscript scripts/paperfigs/cluster-data.R [path-to-jb2bench]

suppressPackageStartupMessages(library(jsonlite))

a <- commandArgs(trailingOnly = TRUE)
bench <- if (is.na(a[1])) Sys.getenv("JB2BENCH", ".") else a[1]

# CLUSTER_RECORD names another record, for a run that re-measures every arm on
# a different machine.
record <- Sys.getenv("CLUSTER_RECORD",
                     file.path(bench, "results/cluster-distance-local.json"))
if (!file.exists(record)) {
  stop("no ", record, "; run node scripts/cluster/localrecord.mjs")
}
sweepFile <- file.path(bench, "results/cluster-distance-sweep.json")
if (!file.exists(sweepFile)) {
  stop("no ", sweepFile, "; run node scripts/cluster/distance-sweep.mjs")
}

m <- fromJSON(record, simplifyVector = FALSE)
sweep <- fromJSON(sweepFile, simplifyVector = FALSE)

series <- c(hclust500 = "hclust 5.0.0 (wasm)",
            hclustNew = "hclust 5.1.0 (wasm)",
            gpu = "WebGPU kernel")
jsSeries <- c(naive = "greenelab/hclust (JS)", opt = "optimized JS")

rows <- list()
for (r in m$rows) {
  v <- r$values
  for (key in names(series)) {
    rows[[length(rows) + 1]] <- data.frame(
      case = v$window, n = v$n, v = v$v,
      series = series[[key]], s = v[[key]],
      stringsAsFactors = FALSE
    )
  }
  # Joined on the window label, and every window must carry both arms: a
  # missing one would drop out of the figure silently as a shorter curve,
  # which reads as a measurement rather than as an absent file.
  for (key in names(jsSeries)) {
    js <- Filter(function(x) x$window == v$window && x$impl == key, sweep$results)
    if (!length(js)) stop("no ", key, " sweep row for window ", v$window)
    rows[[length(rows) + 1]] <- data.frame(
      case = v$window, n = v$n, v = v$v,
      series = jsSeries[[key]], s = js[[1]]$s,
      stringsAsFactors = FALSE
    )
  }
}
d <- do.call(rbind, rows)
# Per row, not one date for the file: the wasm and WebGPU columns are the
# record's idle-machine sitting and the two JS columns are this repo's sweep,
# taken on the same machine on a different day. One `measured` value would have
# to be a lie about half the rows.
d$measured <- ifelse(d$series %in% jsSeries, sweep$measured, m$measured)

dir.create("generated", showWarnings = FALSE)
write.csv(d, "results/paper/cluster.csv", row.names = FALSE)
cat("wrote results/paper/cluster.csv (measured ", m$measured, ")\n", sep = "")

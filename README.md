# DIEP flap versus implant-based breast reconstruction: meta-analysis

Extracted study-level data and R code.

## Files

- `data/complications.csv`: events and totals for each study and complication
- `data/breast_satisfaction.csv`: Cohen's d and 95% CI for each study
- `analysis.R`: all meta-analyses, forest plots, and sensitivity analyses
- `results/`: output from `analysis.R`

## How to run

Uses R 4.5.1 and the `meta` package (8.5-0). From this folder:

```
Rscript -e 'install.packages("meta")'
Rscript analysis.R
```

Odds ratios below 1 favor DIEP. Positive Cohen's d values favor DIEP.
Totals are the denominators each study reported, which may be patients or breasts.

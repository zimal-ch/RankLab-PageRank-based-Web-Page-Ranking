# RankLab

**PageRank-based web page ranking using numerical methods in MATLAB.**

Pages and links are modelled as a directed graph. Scores are computed with the Power Method, Jacobi and Gauss-Seidel (damping factor 0.85), then compared with `eig()` and `A\b` on error, iterations and running time.

## Run

Put all the files in one folder, open it in MATLAB and run:

```matlab
main
```

You will be asked for the graph (built-in 8 pages or random with 3 to 1000 pages), tolerance, maximum iterations and method.

## Files

| File | Purpose |
|---|---|
| `main.m` | Takes input and runs the experiment |
| `buildGraph.m` | Creates the adjacency matrix |
| `transitionMatrix.m` | Builds the column-stochastic matrix and handles pages with no links |
| `powerMethod.m` | Power Method |
| `jacobiSolver.m` | Jacobi method |
| `gaussSeidelSolver.m` | Gauss-Seidel method |
| `computeErrors.m` | Errors against the reference solutions |
| `plotResults.m` | Tables, plots and link graph |

## Team

- Zimal Chohan (B24F1046CS221)
- Fatima Nazir (B24F1666CS208)
- Muneeba Shakir (B24F1982CS190)

Numerical Computations Lab project, PAF-IAST, Haripur.

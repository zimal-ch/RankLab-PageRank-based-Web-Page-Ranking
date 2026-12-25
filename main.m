
clear; clc; close all;
rng(42);                         % fixed seed -> random graph is repeatable

d = 0.85;                        % damping factor (standard PageRank value)
methodList = {'Power Method', 'Jacobi', 'Gauss-Seidel'};

%% ---------------- 1. USER INPUT ----------------
fprintf('==============================================\n');
fprintf('   RankLab: PageRank using Numerical Methods\n');
fprintf('==============================================\n\n');

fprintf('Graph type:\n  1) Built-in test graph (8 pages)\n  2) Random graph with n pages\n');
graphChoice = askNumber('Choose graph [1-2]: ', NaN, 1, 2, true);

if graphChoice == 2
    n = askNumber('Enter number of pages n [3-1000]: ', NaN, 3, 1000, true);
else
    n = 8;
end

tol     = askNumber('Tolerance [1e-12 to 1e-2] (Enter = 1e-8): ', 1e-8, 1e-12, 1e-2, false);
maxIter = askNumber('Max iterations [10 to 5000] (Enter = 1000): ', 1000, 10, 5000, true);

fprintf('\nMethod:\n  1) Power Method\n  2) Jacobi\n  3) Gauss-Seidel\n  4) All three together\n');
methodChoice = askNumber('Choose method [1-4]: ', NaN, 1, 4, true);
if methodChoice == 4
    selected = 1:3;
else
    selected = methodChoice;
end

%% ---------------- 2. BUILD GRAPH AND MATRICES ----------------
Adj = buildGraph(graphChoice, n);
n   = size(Adj, 1);
Adj(logical(eye(n))) = 0;                    % make sure there are no self-links
names = arrayfun(@(i) sprintf('P%d', i), 1:n, 'UniformOutput', false);

M = transitionMatrix(Adj);
if norm(sum(M, 1) - 1, Inf) > 1e-10
    warning('main:notStochastic', 'transitionMatrix is not column-stochastic. Check transitionMatrix.m');
end

e = ones(n, 1);
G = d * M + ((1 - d) / n) * (e * e');        % Google matrix (Power Method)
A = eye(n) - d * M;                          % linear system  A x = b
b = ((1 - d) / n) * e;                       % (Jacobi, Gauss-Seidel)

fprintf('\nGraph ready: %d pages, %d links, damping d = %.2f\n', n, nnz(Adj), d);
fprintf('Running with tol = %g, max iterations = %d ...\n', tol, maxIter);

%% ---------------- 3. RUN THE SELECTED METHODS ----------------
results = [];
for k = selected
    results = [results, runSolver(methodList{k}, G, A, b, tol, maxIter)]; %#ok<AGROW>
end

%% ---------------- 4. ERRORS AGAINST eig() AND A\b ----------------
[ref, errs] = computeErrors(G, A, b, results);

%% ---------------- 5. TABLES AND PLOTS ----------------
plotResults(Adj, names, results, ref, errs, tol);

fprintf('\nDone.\n');

%% ================= LOCAL FUNCTIONS =================
function val = askNumber(msg, def, lo, hi, mustBeInt)
% Asks until a valid number in [lo, hi] is entered. Empty input -> default
% (only if a default exists; def = NaN means the value is required).
    while true
        s = input(msg, 's');
        if isempty(strtrim(s)) && ~isnan(def)
            val = def;
            return;
        end
        val = str2double(s);
        ok = ~isnan(val) && isreal(val) && val >= lo && val <= hi;
        if ok && mustBeInt
            ok = (val == round(val));
        end
        if ok
            return;
        end
        fprintf('  Invalid input. Enter a value between %g and %g.\n', lo, hi);
    end
end

function r = runSolver(name, G, A, b, tol, maxIter)
% Runs one method, measures its time with tic/toc, and packs the output.
    tic;
    switch name
        case 'Power Method'
            [x, it, eh, xh] = powerMethod(G, tol, maxIter);
        case 'Jacobi'
            [x, it, eh, xh] = jacobiSolver(A, b, tol, maxIter);
        case 'Gauss-Seidel'
            [x, it, eh, xh] = gaussSeidelSolver(A, b, tol, maxIter);
        otherwise
            error('Unknown method: %s', name);
    end
    r.time    = toc;
    r.name    = name;
    r.x       = x(:);
    r.iter    = it;
    r.stepErr = eh(:)';
    r.xHist   = xh;
end

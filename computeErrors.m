function [ref, errs] = computeErrors(G, A, b, results)


% ---- error formulas as anonymous functions ----
absErrFn = @(x, xr) norm(x - xr, 2);
relErrFn = @(x, xr) norm(x - xr, 2) / norm(xr, 2);

% ---- reference 1: dominant eigenvector of G using eig() ----
[V, D] = eig(G);
[~, idx] = max(real(diag(D)));           % dominant eigenvalue (= 1)
xEig = real(V(:, idx));
xEig = xEig / sum(xEig);                 % normalise so scores sum to 1

% ---- reference 2: direct solve of A x = b using backslash ----
xLin = A \ b;
xLin = xLin / sum(xLin);

ref.xEig = xEig;
ref.xLin = xLin;

% ---- errors of every method ----
errs = [];
for k = 1:numel(results)
    x  = results(k).x;
    xh = results(k).xHist;

    % error at each iteration (against A\b)
    absHist = sqrt(sum((xh - repmat(xLin, 1, size(xh, 2))).^2, 1));
    relHist = absHist / norm(xLin, 2);

    errs(k).name    = results(k).name;                %#ok<AGROW>
    errs(k).absEig  = absErrFn(x, xEig);
    errs(k).relEig  = relErrFn(x, xEig);
    errs(k).absLin  = absErrFn(x, xLin);
    errs(k).relLin  = relErrFn(x, xLin);
    errs(k).absHist = absHist;
    errs(k).relHist = relHist;
end
end

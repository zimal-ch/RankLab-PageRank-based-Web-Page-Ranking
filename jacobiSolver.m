function [x, it, eh, xh] = jacobiSolver(A, b, tol, maxIter)
n = length(b);
stepErrFn = @(xNew, xOld) norm(xNew - xOld, 2);
x = ones(n, 1) / n;
eh = zeros(1, maxIter);      
xh = zeros(n, maxIter);     
it = 0;
for k = 1:maxIter
    it = k;
    xNew = zeros(n, 1);
    for i = 1:n
        sigma = A(i, :) * x - A(i, i) * x(i);
        xNew(i) = (b(i) - sigma) / A(i, i);
    end
    xNew = xNew / sum(xNew);
    err = stepErrFn(xNew, x);
    eh(k) = err;
    xh(:, k) = xNew;
    x = xNew;
    if err < tol
        break;
    end
end
eh = eh(1:it);
xh = xh(:, 1:it);
end

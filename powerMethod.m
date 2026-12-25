function [x, it, eh, xh] = powerMethod(G, tol, maxIter)
n = size(G, 1);
stepErrFn = @(xNew, xOld) norm(xNew - xOld, 2);
x = ones(n, 1) / n;
eh = zeros(1, maxIter);     
xh = zeros(n, maxIter);      
it = 0;
for k = 1:maxIter
    it = k;
    xNew = G * x;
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

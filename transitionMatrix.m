function M = transitionMatrix(Adj)
n = size(Adj, 1);
M = zeros(n, n);
outDegree = sum(Adj, 2);
for j = 1:n
    if outDegree(j) == 0
        M(:, j) = 1 / n;
    else
        M(:, j) = Adj(j, :)' / outDegree(j);
    end
end
end

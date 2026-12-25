function Adj = buildGraph(graphChoice, n)
if graphChoice == 1
    Adj = [
        0 1 1 0 0 0 0 0;   
        0 0 1 1 0 0 0 0;   
        1 0 0 1 1 0 0 0;   
        0 0 1 0 1 1 0 0;   
        0 0 1 0 0 1 1 0;   
        0 0 0 1 0 0 1 1;   
        0 0 1 0 1 0 0 1;
        0 0 0 0 0 0 0 0    
        ];
elseif graphChoice == 2
    Adj = double(rand(n) < 0.25);
    Adj(logical(eye(n))) = 0;     
else
    error('Invalid graph choice. Enter 1 or 2.');
end
end

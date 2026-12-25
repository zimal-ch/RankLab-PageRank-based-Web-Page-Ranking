function plotResults(Adj, names, results, ref, errs, tol)

    n = size(Adj, 1);
    m = numel(results);

    %% ================= TABLE 1: ITERATION TABLES =================
    sel = 1:min(3, n);                        % pages whose scores are shown
    for k = 1:m
        r  = results(k);
        nIt = size(r.xHist, 2);

        fprintf('\n=== ITERATION TABLE: %s ===\n', r.name);
        hdr = sprintf('%6s', 'Iter');
        for p = sel
            hdr = [hdr, sprintf('%14s', ['Score ' names{p}])]; %#ok<AGROW>
        end
        hdr = [hdr, sprintf('%16s', 'Step Error')];
        fprintf('%s\n', hdr);
        fprintf('%s\n', repmat('-', 1, length(hdr)));

        % print first 10 and last 3 iterations if there are many
        rows = unique([1:min(10, nIt), max(1, nIt-2):nIt]);
        prev = 0;
        for i = rows
            if i > prev + 1
                fprintf('%6s\n', '...');
            end
            line = sprintf('%6d', i);
            for p = sel
                line = [line, sprintf('%14.8f', r.xHist(p, i))]; %#ok<AGROW>
            end
            line = [line, sprintf('%16.4e', r.stepErr(i))];
            fprintf('%s\n', line);
            prev = i;
        end
    end

    %% ================= TABLE 2: COMPARISON TABLE =================
    fprintf('\n=== METHOD COMPARISON (tolerance = %g) ===\n', tol);
    fprintf('%-14s %6s | %11s %11s | %11s %11s | %10s\n', ...
        'Method', 'Iters', 'AbsErr(eig)', 'RelErr(eig)', 'AbsErr(A\\b)', 'RelErr(A\\b)', 'Time (s)');
    fprintf('%s\n', repmat('-', 1, 92));
    for k = 1:m
        fprintf('%-14s %6d | %11.3e %11.3e | %11.3e %11.3e | %10.6f\n', ...
            results(k).name, results(k).iter, ...
            errs(k).absEig, errs(k).relEig, ...
            errs(k).absLin, errs(k).relLin, results(k).time);
    end
    for k = 1:m
        if results(k).stepErr(end) > tol
            fprintf('Warning: %s stopped at max iterations without reaching the tolerance.\n', results(k).name);
        end
    end

    %% ================= TABLE 3: RANKING TABLE =================
    if n <= 8
        nShow = n;
    else
        nShow = min(n, 10);
    end
    [~, ord] = sort(ref.xLin, 'descend');     % ranking follows the exact reference

    fprintf('\n=== PAGE RANKING (top %d of %d pages, sorted by reference A\\b) ===\n', nShow, n);
    hdr = sprintf('%5s %6s %14s', 'Rank', 'Page', 'Reference');
    for k = 1:m
        hdr = [hdr, sprintf('%14s', results(k).name)]; %#ok<AGROW>
    end
    fprintf('%s\n', hdr);
    fprintf('%s\n', repmat('-', 1, length(hdr)));
    for i = 1:nShow
        p = ord(i);
        line = sprintf('%5d %6s %14.8f', i, names{p}, ref.xLin(p));
        for k = 1:m
            line = [line, sprintf('%14.8f', results(k).x(p))]; %#ok<AGROW>
        end
        fprintf('%s\n', line);
    end

    %% ================= FIGURE 1: ERROR vs ITERATIONS =================
    colors = lines(m);
    floorVal = 1e-17;                         % avoids log(0) gaps

    figure('Name', 'Error vs Iterations', 'NumberTitle', 'off', 'Position', [100 100 1000 420]);

    subplot(1, 2, 1);
    hold on;
    for k = 1:m
        semilogy(1:numel(results(k).stepErr), max(results(k).stepErr, floorVal), ...
            '-o', 'LineWidth', 1.5, 'MarkerSize', 4, 'Color', colors(k, :));
    end
    maxIt = max(arrayfun(@(r) numel(r.stepErr), results));
    semilogy([1 maxIt], [tol tol], 'k:', 'LineWidth', 1.2);
    hold off; grid on;
    set(gca, 'YScale', 'log');
    xlabel('Iteration'); ylabel('Step error  ||x_k - x_{k-1}||');
    title('Step error vs iterations');
    legend([{results.name}, {'Tolerance'}], 'Location', 'northeast', 'Interpreter', 'none');

    subplot(1, 2, 2);
    hold on;
    for k = 1:m
        semilogy(1:numel(errs(k).absHist), max(errs(k).absHist, floorVal), ...
            '-s', 'LineWidth', 1.5, 'MarkerSize', 4, 'Color', colors(k, :));
    end
    hold off; grid on;
    set(gca, 'YScale', 'log');
    xlabel('Iteration'); ylabel('Absolute error vs reference');
    title('Absolute error vs iterations');
    legend({results.name}, 'Location', 'northeast', 'Interpreter', 'none');

    %% ================= FIGURE 2: BAR CHART OF SCORES =================
    figure('Name', 'PageRank Scores', 'NumberTitle', 'off');
    S = ref.xLin(ord(1:nShow));
    for k = 1:m
        S = [S, results(k).x(ord(1:nShow))]; %#ok<AGROW>
    end
    bar(S, 'grouped');
    set(gca, 'XTick', 1:nShow, 'XTickLabel', names(ord(1:nShow)));
    xlabel('Page (ranked)'); ylabel('PageRank score');
    title(sprintf('PageRank scores (top %d pages)', nShow));
    legend([{'Reference (linear solve)'}, {results.name}], 'Location', 'northeast', 'Interpreter', 'none');
    grid on;

    %% ================= FIGURE 3: DIRECTED LINK GRAPH =================
    figure('Name', 'Directed Link Graph', 'NumberTitle', 'off', 'Position', [150 150 700 600]);
    g = digraph(double(Adj ~= 0), names);
    h = plot(g, 'Layout', 'force', 'ArrowSize', 10);
    s = ref.xLin;
    h.NodeCData   = s;                        % colour = PageRank score
    h.MarkerSize  = 6 + 24 * (s / max(s));    % size   = PageRank score
    if n > 30
        h.NodeLabel = {};                     % too many labels -> hide
    end
    colormap(parula); colorbar;
    title('Directed link graph (bigger / brighter node = higher PageRank)');
    axis off;
end

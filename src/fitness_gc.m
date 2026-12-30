function f = fitness_gc(T,ctx)
    Xs = ctx.Xs;
    Y = ctx.Y;
    tree = ctx.tree;
    cfg = ctx.cfg;
    R = T(1:3,1:3);
    t = T(1:3,4)';
    nn = knnsearch(tree,(R*Xs')'+t);
    err = pairDistances(Xs) - pairDistances(Y(nn,:));
    C = max(0,1-err.^2/cfg.coarseThreshold^2);
    C(1:size(C,1)+1:end) = 0;
    C2 = C .* (C*C);
    f = 1 - mean(C2(:))/size(C,1);
end

function d = pairDistances(P)
    v = sum(P.^2,2);
    d = sqrt(max(0,v+v'-2*(P*P')));
end

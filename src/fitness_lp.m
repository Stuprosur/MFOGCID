function f = fitness_lp(T,ctx)
    X = ctx.X;
    tree = ctx.tree;
    tau = ctx.tau;
    cfg = ctx.cfg;
    R = T(1:3,1:3);
    t = T(1:3,4)';
    [~,r] = knnsearch(tree,(R*X')'+t);
    alpha = ones(size(r));
    mask = r>tau;
    alpha(mask) = tau./r(mask);
    f = sum((alpha.*r).^cfg.fineExponent);
end

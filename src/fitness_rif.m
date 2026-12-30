function f = fitness_rif(t,ctx)
    Ai = ctx.Ai;
    Aj = ctx.Aj;
    edge = ctx.edge;
    target = ctx.target;
    tau = ctx.tau;
    eta = ctx.eta;
    cfg = ctx.cfg;
    norms = ctx.norms;
    t = reshape(t,1,3);
    F = [norms(Ai+t), norms(Aj+t), edge];
    f = utils.penalty(vecnorm(F-target,2,2),cfg.rifScale*sqrt(6)*tau,eta);
end

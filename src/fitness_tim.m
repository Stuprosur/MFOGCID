function f = fitness_tim(R,ctx)
    dA = ctx.dA;
    dB = ctx.dB;
    tau = ctx.tau;
    eta = ctx.eta;
    norms = ctx.norms;
    f = utils.penalty(norms(dB-(R*dA')'),2*tau,eta);
end

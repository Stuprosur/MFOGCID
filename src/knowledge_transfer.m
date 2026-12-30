function [swarm,fe] = knowledge_transfer(swarm,bounds,objective,ctx,cfg,rngTransfer,completePose)
    if nargin ~= 7 || ~isa(completePose,'function_handle')
        error('MFOGCID:MissingCompletion','Supply a pose-completion function handle.')
    end
    fe = 0;
    if rand(rngTransfer) < cfg.rmp
        donors = exchange(swarm,bounds,ctx.A,ctx.B,ctx.baseTau*cfg.tauScale,cfg,completePose);
        for k = 1:3
            swarm{k} = receive(swarm{k},donors{k},bounds{k},objective{k});
            fe = fe+size(donors{k},1);
        end
    end
end

function out = exchange(swarm,bound,A,B,tau,cfg,completePose)
    count = min(cfg.elitesPerDonor,cfg.populationSize);
    elite = cell(1,3);
    for k = 1:3
        [~,order] = sort(swarm{k}.f);
        elite{k} = utils.decode(swarm{k}.x(order(1:count),:),bound{k});
    end
    out = {zeros(0,6),zeros(0,3),zeros(0,3)};
    for k = 2:3
        for j = 1:count
            given = elite{k}(j,:);
            candidate = completePose(given,k==2,A,B,tau,cfg);
            x = utils.encode(candidate,bound{1});
            if isempty(x), continue, end
            if k==3
                p = utils.decode(x,bound{1});
                R = utils.rotation(p);
                if norm(R'*p(4:6)'-given')>1e-10*max(1,norm(given)) || ...
                        norm(R-utils.rotation(candidate),'fro')>1e-10
                    continue
                end
            end
            out{1}(end+1,:) = x;
        end
    end
    for j = 1:count
        p = elite{1}(j,:);
        R = utils.rotation(p);
        a = utils.encode(p(1:3),bound{2});
        if ~isempty(a), out{2}(end+1,:) = a; end
        t = utils.encode((R'*p(4:6)')',bound{3});
        if ~isempty(t) && norm(R*utils.decode(t,bound{3})'-p(4:6)')<=1e-10*max(1,norm(p(4:6)))
            out{3}(end+1,:) = t;
        end
    end
end

function s = receive(s,x,bound,objective)
    if isempty(x), return, end
    f = utils.evaluate(x,bound,objective);
    for i = 1:numel(f)
        if f(i)<=s.gf
            s.gf = f(i); s.g = x(i,:);
        end
    end
    n = numel(s.f);
    [~,idx] = sort([s.f;f]);
    keep = idx(1:n);
    new = keep(keep>n)-n;
    slots = find(~ismember((1:n)',keep));
    s.x(slots,:) = x(new,:); s.f(slots) = f(new);
    s.v(slots,:) = 0;
    s.pb(slots,:) = x(new,:); s.pf(slots) = f(new);
end

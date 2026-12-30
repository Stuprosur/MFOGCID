classdef utils
    methods (Static)
        function ctx = prepare(data,cfg)
            assert(strcmpi(cfg.optimizer,'PSO') && strcmpi(cfg.completion,'GNC'))
            n = cfg.populationSize;
            assert(cfg.evaluation.feCap>=3*n && cfg.switchGeneration>=2)
            X = data.source;
            Y = data.target;
            tree = KDTreeSearcher(Y);
            Xs = X(data.sparse_idx,:);
            A = X(data.matches(:,1),:);
            B = Y(data.matches(:,2),:);
            p = data.tim_pairs;
            dA = A(p(:,2),:) - A(p(:,1),:);
            dB = B(p(:,2),:) - B(p(:,1),:);
            p = data.rif_pairs;
            Ai = A(p(:,1),:);
            Aj = A(p(:,2),:);
            Bi = B(p(:,1),:);
            Bj = B(p(:,2),:);
            norms = @(x) sqrt(sum(x.^2,2));
            target = [norms(Bi), norms(Bj), norms(Bi-Bj)];
            edge = norms(Ai-Aj);
            tau = cfg.tauScale * data.tau;
            eta = cfg.etaTauMultiplier * data.tau;
            ctx = struct('X',X,'Y',Y,'tree',tree,'Xs',Xs,'A',A,'B',B, ...
                         'dA',dA,'dB',dB,'Ai',Ai,'Aj',Aj,'target',target, ...
                         'edge',edge,'tau',tau,'eta',eta,'norms',norms, ...
                         'baseTau',data.tau,'cfg',cfg);
        end

        function limits = bounds(cfg)
            angles = cfg.eulerXYZMaxAbsRad(:)';
            limits = {[angles repmat(cfg.globalTranslationMaxAbs,1,3)], ...
                      angles, repmat(cfg.localTranslationMaxAbs,1,3)};
        end

        function [rngTask,rngTransfer] = streams(cfg,seed)
            validateattributes(seed,{'numeric'},{'scalar','integer','nonnegative','finite'})
            offset = cfg.streamOffsets;
            stream = @(k) RandStream('mt19937ar','Seed',mod(double(seed)+k,2^32));
            rngTask = {stream(offset.main),stream(offset.rotation),stream(offset.translation)};
            rngTransfer = stream(offset.transfer);
        end

        function [objective,fine] = objectives(ctx)
            objective = {@(x) fitness_gc(utils.pose(x),ctx), ...
                         @(x) fitness_tim(utils.rotation(x),ctx), ...
                         @(x) fitness_rif(x,ctx)};
            fine = @(x) fitness_lp(utils.pose(x),ctx);
        end

        function f = evaluate(x,bound,objective)
            physical = utils.decode(x,bound);
            f = zeros(size(x,1),1);
            for i = 1:size(x,1)
                f(i) = objective(physical(i,:));
            end
        end

        function x = encode(p,b)
            x = [];
            if isempty(p) || any(~isfinite(p)), return, end
            tol = 128*eps(max([1 abs(p) b]));
            if all(abs(p)<=b+tol)
                x = max(0,min(1,(p+b)./(2*b)));
            end
        end

        function p = decode(x,b)
            p = x.*(2*b)-b;
        end

        function T = pose(p)
            T = [utils.rotation(p) p(4:6)';0 0 0 1];
        end

        function R = rotation(a)
            x = a(1); y = a(2); z = a(3);
            cz = cos(z); sz = sin(z); cy = cos(y); sy = sin(y); cx = cos(x); sx = sin(x);
            R = [cz*cy, cz*sy*sx-sz*cx, cz*sy*cx+sz*sx; ...
                 sz*cy, sz*sy*sx+cz*cx, sz*sy*cx-cz*sx; ...
                 -sy, cy*sx, cy*cx];
        end

        function f = penalty(r,threshold,eta)
            keep = r < threshold;
            f = sum(r(keep)) + eta*sum(~keep);
        end
    end
end

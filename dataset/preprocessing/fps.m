function [sampled, sampleIdx] = fps(pts, S, startIndex)
%FPS Farthest point sampling of an N-by-3 point matrix.
% Returns min(S,N) original rows and their unique column-vector indices.
% The first point uses MATLAB's current random stream; seed it for replay.
% Empty input returns empty output. If S >= N, input order is preserved.
% Uses O(N*S) work and O(N+S) storage, without a dense distance matrix.

    if ~isnumeric(pts) || ~isreal(pts) || ~ismatrix(pts) || ...
            size(pts, 2) ~= 3 || issparse(pts) || any(~isfinite(pts(:)))
        error('fps:InvalidPoints', 'pts must be a finite real N-by-3 matrix.');
    end
    if ~isnumeric(S) || ~isreal(S) || ~isscalar(S) || ...
            ~isfinite(S) || S < 1 || S ~= fix(S)
        error('fps:InvalidCount', 'S must be a positive finite integer.');
    end

    N = size(pts, 1);
    if nargin>=3
        validateattributes(startIndex,{'numeric'},{'scalar','integer','>=',1,'<=',N});
    end
    S = min(double(S), N);
    if S == N
        sampleIdx = (1:N)';
    else
        sampleIdx = zeros(S, 1);
        if nargin<3
            sampleIdx(1) = randi(N);
        else
            sampleIdx(1) = startIndex;
        end
        dists = inf(N, 1);
        locations = double(pts);
        for i = 2:S
            d = sum((locations - locations(sampleIdx(i-1), :)).^2, 2);
            dists = min(dists, d);
            % Exclude selected indices even when all distances are zero.
            dists(sampleIdx(1:i-1)) = -inf;
            [~, sampleIdx(i)] = max(dists);
        end
    end
    sampled = pts(sampleIdx, :);
end

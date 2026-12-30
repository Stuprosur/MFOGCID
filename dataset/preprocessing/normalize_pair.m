function [X,Y,info] = normalize_pair(X,Y,sourceToTarget)
% Normalize the aligned union in one frame. Canonical PLY pairs are prealigned.
if nargin>=3
    assert(is_rigid_pose(sourceToTarget),'PCR:Alignment','Expected a rigid source-to-target alignment.');
    X = X*sourceToTarget(1:3,1:3)' + sourceToTarget(1:3,4)';
end
centroid = (sum(X,1)+sum(Y,1))/(size(X,1)+size(Y,1));
X = X-centroid;
Y = Y-centroid;
scale = max(max(abs(X),[],'all'),max(abs(Y),[],'all'));
assert(isfinite(scale) && scale>0,'PCR:Scale','The aligned pair must have a positive finite extent.');
X = X/scale;
Y = Y/scale;
info = struct('centroid',centroid,'scale',scale);
end

function ok = is_rigid_pose(T)
%IS_RIGID_POSE Check the homogeneous row and proper SO(3) rotation.
ok = isnumeric(T) && isreal(T) && isequal(size(T), [4,4]) && all(isfinite(T(:)));
if ~ok, return; end
R = T(1:3,1:3);
ok = norm(T(4,:) - [0,0,0,1], inf) <= 1e-10 && ...
    norm(R'*R-eye(3), 'fro') <= 1e-8 && abs(det(R)-1) <= 1e-8;
end

function [data,reference,cfg] = load_case(pair,pose_id,with_matches)
% Use false as the third argument to read the posed clouds without indices.
arguments
    pair (1,1) string
    pose_id (1,1) double {mustBeInteger,mustBeInRange(pose_id,1,20)}
    with_matches (1,1) logical = true
end
root = fileparts(fileparts(mfilename('fullpath')));
cfg = jsondecode(fileread(fullfile(root,'src','default.json')));
base = fullfile(root,'dataset','input');
pairs = readtable(fullfile(base,'pairs.csv'),'TextType','string');
row = pairs(pairs.pair==pair,:);
assert(height(row)==1,'Unknown pair. See dataset/input/pairs.csv.')
path = fullfile(base,pair);
data.source = readXYZ(fullfile(path,'source.pcd'),cfg.denseCount);
Y0 = readXYZ(fullfile(path,'target.pcd'),cfg.denseCount);

% Vector order is x, y, z. For column vectors R = Rz * Ry * Rx.
poses = readmatrix(fullfile(base,'poses.csv'),'NumHeaderLines',1);
assert(isequal(size(poses),[20 6]) && all(isfinite(poses),'all'))
p = poses(pose_id,:);
x = p(1); y = p(2); z = p(3);
R = [cos(z) -sin(z) 0;sin(z) cos(z) 0;0 0 1] * ...
    [cos(y) 0 sin(y);0 1 0;-sin(y) 0 cos(y)] * ...
    [1 0 0;0 cos(x) -sin(x);0 sin(x) cos(x)];
t = p(4:6);
data.target = Y0*R' + t;
reference = [R t';0 0 0 1];
data.tau = row.tau;
if ~with_matches, return, end
data.sparse_idx = farthest(data.source,row.fps_start,cfg.sparseCount);

% Each pose has one fixed source-to-target correspondence set.
data.matches = poseRows(path,'matches.csv',pose_id,cfg.matchCount,2,cfg.denseCount);
assert(size(unique(data.matches,'rows'),1)==cfg.matchCount,'Duplicate matches.')
% TIM and RIF row numbers refer to the matches for this pose.
idx = poseRows(path,'invariant_indices.csv',pose_id,cfg.timCount,4,cfg.matchCount);
data.tim_pairs = idx(:,1:2);
data.rif_pairs = idx(:,3:4);
assert(size(data.rif_pairs,1)==cfg.rifCount)
end

function rows = poseRows(folder,name,pose,n,width,limit)
a = readmatrix(fullfile(folder,name),'NumHeaderLines',1);
rows = a(a(:,1)==pose,2:end);
assert(isequal(size(rows),[n width]),'Unexpected size for pose %d in %s.',pose,name)
assert(all(rows==fix(rows) & rows>=1 & rows<=limit,'all'),'Invalid indices in %s.',name)
end

function P = readXYZ(file,n)
% The bundled ASCII PCDs store three double-precision coordinates per point.
fid = fopen(file,'rt');
assert(fid>=0,'Cannot read %s',file)
cleanup = onCleanup(@() fclose(fid));
while true
    line = fgetl(fid);
    assert(ischar(line),'Missing PCD data header.')
    if strcmp(strtrim(line),'DATA ascii'), break, end
end
a = textscan(fid,'%f%f%f','CollectOutput',true);
P = a{1};
assert(isequal(size(P),[n 3]) && all(isfinite(P),'all'))
end

function ids = farthest(X,first,k)
ids = zeros(k,1);
ids(1) = first;
d = inf(size(X,1),1);
for i = 2:k
    d = min(d,sum((X-X(ids(i-1),:)).^2,2));
    [~,ids(i)] = max(d);
end
end

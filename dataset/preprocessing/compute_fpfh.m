function [features, point_ids] = compute_fpfh(points, tau)
%COMPUTE_FPFH Use the source spacing tau for both scans.
arguments
    points (:,3) double {mustBeReal}
    tau (1,1) double {mustBeFinite,mustBePositive}
end
ids = find(all(isfinite(points),2));
assert(numel(ids)>=20,'At least 20 finite points are required.')
cloud = pointCloud(points(ids,:));
cloud.Normal = pcnormals(cloud,20);
assert(all(isfinite(cloud.Normal),'all') && all(any(cloud.Normal~=0,2)), ...
    'Normal estimation produced an invalid vector.')
[F,rows] = extractFPFHFeatures(cloud,(1:cloud.Count)','Radius',5*tau);
rows = double(rows(:));
assert(size(F,2)==33 && size(F,1)==numel(rows) && numel(unique(rows))==numel(rows))
valid = all(isfinite(F),2) & any(F~=0,2);
assert(any(valid),'No finite nonzero FPFH descriptors.')
features = double(F(valid,:));
point_ids = ids(rows(valid));
end

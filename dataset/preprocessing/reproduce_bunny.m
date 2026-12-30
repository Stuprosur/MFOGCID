function result = reproduce_bunny()
%REPRODUCE_BUNNY Rebuild pose 1 from PCDs before opening any reference indices.
here = fileparts(mfilename('fullpath'));
pair = "Stanford/bunny";
pose = 1;
[data,T,cfg] = load_case(pair,pose,false);
modes = readtable(fullfile(here,'selection_config.csv'),'TextType','string');
mode = modes.mode(modes.pair==pair);
assert(isequal(mode,"none"))
X = data.source;
Y = data.target;
[~,d] = knnsearch(KDTreeSearcher(X),X,'K',2);
tau = mean(d(:,2));
assert(abs(data.tau-tau)<1e-14)
seed = cfg.preprocessSeed;
matches = select_matches(X,Y,tau,mode,cfg.matchCount,seed);
[tim,rif,n] = construct_invariants(X,Y,matches,tau,cfg.timCount,cfg.rifCount,seed);
% Only now use the reference for auditing.
reference = load_case(pair,pose);
inliers = sum(vecnorm(X(matches(:,1),:)*T(1:3,1:3)' + T(1:3,4)' - Y(matches(:,2),:),2,2)<=tau);
bad = [compare("Matches",matches,reference.matches), ...
       compare("TIM",tim,reference.tim_pairs),compare("RIF",rif,reference.rif_pairs)];
result = struct('pair',pair,'pose_id',pose,'seed',seed,'tau',tau, ...
    'source_points',size(X,1),'target_points',size(Y,1),'matches',size(matches,1), ...
    'inliers',inliers,'inlier_pct',100*inliers/size(matches,1),'eligible_count',n, ...
    'tim_count',size(tim,1),'rif_count',size(rif,1),'match_mismatches',bad(1), ...
    'tim_mismatches',bad(2),'rif_mismatches',bad(3));
fprintf('%s pose %d, seed %d, tau %.17g: %d/%d inliers (%.2f%%), %d compatible pairs.\n', ...
    pair,pose,seed,tau,inliers,result.matches,result.inlier_pct,n)
assert(~any(bad) && n==25455 && inliers==78,'Bunny input mismatch.')
end

function n = compare(label,actual,ref)
m = min(size(actual,1),size(ref,1));
rows = find(any(actual(1:m,:)~=ref(1:m,:),2));
n = numel(rows)+abs(size(actual,1)-size(ref,1));
fprintf('%s: %d mismatched rows out of %d.\n',label,n,size(ref,1))
if ~isempty(rows)
    i = rows(1);
    fprintf('First difference at row %d: computed %s, reference %s.\n', ...
        i,mat2str(actual(i,:)),mat2str(ref(i,:)))
elseif n>0
    fprintf('First missing or extra row: %d.\n',m+1)
end
end

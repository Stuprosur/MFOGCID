function [tim,rif,eligible_count,features] = construct_invariants(X,Y,matches,tau,n_tim,n_rif,seed)
%CONSTRUCT_INVARIANTS Sample compatible match rows using two private streams.
arguments
    X (:,3) double {mustBeFinite}
    Y (:,3) double {mustBeFinite}
    matches (:,2) double {mustBePositive,mustBeInteger}
    tau (1,1) double {mustBePositive,mustBeFinite}
    n_tim (1,1) double {mustBePositive,mustBeInteger} = 500
    n_rif (1,1) double {mustBePositive,mustBeInteger} = 500
    seed (1,1) double {mustBeNonnegative,mustBeInteger} = 42
end
A = X(matches(:,1),:);
B = Y(matches(:,2),:);
[i,j] = find(triu(true(size(matches,1)),1));
dx = vecnorm(A(j,:)-A(i,:),2,2);
dy = vecnorm(B(j,:)-B(i,:),2,2);
valid = dx>1e-6 & dy>1e-6 & abs(dx-dy)<2*tau;
pool = [i(valid) j(valid)];
eligible_count = size(pool,1);
tim = sample(pool,n_tim,RandStream('mt19937ar','Seed',seed));
rif = sample(pool,n_rif,RandStream('mrg32k3a','Seed',seed));
if nargout>3
    features.tim_source = A(tim(:,2),:)-A(tim(:,1),:);
    features.tim_target = B(tim(:,2),:)-B(tim(:,1),:);
    features.rif_source = triples(A,rif);
    features.rif_target = triples(B,rif);
end
end

function rows = sample(pool,n,stream)
rows = pool;
if size(pool,1)>n
    rows = pool(randperm(stream,size(pool,1),n),:);
end
end

function T = triples(points,idx)
a = points(idx(:,1),:);
b = points(idx(:,2),:);
T = [vecnorm(a,2,2) vecnorm(b,2,2) vecnorm(a-b,2,2)];
end

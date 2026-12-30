function pairs = select_matches(X,Y,tau,mode,count,seed)
%SELECT_MATCHES Compute both FPFH sets and return ordered point-index pairs.
arguments
    X (:,3) double
    Y (:,3) double
    tau (1,1) double {mustBePositive,mustBeFinite}
    mode (1,1) string {mustBeMember(mode,["none","tuple","triangle"])} = "none"
    count (1,1) double {mustBePositive,mustBeInteger} = 500
    seed (1,1) double {mustBeInteger,mustBeNonnegative} = 42
end
[A,ix] = compute_fpfh(X,tau);
[B,iy] = compute_fpfh(Y,tau);
nearest = knnsearch(B,A,'K',1,'Distance','euclidean');
pool = unique([ix iy(nearest)],'rows','stable');
assert(size(pool,1)>=count,'Insufficient distinct forward matches.')
switch mode
    case "none"
        pairs = pool(1:count,:);
    case "tuple"
        chosen = tuple_rows(X(pool(:,1),:),Y(pool(:,2),:),count,seed);
        pairs = pool(chosen,:);
    case "triangle"
        [f,fd] = knnsearch(B,A,'K',2,'Distance','euclidean');
        [r,rd] = knnsearch(A,B,'K',2,'Distance','euclidean');
        base = [(1:count)' nearest(1:count)];
        assert(isequal(f(1:count,1),base(:,2)))
        extra = expand([(1:size(A,1))' f(:,1)],fd,base,count);
        reverse = expand([r(:,1) (1:size(B,1))'],rd,[base;extra],count);
        rows = [base;extra;reverse];
        candidates = [ix(rows(:,1)) iy(rows(:,2))];
        assert(size(unique(candidates,'rows'),1)==3*count)
        distances = vecnorm(A(rows(:,1),:)-B(rows(:,2),:),2,2);
        scores = support(X(candidates(:,1),:),Y(candidates(:,2),:),tau);
        assert(nnz(scores>0)>=count,'Too few triangle-supported matches.')
        [~,order] = sortrows([-scores distances candidates]);
        pairs = candidates(order(1:count),:);
end
end

function rows = tuple_rows(A,B,count,seed)
% Collect new witnesses in discovery order, then restore candidate order.
n = size(A,1);
stream = RandStream('mt19937ar','Seed',seed);
seen = false(n,1);
rows = zeros(count,1);
k = 0;
left = 1000*n;
while left>0
    m = min(left,4096);
    t = randi(stream,n,3,m)';
    left = left-m;
    ok = true(m,1);
    for edge = [1 2;1 3;2 3]'
        i = t(:,edge(1));
        j = t(:,edge(2));
        dx = vecnorm(A(i,:)-A(j,:),2,2);
        dy = vecnorm(B(i,:)-B(j,:),2,2);
        ok = ok & 0.95*dx<dy & dy<dx/0.95;
    end
    for i = reshape(t(ok,:)',1,[])
        if seen(i), continue, end
        seen(i) = true;
        k = k+1;
        rows(k) = i;
        if k==count
            rows = sort(rows);
            return
        end
    end
end
error('Only %d of %d matches passed tuple screening.',k,count)
end

function out = expand(rows,d,used,count)
ratio = d(:,1)./max(d(:,2),eps);
ratio(d(:,2)<=eps) = 1;
available = find(~ismember(rows,used,'rows'));
assert(numel(available)>=count,'Insufficient new descriptor pairs.')
[~,order] = sortrows([ratio(available) d(available,1) rows(available,:)]);
out = rows(available(order(1:count)),:);
end

function score = support(X,Y,tau)
% Sum triangle support over pairs of the 12 strongest neighbors.
dx = pdist2(X,X);
dy = pdist2(Y,Y);
W = max(0,1-((dx-dy)/(2*tau)).^2);
W(min(dx,dy)<4*tau) = 0;
[~,neighbors] = maxk(W.*(W*W),12,2);
comb = nchoosek(1:12,2);
score = zeros(size(X,1),1);
for i = 1:size(X,1)
    j = neighbors(i,comb(:,1))';
    k = neighbors(i,comb(:,2))';
    weight = W(i,j)'.*W(i,k)'.*W(sub2ind(size(W),j,k));
    keep = weight>0;
    if ~any(keep), continue, end
    j = j(keep);
    k = k(keep);
    shape = min(angle_sine(X,i,j,k),angle_sine(Y,i,j,k));
    contribution = weight(keep).*shape;
    score(i) = sum(contribution(shape>=sind(15)));
end
end

function s = angle_sine(P,i,j,k)
a = P(j,:)-P(i,:);
b = P(k,:)-P(i,:);
s = vecnorm(cross(a,b,2),2,2)./(vecnorm(a,2,2).*vecnorm(b,2,2));
end

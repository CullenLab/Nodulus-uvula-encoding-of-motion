function STDplot(t,Y,color)

t = reshape(t,1,[]);
if size(Y,1) == length(t)
    Y = Y';
end

if size(Y,1)>1
    tt=[t t(length(t):-1:1)];
    mu = mean(Y,'omitnan');
    S = std(Y,'omitnan');%./sqrt(size(Y,1));  %plotting SE now
    mu(isnan(mu)) = 0;
    S(isnan(S)) = 0;
    
    M=mu+S;
    m=mu-S;

    Mm=[M m(length(m):-1:1)];

    %%

    fill(tt,Mm,color,'facealpha',0.2,'edgecolor',color,'edgealpha',0,'linestyle','-');
    hold on
    plot(t,mu,'color',color)
elseif size(Y,1)==1
    plot(t,Y,'color',color)    
end

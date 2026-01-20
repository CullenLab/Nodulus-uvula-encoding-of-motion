    function [BIC,VAF,Gain,Offset,vaf,gain,offset,Lat,out_est,out_show,input_shifted]=mul_reg(output,input,M,R,thr,multi_lat,step,method)
    if nargin<6
        multi_lat=ones(1,size(input,2));
        step=1;
        method = 'linear';
    end
    N=size(input,2);
    N_lat=max(multi_lat);
    before=-round(min(0,R(1)));
    after=round(max(0,R(2)));
    
    input=[zeros(before,N);input;zeros(after,N)];
    if size(output,1)==1
        output=output.';
    end

    warning off
    
    lat=round(R(1)):step:round(R(2));
        
    L=sum(diff(M'))+size(M,1);
    E=cumsum(diff(M')+1);
    S=[1,E(1:end-1)+1];
    IN=ones(L,N+1);
    OUT=zeros(L,1);
    
    for i=1:size(M,1)
        try
          OUT(S(i):E(i),:)=output(M(i,1):M(i,2),:);
        catch
            a=2;
        end
    end
    vaf=zeros(length(lat)^N_lat,1);
    gain=zeros(length(lat)^N_lat,N,1);
    offset=zeros(length(lat)^N_lat,1);
    Sub=cell(1,N_lat);
    for l=1:length(lat)^N_lat
        [Sub{:}]=ind2sub(ones(1,N_lat)*length(lat),l);
        idxs=cell2mat(Sub);
        for i=1:size(M,1)
            for j=1:N_lat
                I=find(multi_lat==j);
                IN(S(i):E(i),I+1)=input(M(i,1)+before+lat(idxs(j)):M(i,2)+before+lat(idxs(j)),I);
            end
        end
        out_tmp=OUT;
        in_tmp=IN;
        
        if thr<inf
            out_tmp(OUT<=thr)=[];
            in_tmp(OUT<=thr,:)=[];
        end
        switch method
            case 'linear'
                GO = in_tmp \ out_tmp;
                gain(l,:)=GO(2:end);
                offset(l)=GO(1);

            case 'ridge'
                 [~, GO , ~, ~] = leave_one_out_ridge_reg(out_tmp,in_tmp,0:100:1000);
                 gain(l,:)=GO(2:end);
                   offset(l)=GO(1);
            case 'non-negative'
                
                gain(l,:) = lsqnonneg(in_tmp(:,2:end)-ones(size(in_tmp,1),1)*mean(in_tmp(:,2:end)),out_tmp-mean(out_tmp));
                offset(l) = mean(out_tmp - in_tmp(:,2:end)*gain(l,:)');
                GO = [offset(l) gain(l,:)]';
                
            case 'non-positive'
                gain(l,:) = -lsqnonneg(in_tmp(:,2:end)-ones(size(in_tmp,1),1)*mean(in_tmp(:,2:end)),-(out_tmp-mean(out_tmp)));
                offset(l) = mean(out_tmp - in_tmp(:,2:end)*gain(l,:)');
                GO = [offset(l) gain(l,:)]';
                
                
        end
        
        est=in_tmp*GO;
        vaf(l) = 1 - (var(out_tmp - est)/var(out_tmp));
    end

    VAF = max(vaf(:));
    if ~isnan(VAF)
        Gain = gain(find(vaf==VAF,1),:);
        Offset = offset(find(vaf==VAF,1));

        [Sub{:}]=ind2sub(ones(1,N_lat)*length(lat),find(vaf==VAF,1));
        idxs=cell2mat(Sub);
        Lat=lat(idxs(multi_lat));
        for i=1:size(M,1)
            for j=1:N_lat
                I=find(multi_lat==j);
                IN(S(i):E(i),I+1)=input(M(i,1)+before+lat(idxs(j)):M(i,2)+before+lat(idxs(j)),I);
            end
        end


        GO(2:end)=Gain;
        GO(1)=Offset;
        out_est=IN*GO;
        if thr<inf
            out_est(out_est<=thr)=thr;
        end
        input_shifted=IN(:,2:end);
        out_show=OUT;
        NN=length(OUT);
    
        BIC = log(1/NN*(sum((OUT - out_est).^2))) + sum(size(input,2))/2*(log(NN))/NN;
    else
        VAF = 0;
        Gain = zeros(1,size(input,2));
        Offset = nan;
        Lat = 0;
        for i=1:size(M,1)
            for j=1:N_lat
                I=find(multi_lat==j);
                IN(S(i):E(i),I+1)=input(M(i,1)+before+lat(idxs(j)):M(i,2)+before+lat(idxs(j)),I);
            end
        end
        out_est = zeros(size(IN));
        input_shifted=IN(:,2:end);
        out_show = OUT;
        NN = length(OUT);
    
        BIC = 0;
    end
        
end

        
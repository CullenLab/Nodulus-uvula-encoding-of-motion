load('active_passive_motor_data.mat')

x_data = fr_mean_pre;
y_data = fr_mean_post;
mIN = min([x_data,y_data]);
mAX = max([x_data,y_data]);

in_tmp = linspace(mIN,mAX,100);
n_bt = 1000;
reg_line = zeros(length(in_tmp),n_bt);
for i = 1:n_bt
    idx = ceil(length(x_data)*rand(length(x_data),1));
    x_tmp = x_data(idx);
    y_tmp = y_data(idx);
    A = [x_tmp;ones(size(x_tmp))]'\y_tmp';
    reg_line(:,i) = [in_tmp;ones(size(in_tmp))]'*A;
end
% mIN = 0;
% mAX = 1400;
figure;STDplot2(in_tmp,reg_line,'b');
plot([mIN mAX],[mIN mAX],'k')
plot(x_data,y_data,'.k')
% xlim([0 200])
% ylim([0 200])
%%
figure; %bar graph
x = categorical({'Pre', 'Post'});
x = reordercats(x,{'Pre', 'Post'});
bar(x,fr_mean)
hold on
errorbar(fr_mean,fr_std/sqrt(length(x_data)),'.k')

%%
%bar graph active/passive/motor
sensitivity_mean(1,1)=nanmean(passive);
sensitivity_std(1,1)=nanstd(passive);

sensitivity_mean(1,2)=nanmean(active);
sensitivity_std(1,2)=nanstd(active);

sensitivity_mean(1,3)=nanmean(abs(motor2_pref));
sensitivity_std(1,3)=nanstd(abs(motor2_pref));

figure;
x = categorical({'Passive', 'Active', 'Motor'});
x = reordercats(x,{'Passive', 'Active', 'Motor'});
bar(x,sensitivity_mean)
hold on
errorbar(sensitivity_mean,sensitivity_std/sqrt(length(passive)),'.k')
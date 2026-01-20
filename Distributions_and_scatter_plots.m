load('Passive_vs_active_sens_and_phase_preferred.mat') %Data available from figshare

%histograms of distributions
figure;
subplot(2,1,1)
hist(x_passive_sensitivity,range(x_passive_sensitivity)/5.3)
hold on
xline(mean(x_passive_sensitivity))
box off
xlim([-80 80])
xlabel('Passive sensitivity')
ylabel('Number of cells')
ylim([0 20])

subplot(2,1,2)
hist(x_active_sensitivity,range(x_active_sensitivity)/5.4)
hold on
xline(mean(x_active_sensitivity))
box off
xlim([-80 80])
xlabel('Active sensitivity')
ylabel('Number of cells')
ylim([0 20])

%scatter plot with confidence intervals
x_data = x_passive_sensitivity; %*plot with confidence intervals
y_data = x_active_sensitivity;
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
figure;STDplot2(in_tmp,reg_line,'b');
plot([mIN mAX],[mIN mAX],'k')
plot(x_data,y_data,'.k')
xlim([-100 100])
ylim([-100 100])
xlabel('Passive sensitivity')
ylabel ('Active sensitivity')



%%
%bar graphs
sensitivity_mean(1,1)=nanmean(abs(x_passive_sensitivity));
sensitivity_std(1,1)=nanstd(abs(x_passive_sensitivity));
sensitivity_mean(1,2)=nanmean(abs(x_active_sensitivity));
sensitivity_std(1,2)=nanstd(abs(x_active_sensitivity));

figure;
x = categorical({'Passive', 'Active'});
x = reordercats(x,{'Passive', 'Active'});
bar(x,sensitivity_mean)
hold on
errorbar(sensitivity_mean,sensitivity_std/sqrt(length(x_passive_sensitivity)),'.k')


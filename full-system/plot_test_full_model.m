close all
Ts_log = 1e-4;                      
N = size(out.i_dq,1);                
t = (0:N-1).' * Ts_log;              


% Figure 1 -  DC-link voltage  
figure;
plot(t, out.vdc,'-g','LineWidth',1.6); hold on;
plot(t, out.vdc_ref,'--k','LineWidth',1.3); grid on

xlabel('Time (s)'); ylabel('V_{dc} (V)'); title('DC-link voltage');
legend('V_{dc}','V_{dc}^{*}','Location','southeast');

% Figure 2 - Inductor current
figure;
plot(t, out.i_in,'-g','LineWidth',1.6);  hold on; grid on;
plot(t, out.i_in_ref,'--k','LineWidth',1.3);

xlabel('Time (s)'); ylabel('i_{L} (A)'); title('Inductor current');
legend('i_{L}','i_{L}^{*}','Location','best');

% Figure 3 - Current reference and measured
figure
subplot(2,1,1)
plot(t, out.i_dq(:,1), '-g', 'LineWidth', 1.6); hold on   
plot(t, out.i_dq_ref(:,1), '--k', 'LineWidth', 1.3)            
ylabel('i_d (A)')
legend('i_d', 'i_d Ref')
grid on

subplot(2,1,2)
plot(t, out.i_dq(:,2), '-g', 'LineWidth', 1.6); hold on   
plot(t, out.i_dq_ref(:,2), '--k', 'LineWidth', 1.3)           
xlabel('time (s)'); ylabel('i_q (A)')
legend('i_q', 'i_q Ref')
grid on
set(gca, 'FontSize', 11)
title('Current reference and measured')

% figure 4 Torque reference and measured
figure
plot(t, out.T,  '-g', 'LineWidth', 1.6); hold on   
plot(t, out.T_ref, '--k',  'LineWidth', 1.3)            
xlabel('time (s)'); ylabel('T (Nm)')
legend('T', 'T Ref', 'Location', 'southeast')
grid on
title('Torque reference and measured')

set(findall(gcf,'-property','FontSize'),'FontSize',11)

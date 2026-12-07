close all
Ts_log = 1e-4;   
N = min(size(out.i_dq,1), size(out.i_dq_ref,1));   
t = (0:N-1).' * Ts_log;             
V_max = 780/sqrt(3);   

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

figure
subplot(2,1,1)
plot(t, out.Vref_dq(:,1), '-k', 'LineWidth', 1.3)          
ylabel('v_d (V)')
legend( 'v_d Ref')
grid on

subplot(2,1,2)
plot(t, out.Vref_dq(:,2), '-k', 'LineWidth', 1.3)            
xlabel('time (s)'); ylabel('v_q (V)')
legend( 'v_q Ref')
grid on
set(gca, 'FontSize', 11)
title('Voltage reference and measured')

figure

plot(t, out.T,  '-g', 'LineWidth', 1.6); hold on   
plot(t, out.T_ref, '--k',  'LineWidth', 1.3)            
xlabel('time (s)'); ylabel('T (Nm)')
legend('T', 'T Ref', 'Location', 'southeast')
grid on
title('Torque reference and measured')

set(findall(gcf,'-property','FontSize'),'FontSize',11)

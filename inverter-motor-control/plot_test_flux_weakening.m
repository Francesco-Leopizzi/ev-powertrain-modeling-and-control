close all
Ts_log = 1e-4;                       
N = min(size(out.i_dq,1), size(out.i_dq_ref,1));                 
t = (0:N-1).' * Ts_log;              
V_max = 780/sqrt(3);   


Vmod = out.v_mod(:);
N    = numel(Vmod);
Vd   = out.Vref_dq(:,1);
Vq   = out.Vref_dq(:,2);
Vref = sqrt(Vd.^2 + Vq.^2);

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






Vmax = 780/sqrt(3);   
Tsim = 0.4;        
Tzoom = 3e-2;       

c_des = [0.85 0.33 0.10];   
c_sat = [0.00 0.20 0.60];   
c_lim = [0.70 0.10 0.10];   
c_d   = [0.00 0.45 0.70];
c_q   = [0.10 0.55 0.20];


figure 

% ===== (1,1) moduli - ZOOM transient =====
subplot(2,2,1);
plot(t, Vmod, '-', 'Color', c_des); hold on; grid on;
plot(t, Vref, '-g');
yline(Vmax, '--', 'Color', c_lim, 'LineWidth', 1.4);
xlim([0 Tzoom]);
ylim([0, max(Vmod(t<=Tzoom))*1.05]);
xlabel('Time (s)'); ylabel('Voltage amplitude (V)');
title('Voltage amplitude - startup transient (zoom)');
legend('|V^{*}| (pre-sat)','|V_{ref}| (post-sat)','V_{max}', ...
       'Location','northeast');

% ===== (1,2) modul - steady state =====
subplot(2,2,2);

plot(t, Vref, '-g'); grid on;
yline(Vmax, '--', 'Color', c_lim, 'LineWidth', 1.4);hold on;
plot(t, Vmod, '--k'); 
xlim([Tzoom Tsim]);
ylim([400 Vmax*1.05]);   
xlabel('Time (s)'); ylabel('Voltage amplitude (V)');
title('Voltage amplitude - steady state');
legend('|V^{*}|','V_{max}','|V_{ref}|','Location','southeast');

%  (2,1) component - ZOOM transient 
subplot(2,2,3);
plot(t, Vd, '-', 'Color', c_d); hold on; grid on;
plot(t, Vq, '-', 'Color', c_q);
yline( Vmax, ':', 'Color', c_lim, 'LineWidth', 1.2);
yline(-Vmax, ':', 'Color', c_lim, 'LineWidth', 1.2);
xlim([0 Tzoom]);
xlabel('Time (s)'); ylabel('V_{d}, V_{q} (V)');
title('dq components - startup transient (zoom)');
legend('V_{d,ref}','V_{q,ref}','\pm V_{max}','Location','east');

% (2,2) component - steady state 
subplot(2,2,4);
plot(t, Vd, '-', 'Color', c_d); hold on; grid on;
plot(t, Vq, '-', 'Color', c_q);
yline(Vmax, '--', 'Color', c_lim, 'LineWidth', 1.4);
xlim([Tzoom Tsim]);
xlabel('Time (s)'); ylabel('V_{d}, V_{q} (V)');
title('dq components - steady state');
legend('V_{d,ref}','V_{q,ref}','\pm V_{max}','Location','east');


figure

plot(t, out.T,  '-g', 'LineWidth', 1.6); hold on  
yline(7.478 , '--k');
xlabel('time (s)'); ylabel('T (Nm)')
legend('T simulated','T computed', 'Location', 'southeast')
grid on
title('Torque')

set(findall(gcf,'-property','FontSize'),'FontSize',11)
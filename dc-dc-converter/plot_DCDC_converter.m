t = out.tout;            

% Figura 1 -DC-link voltage
figure;
plot(t, out.vdc,'-g','LineWidth',1.6); hold on; grid on;
plot(t, out.vdc_ref,'--k','LineWidth',1.3); 

xlabel('Time (s)'); ylabel('V_{dc} (V)'); title('DC-link voltage');
legend('V_{dc}','V_{dc}^{*}','Location','southeast');

% Figur2 2 - Inductor Current
figure;
plot(t, out.i_in,'-g','LineWidth',1.6);  hold on; grid on;
plot(t, out.i_in_ref,'--k','LineWidth',1.3);

xlabel('Time (s)'); ylabel('i_{L} (A)'); title('Inductor current');
legend('i_{L}','i_{L}^{*}','Location','best');

% Figure 3 - Iload (ramp slew-rate >= 50 ms)
figure;
plot(t, out.iLoad,'-g'); grid on;
xlabel('Time (s)'); ylabel('i_{Load} (A)'); title('Load current (\geq 50 ms)');

% Figure 4 - Output current io
figure;
plot(t, out.io,'-g','LineWidth',1.6); hold on; grid on
plot(t, out.io_ref,'--k','LineWidth',1.3);
xlabel('Time (s)'); ylabel('i_{o} (A)'); title('Output current');
legend('i_{o}','i_{o}^{*}','Location','best');
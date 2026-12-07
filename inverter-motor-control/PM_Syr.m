clc
clear all
close all

load Data11.mat

%plotting of the 3D flux maps
figure
subplot(1,2,1)
mesh(Id,Iq,Fd),hold on
% plot3(Id(128,:),Iq(128,:),Fd(128,:),'k','LineWidth',3)                 %to visualize lambdad(id!=0, iq=0)
% plot3(Id(1:end, 1), Iq(1:end, 1), Fd(1:end, 1), 'k', 'LineWidth', 3)   %(dove Id=0), varia la Iq (righe da 1 a fine)
xlabel('$i_d$ (A)', 'FontSize', 15 , 'Interpreter', 'latex');ylabel('$i_q$ (A)','FontSize', 15 ,'interpreter','latex');zlabel('\lambda_d (Vs)');
view(3)

% Mappa di Fq (Grafico di destra) 
subplot(1,2,2)
mesh(Id,Iq,Fq), hold on

% plot3(Id(128,:), Iq(128,:), Fq(128,:), 'k', 'LineWidth', 3)  %to visualize lambdad(id!=0, iq=0)
%plot3(Id(1:end, 1), Iq(1:end, 1), Fq(1:end, 1), 'k', 'LineWidth', 3) %(dove Id=0), varia la Iq (righe da 1 a fine)

xlabel('$i_d$ (A)', 'FontSize', 15 , 'Interpreter', 'latex');ylabel('$i_q$ (A)','FontSize', 15 ,'interpreter','latex');zlabel('\lambda_q (Vs)');
view(3)

% Definiamo le coordinate del punto di intersezione (punto di zero)
id_zero = Id(128, 1);
iq_zero = Iq(128, 1);

%Sul grafico di Fd 
subplot(1,2,1);
fd_zero = Fd(128, 1); % Il flusso d a corrente zero (Fm)
plot3(id_zero, iq_zero, fd_zero, 'ro', 'MarkerSize', 5, 'MarkerFaceColor', 'r');

% Sul grafico di Fq
subplot(1,2,2);
fq_zero = Fq(128, 1); % Il flusso q a corrente zero 
plot3(id_zero, iq_zero, fq_zero, 'ro', 'MarkerSize', 5, 'MarkerFaceColor', 'r');

% Find the value of the flux for the provided currents 
Fm0_d = interp2(Id,Iq,Fd,0,0)
Fm0_q = interp2(Id,Iq,Fq,0,0)

%number of pole pairs
pole_pairs = p;

%stator resistance 
Rs;

%MTPA and MTPV trajectory
figure
T=1.5*p*(Fd.*Iq-Fq.*Id);
[c1,h1]=contour(Id,Iq,T,'r','LevelStep',1);
set(gca,'DataAspectRatio',[1 1 1])
hold on,grid on
plot(id_KtMax,iq_KtMax,'b',id_KvMax,iq_KvMax,'k')
legend('T','MTPA','MTPV')
xlabel('i_d (A)');ylabel('i_q (A)');
ylim([0, 6.5]);

%%  INDUCTANCES

%Definition of apparent and differential inductances 
%To evaluate the apparent inductance, according to the magnetic model we
%have to remove from the total flux the one which comes from the magnet.


Ld = (Fd(128,:)-Fm0_d)./Id(128,:);
Lq = (Fq(1:end, 1)-Fm0_q)./Iq(1:end, 1);

ld = diff(Fd(128,:))./diff(Id(128,:));
lq = diff(Fq(1:end, 1))./diff(Iq(1:end, 1));

%diff fuction reduces the length of 1
Id_der = Id(128,1:end-1);
Iq_der = Iq(1:end-1,1);

% Plot the apparent and differential inductances on varying the current
%Aware of the symmetry wrt the current axis we do our consideration only 
% for positive currents

figure
subplot(211) 
plot(Id(128,:),Fd(128,:)),hold on
coeff = polyfit(Id(128,:),Fd(128,:),1);
y = polyval(coeff,Id(128,:));
plot(Id(128,:),y,'r--')
xline(2,'--')
xlabel('$i_d$ (A)', 'FontSize', 15 , 'Interpreter', 'latex')
legend('Fd real','Fd approx')
title('Flux on d axis')

subplot(212)
plot(Id(128,:),Ld),hold on,zoom on,grid on
plot(Id_der,ld)
xline(2,'--')
xlabel('$i_d$ (A)', 'FontSize', 15 , 'Interpreter', 'latex')
legend('Ld','ld')

figure
subplot(211) 
plot(Iq(128:end,1),Fq(128:end,1)),hold on
coeff = polyfit(Iq(128:end,1),Fq(128:end,1),1);
y = polyval(coeff,Iq(128:end,1));
plot(Iq(128:end,1),y,'r--')
xline(2,'--')
xlabel('$i_q$ (A)', 'FontSize', 15 , 'Interpreter', 'latex')
legend('Fq real','Fq approx')
title('Flux on q axis')

subplot(212)
plot(Iq(128:end,1),Lq(128:end)),hold on,zoom on,grid on
plot(Iq_der(128:end),lq(128:end))
xline(2,'--')
xlabel('$i_q$ (A)', 'FontSize', 15 , 'Interpreter', 'latex')
legend('Lq','lq','nominal point')

%Nominal value (good trade off between linear trait and saturation region)
%differential inductance d
ld_nom  =0.376
%apparent inductance d
Ld_nom = 0.501

%differential inductance q
lq_nom  =0.058
%apparent inductance q
Lq_nom = 0.069

% For FOC calibration (parameters of the PI regulators) we need the
% differential inductances while motor control simulation I will use the
% apparent inductance



%% OPERATING CYCLE -->INVERTER CONSTRAINT

Tmax = max(Cycle_T)
%Based on the torque map and on the MTPA I find the corresponding dq current
I_T_max = [2.85 ,3.93]; % [id, iq]  %ensure a torque of around 12.84Nm (10% higher than the maximum required)
I_max = norm([I_T_max])


% At base speed we have Vmax = flux_max * wbase
%The maximum flux is related to the currents 
rated_flux = norm([interp2(Id,Iq,Fd,I_T_max(1),I_T_max(2)),interp2(Id,Iq,Fq,I_T_max(1),I_T_max(2))])


%fissiamo il Vdc_max leggermente sotto 800 per avere un margine di sicurezza e ricaviamo la w_base



Vdc_max = 780  
V_max  =Vdc_max/sqrt(3)
wbase=V_max/rated_flux
w_base_mech=(60*wbase)/(2*pi*p)


Id_FW = linspace(I_T_max(1),0.42,1000);   %from MTPA to current on mtpv 
Iq_FW = sqrt(I_max^2-Id_FW.^2);           %percorrendo il perimetro di un cerchio di raggio I_max nel piano i_d-i_q. Fai variare la corrente I_d (da quella del punto di lavoro MTPA fino a tutta la corrente negativa possibile) e calcoli la corrispondente I_q usando il Teorema di Pitagora, per assicurarti che il vettore corrente totale non superi mai I_max.

Fd_FW = interp2(Id,Iq,Fd,Id_FW,Iq_FW);    %Per ogni combinazione di I_d e I_q calcolata sopra, vai a leggere qual è il vero flusso magnetico (F_d e F_q) generato all'interno del motore.
Fq_FW = interp2(Id,Iq,Fq,Id_FW,Iq_FW);

delta=atan2(Fq_FW,Fd_FW); %angolo flussi con asse d 
gamma=atan2(Iq_FW,Id_FW); %angolo correnti con asse d

F_FW =sqrt(Fd_FW.^2+Fq_FW.^2);  %calcoli il modulo totale del flusso magnetico  con Pitagora.
w_FW = (V_max)./F_FW;           %I am neglecting the stator resistance
w_FW_mecc=(w_FW*60)/(2*pi*p);


%equivalent form to compute the torque in FW
%Tmaxi=(3/2*p*V_max_limit*I_max*sin(gamma-delta)./w_FW);
%_FW = 1.5*p.*F_FW.*I_max.*sin(gamma-delta);
T_FW = 1.5*p*(Fd_FW.*Iq_FW - Fq_FW.*Id_FW);


%PLOTTING
figure
[c1,h1] = contour(Id,Iq,T,'r','LevelStep',1);hold on ;
h=plot(id_KtMax,iq_KtMax,'b',id_KvMax,iq_KvMax,'g',Id_FW,Iq_FW,'b--');
h(2).LineWidth = 2;
h(1).LineWidth = 2;
h(3).LineWidth = 2;
legend('T','MTPA','MTPV','I_{max}')
xlim([0,inf]),ylim([0,Inf])      %to limit the plot inside the 1nd quadrant
xlabel('i_d (A)');ylabel('i_q (A)');

figure
plot(Cycle_n,Cycle_T,'o','MarkerEdgeColor','k','MarkerFaceColor','g'),hold on,grid on
plot(linspace(0,w_base_mech,1000),12.84*ones(1000,1),'r')  %approximated torque capability in FW
plot(linspace(0,w_base_mech,1000),-12.84*ones(1000,1),'r')
% plot(linspace(w_base_mech,5000,1000),(12.84.*w_base_mech)./linspace(w_base_mech,5000,1000),'g')
% plot(linspace(w_base_mech,5000,1000),(-12.84.*w_base_mech)./linspace(w_base_mech,5000,1000),'g')
plot(w_FW_mecc,T_FW,'r')
plot(w_FW_mecc,-T_FW,'r')
xlim([0 8000]);
xlabel('n (rpm)'),ylabel('T (Nm)')

figure
subplot(211)
plot(gamma,F_FW,'k'),grid on,zoom on
ylabel('\lambda (Vs)','FontSize',12)
xlabel('\gamma (rad)','FontSize',12)
subplot(212)
plot(gamma,T_FW,'k'),grid on,zoom on
ylabel('max T (Nm)','FontSize',12)
xlabel('\gamma (rad)','FontSize',12)


%Minimum Switching frequency determination
RPM_max = max(Cycle_n);

fs_min = 20*RPM_max/60*p  

%modulation minimum frequency index=20+2(safety margin). From the maximum mechanical frequency 
% multiplied by the pole pairs I get the maximum electrical frequency that 
% my inverter must produce


% current control calibration
fs_min=10000
fb=0.1*fs_min           %frequenza di banda 
wb=0.1*fs_min*2*pi      % current control bandwidth

kpid=wb*ld_nom           % proportional gain
kiid=0.05*kpid*wb         % integral gain

kpiq=wb*lq_nom           % proportional gain
kiiq=0.05*kpiq*wb         % integral gain


%stiamo generando un offset casuale a ogni avvio dello script, così la robustezza del nostro  algoritmo di controllo
enc_offset=rand*2*pi;


save Data_PM_SyR     
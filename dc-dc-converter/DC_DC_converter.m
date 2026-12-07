clc
close all
clear all

load Data11.mat

%% TASK1
% Sizing of the input inductor of the DC-DC converter. Computation of the 
% voltage stress for power devices and define the rated voltage of power devices.
% Computation of the current stress for the power devices and the input
% inductor.
%Power devices include power diodes,power MOSFET and IGBT 

% d (duty cycle)
% convenzione transistor superiore

d = DCDC_vbatt/DCDC_vout
fs = DCDC_fsw*1000   %[Hz]
Pout = DCDC_Pmax_kW*1000  %[W]


% P_in (input power)
% Dalla P_max con efficienza stimata a 0.95, troviamo P_in
eta = 0.95
P_in = Pout / eta   %[W]

% I_in_rated (input rated current = average inductor current)
I_in_rated = P_in/DCDC_vbatt   %[A]

% dI_in (ripple)
dI_in =  I_in_rated * DCDC_dIbatt/100    %[A]

% Computation of L (inductance)
L = 1/dI_in * (DCDC_vout*(1-d)*d)/fs

%current stress on L
I_L_avg = I_in_rated
I_L_ripple_rms = dI_in / (2*sqrt(3))
I_L_rms = sqrt(I_L_avg^2 + I_L_ripple_rms^2)

% I_load si trova come P_out/DCDC_vout
I_load = Pout/DCDC_vout   %[A] 

%current stress on D1
I_D1_avg= d*I_L_avg
I_D1_rms = sqrt(d)*I_L_rms

%current stress on T2
I_T2_avg = (1-d)*I_L_avg
I_T2_rms = sqrt(1-d)*I_L_rms

%current stress on the output capacitor
% I_Co = I_D1 - I_L
I_Co_avg = 0   %for capacitor charge balance
I_Co_rms = sqrt(I_D1_rms^2 - I_load^2)

%Voltage stress on T1 and D1 (maximum applied voltage at their ends)
V_power_devices = DCDC_vout


%% TASK2 Design of the DC-DC converter cascaded control.

%Design of the inner current control loop 

%OPEN LOOP approach
%I set the crossover frequency at 1/10 of the switching one (ensure a good
% phase margin) imposing the proportional gain
f_ci=fs/10
wci = 2*pi*fs/10
kpi = L*wci
% wc_i is approximated as kpi/L since the converter pole occurs at much
% higher frequency

%Then I impose the controller zero at 1/10 of the converter pole 
%delay introduced by the converter Tau_d = 1.5*Ts
Tau_d = 1.5/(fs)
wzi = 1/(10*Tau_d)

%Calculate the integral gain 
kii = wzi *kpi

%check of crossover frequency and phase margin
s = tf('s');
HOL_i = zpk(kpi*(s+wzi)/((L*s^2)*(1+s*Tau_d)))
bode(HOL_i),zoom on,grid on

%Design of the outer voltage control loop 

%First of all we set the crossover frequency at 1/10 of the current, that
%is 1/10 of the switching frequency
%bandwidth loop to ensure the outer loop to be slower
wcv = 2*pi*fs/(10*10)

%I compute accordingly the proportional gain since wcv =kpv/Co
kpv = (DCDC_Co*10^-6)*wcv

%Then I impose a phase margin of 60 degree by setting wzv
wzv = wcv/sqrt(3)

%I finally compute the integral gain
kiv = kpv*wzv

% check on crossover frequency
HOL_v = zpk(kpv*(s+wzv))/((DCDC_Co*(10^-6)*s^2))
figure
bode(HOL_v),zoom on,grid on

save Data_DCDC_converter

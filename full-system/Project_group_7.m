clear, clc,close all
load Data11.mat

%% DC-DC Converter

Vbat = DCDC_vbatt;
Co = DCDC_Co/10^6;
fs = DCDC_fsw*1000;
Ts = 1/fs;
TimeEnable = 20/1000; 

P_out_rated = DCDC_Pmax_kW; 
Pin = P_out_rated*1000/0.95;

percentuale_ripple_corrente = DCDC_dIbatt;
Iin_rated = Pin/Vbat;
IinMax = 1.3*Iin_rated;
I_o_rated = P_out_rated*1000/DCDC_vout;
delta_Iin_rated = Iin_rated*percentuale_ripple_corrente/100;

VdcSetpoint = DCDC_vout;
Trise = 50/1000;

D_nom = 1 - (Vbat / VdcSetpoint);
Lin = Vbat*D_nom/(delta_Iin_rated*fs);


%% DC-DC Converter CONTROL LOOP

f_ci = fs/10;
Tau_d = 1.5*Ts;

wci = 2*pi*f_ci;

kpi = Lin*wci;
wzi = 1/(10*Tau_d);
kii = wzi*kpi;

f_cv = f_ci/10;
wcv = 2*pi*f_cv;
wzv = wcv/sqrt(3);
kpv = Co*wcv;
kiv = kpv *wzv;
a = 1.77*10^4;

%% motor flux

Fm0_q = interp2(Id,Iq,Fq,0,0); 
Fm0_d = interp2(Id,Iq,Fd,0,0);
enc_offset = rand*2*pi;


%% LUT

Ld_MTPA = interp2(Id, Iq, Fd, id_KtMax, iq_KtMax); 
Lq_MTPA = interp2(Id, Iq, Fq, id_KtMax, iq_KtMax);
T_KtMax = 1.5 * p * (Ld_MTPA .* iq_KtMax - Lq_MTPA .* id_KtMax);

vettore_Fd = Fd(1,:);
vettore_Fq = Fq(:,1);
vettore_id = Id(1,:);
vettore_iq = Iq(:,1);

Fd_min = min(Fd(:));  Fd_max = max(Fd(:));   
Fq_min = min(Fq(:));  Fq_max = max(Fq(:));

id_max = Id(1,end);
id_min = Id(1,1);

iq_max = Iq(end,1);
iq_min = Iq(1,1);

Tmax = 12.84;
Tmin = T_KtMax(1);
Id = Id.';
Iq = Iq.';



%% Covariant inversion of flux map (inverse 2-D LUT e-motor)

[IDm, IQm] = meshgrid(vettore_id, vettore_iq);


Fid = scatteredInterpolant(Fd(:), Fq(:), IDm(:), 'natural', 'none');
Fiq = scatteredInterpolant(Fd(:), Fq(:), IQm(:), 'natural', 'none');


ld_vec = linspace(min(Fd(:)), max(Fd(:)), 256);
lq_vec = linspace(min(Fq(:)), max(Fq(:)), 256);
[LD, LQ] = ndgrid(ld_vec, lq_vec);         
id_tab = Fid(LD, LQ);
iq_tab = Fiq(LD, LQ);


id_tab = fillmissing(fillmissing(id_tab,'nearest',1),'nearest',2);
iq_tab = fillmissing(fillmissing(iq_tab,'nearest',1),'nearest',2);

%round-trip validation 
Gid = griddedInterpolant({ld_vec, lq_vec}, id_tab, 'linear');
Giq = griddedInterpolant({ld_vec, lq_vec}, iq_tab, 'linear');
e_id = abs(Gid(Fd(:), Fq(:)) - IDm(:));
e_iq = abs(Giq(Fd(:), Fq(:)) - IQm(:));
% fprintf('Round-trip: err id max %.2e / mediano %.2e A | err iq max %.2e / mediano %.2e A\n', ...
%         max(e_id), median(e_id), max(e_iq), median(e_iq));


%% PI FOC control

fb = 1000;  
wb = 2*pi*fb;         
ld_nom = 0.376;
lq_nom = 0.058;

kpid = wb * ld_nom;               
kiid = 0.05*kpid * wb;                       

kpiq = wb * lq_nom;             
kiiq = 0.05*kpiq * wb;                        

%% INVERTER

Ts_inv = 1/10000;
Imax = 4.8546; 



%% test below base speed

n_below = 1000;

%% test flux weakening

n_fw = 3.499458159891537e+03;
id_fw =1.135135135135135;
iq_fw =4.720049599843390;

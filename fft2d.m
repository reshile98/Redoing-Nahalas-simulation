%% Finding the advancement of heat-field in the grid for a time step - dt.

%%% Arguments:
% dt - The time step
% HF - Heat-field of the grid at a given time. Matrix of size W*L

%%% Output:
% dHF - The change in the heat field (HF)

function dHF = fft2d(dt,HF)

arguments
    dt (1,1) {mustBeFloat}
    HF (:,:) {mustBeFloat}
end

v = size(HF'); % Gettting the shape of HF
Nx = v(1);
Ny = v(2);

HF_tilda = fft2(HF); % Getting the Fourier-Transform of HF

% Creating an array for the discrete F.T, for the X axis, by case
if rem(Nx, 2) ==0
  kap_x = (2*pi/Nx)*[-Nx/2:Nx/2-1];
  kap1x = fftshift(kap_x)';
else
  kap_x = (2*pi/Nx)*[-(Nx-1)/2:(Nx-1)/2]; 
  kap1x = fftshift(kap_x);
  kap1x=[0 kap1x(1:end-1)]';
end

% Exactly the same, for the Y axis
if rem(Ny, 2) ==0
  kap_y = (2*pi/Ny)*[-Ny/2:Ny/2-1];
  kap1y = fftshift(kap_y)';
else
  kap_y = (2*pi/Ny)*[-(Ny-1)/2:(Ny-1)/2]; 
  kap1y = fftshift(kap_y);
  kap1y=[0 kap1y(1:end-1)]';
end
  
% Calculating the advancement operator, by advancing each F.T mode wave
a = exp((2*dt*(cos(kap1x)-1)))*exp((2*dt*(cos(kap1y)-1)))';

% Applying the advancement to the whole HF~
dHF_tilda = a.*HF_tilda';


% Returning te reverse F.T
dHF = ifft2(dHF_tilda');


%{
end

H = [1,2,3,4;
     1,2,3,4;
     1,2,3,4];
dt = 0.1;

a = fft2d1(dt,H)

should print:
a =

    1.3461    2.0164    2.9836    3.6539
    1.3461    2.0164    2.9836    3.6539
    1.3461    2.0164    2.9836    3.6539
%}
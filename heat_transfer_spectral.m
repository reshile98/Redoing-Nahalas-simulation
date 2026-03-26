%{
%  Function to calculate the heat transfer and redistribution of heat in
the grid in a given time step
Uses fft2d in order to do it in the Fourier domain.
Uses circular BC

%}

%%% Arguments:
% L, W - Length and width of the system, with unit of resistor
% Dt - The infinitesimal time step
% Q - One dimensional array of size (2*L*W - L - W). The distribution of heat before the time step. Assuming the order is:
% ( * are junctions and numbers are the resistors)
% * 7 * 10 *
% 1   3    5
% * 8 * 11 *
% 2   4    6
% * 9 * 12 *

%%% Output:
% Q - The redistributed heat


function [Q] = heat_transfer_spectral(L,W,Dt,Q)

arguments
    L (1,1) {mustBeInteger}
    W (1,1) {mustBeInteger}
    Dt (1,1) {mustBeFloat}
    Q (1,:) {mustBeFloat}
end

% Setting a matrix for the heat distribution.
% The indexing includes the nodes AND the resistors, even thogh only the
% resistors have a value of heat.
% For the same physical grid as in the example in the arguments doc. the
% indexing is:
% 
% (1,1) [1,2] (1,3) [1,4] (1,5)
% [2,1] (2,2) [2,3] (2,4) [2,5]
% (3,1) [3,2] (3,3) [3,4] (3,5)
% [4,1] (4,2) [4,3] (4,4) [4,5]
% (5,1) [5,2] (5,3) [5,4] (5,5)
%
% () are nodes and [] are resistors.
%
% We can clearly see that every elemnt where the indexes sum to an even
% number is a node and shouldn't have a value. Also, the resistors with an
% even first index are the vertical ones, and the resistors with an odd
% firsl index are the horizontal onse.
heat = zeros(2*W-1,2*L-1);

% Dividing the array Q into two matrices, one to represent the heat from 
% the vertical resistors and the other for the horizontal ones.
Q_ver = reshape(Q(1:(W-1)*L), W-1, L);
Q_hor = reshape(Q((W-1)*L+1:end), W, L-1);

% Inserting into the heat matrix
heat(2:2:end, 1:2:end) = Q_ver;     % even i and odd j - vertical
heat(1:2:end, 2:2:end) = Q_hor;     % odd i and even j - horizontal

% This is the heat map before diffusion, odd sites are empty:
% figure(22); imagesc(heat);
% colorbar;

% This measures the total heat before diffusion:
% sum(sum(heat))

% Advancing the heat in time. See doc. in duout
heat = fft2d(Dt,heat);

% Total heat after diffusion:
% sum(sum(heat))

% This is the heat map after diffusion, odd sites are hot too:
% figure; imagesc(heat);
% colorbar;

% Setting a matrix used to calculate the redistribution of heat in the junction
% The added layer is for the heat from the junctions on the edges.
heat1 = zeros(2*W+1,2*L+1);

% Dividing the heat from every junction to the four resistors connected to it, and erasing it.

% Even-even indexes
heat1(1:2:2*W, 2:2:2*L) = heat1(1:2:2*W, 2:2:2*L) + heat(1:2:2*W, 1:2:2*L)./4;
heat1(3:2:2*W+1, 2:2:2*L) = heat1(3:2:2*W+1, 2:2:2*L) + heat(1:2:2*W, 1:2:2*L)./4;
heat1(2:2:2*W, 1:2:2*L) = heat1(2:2:2*W, 1:2:2*L) + heat(1:2:2*W, 1:2:2*L)./4;
heat1(2:2:2*W, 2:2:2*L+1) = heat1(2:2:2*W, 2:2:2*L+1) + heat(1:2:2*W, 1:2:2*L)./4;
heat(1:2:2*W, 1:2:2*L) = 0;

% Odd-odd indexes
heat1(2:2:2*W-1, 3:2:2*L-1) = heat1(2:2:2*W-1, 3:2:2*L-1) + heat(2:2:2*W-1, 2:2:2*L-1)./4;
heat1(4:2:2*W+1, 3:2:2*L-1) = heat1(4:2:2*W+1, 3:2:2*L-1) + heat(2:2:2*W-1, 2:2:2*L-1)./4;
heat1(3:2:2*W, 2:2:2*L-1) = heat1(3:2:2*W,   2:2:2*L-1) + heat(2:2:2*W-1, 2:2:2*L-1)./4;
heat1(3:2:2*W, 4:2:2*L+1) = heat1(3:2:2*W,   4:2:2*L+1) + heat(2:2:2*W-1, 2:2:2*L-1)./4;
heat(2:2:2*W-1, 2:2:2*L-1) = 0;

% Updating the heat matrix
heat = heat+heat1(2:end-1,2:end-1);

% Using circular B.C., to prevent heat "leaking" out of the system
heat(1:2:2*W , end-1) = heat(1:2:2*W, end-1) + heat1(2:2:2*W, 1);
heat(1:2:2*W, 2) = heat(1:2:2*W, 2) + heat1(2:2:2*W, end);
heat(end-1, 1:2:2*L) = heat(end-1, 1:2:2*L) + heat1(1, 2:2:2*L);
heat(2, 1:2:2*L) = heat(2, 1:2:2*L) + heat1(end, 2:2:2*L);


% This is a heat map after the heat of the odd site has been taken to the even
%figure(24); imagesc(heat)
%colorbar

% Doing the reverse of what we did at the beginning, to update Q

Q_ver = heat(2:2:end, 1:2:end);
Q_hor = heat(1:2:end, 2:2:end);
Q(1:(W-1)*L) = reshape(Q_ver,1,[]);
Q((W-1)*L+1:end) = reshape(Q_hor,1,[]);

%{
end

L=3;
W=4;
Dt = 0.01;
Q = [1,2,3,4,5,10,7,8,9,10,11,12,13,14,15,16,17];

asdf= heat_transfer_spectral(L, W, Dt, Q)

Should print:
asdf =

  Columns 1 through 8

    1.1937    2.1493    3.1716    4.2573    5.1766   10.1010    7.0227    7.9686

  Columns 9 through 16

    9.0006    9.8673   10.7927   11.8026   12.7798   13.7939   14.7275   15.7328

  Column 17

   16.7018
%}
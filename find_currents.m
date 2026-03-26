%% Finds the currents running through the grid and using Joule heating, where heat = kappa × I² × R

%%% Arguments:
% V - A vector of all the voltage on the junctions - size of W*L. We assume the order:
% ( -- and | are resistors and numbers are the junctions)
%
% R_in      Exit resistors
%  ↓↓            ↓↓
%  --1 -- 4 -- 7 
%    |    |    | \
%    |    |    |  \
%  --2 -- 5 -- 8 -- Exit
%    |    |    |  /
%    |    |    | /
%  --3 -- 6 -- 9 
%
% L - Length of grid
% W - width of grid
% R_in - A vector of the resistence of the entrance resistors - size of W
% R - A vector of the resistence of all resistors in the grid + the exit resistors
% - size of (2*W-1)*L. We assume the order:
% ( * are junctions and numbers are the resistors)
%
% * 7 * 10 * 13
% 1   3    5
% * 8 * 11 * 14
% 2   4    6
% * 9 * 12 * 15
%
% kappa - The thermal conductivity coefficient. Not really needed, usually just equals 1

%%% Output:
% current - A list of all the currents going through the resistors in the
% grid, with the same order.
% current_in - The same, for the  "input" resistors
% heat -  A list of the heat coming from each individual node, with the same order.
% heat_in - The same, for the "input" nodes.

function [current,current_in,heat,heat_in] = find_currents(V, L, W, R_in, R,kappa)

arguments
    V (1, :) {mustBeFloat}
    L (1,1) {mustBeInteger}
    W (1,1) {mustBeInteger} 
    R_in (1,:) {mustBeFloat}
    R (1,:) {mustBeFloat}
    kappa (1,1) {mustBeFloat}
end

NR = (2 * W - 1) * L;  % (Number Resistors): number of the resistors, with the 
NN = L * W;            % (Number Nodes): number of junctions in the physical system

current = zeros(1,NR);

n_ver = (W - 1) * L;  % number of vertical links
n_hor = W * (L - 1);  % number of horizontal (inter-row) links

% Reshaping V from a 1d vector to a matrix that looks like the real grid
V_mat = reshape(V(1:NN), W, L);

% Reshaping R from a 1d vector into two matrixes that look like the real
% resistors grid. One for vertical resistors, one for the horizontal.
R_ver = reshape(R(1:n_ver), W-1, L);
R_hor = reshape(R(n_ver+1:n_ver+n_hor), W, L-1);

% I = V_OnResistor / R
current_ver = (V_mat(1:end-1, :) - V_mat(2:end, :)) ./ R_ver;
current_hor = (V_mat(:, 1:end-1) - V_mat(:, 2:end)) ./ R_hor;

% Placing the currents in a vector with the same order as the resistance
current(1:n_ver) = reshape(current_ver, 1, []);
current(n_ver+1: n_ver+n_hor) = reshape(current_hor, 1, []);

heat = kappa * current .^2 .*R;

% For the exits
current(NR-W+1:end) = V(NN-W+1:NN)./R(NR-W+1:end);
heat(NR-W+1:end) = kappa*current(NR-W+1:end).^2 .* R(NR-W+1:end);

% For the entrance

V_in = repmat(V(end), [1,W]);
current_in = (V_in-V(1:W)) ./ R_in;
heat_in = kappa * current_in .^2 .*R_in;

%{
end

V = [1,2,3,1];
L = 2;
W = 2;
R_in = [1,1];
R = ones(6,1);
kappa = 0.5;


[as,df,gh,jk] = Find_currents(V, L, W, R_in, R, kappa)

Should print:
as =

    -1     2    -2     1     3     1


df =

     0    -1


gh =

    0.5000    2.0000    2.0000    0.5000    4.5000    0.5000


jk =

         0    0.5000
%}

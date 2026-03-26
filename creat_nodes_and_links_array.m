%{
Setting the coordinates of the nodes and a list of all the links.
Returns the coordinates in the order:
1 is the input node
2 through NN+1 is the grid
and NN+2 is output.
For example, if L = W = 3:
    2--5--8  
   /|  |  |\
  / |  |  | \
1 --3--6--9--11
  \ |  |  | /
   \|  |  |/
    4  7  10
%}

%%% Arguments:
% L - Length of grid
% W - width of grid

%%% Output:
% nodes_coordinates - A list of the physical coordinates of the nodes on the grid
% connections - A list of all the existing links
 
function [nodes_coordinates, connections] = creat_nodes_and_links_array(L, W)

arguments
    L (1,1) {mustBeInteger}
    W (1,1) {mustBeInteger}
end

NR = (2*W-1)*L;     % (Number Resistors): number of the resistors
NN = W*L;           % (Number Nodes): number of junctions in the physical system

% Creates a vector of size (NN+2,2), where we store the physical coordinate
% of the nodes.
% Every row represents a node. The first elemnt is the X coordinate and the
% second is is the Y.
nodes_coordinates = zeros(NN+2,2);

% The coordinates of the entrance node
nodes_coordinates(1,1) = -1/2;  
nodes_coordinates(1,2) = W/2-1/2;
% The coordinates of the exit node
nodes_coordinates(end,1) = L-1/2;
nodes_coordinates(end,2) = W/2-1/2;

% The rest of the coordinates
[x,y] = meshgrid(0:L-1,0:W-1);
nodes_coordinates(2:end-1,1) = reshape(x,[1,NN]);
nodes_coordinates(2:end-1,2) = reshape(y,[1,NN]);

% Create a vector of size (NR+W,2) to store the links:
% Every row is a link: (i   j) means that there is a link between the nodes
% with indexes i and j.
connections = zeros(NR+W,2);

% Entrance links
connections(1:W,1) = 1;
connections(1:W,2) = (2:W+1)';
% Exit links
connections(NR+1:NR+W,1) = NN+2;
connections(NR+1:NR+W,2) = (NN+2-W:NN+1)'; 


% --- Vertical links (within each column) ---
% For column k, node m = W*(k-1)+i connects to m+1
% i runs 1..W-1, k runs 1..L  →  (W-1)*L links total
k = repmat((1:L), W-1, 1);       % shape (W-1) x L
i = repmat((1:W-1)', 1, L);      % shape (W-1) x L
m = W*(k-1) + i;                 % node index (top of each vertical link)
connections(W+1 : W+(W-1)*L, 1) = m(:) + 1;   % +1 for 1-based node offset
connections(W+1 : W+(W-1)*L, 2) = m(:) + 2;

% --- Horizontal links (between columns) ---
% Node m1 = W*(k-1)+i connects to m2 = W*k+i
% i runs 1..W, k runs 1..L-1  ->  W*(L-1) links total
k = repmat((1:L-1), W, 1);       % shape W x (L-1)
i = repmat((1:W)', 1, L-1);      % shape W x (L-1)
m1 = W*(k-1) + i;
m2 = W*k + i;
connections(W+(W-1)*L+1 : W+NR-W, 1) = m1(:) + 1;
connections(W+(W-1)*L+1 : W+NR-W, 2) = m2(:) + 1;


%{
[N,L] = Creat_nodes_and_links_array(3, 3)
Should print:


N =

   -0.5000    0.5000
         0    1.0000
         0         0
    1.0000    1.0000
    1.0000         0
    1.5000    0.5000


L =

     1     2
     1     3
     2     3
     4     5
     2     4
     3     5
     6     4
     6     5
     %}
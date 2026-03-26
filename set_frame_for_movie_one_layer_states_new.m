function [frame,new_handles] = set_frame_for_movie_one_layer_states_new(i_T, Itotal, Rhot, state1,  nodes, connections, T_range, R1_all,  R1_per_T,  iter_per_T, handles,iter, current1)
    
%figure('visible','off'); hold on;
if isempty(handles)
    handles_flag = 1;
else
    handles_flag = 0;
end
handles_idx = 1;

%h = figure(); hold on;
%tiledlayout(1,3);

delete(nexttile(1));
nexttile(1); hold on;
T_range = T_range*10^6;
if i_T<2
    plot(T_range(1:i_T), R1_all(1:i_T)/Rhot, '-ro');
else
    plot(T_range(1:i_T-1), R1_all(1:i_T-1)/Rhot, '-ro');
end

%title('blue - superconductor, green - intermediate, red - normal')
xlim([0 100]);
ylim([0,1.5]);
title(['Iteration = ', num2str(iter)]);
ylabel('R_N(\Omega)');
xlabel('I (\muA)');

%%
delete(nexttile(2));
nexttile(2); hold on;

plot(iter_per_T, R1_per_T/Rhot, '-ro');
title(['I = ', num2str(Itotal)]);
if length(iter_per_T) > 1
    xlim([iter_per_T(1),iter_per_T(end)]);
end
curtick = get(gca, 'xTick');
xticks(unique(round(curtick)));
ylim([0,1.2]);
ylabel('R_N(\Omega)');
xlabel('Iteration');

%%
     
%presenting all the links states in each step
color = {[0 0 1], [0 1 0], [1 0 0]};  %1=SC , 2=intermidiate , 3=normal

nexttile(3); hold on;

% Plot the square
axis equal;
axis off;

% Plot nodes
if handles_flag 
    for i = 1:size(nodes, 1)
       % text(nodes(i, 1), nodes(i, 2), num2str(i-1), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 12, 'FontWeight', 'bold');
       plot(nodes(i, 1), nodes(i, 2), 'ko', 'MarkerSize', 1, 'MarkerFaceColor', 'k');
    end
end

% Plot lines between nodes
for i = 1:size(connections, 1)
    node1 = connections(i, 1);
    node2 = connections(i, 2);
    if handles_flag
        h = line([nodes(node1, 1) nodes(node2, 1)], [nodes(node1, 2) nodes(node2, 2)], 'Color', color{state1(i)}, 'LineWidth', 1);
        handles{end+1} = h;
    else
        set(handles{handles_idx},'Color', color{state1(i)});
        handles_idx = handles_idx + 1;    
    end
end
title('states map');

%%

Imax = max(current1);
Imin = min(current1);
C = jet;

nexttile(4); hold on;

% Plot the square
axis equal;
axis off;

% Plot nodes
if handles_flag 
    for i = 1:size(nodes, 1)
       % text(nodes(i, 1), nodes(i, 2), num2str(i-1), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 12, 'FontWeight', 'bold');
       plot(nodes(i, 1), nodes(i, 2), 'ko', 'MarkerSize', 1, 'MarkerFaceColor', 'k');
    end
end

% Plot lines between nodes
for i = 1:size(connections, 1)
    node1 = connections(i, 1);
    node2 = connections(i, 2);
    if handles_flag
        h = line([nodes(node1, 1) nodes(node2, 1)], [nodes(node1, 2) nodes(node2, 2)], 'Color', C(floor((current1(i)-Imin)*255/(Imax - Imin))+1,:), 'LineWidth', 1);
        handles{end+1} = h;
    else
        set(handles{handles_idx},'Color', C(floor((current1(i)-Imin)*255/(Imax - Imin))+1,:));
        handles_idx = handles_idx + 1;    
    end
end

% colorbar;
title('currents flow');

%%

%set(hCB.XLabel,{'String','Rotation','Position'},{'XLabel',0,[0.5 -0.01]})
set(gcf, 'units', 'normalized');
%set(gcf, 'OuterPosition', [0, 0.1, 1, 0.5]); 
set(gcf,'Position', [0, 0.1, 1, 1]); 
frame = getframe(gcf);
new_handles = handles;

%clf;
%close;
    
    
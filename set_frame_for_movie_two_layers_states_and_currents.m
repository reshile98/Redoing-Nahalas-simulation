function [frame,new_handles] = set_frame_for_movie_two_layers_states_new(i_T, T0, Rhot, state1,  state2,nodes, connections, T_range, R1_all, R2_all, R1_per_T, R2_per_T, iter_per_T, handles,iter, current1,current2)
    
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

if i_T<2
    plot(T_range(1:i_T), R1_all(1:i_T)/Rhot, '-ro');
    plot(T_range(1:i_T), R2_all(1:i_T)/Rhot, '-bo');
else
    plot(T_range(1:i_T-1), R1_all(1:i_T-1)/Rhot, '-ro');
    plot(T_range(1:i_T-1), R2_all(1:i_T-1)/Rhot, '-bo');
end

legend('Top','Bottom', 'Location', 'northeast');

%title('blue - superconductor, green - intermediate, red - normal')
xlim([0 2.5]);
ylim([0,1.5]);
title(['Iteration = ', num2str(iter)]);
ylabel('R_N(\Omega)');
xlabel('T(K)');

%%
delete(nexttile(4));
nexttile(4); hold on;

plot(iter_per_T, R1_per_T/Rhot, '-ro');
plot(iter_per_T, R2_per_T/Rhot, '-bo');

legend('Top','Bottom', 'Location', 'northeast');
title(['T = ', num2str(T0)]);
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

nexttile(5); hold on;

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
title('states map - layer 1');

nexttile(6); hold on;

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
        h = line([nodes(node1, 1) nodes(node2, 1)], [nodes(node1, 2) nodes(node2, 2)], 'Color', color{state2(i)}, 'LineWidth', 1);
        handles{end+1} = h;
    else
        set(handles{handles_idx},'Color', color{state2(i)});
        handles_idx = handles_idx + 1;  
    end
end 
title('states map - layer 2');  
%     if handles_flag
%         annotation('textbox', [0.93, 0.97, 0, 0], 'string', 'I_{ij}','FitBoxToText','on', 'EdgeColor','none');
%         annotation('textbox', [0.48, 0.5, 0.25, 0], 'string', 'blue - superconductor, green - intermediate, red - normal','FitBoxToText','on', 'EdgeColor','none', 'FontWeight', 'Bold','FontSize', 12);
%         annotation('textbox', [0.595, 0.54, 0.25, 0], 'string', 'Network state','FitBoxToText','on', 'EdgeColor','none', 'FontWeight', 'Bold','FontSize', 14);
%         annotation('textbox', [0.6, 0.98, 0.25, 0], 'string', 'Current flow','FitBoxToText','on', 'EdgeColor','none', 'FontWeight', 'Bold','FontSize', 14);
%     end
    
%colorTitleHandle = get(hCB,'Title');
%set(colorTitleHandle ,'String','I_{ij}');

%%

Imax = max(max(current1), max(current2)) ;
Imin = min(min(current1), min(current2));
C = jet;

nexttile(2); hold on;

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
title('currents flow - layer 1');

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
        h = line([nodes(node1, 1) nodes(node2, 1)], [nodes(node1, 2) nodes(node2, 2)], 'Color', C(floor((current2(i)-Imin)*255/(Imax - Imin))+1,:), 'LineWidth', 1);
        handles{end+1} = h;
    else
        set(handles{handles_idx},'Color', C(floor((current2(i)-Imin)*255/(Imax - Imin))+1,:));
        handles_idx = handles_idx + 1;    
    end
end

colorbar;
title('currents flow - layer 2');

%%

%set(hCB.XLabel,{'String','Rotation','Position'},{'XLabel',0,[0.5 -0.01]})
set(gcf, 'units', 'normalized');
%set(gcf, 'OuterPosition', [0, 0.1, 1, 0.5]); 
set(gcf,'Position', [0, 0.1, 1, 1]); 
frame = getframe(gcf);
new_handles = handles;

%clf;
%close;
    
    
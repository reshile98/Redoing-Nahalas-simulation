tic
clear

% general structure of the network
W = 50; % width size
L = 50; % length size

for L = 100
    W = L;
NR = (2*W-1)*L; % number of links (without entrance)
NN = W*L; % number of nodes
epsilon = 10^(-6); % threshold for epsilon to determine that the system converged
% kappa = 10^7; % kappa sets the rate of heat production (the fraction of I^2R that stay in the network
% kappa_own = 10^2;
% kappa = 10*10^6; % kappa for the media between layers, bnaya
% kappa_own = 10*10^3; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase. 5*10^1
% kappa_own_vec = [50]*10^3; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase. 5*10^1
kappa_own_vec = [25]*10^5; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase. 5*10^1
Rhot = 500; % the resistance in the Normal phase
RSc = 10^(-5); % the resistance in the SC (Super-Conducting) phase
Ic0_1 = 58*10^(-6); % avg critical current layer1
% Ic0_2 = 48*10^(-6); % avg critical current layer2
sigma_vec = [0.1]; % Level of disorder
sigma = 0.1;
Dt_vec = [L^2]; % Dt sets the level of heat diffusion [1:10 20:10:150] [0:0.2:0.9 1:10 20:10:150]
% I_vec = [200]*10^(-6);
T_vec = 2;
lower = 1; % (1) for lowering the current each step (0) for increasing
Ii = 0.1;
If =100;
I_up_plateau = 121.97547;
Ijumps = 50;

I_vec = linspace(Ii,If,Ijumps)*10^(-6);
if lower
    I_vec = flip(I_vec);
end
% dependent = 0; % 1 = layers dependent, 0 = layers undependent
% plateau_vec = 121.9800;
plateau_vec = nan;
% plateau_vec = [79.3:0.01:79.47];
% Ic = 121.97546;
% x = 1:100;
% f = @(x) (10.^(-4))*exp(0.12*x);
% dI = f(x);
% % dI = [0:150]*0.01;
% plateau_vec = Ic-dI;
movie_flag = 0; %change to 1 if you want to create a movie, note that it takes a lots of time

if isnan(plateau_vec)
    plateau = 0;
else
    plateau = 1;
end  

if plateau
    pl = struct('I',[],'iter',[],'R1',[],'R2',[]);
    plateau_structor(length(plateau_vec)) = pl;
end

for kappa_own = kappa_own_vec
for Dt = Dt_vec
for T0 = T_vec
    for p = 1:length(plateau_vec)
            
%         Itotal = I; % currents at entrence node
        %current properties
        if plateau
            I_vec = [plateau_vec(p) I_up_plateau]*10^(-6); %for plateau
            if lower
                I_vec = flip(I_vec); % cooling T range
            end
        end
        LI = length(I_vec);
        iterations = zeros(1,LI);
        R_all = zeros(1,LI);

        % vector currents for each link
        cin = zeros(1,W);
        currents = zeros(1,NR);

        % vector resistors for each link. we start with all at the Normal phase
        if lower
            Rin = Rhot*ones(1,W);
            R = Rhot*ones(1,NR);
        else
            Rin = RSc*ones(1,W);
            R = RSc*ones(1,NR);
        end

        % vector states for each link. 1=SC , 2=intermidiate , 3=normal.
        states_in = zeros(1,W);
        states = zeros(1,NR);

        % Ic for each resistor
                Ic_in1 = Ic0_1*(1+sigma*randn(1,W));
                Ic1 = Ic0_1*(1+sigma*randn(1,NR));
%         load(['Ic_zeros_W',num2str(W),'_sig',num2str(sigma),'.mat']); %load a setup
        %for identical layers:
    %     Ic1 = Ic2;
    %     Ic_in1 = Ic_in2;

        % Tc for each resistor
        factor = 100;  % the 100 here can be modified but should be close to it to match the experiment
        Tc = factor*Rhot*Ic1;
        Tcin = factor*Rhot*Ic_in1;

        %start creating a movie
        if movie_flag
            video_name = ['video_decreas_currents_T' ,num2str(T0),'Dt', num2str(Dt), 'L',num2str(L), '.avi'];
            %current_date = datestr(now, 'yyyy-mm-dd');
            v = VideoWriter(video_name);
            v.Quality = 50;
            open(v);
            %figure('visible','off');     tiledlayout(1,3);
            %figure;     tiledlayout(1,3);
%             figure;     tiledlayout(2,3);
            figure;     tiledlayout(2,2);
            handles = {};
            [nodes, connections] = creat_nodes_and_links_array(L, W);
        end

        for i=1:length(I_vec)

            Itotal = I_vec(i); % heat bath temperature T0
            finish = 0;
            iter = 0;
            flag = 0;                
            iter_per_I = [];
            R_per_I = [];
            cc1 = [];
            cc3 = [];            
            
            %seting the general currents vector
            I = zeros(1,NN+1);
            I(end) = Itotal;

            while flag==0 
                iter = iter+1;

                %saving 2 last voltege results for exit condition
                if iter>2
                    Vold2 = Vold;
                end

                if iter>1
                    Vold = V;
                end

                % first, calculate the voltage at each node in the two networks    
                V = Voltage_nodes(L, W, NN, NR,Rin, R,I);

                % checking exit condition
                if iter>2
                    if norm(V-Vold2)/norm(V)<epsilon || norm(V-Vold)/norm(V)<epsilon
                        flag=1;
                    end

                    cc1 = [cc1 norm(V-Vold2)/norm(V)];
                    cc3 = [cc3 norm(V-Vold)/norm(V)];

                    if flag == 0 && iter>10000
    %                     if (norm(V1-V1old2)/norm(V1)<10^(-4) && norm(V2-V2old2)/norm(V2)<10^(-4)) || (norm(V1-V1old)/norm(V1)<10^(-4) && norm(V2-V2old)/norm(V2)<10^(-4))
    %                         flag=1;
    %                         ["Number of iterations is too high"]
    %                     end
                        if mean(cc1(end-1000:end-500))-mean(cc1(end-500:end-2))<10^(-5) || mean(cc3(end-1000:end-500))-mean(cc3(end-500:end))<10^(-5)
                            flag=1;
                            ["Number of iterations is very high"]
                        end
                    end
                end


                if flag == 0 && iter>15000
                    finish = 1;
                    break
                end

                % now, calculate the currents in each resistor and its heat production
%                 [currents,cin,heat,heat_in] = find_currents(V, L, W, NN, NR, Rin, R,kappa_own);              
                [currents,cin,heat,heat_in] = find_currents(V, L, W, NN, NR, Rin, R,1);              
                                
%                 %original mean-filed
%                 heat_all = (sum(heat)+sum(heat_in))*kappa_own;
% %                 heat_all = (sum(heat(1:NR-W)))*kappa_own;
%                 heat(:) = heat_all;
%                 heat_in(:) = heat_all;
                
                % let the heat diffuse (only in the bulk, no exit/entrence nodes)       
                Q = heat_transfer_spectral(L,W,Dt,heat(1:NR-W)*kappa_own*(NR-W));
                heat(1:NR-W) = Q;

                [R , Rin, states ,states_in] = update_resistors_SC(NR, W, R, Rin, heat, heat_in, Ic1, Ic_in1, Tc, Tcin, Rhot, RSc, currents, cin,T0, states ,states_in);

                iter_per_I = [iter_per_I iter];
                R_per_I = [R_per_I V(end)/Itotal];

                if movie_flag
                    [frame ,handles] = set_frame_for_movie_one_layer_states_new(i,Itotal, Rhot, [states_in states],nodes, connections,I_vec, R_all, R_per_I, iter_per_I,handles,iter,[cin currents]);
%                     [frame ,handles] = set_frame_for_movie_two_layers_states_and_currents(i,T0, Rhot, [states_in states], [states_in2 states2] ,nodes, connections, I_vec, R_all, R2_all, R_per_I, R2_per_T, iter_per_I,handles,iter,[cin currents],[cin2 currents2]);
                    frame.cdata = imresize(frame.cdata, [975, 1920]);
                    writeVideo(v , frame);
                end
            end

            if finish
                break
            end

            %%%% resistence
            R_all(i) = V(end)/Itotal;
            iterations(i) = iter;

            % add frame to the movie
            if movie_flag
                    [frame ,handles] = set_frame_for_movie_one_layer_states_new(i,Itotal, Rhot, [states_in states],nodes, connections,I_vec, R_all, R_per_I, iter_per_I,handles,iter,[cin currents]);
%                 [frame ,handles] = set_frame_for_movie_two_layers_states_and_currents(i,T0, Rhot, [states_in states], [states_in2 states2] ,nodes, connections, I_vec, R_all, R2_all, R_per_I, R2_per_T, iter_per_I,handles,iter,[cin currents],[cin2 currents2]);
                frame.cdata = imresize(frame.cdata, [975, 1920]);
                writeVideo(v , frame);
            end

            [Itotal*10^6 R_all(i) iter]

        end
        if plateau
            plateau_structor(p).I = Itotal;
            plateau_structor(p).iter = iter_per_I;
            plateau_structor(p).R1 = R_per_I;
            plateau_structor(p).R2 = 0;
        end
    end
       
    if finish
        finish = 0;
        continue
    end
    
    % finish movie
    if movie_flag
        close(v);
    end

    if lower
        PT_direction ='decrease_current';
    else
        PT_direction ='increase_current';
    end
    if plateau
        %ploting plateau results
        figure; hold on;
        for iii = 1:length(plateau_vec)
            legendlist{iii} = ['I = ', num2str(plateau_structor(iii).I.*10^6)];
            plot(plateau_structor(iii).iter, plateau_structor(iii).R1,'-o');    
        end   
        title(['the plateau effect for: T0=',num2str(T0), ', L=' ,num2str(L),' one layer ',PT_direction]);
        legend(legendlist, 'Location', 'best');
        ylabel('R (\Omega)');
        xlabel('iterations');
    else    
        %ploting regular results
        figure;
        hold on;
        plot(I_vec.*10^6, R_all,'-o');
        title(['Resistence  T0 =', num2str(T0), ', Dt=', num2str(Dt), ', L=' , num2str(L), ', kappa=',num2str(kappa_own), ', one layer ',PT_direction]);
        ylabel('R (\Omega)');
        xlabel('I(\muA)'); 
    end

    %save results
    if plateau
        %saving plateau results
        filename =  [PT_direction ,'_sigma' ,num2str(sigma),'T' ,num2str(T0),'Dt', num2str(Dt), 'L',num2str(L), 'k',num2str(kappa_own), '_onelayer_plateau.mat'];
        save(filename, 'plateau_structor');
    else
        %saveing regular results
        filename = [PT_direction ,'_sigma' ,num2str(sigma),'T' ,num2str(T0),'Dt', num2str(Dt), 'L',num2str(L), 'k',num2str(kappa_own), '_onelayer.mat'];
        save(filename, 'I_vec','R_all','iterations');
    end
end
end
end
end



toc
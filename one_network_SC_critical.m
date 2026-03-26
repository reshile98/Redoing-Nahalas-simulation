tic
% clear

% general structure of the network
W = 100; % width size
L = 100; % length size
NR = (2*W-1)*L; % number of links (without entrance)
NN = W*L; % number of nodes
epsilon = 10^(-5); % threshold for epsilon to determine that the system converged
% kappa = 10^7; % kappa sets the rate of heat production (the fraction of I^2R that stay in the network
% kappa_own = 10^2;
% kappa = 10*10^6; % kappa for the media between layers, bnaya
% kappa_own = 10*10^3; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase. 5*10^1
% kappa_own_vec = [10]*10^3; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase. 5*10^1
kappa_own_vec = [2*L^2*[5]*10^3]; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase. 5*10^1
Rhot = 500; % the resistance in the Normal phase
RSc = 10^(-5); % the resistance in the SC (Super-Conducting) phase
Ic0_1 = 58*10^(-6); % avg critical current layer1
% Ic0_2 = 48*10^(-6); % avg critical current layer2
sigma = 0.1;
Dt_vec = [3:10 20:100 1000 L^2]; % Dt sets the level of heat diffusion [1:10 20:10:150] [0:0.2:0.9 1:10 20:10:150]
I_vec = [500]*10^(-6);
T0_cool = 3;
T0_heat = 0.1;
movie_flag = 0; %change to 1 if you want to create a movie, note that it takes a lots of time
s_num = 30; %numer of different networks, for statistics.
pl = struct('Dt',[],'Tc',[],'R',[]);

for heating = [1]
    if heating
        T_start = T0_heat;
    elseif ~heating
        T_start = T0_cool;
    end

for Itotal = I_vec
for kappa_own = kappa_own_vec
%     figure;
%         plateau_structor(s_num,length(Dt_vec)) = pl;
        plateau_structor = pl;

        
for s = 1:s_num

        % Ic for each resistor
        Ic_in1 = Ic0_1*(1+sigma*randn(1,W));
        Ic1 = Ic0_1*(1+sigma*randn(1,NR));
%         load(['Ic_zeros_W',num2str(W),'_sig',num2str(sigma),'.mat']); %load a setup
        %for identical layers:
    %     Ic1 = Ic2;
    %     Ic_in1 = Ic_in2;
    
    for iDt = 1:length(Dt_vec)
        Dt = Dt_vec(iDt);
        Ti = T0_heat;
        Tf = T0_cool;
        T0 = 0.5*(Ti+Tf);

        while abs(T0-Ti)>0.0001 || ~transition

        %seting the general currents vector
        I = zeros(1,NN+1);
        I(end) = Itotal;

        % vector currents for each link
        cin = zeros(1,W);
        currents = zeros(1,NR);

        % vector resistors for each link. we start with all at the Normal phase
        if heating
            %heating, we start with all at the SC phase.
            Rin = RSc*ones(1,W);
            R = RSc*ones(1,NR);
        elseif ~heating
            %cooling, we start with all at the Normal phase.
            Rin = Rhot*ones(1,W);
            R = Rhot*ones(1,NR);
        end

        % vector states for each link. 1=SC , 2=intermidiate , 3=normal.
        states_in = zeros(1,W);
        states = zeros(1,NR);

        % Tc for each resistor
        factor = 100;  % the 100 here can be modified but should be close to it to match the experiment
        Tc = factor*Rhot*Ic1;
        Tcin = factor*Rhot*Ic_in1;
            
        for T0 = [T_start T0]
                
            finish = 0;
            iter = 0;
            flag = 0;                
            R_per_T = [];

            cc1 = [];
            cc3 = [];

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
                [currents,cin,heat,heat_in] = find_currents(V, L, W, NN, NR, Rin, R,1);              

                % let the heat diffuse (only in the bulk, no exit/entrence nodes)       
                Q = heat_transfer_spectral(L,W,Dt,heat(1:NR-W)*kappa_own);
                heat(1:NR-W) = Q;

                [R , Rin, states ,states_in] = update_resistors_SC(NR, W, R, Rin, heat, heat_in, Ic1, Ic_in1, Tc, Tcin, Rhot, RSc, currents, cin,T0, states ,states_in);

                R_temp = V(end)/Itotal;
                R_per_T = [R_per_T R_temp];
                
            end

            if finish
                break
            end
            if T0 ~= T_start
                [T0 R_temp iter Dt s]

                if heating      
                    if R_temp>400
                        Tf = T0;
                        transition = 1;
                    else
                        Ti = T0;
                        transition = 0;
                    end 
                else
                    if R_temp<10
                        Ti = T0;
                        transition = 1;
                    else
                        Tf = T0;
                        transition = 0;
                    end  
                end

                T0 = 0.5*(Ti+Tf); 
            end
        end
        end
        
        plateau_structor(s,iDt).Dt = Dt;
        plateau_structor(s,iDt).Tc = T0;
        plateau_structor(s,iDt).R = R_per_T;

        if finish
            finish = 0;
            continue
        end

    end
    
if heating
    description ='heating';
elseif ~heating
    description ='cooling';
end

%save results
filename =  [description,'_sigma' ,num2str(sigma),'Iin' ,num2str(Itotal*10^6),'L',num2str(L), 'k',num2str(kappa_own*(10^-6)),'_critical_s',num2str(s),'.mat'];
plateau_structor_s = plateau_structor(s,:);
save(filename, 'plateau_structor_s');
end

%save results
filename =  [description,'_sigma' ,num2str(sigma),'Iin' ,num2str(Itotal*10^6),'L',num2str(L), 'k',num2str(kappa_own*(10^-6)),'_critical.mat'];
save(filename, 'plateau_structor');

end
end
end

toc
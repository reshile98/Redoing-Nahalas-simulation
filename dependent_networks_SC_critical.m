tic
clc
clear
%This script finds the critical temperature and saves the plateau process
%in the criticality.

% general structure of the network
W = 100; % width size
L = 100; % length size
for L = [170 190 210]
    W = L;
NR = (2*W-1)*L; % number of links (without entrance)
NN = W*L; % number of nodes
epsilon = 10^(-6); % threshold for epsilon to determine that the system converged
% kappa = 10^7; % kappa sets the rate of heat production (the fraction of I^2R that stay in the network
% kappa_own = 10^2;
% kappa = 10*10^6; % kappa for the media between layers, bnaya
% kappa_own = 5*10^1; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase
kappa = L^2*50*10^3; % kappa sets the rate of heat production (the fraction of I^2R that stay in the network
kappa_own = L^2*10^-3;
% kappa = 50*10^3; % kappa for the media between layers, bnaya
% kappa_own = kappa ; % kappa for the media in each layer, banyaRhot = 500; % the resistance in the Normal phase
Rhot = 500; % the resistance in the Normal phase
RSc = 10^(-5); % the resistance in the SC (Super-Conducting) phase
Ic0_1 = 58*10^(-6); % avg critical current layer1
Ic0_2 = 48*10^(-6); % avg critical current layer2
sigma_vec = [0.1]; % Level of disorder
Dt_vec = [1]; % Dt sets the level of heat diffusion [1:10 20:10:150] [0:0.2:0.9 1:10 20:10:150]
I_vec = [300]*10^(-6);
T0_cool = 3;
T0_heat = 0.1;
movie_flag =0; %change to 1 if you want to create a movie, note that it takes a lots of time
s_num = 30; %numer of different networks, for statistics.

pl = struct('Dt',[],'Tc',[],'R1',[],'R2',[]);

for heat = [0]
    if heat
        T_start = T0_heat;
    elseif ~heat
        T_start = T0_cool;
    end
for dependent = [1] % 1 = layers dependent, 0 = layers undependent
for sigma = sigma_vec
for I = I_vec
    plateau_structor(s_num,length(Dt_vec)) = pl;

for s = 1:s_num

    % Ic for each resistor
    Ic_in1 = Ic0_1*(1+sigma*randn(1,W));
    Ic1 = Ic0_1*(1+sigma*randn(1,NR));
    Ic_in2 = Ic0_2*(1+sigma*randn(1,W));
    Ic2 = Ic0_2*(1+sigma*randn(1,NR));
%         load(['Ic_zeros_W',num2str(W),'_sig',num2str(sigma),'.mat']); %load a setup
    %for identical layers:
%     Ic1 = Ic2;
%     Ic_in1 = Ic_in2;

for iDt = 1:length(Dt_vec)
    Dt = Dt_vec(iDt);
    Ti = T0_heat;
    Tf = T0_cool;
    T0 = 0.5*(Ti+Tf);

    while abs(T0-Ti)>0.00001 || ~transition
        for T0 = [T_start T0]

        Itotal1 = I; % currents at entrence node
        Itotal2 = I; % currents at entrence node

        %seting the general currents vector
        I1 = zeros(1,NN+1);
        I1(end) = Itotal1;
        I2 = zeros(1,NN+1);
        I2(end) = Itotal2;

        % vector currents for each link
        cin1 = zeros(1,W);
        currents1 = zeros(1,NR);
        cin2 = zeros(1,W);
        currents2 = zeros(1,NR);

        % vector resistors for each link.   
        if heat 
            %heating, we start with all at the SC phase.
            Rin1 = RSc*ones(1,W);
            R1 = RSc*ones(1,NR);
            Rin2 = RSc*ones(1,W);
            R2 = RSc*ones(1,NR);
        elseif ~heat
            %cooling, we start with all at the Normal phase.
            Rin1 = Rhot*ones(1,W);
            R1 = Rhot*ones(1,NR);
            Rin2 = Rhot*ones(1,W);
            R2 = Rhot*ones(1,NR);
        end

        % vector states for each link. 1=SC , 2=intermidiate , 3=normal.
        states_in1 = zeros(1,W);
        states1 = zeros(1,NR);
        states_in2 = zeros(1,W);
        states2 = zeros(1,NR);

        % Tc for each resistor
        factor = 100;  % the 100 here can be modified but should be close to it to match the experiment
        Tc1 = factor*Rhot*Ic1;
        Tcin1 = factor*Rhot*Ic_in1;
        Tc2 = factor*Rhot*Ic2;
        Tcin2 = factor*Rhot*Ic_in2;
     
        finish = 0;
        iter = 0;
        flag = 0;                
        R1_per_T = [];
        R2_per_T = [];

        cc1 = [];
        cc2 = [];
        cc3 = [];
        cc4 = [];
           
        while flag==0
                        
            iter = iter+1;

            %saving 2 last voltege results for exit condition
            if iter>2
                V1old2 = V1old;
                V2old2 = V2old;
            end

            if iter>1
                V1old = V1;
                V2old = V2;
            end

            % first, calculate the voltage at each node in the two networks    
            V1 = Voltage_nodes(L, W, NN, NR,Rin1, R1,I1);
            V2 = Voltage_nodes(L, W, NN, NR,Rin2, R2,I2);

            % checking exit condition
            if iter>2
                if norm(V1-V1old2)/norm(V1)+norm(V2-V2old2)/norm(V2)<epsilon || norm(V1-V1old)/norm(V1)+norm(V2-V2old)/norm(V2)<epsilon
                    flag=1;
                end
                
                cc1 = [cc1 norm(V1-V1old2)/norm(V1)];
                cc2 = [cc2 norm(V2-V2old2)/norm(V2)];
                cc3 = [cc3 norm(V1-V1old)/norm(V1)];
                cc4 = [cc4 norm(V2-V2old)/norm(V2)];
            
                if flag == 0 && iter>5000
                    if mean(cc1(end-1000:end-500))-mean(cc1(end-500:end-2))<10^(-5) && mean(cc2(end-1000:end-500))-mean(cc2(end-500:end-2))<10^(-5) || mean(cc3(end-1000:end-500))-mean(cc3(end-500:end))<10^(-5) && mean(cc4(end-1000:end-500))-mean(cc4(end-500:end))<10^(-5)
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
            [currents1,cin1,heat1,heat_in_1] = find_currents(V1, L, W, NN, NR, Rin1, R1,1);
            [currents2,cin2,heat2,heat_in_2] = find_currents(V2, L, W, NN, NR, Rin2, R2,1);                

            % let the heat diffuse (only in the bulk, no exit/entrence nodes)       
            Q12 = heat_transfer_spectral(L,W,Dt,heat1(1:NR-W)*kappa);
            Q21 = heat_transfer_spectral(L,W,Dt,heat2(1:NR-W)*kappa);
            Q11 = heat_transfer_spectral(L,W,100,heat1(1:NR-W)*kappa_own);
            Q22 = heat_transfer_spectral(L,W,100,heat2(1:NR-W)*kappa_own);

            if dependent
                %dependent layers
                heat1(1:NR-W) = Q21+Q11;                  
                %heat_in_1(1:end) =  Q2/(NR+W);
                heat2(1:NR-W) =  Q12+Q22;
                %heat_in_2(1:end) =  Q1/(NR+W);
            else
                %seperated layers
                heat1(1:NR-W) = Q11;
                heat2(1:NR-W) = Q22;
            end

            %%%%%%%%%%%  update resistors

            [R1 , Rin1, states1 ,states_in1] = update_resistors_SC(NR, W, R1, Rin1, heat1, heat_in_1, Ic1, Ic_in1, Tc1, Tcin1, Rhot, RSc, currents1, cin1,T0, states1 ,states_in1);
            [R2 , Rin2, states2 ,states_in2] = update_resistors_SC(NR, W, R2, Rin2, heat2, heat_in_2, Ic2, Ic_in2, Tc2, Tcin2, Rhot, RSc, currents2, cin2,T0, states2 ,states_in2);

            R1_temp = V1(end)/Itotal1;
            R2_temp = V2(end)/Itotal2;
            R1_per_T = [R1_per_T R1_temp];
            R2_per_T = [R2_per_T R2_temp];

        end
        
        if finish
            break
        end

        if T0 ~= T_start
            [T0 R1_temp R2_temp iter Dt s]
            
            if heat         
                if R1_temp>400 || R2_temp>400
                    Tf = T0;
                    transition = 1;
                else
                    Ti = T0;
                    transition = 0;
                end 
            else
                if R1_temp<10 || R2_temp<10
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
    plateau_structor(s,iDt).R1 = R1_per_T;
    plateau_structor(s,iDt).R2 = R2_per_T;
    
    if finish
        finish = 0;
        continue
    end
    
end

if heat
    description ='heating';
elseif ~heat
    description ='cooling';
end

%save results
filename =  [description,'_sigma' ,num2str(sigma),'Iin' ,num2str(Itotal1*10^6),'L',num2str(L), 'k',num2str(kappa*(10^-6)),'_dep',num2str(dependent),'_critical_s',num2str(s),'.mat'];
plateau_structor_s = plateau_structor(s,:);
save(filename, 'plateau_structor_s');
end


%save results
filename =  [description,'_sigma' ,num2str(sigma),'Iin' ,num2str(Itotal1*10^6),'L',num2str(L), 'k',num2str(kappa*(10^-6)),'_dep',num2str(dependent),'_critical.mat'];
save(filename, 'plateau_structor');

end
end
end
end
end

toc
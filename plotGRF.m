function plotGRF(sub, driverpath)
% Plot the ground reaction forces, moments and center of pression
%
% Inputs:
% sub - string, subject identifier
% driverpath - string, path to driver.m
% 
% Outputs: figures
% 
%
% author: A Blasi-Toccacceli
%

% Parameters for plots
set(groot,'defaultFigureColor','w')
set(groot,'defaultaxesfontname','arial')
set(groot,'defaultaxeslinewidth',1.5)
set(groot,'defaultAxesXTickLabelRotationMode','manual')    %turns off autorotation of label
set(groot,'defaultLineLineWidth',2.0);

format long
%IK results for one subject
path = fullfile(driverpath,"output",sub,"fivestrides");
cd(path)

%get the folders in the directory
topLevelFolder = path; 
files = dir(topLevelFolder);
dirFlags = [files.isdir];
subFolders = files(dirFlags);
subFolderNames = {subFolders(3:end).name}; % Start at 3 to skip . and ..


for s = 1:length(subFolderNames)
    
    if contains(string(subFolderNames(s)),"0") %if the folder is a speed
        cd(string(subFolderNames(s)))
        subFolderNames(s)
        filesGRF = struct2table(dir("*.mot")).name;

        figure(s);

        set(gca,'Color','w')
        set(figure(s),'Position',[1 1 1920 1080]) %laptop pixel size

        %read GRF.mot files
        for i=1:length(filesGRF)
            file = importdata(char(filesGRF(i)));
            data = file.data;

            subplot(6,3,1)
            plot(linspace(0,100,length(data(:,1))),data(:,2)); hold on
            title("Vx left");
            xlabel("time (%)");
            ylabel("Vx");
            ylim([-500 500]);

            subplot(6,3,2)
            plot(linspace(0,100,length(data(:,1))),data(:,3)); hold on
            title("Vy left");
            xlabel("time (%)");
            ylabel("Vy");
            ylim([0 2500]);

            subplot(6,3,3)
            plot(linspace(0,100,length(data(:,1))),data(:,4)); hold on
            title("Vz left");
            xlabel("time (%)");
            ylabel("Vz");
            ylim([-200 200]);

            subplot(6,3,4)
            plot(linspace(0,100,length(data(:,1))),data(:,5)); hold on
            title("Px left");
            xlabel("time (%)");
            ylabel("Px");
            ylim([-2 2]);

            subplot(6,3,5)
            plot(linspace(0,100,length(data(:,1))),data(:,6)); hold on
            title("Py left");
            xlabel("time (%)");
            ylabel("Py");
            ylim([-2 2]);

            subplot(6,3,6)
            plot(linspace(0,100,length(data(:,1))),data(:,7)); hold on
            title("Pz left");
            xlabel("time (%)");
            ylabel("Pz");
            ylim([-2 2]);

            subplot(6,3,7)
            plot(linspace(0,100,length(data(:,1))),data(:,8)); hold on
            title("Mx left");
            xlabel("time (%)");
            ylabel("Mx");
            ylim([-30 30]);

            subplot(6,3,8)
            plot(linspace(0,100,length(data(:,1))),data(:,9)); hold on
            title("My left");
            xlabel("time (%)");
            ylabel("My");
            ylim([-30 30]);

            subplot(6,3,9)
            plot(linspace(0,100,length(data(:,1))),data(:,10)); hold on
            title("Mz left");
            xlabel("time (%)");
            ylabel("Mz");
            ylim([-30 30]);

            subplot(6,3,10)
            plot(linspace(0,100,length(data(:,1))),data(:,11)); hold on
            title("Vx right");
            xlabel("time (%)");
            ylabel("Vx");
            ylim([-500 500]);

            subplot(6,3,11)
            plot(linspace(0,100,length(data(:,1))),data(:,12)); hold on
            title("Vy right");
            xlabel("time (%)");
            ylabel("Vy");
            ylim([0 2500]);

            subplot(6,3,12)
            plot(linspace(0,100,length(data(:,1))),data(:,13)); hold on
            title("Vz right");
            xlabel("time (%)");
            ylabel("Vz");
            ylim([-200 200]);

            subplot(6,3,13)
            plot(linspace(0,100,length(data(:,1))),data(:,14)); hold on
            title("Px right");
            xlabel("time (%)");
            ylabel("Px");
            ylim([-2 2]);

            subplot(6,3,14)
            plot(linspace(0,100,length(data(:,1))),data(:,15)); hold on
            title("Py right");
            xlabel("time (%)");
            ylabel("Py");
            ylim([-2 2]);

            subplot(6,3,15)
            plot(linspace(0,100,length(data(:,1))),data(:,16)); hold on
            title("Pz right");
            xlabel("time (%)");
            ylabel("Pz");
            ylim([-2 2]);

            subplot(6,3,16)
            plot(linspace(0,100,length(data(:,1))),data(:,17)); hold on
            title("Mx right");
            xlabel("time (%)");
            ylabel("Mx");
            ylim([-30 30]);

            subplot(6,3,17)
            plot(linspace(0,100,length(data(:,1))),data(:,18)); hold on
            title("My right");
            xlabel("time (%)");
            ylabel("My");
            ylim([-30 30]);

            subplot(6,3,18)
            plot(linspace(0,100,length(data(:,1))),data(:,19)); hold on
            title("Mz right");
            xlabel("time (%)");
            ylabel("Mz");
            ylim([-30 30]);


            sgtitle(strcat("Subject ",sub," speed ",subFolderNames(s)));
        end


        higherpath = fullfile(driverpath,"output",sub);
        cd(higherpath)
        %create folder that will store the results if doesn't exist
        if exist("GRFresults",'dir')% || isnan(T.(sub).(speeds(j)).(strides(1))(1)) == 1 
            cd("GRFresults");
        else
            mkdir("GRFresults");
            cd("GRFresults");
        end 

        saveas(figure(s),strcat("speed",subFolderNames(s),".png"));
        cd(path)
    end
end
disp("graphs GRF and moments results are saved in 'GRFresults' folder");


end

function plotIDresults(sub, Mb, L, driverpath)
% Plot inverse dynamics results - joint moments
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

g = 9.81;  % gravitational acceleration (m.s-2)

% Parameters for plots
set(groot,'defaultFigureColor','w')
set(groot,'defaultaxesfontname','arial')
set(groot,'defaultaxeslinewidth',1.5)
set(groot,'defaultAxesXTickLabelRotationMode','manual')    %turns off autorotation of label
set(groot,'defaultLineLineWidth',2.0);

format long
%IK results for one subject
path = fullfile(driverpath,"output",sub,"idresults");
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
        filesID = struct2table(dir("*id.sto")).name;

        figure(s);

        set(gca,'Color','w')
        set(figure(s),'Position',[1 1 1920 1080]) %laptop pixel size

        %read plot IK
        for i=1:length(filesID)
            file = importdata(char(filesID(i)));
            data = file.data;

            subplot(6,3,4)
            plot(linspace(0,100,length(data(:,1))),data(:,8)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("hip flex l");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.4 0.2]);

            subplot(6,3,5)
            plot(linspace(0,100,length(data(:,1))),data(:,9)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("hip add l");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.15 0.15]);

            subplot(6,3,6)
            plot(linspace(0,100,length(data(:,1))),data(:,10)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("hip rot l");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.05 0.05]);

            subplot(6,3,10)
            plot(linspace(0,100,length(data(:,1))),data(:,11)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("hip flex r");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.4 0.2]);

            subplot(6,3,11)
            plot(linspace(0,100,length(data(:,1))),data(:,12)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("hip add r");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.15 0.15]);

            subplot(6,3,12)
            plot(linspace(0,100,length(data(:,1))),data(:,13)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("hip rot r");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.05 0.05]);

            subplot(6,3,7)
            plot(linspace(0,100,length(data(:,1))),data(:,17)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("knee flex l");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.1 0.1]);

            subplot(6,3,13)
            plot(linspace(0,100,length(data(:,1))),data(:,18)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("knee flex r");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.1 0.1]);

            subplot(6,3,8)
            plot(linspace(0,100,length(data(:,1))),data(:,25)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("ankle flex l");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.25 0.1]);

            subplot(6,3,14)
            plot(linspace(0,100,length(data(:,1))),data(:,26)/(Mb*g*L)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("ankle flex r");
            xlabel("time (%)");
            ylabel("joint moment");
            ylim([-0.25 0.1]);


            sgtitle(strcat("Subject ",sub," speed ",subFolderNames(s)));
        end


        cd(path)
        %create folder that will store the results if doesn't exist
        if exist("IdresultsPlots",'dir')% || isnan(T.(sub).(speeds(j)).(strides(1))(1)) == 1 
            cd("IdresultsPlots");
        else
            mkdir("IdresultsPlots");
            cd("IdresultsPlots");
        end 

        saveas(figure(s),strcat("speed",subFolderNames(s),".png"));
        cd(path)
    end
end
disp("graphs ID results are saved in 'IdresultsPlots' folder");


end

function plotIKresults(sub, driverpath)
% Plot inverse kinematics results - joint angles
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
path = fullfile(driverpath,"output",sub,"ikresultsfilt");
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
        filesIK = struct2table(dir("*filt.mot")).name;

        figure(s);

        set(gca,'Color','w')
        set(figure(s),'Position',[1 1 1920 1080]) %laptop pixel size

        %read plot IK
        for i=1:length(filesIK)
            file = importdata(char(filesIK(i)));
            data = file.data;

            subplot(6,3,1)
            plot(linspace(0,100,length(data(:,1))),data(:,2)); hold on
            title("pelvis tilt");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-25 25]);

            subplot(6,3,2)
            plot(linspace(0,100,length(data(:,1))),data(:,3)); hold on
            title("pelvis list");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-15 15]);

            subplot(6,3,3)
            plot(linspace(0,100,length(data(:,1))),data(:,4)); hold on
            title("pelvis rot");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 40]);

            subplot(6,3,4)
            plot(linspace(0,100,length(data(:,1))),data(:,8)); hold on
            title("hip flex l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-20 60]);

            subplot(6,3,5)
            plot(linspace(0,100,length(data(:,1))),data(:,9)); hold on
            title("hip add l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 20]);

            subplot(6,3,6)
            plot(linspace(0,100,length(data(:,1))),data(:,10)); hold on
            title("hip rot l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 20]);

            subplot(6,3,7)
            plot(linspace(0,100,length(data(:,1))),data(:,11)); hold on
            title("hip flex r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-20 60]);

            subplot(6,3,8)
            plot(linspace(0,100,length(data(:,1))),data(:,12)); hold on
            title("hip add r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 20]);

            subplot(6,3,9)
            plot(linspace(0,100,length(data(:,1))),data(:,13)); hold on
            title("hip rot r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 20]);

            subplot(6,3,10)
            plot(linspace(0,100,length(data(:,1))),data(:,14)); hold on
            title("knee flex l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-150 10]);

            subplot(6,3,11)
            plot(linspace(0,100,length(data(:,1))),data(:,15)); hold on
            title("knee flex r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-150 10]);

            subplot(6,3,12)
            plot(linspace(0,100,length(data(:,1))),data(:,16)); hold on
            title("ankle flex l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 40]);

            subplot(6,3,13)
            plot(linspace(0,100,length(data(:,1))),data(:,17)); hold on
            title("ankle flex r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-40 40]);

            subplot(6,3,14)
            plot(linspace(0,100,length(data(:,1))),data(:,18)); hold on
            title("subtalar l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-30 30]);

            subplot(6,3,15)
            plot(linspace(0,100,length(data(:,1))),data(:,19)); hold on
            title("subtalar r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-30 30]);

            subplot(6,3,16)
            plot(linspace(0,100,length(data(:,1))),data(:,20)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("mtp l");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-20 50]);

            subplot(6,3,17)
            plot(linspace(0,100,length(data(:,1))),data(:,21)); hold on
            plot(linspace(0,100,length(data(:,1))),zeros(length(data(:,1))),'--k')
            title("mtp r");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-20 50]);

            subplot(6,3,18)
            plot(linspace(0,100,length(data(:,1))),data(:,22)); hold on
            title("lumbar flex");
            xlabel("time (%)");
            ylabel("joint angle (deg)");
            ylim([-20 10]);

            sgtitle(strcat("Subject ",sub," speed ",subFolderNames(s)));
        end



        cd(path)
        %create folder that will store the results if doesn't exist
        if exist("IkresultsPlots",'dir')% || isnan(T.(sub).(speeds(j)).(strides(1))(1)) == 1 
            cd("IkresultsPlots");
        else
            mkdir("IkresultsPlots");
            cd("IkresultsPlots");
        end 

        saveas(figure(s),strcat("speed",subFolderNames(s),".png"));
        cd(path)
    end
end
disp("graphs IK results are saved in 'IkresultsPlots' folder");


end

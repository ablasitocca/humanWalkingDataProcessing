function filterIKresults(sub, driverpath, order, Fstrc, Fcwik, Fcrik)
%filter the results of the invers kinematics procesudre - i.e. filter joint angles
%
% Inputs:
% sub - string, subject identifier
% driverpath - string, path to driver.m
% order - int, order of the filter
% Fstrc - int, sampling frequncy of marker trajectory data
% Fcwik - float, cutoof freq filter for walking speeds
% Fcrik - float, cutoff freq filter for running speeds
% 
% Outputs: files in folder "fivestrides"
% 
%
% author: A Blasi-Toccacceli
%
path = fullfile(driverpath,"output",sub,"ikresults");
cd(path)

%get the folders in the directory
topLevelFolder = path; 
files = dir(topLevelFolder);
dirFlags = [files.isdir];
subFolders = files(dirFlags); 
subFolderNames = {subFolders(3:end).name}; % Start at 3 to skip . and ..

%create folder and path for filtered ik
cd(strcat(driverpath,"\output\",sub))

if exist("ikresultsfilt",'dir')
else
    mkdir("ikresultsfilt");
end 
outputpath = strcat(driverpath,'\output\',sub,'\ikresultsfilt');


for s = 1:length(subFolderNames)
    cd(path)
    if contains(string(subFolderNames(s)),"0") %if the folder is a speed
        cd(string(subFolderNames(s)))
        filesIK = struct2table(dir("*ik.mot")).name;
    
        %run or walk?
        speed2 = subFolderNames(s);
        if str2double(speed2) < 7 %if stride number is below 7, then it's a walking stride
            Fc = Fcwik; %walk
        else
            Fc = Fcrik; %run
        end

        outputpathspeed = fullfile(outputpath,speed2);

        %read plot IK
        for i=1:length(filesIK)
            %import data
            file = importdata(char(filesIK(i)));
            data = file.data;
            header = file.textdata;
            nlines = (split(header(3,1),"=")); nlines = str2num(nlines{2});
            ncol = (split(header(4,1),"=")); ncol = str2num(ncol{2});

            A = split(char(filesIK(i)),'.');
            newfilename = strcat(A{1,1},"_filt");

            % set the filter parameters and filter the data
            data_filt = data;
            Fc2 = Fc/sqrt(2)-1^(0.5/order); %(atan((tan(pi*Fc/Fstrc))/0.802)*Fstrc)/pi;   %     %adjusted cutoff freq. for dual-pass filter %update cut-off frequency Winter's book p.68
            [B,A] = butter(order,Fc2/(Fstrc/2),'low'); 

            data_filt(:,2:end) = filtfilt(B,A,data(:,2:end));

            % export the filtered data
            if exist(outputpathspeed,'dir')
            else
                mkdir(outputpathspeed);
            end 
        
            % change path
            cd(outputpathspeed)
            
            header{1} = replace(header{1},sprintf('\t'),''); header{2} = replace(header{2},sprintf('\t'),''); header{3} = replace(header{3},sprintf('\t'),''); header{4} = replace(header{4},sprintf('\t'),''); header{5} = replace(header{5},sprintf('\t'),'');
            header{6} = replace(header{6},sprintf('\t'),''); header{7} = replace(header{7},sprintf('\t'),''); header{8} = replace(header{8},sprintf('\t'),''); header{9} = replace(header{9},sprintf('\t'),''); 
            writecell(header,strcat(newfilename,".txt"),'Delimiter','\t'); %write the header
            writematrix(data_filt,strcat(newfilename,".txt"),'Delimiter','\t','WriteMode','append'); %add the data filtered to the file
            movefile(strcat(newfilename,".txt"),strcat(newfilename,".mot"));%change the extension from .txt to .mot

            cd(fullfile(path,subFolderNames(s)))

        end 
        cd(path)
    end
end

end

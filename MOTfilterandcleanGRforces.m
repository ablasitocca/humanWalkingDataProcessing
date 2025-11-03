
function MOTfilterandcleanGRforces(sub, driverpath, Fcw, Fcr, order, Fs, threshW, threshR, FcGRF)
% Filter and clean the ground reaction force, moment, center of pression
%
% Inputs:
% sub - string, subject identifier
% driverpath - string, path to driver.m
% Fcw - float, cutoof freq filter for walking speeds
% Fcr - float, cutoff freq filter for running speeds
% order - int, order of the filter
% Fs - int, sampling frequncy of ground reaction force plates
% threshW - int, threshold to clean the vertical force in Newtons (20N common for walking) for walking speeds
% threshR - int, threshold to clean the vertical force in Newtons for running speeds
% FcGRF - int, cutoff freq to filter the GRF 
% 
% Outputs: files processed in folder "fullfilesprocess"
% 
%
% author: A Blasi-Toccacceli
%

opensimroot = 'C:\opensim 4.5\'; %create a char array that has the opensim path toplevel directory
import org.opensim.modeling.* %import opensim api library


% %FP1 is left force plate ; FP2 is right ; X is AP dimension ; Z is ML (positive for right foot, neg for left foot)
% path for .mot files
subPathmot = strcat(driverpath,'\output\',sub,'\fullfiles');

%create folder and path for processed output .trc and .mot
cd(strcat(driverpath,"\output\",sub))

if exist("fullfilesprocessed",'dir')
else
    mkdir("fullfilesprocessed");
end 

outputpath = strcat(driverpath,'\output\',sub,'\fullfilesprocessed');

%start script
cd(subPathmot)

%make a list with mot file names
listFilesMot = struct2table(dir("*.mot")).name;
verifThresh = zeros(1,12);

for f = 1:length(listFilesMot)
    % ----------------------------------------------------------------------- %
    %import file
    file = importdata(char(listFilesMot(f))); 
    A = split(char(listFilesMot(f)),'.');
    newfilename = strcat(A{1,1},"_Dwspl_VyFilt");

    %run or walk?
    speed2 = split(A{1,1},'C');
    if str2double(speed2{2,1}) < 7 %if stride number is below 7, then it's a walking stride
        Fc = Fcw; %walk
        thresh = threshW;
    else
        Fc = Fcr; %run
        thresh = threshR;
    end

    data = file.data;
    header = file.textdata;
    nlines = length(data(:,1)); %% updates 06/30/2025
    %nlines = (split(header(2,1),"=")); nlines = str2num(nlines{2});
    ncol = (split(header(1,1),"=")); ncol = str2num(ncol{2});
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    %define filter parameters                       
    Fc = FcGRF/sqrt(2)-1^(0.5/order); %(atan((tan(pi*FcGRF/Fs))/0.802)*Fs)/pi;   %     %adjusted cutoff freq. for dual-pass filter %update cut-off frequency Winter's book p.68
    [B,A] = butter(order,Fc/(Fs/2),'low');  %Fc/Fs  %get coefficients for filter
    % ----------------------------------------------------------------------- %

    % ----------------------------------------------------------------------- %
    % apply butterworth filter for forces only at cutoff freq Fcw or Fcr 
    data_filt = data;
    data_filt(:,2:4) = filtfilt(B,A,data(:,2:4)); %apply filter on vertical, ML and AP force
    data_filt(:,11:13) = filtfilt(B,A,data(:,11:13)); %apply filter on vertical, ML and AP force
    % ----------------------------------------------------------------------- %


    % ----------------------------------------------------------------------- %
    %  Clean the data: remove all value below threshold for force only 
    % fill the table with data_filt for ground moments and COP
    data_new = zeros(nlines,ncol);
    
    %clean the data for the vertical forces only --> allows to make detection of the stride later 
    for i = 1:nlines
        if data_filt(i,3) < thresh & data_filt(i,12) < thresh %if arial phase, L and R GRF 0
            data_new(i,2:4) = 0;%left sides vertical forces
            data_new(i,11:13) = 0;%right sides vertical forces
            data_new(i,5:10) = data_filt(i,5:10); %fill the rest of the table
            data_new(i,14:19) = data_filt(i,14:19); %fill the rest of the table
            data_new(i,1) = data_filt(i,1); %time column

        elseif data_filt(i,12) < thresh & data_filt(i,3) >= thresh %if only VY for FP2 (right side) is 0
            data_new(i,11:13) = 0; %set to 0 Vertical force of right force plate
            data_new(i,1) = data_filt(i,1); %time
            data_new(i,2:10) = data_filt(i,2:10); %fill the rest of the table 
            data_new(i,14:19) = data_filt(i,14:19); %fill the rest of the table 

        elseif data_filt(i,12) >= thresh & data_filt(i,3) < thresh %if only VY for FP1 (left side) is 0
            data_new(i,2:4) = 0; %left force plate vertical force to 0
            data_new(i,1) = data_filt(i,1);%time
            data_new(i,5:19) = data_filt(i,5:19); %fill the rest of the table

        else %if 2 force plates are not 0
            data_new(i,:) = data_filt(i,:);
        end
    end
    
    header(2,1) = cellstr(strcat('nRows=',num2str(nlines))); %change header 'MarkerSize',10with the reduced number of lines
    %at this point, only the vertical, AP and ML forces are filtered and
    %cleaned. moment and COP are not modified yet
    % ----------------------------------------------------------------------- %

    % ----------------------------------------------------------------------- %
    %plot comp filter and raw data
    cd(outputpath)
    
    figure(f+12);
    subplot(2,3,1);
    plot(data(998:2804,1),data(998:2804,11)); hold on %raw data
    plot(data_filt(998:2804,1),data_filt(998:2804,11),'--');hold on%filtered data
    title('vx');
    subplot(2,3,2);
    plot(data(998:2804,1),data(998:2804,12)); hold on %raw data
    plot(data_filt(998:2804,1),data_filt(998:2804,12),'--');hold on%filtered data
    title('vy');
    subplot(2,3,3);
    plot(data(998:2804,1),data(998:2804,13)); hold on %raw data
    plot(data_filt(998:2804,1),data_filt(998:2804,13),'--');%filtered data
    title('vz');

    subplot(2,3,4);
    plot(data(998:2804,1),data(998:2804,14)); hold on %raw data
    plot(data_filt(998:2804,1),data_filt(998:2804,14),'--');%filtered data
    title('px');
    ylim([-1.5 1.5]);
    subplot(2,3,5);
    plot(data(998:2804,1),data(998:2804,16)); hold on %raw data
    plot(data_filt(998:2804,1),data_filt(998:2804,16),'--');%filtered data
    title('pz');
    ylim([-1.5 1.5]);
    subplot(2,3,6);
    plot(data(998:2804,1),data(998:2804,18)); hold on %raw data
    plot(data_filt(998:2804,1),data_filt(998:2804,18),'--');%filtered data
    title('my');
    ylim([-50 50]);

    ylabel('Force (N)');
    xlabel('Time, (sec)');
    legend('raw','butter');
    saveas(figure(f+12), strcat(sprintf("GRF for speed %d",f),".png"))
    % ----------------------------------------------------------------------- %


    % ----------------------------------------------------------------------- %
    % save data
    header{1} = replace(header{1},sprintf('\t'),''); header{3} = replace(header{3},sprintf('\t'),''); header{4} = replace(header{4},sprintf('\t'),''); header{5} = replace(header{5},sprintf('\t'),''); header{6} = replace(header{6},sprintf('\t'),''); 
    writecell(header,strcat(newfilename,".txt"),'Delimiter','\t'); %write the header
    writematrix(data_new,strcat(newfilename,".txt"),'Delimiter','\t','WriteMode','append'); %add the data filtered to the file
    movefile(strcat(newfilename,".txt"),strcat(newfilename,".mot"));%change the extension from .txt to .mot
    % ----------------------------------------------------------------------- %
    cd(subPathmot)
end

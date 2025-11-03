function TRCgapfillandfilter(sub, driverpath, Fcw, Fcr, order, Fstrc)
% fill gaps and filter motion data (.trc)
%
% Inputs:
% s - string, subject identifier
% driverpath - string, path to driver.m
% Fcw - float, cutoof freq filter for walking speeds
% Fcr - float, cutoff freq filter for running speeds
% order - int, order of the filter
% Fstrc - int, sampling frequncy of the cameras recording the motion data
%
% Outputs:
% 
%
% author: A Blasi-Toccacceli
%

opensimroot = 'C:\opensim 4.5\'; %create a char array that has the opensim path toplevel directory
import org.opensim.modeling.* %import opensim api library

% path for .trc files
subPathtrc = strcat(driverpath,'\output\',sub,'\fullfiles');


%create folder and path for processed output .trc and .mot
cd(strcat(driverpath,"\output\",sub))
if exist("fullfilesprocessed",'dir')
else
    mkdir("fullfilesprocessed");
end 

outputpath = strcat(driverpath,'\output\',sub,'\fullfilesprocessed');


% start the script
cd(subPathtrc) %goes into the folder that contains the trc files

%WARNING: to solve --> a blank line is inserted between the header and
%the values --> that may create problems to read the files with opensim

%make a list with trc file names
%delete('*_Fltr.trc') %if filtered data already present, delete them

listFilesTrc = struct2table(dir("*.trc")).name;

for f = 1:length(listFilesTrc)
    % ----------------------------------------------------------------------- %
    %import file
    opensimTable = TimeSeriesTableVec3(char(listFilesTrc(f)));
    mrkStruct = osimTableToStruct(opensimTable);
    Astr = split(char(listFilesTrc(f)),'.');
    newfilename = strcat(Astr{1,1},"_Fltr");

    %remove fake markers: is equal to nb of fake markers + 1 to avoid to filter time
    fName = fieldnames(mrkStruct);
    m=1;
    for i=1:length(fName)
        label = strsplit(string(fName(i)),'_');
        if label(1) == 'a'
            m=m+1;
        end
    end

    %run or walk?
    speed2 = split(Astr{1,1},'C');
    if str2double(speed2{2,1}) < 7 %if stride number is below 7, then it's a walking stride
        Fc = Fcw; %walk
    else
        Fc = Fcr; %run
    end
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    %set the filter caracteristics
    Fc = Fc/sqrt(2)-1^(0.5/order); %(atan((tan(pi*Fc/Fstrc))/0.802)*Fstrc)/pi;   %     %adjusted cutoff freq. for dual-pass filter %update cut-off frequency Winter's book p.68
    [B,A] = butter(order,Fc/(Fstrc/2),'low');  %Fc/Fstrc      %get coefficients for filter
    %freqz(B,A,[],Fstrc)
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    %create struct for new data
    struct_filt = struct(); %struct for new filtered data
    struct_nan = struct(); %struct that store index of NaN
    original = mrkStruct;
    for k = 1:numel(fName)-m 

        %fill the small gaps in motion data : gap length of 10 lines. if more
        %than 10 lines, return a message
        nanTable = isnan(mrkStruct.(fName{k}));
        if length(mrkStruct.(fName{k})(nanTable)) ~= 0 %if there are Nan in the column
            %identify where are the NaN (index)
            indexNaN = find(nanTable(:,1));
            mrkStruct.(fName{k}) = fillmissing(mrkStruct.(fName{k}),'linear');
            struct_nan.(fName{k}) = indexNaN;
            disp(sprintf("NaN detected for %s, marker %s",Astr{1},fName{k}));
        end


        %filter data from mrkStruct
        struct_filt.(fName{k}) = filtfilt(B,A,mrkStruct.(fName{k})); %apply filter
    end
    
    struct_filt.(fName{end}) = mrkStruct.(fName{end}); %set colomn time
    % ----------------------------------------------------------------------- %

    
    % ----------------------------------------------------------------------- %
    %make table with marker trajectories and change the label name (such as the name contains . and not _ (R.PSIS instead of R_PSIS)
    markerTable = osimTableFromStruct(struct_filt);
    for i = 0:(length(fName)-1-m)
        label = markerTable.getColumnLabels().get(i);
        a = strsplit(string(label),'_');
        b = [sprintf('%s.',a{1:end-1}),a{end}];
        markerTable.setColumnLabel(i,b);
    end
    
    markerTable.addTableMetaDataString('DataRate', num2str(250));
    markerTable.addTableMetaDataString('Units', 'mm');
    % ----------------------------------------------------------------------- %

%     % ----------------------------------------------------------------------- %
%     %verifcation filter 
%     figure(f);
%     plot(original.time,original.R_Elbow_Med);hold on
%     plot(struct_filt.time,struct_filt.R_Elbow_Med,'--');
%     ylabel('Trajectory marker');
%     xlabel('Time (sec)');
%     legend('raw X','raw Y', 'raw Z', 'fill+filt X','fill+filt Y','fill+filt Z');
%     % ----------------------------------------------------------------------- %

    % ----------------------------------------------------------------------- %
    %%save data %write trc with filtered data
    cd(outputpath)
    TRCFileAdapter.write(markerTable, strcat(newfilename,".trc"));
    save(sprintf("NaN_index_%s.mat",Astr{1}),'struct_nan');
    cd(subPathtrc)
    % ----------------------------------------------------------------------- %

end




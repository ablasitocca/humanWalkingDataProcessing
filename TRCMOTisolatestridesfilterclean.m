
function TRCMOTisolatestridesfilterclean(sub, driverpath, Fcw, Fcr, order, Fs, threshW, threshR, FcGRF, Nsti)
% detect stride event, isolate strides +  filter and clean (set to 0) the COP and moments of GRF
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
% Nsti - int, number of strides to identify. We'll keep 5 in the end
%
% Outputs: files in folder "allstrides"
% 
%
% author: A Blasi-Toccacceli
%

opensimroot = 'C:\opensim 4.5\'; %create a char array that has the opensim path toplevel directory
import org.opensim.modeling.* %import opensim api library


% path for .mot files
subPathmot = strcat(driverpath,'\output\',sub,'\fullfilesprocessed');


%create folder and path for processed output .trc and .mot
cd(strcat(driverpath,"\output\",sub))

if exist("allstrides",'dir')
else
    mkdir("allstrides");
end 

outputpath = strcat(driverpath,'\output\',sub,'\allstrides');

% param for figures
set(groot,'defaultFigureColor','w')
set(groot,'defaultaxesfontname','arial')
set(groot,'defaultaxeslinewidth',1.5)
set(groot,'defaultAxesXTickLabelRotationMode','manual')    %turns off autorotation of label
set(groot,'defaultLineLineWidth',2.0);
set(groot,'defaultAxesTickLabelInterpreter','latex')

format long



%start script
cd(subPathmot)

%identify stride for right leg dominant based on vertical GRF (FP2)
listFilesMotFltr = struct2table(dir("*Dwspl_VyFilt.mot")).name;
listFilesTrcFltr = struct2table(dir("*Fltr.trc")).name;

fig = 25;

for f = 1:length(listFilesMotFltr)
    % ----------------------------------------------------------------------- %
    %import files
    %mot GRF
    fileMot = importdata(char(listFilesMotFltr(f))); 
    dataGrf = fileMot.data;
    header = fileMot.textdata;
    nlines = (split(header(2,1),"=")); nlines = str2num(nlines{2});
    ncol = (split(header(1,1),"=")); ncol = str2num(ncol{2});

    %trc motion
    opensimTable = TimeSeriesTableVec3(char(listFilesTrcFltr(f)));
    mrkStruct = osimTableToStruct(opensimTable);
    fName = fieldnames(mrkStruct);

    A = split(char(listFilesMotFltr(f)),'.');
    B = split(A{1,1},'_');
    speed = split(B{1,1},'C');
    speed2 = speed{2,1};
    % ----------------------------------------------------------------------- %

    % ----------------------------------------------------------------------- %
    %create folder that will store the strides if doesn't exist
    cd(outputpath);
    if exist(speed2,'dir')% || isnan(T.(sub).(speeds(j)).(strides(1))(1)) == 1 
        cd(fullfile(outputpath, speed2));
    else
        mkdir(speed2);
        cd(fullfile(outputpath, speed2));
    end 
    % ----------------------------------------------------------------------- %

    %run or walk?
    %speed2 = split(A{1,1},'C');
    if str2double(speed2) < 7 %if stride number is below 7, then it's a walking stride
        thresh = threshW;
    else
        thresh = threshR;
    end


    % ----------------------------------------------------------------------- %
    %identify where to cut
    %stride starts when Vy_2(i-1) = 0 and Vy_2(i) =! 0

    s=0;
    co=1;
    %loop to find start and end time for strides
    while s<Nsti %continue while the number of strides s is below Nsti 
        for l = co:nlines
            %look for the first change from 0 to non-0 on VY-2 (column 12 - Vy on right side)
            if (abs(dataGrf(l,12))< 0.002) && (dataGrf(l+1,12)>thresh) && (dataGrf(l+2,12)>thresh) && (dataGrf(l+3,12)>thresh) && (dataGrf(l+4,12)>thresh) && (dataGrf(l+5,12)>thresh) && (dataGrf(l+6,12)>thresh) && (dataGrf(l+7,12)>thresh) && (dataGrf(l+8,12)>thresh) && (dataGrf(l+9,12)>thresh) && (dataGrf(l+10,12)>thresh)
                starttime = l+1;
                break
            end
        end

        for m = starttime:nlines
            if ((abs(dataGrf(m,12))< 0.002) && (dataGrf(m+1,12)>thresh) && (dataGrf(m+2,12)>thresh) && (dataGrf(m+3,12)>thresh) && (dataGrf(m+4,12)>thresh) && (dataGrf(m+5,12)>thresh) && (dataGrf(m+6,12)>thresh) && (dataGrf(m+7,12)>thresh) && (dataGrf(m+8,12)>thresh) && (dataGrf(m+9,12)>thresh) && (dataGrf(m+10,12)>thresh)) && ((m-starttime) > 50)
                endtime = m;
                break
            end 
        end
        co = endtime;
        % ----------------------------------------------------------------------- %


        % ----------------------------------------------------------------------- %
        %cut the data 
        %trc
        struct_cut = struct(); %create struct for cut data

        for k = 1:numel(fName) %fill struct_cut
            struct_cut.(fName{k}) = mrkStruct.(fName{k})(ceil(starttime/6):ceil(endtime/6),1:end);
        end

        %make table with marker trajectories and change the label name (such as th
        %ename contains . and not _ (R.PSIS instead of R_PSIS)
        markerTable = osimTableFromStruct(struct_cut);

        for i = 0:(length(fName)-2)
            label = markerTable.getColumnLabels().get(i);
            a = strsplit(string(label),'_');
            b = [sprintf('%s.',a{1:end-1}),a{end}];
            markerTable.setColumnLabel(i,b);
        end

        markerTable.addTableMetaDataString('DataRate', num2str(250));
        markerTable.addTableMetaDataString('Units', 'mm');

        % .mot
        dataGRF_cut = zeros(endtime-starttime-1,ncol); %create table that will host the data

        for i = 1:endtime-starttime-1     %%fill the table
            dataGRF_cut(i,:) = dataGrf(i+starttime-1,:);
        end
        % ----------------------------------------------------------------------- %


        % ----------------------------------------------------------------------- %
        % clean moment and COP based on the value of the vertical force 
        for l = 1:length(dataGRF_cut(:,1))
            if abs(dataGRF_cut(l,3)) < 0.002
                dataGRF_cut(l,5:10) = 0;
            end
            if abs(dataGRF_cut(l,12)) < 0.002
                dataGRF_cut(l,14:19) = 0;
            end
        end
        % ----------------------------------------------------------------------- %

        % ----------------------------------------------------------------------- %
        %filtering COP and moments excluding parts that are set to 0
        original = dataGRF_cut;
        dataGRF_fit = dataGRF_cut;
        dataGRF_cut_filt = dataGRF_cut;
        
        %find first start and stop indexes on the left side
        nonzeroIndex_L = find(dataGRF_cut(:,5));
        
        start_L = [];
        stop_L = [];
        
        c=1;
        while c < length(nonzeroIndex_L)
            start_L = [start_L nonzeroIndex_L(c)];
            for m = c:length(nonzeroIndex_L)
                if m == length(nonzeroIndex_L) || nonzeroIndex_L(m+1) ~= nonzeroIndex_L(m)+1 
                    stop_L = [stop_L nonzeroIndex_L(m)];
                    c=m+1;
                    break
                 end
            end
        end
        
        %apply filter on left side
        for k = 1:length(start_L)
            if (stop_L(k) - start_L(k)) > 13
                % apply filter: on moment and COP 

                %handle 100 endpoints using linear fits for px and pz
                HS = start_L(k);                %get heelstrike time point
                TO =  stop_L(k);                %get toe-off time point
                pts = 200;                      %index after which we stop the fit. 0 is HS
                pts2 = 50;                      %start the fit after pts2 points. Seems to work best than 25
                
                if HS+pts <= length(dataGRF_cut(:,1))
                    first100_time = dataGRF_cut(HS:HS+pts,1);    %get first 100 time points after heelstrike
                    first100_time2 = dataGRF_cut(HS+pts2:HS+pts,1);   %restricted time
                    first100_COPx = dataGRF_cut(HS+pts2:HS+pts,5);   %get first 100 points after heelstrike for COPx, COPz
                    first100_COPz = dataGRF_cut(HS+pts2:HS+pts,7);   %get first 100 points after heelstrike for COPx, COPz
    
                    %fit a line to the first 100 points (type 1 correction)
                    p1x = polyfit(first100_time2, first100_COPx, 1); 
                    fit_COPx_type1 = polyval(p1x, first100_time); 
    
                    p1z = polyfit(first100_time2, first100_COPz, 1); 
                    fit_COPz_type1 = polyval(p1z, first100_time);
                    
                    %replace data with fitted values 
                    dataGRF_fit(HS:HS+pts,5) = fit_COPx_type1; 
                    dataGRF_fit(HS:HS+pts,7) = fit_COPz_type1; 
    
                    %apply filter 
                    Fc = FcGRF/sqrt(2)-1^(0.5/order);
                    [BMP,AMP] = butter(order,Fc/(Fs/2),'low'); %get the parameters
                    dataGRF_cut_filt(start_L(k):stop_L(k),5:10) = filtfilt(BMP,AMP,dataGRF_fit(start_L(k):stop_L(k),5:10));%%
                end
            end
        end

        %find first start and stop indexes on the right side
        nonzeroIndex_R = find(dataGRF_cut(:,14));
        
        start_R = [];
        stop_R = [];
        
        c=1;
        while c < length(nonzeroIndex_R)
            start_R = [start_R nonzeroIndex_R(c)];
            for m = c:length(nonzeroIndex_R)
                if m == length(nonzeroIndex_R) || nonzeroIndex_R(m+1) ~= nonzeroIndex_R(m)+1 
                    stop_R = [stop_R nonzeroIndex_R(m)];
                    c=m+1;
                    break
                 end
            end
        end
        
        %apply filter on right side
        for k = 1:length(start_R)
            if (stop_R(k) - start_R(k)) > 13 & (HS+pts) < length(dataGRF_cut(:,1))
                %handle 100 endpoints using linear fits for px and pz
                HS = start_R(k);                %get heelstrike time point
                TO =  stop_R(k);                %get toe-off time point
                pts = 200;                      %index after which we stop the fit. 0 is HS
                pts2 = 50;                      %start the fit after pts2 points. Seems to work best than 25

                first100_time = dataGRF_cut(HS:HS+pts,1);    %get first 200 time points after heelstrike
                first100_time2 = dataGRF_cut(HS+pts2:HS+pts,1);   %restricted time
                first100_COPx = dataGRF_cut(HS+pts2:HS+pts,14);   %get first 200 points after heelstrike for COPx, COPz
                first100_COPz = dataGRF_cut(HS+pts2:HS+pts,16);   %get first 200 points after heelstrike for COPx, COPz

                %fit a line to the first 100 points (type 1 correction)
                p1x = polyfit(first100_time2, first100_COPx, 1); 
                fit_COPx_type1 = polyval(p1x, first100_time); 

                p1z = polyfit(first100_time2, first100_COPz, 1); 
                fit_COPz_type1 = polyval(p1z, first100_time);
                
                %replace data with fitted values and filter 
                dataGRF_fit(HS:HS+pts,14) = fit_COPx_type1; 
                dataGRF_fit(HS:HS+pts,16) = fit_COPz_type1; 

                %apply filter 
                Fc = FcGRF/sqrt(2)-1^(0.5/order);
                [BMP,AMP] = butter(order,Fc/(Fs/2),'low'); %get the parameters
                dataGRF_cut_filt(start_R(k):stop_R(k),14:19) = filtfilt(BMP,AMP,dataGRF_fit(start_R(k):stop_R(k),14:19));%%


            end
        end

        % ----------------------------------------------------------------------- %

        % % ----------------------------------------------------------------------- %
        %verification identification of stride on vertical force Vy, COP and moments and save figure plot GRF
        figure(fig);
        set(gca,'Color','w')
        set(figure(fig),'Position',[1 1 1920/2 1080]) %laptop pixel size

        subplot(2,2,1);
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,12)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,3));
        title(sprintf("speed %d, stride %d",f,s));
        xlabel('time (s)');
        ylabel('vertical GRF (N)');
        legend('Vy right','Vy left');


        subplot(2,2,2);
        plot(original(:,1),original(:,14)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,14));hold on
        plot(original(:,1),original(:,5)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,5)); hold on
        legend('raw_R','butter_R','raw_L','butter_L');
        title('px');
        xlabel('time (s)');
        ylabel('px');
        ylim([-1.5 1.5]);

        subplot(2,2,3);
        plot(original(:,1),original(:,16)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,16));hold on
        plot(original(:,1),original(:,7)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,7));hold on
        legend('raw_R','butter_R','raw_L','butter_L');
        title('pz');
        xlabel('time (s)');
        ylabel('pz');
        ylim([-1.5 1.5]);

        subplot(2,2,4);
        plot(original(:,1),original(:,18)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,18));hold on
        plot(original(:,1),original(:,9)); hold on
        plot(dataGRF_cut_filt(:,1),dataGRF_cut_filt(:,9));hold on
        legend('raw_R','butter_R','raw_L','butter_L');
        title('my');
        xlabel('time (s)');
        ylabel('my');
        ylim([-50 50]);

        saveas(figure(fig), strcat(sprintf("Verif stride cut speed %d, stride %d",f,s),".png"));
         fig = fig+1;
        % % ----------------------------------------------------------------------- %

        %cd(fullfile(outputpath, speed2));
        % ----------------------------------------------------------------------- %

        % ----------------------------------------------------------------------- %
        %save data into files
        TRCFileAdapter.write(markerTable, strcat('AZ5150',sub,"C",speed2,"_",string(s),".trc"));

        GRFnewfilename = strcat('AZ5150',sub,"C",speed2,"_",string(s));
        header(2,1) = cellstr(strcat('nRows=',num2str(nlines))); %change header with the reduced number of lines    
        header{1} = replace(header{1},sprintf('\t'),''); header{3} = replace(header{3},sprintf('\t'),''); header{4} = replace(header{4},sprintf('\t'),''); header{5} = replace(header{5},sprintf('\t'),''); header{6} = replace(header{6},sprintf('\t'),''); 
        writecell(header,strcat(GRFnewfilename,".txt"),'Delimiter','\t'); %write the header %\t
        writematrix(dataGRF_cut_filt,strcat(GRFnewfilename,".txt"),'Delimiter','\t','WriteMode','append'); %add the data downsample to the file
        movefile(strcat(GRFnewfilename,".txt"),strcat(GRFnewfilename,".mot"));%change the extension from .txt to .mot
        % ----------------------------------------------------------------------- %

        s = s+1; %
    end
    % ----------------------------------------------------------------------- %

    cd(subPathmot)
end

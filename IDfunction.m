function IDfunction(sub, driverpath)
% Run Inverse Dynamics algorithm for every stride for the subject. Take a
% geenric ID settings file and adapt it to give the good speed, stride and
% extenal loads associated file
%
% Inputs:
% sub - string, subject identifier
% driverpath - string, path to driver.m
% scaledmodelName - string, path + name of scaled model to use
% SetupIDFile - string, path + name of file for ID settings 
%
% Outputs: files in "idresults"
% 
%
% author: A Blasi-Toccacceli
%


opensimroot = 'C:\opensim 4.5\'; %create a char array that has the opensim path toplevel directory
import org.opensim.modeling.* %import opensim api library


% path for grf.mot files
subPathmot = strcat(driverpath,'\output\',sub,'\fivestrides');
% path for ik results
subPathIk = strcat(driverpath,'\output\',sub,'\ikresultsfilt');
%ID settings generic
SetupIDFile = fullfile(driverpath,'osimsetupfiles',sub,'IDsettings.xml');


%create folder and path for id results
cd(strcat(driverpath,"\output\",sub))

if exist("idresults",'dir')
else
    mkdir("idresults");
end 

outputpath = strcat(driverpath,'\output\',sub,'\idresults');


% Get a list of folders of each speed
files = dir(subPathmot);
dirFlags = [files.isdir];
subFolders = files(dirFlags); 
folderSpeeds = {subFolders(3:end).name}; % Start at 3 to skip . and ..
folderSpeeds(ismember(folderSpeeds,'data c3d')) = []; %to remove the folder that contains the c3d files


% Loop over the different speeds
for F = 1:length(folderSpeeds)
    speed = folderSpeeds{F};

    % change path
    cd(fullfile(subPathmot,speed));

    % Load the model and initialize
    scaledmodelName = strcat(driverpath,'\models\',sub,'\model_scaled_',speed,'.osim'); %depend on the speed

    if exist(scaledmodelName, 'file')
        model = Model(scaledmodelName);
        model.initSystem();
    
        % load ID opensim tool with the generic setup file
        idTool = InverseDynamicsTool(SetupIDFile);
    
        % Tell Tool to use the loaded model
        idTool.setModel(model);
    
        %create folder for each speed to store the results
        outputpathspeed = fullfile(outputpath,speed);
    
        if exist(outputpathspeed,'dir')
        else
            mkdir(outputpathspeed);
        end 
    
        % change path
        cd(fullfile(subPathmot,speed));
    
        % make a loop with the trc files % loop over the strides
        trcFiles = dir ('*.trc');
        for f = 1:length(trcFiles);
            trcFile = trcFiles(f);
            name = strsplit(trcFile.name,'.');
            stride = strsplit(name{1},'_');
    
            % load ik_filt_results.mot for initial time and final time
            ikfile = fullfile(subPathIk,folderSpeeds{F},[name{1} '_ik_filt.mot']);
            motData = Storage(ikfile);
            initial_time = motData.getFirstTime();
            final_time = motData.getLastTime();
    
            % get the external load file .xml
            extloadfile = strcat('extloads',folderSpeeds{F},'_',stride{2},'.xml');
    
            % set information in the ID setting file
            idTool.setExternalLoadsFileName(extloadfile); %set external load file
            idTool.setCoordinatesFileName(ikfile); % set coordinate file: ik.mot
            idTool.setStartTime(initial_time); % initial time for ik file
            idTool.setEndTime(final_time); %final time for Ik file
            idTool.setOutputGenForceFileName(fullfile(outputpathspeed,[name{1} '_id.sto'])); %set name of the id results file
            idTool.setLowpassCutoffFrequency(4); % set the cutooff frequcny
            idTool.setResultsDir(outputpathspeed); % set the results directory
    
            % Run IK 
            idTool.run(); 
    
        end
    else
        disp(scaledmodelName);
        disp("model does not exist");
    end
    % change path for the next iteration of the loop: go back to subject folder
    cd(fullfile(subPathmot,speed));
end
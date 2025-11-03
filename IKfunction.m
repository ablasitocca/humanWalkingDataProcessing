function IKfunction(sub, driverpath)
% Run an IK with a scaled model 
% 
% Inputs:
% sub - string, subject identifier
% driverpath - string, path to driver.m
%
% Outputs: files in "ikresults"
% 
%
% author: A Blasi-Toccacceli
%

opensimroot = 'C:\opensim 4.5\'; %create a char array that has the opensim path toplevel directory
import org.opensim.modeling.* %import opensim api library


% path for .trc files % folder that contains the five good strides
subfivestridespath = strcat(driverpath,'\output\',sub,'\fivestrides');


%create folder and path for ik results
cd(strcat(driverpath,"\output\",sub))

if exist("ikresults",'dir')
else
    mkdir("ikresults");
end 

outputpath = strcat(driverpath,'\output\',sub,'\ikresults');

% Get a list of IKsettings_00S.xml: get a list of the static files used 
settingspath = strcat(driverpath,'\osimsetupfiles\',sub);
cd(settingspath);
listIKFiles = struct2table(dir("IKsettings_0*")).name;


% Loop over the different speeds
for F = 1:length(listIKFiles)
    
    % get generic IK file
    file = listIKFiles{F};
    SetupIKFile = fullfile(driverpath,'osimsetupfiles',sub,file);

    %get speed name from IK file name
    A = split(char(file),'.');
    B = split(A{1,1},'_');
    speed = B{2,1}
    

    % Load the model and initialize
    scaledmodelName = strcat(driverpath,'\models\',sub,'\model_scaled_',speed,'.osim'); %depend on the speed
    model = Model(scaledmodelName);
    model.initSystem();
    
    % load IK opensim tool with the generic setup file
    ikTool = InverseKinematicsTool(SetupIKFile);
    
    % Tell Tool to use the loaded model
    ikTool.setModel(model);


    %create folder for each speed to store the results
    %outputpathspeed = fullfile(outputpath,folderSpeeds{F})
    outputpathspeed = fullfile(outputpath,speed);

    if exist(outputpathspeed,'dir')
    else
        mkdir(outputpathspeed);
    end 

    % change path
    cd(fullfile(subfivestridespath,speed));

    % make a loop with the trc files
    trcFiles = dir ('*.trc');
    for f = 1:length(trcFiles);
        trcFile = trcFiles(f);
        name = strsplit(trcFile.name,'.');
        %load the trc file to get start and end time
        opensimTable = TimeSeriesTableVec3(trcFile.name);
        mrkStruct = osimTableToStruct(opensimTable);
        initial_time = mrkStruct.time(1);
        final_time = mrkStruct.time(end);

        % Setup the ikTool for this trial
        ikTool.setName(name{1});
        ikTool.setMarkerDataFileName(trcFile.name);
        ikTool.setStartTime(initial_time);
        ikTool.setEndTime(final_time);
        ikTool.setOutputMotionFileName(fullfile(outputpathspeed,[name{1} '_ik.mot']));

        %to check how the setup file is filled
        outfile = ['Setup_IK_' name{1} '.xml'];
        ikTool.print(fullfile(subfivestridespath,speed,outfile));

        %cd(outputpath)

        % Run IK 
        ikTool.run();

    end
    % change path for the next iteration of the loop: go back to subject folder
    cd(fullfile(subfivestridespath,speed));
end

function createextloadsxmlfile(sub, driverpath)
% Take a generic file for external loads (should be named "extloads.xml")
% and create a version of the extloads file for each stride. Change only the
% grf.mot file associated with the extload file (data file). In the generic extload
% file, the forces and moments should be written, location of application
% of the force, etc...
%
% Inputs:
% sub - string, subject identifier
% driverpath - string, path to driver.m
%
% Outputs: files in "osimsetupfiles"
% 
%
% author: A Blasi-Toccacceli
%

opensimroot = 'C:\opensim 4.5\'; %create a char array that has the opensim path toplevel directory
import org.opensim.modeling.* %import opensim api library


% path for grf.mot files
subPathmot = strcat(driverpath,'\output\',sub,'\fivestrides');
% path for ik results
subPathIk = strcat(driverpath,'\output\',sub,'\ikresults');
% output path
outputpath = fullfile(driverpath,'osimsetupfiles',sub);
%generic external load file
extloadfile = fullfile(outputpath,'extloads.xml');


% Get a list of folders of each speed
files = dir(subPathmot);
dirFlags = [files.isdir];
subFolders = files(dirFlags); 
folderSpeeds = {subFolders(3:end).name}; % Start at 3 to skip . and ..
folderSpeeds(ismember(folderSpeeds,'data c3d')) = []; %to remove the folder that contains the c3d files


% Loop over the different speeds
for F = 1:length(folderSpeeds)
    folderSpeeds{F};

    % change path
    cd(fullfile(subPathmot,folderSpeeds{F}));

    % make a loop over the strides
    trcFiles = dir ('*.trc');
    for f = 1:length(trcFiles);
        trcFile = trcFiles(f);
        name = strsplit(trcFile.name,'.');
        stride = strsplit(name{1},'_');

        % grf external load file to create the external load file xml
        grffile = fullfile(subPathmot,folderSpeeds{F},[name{1} '.mot']); %get the mot grf file associated with the IK_results.mot
        
        % name of the new xml file 
        newfilename = strcat('extloads',folderSpeeds{F},'_',stride{2},'.xml');

        % go in setup files folder
        cd(outputpath)
        
        % Read the generic external loads file
        xmlDoc = xmlread(extloadfile);
        
        % Locate and modify the data file element
        muElement = xmlDoc.getElementsByTagName('datafile').item(0);
        muElement.setTextContent(grffile);
        
        % Write the modified XML to a new file
        xmlwrite(newfilename, xmlDoc);

    end
    % change path for the next iteration of the loop: go back to subject folder
    cd(fullfile(subPathmot,folderSpeeds{F}));
end
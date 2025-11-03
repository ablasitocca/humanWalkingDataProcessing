function C3D2MOTTRC(sub,driverpath)
% Convert .c3d to .mot and .trc
%
% Inputs:
% s - string, subject identifier
% pathname - string, folder that contains the c3d data of the subject
%
% Outputs:
% build .trc and .mot files from c3d data
%
% author: A Blasi-Toccacceli
%

% path for c3d data
subPathc3d = strcat(driverpath,'\datac3d\',sub); 


%create folder and path for output .trc and .mot
cd(strcat(driverpath,"\output"))
if exist(sub,'dir')
else
    mkdir(sub);
    cd(sub)
end 
if exist("fullfiles",'dir')
else
    mkdir("fullfiles");
end 

outputpath = strcat(driverpath,'\output\',sub,'\fullfiles');


% start the script
cd(subPathc3d) %goes into the folder that contains the c3d files
%make a list with c3d file names
listFiles = struct2table(dir("**")).name;


for f = 3:length(listFiles) %start at 3 to avoid the files named . and ..

    filename = char(listFiles(f));
    % ----------------------------------------------------------------------- %
    % Get the path to a C3D file
    %[filename, path] = uigetfile('*.c3d');
    c3dpath = fullfile(subPathc3d,filename);
    
    %build new filename from existing C3D filename
    new_filename = filename(1:end-3);
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    % Construct an opensimC3D object with input c3d path
    % Constructor takes full path to c3d file and an integer for forceplate
    % representation (1 = COP). 
    
    c3d = osimC3D(c3dpath,1);
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    % Get some stats...
    % Get the number of marker trajectories
    nTrajectories = c3d.getNumTrajectories();
    % Get the marker data rate
    rMakers = c3d.getRate_marker();
    % Get the number of forces 
    nForces = c3d.getNumForces();
    % Get the force data rate
    rForces = c3d.getRate_force();
    
    % Get Start and end time
    t0 = c3d.getStartTime();
    tn = c3d.getEndTime();
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    % Rotate the data from the CAREN output
    c3d.rotateData('y',-90)
    c3d.rotateData('z', 90)
    c3d.rotateData('x',-180)
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    % Get the c3d in different forms
    % Get OpenSim tables
    markerTable = c3d.getTable_markers();
    forceTable = c3d.getTable_forces();
    % Get as Matlab Structures
    [markerStruct forceStruct] = c3d.getAsStructs();
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    % Convert COP (mm to m) and Moments (Nmm to Nm)
    c3d.convertMillimeters2Meters();
    % ----------------------------------------------------------------------- %
    
    % ----------------------------------------------------------------------- %
    % Write the marker and force data to file

    % Write marker data to trc file.
    c3d.writeTRC([new_filename 'trc']);

    % This function assumes point and torque data are in mm and Nmm and
    % converts them to m and Nm. If your C3D is already in M and Nm,
    % comment out the internal function convertMillimeters2Meters()
    c3d.writeMOT([new_filename 'mot'])
    %c3d.writeMOT('test_data_forces.mot');
    % ----------------------------------------------------------------------- %

    cd(subPathc3d)

    % change for output path
    movefile( fullfile(subPathc3d,strcat(new_filename,'trc')) , fullfile(outputpath,strcat(new_filename,'trc')) );
    movefile( fullfile(subPathc3d,strcat(new_filename,'mot')) , fullfile(outputpath,strcat(new_filename,'mot')) );

end 


clear; clc; close all;
tStart = tic;
warning off all;

n_par = feature('numcores');    % assign number of workers to number of physical cores on local machine
n_pop = 32;
% assign population size according to 1) the number of parameters (N) and 2) the number of workers available (n_par)
% - cma-es recommends (4 + floor(3*log(N)))
% - we recommend k*n_par, where k = 1, 2, 3, ...

addpath('./data_opt')
addpath('./ext')
addpath('./model')
addpath('./src')

% Set name of optimized control parameters from CMA-ES
% - Leave as '' to run CMA-ES with control parameters as initial seed of ones
% - Input .mat file name to run CMA-ES with previously optimized control parameters as an initial seed
param_file = 'param_obese_ACT+KF_v15';          % obese model optimizing cost_weight_ACT=0.6 and optimizing cost_weight_KF=0.4

% Uncomment below for manual setting
% param_file = '';

%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set control parameters
%%%%%%%%%%%%%%%%%%%%%%%%%%%
if isempty(param_file)
    % reflex controller (2015 Song and Geyer): 7 initial conditions + 64 control parameters
    initParam = ones(71, 1);
else
    load(['data_opt/' param_file], 'out');
    initParam = out.solutions.recentbest.x;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set sim and optim parameters
%%%%%%%%%%%%%%%%%%%%%%%%%%%

objFile     = 'parfor_sim';
objFile1    = 'sim_nms_reflex2015_2D_integKF_A2';

% Set model from the name of the parameter set
% - 'param_baseline...':  nms_reflex2015_2D_baseline_cost
% - 'param_obese...':     nms_reflex2015_2D_obese_cost
% - any other name, or manual setting (param_file = ''), uses the obese model
if startsWith(param_file, 'param_baseline')
    model	= 'nms_reflex2015_2D_baseline_cost';
    strSave = 'baseline';
else
    model	= 'nms_reflex2015_2D_obese_cost';
    strSave = 'obese';
end

% Set simulation mode (flag_modelMode)
% - 'normal':       slower computation
% - 'accelerator':   faster computation, but requires building MEX file
% - we recommend using 'accelerator' for hand tuning and optimization while
%   using normal for typical troubleshooting
load_system(model);
flag_modelMode = 'accelerator';
set_param(model, 'SimulationMode', flag_modelMode);
simModelMode = get_param(model, 'SimulationMode');
disp(['Model in ' simModelMode ' mode']);

% simulation and optimization variables
% - used in sim_nms_reflex2015_2D_integKF_A2.m and the model set above
sim_params.model                    = model;
sim_params.t_sim                    = 20;
sim_params.dt_max                   = 0.001;
sim_params.dt_data                  = 0.001;
sim_params.obesity_scale            = 1;            % added mass = 60*obesity_scale [kg], also scales muscle Fmax (see nms_MS_2D_scaled.m)
sim_params.unscale_VAS_RF           = 0;            % 1: VAS and RF keep baseline Fmax (not scaled with obesity_scale)

optim_params.c_off                  = 1e12;
optim_params.cost_v_tgt             = 1.5;          % target speed [m/s]
optim_params.v_range                = 0.02;         % accepted speed tolerance [m/s]
optim_params.pain_max               = 0;
optim_params.thetaTrunk_max         = 10;           % [deg]
optim_params.cost_weight_act        = 0.6;          % weight of muscle activation cost
optim_params.cost_act_exponent      = 2;
optim_params.cost_weight_KF         = 0.4;          % weight of knee force cost
optim_params.cost_KF_exponent       = 2;
optim_params.nStep_startKin         = 2;            % start checking SSW after nStep_startKin steps since the control changed
optim_params.nStep_obj              = 6;            % calculate obj fn for nStep_obj steps of SSW, minval = 1
optim_params.SSW_kin                = 0.03;         % allows SS_kin difference in total (among x,y pos. of 5 markers)
% cmaes options
sigma_scale = 1E-1;
sigma_scale_small = .1;

opts.stopOnEqualFunctionValues  = 0;
opts.DiagonalOnly = 1;
opts.DispModulo = 1;
opts.EvalParallel = 1;
opts.maxiter = 800;
opts.PopSize = n_pop;

% Name of the saved parameter file and log directory
% - data_opt/param_<body>_<cost>_v<speed>_<timestamp>.mat,
%   log files in data_opt/<body>_<cost>_v<speed>_<timestamp>/
%   <body>:      baseline or obese
%   <cost>:      ACT (cost_weight_KF = 0) or ACT+KF (cost_weight_KF > 0)
%   <speed>:     cost_v_tgt*10, e.g. v15 for 1.5 m/s
%   <timestamp>: start time of the run, yyyy_mm_dd_HH_MM
% - e.g. param_obese_ACT+KF_v15_2026_12_11_21_30.mat

% To resume from stopped CMA-ES, set opts.Resume = 1 and set str_resume
% - cmaes resumes from opts.SaveFilename (<model>_variablescmaes.mat) in the
%   log directory of the stopped run, e.g. str_resume = 'obese_ACT_v15_2026_12_11_21_30'
opts.Resume = 0;
str_resume = '';

% parpool setup start
if ~isempty(gcp('nocreate'))
    delete(gcp('nocreate'))
end
load_system(model);
c = parcluster;
p = parpool(c, n_par);
model_files = dependencies.fileDependencyAnalysis(model);
model_files{end + 1} = ['src/' objFile1 '.m'];
model_files{end + 1} = 'model/nms_MS_2D_scaled.m';
model_files{end + 1} = 'model/nms_Inertial_Properties.m';      % obese body
model_files{end + 1} = 'model/nms_MechInit_2D_scaleSkel.m';    % baseline body
model_files{end + 1} = 'model/nms_Muscle_Specific_Parameters.m';
model_files{end + 1} = 'model/setInitPar_optim_2D.m';
model_files{end + 1} = 'model/setCtrlPar_ranged_reflex2015_2D.m';
model_files{end + 1} = 'model/setParRange_reflex2015_2D.m';

p.addAttachedFiles(model_files);
spmd
    currDir = pwd;
    addpath(currDir);
    tmpDir = fullfile(tempdir, sprintf('w%d', spmdIndex));
    mkdir(tmpDir);
    cd(tmpDir);
    load_system(model);
    set_param(model, 'SimulationMode', flag_modelMode);
end

varargin = {objFile1, sim_params, optim_params, tmpDir};

% v_sPar specifies parameters that use a smaller exploration range during optimization
v_sPar	= [1:7 10:12];

sigma   = sigma_scale*abs(initParam);
sigma(v_sPar)   = sigma(v_sPar)*sigma_scale_small;
sigma = max(sigma, sigma_scale*sigma_scale_small);

% log files setup (naming convention above)
if optim_params.cost_weight_KF > 0
    str_cost = 'ACT+KF';
else
    str_cost = 'ACT';
end
if opts.Resume
    str_run = str_resume;
else
    str_date = datestr(datetime('now'), 'yyyy_mm_dd_HH_MM');
    str_run = [strSave '_' str_cost '_v' sprintf('%02d', round(optim_params.cost_v_tgt*10)) ...
        '_' str_date];
end
st_dir = ['data_opt/' str_run];
if ~isfolder(st_dir)
    mkdir(st_dir);
end
disp(['Saving to data_opt/param_' str_run '.mat']);
opts.LogFilenamePrefix = [st_dir '/' model '_'];
opts.SaveFilename = [st_dir '/' model '_variablescmaes.mat'];

% run cmaes
tic;
try
    [xmin, fmin, counteval, stopflag, out, bestever] = ...
        cmaes( objFile, initParam, sigma, opts, varargin);
    flag_error = 0;
catch exception
    exception.message
    flag_error = 1;
end

% stop the timer and display elapsed time
elapsedTime = toc;
hours = floor(elapsedTime / 3600);
minutes = floor(mod(elapsedTime, 3600) / 60);
seconds = mod(elapsedTime, 60);
fprintf('Elapsed time is %d hours, %d minutes and %.2f seconds.\n', hours, minutes, seconds);

if ~flag_error
    % saved as data_opt/param_<str_run>.mat; load with main_reflex2015_2D.m
    save(['data_opt/param_' str_run], ...
        'out', 'model', 'sim_params', 'optim_params');
end

plotcmaesdat(1, opts.LogFilenamePrefix)

% clean up parpool
spmd
    cd(currDir);
    rmdir(tmpDir, 's');
    rmpath(currDir);
    close_system(model, 0);
end

close_system(model, 0)
delete(gcp('nocreate'))

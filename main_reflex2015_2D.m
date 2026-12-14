clear; close all;
clc;
warning off all;

addpath('./data_opt')
addpath('./ext')
addpath('./model')
addpath('./src')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Select an optimized parameter set to load %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Set name of optimized control parameters from CMA-ES
% - the following are examples for setting parameter file names
param_file = 'param_obese_ACT+KF_v15';          % obese model optimizing cost_weight_ACT=0.6 and optimizing cost_weight_KF=0.4

% Uncomment below for manual setting
% param_file = '';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set simulation model %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Set model from the name of the parameter set
% - 'param_baseline...':  nms_reflex2015_2D_baseline_cost
% - 'param_obese...':     nms_reflex2015_2D_obese_cost
% - any other name, or manual setting (param_file = ''), uses the obese model
if startsWith(param_file, 'param_baseline')
    model	= 'nms_reflex2015_2D_baseline_cost';
else
    model	= 'nms_reflex2015_2D_obese_cost';
end
load_system(model);

% Set simulation mode (flag_modelMode)
% - 'normal':       slower computation
% - 'accelerator':   faster computation, but requires building MEX file
% - we recommend using 'accelerator' for hand tuning and optimization while
%   using normal for typical troubleshooting
flag_modelMode = 'accelerator';
set_param(model, 'SimulationMode', flag_modelMode);
simModelMode = get_param(model, 'SimulationMode');
disp(['Model in ' simModelMode ' mode']);

%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set sim and optim parameters %
%%%%%%%%%%%%%%%%%%%%%%%%%%

if ~isempty(param_file)
    load(['data_opt/' param_file], 'out', 'sim_params', 'optim_params');
    % load out (CMA-ES output), sim_params, optim_params
    params = out.solutions.recentbest.x;
else % to manually set the control parameters
    % reflex controller (2015 Song and Geyer): 7 initial conditions + 64 control parameters
    params = ones(71, 1);

    % simulation and optimization parameters
    % - used in sim_nms_reflex2015_2D_integKF_A2.m and the model set above
    % - leave uncommented to set parameters
    % - comment if loading these parameters from a saved CMA-ES optimization
    sim_params.model                    = model;
    sim_params.t_sim                    = 20;
    sim_params.dt_max                   = 0.001;
    sim_params.dt_data                  = 0.001;
    sim_params.obesity_scale            = 1;            % added mass = 60*obesity_scale [kg], also scales muscle Fmax (see nms_MS_2D_scaled.m)
    sim_params.unscale_VAS_RF           = 0;              % 1: VAS and RF keep baseline Fmax (not scaled with obesity_scale)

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
end

% display model height, weight, and computation time (simulationTime/realTime [%])
flag_disp = 1;


%%%%%%%%%%%%%%%%%%
% Run simulation %
%%%%%%%%%%%%%%%%%%
f = sim_nms_reflex2015_2D_integKF_A2(params, sim_params, optim_params, flag_disp);

clear; close all;
clc;
warning off all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Paths
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

addpath('./data_opt')
addpath('./data_save')
addpath('./ext')
addpath('./model')
addpath('./src')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 0.0 Set flags for desired outcome
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

flag_disp       = 1;    % print subject height and mass
flag_MechDisp   = 1;    % open the Mechanics Explorer animation
flag_save       = 1;    % save simData to outDir

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1.0 Parameters from optimization
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% set parameter files from data_opt/ (without .mat)
% several can be listed: optim_ctrlPar = {'', '', ''} and will run sequentially
optim_ctrlPar   = {'param_obese_ACT_v15'};

for i = 1:length(optim_ctrlPar)

    load(optim_ctrlPar{i}, ...
        'out', 'optim_params', 'sim_params');

    param_all    = out.solutions.recentbest.x;

    unpack_parameters(optim_params);
    unpack_parameters(sim_params);

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % 2.0 Simulation parameters
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    % e.g. 'param_2026_10_31_14_01' -> 'simData_2026_10_31_14_01'
    s_saveData  = ['simData' optim_ctrlPar{i}(6:end)];

    if startsWith(optim_ctrlPar{i}, 'param_baseline')
        model	= 'nms_reflex2015_2D_baseline_save';
    else
        model	= 'nms_reflex2015_2D_obese_save';
    end
    load_system(model)
    set_param(model, 'SimulationMode', 'accelerator');
    simModelMode = get_param(model, 'SimulationMode');
    disp(['Model in ' simModelMode ' mode']);

    param_ic    = param_all(1:7);       % initial conditions
    param_ctrl  = param_all(8:end);     % controller parameters

    nms_MS_2D_scaled;                   % musculoskeletal parameters (uses obesity_scale)
    setInitPar_optim_2D;                % param_ic
    setCtrlPar_ranged_reflex2015_2D;    % param_ctrl

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % 3.0 Simulate model
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    if flag_disp
        disp('===========================')
        disp(['  subject height: ' num2str(sub_height) ' m'])
        disp(['  subject mass: ' num2str(sub_mass) ' kg'])
        disp('===========================')
    end

    set_param(model, 'SimMechanicsOpenEditorOnUpdate', flag_MechDisp);
    simout = sim(model, 'SrcWorkspace', 'current');

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % 4.0 Objective function terms
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    orig_param  = out.solutions.recentbest.x;
    orig_f      = out.solutions.recentbest.f;

    del_Act_pow = simout.del_Act_pow.data;
    v_del_pain  = simout.v_del_pain.Data;
    del_x       = simout.del_x.data;        % distance in objective window [m]
    del_t       = simout.del_t.data;        % duration of objective window [s]
    ACT_travel  = del_Act_pow/del_x;        % effort per distance
    v_SSdist    = simout.v_SSdist.Data;

    f_constraintR   = simout.f_constraintR.data;
    f_constraintL   = simout.f_constraintL.data;
    KneeL_travel    = (abs(f_constraintR) + abs(f_constraintL))/del_x;  % knee loading per distance

    f = cost_weight_act*ACT_travel ...
        + cost_weight_KF*KneeL_travel;
    f = f + sum(v_parOffR);

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % 5.0 Collect and save data
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    m = sub_mass;   % [kg]
    l = 1;          % [m] length used to normalize torques

    % objective function terms
    simData.objfcn.m            = m;
    simData.objfcn.del_Act_pow  = del_Act_pow;
    simData.objfcn.v_del_pain   = v_del_pain;
    simData.objfcn.del_x        = del_x;
    simData.objfcn.del_t        = del_t;
    simData.objfcn.ACT_travel   = ACT_travel;
    simData.objfcn.KneeL_travel = KneeL_travel;
    simData.objfcn.v_SSdist     = v_SSdist;

    % time and step counters
    simData.gait.t              = simout.stance.time;
    simData.gait.nStepEnd       = simout.simout_nStepEnd.data;
    simData.gait.nStep          = simout.simout_nStep.data;

    % stance flags (1 = stance)
    simData.gait.Stance.R       = simout.stance.data(:, 1);
    simData.gait.Stance.L       = simout.stance.data(:, 2);

    % heel positions [m]
    simData.gait.x.LHeel        = simout.xLFoot2.data;
    simData.gait.x.RHeel        = simout.xRFoot2.data;

    % ground reaction forces [BW], columns [x y]
    simData.gait.GRF.R.Ball     = simout.GRF.data(:, [1 2])/(m*g);
    simData.gait.GRF.R.Heel     = simout.GRF.data(:, [3 4])/(m*g);
    simData.gait.GRF.L.Ball     = simout.GRF.data(:, [5 6])/(m*g);
    simData.gait.GRF.L.Heel     = simout.GRF.data(:, [7 8])/(m*g);

    % muscle activations
    simData.gait.Act.R.HFL      = simout.Act_R.data(:, 1);
    simData.gait.Act.R.GLU      = simout.Act_R.data(:, 2);
    simData.gait.Act.R.HAM      = simout.Act_R.data(:, 3);
    simData.gait.Act.R.RF       = simout.Act_R.data(:, 4);
    simData.gait.Act.R.VAS      = simout.Act_R.data(:, 5);
    simData.gait.Act.R.BFSH     = simout.Act_R.data(:, 6);
    simData.gait.Act.R.GAS      = simout.Act_R.data(:, 7);
    simData.gait.Act.R.SOL      = simout.Act_R.data(:, 8);
    simData.gait.Act.R.TA       = simout.Act_R.data(:, 9);

    simData.gait.Act.L.HFL      = simout.Act_L.data(:, 1);
    simData.gait.Act.L.GLU      = simout.Act_L.data(:, 2);
    simData.gait.Act.L.HAM      = simout.Act_L.data(:, 3);
    simData.gait.Act.L.RF       = simout.Act_L.data(:, 4);
    simData.gait.Act.L.VAS      = simout.Act_L.data(:, 5);
    simData.gait.Act.L.BFSH     = simout.Act_L.data(:, 6);
    simData.gait.Act.L.GAS      = simout.Act_L.data(:, 7);
    simData.gait.Act.L.SOL      = simout.Act_L.data(:, 8);
    simData.gait.Act.L.TA       = simout.Act_L.data(:, 9);

    % joint angles [rad]
    simData.gait.kin.theta      = simout.angles.data(:, 1);
    simData.gait.kin.R.ankle    = -simout.angles.data(:, 2) + pi/2;
    simData.gait.kin.R.knee     = -simout.angles.data(:, 3) + pi;
    simData.gait.kin.R.hip      = -simout.angles.data(:, 4) + pi;
    simData.gait.kin.L.ankle    = -simout.angles.data(:, 5) + pi/2;
    simData.gait.kin.L.knee     = -simout.angles.data(:, 6) + pi;
    simData.gait.kin.L.hip      = -simout.angles.data(:, 7) + pi;

    % joint torques [BW*m]
    simData.gait.dyn.R.ankle    = simout.torques.data(:, 1)/(m*g*l);
    simData.gait.dyn.R.knee     = simout.torques.data(:, 2)/(m*g*l);
    simData.gait.dyn.R.hip      = simout.torques.data(:, 3)/(m*g*l);
    simData.gait.dyn.L.ankle    = simout.torques.data(:, 4)/(m*g*l);
    simData.gait.dyn.L.knee     = simout.torques.data(:, 5)/(m*g*l);
    simData.gait.dyn.L.hip      = simout.torques.data(:, 6)/(m*g*l);

    % knee contact force [N]: total, joint constraint, and knee-crossing muscles
    simData.gait.kneeforce.LKneeForce     = simout.LKneeForce.data(:, 7);
    simData.gait.kneeforce.Lf_constraint  = simout.LKneeForce.data(:, 1);
    simData.gait.kneeforce.LFmGAS         = simout.LKneeForce.data(:, 2);
    simData.gait.kneeforce.LFmVAS         = simout.LKneeForce.data(:, 3);
    simData.gait.kneeforce.LFmHAM         = simout.LKneeForce.data(:, 4);
    simData.gait.kneeforce.LFmBFSH        = simout.LKneeForce.data(:, 5);
    simData.gait.kneeforce.LFmRF          = simout.LKneeForce.data(:, 6);

    simData.gait.kneeforce.RKneeForce     = simout.RKneeForce.data(:, 7);
    simData.gait.kneeforce.Rf_constraint  = simout.RKneeForce.data(:, 1);
    simData.gait.kneeforce.RFmGAS         = simout.RKneeForce.data(:, 2);
    simData.gait.kneeforce.RFmVAS         = simout.RKneeForce.data(:, 3);
    simData.gait.kneeforce.RFmHAM         = simout.RKneeForce.data(:, 4);
    simData.gait.kneeforce.RFmBFSH        = simout.RKneeForce.data(:, 5);
    simData.gait.kneeforce.RFmRF          = simout.RKneeForce.data(:, 6);

    if flag_save
        save(fullfile(['data_save/' s_saveData]), 'simData', 'out', ...
            'orig_param', 'orig_f', 'param_ctrl');
        disp(['Saved data_save/' s_saveData]);
    end

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 6.0 Local functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function unpack_parameters(params)
% Assign every field of the struct params as a variable in the caller workspace.
    fields = fieldnames(params);
    for k = 1:length(fields)
        assignin('caller', fields{k}, params.(fields{k}));
    end
end
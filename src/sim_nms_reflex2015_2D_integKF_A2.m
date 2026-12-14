function [f, simout_animData] = sim_nms_reflex2015_2D_integKF_A2(param_all, sim_params, optim_params, flag_disp)
    warning off all;

    format long
    
    simout_animData = [];
    
    unpack_parameters(sim_params);
    unpack_parameters(optim_params);
    
    param_ic    = param_all(1:7);
    param_ctrl  = param_all(8:end);

    nms_MS_2D_scaled;
    setInitPar_optim_2D;              % param_ic
    setCtrlPar_ranged_reflex2015_2D;   % param_ctrl
    
    if flag_disp
        disp(['==========================='])
        disp(['  subject height: ' num2str(sub_height) ' m'])
        disp(['  subject mass: ' num2str(sub_mass) ' kg'])
        disp(['==========================='])
    end
    
    try
        if flag_disp
            tic;
        end
    
        simout = sim(model, ...
                    'SrcWorkspace', 'current', ...
                    'SimMechanicsOpenEditorOnUpdate', flag_disp);
        if flag_disp
            tend    = toc;
            treal   = simout.tEnd.Data/tend*100;
            disp(['simulation speed: ' num2str(treal) '% of real time']);
        end
    catch exception
        disp('error in running simulation!!!');
        disp(exception.message);
        f  = NaN;
        return;
    end
    
    if simout.flag.Data == 0
        if simout.tEnd.Data < t_sim
            f = 2*c_off - simout.xHAT_end.Data;
        else
            f = c_off + sum(simout.v_SSdist.Data);
        end
    else
        del_x = simout.del_x.Data;
        del_t = simout.del_t.Data;
        c_v = abs(cost_v_tgt - del_x/del_t);
        flag_v = ~(c_v<v_range);
        c_v = (flag_v*(c_v-v_range)/v_range);
    
        c_p  = sum(abs(simout.v_del_pain.Data));
        flag_p = (c_p > pain_max);

        thetaTrunk = simout.trunkTheta.data * 180/pi;
        flag_t = ~(thetaTrunk < thetaTrunk_max);
        c_t = flag_t*(thetaTrunk - thetaTrunk_max);

        if flag_v || flag_p || flag_t
            f = c_off + c_v + c_p + c_t; 
        else

            f_constraintR = simout.f_constraintR.data;
            f_constraintL = simout.f_constraintL.data;
            KneeL_travel = (abs(f_constraintR) + abs(f_constraintL))/del_x;
            del_Act_pow = simout.del_Act_pow.Data;
            ACT_travel = del_Act_pow/del_x;
    
            f = cost_weight_act*ACT_travel...
                 + cost_weight_KF*KneeL_travel;
            
        end
    end
    f = f + abs(sum(v_parOffR));
end

function unpack_parameters(params)
    fields = fieldnames(params); % Get the field names of the structure
    for i = 1:length(fields)
        field = fields{i};
        value = params.(field);
        assignin('caller', field, value); % Set the field value on the workspace
    end
end
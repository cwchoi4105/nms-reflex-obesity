% ------------------------------
% 3.2 Muscle-Specific Parameters
% ------------------------------

% Fmax of every muscle is scaled by (1 + r_Fmax*obesity_scale)
% - unscale_VAS_RF = 1 keeps VAS and RF at baseline Fmax (r_Fmax = 0)
%   while the other muscles are scaled; set in sim_params (default 0)
if ~exist('unscale_VAS_RF', 'var')
    unscale_VAS_RF = 0;
end

% hip flexor muscles
r_FmaxHFL = 0.24; 
FmaxHFL_O     =  2000; % maximum isometric force [N]
FmaxHFL = FmaxHFL_O * (1+r_FmaxHFL*obesity_scale);
%FmaxHFL   = 2000; % maximum isometric force [N]
loptHFL   = 0.11; % optimum fiber length CE [m]
vmaxHFL   =   12; % maximum contraction velocity [lopt/s]
lslackHFL = 0.10; % tendon slack length [m]

% glutei muscles
r_FmaxGLU = 0.24; 
FmaxGLU_O     =  4000; % maximum isometric force [N]
FmaxGLU = FmaxGLU_O * (1+r_FmaxGLU*obesity_scale);
% FmaxGLU   = 1500; % maximum isometric force [N]
% FmaxGLU   = 4000; % maximum isometric force [N]
loptGLU   = 0.11; % optimum fiber length CE [m]
vmaxGLU   =   12; % maximum contraction velocity [lopt/s]
lslackGLU = 0.13; % tendon slack length [m]

% hamstring muscles
r_FmaxHAM= 0.24; 
FmaxHAM_O     =  2000; % maximum isometric force [N]
FmaxHAM = FmaxHAM_O * (1+r_FmaxHAM*obesity_scale);
% FmaxHAM   = 3000; % maximum isometric force [N]
% FmaxHAM   = 2000; % maximum isometric force [N]
loptHAM   = 0.10; % optimum fiber length CE [m]
vmaxHAM   =   12; % maximum contraction velocity [lopt/s]
lslackHAM = 0.31; % tendon slack length [m]

% rectus femoris muscles
r_FmaxRF = 0.24*(1 - unscale_VAS_RF);
FmaxRF_O     =  850; % maximum isometric force [N]
FmaxRF= FmaxRF_O * (1+r_FmaxRF*obesity_scale);
% FmaxRF   = 1200; % %850 maximum isometric force [N]
% FmaxRF   = 850; % %850 maximum isometric force [N]
loptRF   = 0.08; % optimum fiber length CE [m]
vmaxRF   =   12; % maximum contraction velocity [lopt/s]
lslackRF = 0.35; % tendon slack length [m]

% vasti muscles
% FmaxVAS     = 6000; % maximum isometric force [N]
r_FmaxVAS = 0.24*(1 - unscale_VAS_RF);
FmaxVAS_O     =  5000; % maximum isometric force [N]
FmaxVAS = FmaxVAS_O * (1+r_FmaxVAS*obesity_scale);
%FmaxVAS     = 5000; % maximum isometric force [N]
loptVAS     = 0.08; % optimum fiber length CE [m]
vmaxVAS     =   12; % maximum contraction velocity [lopt/s]
lslackVAS   = 0.23; % tendon slack length [m]

% BFSH
r_FmaxBFSH= 0.24; 
FmaxBFSH_O     =  350; % maximum isometric force [N]
FmaxBFSH = FmaxBFSH_O * (1+r_FmaxBFSH*obesity_scale);
%FmaxBFSH	=  350; % maximum isometric force [N]
loptBFSH    = 0.12; % optimum fiber length CE [m]
vmaxBFSH    =   12; %6 % maximum contraction velocity [lopt/s]
lslackBFSH  = 0.10; % tendon slack length [m]

% gastrocnemius muscle
r_FmaxGAS= 0.24; 
FmaxGAS_O     =  2000; % maximum isometric force [N]
FmaxGAS = FmaxGAS_O * (1+r_FmaxGAS*obesity_scale);
% FmaxGAS    = 1500; % maximum isometric force [N]
% FmaxGAS    = 2000; % maximum isometric force [N]
loptGAS    = 0.05; % optimum fiber length CE [m]
vmaxGAS    =   12; % maximum contraction velocity [lopt/s]
lslackGAS  = 0.40; % tendon slack length [m]

% soleus muscle
r_FmaxSOL= 0.24; 
FmaxSOL_O     =  4000; % maximum isometric force [N]
FmaxSOL = FmaxSOL_O * (1+r_FmaxSOL*obesity_scale);
%FmaxSOL    = 4000; % maximum isometric force [N]
loptSOL    = 0.04; % optimum fiber length CE [m]
vmaxSOL    =    6; % maximum contraction velocity [lopt/s]
lslackSOL  = 0.26; % tendon slack length [m]

% tibialis anterior
r_FmaxTA= 0.24; 
FmaxTA_O     =  800; % maximum isometric force [N]
FmaxTA = FmaxTA_O * (1+r_FmaxTA*obesity_scale);
%FmaxTA     =  800; % maximum isometric force [N]
loptTA     = 0.06; % optimum fiber length CE [m]
vmaxTA     =   12; % maximum contraction velocity [lopt/s]
lslackTA   = 0.24; % tendon slack length [m]


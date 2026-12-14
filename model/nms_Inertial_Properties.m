% 
% D12z_HAT = 0.1;     %[m] hip to hip = 2*D12z_HAT

% col_HAT = [54, 120, 161]/255; 
% 
% L_HAT=0.8717723910139412;


% ------------------------
% 1.1 General Foot Segment
% ------------------------

% distance CS1 to CG (local center of gravity)
D1G_F = 0.007678096445839735;
%0.14; %[m]

% distance CS1 to C2 (ankle joint)
D12_F = 0.176;
%0.16; %[m]

% distance CS1 to CS3 (heel pad impact point)
D13_F = 0.221656;
%0.20; %[m]

% distance sole to ankle (y-axis)
D12y_F = 0.07465034761890593;
%0.039  *sub_height;

% distance CS1 to CG (y-axis)
D1Gy_F = 0.03732517380945275;
%D12y_F*D1G_F/D12_F;

% foot mass
m_F  = 0.9278235455630613; %[kg]

% foot inertia with respect to axis ball-CG-heel (scaled from other papers)
In_F = 0.004153; %[kg*m^2]


% -------------------------
% 1.2 General Shank Segment
% -------------------------

% Note: CS1 is position of ankle joint.

% distance CS1 to CG (local center of gravity)
D1G_S = 0.17480600140567677;
%(0.3 - D12y_F/4); %[m]

% distance CS1 to C2 (knee joint)
D12_S = 0.4317652910610189;
%0.2460	*sub_height; %[m]

% shank mass
m_S  = 4.9396863211106; %[kg]

% shank inertia with respect to axis ankle-CG-knee (scaled from other papers)
In_S = 0.07525329483784421; %[kg*m^2]


% -------------------------
% 1.3 General Thigh Segment
% -------------------------

% Note: CS1 is position of knee joint.

% distance CS1 to CG (local center of gravity)
crotch_height= 0.055;
D1G_T = 0.09019523534071217+crotch_height;
%(0.3 - D12y_F/4); %[m] 

% distance CS1 to C2 (hip joint)

D12_T =  0.421811970306134;

%0.2450  *sub_height; %[m]

% thigh mass
m_T  = 17.04425723; %[kg]

% thigh inertia with respect to axis ball-CG-heel (scaled from other papers)
In_T = 0.23612326251155137; %[kg*m^2]


% -----------------------------------------
% 1.4 General Head-Arms-Trunk (HAT) Segment
% -----------------------------------------

% HAT length
L_HAT = 0.8717723910139412;
%0.47    *sub_height; %[m]

% distance hip to center of gravity
D1G_HAT = 0.35; %[m]

% HAT mass
m_HAT = 94.1764658; %[kg]

% HAT inertia (scaled from other papers)
%In_HAT = 2.5; %[kg*m^2]
In_HEAD= 0.023357940502968881;
In_UT=0.20690590334452754;
In_MT=0.31756998808072813;
In_LT=0.27150533841614706;
In_UA=0.06348458545632784;
In_MA=0.0177793642208478;
In_LA=0.00064524041388126;

LowerTorsoLength=0.15901139731923143;
MiddleTorsoLength=0.2385198775454438;
UpperTorsoLength=0.2313546754313729;
headLength=	0.2428864407178932;
UpperArmLength=	0.344235677489728;
MiddleArmLength= 0.29437381635146455;
LowerArmLength=	0.19757558133013532;
shoulderwaistlen = 0.39264077;
%shoulderwaistlen = 0.39264077-MiddleTorsoLength;
shoulderheight =UpperTorsoLength+ MiddleTorsoLength - shoulderwaistlen;
ShoulderBreadth= 0.400411731358594;



m_HEAD=	5.449231859;
m_UT=	22.69149905;
m_MT=	24.30647401;
m_LT=	23.78894706;
m_UA=	5.810919854;
m_MA=	2.494174867;
m_LA=	0.665062188;
c_UT=	0.129968915;
c_MT=	0.125616573;
c_LT=	0.087605891;
c_UA=	0.159549906;
c_MA=	0.117332782;
c_MTx=	0.022226155;
c_LTx=	-0.024702348;

D12z_HAT = 0.1;     %[m] hip to hip = 2*D12z_HAT
ThPos = 4/5;
% Sim-1 (lighter gray)
% col_RFoot = [250, 250, 250]/255;    
% col_RShank = [235, 235, 235]/255;   
% col_RThigh = [220, 220, 220]/255;  
% col_HAT = [190, 190, 190]/255;
% col_LThigh = [145, 145, 145]/255; 
% col_LShank = [115, 115, 115]/255;  
% col_LFoot = [85, 85, 85]/255;   
% 
% col_AFO = [0, 0, 0];

% Sim-2 (lighter shade)
% col_RFoot = [245, 217, 214]/255;
% col_RShank = [241, 202, 198]/255;
% col_RThigh = [236, 186, 181]/255;
% col_HAT = [231, 169, 164]/255;
% col_LThigh = [208, 152, 148]/255;
% col_LShank = [185, 135, 131]/255;
% col_LFoot = [162, 118, 115]/255;
% 
% Sim-3 (darker shade)
col_RFoot = [229, 164, 162]/255;
col_RShank = [217, 133, 131]/255;
col_RThigh = [205, 108, 105]/255;
col_HAT = [193, 82, 79]/255;
col_LThigh = [174, 74, 71]/255;
col_LShank = [155, 66, 63]/255;
col_LFoot = [135, 57, 55]/255;
% LowerTorsoCC = [D12z_HAT, 0; D12z_HAT*2, LowerTorsoLength; 0, LowerTorsoLength; 0, 0];
% MiddleTorsoCC = [D12z_HAT*2, 0; D12z_HAT*2, MiddleTorsoLength; 0, MiddleTorsoLength; 0, 0];
% UpperTorsoCC = [D12z_HAT*2, 0; D12z_HAT, UpperTorsoLength; 0, UpperTorsoLength; 0, 0];
% 
% UpperThighCC = [0.1 0; 0.05 D12_T*(1-ThPos); 0, D12_T*(1-ThPos);0 0];
% LowerThighCC = [0.075 0; 0.1 D12_T*ThPos; 0, D12_T*ThPos;0 0];
% 
% ShankCC = [0.05, 0; 0.075 D12_S; 0 D12_S; 0 0];
% 
% armThickness = 0.05; % placeholder value
% UpperArmCC = [armThickness 0; armThickness*.75 UpperArmLength; 0 UpperArmLength; 0 0];
% MiddleArmCC = [armThickness*.75 0; armThickness*.5 MiddleArmLength; 0 MiddleArmLength; 0 0];
% LowerArmCC = [armThickness*.5 0; armThickness*.25 LowerArmLength; 0 LowerArmLength; 0 0];
% 


% col_RFoot = [250, 250, 250]/255;    
% col_RShank = [235, 235, 235]/255;   
% col_RThigh = [220, 220, 220]/255;  
% col_HAT = [190, 190, 190]/255;
% col_LThigh = [145, 145, 145]/255; 
% col_LShank = [115, 115, 115]/255;  
% col_LFoot = [85, 85, 85]/255;      

% col_AFO = [0, 0, 0];
% 
LowerTorsoCC = [0.1509, 0; 0.2165, LowerTorsoLength; 0, LowerTorsoLength; 0, 0];
MiddleTorsoCC = [0.2165, 0; 0.2161, MiddleTorsoLength; 0, MiddleTorsoLength; 0, 0];
UpperTorsoCC = [0.2161, 0; 0.0662, UpperTorsoLength; 0, UpperTorsoLength; 0, 0];

UpperThighCC = [0.1453 0; 0.1 D12_T*(1-ThPos); 0, D12_T*(1-ThPos);0 0];
LowerThighCC = [0.0802 0; 0.1453 D12_T*ThPos; 0, D12_T*ThPos;0 0];
ShankCC = [0.0418, 0; 0.0802 D12_S; 0 D12_S; 0 0];

UpperArmCC = [0.0738 0; 0.0561 UpperArmLength; 0 UpperArmLength; 0 0];
MiddleArmCC = [0.0561 0; 0.0294 MiddleArmLength; 0 MiddleArmLength; 0 0];
LowerArmCC = [0.0742 0; 0.0742 LowerArmLength; 0 LowerArmLength; 0 0];

% 
% LowerTorsoCC = [0.1009, 0; 0.1564, LowerTorsoLength; 0, LowerTorsoLength; 0, 0];
% MiddleTorsoCC = [0.1564, 0; 0.1564, MiddleTorsoLength; 0, MiddleTorsoLength; 0, 0];
% UpperTorsoCC = [0.1564, 0; 0.0662, UpperTorsoLength; 0, UpperTorsoLength; 0, 0];
% UpperThighCC = [0.1026 0; 0.07 D12_T*(1-ThPos); 0, D12_T*(1-ThPos);0 0];
% LowerThighCC = [0.0623 0; 0.1026 D12_T*ThPos; 0, D12_T*ThPos;0 0];
% ShankCC = [0.0362, 0; 0.0623 D12_S; 0 D12_S; 0 0];
% UpperArmCC = [0.0502 0; 0.0439 UpperArmLength; 0 UpperArmLength; 0 0];
% MiddleArmCC = [0.0439 0; 0.0262 MiddleArmLength; 0 MiddleArmLength; 0 0];
% LowerArmCC = [0.0312 0; 0.0312 LowerArmLength; 0 LowerArmLength; 0 0];

%LowerTorsoCC = [D12z_HAT*0.5, 0; D12z_HAT, LowerTorsoLength; 0, LowerTorsoLength; 0, 0];
%MiddleTorsoCC = [D12z_HAT, 0; D12z_HAT, MiddleTorsoLength; 0, MiddleTorsoLength; 0, 0];
%UpperTorsoCC = [D12z_HAT, 0; D12z_HAT*0.5, UpperTorsoLength; 0, UpperTorsoLength; 0, 0];

%UpperThighCC = [0.05 0; 0.07 D12_T*(1-ThPos); 0, D12_T*(1-ThPos);0 0];
%LowerThighCC = [0.04 0; 0.05 D12_T*ThPos; 0, D12_T*ThPos;0 0];

%ShankCC = [0.03, 0; 0.04 D12_S; 0 D12_S; 0 0];
%HeadR= 0.0915;
HeadR= 0.0951;
% armThickness = 0.05; % placeholder value
%UpperArmCC = [armThickness*.5 0; armThickness*.5 UpperArmLength; 0 UpperArmLength; 0 0];
%MiddleArmCC = [armThickness*.5 0; armThickness*.5 MiddleArmLength; 0 MiddleArmLength; 0 0];
%LowerArmCC = [armThickness*.2 0; armThickness*.2 LowerArmLength; 0 LowerArmLength; 0 0];


% col_RFoot = [159, 192, 213]/255;
% col_RShank = [123, 168, 197]/255;
% col_RThigh = [88, 144, 180]/255;
% col_HAT = [54, 120, 161]/255;
% col_LThigh = [24, 96, 140]/255;
% col_LShank = [4, 72, 115]/255;
% col_LFoot = [0, 50, 85]/255;

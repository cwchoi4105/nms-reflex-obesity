x0                  = 0;
y0                  = 0;
phi0                = 0*pi/180;

vx0                 = param_ic(1)      *1.4; %[m/s] 
Lphi120             = param_ic(2)      *100*pi/180; %[rad]
Lphi230             = param_ic(3)      *180*pi/180; %[rad]
Lphi340             = param_ic(4)      *155*pi/180; %[rad]
Rphi120             = param_ic(5)      *90*pi/180; %[rad]
Rphi230             = param_ic(6)      *165*pi/180; %[rad]
Rphi340             = param_ic(7)      *190*pi/180; %[rad]


% initial delayed data
init_stim       = 0.01;
init_fm         = 0.01;
init_lce        = 1;
init_vce        = 0;
init_LStance    = 1;
init_RStance    = 0;
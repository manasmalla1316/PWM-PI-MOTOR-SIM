%% Auto-Build & Run: Closed-Loop Motor PI + PWM Controller (Simulink R2026a)
clear; clc;

model = 'motor_pi_pwm_sim';
if bdIsLoaded(model), close_system(model, 0); end
if exist([model '.slx'], 'file'), delete([model '.slx']); end

new_system(model);
open_system(model);
set_param(model, 'StopTime', '2.5', 'SolverType', 'Fixed-step', ...
    'Solver', 'FixedStepDiscrete', 'FixedStep', '0.01');

% Blocks
add_block('simulink/Sources/Clock', [model '/Sim_Clock'], 'Position', [40 145 70 175]);
add_block('simulink/User-Defined Functions/MATLAB Function', [model '/Control_Stimulus'], 'Position', [130 95 270 225]);
add_block('simulink/User-Defined Functions/MATLAB Function', [model '/PWM_PI_Controller'], 'Position', [360 95 520 245]);
add_block('simulink/Discrete/Discrete Transfer Fcn', [model '/EV_Motor_Plant'], ...
    'Numerator', '[0.12]', 'Denominator', '[1 -0.88]', 'SampleTime', '0.01', 'Position', [590 120 680 160]);
add_block('simulink/Signal Routing/Mux', [model '/Speed_Mux'], 'Inputs', '2', 'Position', [730 50 735 110]);
add_block('simulink/Signal Routing/Mux', [model '/Duty_Mux'],  'Inputs', '2', 'Position', [730 135 735 195]);
add_block('simulink/Sinks/Scope', [model '/Control_Scope'], 'NumInputPorts', '3', 'Position', [800 75 860 245]);

try
    sc = get_param([model '/Control_Scope'], 'ScopeConfiguration');
    sc.LayoutDimensions = [3 1];
    sc.OpenAtSimulationStart = true;
catch
end

% Code inside MATLAB Function blocks
rt = sfroot;

stimChart = rt.find('-isa', 'Stateflow.EMChart', 'Path', [model '/Control_Stimulus']);
stimChart.Script = sprintf([ ...
    'function [enable, ref_speed, max_duty] = ctrl_stim(t)\n' ...
    'enable = 1; ref_speed = 180; max_duty = 255;\n' ...
    'if t < 0.10,                 enable = 0;\n' ...
    'elseif t >= 1.00 && t < 1.55, max_duty = 128;\n' ...
    'elseif t >= 1.55 && t < 2.10, ref_speed = 90;\n' ...
    'elseif t >= 2.10,             enable = 0;\n' ...
    'end\n']);

piChart = rt.find('-isa', 'Stateflow.EMChart', 'Path', [model '/PWM_PI_Controller']);
piChart.Script = sprintf([ ...
    'function [duty_cycle, integral_mon] = pi_ctrl(enable, ref_speed, max_duty, meas_speed)\n' ...
    'persistent integral\n' ...
    'if isempty(integral), integral = 0; end\n' ...
    'if enable == 0\n' ...
    '    integral = 0; duty_cycle = 0;\n' ...
    'else\n' ...
    '    err = ref_speed - meas_speed;\n' ...
    '    integral = min(max(integral + err, 0), 4095);\n' ...
    '    pi_next = 0.5 * err + (1/16) * integral;\n' ...
    '    duty_cycle = min(max(pi_next, 0), max_duty);\n' ...
    'end\n' ...
    'integral_mon = integral;\n']);

% Wiring
add_line(model, 'Sim_Clock/1',         'Control_Stimulus/1',  'autorouting', 'on');
add_line(model, 'Control_Stimulus/1',  'PWM_PI_Controller/1', 'autorouting', 'on');
add_line(model, 'Control_Stimulus/2',  'PWM_PI_Controller/2', 'autorouting', 'on');
add_line(model, 'Control_Stimulus/3',  'PWM_PI_Controller/3', 'autorouting', 'on');
add_line(model, 'PWM_PI_Controller/1', 'EV_Motor_Plant/1',    'autorouting', 'on');
add_line(model, 'EV_Motor_Plant/1',    'PWM_PI_Controller/4', 'autorouting', 'on'); % Feedback

add_line(model, 'Control_Stimulus/2',  'Speed_Mux/1',     'autorouting', 'on');
add_line(model, 'EV_Motor_Plant/1',    'Speed_Mux/2',     'autorouting', 'on');
add_line(model, 'Speed_Mux/1',         'Control_Scope/1', 'autorouting', 'on'); % Ref vs Meas Speed

add_line(model, 'Control_Stimulus/3',  'Duty_Mux/1',      'autorouting', 'on');
add_line(model, 'PWM_PI_Controller/1', 'Duty_Mux/2',      'autorouting', 'on');
add_line(model, 'Duty_Mux/1',          'Control_Scope/2', 'autorouting', 'on'); % Max vs Duty Cycle

add_line(model, 'PWM_PI_Controller/2', 'Control_Scope/3', 'autorouting', 'on'); % Anti-Windup Integral

save_system(model);
sim(model);
disp('Motor Control simulation complete!');